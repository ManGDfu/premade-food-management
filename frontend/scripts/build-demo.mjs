import { readFile, writeFile } from 'node:fs/promises'
import { fileURLToPath } from 'node:url'
import react from '@vitejs/plugin-react'
import { build } from 'vite'

const frontend = fileURLToPath(new URL('../', import.meta.url))
const project = new URL('../../', import.meta.url)

const result = await build({
  configFile: false,
  root: frontend,
  mode: 'demo',
  publicDir: false,
  define: { 'process.env.NODE_ENV': JSON.stringify('production') },
  plugins: [react()],
  build: {
    write: false,
    license: { fileName: 'THIRD-PARTY-NOTICES.md' },
    lib: {
      entry: fileURLToPath(new URL('../src/main.tsx', import.meta.url)),
      name: 'PremadeFoodDemo',
      formats: ['iife'],
      fileName: () => 'demo.js',
      cssFileName: 'demo',
    },
  },
})

const output = [result].flat().flatMap((bundle) => bundle.output)

const source = (name) => {
  const item = output.find((entry) => entry.fileName === name)
  if (!item) throw new Error(`Missing demo build output: ${name} (${output.map((entry) => entry.fileName).join(', ')})`)
  return item.type === 'chunk' ? item.code : String(item.source)
}

const favicon = (await readFile(new URL('../public/favicon.svg', import.meta.url))).toString('base64')
const styles = source('demo.css').replace(/<\/style/gi, '<\\/style')
const script = source('demo.js').replace(/<\/script/gi, '<\\/script')
const license = await readFile(new URL('LICENSE', project), 'utf8')
const notices = (license + '\n\n' + source('THIRD-PARTY-NOTICES.md')).replace(/<\/script/gi, '<\\/script')
const html = `<!doctype html>
<html lang="zh-CN">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <link rel="icon" type="image/svg+xml" href="data:image/svg+xml;base64,${favicon}">
  <title>预制菜供应链管理系统 · 离线演示</title>
  <style>${styles}</style>
</head>
<body>
  <div id="root"></div>
  <noscript>请启用 JavaScript 后打开演示。</noscript>
  <script type="text/plain" id="third-party-notices">${notices}</script>
  <script>${script}</script>
</body>
</html>
`

await writeFile(new URL('index.html', project), html.replace(/\r\n/g, '\n'))
await writeFile(new URL('THIRD-PARTY-NOTICES.md', project), source('THIRD-PARTY-NOTICES.md').replace(/\r\n/g, '\n'))
console.log('Built the standalone index.html and its third-party notices.')
