const {make,patrol}=require('./sim.cjs');
const base=JSON.parse(JSON.stringify(Tide.waves));
function audit(test,r,hero='King'){
 const sim=make(hero);sim.build(true,2);sim.ring();
 const g=sim.game;
 let approach=0;
 for(let i=0;i<60*120&&!g.ended;i++){
  const p=g.player;
  let input={},x=1280;
  if(test){
   const live=g.mobs.filter(m=>!m.dead);
   let ms=live.sort((a,b)=>Math.abs(a.x-1280)-Math.abs(b.x-1280));
   let enemy=ms[0];
   if(test===2)enemy=live.find(m=>m.side>0)||enemy;
   if(test!==3)x=enemy?enemy.x:1280;
   if(test===4)x=enemy?(enemy.x+1280)/2:1280;
   if(p.lost&&g.coronet)x=g.coronet.x;
   input={dir:Math.abs(x-p.x)>95||p.lost?Math.sign(x-p.x):0,fast:true,wave:live.some(m=>Math.abs(m.x-p.x)<185)&&!p.ward};
  }
  sim.step(1,input);
 }
 return (g.won?'W':'L')+g.score+'b'+g.bell+'w'+g.secure;
}
for(const add of [0,1,2,3])for(const speed of [0,9,14,20]){
 for(let i=0;i<Tide.waves.length;i++){
  let a=Tide.waves[i],q=base[i]
  if(q.wave===3){a.hp=q.hp+add; a.speed=q.speed+speed}
 }
 console.log('hp+'+add,'spd+'+speed,[0,1,2,3,4].map(k=>audit(k,1)).join(' '),[1,2,3].map(k=>audit(k,1,'Queen')).join(' '));
}
