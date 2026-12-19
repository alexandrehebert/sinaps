const {chromium}=require(process.env.PLAYWRIGHT_MODULE || 'playwright');
const fs=require('node:fs');
(async()=>{
 const [url,target]=process.argv.slice(2);
 const browser=await chromium.launch({headless:true,args:['--enable-gpu','--use-gl=angle','--use-angle=metal']});
 try {
  const page=await browser.newPage({viewport:{width:1460,height:888},deviceScaleFactor:1});
  const errors=[];
  page.on('console',m=>{if(/SCRIPT ERROR|ERROR:|shader compilation failed/i.test(m.text()))errors.push(m.text());});
  page.on('pageerror',e=>errors.push(String(e)));
  await page.goto(url);
  await page.waitForSelector('#status',{state:'hidden',timeout:60000});
  await page.waitForTimeout(2000);
  await page.locator('canvas').screenshot({path:target+'/godot-first-bites.png'});
  fs.writeFileSync(target+'/browser.json',JSON.stringify({viewport:[1460,888],deviceScaleFactor:1,engine:browser.version(),errors},null,2));
  if(errors.length)throw Error(errors[0]);
 }finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1});
