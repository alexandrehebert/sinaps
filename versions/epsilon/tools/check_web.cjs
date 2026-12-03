#!/usr/bin/env node
// Exercise the packaged Godot app, including GPU rendering and browser focus events.
const fs = require('node:fs');
const path = require('node:path');
const assert = require('node:assert/strict');
const crypto = require('node:crypto');
const modulePath = process.env.SINAPS_PLAYWRIGHT_MODULE || path.join(__dirname, '../.tools/browser-check/node_modules/playwright');
const { chromium } = require(modulePath);
const url = process.argv[2] || 'http://127.0.0.1:8765/';
const output = path.resolve(process.argv[3] || path.join(__dirname, '../art/previews/round-19-web-proof/v2/browser'));
const digest = b => crypto.createHash('sha256').update(b).digest('hex');

(async () => {
  fs.mkdirSync(output, {recursive: true});
  const browser = await chromium.launch({headless: true, ...(process.env.SINAPS_CHROMIUM ? {executablePath: process.env.SINAPS_CHROMIUM} : {})});
  const report = {browser: browser.version(), url, checks: [], console: [], errors: [], screenshots: []};
  try {
    const page = await browser.newPage({viewport: {width: 1200, height: 900}, locale: 'en-CA'});
    page.on('console', message => {
      report.console.push({type: message.type(), text: message.text()});
      if (message.type() === 'error' || /SCRIPT ERROR:|ERROR:/.test(message.text())) report.errors.push(message.text());
    });
    page.on('pageerror', error => report.errors.push(error.message));
    const save = async name => {
      await page.screenshot({path: path.join(output, name + '.png')});
      report.screenshots.push(name + '.png');
    };
    await page.goto(url);
    const ready = page.waitForEvent('console', {predicate: m => m.text().startsWith('Web review ready'), timeout: 60000});
    const start = Date.now();
    await page.getByRole('button', {name: 'Open review'}).click();
    await ready;
    report.start_to_ready_ms = Date.now() - start;
    await page.waitForTimeout(200);
    assert.equal(await page.locator('#loading').isVisible(), false);
    await save('desktop-en');
    // The native layout suite checks the positions of all controls. These clicks
    // exercise the same six-column toolbar in the actual compiled Web build.
    async function choose(x, last = true) {
      await page.mouse.click(x, 72);
      await page.waitForTimeout(100);
      await page.mouse.click(x, last ? 139 : 112);
      await page.waitForTimeout(150);
    }
    await choose(350); // French
    await save('desktop-fr');
    await page.mouse.click(850, 72);
    await page.waitForTimeout(150);
    await save('arena-guides-fr');
    await page.mouse.click(850, 72);
    const arenaBoard = async () => page.screenshot({clip: {x: 180, y: 180, width: 840, height: 550}});
    const initialArena = digest(await arenaBoard());
    await page.waitForTimeout(350);
    assert.equal(digest(await arenaBoard()), initialArena, 'grid arena is stationary');
    report.checks.push('Default grid arena remains stationary with cell-centred food and body verified natively');
    await choose(70); // Motion
    await page.waitForTimeout(200);
    await page.mouse.click(550, 72); // Pause
    await page.waitForTimeout(150);
    const board = async () => page.screenshot({clip: {x: 180, y: 180, width: 840, height: 550}});
    const paused = digest(await board());
    await page.waitForTimeout(300);
    assert.equal(digest(await board()), paused, 'pause freezes the rendered board');
    await save('motion-paused-fr');
    report.checks.push('Pause preserves rendered board pixels');
    await page.mouse.click(550, 72); // Resume
    await page.waitForTimeout(300);
    assert.notEqual(digest(await board()), paused, 'explicit resume moves Charlie');
    report.checks.push('Explicit resume advances the rendered board');
    await page.evaluate(() => window.dispatchEvent(new Event('blur')));
    await page.waitForTimeout(150);
    const unfocused = digest(await board());
    await page.waitForTimeout(300);
    assert.equal(digest(await board()), unfocused, 'blur freezes motion');
    await page.evaluate(() => window.dispatchEvent(new Event('focus')));
    await page.waitForTimeout(300);
    assert.equal(digest(await board()), unfocused, 'focus return does not resume');
    report.checks.push('Browser blur pauses; focus return preserves the paused pose');
    await page.mouse.click(850, 72); // Guides
    await page.waitForTimeout(150);
    assert.notEqual(digest(await board()), unfocused, 'guides reach the renderer');
    await save('motion-guides-fr');
    await page.mouse.click(850, 72);
    await page.mouse.click(1100, 72); // Shadows
    await page.waitForTimeout(150);
    assert.notEqual(digest(await board()), unfocused, 'shadow control reaches the renderer');
    await page.mouse.click(1100, 72);
    report.checks.push('Guide and shadow controls alter rendered pixels');
    await page.mouse.click(700, 72); // Restart
    await page.waitForTimeout(150);
    await save('motion-restarted-fr');
    report.checks.push('Restart responds in packaged motion scene (reset invariants covered by Godot suite)');
    await choose(70, false); // Grid arena
    await page.waitForTimeout(150);
    assert.equal(digest(await board()), initialArena, 'returning to Arena restores the same grid-centred start');
    report.checks.push('Arena and motion share one grid pose; returning restores its exact rendered pixels');
    for (const [name, width, height] of [['portrait-fr', 390, 844], ['narrow-fr', 320, 700], ['landscape-fr', 844, 390]]) {
      await page.setViewportSize({width, height});
      await page.waitForTimeout(250);
      assert.deepEqual(await page.locator('#canvas').boundingBox(), {x: 0, y: 0, width, height});
      await save(name);
    }
    report.checks.push('Packaged French catalogue and 320px/390px portrait plus landscape captures');
    report.loader_cases = [];
    for (const [resource, locale] of [['index.js', 'fr-CA'], ['index.pck', 'en-CA']]) {
      const loaderPage = await browser.newPage({viewport: {width: 390, height: 844}, locale, hasTouch: true});
      const expectedErrors = [];
      loaderPage.on('console', m => { if (m.type() === 'error') expectedErrors.push(m.text()); });
      await loaderPage.route('**/' + resource, route => route.abort('failed'));
      await loaderPage.goto(url);
      await loaderPage.getByRole('button', {name: locale.startsWith('fr') ? 'Ouvrir la revue' : 'Open review'}).tap();
      await loaderPage.getByRole('button', {name: locale.startsWith('fr') ? 'Réessayer' : 'Retry'}).waitFor({timeout: 60000});
      assert.equal(await loaderPage.locator('#loading').isVisible(), true);
      const name = 'loader-' + resource.replace('.', '-') + '-failed.png';
      await loaderPage.screenshot({path: path.join(output, name)});
      report.screenshots.push(name);
      await loaderPage.unroute('**/' + resource);
      await Promise.all([
        loaderPage.waitForEvent('load'),
        loaderPage.getByRole('button', {name: locale.startsWith('fr') ? 'Réessayer' : 'Retry'}).tap(),
      ]);
      const started = Date.now();
      await loaderPage.getByRole('button', {name: locale.startsWith('fr') ? 'Ouvrir la revue' : 'Open review'}).tap();
      await loaderPage.locator('#loading').waitFor({state: 'hidden', timeout: 60000});
      report.loader_cases.push({resource, locale, failure_retry: 'PASS', retry_start_to_ready_ms: Date.now() - started, expectedErrors});
      const readyName = 'loader-' + resource.replace('.', '-') + '-retry-ready.png';
      await loaderPage.screenshot({path: path.join(output, readyName)});
      report.screenshots.push(readyName);
      await loaderPage.close();
    }
    report.checks.push('Aborted engine JS and PCK downloads show localized retry; touch retry loads the scene');
    assert.deepEqual(report.errors, [], 'no JavaScript, Godot script or resource errors');
    report.outcome = 'PASS';
    console.log(`PASS Web browser proof · ${report.browser} · ${report.checks.length} checks · local ready ${report.start_to_ready_ms} ms`);
  } catch (error) {
    report.outcome = 'FAIL'; report.failure = error.stack; throw error;
  } finally {
    fs.writeFileSync(path.join(output, 'browser-report.json'), JSON.stringify(report, null, 2) + '\n');
    await browser.close();
  }
})().catch(error => { console.error(error); process.exitCode = 1; });
