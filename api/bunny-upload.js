import 'dotenv/config';

const DEFAULT_STORAGE_ZONE = 'treebazzarphotoes';
const DEFAULT_STORAGE_HOST = 'storage.bunnycdn.com';
const DEFAULT_CDN_URL = 'https://treebazzarphotoes.b-cdn.net';
const MAX_UPLOAD_BYTES = 10 * 1024 * 1024;
const ALLOWED_PREFIXES = ['ads/', 'plants/', 'nurseries/'];

async function parseJsonBody(req) {
  if (req.body && typeof req.body === 'object') return req.body;
  if (typeof req.body === 'string') {
    try {
      return JSON.parse(req.body);
    } catch {
      return {};
    }
  }
  return new Promise((resolve, reject) => {
    let data = '';
    req.on('data', (chunk) => {
      data += chunk;
      if (data.length > MAX_UPLOAD_BYTES * 1.45) {
        reject(new Error('Payload too large'));
      }
    });
    req.on('end', () => {
      try {
        resolve(data ? JSON.parse(data) : {});
      } catch {
        resolve({});
      }
    });
    req.on('error', reject);
  });
}

function sendJson(res, statusCode, payload) {
  res.statusCode = statusCode;
  res.setHeader('Content-Type', 'application/json');
  res.end(JSON.stringify(payload));
}

function sanitizeStoragePath(rawPath) {
  if (typeof rawPath !== 'string') return null;
  const cleaned = rawPath.trim().replace(/^\/+/, '');
  if (!cleaned || cleaned.includes('..') || !/^[a-zA-Z0-9/_\-.]{3,200}$/.test(cleaned)) {
    return null;
  }
  if (!ALLOWED_PREFIXES.some((prefix) => cleaned.startsWith(prefix))) {
    return null;
  }
  return cleaned;
}

export default async function handler(req, res) {
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Access-Control-Allow-Methods', 'POST, OPTIONS');
  res.setHeader('Access-Control-Allow-Headers', 'Content-Type');

  if (req.method === 'OPTIONS') {
    res.statusCode = 200;
    return res.end();
  }

  if (req.method !== 'POST') {
    return sendJson(res, 405, { error: 'Method not allowed. Use POST.' });
  }

  const apiKey = (process.env.BUNNY_STORAGE_API_KEY || '').trim();
  if (!apiKey) {
    return sendJson(res, 500, { error: 'BUNNY_STORAGE_API_KEY is not configured on the server.' });
  }

  const storageZone = (process.env.BUNNY_STORAGE_ZONE || DEFAULT_STORAGE_ZONE).trim();
  const storageHost = (process.env.BUNNY_STORAGE_HOST || DEFAULT_STORAGE_HOST).trim();
  const cdnUrl = (process.env.BUNNY_CDN_URL || DEFAULT_CDN_URL).trim().replace(/\/+$/, '');

  try {
    const body = await parseJsonBody(req);
    const storagePath = sanitizeStoragePath(body?.path);
    if (!storagePath) {
      return sendJson(res, 400, { error: 'Invalid storage path. Must start with ads/, plants/, or nurseries/.' });
    }

    let base64 = typeof body?.dataBase64 === 'string' ? body.dataBase64.trim() : '';
    if (base64.includes(',')) {
      base64 = base64.slice(base64.indexOf(',') + 1);
    }
    if (!base64) {
      return sendJson(res, 400, { error: 'Missing image dataBase64.' });
    }

    const buffer = Buffer.from(base64, 'base64');
    if (buffer.length === 0 || buffer.length > MAX_UPLOAD_BYTES) {
      return sendJson(res, 400, { error: 'Invalid or oversized image payload.' });
    }

    const contentType =
      typeof body?.contentType === 'string' && body.contentType.startsWith('image/')
        ? body.contentType
        : 'image/jpeg';

    const uploadUrl = `https://${storageHost}/${storageZone}/${storagePath}`;
    const bunnyRes = await fetch(uploadUrl, {
      method: 'PUT',
      headers: {
        AccessKey: apiKey,
        'Content-Type': contentType,
      },
      body: buffer,
      signal: AbortSignal.timeout(15000),
    });

    if (!bunnyRes.ok) {
      const errText = await bunnyRes.text().catch(() => '');
      return sendJson(res, 502, {
        error: `Bunny.net upload failed (${bunnyRes.status})`,
        details: errText.slice(0, 200),
      });
    }

    return sendJson(res, 200, {
      ok: true,
      path: storagePath,
      url: `${cdnUrl}/${storagePath}`,
    });
  } catch (err) {
    return sendJson(res, 500, { error: err?.message || 'Unexpected error during Bunny.net upload.' });
  }
}
