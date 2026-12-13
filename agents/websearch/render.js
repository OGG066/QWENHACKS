// oi sayfa okuyucu: JavaScript ile yuklenen sayfalari gorunmez Chrome'da acip duz metnini verir.
// Kullanim: node render.js "https://..."  -> JSON {title, text}
// Pencere ACMAZ, Patron'un Chrome/Safari'sine DOKUNMAZ (ayri uygulama + ayri profil).
const puppeteer = require('puppeteer-core');
const { execFileSync } = require('child_process');
const path = require('path');

const url = (process.argv[2] || '').trim();
if (!/^https?:\/\//.test(url)) { console.log(JSON.stringify({ error: 'gecersiz adres' })); process.exit(0); }

function chromePath() {
  if (process.env.OI_CHROME) return process.env.OI_CHROME;
  try { return execFileSync(path.join(process.env.HOME, '.local/bin/ogg-browser'), ['bin']).toString().trim().split('\n')[0]; }
  catch { return '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'; }
}

(async () => {
  const browser = await puppeteer.launch({
    headless: true, executablePath: chromePath(), userDataDir: path.join(__dirname, 'profile'),
    args: ['--no-first-run', '--no-default-browser-check', '--disable-blink-features=AutomationControlled', '--lang=tr-TR'],
  });
  try {
    const page = await browser.newPage();
    await page.setUserAgent((await browser.userAgent()).replace('HeadlessChrome', 'Chrome'));
    await page.goto(url, { waitUntil: 'networkidle2', timeout: 45000 }).catch(() => {});
    await new Promise(r => setTimeout(r, 1500));
    const out = await page.evaluate(() => ({ title: document.title, text: document.body ? document.body.innerText : '' }));
    console.log(JSON.stringify(out));
  } finally { await browser.close(); }
})().catch(e => console.log(JSON.stringify({ error: e.message })));
