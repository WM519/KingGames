-- Highwater / Outer shores. All coordinates are native Aseprite pixels.
dofile('Workshop/dawn/base.lua')
ROOT=app.fs.currentPath..'/Workshop/runtime/v012/'
TEMP=ROOT..'tmp/'
local climates=tags('Day','Dusk','Night','Dawn')
local schemes={
 {'b2d8d3','70b8c0','408ca4','236b84','204f68','fff3cf','87aec0','62889e','486b87','314f69','617f70','95ae68','c5b86d','dfad5f','aa7545'},
 {'ffbb92','ce7e80','a25e78','694665','3e3658','ffe7a9','d18d8c','ad6c83','815577','503758','7b5b68','bb7457','d8834f','c2623d','853f42'},
 {'6285a5','3a5e81','243e64','1a2e52','101d37','bddbed','405c82','344970','233755','172442','293853','374960','525971','495071','2a3655'},
 {'ffcdac','cb94ac','9c739b','695b8d','444576','fff4c4','cf9eae','997798','695f89','3e436c','686084','a07981','e09b72','b27367','714757'}
}
local function colors(idx)
 local a={}
 for i,v in ipairs(schemes[idx+1]) do a[i]=hex(v) end
 return a
end
local function ship(c,sz)
 local dark,light,mid=c[9],c[6],c[7]
 local top=-sz
 local wide=round(sz*.65)
 line(dark,0,top-5,0,-2)
 line(dark,-wide,-7,0,top)
 line(dark,0,top,wide,-5)
 poly(mid,{-wide,-7,-1,top+2,-2,-9})
 poly(light,{-wide+2,-8,-2,top+4,-4,-12})
 poly(light,{2,top,round(wide*.84),-12,2,-8})
 line(c[1],2,top+7,wide*.5,-12)
 poly(dark,{-wide-2,-7,0,-5,wide+3,-9,wide-5,-1,-wide+5,-1})
 h(c[10],-wide+6,wide-5,-1)
 poly(c[15],{0,top-5,9,top-3,0,top-1})
 h(c[6],-wide-7,wide+5,0)
 h(c[2],-wide+6,wide-1,1)
 h(c[1],-wide,wide+7,3)
end
local function stack(c,x,y,width,height,seed)
 local r=prng(seed)
 local base=c[9]
 local mid=tint(c[8],base,.54)
 local lit=tint(c[8],c[7],.38)
 local top={}
 for i=0,width-1 do
  local f=i/width
  local v=height*max(0,min(1,3.75*f+.03,4.5*(1-f)))*(.87+.09*sin(f*13)+.04*cos(f*5))
  local n=r(-1,1)+2*sin(i*.09)+sin(i*.31)
  local peak=y-max(0,round(v+n))
  top[i]=peak
  vert(base,x+i,peak,y)
  vert(mid,x+i,peak,peak+max(1,v*(.4+.23*sin(f*15)+.12*cos(i*.22))))
  if f>.06 and f<.92 then
   vert(lit,x+i,peak,peak+round(max(0,v*(.1+.16*cos(f*15)+.08*sin(i*.35)))))
  end
  vert(c[11],x+i,peak-1,peak+r(0,3))
 end
 for i=8,width-10,5 do
  local yy=top[i]+5
  if yy<y then
   local len=r(3,max(4,round((y-yy)*.82)))
   line(choose(r,{c[8],c[9],mid}),x+i,yy,x+i-r(-1,3),yy+len)
  end
 end
 for i=1,25 do
  local xx=x+r(-9,width+8)
  h(choose(r,{c[1],c[2],c[8]}),xx,xx+r(2,13),y+r(1,6))
 end
 h(c[1],x-4,x+width+6,y+1)
end

job('World','Outer_Sea',1792,244,0,244,climates,function(t,tag,k)
 local c=colors(k)
 ink('01  Glasswater',b4,function()
  local r=prng(1742)
  for j=99,243 do
   local f=(j-99)/145
   local shade=f<.27 and tint(c[2],c[3],floor(f*40)/11) or tint(c[3],c[4],floor((f-.27)*24)/18)
   h(shade,0,1791,j)
   for i=1,16 do
    local u=r(-20,1792)
    h(tint(shade,choose(r,{c[1],c[1],c[4]}),r(1,4)/12),u,u+r(1,round(8+f*28)),j)
   end
  end
  h(c[1],0,1791,99)
  for i=1,390 do
   local u=r(0,1790)
   h(choose(r,{c[6],c[1],c[2]}),u,u+r(2,16),r(100,201))
  end
 end)
 ink('02  Sleeping islands',q5,function()
  local r=prng(1881)
  for _,group in ipairs({{25,176,26},{227,87,13},{382,105,30},{680,158,18},{1036,106,15},{1280,224,32},{1558,99,11},{1718,43,9}}) do
   local x,wid,ht=table.unpack(group)
   local y=0
   for i=0,wid do
    local f=i/wid
    y=clamp(y+r(-1,1),-4,4)
    local hh=ht*max(0,sin(f*pi))*(.7+sin(f*10)*.19+cos(f*21)*.14)
    local yy=99-round(max(0,hh+y))
    vert(c[7],x+i,yy,99)
    if i%3==0 and hh>5 then vert(c[7],x+i,yy-r(0,4),yy+1) end
    vert(c[8],x+i,99-round(hh*.31),99)
   end
   h(c[1],x-2,x+wid+2,100)
  end
 end)
 ink('03  The broken span',q3,function()
  -- Anchor the ruined watchtowers behind the headlands.
  for _,part in ipairs({{455,11,19},{478,22,14},{493,16,11},{610,33,13},{622,25,19},{654,36,10}}) do
   local x,y,ww=table.unpack(part)
   rect(c[8],x,y,x+ww,y+42)
   rect(c[9],x,y,x+ww//2,y+42)
   for i=0,ww-2,5 do rect(c[9],x+i,y-3,x+i+2,y) end
   h(c[9],x-1,x+ww+1,y)
   h(c[7],x+ww//2,x+ww+1,y+1)
   rect(c[10],x+4,y+4,x+5,y+9)
   if k==2 then vert(g5,x+4,y+5,y+7) end
  end
  -- The stone bridge has eroded into a natural arch.
  local r=prng(5756)
  for i=0,144 do
   local u=(i-72)/72
   local top=47+round(11*u*u+sin(i*.055)*2)+r(0,1)
   local edge=115-round(47*math.sqrt(max(0,1-u*u)))
   vert(c[9],478+i,top,edge)
   vert(c[8],478+i,top,min(top+9+r(0,3),edge))
   vert(c[11],478+i,top-2,top+1)
   if i%13==0 then line(c[9],478+i,top+3,476+i,edge) end
  end
  stack(c,427,120,99,92,233)
  stack(c,585,119,128,73,334)
  stack(c,378,116,42,50,183)
  stack(c,689,128,65,28,55)
  stack(c,906,114,87,44,876)
  stack(c,1463,115,138,62,587)
  stack(c,1580,120,54,28,417)
  stack(c,1393,110,31,31,781)
 end)
 ink('04  White sails',g6,function()
  with(112,133,ship,c,31)
  with(798,113,ship,c,21)
  with(1113,135,ship,c,48)
  with(1180,119,ship,c,29)
  with(1314,108,ship,c,21)
  with(1689,144,ship,c,38)
 end)
end,2)

job('World','Amber_Fields',1024,152,0,152,climates,function(t,tag,k)
 local c=colors(k)
 ink('01  Terraced meadows',l4,function()
  local r=prng(6552)
  for i=0,1023 do
   local u=i*pi*2/1024
   local ridge=round(39+sin(3*u)*9+cos(6*u)*4)
   vert(c[11],i,ridge-r(0,2),152)
   if cos(u*11)>.71 then
    local tree=r(4,18)*(.6+cos(u*11))
    if i%5==1 and i>12 and i<1010 then
     poly(c[11],{i-6,ridge+2,i,ridge-tree,i+6,ridge+2})
    end
   end
   local field=round(56+sin(2*u)*9+cos(u*5)*3)
   vert(c[12],i,field,152)
   local btm=round(85+cos(u*2)*14+sin(u*4)*6)
   vert(c[13],i,btm-r(0,2),152)
   local front=round(112+sin(u*3)*9)
   vert(c[14],i,front-r(0,4),152)
   vert(c[15],i,front+15+r(0,5),152)
   for j=1,4 do
    local yy=r(2,12)
    dot(c[12],i,btm+yy)
    dot(c[13],i,front+yy)
   end
  end
  for i=0,24 do
   local x=i*40+32
   rect(c[15],x,112,x+2,148)
   line(c[15],x,116,x+39,120)
   line(c[15],x,121,x+39,125)
  end
 end)
 ink('02  Crofts',t4,function()
  for _,pnt in ipairs({{128,69},{161,72},{582,71},{614,72},{635,68},{843,54}}) do
   local x,y=pnt[1],pnt[2]
   rect(c[15],x-11,y-10,x+12,y)
   rect(c[13],x-8,y-12,x+8,y)
   poly(c[10],{x-14,y-8,x-8,y-18,x+7,y-18,x+14,y-8})
   rect(c[9],x-6,y-5,x-3,y)
   rect(c[6],x+3,y-6,x+5,y-3)
   rect(c[10],x+3,y-21,x+5,y-17)
  end
 end)
end,2)


local function gemstone(x,y,sz,slant,ramp)
 local rx=round(sz*.24)
 local v=x+slant
 poly(ramp[2],{x-rx,y,v-rx,y-sz+rx,v,y-sz,v+rx,y-sz+rx,x+rx,y},n1)
 poly(ramp[4],{v-rx+1,y-sz+rx,v,y-sz+1,v+rx-1,y-sz+rx,v+2,y-sz+rx*1.65})
 poly(ramp[3],{v+rx-1,y-sz+rx,v+1,y-sz+rx*1.65,x-1,y-1,x+rx-1,y-1})
 line(ramp[5],v-rx+1,y-sz+rx,v,y-sz+1)
 line(ramp[4],v-rx+1,y-sz+rx,x-rx+1,y-2)
 line(ramp[5],v+2,y-sz+rx*1.65,x-1,y-1)
 h(ramp[1],x-rx+2,x+rx-3,y-1)
end
local amber={w3,g3,g4,g5,g7}
local crystal={q3,b4,hex('79d5ce'),hex('c9fcde'),hex('fffedb')}
local function pebble(x,y,sz,cc)
 poly(cc[1],{x-sz,y-1,x-sz+3,y-sz*.46,x+sz*.25,y-sz*.66,x+sz,y-3,x+sz-2,y},n1)
 poly(cc[3],{x-sz+3,y-sz*.46,x+sz*.25,y-sz*.66,x+sz*.65,y-sz*.36,x-sz*.38,y-sz*.26})
 line(cc[2],x+sz*.65,y-sz*.36,x+sz-2,y-3)
end
local function tapped()
 local r=prng(9753)
 poly(j2,{13,149,38,130,44,89,38,53,45,21,69,17,59,62,65,103,60,127,85,151},j0)
 poly(j4,{43,134,49,111,50,86,44,55,50,39,57,29,54,63,57,103,50,132,35,143})
 chain(j5,{22,142,39,133,45,106,46,85,42,57,50,30},2)
 chain(j3,{73,143,56,126,61,98,57,56,63,34},3)
 for i=1,38 do
  local x,y=r(45,58),r(68,128)
  line(choose(r,{j1,j2,j3,j5}),x,y,x+r(-2,2),y+r(2,7))
 end
 for i=1,2 do
  local branch=i==1 and {48,84,27,62,18,40} or {53,69,78,51,92,33}
  chain(j1,branch,8) chain(j4,branch,4)
 end
 for _,cl in ipairs({{27,56,21},{34,36,31},{50,24,31},{85,43,39},{92,32,25},{70,18,27}}) do
  local x,y,sz=table.unpack(cl)
  oval(l1,x,y,sz,14)
  for i=1,75 do
   local a1=r()*pi*2
   local off=r()
   local u,v=round(sz*cos(a1)*off),round(15*sin(a1)*off)
   local fill=v< -4 and l4 or (v<3 and l3 or l2)
   oval(fill,x+u,y+v-2,r(4,8),r(2,4))
   if v<0 then h(choose(r,{l6,l5,l4}),x+u-3,x+u,y+v-4) end
  end
 end
 -- Tap, copper hook and collection bucket.
 chain(n1,{55,93,66,93,71,100},5)
 chain(m6,{54,92,65,92,71,99},2)
 line(m3,55,94,65,94)
 rope(w0,57,111,78,111,-14)
 poly(w3,{55,110,81,110,78,132,58,132},w0)
 for i=59,79,5 do line(w1,i,111,i+(68-i)*.2,131) end
 for y=114,128,12 do
  rect(n1,56,y,80,y+3)
  h(m5,57,78,y+1) h(m7,63,68,y+1)
 end
 oval(w1,68,110,13,3) oval(m5,68,109,13,3) oval(w0,68,109,11,2)
 for i=1,30 do
  local x,y=r(10,116),r(145,154)
  line(choose(r,{l3,l4,l5,l6}),x,y,x+r(-5,5),y-r(1,13))
 end
 for _,v1 in ipairs({{20,154,11},{41,154,7},{96,152,12}}) do
  pebble(v1[1],v1[2],v1[3],{e2,e4,z6})
 end
end
job('World','Shore_Find',136,160,68,156,tags({'Resin',8,120},'Tapped',{'Salt',8,120},'Quarried'),function(t,tag,k)
 local tree=tag=='Resin' or tag=='Tapped'
 local active=tag=='Resin' or tag=='Salt'
 ink('01  Fieldwork',l3,function()
  if tree then tapped() else
   local r=prng(1337)
   for i=1,24 do
    pebble(r(16,119),r(143,154),r(8,19),{q2,q4,v6})
   end
   for _,v1 in ipairs({{37,143,39,-14},{86,136,47,17},{51,136,24,-8},{99,143,26,11},{25,152,17,-9}}) do
    gemstone(v1[1],v1[2],v1[3],v1[4],{q3,q4,q5,q6,v6})
   end
  end
 end)
 ink('02  Resin and salt',g5,function()
  if tag=='Resin' then
   oval(g4,68,109,10,2) h(g6,61,66,108)
   loz(g5,71,100+round(t*t*.15),2,3) dot(g7,71,101+round(t*t*.15))
   gemstone(64,148,20,2,amber)
   gemstone(76,151,15,6,amber)
  elseif tag=='Salt' then
   gemstone(65,144,67,1,crystal)
   gemstone(78,149,37,10,crystal)
   gemstone(53,151,32,-9,crystal)
  end
  if not tree then
   pebble(70,154,16,{q3,q5,q7})
   pebble(91,154,8,{q2,q4,n6})
  end
 end)
 ink('03  Glints',g7,function()
  if not active then return end
  local y=tree and 84 or 61
  star(tree and g6 or crystal[5],68,y,cycle(t,2,3,4,5,4,3,2,1))
  star(g7,tree and 78 or 50,y+26,cycle(t,3,2,1,0,0,1,2,3))
  star(g7,tree and 59 or 89,y+47,cycle(t,0,0,1,2,3,2,1,0))
 end)
end,6)

job('World','Tide_Cleft',176,144,88,140,tags('Slack',{'Surge',12,100}),function(t,tag,k)
 local on=tag=='Surge'
 ink('01  Surge',v3,function()
  if not on then return end
  local f=t*pi/6
  brushGlow(88,95,78,49,p4,154)
  for i=0,28 do
   local yy=133-i*3
   local reach=round((1-i/29)*(21+sin(f+i*.49)*5))
   local middle=88+5*sin(i*.3+f)
   for j=0,2 do
    h(j==1 and v1 or p2,middle-reach+j*2,middle+reach,yy-j)
   end
   h(p5,middle-reach-1,middle-reach+2,yy)
   h(v5,middle+reach-2,middle+reach+1,yy-2)
   if i%3==0 then h(v3,middle-3,middle+3,yy-1) end
  end
  loz(p4,88,97,9,16) loz(p1,88,97,7,12) loz(r6,88,97,3,8)
 end)
 locked('02  Wrack stone',q4,function()
  for _,s1 in ipairs({-1,1}) do
   local cx=88+s1*46
   for i=0,6 do
    local xx=cx-round(s1*.58*i*i)
    local yy=133-14*i
    local ww=16-i
    local dx=-s1*i*1.4
    poly(q2,{xx-ww,yy,xx-ww+dx,yy-15,xx+ww+dx,yy-15,xx+ww,yy},n0)
    poly(q3,{xx+2,yy-1,xx+2+dx,yy-14,xx+ww+dx-1,yy-14,xx+ww-1,yy-1})
    line(q5,xx-ww+dx+1,yy-14,xx+ww+dx-1,yy-14)
    line(q1,xx-ww+5,yy-1,xx-ww+dx+5,yy-11)
    if i%2==1 then
     loz(q1,xx+dx*.5,yy-7,4,5) loz(q5,xx+dx*.5,yy-7,2,3)
    end
   end
   for i=0,3 do pebble(cx+i*12*s1,137+i%2,15-i*2,{z1,z3,z5}) end
  end
  oval(q1,88,137,57,2)
  h(q4,64,112,137)
 end)
 ink('03  Tide rune',r5,function()
  if not on then return end
  for _,s1 in ipairs({-1,1}) do
   for i=1,5,2 do
    loz(cycle(t+i,p5,p5,r6,r7,r6,p5),88+s1*(46-.58*i*i-i*.7),126-14*i,2,3)
   end
  end
  for i=1,12 do
   local offset=(t*4+i*17)%48
   local x=88+30*sin(i*3.6+t*.09)
   if offset<42 then vert(p5,x,127-offset,129-offset) end
  end
  h(p5,66,110,137)
 end)
end,13)

local function beaconTower()
 local r=prng(2375)
 for i=0,6 do
  local w=27-i*2
  local y=194-i*16
  rect(q2,72-w,y-16,72+w,y)
  rect(q3,69,y-16,70+w,y)
  rect(q4,72-w+2,y-14,67,y-2)
  box(n0,72-w,y-16,72+w,y)
  h(q6,73-w,71+w,y-15)
  line(q1,64+i%2*12,y-14,64+i%2*12,y)
  for qx=1,10 do
   local ax=r(76-w,68+w)
   h(choose(r,{q2,q3,q4}),ax,ax+2,r(y-13,y-1))
  end
 end
 for i=0,2 do
  local y=198-i*6
  rect(e2,35+i*5,y-6,109-i*5,y)
  box(n0,35+i*5,y-6,109-i*5,y)
  h(m6,36+i*5,108-i*5,y-5)
 end
 rect(j2,44,77,100,85) box(n0,44,77,100,85)
 rect(w4,49,86,95,89) h(g5,47,97,84)
 for _,x in ipairs({51,91}) do
  rect(w1,x-3,38,x+3,77)
  rect(t5,x-1,38,x,77)
  for _,j in ipairs({43,70}) do rect(g3,x-5,j,x+5,j+3) h(g6,x-4,x+4,j+1) end
 end
 for i=0,7 do
  local w=32-i*4
  local y=40-i*3
  rect(b2,72-w,y-4,72+w,y)
  h(b4,73-w,71+w,y-3)
  h(n0,72-w,72+w,y)
  for j=0,w//4 do h(b5,72-w+j*8,74-w+j*8,y-2) end
 end
 vert(g3,72,6,16) loz(g5,72,7,3,6) dot(g7,71,6)
 chain(w1,{44,36,72,14,100,36},3)
 path(t6,{44,35,72,13,100,35})
 rect(w1,37,39,107,43) h(g4,37,107,39)
 poly(b2,{58,87,86,87,86,148,72,163,58,148},n1)
 path(t6,{60,89,60,147,72,159,84,147,84,89})
 loz(t6,72,120,10,19) loz(q1,72,120,7,15) loz(g5,72,120,4,9) loz(g7,72,120,2,5)
 for _,x in ipairs({23,119}) do
  pebble(x,200,15,{z2,z4,z6})
  for i=1,12 do line(choose(r,{l2,l3,l4,l5}),x,198,x+r(-11,11),r(178,197)) end
 end
end
job('World','Harbour_Light',144,208,72,203,tags('Cold',{'Burning',12,100},'Shutter'),function(t,tag,k)
 local lit=tag=='Burning'
 ink('01  Lamp chamber',b3,function()
  if tag=='Shutter' then
   -- Matches the glazed chamber of B12_Lighthouse, centred on the upper lens.
   rect(q1,52,175,92,207)
   for i=0,5 do
    local u=54+i*6
    rect(q2,u,176,u+4,207)
    vert(q4,u,176,207)
    line(q3,u,191,u+4,186)
   end
   h(j1,53,91,193) h(m5,53,91,194)
   for _,u in ipairs({52,72,92}) do
    rect(j1,u-1,175,u+1,207) vert(w5,u,176,207)
   end
   for _,j in ipairs({193,195,207}) do h(j0,52,92,j) end
  else
   rect(n0,51,39,91,76)
   rect(lit and w4 or q1,53,42,90,76)
   rect(lit and g3 or q2,58,44,86,71)
   if lit then
    oval(g5,72,59,13,12)
    loz(g6,72,59,9,11)
    oval(g7,72,59,5+round(sin(t*pi/6)*2),9)
   else
    loz(q3,72,59,10,14) loz(q4,72,59,5,11)
   end
   beaconTower()
   h(w1,50,93,52) h(w1,50,93,67)
   for _,x in ipairs({60,84}) do vert(w1,x,43,77) end
  end
 end)
 ink('02  Gilt finials',g4,function()
  if lit then
   star(g7,72,59,8+round(sin(t*pi/6)*3))
   star(g6,72,7,cycle(t,1,2,3,2,1,0))
  end
 end)
end,7)

job('World','Sea_Grass',96,48,48,45,tags({'Reeds',12,130},{'Poppies',12,130}),function(t,tag,k)
 ink('01  Blades',l5,function()
  local r=prng(3841)
  local reed=tag=='Reeds'
  for i=1,112 do
   local x=r(10,84)
   local y=r(41,45)
   local ht=round(r(6,reed and 38 or 22)*(1-abs(x-46)*.016))
   local hue=choose(r,reed and {b1,b2,b3,l3,l4} or {l2,l3,l4,l5,l4})
   local skew=sin(pi*t/6+x*.05)*ht*.13+r(-6,5)
   local tip=x+skew
   chain(hue,{x,y,x+skew*.26,y-ht*.58,tip,y-ht},1)
   if i%5==0 then
    if reed then
     lineband(t3,tip,y-ht,tip+1,y-ht-5,3)
     line(t6,tip,y-ht,tip+1,y-ht-4)
    else
     oval(i%2==0 and r4 or g4,tip,y-ht,2,1) h(i%2==0 and r6 or g6,tip-1,tip+1,y-ht-1)
     dot(g6,tip,y-ht)
    end
   else
    line(reed and b5 or l6,tip,y-ht,tip-skew*.4,y-ht+3)
   end
  end
 end)
end,6)


-- Chart of Highwater. Labels, routes, the royal standard and state overlays live in Godot.
local function crosswind(x,y)
 local tone=hex('7a997e')
 local dark=hex('355963')
 for _,d in ipairs({-1,1}) do
  poly(tone,{x,y+d*23,x-4,y,x+4,y})
  poly(tone,{x+d*18,y,x,y-4,x,y+4})
  poly(dark,{x,y+d*23,x,y,x+4*d,y})
  poly(dark,{x+d*18,y,x,y,x,y-4*d})
 end
 loz(q0,x,y,4,4) loz(t6,x,y,3,3)
end
job('UI','Highwater_Chart',744,204,0,0,tags('Passage'),function()
 local function band(x)
  local pct=(x-372)/372
  local width=math.sqrt(max(0,1-pct*pct))
  local left=width*(45+15*cos(x*.025)+sin(x*.071)*6+4*cos(x*.125))
  local right=width*(41+10*cos(x*.033)+sin(x*.064)*7+3*cos(x*.135))
  return 107-round(left),107+round(right)
 end
 ink('01  Soundings',q2,function()
  rect(hex('0c2738'),0,0,743,203)
  local r=prng(593)
  for y=1,202,3 do
   for i=1,28 do
    local u=r(0,742)
    h(choose(r,{hex('0e2b3c'),hex('102f41'),hex('153949'),hex('0d2a3c')}),u,u+r(2,20),y)
   end
  end
  for i=0,14 do vert(hex('18384a'),12+52*i,0,203) end
  for y=0,4 do h(hex('18384a'),0,743,y*52+6) end
  for i=1,68 do
   local x,y=r(5,737),r(19,192)
   path(hex('2c5661'),{x-4,y,x-2,y-2,x,y,x+2,y-2,x+4,y})
  end
  with(48,32,crosswind,0,0)
  for j=0,2 do
   local colr=j==2 and hex('28616a') or hex('1b4657')
   for i=1,742 do
    local yy,yy1=band(i)
    local amt=28-10*j+cos(i*.12)*5
    if i%9<6 then
     dot(colr,i,yy-amt) dot(colr,i,yy1+amt)
    end
   end
  end
 end)
 ink('02  Stepped coast',l4,function()
  local r=prng(45917)
  local wiggle=0
  for x=5,738 do
   local yy,yy1=band(x)
   wiggle=clamp(wiggle+r(-1,1),-3,3)
   local aa=yy+wiggle
   local bb=yy1-r(-1,2)-wiggle
   vert(hex('255968'),x,aa-6,bb+10)
   vert(hex('528788'),x,aa-3,bb+7)
   vert(hex('b9b685'),x,aa-1,bb+3)
   vert(hex('745f53'),x,aa+2,bb+2)
   vert(hex('8d996f'),x,aa+2,bb)
   vert(hex('427468'),x,aa+4,bb-3)
   vert(hex('38605b'),x,aa+10,bb-7)
   if x%6==0 then vert(hex('665948'),x,bb-1,bb+2) end
   for j=1,5 do
    local y=r(min(aa+6,bb-4),bb-4)
    h(choose(r,{hex('406961'),hex('335954'),hex('437568')}),x,y%4+x,y)
   end
  end
  for _,a1 in ipairs({{37,151},{94,161},{223,51},{464,52},{559,159},{699,157},{717,53}}) do
   local x,y=table.unpack(a1)
   oval(hex('26616a'),x,y,11,6) oval(hex('959870'),x,y,8,4) oval(hex('517362'),x,y-1,7,3)
  end
 end)
 ink('03  Forests and ridges',l3,function()
  local r=prng(199)
  for i=1,170 do
   local x=r(32,701)
   local yy,yy1=band(x)
   local y=r(yy+9,yy1-7)
   if x>510 and x<646 then
    poly(hex('8b895c'),{x-6,y-2,x+9,y-5,x+18,y,x+2,y+3})
    line(hex('b29c64'),x-4,y-2,x+10,y-4)
   elseif x<243 or x>303 and x<457 then
    local hh=r(5,12)
    poly(hex('1b4047'),{x-4,y,x,y-hh,x+4,y})
    poly(hex('5a8961'),{x-3,y-1,x,y-hh,x,y-1})
   end
  end
  for _,mount in ipairs({{61,93},{77,88},{196,77},{212,76},{231,83},{301,79},{453,85},{466,80},{479,88},{655,93}}) do
   local x,y=table.unpack(mount)
   local high=r(13,24)
   poly(q2,{x-16,y,x,y-high,x+16,y})
   poly(q5,{x-16,y,x,y-high,x-2,y-3})
   poly(n6,{x-7,y-high+8,x,y-high,x+7,y-high+9,x+1,y-high+6,x-3,y-high+10,x-4,y-high+7})
  end
 end)
 ink('04  The causeway',g5,function()
  for i=21,722 do
   local y=105
   vert(hex('264046'),i,y-2,y+3)
   vert(hex('b7a169'),i,y-1,y+1)
   if i%8<5 then dot(hex('ffdc8a'),i,y) end
  end
  for i=1,742 do
   local a=i%24==0 and 5 or i%6==0 and 2 or 0
   if a>0 then vert(hex('60918a'),i,0,a) vert(hex('60918a'),i,203-a,203) end
  end
 end)
end)

local function keep(x,y,hgt,ww,roof)
 rect(q0,x-ww,y-hgt,x+ww,y)
 rect(m5,x-ww+1,y-hgt,x+ww-1,y-1)
 rect(m3,x,y-hgt,x+ww-1,y-1)
 h(m7,x-ww+1,x+ww-1,y-hgt+1)
 rect(q0,x-1,y-hgt+4,x+1,y-hgt+9) vert(g5,x,y-hgt+5,y-hgt+8)
 if roof then
  poly(q2,{x-ww-2,y-hgt,x,y-hgt-11,x+ww+2,y-hgt},q0)
  poly(b4,{x-ww-1,y-hgt-1,x,y-hgt-9,x-1,y-hgt-2})
 end
end
job('UI','Chart_Marks',44,48,22,44,tags('Cape','Mill','Resin','Rift','Wall','Keep','Salt','Windmill','Port','Light','Danger','Whole'),function(t,tag,k)
 ink('01  Terrain',q2,function()
  oval(q0,22,43,18,3)
  h(t5,8,36,42)
 end)
 ink('02  Cartouche',g5,function()
  if tag=='Cape' or tag=='Light' then
   poly(m6,{13,41,17,15,28,15,31,41},q0)
   poly(r4,{16,25,28,20,29,26,15,31})
   rect(q0,14,10,30,18)
   rect(tag=='Cape' and q4 or g5,17,11,27,16)
   if tag=='Light' then star(g7,22,13,6) end
   poly(b3,{12,10,22,2,32,10},q0)
   rect(j1,20,35,24,41)
  elseif tag=='Keep' then
   keep(22,41,25,7,true) keep(10,41,17,5,true) keep(34,41,17,5,true)
   rect(q0,18,33,26,41) oval(q0,22,33,4,3)
   vert(t6,22,0,7) poly(r5,{23,1,33,3,23,5})
  elseif tag=='Mill' or tag=='Windmill' then
   keep(18,41,tag=='Mill' and 17 or 23,9,true)
   if tag=='Mill' then
    oval(w1,28,31,11,11) oval(t5,28,31,10,10) oval(q1,28,31,8,8)
    for i=0,7 do line(t5,28,31,28+9*cos(i*pi/4),31+9*sin(i*pi/4)) end
    loz(g6,28,31,3,3)
   else
    for i=0,3 do
     local a=i*pi*.5+pi*.24
     lineband(w1,21,20,21+20*cos(a),20+20*sin(a),7)
     lineband(t7,21+cos(a)*6,20+sin(a)*6,21+19*cos(a),20+19*sin(a),4)
    end
    loz(g5,21,20,3,3)
   end
  elseif tag=='Resin' then
   chain(j1,{19,42,21,25,18,11},6)
   for i=0,3 do
    local x,y=17+9*cos(i*1.6),18+8*sin(i*1.6)
    oval(l1,x,y,10,8) oval(l4,x,y-2,9,6) oval(l5,x-2,y-5,6,3)
   end
   gemstone(29,40,17,0,amber)
  elseif tag=='Rift' or tag=='Danger' then
   for _,sg in ipairs({-1,1}) do
    chain(q0,{22+sg*13,41,22+sg*12,24,22+sg*6,17},8)
    chain(q4,{22+sg*13,41,22+sg*12,24,22+sg*6,17},5)
   end
   loz(tag=='Danger' and r5 or p4,22,32,6,9)
   loz(q0,22,32,3,6) vert(p7,22,30,34)
  elseif tag=='Wall' or tag=='Whole' then
   for x=9,36,6 do
    local y=x==21 and 16 or 21
    poly(tag=='Whole' and t5 or m3,{x-3,41,x-3,y,x,y-5,x+3,y,x+3,41},j0)
   end
   rect(w1,5,33,38,37) h(t6,5,38,34)
   if tag=='Whole' then loz(b5,21,30,6,9) loz(g6,21,30,3,6) end
  elseif tag=='Salt' then
   gemstone(16,41,21,-7,crystal) gemstone(23,41,34,2,crystal) gemstone(30,41,21,7,crystal)
  elseif tag=='Port' then
   vert(j0,20,6,37)
   poly(s7,{18,9,5,30,18,26},m2)
   poly(t7,{22,9,38,29,22,26},m2)
   poly(w4,{3,30,22,34,42,30,34,41,11,41},j1)
   h(t6,8,37,35)
   vert(b4,26,15,27) vert(b4,28,18,27)
   poly(r4,{20,6,32,8,20,11})
  end
 end)
end,6)
