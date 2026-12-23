// Builds the site's images: the save-the-date picture (from couple_photo.webp)
// with its PDF and link-preview copies, and the V&S app icons and favicon
// drawn by artwork.html.
//
// Usage (from the repository root): node tool/artwork/render.js
// Needs Playwright with Chromium, and python3 with Pillow for WebP/JPEG.
const path = require('path');
const { execFileSync } = require('child_process');
const { chromium } = require('playwright');

const root = path.join(__dirname, '..', '..');
const tmp = require('os').tmpdir();

(async () => {
  const browser = await chromium.launch();
  async function shot(kind, w, h, file) {
    const page = await browser.newPage({ viewport: { width: w, height: h } });
    await page.goto('file://' + path.join(__dirname, 'artwork.html') + '?kind=' + kind);
    await page.waitForFunction(() => document.body.dataset.ready === '1');
    await page.locator('#art').screenshot({ path: file });
    await page.close();
  }
  const card = path.join(__dirname, 'couple_photo.webp');
  const icon = path.join(tmp, 'icon.png');
  const mask = path.join(tmp, 'maskable.png');
  await shot('icon', 512, 512, icon);
  await shot('maskable', 512, 512, mask);
  await browser.close();

  const py = `
import sys
from PIL import Image
card, icon, mask, root = sys.argv[1:5]
c = Image.open(card).convert('RGB')
c.save(root + '/assets/images/save_the_date.webp', quality=88, method=6)
c.save(root + '/tool/invitation_pdf/save_the_date.jpg', quality=86)
c.resize((600, round(600 * c.height / c.width)), Image.LANCZOS).save(root + '/web/og-image.jpg', quality=85)
i = Image.open(icon).convert('RGB')
i.save(root + '/web/icons/Icon-512.png', optimize=True)
i.resize((192, 192), Image.LANCZOS).save(root + '/web/icons/Icon-192.png', optimize=True)
i.resize((64, 64), Image.LANCZOS).save(root + '/web/favicon.png', optimize=True)
m = Image.open(mask).convert('RGB')
m.save(root + '/web/icons/Icon-maskable-512.png', optimize=True)
m.resize((192, 192), Image.LANCZOS).save(root + '/web/icons/Icon-maskable-192.png', optimize=True)
`;
  execFileSync('python3', ['-c', py, card, icon, mask, root], { stdio: 'inherit' });
  console.log('Artwork written.');
})();
