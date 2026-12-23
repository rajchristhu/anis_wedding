// Renders invitation.html to pdf/Venkatesh_Shynica_Wedding_Invitation.pdf.
//
// Usage (from the repository root):
//   node tool/invitation_pdf/build_pdf.js [website-url]
// Passing the live website URL adds an "Open the website" button to the
// RSVP page.
const path = require('path');
const { chromium } = require('playwright');

(async () => {
  const site = process.argv[2] || '';
  const html = path.join(__dirname, 'invitation.html');
  const out = path.join(__dirname, '..', '..', 'pdf', 'Venkatesh_Shynica_Wedding_Invitation.pdf');
  const browser = await chromium.launch();
  const page = await browser.newPage();
  const url = 'file://' + html + (site ? '?site=' + encodeURIComponent(site) : '');
  await page.goto(url, { waitUntil: 'load' });
  await page.waitForFunction(() => document.body.dataset.ready === '1');
  await page.evaluate(() => document.fonts.ready);
  await page.pdf({ path: out, preferCSSPageSize: true, printBackground: true });
  await browser.close();
  console.log('Wrote ' + out);
})();
