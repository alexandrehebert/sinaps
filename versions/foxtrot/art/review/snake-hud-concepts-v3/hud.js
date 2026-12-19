const files=['01-canopy','02-twilight','03-maple','04-lantern','05-tides']
const canvas=document.querySelector('canvas'),ctx=canvas.getContext('2d',{willReadFrequently:true})
const ink='#080d21',white='#fff4ce',gold='#f1c67b'
function rect(x,y,w,h,c){ctx.fillStyle=c;ctx.fillRect(x,y,w,h)}
function panel(x,y,w,h){
 for(let j=0;j<h;j++){
  const k=Math.max(0,4-Math.min(j,h-1-j))
  rect(x+k,y+j+2,w-2*k,1,'#030619aa')
  rect(x+k,y+j,w-k*2,1,ink)
  if(j&&j<h-1)rect(x+k+1,y+j,w-k*2-2,1,j===1?'#708a96':j===h-2?'#263253':'#384961')
  if(j>1&&j<h-2)rect(x+k+2,y+j,w-k*2-4,1,j<h/2?'#192842':'#132037')
 }
}
const glyphs={'2':[14,17,1,2,4,8,31],'3':[30,1,1,14,1,1,30],'4':[2,6,10,18,31,2,2],'5':[31,16,16,30,1,1,30],'8':[14,17,17,14,17,17,14],'0':[14,17,17,17,17,17,14],'/':[1,1,2,4,8,16,16]}
function digits(s,x,y){
 for(const c of s){glyphs[c].forEach((bits,j)=>{for(let i=0;i<5;i++)if(bits&(16>>i)){
 rect(x+i,y+j+1,1,1,ink);rect(x+i,y+j,1,1,c==='/'?'#7596aa':j<5?white:'#d6be9a')
 }});x+=7}
}
function sprite(x,y,rows){
 const pal=[ink,'#791b44','#cf2943','#ff5841','#ffda86','#ffffd7','#418959','#acd856','#6b859e','#a5c4d3','#e5a34d']
 rows.forEach((s,j)=>[...s].forEach((p,i)=>{if(p!=='.')rect(x+i,y+j,1,1,pal[parseInt(p,16)])}))
}
function apple(x,y){sprite(x,y,['...00..0000','...0a006770','....006660.','..000a000..','.033303320.','03553332210','03543322210','03332222210','02222222110','.021111110.','..0000000..'])}
function key(x,y){sprite(x,y,['..000......','.08980.....','09000900000','08000899880','09000900800','.08880.080.','..000..000.'])}
function star(x,y){sprite(x,y,['...4...','...4...','..454..','4455544','..454..','...4...','...4...'])}
function score(x,y){star(x,y);digits('2480',x+11,y)}
function fruit(x,y){apple(x,y-3);digits('3/5',x+15,y)}
function pause(x,y){for(let i of [0,4]){rect(x+i,y,2,8,ink);rect(x+i,y,2,7,white)}}
function hud(n){
 if(n===0){panel(9,8,123,21);score(17,15);fruit(66,15);key(113,15);panel(610,8,21,21);pause(618,15)}
 if(n===1){score(16,13);fruit(303,13);key(586,13);pause(617,13)
 for(let x of [268,343]){rect(x,16,28,1,'#766d9f');star(x+10,13)}}
 if(n===2){panel(241,330,158,22);score(251,338);fruit(301,338);key(348,338);pause(382,338);for(let x of [295,341,370])rect(x,336,1,11,'#556281')}
 if(n===3){panel(236,7,168,24);score(246,15);apple(298,12)
 for(let i=0;i<5;i++){let x=315+i*8;for(let j=-3;j<=3;j++)rect(x+Math.abs(j),18+j,7-2*Math.abs(j),1,i<3?j<0?gold:'#c07343':'#465572')}
 key(365,15);pause(387,15)}
 if(n===4){panel(9,8,56,21);score(18,15);panel(9,30,56,21);fruit(18,37);panel(575,8,55,21);key(584,15);pause(614,15)}
}
function draw(im,n){
 const scale=640/im.width
 ctx.imageSmoothingEnabled=false
 ctx.drawImage(im,0,(360-im.height*scale)/2,640,im.height*scale)
 const data=ctx.getImageData(0,0,640,360),p=data.data
 const lights=[[[421,192,48],[169,91,44]],[[425,179,42],[116,59,42],[501,52,42]],[[420,174,45]],[[118,94,39],[268,72,36],[303,96,43],[190,98,39],[339,98,33],[496,106,40],[596,106,36],[71,207,38],[565,238,32],[421,196,44]],[[420,174,52]]][n]
 for(let y=0;y<360;y++)for(let x=0;x<640;x++){
 const i=(y*640+x)*4,L=.213*p[i]+.715*p[i+1]+.072*p[i+2]
 const fall=Math.min(1,(x/320-1)**2+(y/180-1)**2)
 let a=[.82,.76,.85,.47,.82][n]-.32*fall+.19*(L/255)**3
 let g=0
 for(let [u,v,r] of lights)g+=Math.exp(-((x-u)**2+(y-v)**2)/(r*r))
 if(n===3)a+=Math.min(1,L/180)**3*.6
 if(n===1)a+=.23*(L/255)
 for(let k=0;k<3;k++){
 const bloom=n===1?[8,22,38]:[49,21,4]
 const v=(p[i+k]*.84+L*.16)*(a+.19*g)+g*bloom[k]*Math.min(1,L/65)
 p[i+k]=Math.round(v/4)*4+[1,3,6][k]
 }
 }
 ctx.putImageData(data,0,0);hud(n)
}
let current=0,z=Math.max(1,Math.min(3,Math.floor((innerWidth-16)/640),Math.floor((innerHeight-120)/360)))
function resize(){canvas.style.width=640*z+'px'}
resize();document.querySelector('#size').onclick=()=>{z=z%3+1;resize()}
const buttons=files.map((f,n)=>{const b=document.createElement('button');b.textContent=(n+1)+' · '+f.slice(3);b.onclick=()=>show(n);document.querySelector('nav').append(b);return b})
async function show(n){
 current=n;const img=new Image();img.src=files[n]+'.png';await img.decode()
 if(n!==current)return
 ctx.drawImage(img,0,0);buttons.forEach((b,i)=>b.classList.toggle('selected',i===n))
}
canvas.onclick=()=>location.href=files[current]+'-3x.png'
onkeydown=e=>{if(/^[1-5]$/.test(e.key))show(+e.key-1)}
async function capture(){
 const big=document.createElement('canvas');big.width=1920;big.height=1080
 const c=big.getContext('2d');c.imageSmoothingEnabled=false
 const frames={}
 for(let i=0;i<5;i++){draw(images[i],i);c.drawImage(canvas,0,0,1920,1080)
 frames[files[i]]=canvas.toDataURL();frames[files[i]+'-3x']=big.toDataURL()}
 document.body.textContent=JSON.stringify(frames)
}
if(location.hash==='#capture'){
 const sources=files.map(f=>{const im=new Image();im.src='source/'+f+'.png';return im})
 window.images=sources
 window.onload=()=>capture()
}else show(0)
