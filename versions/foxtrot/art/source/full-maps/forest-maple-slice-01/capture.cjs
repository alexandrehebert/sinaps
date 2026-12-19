const {chromium}=require(process.env.PLAYWRIGHT_MODULE||'playwright');
(async()=>{
 const [url,out]=process.argv.slice(2);
 const b=await chromium.launch({headless:true,args:['--enable-gpu','--use-gl=angle','--use-angle=metal']});
 try{
  const page=await b.newPage({viewport:{width:782,height:266},deviceScaleFactor:1});
  const errors=[];page.on('pageerror',e=>errors.push(String(e)));page.on('console',m=>{if(/ERROR:|SCRIPT ERROR/.test(m.text()))errors.push(m.text())});
  await page.goto(url);await page.waitForSelector('#status',{state:'hidden',timeout:65000});
  await page.waitForTimeout(1750);const snap=n=>page.locator('canvas').screenshot({path:out+'/'+n+'.png'});
  await snap('godot');for(const [key,n] of [['Space','moved'],['Space','shared'],['Space','empty'],['Space','restored'],['r','behind-fork']]){
   await page.keyboard.press(key);await page.waitForTimeout(180);await snap(n);
  }
  if(errors.length)throw Error(errors.join('\n'));
 }finally{await b.close()}
})().catch(e=>{console.error(e);process.exitCode=1})
