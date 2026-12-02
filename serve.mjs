// Minimal local server for the Evernote to Google Docs tool.
// No dependencies. Serves index.html and a config.js generated from .env
// (falls back to .env.example). Only these two URLs are served.
// Port 5173 matches the redirect URI registered in Google Cloud for OAuth.

import { createServer } from 'node:http';
import { readFileSync } from 'node:fs';
import { readFile } from 'node:fs/promises';
import { existsSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = dirname(fileURLToPath(import.meta.url));
const port = Number(process.env.PORT) || 5173;

function parseEnvFile(file) {
  const values = {};
  for (const line of readFileSync(file, 'utf8').split(/\r?\n/)) {
    const match = line.match(/^\s*([A-Z_][A-Z0-9_]*)\s*=\s*(.*?)\s*$/);
    if (match) values[match[1]] = match[2].replace(/^["']|["']$/g, '');
  }
  return values;
}

const envFile = existsSync(join(root, '.env')) ? '.env' : '.env.example';
const env = parseEnvFile(join(root, envFile));

const configJs = `// Generated at startup from ${envFile} by serve.mjs. Edit .env instead.
window.__APP_PASSWORD = ${JSON.stringify(env.APP_PASSWORD || '')};
window.__GOOGLE_CLIENT_ID = ${JSON.stringify(env.GOOGLE_CLIENT_ID || '')};
`;

const server = createServer(async (req, res) => {
  const { pathname } = new URL(req.url, 'http://localhost');
  const headOnly = req.method === 'HEAD';

  if (req.method !== 'GET' && !headOnly) {
    res.writeHead(405, { Allow: 'GET, HEAD' }).end();
    return;
  }

  try {
    if (pathname === '/' || pathname === '/index.html') {
      const body = await readFile(join(root, 'index.html'));
      res.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8', 'Cache-Control': 'no-store' });
      res.end(headOnly ? undefined : body);
    } else if (pathname === '/config.js') {
      res.writeHead(200, { 'Content-Type': 'application/javascript; charset=utf-8', 'Cache-Control': 'no-store' });
      res.end(headOnly ? undefined : configJs);
    } else {
      res.writeHead(404, { 'Content-Type': 'text/plain; charset=utf-8' }).end('Not found');
    }
  } catch (err) {
    console.error(err);
    res.writeHead(500, { 'Content-Type': 'text/plain; charset=utf-8' }).end('Server error');
  }
});

server.listen(port, '127.0.0.1', () => {
  console.log(`Evernote to Google Docs running at http://localhost:${port}`);
});
