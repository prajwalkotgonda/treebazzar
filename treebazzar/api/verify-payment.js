const crypto = require('crypto');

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

module.exports = async function handler(req, res) {
  setCorsHeaders(res);

  if (req.method === 'OPTIONS') {
    res.statusCode = 204;
    return res.end();
  }

  if (req.method !== 'POST') {
    return sendJson(res, 405, { error: 'Method not allowed. Use POST.' });
  }

  const keySecret = process.env.RAZORPAY_KEY_SECRET;
  if (!keySecret) {
    return sendJson(res, 500, {
      error: 'RAZORPAY_KEY_SECRET is not configured on the server.',
    });
  }

  try {
    const body = typeof req.body === 'string' ? JSON.parse(req.body) : req.body || {};
    const orderId = body.razorpay_order_id?.toString().trim();
    const paymentId = body.razorpay_payment_id?.toString().trim();
    const signature = body.razorpay_signature?.toString().trim();

    if (!orderId || !paymentId || !signature) {
      return sendJson(res, 400, {
        verified: false,
        error: 'Missing required fields: razorpay_order_id, razorpay_payment_id, razorpay_signature.',
      });
    }

    const expectedSignature = crypto
      .createHmac('sha256', keySecret)
      .update(`${orderId}|${paymentId}`)
      .digest('hex');

    const expectedBuf = Buffer.from(expectedSignature, 'utf8');
    const receivedBuf = Buffer.from(signature, 'utf8');

    const isValid =
      expectedBuf.length === receivedBuf.length &&
      crypto.timingSafeEqual(expectedBuf, receivedBuf);

    if (!isValid) {
      return sendJson(res, 400, {
        verified: false,
        error: 'Payment signature verification failed.',
      });
    }

    return sendJson(res, 200, {
      verified: true,
      order_id: orderId,
      payment_id: paymentId,
    });
  } catch (err) {
    return sendJson(res, 400, {
      verified: false,
      error: err?.message || 'Invalid request payload.',
    });
  }
};
