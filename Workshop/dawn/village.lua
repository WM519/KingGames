-- Stone-mason's set and the western range house
local function crackedFace()
 path(m0,{73,13,72,23,77,25,75,30,70,31,72,40,68,47,70,51,65,55,67,58,63,61})
 path(m6,{76,25,74,29,70,30})
 path(m5,{71,41,67,47,69,51,64,55})
 path(m2,{64,54,58,55,54,60,47,60,48,62,44,65})
 path(j0,{75,27,76,29,82,31,85,39,87,42})
end
local function collapse(k,s)
 local site=s=='Foundation' or s=='Scaffold'
 local hit=s=='Breach'
 local full=s=='Whole'
 local rubble=s=='Fallen'
 local old='B03_Rampart'
 ink('01  Foundations',m4,function()
  if full or hit then
   oldpart(old,k+1,1)
   if hit then
    poly(Z,{85,25,123,24,126,94,109,92,109,83,99,83,99,77,89,77,89,66,79,66,79,55,86,54})
    poly(m1,{67,62,83,64,103,83,109,97,72,97})
    for j=0,3 do
     local x=80+j*10 local y=55+j*10
     brick(x-5,y,x+2,y+8,3,j+39)
     h(m5,x-5,x,y)
    end
   end
  else
   stone(16,82,110,107,8,s=='Foundation' and 3 or 4,689)
   coping(14,101,113,6,-1)
   if not rubble then coping(14,80,113,5) end
   if s=='Scaffold' then
    stone(20,53,106,82,8,3,431)
    for i=0,3 do
     local u=25+i*17
     brick(u,45,u+15,52,i%2+3,20+i)
    end
    brick(29,38,42,44,4)
    brick(44,38,53,44,3)
    stone(18,62,32,94,7,4,13)
    coping(15,86,34,5)
   end
   if rubble then
    stone(16,62,39,83,7,3,436)
    stone(25,51,47,71,7,3,66)
    stone(38,71,66,83,7,2,622)
    stone(80,75,104,88,7,3,672)
    brick(19,50,29,61,4) brick(18,44,36,51,3)
    poly(m1,{51,72,80,80,91,74,101,81,110,100,88,101,59,99})
    stone(63,83,104,100,6,2,481)
    brick(63,74,80,83,3) brick(52,69,60,76,2)
   end
  end
 end)
 ink('02  Slabs',m6,function()
  if full or hit then
   oldpart(old,k+1,2)
   if hit then
    poly(Z,{80,2,120,2,121,70,88,70,88,51,78,51,79,41,85,40,85,32,77,32})
    brick(80,34,90,39,2,425)
    brick(77,42,85,48,4,259)
    crackedFace()
   end
  elseif site then
   if s=='Foundation' then
    for _,x in ipairs({13,105}) do
     post(x,53,x+5,106) bind(x,58,x+5)
    end
    rope(w1,15,63,107,63,6) rope(w6,15,62,107,62,6)
    banner(108,52,22,7,k,b,true)
   end
   local q=(s=='Scaffold' and 0 or 4)
   for i=0,2 do brick(10+i*15+q,82,23+i*15+q,90,4,92*i+32) end
   brick(14+q,74,27+q,81,5,233) brick(28+q,74,41+q,81,3,853)
   brick(24+q,66,35+q,73,4,227)
  else
   brick(48,77,66,84,3) brick(36,66,48,74,4)
   poly(m0,{54,60,67,56,74,70,61,75})
   poly(m3,{56,61,67,58,72,69,62,73})
   line(m6,56,61,65,58)
   poly(m0,{90,66,106,60,111,71,94,76})
   poly(m4,{91,67,105,61,110,70,95,75})
   line(m6,92,67,105,62)
  end
 end)
 ink('03  Work platform',w4,function()
  if s=='Scaffold' then
   brace(19,90,57,40,5,0)
   brace(68,40,108,87,5,0)
   for _,x in ipairs({16,59,102}) do
    post(x,27,x+8,103) bind(x,35,x+8) bind(x,75,x+8)
   end
   beam(10,38,115,45,0)
   beam(10,66,115,72)
   beam(10,94,115,100)
   for x=20,106,43 do peg(x,41) peg(x,69) peg(x,97) end
   ladder(83,29,107,14)
   rope(j1,21,27,106,27,6) rope(t6,21,26,106,26,6)
   brick(51,30,65,37,4) brick(66,31,78,37,3)
   brick(57,24,70,29,5)
  end
 end)
 ink('04  Sun standard',r4,function()
  if full or hit then
   oldpart(old,k+1,3)
   if hit then
    rect(Z,85,26,115,95)
    poly(Z,{51,80,56,68,61,75,64,65,66,70,71,65,76,50,80,78,74,90,47,91})
    path(g3,{53,77,56,70,58,73}) path(w1,{68,69,71,64,74,55})
    line(w2,74,59,79,55)
   end
  elseif rubble then
   brace(36,78,83,93,4,-1)
   poly(r0,{53,74,68,86,94,91,87,99,64,98,50,90})
   poly(r2,{54,76,68,87,91,92,86,98,65,97,51,89})
   path(r4,{57,79,64,87,73,90,80,96,91,93})
   line(g5,55,85,63,93) loz(g4,74,93,6,1) loz(g5,74,93,2,3)
  elseif s=='Scaffold' then
   drape(38,41,15,31,r,true)
   beam(26,40,50,44)
  end
 end)
 ink('05  Ivy & rubble',l4,function()
  if full then oldpart(old,k+1,4) return end
  if hit then
   oldpart(old,k+1,4);rect(Z,80,1,126,78)
  end
  local r=prng(5341)
  for i=1,hit and 15 or rubble and 17 or 6 do
   local x=hit and r(75,113) or r(12,115)
   local y=hit and min(107,r(85,101)+floor((x-82)*.2)) or r(95,107)
   rock(x,y,r(4,8),r(-1,1))
  end
  sillgarden(7,107,118,5132)
  grass(31,107,7,8,357) grass(89,107,6,6,84)
  if rubble then foliage(29,86,11,5,437) ivy(24,86,14,122) end
 end)
 ink('06  Signal fire',g4,function()
  if full then oldpart(old,k+1,5)
  elseif hit then torch(25,62,(k+3)%8)
  elseif s=='Scaffold' then
   vert(w1,108,45,49) lamp(108,54,(k*3)%8) if k==1 then dot(g7,106,54) end
  end
 end)
end
job('Defense','Rampart',128,112,64,108,tags({'Foundation',4,145},{'Scaffold',4,170},{'Whole',8,150},{'Breach',8,145},'Fallen'),collapse,5)

local tower='B04_Watchtower'
local function towerlayer(low,k)
 if low then oldpart(tower,k+1,{1,2,3})
 else oldpart(tower,k+1,{5,6,7,8,9,10,11}) end
end
job('Defense','Tower_Split',144,224,72,220,tags('Back',{'Front',8,150}),function(k,tag)
 ink('01  Truss and ladder',w4,function() if tag=='Back' then towerlayer(true,k) end end)
 ink('02  Near railing',w5,function() if tag=='Front' then oldpart(tower,k+1,{5,6}) end end)
 ink('03  Canopy & fire',b4,function() if tag=='Front' then oldpart(tower,k+1,{7,8,9,10,11}) end end)
end,3)
job('Defense','Tower_Garrison',144,224,72,220,tags({'Vacant',8,150},{'Manned',8,150},{'Shoot',8,{130,100,100,150,140,180,75,140}}),function(k,name)
 locked('01  Back',w2,towerlayer,true,0)
 ink('02  Bowman',l5,function()
  if name~='Vacant' then oldpart('03_Archer',k+(name=='Manned' and 1 or 17),nil,35,76) end
 end)
 ink('03  Railing and arrows',w4,oldpart,tower,k+1,{5,6})
 ink('04  Watch canopy',b4,oldpart,tower,k+1,{7,8})
 ink('05  Banner and lamp',g4,oldpart,tower,k+1,{9,10,11})
end,8)
-- A separate cultivated bed matches the existing mill but can also be tiled.
local function corn(x,y,len,grain,j,k,rng)
 local dx=round(len*.09*sin(phase(k)+j*.17)+j%3-1)
 local tx,ty=x+dx,y-len
 local high=grain and t6 or l5
 line(grain and t3 or l2,x,y,tx,ty)
 line(high,x+1,y-2,tx+1,ty)
 for u=1,2 do
  local dir=u==1 and 1 or -1
  local z=math.floor(len*.32)
  local v=y-math.floor(len*(.16+.17*u))
  local q=tx+dir*floor(2+len*.13)
  poly(grain and t4 or l3,{x,v,x+dir,v-z*.35,q,v-z,q-1*dir,v-z*.5})
  line(grain and t6 or l6,x,v-1,q,v-z)
 end
 if grain then
  for i=0,3 do
   local u=round(tx+dx*i*.2)
   line(t4,u-1,ty-i*2-1,u,ty-i*2)
   line(g5,u+1,ty-i*2-1,u,ty-i*2)
   dot(g6,u-1,ty-i*2-2)
   dot(t6,u+1,ty-i*2-2)
  end
  dot(g6,tx+dx,ty-10)
 end
end
local function wheatfield(k,tag)
 locked('01  Ploughed earth',w3,function()
  local r=prng(3763)
  poly(j0,{4,54,11,47,38,46,90,47,116,48,124,54,119,59,8,59})
  poly(w2,{5,54,13,48,37,47,92,48,116,49,122,55,119,58,9,58})
  for v=0,3 do
   for u=0,16 do
    local x=12+u*6+r(0,6)
    local y=48+v*3+r(0,1)
    h(choose(r,{w1,w3,w4,t3}),x,x+r(1,6),y)
   end
  end
  for u=12,110,12 do
   line(w1,u+3,49,u-4,58) line(w4,u+4,49,u-3,57)
  end
  grass(10,58,4,5,859) grass(117,58,6,7,862)
 end)
 ink('02  Far row',l4,function()
  local r=prng(531)
  if tag=='Fallow' then return end
  for j=1,26 do
   local u=11+j*4+r(-1,1)
   if tag=='Stubble' then line(t5,u,51,u+r(-1,2),r(43,49))
   else corn(u,51,tag=='Seed' and r(5,10) or tag=='Green' and r(14,24) or r(22,34),tag=='Ripe',j,k,r) end
  end
 end)
 ink('03  Near row',t5,function()
  local r=prng(331)
  if tag=='Fallow' then return end
  for j=1,24 do
   local u=14+j*4+r(-1,1)
   if tag=='Stubble' then line(w6,u,57,u+r(-2,1),r(50,53))
   else corn(u,57,tag=='Seed' and r(3,7) or tag=='Green' and r(10,22) or r(17,27),tag=='Ripe',j+3,k,r) end
  end
 end)
 locked('04  Marker stones',m5,function()
  rock(11,59,4) rock(18,59,2) rock(115,59,3)
  post(115,27,120,57);beam(108,29,125,37);peg(111,33)
  line(g5,115,35,120,31) h(w7,116,120,32)
  grass(114,59,5,5)
 end)
end
job('Production','Wheat',128,64,64,60,tags('Fallow',{'Seed',4,200},{'Green',6,160},{'Ripe',8,150},'Stubble'),wheatfield,5)
local function firewood(u,v)
 with(u,v,function()
  for i=0,2 do
   local x=v%2+i%2*4
   local y=-4-i*6
   beam(x-16,y-3,x+11,y+3,0)
   for j=0,1 do
    oval(j0,x-14+j*3,y,4,4)
    oval(w4,x-14+j*3,y,3,3)
    oval(w6,x-14+j*3,y-1,2,2)
    dot(w3,x-14+j*3,y)
   end
  end
  vert(w1,2,-20,-1) vert(w6,3,-20,-1)
  vert(w1,-6,-19,-1) vert(w5,-7,-19,-1)
 end)
end
function wheatBundle(x,y)
 with(x,y,function()
  for j=-5,5 do
   line(t3,j*2,-1,0,-14)
   line(t6,j*2+1,-2,1,-14)
   line(t5,0,-13,j*2,-26+j%3)
   for n=1,3 do dot(g5,round(j*2+n*.2*j),-25-n*2+j%3) dot(g6,j*2-1,-26-n*2+j%3) end
  end
  rect(r1,-5,-16,5,-12) h(r5,-5,5,-15)
  h(g4,-4,4,-13) dot(g7,0,-14)
 end)
end
job('Production','Supplies',56,48,28,44,tags('Logs','Sheaf','Block','Crate','Flour','Ore','Planks','Basket'),function(k,tag)
 locked('01  Ground',j1,function() oval(n0,28,42,17,1) end)
 ink('02  Goods',w5,function()
  if tag=='Logs' then firewood(29,42)
  elseif tag=='Sheaf' then wheatBundle(28,43)
  elseif tag=='Block' then
   for i=0,2 do brick(11+i*11,35,21+i*11,42,4) end
   for i=0,1 do brick(16+i*12,27,27+i*12,34,5) end
   brick(24,19,34,26,4)
  elseif tag=='Crate' then crate(15,43,25)
  elseif tag=='Flour' then
   poly(w1,{20,43,16,37,16,29,23,19,20,13,28,15,36,12,33,19,40,27,39,39,35,43})
   poly(t5,{21,42,17,36,18,29,25,19,22,15,29,16,34,14,31,19,39,29,38,37,34,42})
   poly(t6,{19,34,21,26,26,21,31,25,33,34,30,39,21,38})
   path(t7,{19,34,21,27,25,23})
   h(t1,23,33,19);h(t3,25,32,20);loz(t4,28,32,3,5);h(t6,26,29,31)
  elseif tag=='Ore' then
   rock(19,43,9,-1);rock(33,43,13,0)
   for i=0,3 do loz(q2,16+i*6,35-i%2*7,6,8) loz(q4,15+i*6,34-i%2*7,4,5) line(q6,12+i*6,32-i%2*7,16+i*6,28-i%2*7) end
  elseif tag=='Planks' then
   for i=0,2 do beam(6+i%2*4,35-i*6,46+i%2*4,42-i*6,1) end
   for _,u in ipairs({15,37}) do vert(w1,u,23,42) vert(t6,u+1,23,42) end
  else
   for i=0,4 do
    local x=16+i*6 local y=24-i%2*5
    oval(r2,x,y,5,5) oval(r4,x-1,y-1,4,4) dot(r7,x-3,y-2) line(l3,x,y-4,x+3,y-6)
   end
   poly(j0,{9,24,47,24,42,41,37,43,17,43,13,40})
   poly(t3,{11,25,45,25,41,40,37,42,18,42,14,39})
   for j=0,4 do h(t5,12+j,44-j,26+3*j) end
   for u=16,42,6 do line(t2,u,25,u+round((28-u)*.25),40) end
   beam(9,23,47,27,1)
  end
 end)
end,4)
-- Standalone extraction, toppled timber and a split trunk with shared roots
local function harvestTree(kind,t,tag)
 local use=kind=='Pine' and 1 or 0
 local x=80
 ink('01  Crown and boughs',l3,function()
  if tag=='Standing' or tag=='Notch' or tag=='Marked' then
   useart('Trees',use,0,0)
   if tag=='Notch' then
    poly(Z,{64,168,87,175,64,181})
    line(w4,73,170,85,175)
    line(w7,73,171,85,176)
    line(t6,74,178,86,175)
    line(t3,74,179,84,177)
   end
  elseif tag=='Stump' or tag=='Yield' then
   post(70,172,90,194,-1)
   brace(78,187,57,195,4,-1)
   brace(89,187,99,194,3,0)
   oval(j1,x,171,11,5)
   oval(t5,x,170,10,4)
   oval(t3,x,170,7,3) oval(t6,x,170,6,2)
   h(w3,77,82,170);h(t7,73,77,168)
   line(w1,83,171,89,173)
   grass(69,195,10,8);grass(92,195,7,6)
   rock(61,195,5,-1)
   rect(Z,0,196,159,199)
  end
 end)
 ink('02  Axe mark',g5,function()
  if tag=='Marked' or tag=='Notch' then
   local y=tag=='Notch' and 157 or 169
   local px=kind=='Pine' and 80 or 81
   lineband(j1,px-4,y-4,px+4,y+4,4) lineband(j1,px+4,y-4,px-4,y+4,4)
   lineband(g5,px-4,y-4,px+4,y+4,2) lineband(g6,px+4,y-4,px-4,y+4,2)
   if t==2 then star(g7,px-2,y-1,2) end
  end
 end)
 ink('03  Timber yield',t5,function()
  if tag=='Yield' then firewood(110,194);firewood(86,192) end
  if tag=='Notch' then
   for i=0,3 do
    local u=69-(i+2)*(t+1)
    local y=174-3*t+t*t+2*i
    line(w5,u,y,u+3,y+2) dot(w7,u,y)
   end
  end
 end)
end
for _,kind in ipairs({'Pine','Alder'}) do
 job('Production',kind..'_Felling',160,200,80,196,tags('Standing',{'Marked',4,160},{'Notch',5,90},'Stump','Yield'),function(k,tag) harvestTree(kind,k,tag) end,4)
end

