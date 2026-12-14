const commonsApi = 'https://commons.wikimedia.org/w/api.php';
const allowedLicenses = new Set([
  'cc-by-2.0', 'cc-by-2.5', 'cc-by-3.0', 'cc-by-4.0',
  'cc-by-sa-2.0', 'cc-by-sa-2.5', 'cc-by-sa-3.0', 'cc-by-sa-4.0',
  'cc-zero',
]);

function normalize(text) {
  return (text ?? '').normalize('NFKC').toLowerCase()
    .replace(/[^\p{L}\p{N}]+/gu, ' ')
    .replace(/\bjl\b/g, 'jalan').trim();
}

function validUrl(value, host) {
  try {
    const url = new URL(value);
    return url.protocol === 'https:' && url.hostname === host &&
      !url.username && !url.password ? url.href : '';
  } catch {
    return '';
  }
}

export async function findWikimediaPhoto(query, places, transport = fetch) {
  const rawName = query.get('name') ?? '';
  const rawArea = query.get('area') ?? '';
  const name = normalize(rawName);
  const area = normalize(rawArea);
  if (name.length < 3 || area.length < 3 || rawName.length > 80 || rawArea.length > 80) {
    return { status: 'missing' };
  }

  const catalogMatches = places.filter(place => normalize(place.name) === name &&
    normalize(place.area) === area);
  const verifiedFile = catalogMatches.length === 1
    ? catalogMatches[0].wikimediaFile : null;
  const selector = verifiedFile ? { titles: verifiedFile } : {
    generator: 'search',
    gsrnamespace: '6',
    gsrlimit: '6',
    gsrsearch: `"${name}" "${area}" malang filetype:bitmap`,
  };
  const params = new URLSearchParams({
    action: 'query',
    format: 'json',
    formatversion: '2',
    prop: 'imageinfo',
    iiprop: 'url|mime|size|extmetadata',
    iiurlwidth: '800',
    iiextmetadatafilter: 'Artist|License|LicenseShortName|LicenseUrl',
    ...selector,
  });
  const response = await transport(commonsApi + '?' + params, {
    headers: {
      Accept: 'application/json',
      'User-Agent': 'Sela-UAS/2.0.5 (https://github.com/rizqullahsaptr)',
    },
    signal: AbortSignal.timeout(7000),
  });
  if (!response.ok) throw new Error('Wikimedia request failed');
  const result = await response.json();
  if (result.error) throw new Error('Wikimedia returned an error');
  const candidates = result.query?.pages ?? [];

  for (const page of candidates) {
    const title = ' ' + normalize(page.title) + ' ';
    // Search results are accepted only when the file title identifies the place and area.
    if (!verifiedFile && (!title.includes(` ${name} `) ||
        !title.includes(` ${area} `) || !title.includes(' malang '))) continue;
    const info = page.imageinfo?.[0];
    if (!info || !['image/jpeg', 'image/png', 'image/webp'].includes(info.mime)) continue;
    const meta = info.extmetadata;
    if (!allowedLicenses.has(meta?.License?.value)) continue;
    const artist = meta.Artist?.value?.replace(/<[^>]*>/g, '').trim();
    const sourceUrl = validUrl(info.descriptionurl, 'commons.wikimedia.org');
    const licenseUrl = validUrl(meta.LicenseUrl?.value, 'creativecommons.org');
    const imageUrl = validUrl(info.thumburl, 'upload.wikimedia.org') ||
      validUrl(info.thumburl, 'thumb.wikimedia.org') ||
      (info.size < 1_500_000 ? validUrl(info.url, 'upload.wikimedia.org') : '');
    if (!artist || !sourceUrl || !licenseUrl || !imageUrl) continue;
    return {
      status: 'found',
      id: String(page.pageid),
      imageUrl,
      sourceUrl,
      licenseUrl,
      credit: `${artist} · Wikimedia Commons · ${meta.LicenseShortName?.value || meta.License.value}`,
    };
  }
  return { status: 'missing' };
}
