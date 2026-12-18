// The controlled test fixture has no downloads or filesystem access.
const report=document.getElementById('report');
const eq=(b,msg)=>{if(!b)throw new Error(msg)};
const results=[];
function nextPaint(){return new Promise(resolve=>requestAnimationFrame(()=>requestAnimationFrame(resolve)))}
function compareCell(i,a){
 const ctx=sprite.getContext('2d');
 const imgdata=ctx.getImageData(0,0,a.w,a.h).data;
 const src=document.createElement('canvas');src.width=a.w;src.height=a.h;
 const c=src.getContext('2d');c.drawImage(texture,-(i%a.cols)*a.w,-Math.floor(i/a.cols)*a.h);
 const ref=c.getImageData(0,0,a.w,a.h).data;
 eq(imgdata.every((v,k)=>v===ref[k]),a.code+' cell '+i);
}
let saves=[];
const nativeLinkClick=HTMLAnchorElement.prototype.click;
HTMLAnchorElement.prototype.click=function(){
 if(this.download && this.href.startsWith('blob:')){
  const testimg=new Image();testimg.src=this.href;
  saves.push({prefix:this.download,img:testimg});
 }else return;
};
async function checks(){
 try{
 let n=0,tagsChecked=0;
 for(const a of assets){
  await choose(a,false);setPlaying(false);
  eq(rec===a&&texture&&anim,'load '+a.title);
  eq(sprite.width===a.w && sprite.height===a.h,'size '+a.title);
  for(const tag of a.tags){
   clip(tag);tagsChecked++;
   eq(film.children.length===tag.b-tag.a+1,tag.key);
   for(let k=tag.a;k<=tag.b;k++){
    scrub(k);compareCell(k,a);n++;
   }
   $('next').click();eq(frame===tag.a,'wrap fwd');
   $('prev').click();eq(frame===tag.b,'wrap back');
  }
 }
 await choose(code('02'),false);clip(rec.tags[3]);scrub(29);reflect();
 $('frameout').click();$('stripout').click();
 for(let j=0;j<40 && saves.length<2;j++)await nextPaint();
 eq(saves.length===2,'export');
 for(const s of saves){
  await s.img.decode();
  eq(s.img.height===88 && [112,1344].includes(s.img.width),'export size');
  const c=document.createElement('canvas');c.width=112;c.height=88;const g=c.getContext('2d');
  g.drawImage(s.img,s.img.width===112?0:-112*5,0);
  const a=g.getImageData(0,0,112,88).data;
  const b=sprite.getContext('2d').getImageData(0,0,112,88).data;
  eq(a.every((v,k)=>v===b[k]),'export pixel mismatch');
 }
 reflect();setBackground('grid');setAxis(true);setPlaying(false);
 report.textContent='已通过 '+assets.length+' 项素材、'+tagsChecked+' 段动作、'+n+' 帧浏览器解码与绘制比对，镜像单帧和动作条像素一致。';
 document.title='PASS · '+n+' frames';
 }catch(e){report.textContent='FAIL '+e.name+' '+e.message;document.title=report.textContent}
}
if(location.pathname==='/test')checks();
else report.textContent='布局检查　'+innerWidth+' × '+innerHeight;
