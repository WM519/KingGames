-- Tidewatch | skyline and harbour
local function sailcross(x,y,angle,reach)
 for i=0,3 do
  local map,edge,patch=radial(x,y,angle+i*pi*.5)
  local L=reach
  patch(j0,{2,-3,L+2,-3,L+2,2,2,3})
  patch(j4,{3,-2,L+1,-2,L+1,1,3,2})
  edge(j6,{7,-2,L,-2})
  edge(j2,{12,1,L,1})
  -- Curved trailing cloth, finished with two vermilion bands.
  patch(j0,{22,0,L,0,L-1,23,49,19,22,15})
  patch(m6,{24,1,L-1,1,L-2,22,50,18,24,14})
  patch(s7,{24,2,L-1,2,L-2,17,50,15,24,12})
  patch(r3,{L-13,1,L-7,1,L-8,20,L-14,19})
  patch(r4,{L-13,2,L-7,2,L-8,16,L-13,16})
  edge(g4,{L-15,1,L-16,20})
  patch(r4,{29,1,32,1,32,14,29,13})
  for j=0,6 do
   local u=23+round((L-24)*j/6)
   local v=14+round(8*j/6)
   edge(t4,{u,1,u-1,v})
   edge(j1,{u-1,1,u-2,v+2})
   edge(t5,{u-1,v-2,u-3,v-2})
   dot(g6,map(u-1,0))
   dot(w6,map(u-2,v))
  end
  edge(w4,{23,6,L-1,8})
  edge(m5,{23,7,L-2,9})
  edge(j3,{22,15,48,19,L-1,23})
  edge(w5,{22,14,48,18,L-1,22})
  edge(n1,{17,-3,17,3})
  edge(g4,{16,-3,16,3})
  edge(g6,{16,-3,16,0})
  edge(j1,{4,4,20,13})
  edge(j4,{5,4,20,12})
 end
 oval(j0,x,y,12,12)
 oval(j4,x,y,11,11)
 oval(n1,x,y,9,9)
 oval(n3,x,y,8,8)
 for i=0,7 do
  local a=angle+i*pi/4
  dot(g6,x+round(7*cos(a)),y+round(7*sin(a)))
 end
 oval(n0,x,y,5,5)
 oval(g3,x,y,4,4)
 oval(g5,x-1,y-1,3,3)
 h(g7,x-2,x,y-3) loz(j2,x,y,1,1)
end
local function sack(x,y,k)
 with(x,y,function()
  poly(j0,{-7,-1,-8,-5,-6,-13,-3,-17,-5,-22,-1,-20,3,-22,5,-21,3,-16,7,-11,8,-2,6,0,-4,0})
  poly(t3,{-6,-2,-7,-5,-5,-12,-2,-17,-3,-20,1,-19,4,-21,2,-15,6,-11,7,-3,4,-1})
  poly(t5,{-5,-3,-6,-6,-4,-12,-1,-15,2,-13,5,-9,4,-4,3,-3})
  line(t7,-6,-6,-4,-12)
  line(t4,-1,-14,-2,-10)
  h(w1,-3,3,-16)
  h(w7,-3,2,-17)
  line(t4,3,-5,4,-10)
  if k then
   loz(w3,0,-8,2,3)
   dot(g4,-1,-9)
  end
 end)
end
local function windmill(t)
 still('01  Stone base',function()
  stone(57,174,159,234,8,4,441,function(x,y) return x<79 and 0 or x>132 and -2 or -1 end)
  coping(54,225,162,6)
  coping(51,231,165,4,-1)
  doorway(108,193,13,223,'stone')
  stair(91,224,125,3)
  window(75,202,6,11,'arched',false)
  window(141,202,6,11,'arched',false)
  flowerbox(66,213,17,172)
  flowerbox(132,213,17,429,p5)
 end,m5)
 still('02  Limewashed mill',function()
  poly(m0,{76,73,140,73,158,180,58,180})
  poly(m5,{77,74,139,74,156,180,60,180})
  poly(m6,{77,75,113,75,118,175,62,175})
  poly(s6,{78,76,90,76,79,175,62,175})
  poly(m4,{127,73,137,73,154,177,138,177})
  local r=prng(1282)
  for i=1,92 do
   local u,v=r(75,141),r(90,171)
   local c=(u<100 and m5 or m4)
   if u>133 then c=m3 end
   if r(4)==1 then c=(u<107 and m6 or m5) end
   h(c,u,u+r(1,5),v)
   if r(4)==2 then h(c,u+2,u+6,v-1) end
  end
  for j=0,9 do
   local u=75-j
   local v=85+j*8
   brick(u,v,u+7,v+7,5,1291+j)
   brick(210-u,v,217-u,v+7,3,921+j)
  end
  beam(69,118,147,122)
  beam(73,82,143,88,-1)
  window(108,142,10,18,'arched',true)
  post(91,132,95,157) post(121,132,125,157)
  h(j3,97,118,160) h(g5,99,113,160)
  for _,x in ipairs({84,132}) do 
   rect(j2,x-2,137,x+2,149)
   vert(n0,x,139,148)
   h(m7,x-3,x+3,150)
  end
 end,s6)
 still('03  Cap & finial',function()
  boards(73,74,143,94,8,-1)
  for x=68,143,10 do
   post(x,75,x+5,87,-1)
   h(w6,x+1,x+3,86)
  end
  beam(63,73,153,80,0)
  beam(72,92,144,98)
  for u=78,142,10 do peg(u,95) end
  roof(98,118,38,60,156,73,roof_blue)
  beam(95,35,121,39)
  pole(108,12,36)
 end,q4)
 layer('04  Mill pennant',function()
  banner(108,12,38,10,t,b,true)
 end,b5)
 still('05  Balcony',function()
  for _,u in ipairs({58,78,138,158}) do
   local side=u<108 and 1 or -1
   brace(u,169,u+side*15,193,4,-1)
   peg(u+side*13,191)
  end
  beam(49,167,167,175)
  beam(46,163,170,168,1)
  for x=50,166,9 do
   post(x,145,x+4,166)
   h(g3,x+1,x+3,145)
   peg(x+2,165)
  end
  beam(47,148,169,153)
  drape(144,151,15,29,b,true)
  h(w5,135,153,151)
  foliage(69,165,13,5,861)
  ivy(61,166,23,820)
  ivy(68,167,16,29)
  ivy(79,164,8,388)
 end,w5)
 layer('06  Wheat field',function()
  patchofrye(12,235,56,32,832,t)
  patchofrye(155,235,47,26,433,t+2)
 end,g5)
 still('07  Flour sacks',function()
  fence(12,235,68,14,18)
  fence(151,235,201,14,18)
  cask(163,234,9)
  sack(144,234,true)
  sack(156,234,false)
  sack(78,234,true)
  sack(64,234,false)
  foliage(15,229,7,4,237,-1)
  foliage(185,229,13,5,922,-1)
  sillgarden(8,235,83,622)
  sillgarden(137,235,206,901)
  grass(181,235,6,9)
  rock(90,235,5)
 end,l5)
 layer('08  Canvas sails',function()
  sailcross(108,102,pi*.25+pi*t/32,86)
 end,s6)
 layer('09  Porch lantern',function()
  vert(w1,85,174,187)
  lamp(85,191,t)
 end,g4)
end
building('B08_Windmill',216,240,windmill,{{'Turn',16,150}})


local function belltower(t)
 still('01  Roof wings',function()
  stone(39,164,217,235,9,3,124,function(x,y)
   if y<180 then return -1 end
   return x<135 and 1 or 0
  end)
  timberhouse(45,108,211,165,8,0)
  coping(32,226,224,6,-1)
  coping(28,230,228,5)
  for _,x in ipairs({42,75,181,214}) do
   stone(x-6,172,x+6,224,9,4,911+x)
   coping(x-8,218,x+8,7)
   coping(x-9,224,x+9,5,-1)
   coping(x-8,175,x+8,5,-1)
  end
  for _,x in ipairs({58,198}) do
   window(x,194,8,19,'arched',true)
   flowerbox(x-10,213,20,x*11,r5)
  end
  for _,x in ipairs({65,87,169,191}) do
   window(x,128,8,20,'arched')
  end
  beam(36,153,220,163)
  for i=0,10 do
   local x=36+i*18
   post(x,138,x+5,168)
   peg(x+2,158)
  end
  beam(32,138,224,144)
  beam(34,152,222,156,1)
  for i=0,18 do
   local u=34+i*10
   if u<92 or u>162 then
    post(u,162,u+5,172,-1)
    h(w5,u+1,u+4,172)
   end
  end
  beam(30,166,226,173)
  roof(71,185,73,23,233,106,roof_blue)
  beam(20,108,236,114)
  beam(64,72,192,76)
  finial(66,66,2) finial(190,66,2)
 end,q5)
 still('02  Timber gables',function()
  for _,u in ipairs({64,192}) do
   gable(u,79,30,111,j6,m5)
   window(u,96,6,11,'arched')
   beam(u-32,111,u+32,116)
   for i=-2,2 do
    peg(u+12*i,114)
   end
   post(u-23,116,u-18,142,-1)
   post(u+18,116,u+23,142,-1)
  end
 end,w5)
 still('03  Belfry',function()
  stone(91,77,165,232,9,4,2281,function(x,y) return x<119 and 0 or -1 end)
  post(99,53,107,107,0) post(149,53,157,107,0)
  brace(104,68,120,49,3,-1) brace(152,68,136,49,3,-1)
  beam(93,47,163,53)
  beam(98,78,158,84)
  for _,x in ipairs({102,154}) do
   bind(x-3,59,x+3,true)
   bind(x-3,72,x+3)
  end
  roof(126,130,17,85,171,46,roof_pine)
  beam(84,48,172,53)
  finial(128,10,3)
  h(g4,125,131,18)
  h(g6,126,129,18)
  coping(86,83,170,7)
  coping(85,139,171,6)
 end,b5)
 layer('04  Tolling bell',function()
  local swing=cycle(t,0,1,2,1,0,-1,-2,-1)
  local x=128+swing
  vert(n1,128,54,59)
  line(w6,128,55,x,59)
  oval(g2,x+swing,74,2,2)
  poly(j1,{x-12,72,x-8,68,x-6,61,x-2,57,x+2,57,x+6,61,x+8,68,x+12,72,x+11,74,x-11,74})
  poly(g3,{x-10,72,x-7,68,x-5,61,x-2,59,x+2,59,x+5,61,x+7,68,x+10,72})
  poly(g4,{x-7,71,x-4,62,x-2,59,x+1,59,x+3,66,x+4,71})
  line(g6,x-4,69,x-2,61)
  h(g5,x-5,x+4,64) h(g2,x-5,x+5,65)
  h(g5,x-10,x+9,71) h(g7,x-8,x-3,71)
 end,g4)
 still('05  Astronomical dial',function()
  oval(m2,128,113,25,25)
  oval(m6,128,112,24,24)
  oval(j1,128,112,23,23)
  oval(g3,128,112,21,21)
  oval(q0,128,112,19,19)
  oval(q1,128,112,17,17)
  oval(q2,128,112,11,11)
  for i=0,11 do
   local a=i*pi/6
   local x,y=128+round(cos(a)*16),112+round(sin(a)*16)
   if i%3==0 then loz(g5,x,y,2,2) dot(g7,x,y-1)
   else line(g5,x,y,128+round(cos(a)*14),112+round(sin(a)*14)) end
  end
  loz(b2,128,112,4,10) loz(b2,128,112,10,4)
  line(g3,127,112,120,105) line(g6,128,112,120,104)
  line(g4,129,112,139,104) line(g7,128,112,139,103)
  loz(g1,128,112,3,3) loz(g4,128,112,2,2) dot(g7,127,111)
  h(g6,120,125,92)
 end,g5)
 still('06  Entry & steps',function()
  for _,x in ipairs({90,166}) do
   stone(x-9,143,x+9,228,9,4,54+x)
   coping(x-10,141,x+10,6)
   coping(x-10,211,x+10,6)
   coping(x-13,218,x+13,9)
   drape(x,149,17,52,b,true)
   beam(x-11,146,x+11,150)
   peg(x-9,148,true) peg(x+9,148,true)
  end
  doorway(128,182,20,217,'stone')
  beam(102,148,154,154)
  h(w7,108,127,149)
  stair(102,216,154,5)
  for _,u in ipairs({82,174}) do
   brick(u-7,222,u+7,234,3)
   coping(u-8,219,u+8,5,0)
   coping(u-8,230,u+8,5,-1)
  end
  for _,x in ipairs({35,221}) do pole(x,67,118) end
 end,m5)
 layer('07  Banners',function()
  banner(35,68,26,10,t,b,true)
  banner(221,68,26,10,t+2,r,true)
 end,r4)
 still('08  Balcony planters',function()
  flowerbox(39,143,35,64,r5)
  flowerbox(179,143,31,47,p5)
  foliage(46,223,14,6,541,-1)
  foliage(207,224,13,6,489,-1)
  foliage(28,228,12,5,91)
  foliage(221,228,15,5,77)
  sillgarden(12,235,76,913)
  sillgarden(180,235,242,133)
  foliage(211,173,9,4,121)
  ivy(204,173,10,54) ivy(215,173,22,75)
  ivy(220,173,12,531,-1)
  ivy(45,146,39,541,-1)
  ivy(53,146,24,42)
  rock(63,235,5)
 end,l4)
 layer('09  Lamps',function()
  for _,x in ipairs({102,154}) do
   vert(j0,x,154,168)
   lamp(x,172,t+x)
  end
  if t==2 then star(g7,122,92,1) end
 end,g5)
end
building('B09_Guildhall',256,240,belltower)


-- Walls of Highwater. The middle 105 pixels at ground level are a clear passage.
local function keepwall(x,y,X,Y,rows,light,seed)
 local width=X-x
 stone(x,y,X,Y,rows,light,seed,function(a,b,u,v)
  local q=((a+u)*.5-x)/width
  local fall=(b-y)<8 and -1 or 0
  if q<.12 then return fall-1 end
  if q<.45 then return fall+1 end
  if q<.63 then return fall end
  if q<.84 then return fall-1 end
  return fall-2
 end)
 vert(e0,x,y,Y) vert(e0,X,y,Y)
end
local function merlons(x,y,X,number,height,shade)
 local w=(X-x)/(number-.38)
 for i=0,number-1 do
  local u=x+round(i*w)
  local v=u+round(.62*w)
  stone(u,y,v,y+height,6,shade or 4,u*13+y)
  coping(u-1,y-2,v+1,4,(shade or 4)-4)
 end
 coping(x-1,y+height,X+1,4,(shade or 4)-4)
end
local function capital(x,y,wid,shade)
 for a=x-wid+6,x+wid-5,11 do corbel(a,y+2) end
 coping(x-wid-2,y,x+wid+2,5,shade or 0)
end
local function hautturret(x,y,hw,Y,mat)
 local v=y+hw*2+13
 keepwall(x-hw,v-4,x+hw,Y,6,3,x*y)
 for u=x-hw+3,x+hw-1,7 do
  brick(u-2,v,u+2,v+9,3,u*x)
 end
 coping(x-hw-4,v-1,x+hw+4,5,-1)
 roof(x,x,y,x-hw-7,x+hw+7,v-3,mat)
 finial(x,y-4,1)
 if v+30<Y then
  window(x,v+17,4,10,'arched')
  coping(x-hw-1,v+32,x+hw+1,4,-1)
 end
end
local function greatlancet(x,y,hw,hgt)
 arch(e0,x,y,hw,y+hgt)
 arch(g1,x,y,hw-2,y+hgt-2)
 arch(g3,x,y,hw-3,y+hgt-3)
 for i=1,2 do
  local u=x+(i==1 and -4 or 4)
  arch(w1,u,y+4,4,y+hgt-2)
  arch(g4,u,y+5,3,y+hgt-4)
  rect(g5,u-1,y+5,u+2,y+hgt-7)
  vert(g7,u,y+4,y+8)
  h(g2,u-3,u+2,y+hgt-6)
  h(j2,u-3,u+3,y+12)
 end
 oval(j1,x,y-3,5,5)
 oval(g5,x,y-3,4,4)
 loz(g7,x,y-3,1,3)
 h(g6,x-2,x+2,y-3)
 rim(x,y,hw+1,y+hgt,3)
 coping(x-hw-5,y+hgt,x+hw+5,4,0)
end
local function walllight(x,y)
 rect(e0,x-3,y,x+3,y+15)
 line(m0,x-3,y,x,y-3) line(m0,x,y-3,x+3,y)
 rect(n0,x-1,y-1,x+1,y+14)
 h(m5,x-3,x+3,y+15) h(m6,x-3,x,y+15)
end
local function cornertower(x,left)
 keepwall(x-30,161,x+30,312,9,4,x*323)
 for j=0,2 do
  local y=292+j*7
  coping(x-31-j*3,y,x+31+j*3,7,-1)
 end
 coping(x-39,312,x+39,3,-1)
 coping(x-31,242,x+31,6,-1)
 for _,u in ipairs({x-13,x+13}) do walllight(u,264) end
 for _,u in ipairs({x-17,x+17}) do
  window(u,196,5,17,'arched',false)
  h(m6,u-6,u+6,216)
  brick(u-3,217,u+3,220,3)
 end
 capital(x,166,33)
 keepwall(x-34,146,x+34,166,7,4,x*468)
 coping(x-36,160,x+36,6,-1)
 for i=-2,2 do
  local u=x+12*i
  arch(e0,u,153,3,159)
  vert(j4,u-1,154,158)
  h(m5,u-3,u+3,160)
 end
 beam(x-38,141,x+38,145)
 roof(x-1,x+1,81,x-42,x+42,140,left and roof_blue or roof_pine)
 for u=x-36,x+36,9 do
  post(u,144,u+4,150,-1)
  peg(u+2,147)
 end
 -- Copper seams and an inset dormer on each turret
 gable(x,113,15,138,w6,m4)
 window(x,126,4,11,'arched',false)
 finial(x,77,2)
 drape(x,167,19,77,left and r or b,true)
 beam(x-14,164,x+14,169)
 peg(x-12,166,true) peg(x+12,166,true)
end
local function shieldcrest(x,y)
 with(x,y,function()
  poly(j1,{-14,-8,-9,-10,0,-11,9,-10,14,-8,12,4,8,11,0,16,-8,11,-12,4})
  poly(g3,{-13,-8,0,-10,13,-8,11,4,7,10,0,15,-7,10,-11,4})
  poly(g5,{-12,-8,0,-10,12,-8,10,4,6,9,0,14,-6,9,-10,4})
  poly(r2,{-11,-7,0,-9,10,-7,9,3,5,9,0,13,-6,8,-9,3})
  poly(r4,{-10,-6,0,-8,0,11,-6,7,-9,2})
  poly(b2,{0,-8,10,-6,8,3,5,8,0,12})
  loz(g5,0,1,8,3) loz(g5,0,1,3,9)
  loz(g6,0,0,2,4)
  loz(g2,0,1,1,2)
  dots(g7,{-9,-8,-6,-1,-3,-2,-1,-4,0,8,7,0})
  path(g6,{-13,-7,-11,4,-7,10,-2,13})
  -- Small diadem above the shield
  poly(w1,{-10,-10,-12,-19,-6,-15,0,-22,6,-15,12,-19,10,-10})
  poly(g4,{-9,-11,-11,-17,-6,-13,0,-20,6,-13,11,-17,9,-11})
  h(g6,-10,10,-11) h(g3,-9,9,-10)
  dots(g7,{-11,-18,0,-21,11,-18,-8,-12})
  loz(g6,0,-16,2,3) loz(r3,0,-16,1,1)
 end)
end


local function portcullis(t,tag)
 local f=({0,6,16,34,57,78,95,106})
 local rise=tag=='Lower' and f[8-t] or tag=='Raise' and f[t+1] or tag=='Open' and 106 or 0
 if rise>=104 then return end
 local endY=315-rise
 local upper=209
 for j=0,12 do
  local u=144+j*8
  local v=endY
  rect(n0,u-2,upper,u+2,v-7)
  rect(n2,u-1,upper,u+1,v-7)
  vert(n4,u-1,upper,v-7)
  poly(n0,{u-2,v-8,u+2,v-8,u,v})
  line(n4,u-1,v-8,u,v-2)
 end
 for j=0,4 do
  local sy=endY-15-j*21
  if sy>209 then
   rect(n0,138,sy,246,sy+6)
   rect(n3,138,sy+1,246,sy+4)
   h(n4,138,246,sy+1)
   for i=0,12 do
    local x=144+i*8
    h(n1,x-1,x+1,sy+3)
    dot(n6,x,sy+2)
   end
  end
 end
 if rise<75 then
  local y=endY-35
  loz(n0,192,y,8,8) loz(g2,192,y,6,6) loz(g4,192,y,4,4)
  vert(w1,192,y-1,y+2) h(w1,191,193,y-1)
  dot(g6,190,y-1)
 end
end
local function highwater(t,tag)
 still('01  Spires',function()
  hautturret(112,55,16,230,roof_blue)
  hautturret(272,55,16,230,roof_pine)
  hautturret(154,37,11,168,roof_blue)
  hautturret(230,37,11,168,roof_blue)
  pole(192,10,51)
 end,q4)
 layer('02  Dawn banner',function()
  banner(192,10,48,13,t,r,true)
 end,r5)
 still('03  High hall',function()
  keepwall(136,98,248,205,8,4,912)
  for _,x in ipairs({149,234}) do
   stone(x-4,102,x+6,185,9,4,x+234)
   coping(x-7,137,x+8,5,-1)
   brick(x-3,146,x+4,157,5)
  end
  for u=143,244,13 do corbel(u,99) end
  coping(129,97,255,6)
  roof(176,208,49,123,261,95,roof_pine)
  beam(170,46,214,51)
  h(g5,173,210,47)
  finial(174,43,1) finial(210,43,1)
  for _,x in ipairs({159,225}) do
   gable(x,73,12,94,w6,m5)
   window(x,84,3,8,'arched',false)
  end
  gable(192,63,19,96,w6,m6)
  window(192,80,6,13,'arched')
  for _,x in ipairs({166,192,218}) do greatlancet(x,127,10,21) end
  coping(135,154,249,6)
  for u=144,241,12 do corbel(u,159) end
  h(m5,146,240,159)
 end,m5)
 still('04  Curtain walls',function()
  for _,x in ipairs({68,248}) do
   stone(x,194,x+67,315,8,3,x+11,function(u,v)
    return (v<224 and -1 or 0)+(u>x+43 and -1 or 0)
   end)
   for a=x+6,x+64,12 do corbel(a,207) end
   coping(x-2,201,x+68,7)
   merlons(x,178,x+67,4,15,4)
   coping(x-2,283,x+69,6,-1)
   coping(x-2,306,x+69,9,-1)
   for _,u in ipairs({x+17,x+47}) do
    walllight(u,240)
    walllight(u,260)
   end
  end
 end,m4)
 layer('05  Iron portcullis',function()
  portcullis(t,tag)
 end,n4)
 still('06  Clear gate arch',function()
  stone(110,190,274,315,9,4,189,function(x,y) return (x>213 and -1 or 0)+(y<218 and -1 or 0) end)
  arch(e0,192,265,55,315)
  arch(Z,192,265,52,315)
  rim(192,265,55,315,10)
  for _,u in ipairs({131,253}) do
   coping(u-8,253,u+8,6)
   coping(u-9,301,u+9,6)
   coping(u-9,308,u+9,7,-1)
   vert(j1,u,260,294)
   post(u-2,270,u+2,290,-1)
   bind(u-2,282,u+2,true)
  end
  -- The arch is clear above ground, even when the portcullis is raised.
  arch(Z,192,265,52,315)
 end,m6)
 still('07  Gatehouse',function()
  for i=0,12 do corbel(108+i*14,193) end
  stone(103,174,281,196,7,4,781)
  coping(99,191,285,6)
  merlons(102,158,282,8,16,4)
  for x=112,272,16 do
   arch(e0,x,183,3,189)
   vert(j4,x-1,182,188)
   h(m6,x-3,x+3,189)
  end
  for _,u in ipairs({116,268}) do
   keepwall(u-13,201,u+13,310,8,4,173+u)
   capital(u,208,14,0)
   coping(u-16,199,u+16,8)
   coping(u-14,286,u+14,6)
   coping(u-16,293,u+16,8,-1)
   coping(u-18,302,u+18,8,0)
   coping(u-20,311,u+20,4,-1)
   drape(u,210,17,57,u<192 and r or b,true)
   beam(u-11,207,u+11,212)
   peg(u-9,209,true)
   peg(u+9,209,true)
  end
  shieldcrest(192,190)
 end,g4)
 still('08  Sea towers',function()
  cornertower(54,true)
  cornertower(330,false)
  for _,u in ipairs({54,330}) do pole(u,57,78) end
 end,q5)
 layer('09  Turret pennants',function()
  banner(54,57,36,11,t+3,r,true)
  banner(330,57,36,11,t+1,b,true)
 end,r4)
 still('10  Ivy & stonecrop',function()
  for i,x in ipairs({35,72,102,284,312,350}) do
   local sy=cycle(i,292,293,282,286,295,292)
   foliage(x,sy,11,5,121+x,-1)
   ivy(x-3,sy,12,467+x)
   ivy(x+5,sy,8,113+x)
  end
  for _,x in ipairs({27,66,342}) do
   foliage(x,164,10,4,341+x)
   ivy(x-7,165,23,x+472)
   ivy(x-3,165,10,x+261,-1)
   ivy(x+3,165,14,x+745)
  end
  foliage(247,194,13,5,228)
  ivy(240,194,23,559)
  ivy(245,195,9,542)
  foliage(102,202,11,4,438)
  ivy(104,203,21,930)
  ivy(96,203,11,441)
  foliage(23,307,11,5,241,-1)
  foliage(365,307,10,5,656,-1)
  for _,x in ipairs({30,82,110,275,303,354}) do
   foliage(x,308,15,6,931+x,-1)
   rock(x,315,6,-1)
   grass(x+7,315,6,7)
  end
  sillgarden(7,315,133,155)
  sillgarden(251,315,377,761)
 end,l4)
 layer('11  Gate fires',function()
  for _,x in ipairs({131,253}) do torch(x,268,(t+x//4)%8) end
  for _,x in ipairs({96,288}) do
   vert(w0,x,210,223)
   lamp(x,227,t+x)
  end
  if t==3 then star(g7,190,175,1) end
 end,g5)
end
building('B10_Highwater_Keep',384,320,highwater,{{'Closed',8,150},{'Raise',8,110},{'Open',8,150},{'Lower',8,110}})


local function squareSail(t)
 local v=cycle(t,0,1,2,2,1,0,-1,-1)
 local breeze=cycle(t,1,0,-1,-1,0,1,2,2)
 -- Billowing linen with two indigo gores. The feet of the sail follow the yard.
 for k=0,7 do
  local function point(j,d)
   local q=j/8
   local a=sin(d*pi)
   return round(90+q*117+4*d-4*a+v*d-q*(9*d+6*a)+a*breeze),round(41+q*4+d*(69+q*2)+(d^3)*sin(q*pi)*(10+v))
  end
  local c=k==1 or k==6
  local shadow=c and b2 or m4
  local mid=c and b3 or m5
  local lit=c and b4 or m6
  local shine=c and b5 or s7
  for i=0,83 do
   local p=i/84
   local u=p
   local a0,c0=point(k,u)
   local a1,c1=point(k+1,u)
   local e0,f0=point(k,u+1/84)
   local e1,f1=point(k+1,u+1/84)
   local tone=i<3 and shadow or i<9 and mid or i<61 and lit or mid
   if i>79 then tone=shadow end
   poly(tone,{a0,c0,a1,c1,e1,f1,e0,f0})
   if i>7 and i<75 then
    local w=round(sin(p*pi)*.68*(a1-a0-1))
    h(shine,a0+1,a0+w,c0)
   end
   dot(mid,a0,c0)
   if i>48 and i%2==0 and k==7 then dot(shadow,a1,c1) end
  end
  local s0,s1=point(k,1)
  local s2,s3=point(k+1,1)
  line(w3,s0,s1,s2,s3)
  dot(w6,s0,s1-1)
 end
 -- A compass rose woven into the central panel
 with(144+breeze,80+v,function()
  poly(b2,{0,-25,6,-7,23,-1,5,6,-2,26,-6,7,-22,0,-5,-6})
  poly(b4,{0,-23,0,0,-19,0,-4,-5})
  poly(b3,{20,0,0,0,-1,22,4,5})
  poly(b5,{0,0,-6,5,-18,1})
  poly(r3,{-14,-14,0,-7,13,-15,8,0,13,14,0,8,-14,14,-8,0})
  oval(g3,0,0,9,9)
  oval(g5,0,0,7,7)
  oval(b2,0,0,5,5)
  loz(g6,0,0,3,4)
  dot(g7,-1,-2)
 end)
end
local function yard(t)
 still('01  Wooden slip',function()
  for u=22,268,26 do
   post(u,162,u+8,202,-1)
   brace(u,196,u+15,171,3,-1)
   bind(u,191,u+8,true)
  end
  beam(13,176,275,184,-1)
  beam(16,192,272,201,-1)
  brace(59,135,126,197,6,-1)
  brace(181,199,240,135,6,-1)
  for u=30,256,23 do peg(u,197) end
 end,j4)
 still('02  Treadwheel crane',function()
  post(34,63,45,188)
  bind(34,79,45,true)
  bind(34,145,45,true)
  brace(42,113,74,69,4,0)
  beam(15,63,84,70,0)
  brace(19,69,40,51,3,0)
  brace(41,52,80,67,3,-1)
  bind(35,63,44)
  oval(j1,40,53,4,4)
  oval(w5,40,53,3,3)
  dot(g5,39,52)
  vert(w2,21,70,152) vert(w6,22,70,152)
  vert(w2,27,70,153)
  oval(j0,24,152,5,5) oval(n3,24,152,4,4) oval(n1,24,152,2,2)
  rect(j0,23,155,25,161)
  line(n2,24,161,20,161) vert(n3,20,159,161)
  vert(w3,72,69,100)
  vert(w6,79,69,100)
  oval(j1,76,99,6,6)
  oval(w4,76,99,4,4)
  oval(j1,76,99,2,2)
  vert(n1,76,104,112)
  path(n3,{73,110,73,113,75,115,78,114,79,111})
  for _,u in ipairs({19,58,73,79}) do peg(u,66) end
  beam(10,169,90,176)
  for _,u in ipairs({16,51,80}) do
   post(u,169,u+6,202)
   bind(u,182,u+6)
   bind(u,197,u+6,true)
  end
  cask(52,168,8)
  crate(64,169,17)
 end,w5)
 still('03  Spars & stays',function()
  post(146,21,153,168,0)
  pole(149,9,38)
  bind(146,47,153,true) bind(146,101,153)
  brace(180,144,267,96,3,1)
  post(86,87,90,154,-1)
  rope(j1,149,28,62,137,9)
  rope(w4,149,29,63,137,9)
  rope(j1,149,26,258,131,13)
  rope(w4,149,27,258,132,13)
  rope(w2,151,26,266,96,11)
  rope(w5,151,27,266,97,11)
  rope(w1,88,38,62,135,8)
  rope(w2,209,45,245,130,6)
  rope(w1,149,27,88,39,3)
  rope(w1,149,27,209,44,3)
  for i=0,4 do line(w3,150+i,38,111+i*5,151) end
  for i=0,10 do line(w4,143-floor(i*2.5),47+i*9,151-i,47+i*9) end
  line(j1,195,89,190,154)
  line(w3,196,89,191,154)
  for i=1,6 do
   h(w5,187+floor((6-i)/2),195,i*8+97)
  end
 end,w5)
 layer('04  Wind-filled mainsail',function() squareSail(t) end,s6)
 still('05  Yard & sail ties',function()
  for i=1,6 do line(i==1 and j0 or i==2 and w5 or i==6 and j1 or w3,83,34+i,215,39+i) end
  for i=0,8 do
   local x=91+round(116*i/8)
   local y=38+round(i/2)
   line(w1,x,y-2,x+2,y+5)
   line(t6,x-1,y-2,x+1,y+5)
  end
  bind(144,35,153)
  rope(w4,91,111,79,138,6)
  rope(w2,203,114,228,144,9)
 end,w6)
 layer('06  Sea pennant',function()
  banner(149,10,45,12,t,b,true)
 end,b5)
 still('07  Riveted hull',function()
  poly(j0,{58,122,75,128,89,130,94,138,120,142,170,143,208,140,235,135,249,123,258,117,255,142,244,158,232,170,212,181,191,189,113,189,98,185,85,174,72,159,66,141})
  poly(j3,{61,126,87,132,92,140,119,144,170,145,206,142,236,137,256,121,253,141,241,158,224,173,200,184,185,187,109,187,88,174,74,159})
  poly(j1,{74,151,102,160,144,165,201,161,230,154,248,147,237,162,220,174,188,186,111,187,87,173})
  for k=0,4 do
   local y=139+k*9
   local u=71+6*k
   local a=251-k*6-round(k*k*.55)
   local v=k<2 and 9 or 6
   local p={u,y-5,u+17,y+2,111,y+v,162,y+v+2,191,y+v,219,y+2,a,y-7}
   path(j0,p)
   for i=2,#p,2 do p[i]=p[i]-1 end
   path(k<3 and w5 or w3,p)
   if k>1 then
    for i=2,#p,2 do p[i]=p[i]-2 end
    path(j3,p)
   end
  end
  -- Gunwale and top rail
  path(g3,{61,125,89,131,96,139,124,142,158,143,201,141,236,134,255,119})
  path(g5,{62,124,89,130,96,138,124,141,158,142,201,140,236,133,255,118})
  h(g6,123,153,142)
  for i=0,7 do
   local u=97+i*18
   local v=round(151-8*((i-3)/4)^2)
   oval(j0,u,v,6,6)
   oval(g2,u,v,5,5)
   oval(i%2==0 and b3 or r3,u,v,4,4)
   loz(g5,u,v,2,2)
   dot(g7,u-1,v-1)
   h(t7,u-2,u+1,v-5)
  end
  poly(w1,{241,139,246,119,253,106,264,104,275,113,274,119,265,117,259,120,254,135,245,143})
  poly(w5,{245,136,248,120,255,108,264,106,273,113,273,117,264,115,256,119,251,134})
  path(g5,{244,134,248,117,254,107,263,105,270,110})
  poly(g4,{251,111,248,101,254,105,260,101,262,106})
  dot(g7,250,103) dot(g7,259,102)
  line(w2,254,112,266,110)
  rect(n0,260,110,263,112) dot(g7,261,111)
  line(g6,254,118,249,129)
  h(w0,270,274,115)
  -- Raised stern
  beam(58,117,89,123)
  for x=64,87,8 do post(x,111,x+3,129) end
  beam(58,107,91,112)
  path(g4,{58,112,61,127,70,139,73,152,84,166})
 end,j5)
 still('08  Front scaffolding',function()
  for _,x in ipairs({67,108,204,250}) do
   post(x-3,162,x+5,203)
   h(t5,x-2,x+4,163)
   bind(x-3,172,x+5)
   bind(x-3,192,x+5,true)
  end
  beam(46,185,274,191)
  for x=55,266,13 do peg(x,188) end
  brace(85,203,110,177,3,-1)
  brace(205,177,228,203,3,-1)
  ladder(162,155,203,15)
  crate(28,203,21)
  cask(62,203,9,1)
  crate(224,202,15)
  cask(253,203,8)
  grass(13,203,5,6)
  sillgarden(12,203,102,184)
  sillgarden(210,203,272,414)
 end,j5)
 layer('09  Running lights',function()
  vert(j1,56,88,101)
  h(j3,54,61,88)
  lamp(56,104,t)
  vert(j0,248,139,147)
  lamp(248,151,t+3)
 end,g5)
end
building('B11_Shipyard',288,208,yard)


local function lighthouse(t)
 still('01  Keeper hut',function()
  stone(30,247,100,280,8,3,1612)
  timberhouse(32,202,85,249,2,0)
  beam(25,198,91,203,-1)
  roof(43,85,169,17,97,196,roof_pine)
  gable(47,173,20,198,w6,m5)
  window(47,188,4,8,'arched',false)
  beam(20,198,86,203)
  window(47,217,9,21,'arched')
  flowerbox(37,238,20,247)
  post(26,201,31,267)
  cask(38,279,8)
 end,b5)
 still('02  Painted stone',function()
  local c=prng(99117)
  for y=94,258 do
   local span=24+floor((y-94)*.098)
   local x,X=106-span,106+span
   for u=x,X do
    local d=(u-x)/(X-x)
    local band=(y-111+round(d*22))%65<24
    local k=d<.06 and 4 or d<.18 and 6 or d<.41 and 7 or d<.60 and 6 or d<.73 and 5 or d<.87 and 4 or 3
    local e=band and r or m
    if band then k=k-2 end
    if y<116 then k=k-1 end
    if y<106 then k=k-1 end
    local f=floor((y-93)/7)
    if ((u+f%2*7)%15==1 and (u+f)%4==0) or (y-93)%7==0 and (u+f)%31<7 then k=k-1 end
    if (u-x)*(X-u)==0 then k=0 end
    dot(e[clamp(k+1,1,8)],u,y)
   end
  end
  for i=1,98 do
   local u,v=c(80,132),c(119,247)
   local col=get(u,v)
   local d=u<114 and m5 or m3
   local bright=u<114 and m7 or m5
   if col==r1 or col==r2 or col==r3 or col==r4 or col==r5 then
    d=u<115 and r3 or r1
    bright=u<115 and r5 or r2
   end
   h(d,u,u+c(1,5),v)
   if c(4)==2 then h(bright,u+1,u+3,v+1) end
  end
  keepwall(64,248,148,281,8,4,7831)
  coping(62,241,150,6)
  coping(59,269,153,7,-1)
  coping(56,276,156,7,-1)
  for _,y in ipairs({128,172}) do
   window(106,y,6,16,'arched',false)
   coping(96,y+16,116,4,-1)
  end
  doorway(106,229,12,268,'stone')
  stair(90,268,122,4)
  for _,u in ipairs({82,130}) do
   brick(u-4,222,u+4,228,4)
   vert(j1,u,224,235)
  end
 end,s6)
 still('03  Balcony & roof',function()
  for x=80,132,10 do corbel(x,101) end
  brace(79,118,68,95,4,-1) brace(133,118,144,95,4,-1)
  coping(75,99,137,6)
  beam(63,91,149,99)
  beam(60,91,152,95,1)
  post(81,50,87,92)
  post(125,50,131,92,-1)
  beam(75,48,137,54,1)
  rect(w1,87,53,125,91)
  roof(101,111,24,70,142,46,roof_pine)
  beam(68,48,144,53)
  for x=73,140,10 do
   post(x,52,x+4,58,-1)
   peg(x+2,55,true)
  end
  finial(106,19,3)
  pole(106,9,24)
 end,q5)
 layer('04  Beacon lens',function()
  local ang=t*pi/8
  local xo=106+round(16*sin(ang))
  local beam=cos(ang)
  rect(g1,87,55,125,88)
  for x=88,124 do
   local d=abs(x-xo)
   local L=clamp(3.2+beam*1.3+2.4*max(0,(14-d)/14),1,6)
   local v=round(L)
   vert(g[v],x,56,86)
   vert(g[max(1,v-1)],x,56,61)
   vert(g[max(1,v-1)],x,80,86)
   if d<=11 then
    local h=round(math.sqrt(121-d*d))
    vert(g[clamp(v+2,3,8)],x,71-h,71+h)
   end
  end
  if beam>.45 then 
   oval(g7,xo,71,6,9)
   h(g7,93,118,71)
  end
 end,g5)
 still('05  Glass & rail',function()
  for x=87,125,19 do
   rect(j1,x-1,54,x+1,90)
   vert(w5,x-1,55,87)
   vert(g3,x,55,87)
   rect(w2,x-3,56,x+3,59)
   h(g4,x-3,x+3,59)
  end
  h(w3,87,125,62)
  h(w4,87,125,63)
  h(w4,87,125,78)
  h(w7,89,100,64)
  h(g5,112,123,77)
  for i=0,10 do
   local x=66+i*8
   rect(n0,x-1,75,x+1,91)
   vert(n4,x,74,91)
   h(g3,x-1,x+1,76)
  end
  beam(62,74,150,78)
  h(w6,63,103,75)
  h(n0,65,147,89)
  for i=0,9 do peg(66+i*9,93) end
  for _,x in ipairs({66,146}) do
   post(x-2,73,x+2,91)
   finial(x,72,1)
  end
 end,w5)
 layer('06  Warning pennant',function()
  banner(106,9,34,10,t,r,true)
 end,r4)
 still('07  Coastal ivy',function()
  for i,x in ipairs({27,56,146,158}) do
   local y=273+i%3*4
   rock(x,y,13-i,-1)
   rock(x-10,y+1,7,0)
   rock(x+9,281,8,-1)
   grass(x-4,282,7,10)
  end
  foliage(21,277,11,5,911,-1)
  foliage(65,264,13,7,39,-1)
  foliage(145,270,13,8,261,-1)
  foliage(131,244,8,4,87)
  ivy(135,244,18,19)
  ivy(128,245,11,874)
  foliage(43,200,10,4,821,-1)
  ivy(39,201,9,182)
  ivy(34,201,24,275)
  sillgarden(11,283,86,214)
  sillgarden(129,283,175,307)
 end,l4)
 layer('08  Double lamps',function()
  lamp(82,238,t) lamp(130,238,t+2)
 end,g6)
end
building('B12_Lighthouse',184,288,lighthouse,{{'Beacon',16,150}})

