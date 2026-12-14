import { createHash, randomBytes, scryptSync, timingSafeEqual } from 'node:crypto';
import { mkdirSync } from 'node:fs';
import { dirname } from 'node:path';
import { DatabaseSync } from 'node:sqlite';

export class AccountError extends Error {
  constructor(status, message) {
    super(message);
    this.status = status;
  }
}

async function bodyOf(request) {
  if (!request.headers['content-type']?.startsWith('application/json')) {
    throw new AccountError(415, 'Gunakan format JSON.');
  }
  const chunks = [];
  let bytes = 0;
  for await (const chunk of request) {
    bytes += chunk.length;
    if (bytes > 4096) throw new AccountError(413, 'Data terlalu panjang.');
    chunks.push(chunk);
  }
  try {
    const data = JSON.parse(Buffer.concat(chunks).toString('utf8'));
    if (data && typeof data === 'object' && !Array.isArray(data)) return data;
  } catch {
    // Return one consistent error for invalid JSON.
  }
  throw new AccountError(400, 'Data tidak dapat dibaca.');
}

function readName(value) {
  const name = typeof value === 'string' ? value.trim() : '';
  if (!name || name.length > 40) {
    throw new AccountError(400, 'Isi nama tampilan hingga 40 karakter.');
  }
  return name;
}

function readCredentials(data) {
  const email = typeof data.email === 'string' ? data.email.trim().toLowerCase() : '';
  if (email.length > 254 || !/^[^\s@]+@[^\s@]+\.[^\s@]+$/u.test(email)) {
    throw new AccountError(400, 'Isi alamat email yang valid.');
  }
  const password = data.password;
  if (typeof password !== 'string' || password.length < 8 || password.length > 128) {
    throw new AccountError(400, 'Gunakan kata sandi antara 8 dan 128 karakter.');
  }
  return { email, password };
}

const tokenHash = token => createHash('sha256').update(token).digest('hex');
const publicAccount = ({ id, name, email }) => ({ id, name, email, demo: email === null });

export function createAccountApi(databasePath, loadCatalog) {
  mkdirSync(dirname(databasePath), { recursive: true });
  const db = new DatabaseSync(databasePath);
  db.exec(
    "PRAGMA journal_mode = WAL; PRAGMA foreign_keys = ON; PRAGMA busy_timeout = 5000;" +
    "CREATE TABLE IF NOT EXISTS accounts (" +
    "id INTEGER PRIMARY KEY, email TEXT UNIQUE, name TEXT NOT NULL, salt TEXT, password_hash TEXT);" +
    "CREATE TABLE IF NOT EXISTS sessions (" +
    "token_hash TEXT PRIMARY KEY, account_id INTEGER NOT NULL REFERENCES accounts(id), expires_at INTEGER NOT NULL);" +
    "CREATE TABLE IF NOT EXISTS visits (" +
    "account_id INTEGER NOT NULL REFERENCES accounts(id), place_id TEXT NOT NULL, visited_at TEXT NOT NULL," +
    "stars INTEGER CHECK(stars BETWEEN 1 AND 5), review TEXT," +
    "PRIMARY KEY(account_id,place_id));"
  );

  const accountById = db.prepare('SELECT * FROM accounts WHERE id = ?');
  const accountByEmail = db.prepare('SELECT * FROM accounts WHERE email = ?');
  const insertAccount = db.prepare('INSERT OR IGNORE INTO accounts(email,name,salt,password_hash) VALUES(?,?,?,?)');
  const findSession = db.prepare(
    'SELECT accounts.* FROM sessions JOIN accounts ON accounts.id = sessions.account_id ' +
    'WHERE sessions.token_hash = ? AND sessions.expires_at > ?'
  );
  const visits = db.prepare(
    'SELECT place_id AS placeId, visited_at AS visitedAt, stars, review FROM visits ' +
    'WHERE account_id = ? ORDER BY visited_at DESC, place_id'
  );
  const recordVisit = db.prepare(
    'INSERT OR IGNORE INTO visits(account_id,place_id,visited_at) VALUES(?,?,?)'
  );
  const saveReview = db.prepare('UPDATE visits SET stars = ?, review = ? WHERE account_id = ? AND place_id = ?');

  function startSession(account) {
    const token = randomBytes(32).toString('hex');
    db.prepare('DELETE FROM sessions WHERE expires_at <= ?').run(Date.now());
    db.prepare('INSERT INTO sessions VALUES(?,?,?)').run(tokenHash(token), account.id, Date.now() + 30 * 86400000);
    return { token, account: publicAccount(account) };
  }

  return async function accountRoute(request, path) {
    const method = request.method;

    if (method === 'POST' && (path === '/auth/register' || path === '/auth/login')) {
      const data = await bodyOf(request);
      const { email, password } = readCredentials(data);
      if (path === '/auth/register') {
        const name = readName(data.name);
        const salt = randomBytes(16).toString('hex');
        const digest = scryptSync(password, salt, 64).toString('hex');
        const created = insertAccount.run(email, name, salt, digest);
        if (!created.changes) throw new AccountError(409, 'Email ini sudah terdaftar.');
        return startSession(accountById.get(created.lastInsertRowid));
      }
      const account = accountByEmail.get(email);
      const digest = scryptSync(password, account?.salt ?? 'sela-no-account', 64);
      if (!account || !timingSafeEqual(Buffer.from(account.password_hash, 'hex'), digest)) {
        throw new AccountError(401, 'Email atau kata sandi belum cocok.');
      }
      return startSession(account);
    }

    if (method === 'POST' && path === '/auth/demo') {
      const catalog = await loadCatalog();
      const available = new Set(catalog.places.map(place => place.id));
      db.exec('BEGIN');
      try {
        const id = insertAccount.run(null, 'Putra', null, null).lastInsertRowid;
        const today = new Date();
        const yesterday = new Date(today.getTime() - 86400000);
        if (available.has('malang-uin-library')) {
          recordVisit.run(id, 'malang-uin-library', today.toISOString());
        }
        if (available.has('malang-titikkoma')) {
          recordVisit.run(id, 'malang-titikkoma', yesterday.toISOString());
          saveReview.run(4, 'Contoh ulasan demo. Cocok untuk diskusi kecil.', id, 'malang-titikkoma');
        }
        const data = startSession(accountById.get(id));
        db.exec('COMMIT');
        return data;
      } catch (error) {
        db.exec('ROLLBACK');
        throw error;
      }
    }

    const token = request.headers.authorization?.match(/^Bearer ([0-9a-f]{64})$/u)?.[1];
    const account = token && findSession.get(tokenHash(token), Date.now());
    if (!account) throw new AccountError(401, 'Silakan masuk ke akun Sela.');

    if (method === 'POST' && path === '/auth/logout') {
      db.prepare('DELETE FROM sessions WHERE token_hash = ?').run(tokenHash(token));
      return {};
    }
    if (method === 'GET' && path === '/account') return publicAccount(account);
    if (method === 'PATCH' && path === '/account') {
      const data = await bodyOf(request);
      const name = readName(data.name);
      db.prepare('UPDATE accounts SET name = ? WHERE id = ?').run(name, account.id);
      return publicAccount({ ...account, name });
    }
    if (method === 'GET' && path === '/visits') return { visits: visits.all(account.id) };

    if (method === 'POST' && path === '/visits') {
      const { placeId } = await bodyOf(request);
      const catalog = await loadCatalog();
      if (!catalog.places.some(place => place.id === placeId)) {
        throw new AccountError(404, 'Tempat tidak ditemukan di katalog.');
      }
      recordVisit.run(account.id, placeId, new Date().toISOString());
      return { visits: visits.all(account.id) };
    }
    if (method === 'PUT' && path === '/reviews') {
      const { placeId, stars, review } = await bodyOf(request);
      const text = typeof review === 'string' ? review.trim() : '';
      if (typeof placeId !== 'string' || !Number.isInteger(stars) || stars < 1 || stars > 5 || !text || text.length > 300) {
        throw new AccountError(400, 'Isi 1–5 bintang dan ulasan hingga 300 karakter.');
      }
      if (!saveReview.run(stars, text, account.id, placeId).changes) {
        throw new AccountError(409, 'Catat kunjungan sebelum memberi ulasan.');
      }
      return { visits: visits.all(account.id) };
    }
    throw new AccountError(404, 'Rute tidak tersedia.');
  };
}
