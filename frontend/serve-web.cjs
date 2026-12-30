// Preview the compiled Flutter web release on the origin allowed by the API.
const http = require('node:http');
const fs = require('node:fs');
const path = require('node:path');
const root = path.join(__dirname, 'build', 'web');
const types = {
  '.html': 'text/html; charset=utf-8', '.js': 'text/javascript',
  '.mjs': 'text/javascript', '.wasm': 'application/wasm',
  '.json': 'application/json', '.css': 'text/css', '.png': 'image/png',
  '.jpg': 'image/jpeg', '.svg': 'image/svg+xml', '.ico': 'image/x-icon',
  '.ttf': 'font/ttf', '.otf': 'font/otf', '.woff2': 'font/woff2',
};
const files = new Map();
function collect(dir) {
  for (const entry of fs.readdirSync(dir, {withFileTypes: true})) {
    const file = path.join(dir, entry.name);
    if (entry.isDirectory()) collect(file);
    if (entry.isFile()) files.set('/' + path.relative(root, file).split(path.sep).join('/'), file);
  }
}
collect(root);
http.createServer((req, res) => {
  if (!['GET', 'HEAD'].includes(req.method)) return res.writeHead(405).end();
  let route;
  try { route = decodeURIComponent(req.url.split('?')[0]); }
  catch { return res.writeHead(400).end(); }
  const file = files.get(route) || ((route === '/' || req.headers.accept?.includes('text/html')) && files.get('/index.html'));
  if (!file) return res.writeHead(404).end();
  res.setHeader('Content-Type', types[path.extname(file)] || 'application/octet-stream');
  res.setHeader('Cache-Control', 'no-cache');
  if (req.method === 'HEAD') return res.end();
  fs.createReadStream(file).on('error', () => res.destroy()).pipe(res);
}).listen(5173, 'localhost', () => console.log('Kasib web: http://localhost:5173/'));
