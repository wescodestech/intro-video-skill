import { chromium } from 'playwright-core'
import { mkdirSync } from 'fs'
import { dirname, join } from 'path'
import { fileURLToPath } from 'url'

const __dirname = dirname(fileURLToPath(import.meta.url))
const out = join(__dirname, 'preview')
mkdirSync(out, { recursive: true })

const times = [0.4, 1.0, 1.7, 2.6, 3.4, 6.4, 9.8, 10.6, 11.6, 12.4, 20.0, 20.8, 21.6, 23.0, 27.4, 28.2, 32.0, 44.4, 45.4, 46.4, 54.0, 65.2, 66.2, 67.2, 74.4, 75.4, 76.4, 80.0, 86.0]

const browser = await chromium.launch({
  channel: 'chrome',
  headless: true,
  args: ['--hide-scrollbars'],
})
const page = await browser.newPage({
  viewport: { width: 1920, height: 1080 },
  deviceScaleFactor: 1,
})
await page.goto('file://' + join(__dirname, 'film.html'), { waitUntil: 'networkidle' })
await page.waitForFunction(() => window.filmReady === true, null, { timeout: 30000 })

for (const t of times) {
  await page.evaluate(async (time) => { await window.seek(time) }, t)
  await page.screenshot({ path: join(out, `t${String(t).replace('.', '_')}.png`) })
  console.log('preview', t)
}

await browser.close()
