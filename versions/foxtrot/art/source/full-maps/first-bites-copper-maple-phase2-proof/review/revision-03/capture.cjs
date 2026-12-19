const fs=require('node:fs');
const path=require('node:path');
const {chromium}=require(process.env.PLAYWRIGHT_MODULE || 'playwright');
const [url,out]=process.argv.slice(2);
(async()=>{
 const browser=await chromium.launch({headless:true,args:['--enable-gpu','--use-gl=angle','--use-angle=metal']});
 try{
  for(const [name,width,height] of [['portrait-fitted',480,800],['landscape',1460,888]]){
   const p=await browser.newPage({viewport:{width,height},deviceScaleFactor:1});
   const errors=[];
   p.on('console',m=>{if(/SCRIPT ERROR|ERROR:/.test(m.text())){console.log(m.text());errors.push(m.text())}});
   p.on('pageerror',e=>errors.push(String(e)));
   await p.goto(url+'?inspect');await p.waitForFunction(()=>window.proofReady,null,{timeout:70000});
   await p.locator('#status').waitFor({state:'detached'});let id=0;
   async function query(options={}){
    await p.evaluate(o=>window.query=o,{id:++id,...options});
    await p.waitForFunction(n=>window.layout?.id===n,id);
    await p.evaluate(()=>new Promise(done=>requestAnimationFrame(()=>requestAnimationFrame(done))));
    return p.evaluate(()=>window.layout);
   }
   const layout=await query();
   fs.writeFileSync(path.join(out,name+'.json'),JSON.stringify(layout));
   await p.screenshot({path:path.join(out,name+'.png')});
   if(name==='landscape'){
    await query({scenery:false});
    await p.screenshot({path:path.join(out,'scenery-hidden.png')});await query({scenery:true});
    let state=layout;const route=[];
    let cleared=false,opened=false;
    for(let i=0;i<150 && state.phase!=='WON';i++){
     state=await query({ticks:12});route.push([state.charlie,state.score,state.phase,state.opening]);
     if(!cleared && state.score===1 && state.charlie[0]>=5){
       await p.screenshot({path:path.join(out,'cleared-altar.png'),clip:{x:446,y:250,width:192,height:123}});cleared=true;
     }
     if(!opened && state.opening===1){
       await p.screenshot({path:path.join(out,'gate-open.png'),clip:{x:480,y:0,width:500,height:203}});opened=true;
     }
     if(state.phase==='LOST')throw Error('Route lost '+JSON.stringify(route.slice(-4)));
    }
    if(state.score!==3||state.phase!=='WON'||!opened||!cleared)throw Error('Incomplete route');
    fs.writeFileSync(path.join(out,'route.json'),JSON.stringify(route,null,2));
   }
   await p.close();if(errors.length)throw Error(errors.join('\n'));
  }
 }finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1});
