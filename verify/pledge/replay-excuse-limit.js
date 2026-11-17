const { chromium } = require('playwright');
(async () => {
  const b = await chromium.launch(); const p = await b.newPage({ viewport: { width: 390, height: 844 }, isMobile: true, hasTouch: true });
  const errs = []; p.on('pageerror', e => errs.push(e.message));
  await p.goto('' + (process.env.BASE || 'http://127.0.0.1:8898') + '/index.html', { waitUntil: 'networkidle' });
  await p.evaluate(() => {
    const k = d => d.getFullYear() + '-' + String(d.getMonth() + 1).padStart(2, '0') + '-' + String(d.getDate()).padStart(2, '0');
    const S = { v: 1, offset: 0, draft: null, ui: { tab: 'today' }, history: [] };
    S.goal = { id: 1, type: 'custom', name: '每天背单词', pte: null, tpl: null, start: k(new Date()),
      plans: [{ fromWeek: 0, plan: { days: [0,1,2,3,4,5,6], time: '20:00', tasks: [{ code: null, name: '背单词', qty: 20, unit: '个', mins: 10 }] } }],
      stake: 100, mode: 'normal', pay: 'card', charity: 'amaze', fee: 29, days: {}, ledger: [], appealsUsed: 0, finished: null };
    localStorage.setItem('enoogh_v1', JSON.stringify(S));
  });
  await p.reload({ waitUntil: 'networkidle' });
  const log = [];
  for (let i = 1; i <= 4; i++) {
    const btn = p.locator('#excuseToday');
    if (!(await btn.count())) { log.push(`第 ${i} 天：没有“报备”按钮`); }
    else {
      log.push(`第 ${i} 天：按钮文字「${(await btn.innerText()).trim()}」`);
      await btn.click(); await p.locator('#reason').fill('生病了'); await p.locator('#sendAppeal').click(); await p.waitForTimeout(300);
    }
    await p.screenshot({ path: `enoogh-day${i}.png` });
    const nx = p.locator('#demoNext');
    await nx.click();
    await p.waitForTimeout(300);
  }
  const g = await p.evaluate(() => { const S = JSON.parse(localStorage.getItem('enoogh_v1')); return { used: S.goal.appealsUsed, excused: Object.values(S.goal.days).filter(r => r.excused).length, ledger: S.goal.ledger }; });
  console.log(log.join('\n')); console.log('结果', JSON.stringify(g)); console.log('ERR', errs);
  await b.close();
})();
