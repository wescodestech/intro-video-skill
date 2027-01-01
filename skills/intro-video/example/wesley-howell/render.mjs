import { chromium } from 'playwright-core'
import { mkdirSync, rmSync } from 'fs'
import { dirname, join } from 'path'
import { fileURLToPath } from 'url'

const __dirname = dirname(fileURLToPath(import.meta.url))
const framesDir = join(__dirname, 'frames')
const fps = 30
const duration = 90
const total = fps * duration

rmSync(framesDir, { recursive: true, force: true })
mkdirSync(framesDir, { recursive: true })

const browser = await chromium.launch({
  channel: 'chrome',
  headless: true,
  args: ['--hide-scrollbars', '--disable-gpu'],
})
const page = await browser.newPage({
  viewport: { width: 1920, height: 1080 },
  deviceScaleFactor: 1,
})

await page.goto('file://' + join(__dirname, 'film.html'), { waitUntil: 'networkidle' })
await page.waitForFunction(() => window.filmReady === true, null, { timeout: 30000 })

for (let i = 0; i < total; i++) {
  const t = i / fps
  await page.evaluate(async (time) => { await window.seek(time) }, t)
  const name = String(i).padStart(5, '0') + '.jpg'
  await page.screenshot({
    path: join(framesDir, name),
    type: 'jpeg',
    quality: 88,
  })
  if (i % 90 === 0) {
    console.log(`frame ${i}/${total} t=${t.toFixed(2)}s`)
  }
}

await browser.close()
console.log('done')
