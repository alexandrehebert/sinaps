const {chromium}=require(process.env.PLAYWRIGHT_MODULE || 'playwright');
const path=require('node:path');
const {pathToFileURL}=require('node:url');
(async()=>{
 const browser=await chromium.launch({headless:true});
 try{
  const page=await browser.newPage();const errors=[];
  page.on('pageerror',e=>errors.push(String(e)));
  await page.goto(pathToFileURL(path.join(__dirname,'atlas.html')).href);
  await page.waitForFunction(()=>document.querySelectorAll('article').length>250);
  await page.selectOption('#choose','shore-cross-section');
  await page.click('#clear');await page.click('#restore');
  await page.selectOption('#choose','pressure-plate');await page.check('#open');
  await page.fill('#filter','plate-down');
  if(await page.locator('article').count()!==1)throw Error('Atlas filter failed');
  await page.selectOption('#choose','key-shrine');await page.check('#motion');
  await page.waitForTimeout(500);
  if(errors.length)throw Error(errors.join('\n'));
  console.log('Atlas opened locally, filtered assets, restored visibility, selected states and ran the mechanism preview.');
 }finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1});
