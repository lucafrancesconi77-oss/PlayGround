#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CAPTURE_URL="${CAPTURE_URL:?Set CAPTURE_URL to the exact preview URL}"
CAPTURE_DIR="${CAPTURE_DIR:?Set CAPTURE_DIR to the evidence output directory}"

run() { /usr/bin/time -p "$@"; }

if [[ "$CAPTURE_DIR" == "$PROJECT_DIR" || "$CAPTURE_DIR" == "$PROJECT_DIR/"* ]]; then
  echo 'CAPTURE_DIR must be outside the project source tree.' >&2
  exit 1
fi
run mkdir -p "$CAPTURE_DIR"
run node --input-type=commonjs - "$CAPTURE_URL" "$CAPTURE_DIR" <<'NODE'
const fs = require('node:fs');
const path = require('node:path');
const { createRequire } = require('node:module');
const { performance } = require('node:perf_hooks');

(async () => {
  const [url, output] = process.argv.slice(2);
  let parsed;
  try { parsed = new URL(url); } catch { throw Object.assign(new Error('CAPTURE_URL is not a valid absolute URL.'), { exitCode: 1 }); }
  if (!['http:', 'https:'].includes(parsed.protocol)) throw Object.assign(new Error('CAPTURE_URL must use HTTP or HTTPS.'), { exitCode: 1 });

  const runtime = path.join(process.env.HOME, '.local/share/omgithub-playwright');
  let chromium, config;
  try {
    const require = createRequire(path.join(runtime, 'package.json'));
    ({ chromium } = require('playwright'));
    config = JSON.parse(fs.readFileSync(path.join(runtime, process.platform === 'darwin' ? 'metal.json' : 'linux.json'), 'utf8'));
  } catch (error) {
    throw Object.assign(new Error(`Browser setup is unavailable: ${error.message}`), { exitCode: 75 });
  }
  if (process.platform === 'linux') {
    try { process.env.DISPLAY ||= ':' + fs.readFileSync(path.join(runtime, 'display'), 'utf8').trim(); }
    catch (error) { throw Object.assign(new Error(`Browser display is unavailable: ${error.message}`), { exitCode: 75 }); }
  }

  let browser;
  let exitCode = 0;
  try {
    const launchAt = performance.now();
    browser = await chromium.launch({ ...config.browser.launchOptions, timeout: 30000 }).catch(error => {
      throw Object.assign(new Error(`Could not launch capture browser: ${error.message}`), { exitCode: 75 });
    });
    console.log(`Timing browser launch: ${((performance.now() - launchAt) / 1000).toFixed(2)}s`);

    for (const [name, width, height] of [['desktop', 1280, 800], ['mobile', 390, 844]]) {
      const captureAt = performance.now();
      const page = await browser.newPage({ viewport: { width, height }, deviceScaleFactor: 1 });
      page.setDefaultTimeout(20000);
      const pageErrors = [];
      page.on('pageerror', error => pageErrors.push(error.message));
      page.on('console', message => { if (message.type() === 'error') pageErrors.push(message.text()); });
      let response;
      try {
        response = await page.goto(url, { waitUntil: 'load', timeout: 45000 });
      } catch (error) {
        await page.close().catch(() => {});
        throw Object.assign(new Error(`Temporary navigation failure for ${url}: ${error.message}`), { exitCode: 75 });
      }
      if (!response || !response.ok()) {
        const status = response?.status();
        await page.close().catch(() => {});
        const temporary = !status || [408, 429, 500, 502, 503, 504].includes(status);
        throw Object.assign(new Error(`Preview returned HTTP ${status || 'no response'} for ${url}`), { exitCode: temporary ? 75 : 1 });
      }
      try {
        await page.locator('#gameCanvas').waitFor({ state: 'visible', timeout: 15000 });
        await page.waitForFunction(() => document.fonts.status === 'loaded' && document.querySelector('#gameCanvas')?.dataset.ready === 'true', null, { timeout: 15000 });
        await page.locator('.brand').waitFor({ state: 'visible', timeout: 10000 });
        await page.waitForTimeout(650);
        const rendered = await page.locator('#gameCanvas').evaluate(canvas => {
          const context = canvas.getContext('2d');
          if (!context || canvas.width < 2 || canvas.height < 2) return false;
          const pixels = context.getImageData(0, 0, canvas.width, canvas.height).data;
          for (let i = 3; i < pixels.length; i += 4) if (pixels[i] > 0) return true;
          return false;
        });
        if (!rendered) throw new Error('The game canvas is present but has not rendered any visible pixels.');
        if (pageErrors.length) throw new Error(`Browser rendering error: ${pageErrors.join('; ')}`);
        await page.screenshot({ path: path.join(output, `final-${name}.png`), timeout: 30000 });
      } catch (error) {
        if (error.exitCode) throw error;
        throw Object.assign(new Error(`The app did not render correctly in ${name} view: ${error.message}`), { exitCode: 1 });
      } finally {
        await page.close().catch(() => {});
      }
      console.log(`Capture ${name} ${width}x${height}: ${((performance.now() - captureAt) / 1000).toFixed(2)}s`);
    }
  } catch (error) {
    exitCode = error.exitCode || 1;
    console.error(error.message || error);
  } finally {
    if (browser) {
      try { await browser.close(); }
      catch (error) { console.error(`Browser cleanup failed: ${error.message}`); exitCode ||= 75; }
    }
  }
  process.exitCode = exitCode;
})().catch(error => { console.error(error.message || error); process.exitCode = error.exitCode || 1; });
NODE
