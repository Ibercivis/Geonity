import http from 'node:http'
import fs from 'node:fs/promises'
import path from 'node:path'

// Immutable local assets only: no backend/media proxy or write handler.
export async function serve(buildPath) {
  const build = path.resolve(buildPath)
  const server = http.createServer(async (req, res) => {
    try {
      const url = new URL(req.url, 'http://localhost')
      if (req.method !== 'GET' || /^\/(api|api-proxy|media-proxy)\//.test(url.pathname)) { res.writeHead(403); return res.end() }
      let file = path.resolve(build, '.' + decodeURIComponent(url.pathname))
      if (!file.startsWith(build + path.sep)) file = path.join(build, 'index.html')
      if (!(await fs.stat(file).catch(() => null))?.isFile()) file = path.join(build, 'index.html')
      res.setHeader('Content-Type', ({ '.js':'text/javascript', '.css':'text/css', '.svg':'image/svg+xml', '.png':'image/png', '.webp':'image/webp' })[path.extname(file)] ?? 'text/html')
      res.end(await fs.readFile(file))
    } catch { res.writeHead(500); res.end() }
  })
  await new Promise(resolve => server.listen(0, '127.0.0.1', resolve))
  return { server, origin: `http://127.0.0.1:${server.address().port}` }
}
