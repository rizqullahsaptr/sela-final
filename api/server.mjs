import { createServer } from 'node:http';
import { readFile } from 'node:fs/promises';
import { fileURLToPath } from 'node:url';
import { findPlacePhoto } from './place-photos.mjs';
import { findWikimediaPhoto } from './wikimedia-photos.mjs';

const catalogPath = process.env.SELA_CATALOG_PATH ??
  new URL('./places.json', import.meta.url);
const progress4 = process.argv.includes('--progress4');
const port = Number(process.env.SELA_API_PORT ?? (progress4 ? '8733' : '8732'));

async function loadCatalog() {
  const raw = await readFile(catalogPath, 'utf8');
  const catalog = JSON.parse(raw.replace(/^\uFEFF/, ''));
  if (!Array.isArray(catalog?.places)) throw new Error('Invalid catalog');
  return catalog;
}

const accounts = progress4 ? await import('./accounts.mjs') : null;
const accountRoute = accounts?.createAccountApi(
  process.env.SELA_ACCOUNT_DB ?? fileURLToPath(new URL('.sela-data/accounts.sqlite', import.meta.url)),
  loadCatalog,
);

function reply(response, status, data, extraHeaders = {}) {
  response.writeHead(status, {
    'Content-Type': 'application/json; charset=utf-8',
    'Cache-Control': 'no-store',
    'X-Sela-Catalog': progress4 ? 'progres-4' : 'progres-2',
    ...extraHeaders,
  });
  response.end(JSON.stringify(data));
}

const server = createServer(async (request, response) => {
  const path = request.url?.split('?')[0];
  if (path === '/place-photo') {
    if (request.method !== 'GET') {
      reply(response, 405, { error: 'Metode tidak tersedia.' }, { Allow: 'GET' });
      return;
    }
    try {
      const { searchParams } = new URL(request.url, 'http://localhost');
      const result = searchParams.has('id')
        ? await findPlacePhoto(searchParams, process.env.GOOGLE_PLACES_API_KEY)
        : await findWikimediaPhoto(searchParams, (await loadCatalog()).places);
      reply(response, 200, result);
    } catch {
      reply(response, 502, { status: 'unavailable' });
    }
    return;
  }
  if (path !== '/places') {
    if (!accountRoute ||
        !['/auth/register', '/auth/login', '/auth/demo', '/auth/logout', '/account', '/visits', '/reviews'].includes(path)) {
      reply(response, 404, { error: 'Rute tidak tersedia.' });
      return;
    }
    try {
      reply(response, 200, await accountRoute(request, path));
    } catch (error) {
      if (error instanceof accounts.AccountError) {
        reply(response, error.status, { error: error.message });
      } else {
        console.error('Penyimpanan akun Sela gagal.', error.code ?? error.name);
        reply(response, 500, { error: 'Data akun belum bisa diproses.' });
      }
    }
    return;
  }
  if (request.method !== 'GET') {
    reply(response, 405, { error: 'Metode tidak tersedia.' }, { Allow: 'GET' });
    return;
  }

  try {
    const catalog = await loadCatalog();
    reply(response, 200, catalog);
    console.log('GET /places 200 (' + catalog.places.length + ' tempat)');
  } catch {
    reply(response, 500, { error: 'Katalog belum bisa dibaca.' });
    console.error('GET /places 500');
  }
});

server.on('error', (error) => {
  console.error('Sela REST API gagal dijalankan: ' + error.message);
  process.exitCode = 1;
});
server.listen(port, '127.0.0.1', () => {
  console.log('Sela REST API: http://127.0.0.1:' + server.address().port + '/places');
});
