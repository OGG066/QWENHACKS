// oi web aramasi: gorunmez (headless) Chrome for Testing ile Bing -> DuckDuckGo yedekli.
// Kullanim: node search.js "sorgu"  -> JSON [{title,url,snippet}]
// Pencere ACMAZ, Patron'un Chrome/Safari'sine DOKUNMAZ (ayri uygulama + ayri profil).
const puppeteer = require('puppeteer-core');
const { execFileSync } = require('child_process');
const path = require('path');

const q = process.argv.slice(2).join(' ').trim();
if (!q) { console.log('[]'); process.exit(0); }

function chromePath() {
  if (process.env.OI_CHROME) return process.env.OI_CHROME;
  try { return execFileSync(path.join(process.env.HOME, '.local/bin/ogg-browser'), ['bin']).toString().trim().split('\n')[0]; }
  catch { return '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'; }
}

const ENGINES = [
  { name: 'bing', url: s => `https://www.bing.com/search?q=${encodeURIComponent(s)}`,
    wait: 'li.b_algo',
    extract: () => [...document.querySelectorAll('li.b_algo')].map(li => {
      const l = li.querySelector('h2 a'); const s = li.querySelector('.b_caption p, p');
      let u = l ? l.href : '';
      try { const p = new URL(u).searchParams.get('u'); if (p && p.startsWith('a1')) u = atob(p.slice(2).replace(/-/g, '+').replace(/_/g, '/')); } catch {}
      return l ? { title: l.innerText.trim(), url: u, snippet: s ? s.innerText.trim() : '' } : null;
    }).filter(Boolean) },
  { name: 'duckduckgo', url: s => `https://duckduckgo.com/?q=${encodeURIComponent(s)}&kl=wt-wt&ia=web`,
    wait: 'article[data-testid="result"], [data-testid="result"]',
    extract: () => [...document.querySelectorAll('article[data-testid="result"]')].map(a => {
      const l = a.querySelector('a[data-testid="result-title-a"]');
      const s = a.querySelector('[data-result="snippet"], div[data-testid="result-snippet"]');
      return l ? { title: l.innerText.trim(), url: l.href, snippet: s ? s.innerText.trim() : '' } : null;
    }).filter(Boolean) },
];

(async () => {
  const browser = await puppeteer.launch({
    headless: true, executablePath: chromePath(),
    userDataDir: path.join(__dirname, 'profile'),
    args: ['--no-first-run', '--no-default-browser-check', '--disable-blink-features=AutomationControlled', '--lang=tr-TR'],
  });
  let out = [], used = '';
  try {
    const page = await browser.newPage();
    const ua = (await browser.userAgent()).replace('HeadlessChrome', 'Chrome');
    await page.setUserAgent(ua);
    await page.setExtraHTTPHeaders({ 'Accept-Language': 'tr-TR,tr;q=0.9,en;q=0.8' });
    for (const e of ENGINES) {
      try {
        await page.goto(e.url(q), { waitUntil: 'domcontentloaded', timeout: 25000 });
        await page.waitForSelector(e.wait, { timeout: 12000 });
        out = (await page.evaluate(e.extract)).filter(r => r.url && /^https?:/.test(r.url)).slice(0, 8);
        if (out.length) { used = e.name; break; }
      } catch (err) { /* sonraki motora gec */ }
    }
  } finally { await browser.close(); }
  console.log(JSON.stringify({ engine: used, results: out }));
})().catch(e => { console.log(JSON.stringify({ engine: '', results: [], error: e.message })); });
