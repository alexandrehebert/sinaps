const fs=require('node:fs'),path=require('node:path');
const {chromium}=require(process.env.PLAYWRIGHT_MODULE || 'playwright');
const [url,out,mode='capture',angle='swiftshader']=process.argv.slice(2);
const write=(n,obj)=>fs.writeFileSync(path.join(out,n),JSON.stringify(obj,null,2));
(async()=>{
 const browser=await chromium.launch({headless:true,args:['--enable-gpu','--use-gl=angle','--use-angle='+angle,'--enable-unsafe-swiftshader']});
 try {
 async function open(w,h,q){
   const page=await browser.newPage({viewport:{width:w,height:h},deviceScaleFactor:1});
   page.on('console',m=>{if(/error|ERROR|invalid/i.test(m.text()))console.log(m.text().slice(0,350));});
   await page.goto(url+'?'+q);await page.waitForFunction(()=>window.proofReady,null,{timeout:70000});
   await page.locator('#status').waitFor({state:'detached'});
   return page;
 }
 if(mode==='confirm'){
   const p=await open(1460,888,'inspect');
   await p.screenshot({path:path.join(out,'native-confirm.png')});
   return;
 }
 if(mode==='resize'){
   const p=await open(1460,888,'inspect');const results=[];
   for(const [w,h] of [[480,800],[1440,900],[480,800],[1460,888]]){
     await p.setViewportSize({width:w,height:h});
     await p.waitForTimeout(550);
     const id=results.length+1;await p.evaluate(id=>window.reviewQuery={id},id);
     await p.waitForFunction(id=>window.reviewLayout?.id===id,id);
     const info=await p.evaluate(()=>window.reviewLayout);
     results.push({window:[w,h],logical:info.view,board:info.board,layers:info.shapes.length});
   }
   if(results[0].logical.join()!= '1106,1843' || results[1].logical.join()!='1440,900' ||
      results[0].layers!==results[2].layers || results[3].logical.join()!='1460,888')throw Error(JSON.stringify(results));
   write('resize.json',results);return;
 }
 if(mode==='visibility'){
   const p=await open(1460,888,'inspect');let id=0;
   for(const [action,on] of [['cover',false],['stone',false],['actor',false]]){
     await p.evaluate(q=>window.proofCmd=q,{id:++id,action,on});await p.waitForFunction(n=>window.proofState?.id===n,id);
     await p.evaluate(()=>new Promise(r=>requestAnimationFrame(()=>requestAnimationFrame(r))));
     if(action!=='cover')await p.screenshot({path:path.join(out,'charlie-'+action+'.png'),clip:{x:285,y:548,width:310,height:206}});
   }
   await p.close();
   const portrait=await open(1106,1843,'inspect');
   await portrait.screenshot({path:path.join(out,'tall-logical-1x.png')});
   return;
 }
 if(mode==='gate'){
   const p=await open(1460,888,'inspect');
   let id=0,s;
   const snap=n=>p.screenshot({path:path.join(out,'panel-'+n+'.png'),clip:{x:609,y:43,width:242,height:143}});
   await snap('00');
   for(let i=0;i<180;i++){
     const n=s?.score===3?3:16;
     await p.evaluate(q=>window.proofCmd=q,{id:++id,action:'tick',n});
     await p.waitForFunction(id=>window.proofState?.id===id,id);
     s=await p.evaluate(()=>window.proofState);if(s.score<3)continue;
     await snap(String(1+Math.round(100*s.opening)).padStart(3,'0'));
     if(s.opening===1)break;
   }
   if(s.opening!==1)throw Error('Gate never fully opened');
   return;
 }
 if(mode==='live'){
   const p=await open(1460,888,'bench-live');
   const frames=[];
   for(let i=0;i<140;i++){
     const state=await p.evaluate(()=>window.transit);
     if(state && state[4]>=1 && state[4]<=4){
       await p.screenshot({path:path.join(out,'live-'+String(frames.length).padStart(3,'0')+'.png'),clip:{x:246,y:487,width:350,height:277}});
       frames.push({before:state,after:await p.evaluate(()=>window.transit)});
     }
     if(frames.length && state[4]>=5)break;
     await p.waitForTimeout(65);
   }
   write('live-run.json',frames);
   if(!frames.some(f=>f.before[1]===6&&f.before[0]===0)||!frames.some(f=>f.before[1]===7&&f.before[0]===0))throw Error('Missing near or far crossing');
   return;
 }
 if(mode.startsWith('bench')){
   const p=await open(1460,888,mode);
   await p.waitForTimeout(3000);
   const start=await p.evaluate(()=>window.drawSample||{us:[],moving_frames:0});
   await p.waitForTimeout(32000);
   const end=await p.evaluate(()=>window.drawSample);
   const environment=await p.evaluate(()=>{
     const canvas=document.querySelector('canvas'),gl=canvas.getContext('webgl2'),ext=gl.getExtension('WEBGL_debug_renderer_info');
     return {ua:navigator.userAgent,renderer:ext&&gl.getParameter(ext.UNMASKED_RENDERER_WEBGL),canvas:[canvas.width,canvas.height],dpr:devicePixelRatio};
   });
   write(mode+'-'+angle+'.json',{environment,interval_us:end.us.slice(start.us.length),moving_frames:end.moving_frames-start.moving_frames});
   console.log(mode,angle,environment,end.us.length-start.us.length);
   return;
 }
 for(const [label,w,h] of [['campaign',1106,876],['wide',1440,900],['tall',480,800],['native',1460,888]]){
   const p=await open(w,h,'inspect');
   let id=0;
   const capture=async(name,clip)=>p.screenshot({path:path.join(out,name+'.png'),...(clip?{clip}:{})});
   const settle=()=>p.evaluate(()=>new Promise(resolve=>requestAnimationFrame(()=>requestAnimationFrame(resolve))));
   async function send(action,opts={}){
      await p.evaluate(q=>window.proofCmd=q,{id:++id,action,...opts});await p.waitForFunction(n=>window.proofState?.id===n,id);await settle();return p.evaluate(()=>window.proofState);
   }
   async function layout(hide=false){
     await p.evaluate(q=>window.reviewQuery=q,{id:++id,hide_boundary:hide});await p.waitForFunction(n=>window.reviewLayout?.id===n,id);await settle();
     return p.evaluate(()=>window.reviewLayout);
   }
   await send('wind',{n:0});
   const meta=await layout();write(label+'-layout.json',meta);
   await capture(label);console.log(label,meta.view,meta.board);
   if(label==='native'){
     await layout(true);await capture('boundary-off');await layout();
     await send('crown',{on:false});await capture('crown-off');await send('crown',{on:true});
     await send('layers',{on:false});await capture('ground');await send('layers',{on:true});
     const states=[];let lastScore=0,half=false;
     for(let i=0;i<235;i++){
       const s=await send('tick',{n: i<44?6:lastScore<3?16:5});states.push(s);
       if(i<44)await capture('step-'+String(i).padStart(3,'0'),{x:250,y:489,width:348,height:268});
       if(i===28 || i===34){
          const at={x:248,y:529,width:235,height:179}, side=i===28?'far':'near';
          await capture(side+'-shadow-on',at);
          await send('cover',{on:false});await capture(side+'-cover-disabled',at);await send('cover',{on:true});
       }
       if(s.score===1 && lastScore===0)await capture('berry-collected');
       if(s.score>=1 && s.cell[0]>=5 && lastScore<2)await capture('altar-cleared',{x:451,y:239,width:188,height:133});
       if(!half && s.opening>=0.4 && s.opening<1){await capture('gate-partial');half=true}
       if(s.phase==='WON'){await capture('exit');break}
       if(s.phase==='LOST')throw Error('Route lost at '+JSON.stringify(s));
       lastScore=s.score;
     }
     write('route.json',states);
     if(states.at(-1).phase!=='WON')throw Error('Exit missed');
   }
   await p.close();
 }
 }finally{await browser.close()}
})().catch(e=>{console.error(e);process.exitCode=1});
