-- The construction and sailing documents share their hull. Waterline marked at (144,190).
local HULL='B11_Shipyard'
local function ship(k,tag)
 local ashore=tag=='Keel' or tag=='Ribs' or tag=='Clad' or tag=='Rigged'
 local bare=tag=='Keel' or tag=='Ribs'
 local launch=tag=='Launch'
 local furled=tag=='Moored'
 local sail=(not ashore or tag=='Rigged')
 local dx=launch and cycle(k,0,1,2,3,5,7,8,8) or 0
 local dy=launch and cycle(k,0,0,1,2,4,5,4,3) or ashore and 0 or cycle(k,1,0,-1,-2,-2,-1,0,1)
 local function timber()
  chain(j0,{64,127,79,157,111,185,185,186,228,167,252,127},8)
  chain(j4,{64,127,79,157,111,185,185,186,228,167,252,127},5)
  path(w6,{65,125,80,156,111,184,185,185,228,165,252,126})
  beam(100,183,198,191)
  for i=1,5 do peg(91+i*19,187) end
  brace(66,122,87,170,3,1);brace(254,119,223,172,4,1)
 end
 if ashore then
  locked('01  Slipway',w4,oldpart,HULL,1,1)
  locked('02  Crane & hoist',j5,oldpart,HULL,1,2)
 end
 if ashore then ink('03  Keel and ribs',j5,function()
  move(dx,dy)
  if bare then
   timber()
   if tag=='Ribs' then
    for j=0,9 do
     local u=89+15*j
     local v=round(187-21*((j-4)/5)^2)
     local y=round(130+10*sin(j*.33))
     local q=(j-4)*2
     brace(u,v,u+q,y,3,0)
     line(w5,u-1,v,u+q-1,y+1)
     h(w6,u+q-2,u+q+2,y)
     peg(u,v-2)
    end
    chain(w1,{73,136,98,141,143,147,204,142,247,128},4)
    path(w6,{73,135,98,140,143,146,204,141,247,127})
   end
  end
 end) end
 ink('04  Mast',w3,function()
  if sail then oldpart(HULL,1,3,dx,dy) end
 end)
 ink('05  Sailcloth',s6,function()
  if not sail then return end
  if not furled then oldpart(HULL,k+1,4,dx,dy)
  else
   move(dx,dy)
   for j=0,7 do
    local x=89+15*j local y=39+floor(j*.6)
    poly(m2,{x,y,x+14,y,x+16,y+9,x+11,y+14,x+3,y+12,x,y+8})
    poly((j==1 or j==6) and b4 or m6,{x+1,y,x+13,y,x+14,y+8,x+10,y+12,x+4,y+11,x+1,y+8})
    line(s7,x+2,y+4,x+12,y+8);line(m4,x+2,y+6,x+9,y+10)
    line(w2,x+13,y,x+11,y+13)
   end
  end
 end)
 ink('06  Lines and colours',b4,function()
  if not sail then return end
  oldpart(HULL,k+1,{5,6},dx,dy)
  if furled then
   rect(Z,70,67,121,150);rect(Z,174,65,239,138)
   move(dx,dy)
   rope(w3,86,47,68,130,7);rope(w2,208,48,219,138,8)
   line(w6,75,141,121,146)
  end
 end)
 ink('07  Above the deck',w4,function()
  if not bare then oldpart(HULL,1,7,dx,dy) end
 end)
 ink('08  Navigation light',g4,function()
  if sail then oldpart(HULL,k+1,9,dx,dy)
   if not ashore then
    move(dx,dy)
    post(58,85,61,110,-1)
    h(w4,54,62,88) dot(g6,55,88)
    bind(58,98,61)
   end
  end
 end)
 if ashore then
  locked('09  Scaffold',w5,oldpart,HULL,1,8)
 else
  ink('09  Whitewater',b6,function()
   local r=prng(9213)
   for i=0,36 do
    local x=r(24,239)+round(5*sin(phase(k)+i))
    local y=r(187,197)
    if not furled or i%4==1 then
     local c=choose(r,{b3,q4,b5,n6,b6})
     h(c,x,x+r(3,21),y)
    end
   end
   for i=0,11 do
    local u=236-i*2+(k%4)*2
    local y=186-floor(9*math.sin(i*pi/12))
    if not furled then
     h(i%2==1 and b7 or b5,u,u+4,y)
     if i%3==1 then dot(n7,u+2,y-3-k%4) end
    end
   end
  end)
 end
end
job('Harbor','Shipwright',288,208,144,204,tags('Keel','Ribs','Clad',{'Rigged',8,150}),ship,11)
job('Harbor','Corsair',288,208,144,190,tags({'Launch',8,130},{'Sail',8,145},{'Moored',8,195}),ship,8)
job('Harbor','Quayside',128,80,64,76,tags('Middle','Bollards','Freight','Mooring','Steps','Fishery'),function(t,tag,i)
 locked('01  Braced beams',w2,function()
  for u=8,114,48 do
   post(u,52,u+7,75,-1)
   brace(u+3,71,u+18,54,3,-1)
   bind(u,64,u+7,true)
  end
  rect(j0,0,50,127,58)
  rect(w2,0,52,127,56)
  h(w5,0,127,52)
  h(w3,0,127,53)
  for i=3,119,17 do peg(i,55) end
  for y=0,79 do dot(get(0,y),127,y) end
 end)
 locked('02  Deck',w5,function()
  rect(w1,0,44,127,51)
  for x=0,127,16 do
   rect(w4,x,45,x+14,49)
   h(w6,x+2,x+12,45) h(w3,x+3,x+12,48)
   line(w2,x+13,45,x+14,50)
  end
  h(w5,0,127,50);h(w7,0,127,44)
  vert(w3,0,46,49);vert(w3,127,46,49)
  for yy=0,79 do dot(get(0,yy),127,yy) end
 end)
 ink('03  Marine fittings',q4,function()
  if i==1 or i==3 or i==5 then
   for _,u in ipairs({15,101}) do
    post(u,23,u+10,63) oval(j1,u+5,23,6,2) oval(t5,u+5,23,5,1)
    bind(u,26,u+10) bind(u,51,u+10,true)
   end
   rope(w0,20,32,106,32,13);rope(w6,20,31,106,31,13)
  end
  if i==2 then
   cask(82,45,13) crate(27,45,24) crate(47,45,19)
   crate(38,25,17) cask(103,45,8)
  elseif i==3 then
   for j=1,3 do
    oval(j0,79,45-j*3,17,5);oval(t4,79,44-j*3,16,4)
    oval(t2,79,44-j*3,11,3);h(w6,74,84,42-j*3)
   end
   path(w6,{85,40,78,47,57,47,49,55,51,64})
  elseif i==4 then
   ladder(52,37,75,20)
  elseif i==5 then
   for j=0,6 do
    local x=29+10*j
    line(b1,x,20,x+10,43);line(b3,x,20,x-4,42)
   end
   h(w5,23,105,20);h(w3,23,105,21)
   for x=33,103,18 do
    oval(r1,x,21,3,3);oval(r5,x,20,2,2)
    h(s6,x-1,x+1,19)
   end
   vert(n2,34,22,27);lamp(34,32,0)
  end
 end)
end,3)
-- A neutral row boat combining a saltern ferry and a working fishing skiff.
job('Harbor','Skiff',136,80,68,67,tags({'Drift',8,160},{'Row',8,120},{'Cast',8,140}),function(k,tag)
 local y=cycle(k,1,1,0,-1,-2,-2,-1,0)
 local row=tag=='Row'
 local q=row and cycle(k,-9,-5,1,7,11,5,0,-6) or 0
 ink('01  Oarsman',b3,function()
  move(0,y)
  local x=58+round(q*.25)
  poly(b0,{x-9,48,x-6,33,x+2,31,x+8,36,x+7,48})
  poly(b3,{x-8,47,x-5,33,x+1,32,x+6,36,x+6,47})
  with(x-32,5,function()
   Human.profile({blink=k==4},Human.warm,Human.cedar,true)
   poly(r2,{24,21,26,15,32,13,38,18,37,21});h(r5,26,37,19);h(w6,25,39,21)
  end)
  Human.arm(x-4,35,x-2,41,70-q//3,38,Human.linen,Human.skin)
 end)
 ink('02  Hull',w4,function()
  move(0,y)
  poly(j0,{12,37,39,45,87,45,121,35,116,53,98,65,36,65,21,53})
  poly(w3,{15,40,38,47,89,46,118,38,114,51,96,63,37,63,23,52})
  path(w6,{13,38,39,46,89,45,120,36})
  path(w5,{20,45,42,51,94,50,116,44})
  path(j2,{25,51,44,56,93,55,110,51})
  path(w5,{28,54,43,59,94,58,105,55})
  for _,u in ipairs({30,43,87,103}) do
   lineband(q0,u,46,u+3,58,4)
   line(q4,u,46,u+3,58)
   dot(g5,u,48)
  end
  vert(w1,117,21,37)
  lamp(117,22,k)
  if tag=='Cast' then
   local r=cycle(k,0,1,3,7,10,7,4,1)
   for j=0,5 do
    local x=77+6*j
    local Y=39+r+round(4*sin(k*.4))
    line(b4,x,38,x+5+j*2,Y+8)
    line(b5,x,39,x-1,Y+9)
    dot(r5,x,Y+7)
   end
  end
 end)
 ink('03  Sweeping paddle',t5,function()
  local u=43+q*2 local v=68+y+round(4*cos(phase(k)))
  chain(j0,{69-q//3,37+y,u,v},4)
  line(w6,69-q//3,37+y,u,v)
  local px=round((u*2+69-q//3)/3);local py=round((v*2+37+y)/3)
  lineband(w2,u,v,px,py,6);lineband(t5,u,v,px,py,3);line(w7,u,v-1,px,py-1)
 end)
 ink('04  Wake',b6,function()
  local r=prng(339)
  for j=0,15 do
   local x=r(5,116)+round(2*sin(phase(k)+j))
   h(choose(r,{b3,q5,b6}),x,x+r(3,10),r(65,72))
  end
 end)
end,8)

