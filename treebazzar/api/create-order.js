const Razorpay = require('razorpay');
const https = require('https');

function setCorsHeaders(res) {
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Access-Control-Allow-Methods', 'POST, OPTIONS');
  res.setHeader('Access-Control-Allow-Headers', 'Content-Type, Authorization');
}

function sendJson(res, statusCode, payload) {
  res.statusCode = statusCode;
  res.setHeader('Content-Type', 'application/json');
  res.end(JSON.stringify(payload));
}

function createOrderDirect(keyId, keySecret, amount, currency, receipt) {
  return new Promise((resolve, reject) => {
    const auth = Buffer.from(`${keyId}:${keySecret}`).toString('base64');
    const data = JSON.stringify({ amount, currency, receipt });

    const req = https.request('https://api.razorpay.com/v1/orders', {
      method: 'POST',
      headers: {
        'Authorization': `Basic ${auth}`,
        'Content-Type': 'application/json',
        'Content-Length': Buffer.byteLength(data),
      },
      rejectUnauthorized: process.env.NODE_ENV === 'production',
    }, (res) => {
      let body = '';
      res.on('data', chunk => body += chunk);
      res.on('end', () => {
        try {
          const parsed = JSON.parse(body);
          if (res.statusCode >= 200 && res.statusCode < 300) {
            resolve(parsed);
          } else {
            const err = new Error(parsed?.error?.description || parsed?.message || 'Razorpay order creation failed');
            err.statusCode = res.statusCode;
            reject(err);
          }
        } catch (e) {
          reject(e);
        }
      });
    });

    req.on('error', reject);
    req.write(data);
    req.end();
  });
}

module.exports = async function handler(req, res) {
  setCorsHeaders(res);

  if (req.method === 'OPTIONS') {
    res.statusCode = 204;
    return res.end();
  }

  if (req.method !== 'POST') {
    return sendJson(res, 405, { error: 'Method not allowed. Use POST.' });
  }

  const keyId = process.env.RAZORPAY_KEY_ID;
  const keySecret = process.env.RAZORPAY_KEY_SECRET;

  if (!keyId || !keySecret) {
    return sendJson(res, 401, {
      error: 'Razorpay credentials are not configured on the server.',
    });
  }

  try {
    const body = typeof req.body === 'string' ? JSON.parse(req.body) : req.body || {};
    const amount = Number(body.amount);
    const currency = (body.currency || 'INR').toString().toUpperCase();
    const receipt = (body.receipt || `rcpt_${Date.now()}`).toString().slice(0, 40);

    if (!Number.isFinite(amount) || Math.round(amount) < 100) {
      return sendJson(res, 400, {
        error: 'Invalid amount. Minimum amount is 100 paise (INR 1.00).',
      });
    }

    let order;
    try {
      const razorpay = new Razorpay({
        key_id: keyId,
        key_secret: keySecret,
      });

      order = await razorpay.orders.create({
        amount: Math.round(amount),
        currency,
        receipt,
      });
    } catch (sdkErr) {
      // Fallback to direct HTTPS call in case of TLS/network library issues
      order = await createOrderDirect(keyId, keySecret, Math.round(amount), currency, receipt);
    }

    return sendJson(res, 200, {
      order_id: order.id,
      amount: order.amount,
      currency: order.currency,
    });
  } catch (err) {
    const statusCode = err?.statusCode === 401 ? 401 : 500;
    const message =
      err?.error?.description || err?.message || 'Failed to create Razorpay order.';
    return sendJson(res, statusCode, { error: message });
  }
};
