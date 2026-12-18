'use strict';
const assert=require('node:assert/strict');
require('../../FirstNight/Play/model.js');
const {Shoreline,HOME,G,WORLD,STEPS,ARCH,SMITH,MAX_HP,MAX_GOLD,waves}=Tide;
function make(hero="King"){
 const game=new Shoreline(hero),stat={};let attempts=0;
 function step(n=1,ctrl={}){
  for(let j=0;j<n;j++){
   game.update(STEPS,typeof ctrl==='function'?ctrl():ctrl)
   while(game.sounds.length){
    let [s]=game.sounds.pop();stat[s]=(stat[s]||0)+1;
   }
   assert(game.player.gold>=0&&game.player.gold<=MAX_GOLD);
   assert(Number.isFinite(game.player.x)&&Number.isFinite(game.night))
   for(let m of game.mobs)assert(Number.isFinite(m.x));
  }
 }
 function go(x){game.pointTo(x);for(let j=0;j<1600&&game.travel;j++)step();assert(Math.abs(game.player.x-x)<4)}
 function use(x){go(x);assert(game.interact(),'not usable: '+JSON.stringify(game.snapshot()));step(65)}
 function build(both=true,n=2){
  use(SMITH);use(ARCH);if(n===2)use(ARCH);
  use(1920);if(both)use(640);
  go(HOME);for(let j=0;j<1200&&game.walls.some(w=>w.job);j++)step();
  assert.equal(game.jobsDone,both?2:1);assert.equal(game.walls[1].level,'Whole');
  assert.equal(game.walls[0].level,both?'Whole':'Survey');
 }
 function ring(){
  if(Math.abs(game.player.x-HOME)>74)go(HOME);
  assert(game.interact());assert.equal(game.mode,'dusk')
 }
 return {game,stat,step,go,use,build,ring};
}
function patrol(sim,manual=false){
 const {game:g,step}=sim;
 for(let i=0;i<60*130&&!g.ended;i++){
   let input={};
   if(manual){
    const p=g.player;
    const target=g.mobs.filter(m=>!m.dead).sort((a,b)=>Math.abs(a.x-HOME)-Math.abs(b.x-HOME))[0];
    let x=target?target.x:HOME;
    if(p.lost&&g.coronet)x=g.coronet.x;
    input={fast:true,dir:Math.abs(x-p.x)>90||p.lost?Math.sign(x-p.x):0,wave:!!(target&&Math.abs(target.x-p.x)<190&&!p.ward)};
   }
   step(1,input);
 }
 assert(g.ended,'timeout');
}
if(require.main===module){
 for(let hero of ['King','Queen'])for(let both of [false,true])for(let n of [1,2])for(let man of [false,true]){
  const sim=make(hero);sim.build(both,n);sim.ring();patrol(sim,man);
  console.log(hero,both,n,man,' -> ',sim.game.snapshot(),sim.stat);
 }
}
module.exports={make,patrol};
