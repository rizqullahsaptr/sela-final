const placesUrl = 'https://places.googleapis.com/v1/places';
const photoFields = 'name,authorAttributions,googleMapsUri';
const placeIdPattern = /^[A-Za-z0-9_-]{1,256}$/;

function normalized(text) {
  return (text ?? '').normalize('NFKC').toLowerCase()
    .replace(/[^\p{L}\p{N}]+/gu, ' ')
    .replace(/\bjl\b/g, 'jalan')
    .trim();
}

export async function findPlacePhoto(query, key, transport = fetch) {
  if (!key) return { status: 'unconfigured' };
  const request = async (url, fields, options = {}) => {
    const result = await transport(url, {
      ...options,
      signal: AbortSignal.timeout(6000),
      headers: {
        'X-Goog-Api-Key': key,
        ...(fields ? { 'X-Goog-FieldMask': fields } : {}),
        ...options.headers,
      },
    });
    if (result.status === 404 && !options.method) return null;
    if (!result.ok) throw new Error('Places request failed');
    return result.json();
  };

  let place;
  if (query.has('id')) {
    const id = query.get('id');
    if (!placeIdPattern.test(id)) return { status: 'missing' };
    place = await request(
      `${placesUrl}/${id}`,
      'id,' + photoFields.split(',').map(field => 'photos.' + field).join(','),
    );
  } else {
    const name = query.get('name')?.trim() ?? '';
    const area = query.get('area')?.trim() ?? '';
    if (!normalized(name) || !normalized(area) || name.length > 80 || area.length > 80) {
      return { status: 'missing' };
    }
    const fields = [
      'id', 'displayName', 'formattedAddress',
      ...photoFields.split(',').map(field => 'photos.' + field),
    ].map(field => 'places.' + field).join(',');
    const result = await request(placesUrl + ':searchText', fields, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        textQuery: `${name}, ${area}, Malang, Indonesia`,
        languageCode: 'id',
        regionCode: 'ID',
        pageSize: 10,
      }),
    });
    const matches = (result.places ?? []).filter(candidate => {
      const address = ' ' + normalized(candidate.formattedAddress) + ' ';
      return normalized(candidate.displayName?.text) === normalized(name) &&
        address.includes(' ' + normalized(area) + ' ') && address.includes(' malang ');
    });
    if (matches.length !== 1) return { status: 'missing' };
    [place] = matches;
  }
  if (!place || !placeIdPattern.test(place.id ?? '')) return { status: 'missing' };
  const photo = place.photos?.find(entry => entry.googleMapsUri &&
    /^places\/[A-Za-z0-9_-]+\/photos\/[A-Za-z0-9_-]+$/.test(entry.name ?? '') &&
    entry.name.startsWith(`places/${place.id}/photos/`));
  if (!photo) return { status: 'missing' };
  const media = await request(
    'https://places.googleapis.com/v1/' + photo.name +
    '/media?maxWidthPx=1000&skipHttpRedirect=true',
  );
  if (!media?.photoUri) return { status: 'missing' };
  return {
    status: 'found',
    id: place.id,
    imageUrl: media.photoUri,
    sourceUrl: photo.googleMapsUri,
    authors: photo.authorAttributions ?? [],
  };
}
