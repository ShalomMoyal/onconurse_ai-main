import 'dotenv/config';
import crypto from 'node:crypto';
import express from 'express';
import cors from 'cors';
import helmet from 'helmet';
import rateLimit from 'express-rate-limit';
import OpenAI from 'openai';
import mammoth from 'mammoth';
import { extractText, getDocumentProxy } from 'unpdf';
import { clinicalInstructions } from './clinical_instructions.js';
import { extractionInstructions, drugSchema } from './extraction.js';

for (const name of ['GROQ_API_KEY', 'APP_ACCESS_KEY']) {
  if (!process.env[name]) throw new Error(`Missing required environment variable: ${name}`);
}
if (process.env.APP_ACCESS_KEY.length < 16) {
  throw new Error('APP_ACCESS_KEY must be at least 16 characters long');
}

const app = express();
// Groq exposes an OpenAI-compatible API, so the OpenAI SDK works as-is
// once it points at Groq's base URL with a Groq API key.
const client = new OpenAI({
  apiKey: process.env.GROQ_API_KEY,
  baseURL: 'https://api.groq.com/openai/v1',
});
const port = Number(process.env.PORT ?? 8787);
// Free-plan models (override in the environment if Groq retires them):
// a text model for chat/document text, a vision model for images.
const chatModel = process.env.GROQ_CHAT_MODEL ?? 'openai/gpt-oss-120b';
const visionModel = process.env.GROQ_VISION_MODEL ?? 'qwen/qwen3.8-27b';
const accessKey = Buffer.from(process.env.APP_ACCESS_KEY);
const allowedOrigins = (process.env.ALLOWED_ORIGINS ?? '')
  .split(',').map((s) => s.trim()).filter(Boolean);

const MAX_FILE_BYTES = 10 * 1024 * 1024;
const MIME_TYPES = new Set([
  'application/pdf',
  'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
  'image/jpeg',
  'image/png',
]);

app.set('trust proxy', 1);
app.use(helmet());
// Native mobile apps do not need CORS. Only listed web origins are allowed.
app.use(cors({ origin: allowedOrigins.length ? allowedOrigins : false }));
app.use(rateLimit({ windowMs: 60_000, limit: 30, standardHeaders: 'draft-7', legacyHeaders: false }));

app.get('/health', (_, response) => response.json({ status: 'ok', provider: 'groq' }));

function requireAccessKey(request, response, next) {
  const given = Buffer.from(String(request.get('x-api-key') ?? ''));
  if (given.length !== accessKey.length || !crypto.timingSafeEqual(given, accessKey)) {
    return response.status(401).json({ error: 'unauthorized' });
  }
  return next();
}
app.use('/v1', requireAccessKey);

// Larger body limit only for the extraction route; everything else stays small.
app.use('/v1/extract-drugs', express.json({ limit: '15mb' }));
app.use(express.json({ limit: '24kb' }));

app.post('/v1/chat', async (request, response, next) => {
  try {
    const message = request.body?.message;
    if (typeof message !== 'string' || message.trim().length === 0 || message.length > 6000) {
      return response.status(400).json({ error: 'message must be non-empty and at most 6000 characters' });
    }
    const result = await client.chat.completions.create({
      model: chatModel,
      messages: [
        { role: 'system', content: clinicalInstructions },
        { role: 'user', content: message.trim() },
      ],
    });
    return response.json({ answer: result.choices[0].message.content });
  } catch (error) {
    console.error('Groq API request failed.');
    next(error);
  }
});

const extractLimiter = rateLimit({ windowMs: 60_000, limit: 6, standardHeaders: 'draft-7', legacyHeaders: false });

const clip = (value, max = 1500) => (typeof value === 'string' ? value.trim().slice(0, max) : '');

function sanitizeDrugs(list) {
  const seen = new Set();
  const out = [];
  for (const item of Array.isArray(list) ? list : []) {
    const genericName = clip(item?.genericName, 120);
    const key = genericName.toLowerCase();
    if (!genericName || seen.has(key)) continue;
    seen.add(key);
    out.push({
      genericName,
      brandName: clip(item.brandName, 120),
      classification: clip(item.classification, 300),
      indications: clip(item.indications),
      nursingPoints: clip(item.nursingPoints),
      commonEffects: clip(item.commonEffects),
      seriousEffects: clip(item.seriousEffects),
      confidence: item.confidence === 'low' ? 'low' : 'high',
    });
    if (out.length >= 100) break;
  }
  return out;
}

app.post('/v1/extract-drugs', extractLimiter, async (request, response, next) => {
  try {
    const { filename, mimeType, dataBase64 } = request.body ?? {};
    if (typeof dataBase64 !== 'string' || !MIME_TYPES.has(mimeType)) {
      return response.status(400).json({ error: 'unsupported or missing file (use PDF, DOCX, JPG or PNG)' });
    }
    const buffer = Buffer.from(dataBase64, 'base64');
    if (buffer.length === 0) return response.status(400).json({ error: 'empty file' });
    if (buffer.length > MAX_FILE_BYTES) return response.status(413).json({ error: 'file is larger than 10MB' });

    let content;
    let model = chatModel;
    // Strict structured outputs are guaranteed on the text model;
    // the vision model gets best-effort schema compliance, and the
    // result is sanitized below either way.
    let strict = true;
    if (mimeType.startsWith('image/')) {
      model = visionModel;
      strict = false;
      content = [
        { type: 'text', text: 'Extract the medications from this image.' },
        { type: 'image_url', image_url: { url: `data:${mimeType};base64,${dataBase64}` } },
      ];
    } else {
      // Groq does not accept PDF/DOCX file inputs, so extract the text
      // on the server first and send it as plain text.
      let text;
      if (mimeType === 'application/pdf') {
        const pdf = await getDocumentProxy(new Uint8Array(buffer));
        ({ text } = await extractText(pdf, { mergePages: true }));
      } else {
        ({ value: text } = await mammoth.extractRawText({ buffer }));
      }
      if (!text?.trim()) {
        return response.status(422).json({
          error: 'no extractable text found in the document (a scanned PDF should be uploaded as an image)',
        });
      }
      content = `Extract the medications from this document text:\n\n${text.slice(0, 60_000)}`;
    }

    const result = await client.chat.completions.create({
      model,
      messages: [
        { role: 'system', content: extractionInstructions },
        { role: 'user', content },
      ],
      response_format: {
        type: 'json_schema',
        json_schema: { name: 'drug_list', strict, schema: drugSchema },
      },
    });
    const message = result.choices[0].message;
    if (message.refusal || !message.content) {
      return response.status(422).json({ error: 'the model could not process this document' });
    }
    return response.json({ drugs: sanitizeDrugs(JSON.parse(message.content).drugs) });
  } catch (error) {
    console.error('Drug extraction failed.');
    next(error);
  }
});

app.use((error, _request, response, _next) => {
  console.error('AI gateway request failed.');
  const status = error?.type === 'entity.too.large' ? 413 : error?.status === 429 ? 429 : 502;
  const message = status === 413 ? 'request too large'
    : status === 429 ? 'free AI quota reached, try again later'
    : 'AI service unavailable';
  response.status(status).json({ error: message });
});

// On Vercel the app runs as a serverless function (see server/api/index.js),
// so only listen on a port when running as a regular server (local/Render).
if (!process.env.VERCEL) {
  app.listen(port, '0.0.0.0', () => console.log(`OncoNurse AI gateway listening on port ${port}`));
}

export default app;
