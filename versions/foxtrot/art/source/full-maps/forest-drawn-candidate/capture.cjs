const {chromium}=require(process.env.PLAYWRIGHT_MODULE||'playwright');
const fs=require('node:fs');
(async()=>{
 const [url,out]=process.argv.slice(2);
 const browser=await chromium.launch({headless:true,args:['--enable-gpu','--use-gl=angle','--use-angle=metal']});
 try{
  const page=await browser.newPage({viewport:{width:1460,height:888},deviceScaleFactor:1});
  const errors=[];page.on('pageerror',e=>errors.push(String(e)));
  page.on('console',m=>{if(/ERROR:|SCRIPT ERROR/.test(m.text()))errors.push(m.text())});
  await page.goto(url);await page.waitForSelector('#status',{state:'hidden',timeout:60000});
  await page.waitForTimeout(2000);await page.locator('canvas').screenshot({path:out+'/godot.png'});
  for(const [key,file] of [['g','open-gate'],['g',null],['F2','lab-from'],['F3','lab-to'],['F4','lab-vacated']]){
   await page.keyboard.press(key);await page.waitForTimeout(250);
   if(file)await page.locator('canvas').screenshot({path:out+'/'+file+'.png'});
  }
  fs.writeFileSync(out+'/capture.json',JSON.stringify({viewport:[1460,888],deviceScaleFactor:1,chromium:browser.version(),errors},null,2));
  if(errors.length)throw Error(errors.join('\n'));
 }finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1});
