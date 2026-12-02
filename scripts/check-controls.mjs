// Run with the Vite dev server running and extension dependencies installed:
// node scripts/check-controls.mjs [http://127.0.0.1:1420]
import assert from 'node:assert/strict';
import { createRequire } from 'node:module';
const require = createRequire(new URL('../extension/package.json', import.meta.url));
const { chromium } = require('playwright');
const base = process.argv[2] ?? 'http://127.0.0.1:1420';
const browser = await chromium.launch({ channel: 'msedge', headless: true });
try {
  for (const language of ['en', 'vi']) {
    for (const theme of ['light', 'dark']) {
      const page = await browser.newPage({ viewport: { width: 600, height: 440 } });
      const errors = [];
      page.on('pageerror', e => errors.push(e.message));
      await page.goto(`${base}/?lang=${language}&theme=${theme}#/capture/zip`);
      // Remove the browser-only wallpaper so geometry matches a native WebView.
      await page.addStyleTag({ content: '.preview-desktop{display:block}.preview-window{width:100%!important;height:100%!important}' });
      const category = page.locator('.prism-select').first();
      await category.waitFor();
      await page.waitForFunction(() => document.querySelector('.prism-select .input__value')?.textContent?.trim());
      const layout = await category.evaluate(el => {
        const r = el.getBoundingClientRect();
        return { direction: getComputedStyle(el).flexDirection,
          inside: [...el.children].every(c => {
            const b = c.getBoundingClientRect();
            return b.width > 0 && b.height > 0 && b.top >= r.top && b.bottom <= r.bottom && b.left >= r.left && b.right <= r.right;
          }) };
      });
      assert.equal(layout.direction, 'row');
      assert(layout.inside, 'Select text and icons must fit inside the control');
      for (const badge of await page.locator('.prism-badge').all()) {
        assert((await badge.boundingBox()).height <= 20, 'Badge must stay compact');
      }
      const footer = await page.locator('.dialog__footer').boundingBox();
      assert(footer.y + footer.height <= 440, 'Actions must remain visible at the native window size');
      await category.click();
      const menu = page.getByRole('menu');
      await menu.waitFor();
      assert((await menu.boundingBox()).width < 400);
      await page.keyboard.press('Escape');
      await menu.waitFor({ state: 'detached' });
      assert.deepEqual(errors, [], 'Capture dialog must render without React errors');
      console.log(`PASS: capture controls, ${language}, ${theme}, 600x440`);
      await page.close();
    }
  }
} finally {
  await browser.close();
}
