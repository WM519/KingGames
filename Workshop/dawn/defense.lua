-- Palisade upgrade path. The finished variant uses the five original layers.
local function cedar(x,y,wid,Y)
 post(x-wid,y+8,x+wid,Y,0)
 poly(j0,{x-wid,y+9,x,y,x+wid,y+9,x+wid,y+11,x-wid,y+11})
 poly(w4,{x-wid+1,y+9,x,y+2,x+wid-1,y+9,x+wid-1,y+10,x,y+9,x-wid+1,y+10})
 poly(w6,{x-wid+1,y+8,x,y+2,x,y+7,x-1,y+10,x-wid+1,y+10})
 line(w7,x-wid+1,y+8,x,y+2)
 line(w3,x+1,y+4,x+wid-1,y+9)
end
local function snapped(x,y,wid,Y)
 post(x-wid,y+5,x+wid,Y,0)
 poly(j0,{x-wid,y+8,x-wid,y+1,x-2,y+4,x-1,y+1,x+1,y+5,x+wid,y-2,x+wid,y+8})
 poly(w4,{x-wid+1,y+8,x-wid+1,y+4,x-1,y+6,x,y+3,x+1,y+7,x+wid-1,y+1,x+wid-1,y+9})
 line(w6,x-wid+1,y+3,x-1,y+6) line(w5,x+2,y+6,x+wid-1,y)
 vert(w7,x-wid+1,y+4,y+6) vert(w6,x,y+6,min(y+11,Y))
 vert(j2,x+1,y+8,min(y+17,Y))
end
local function cutlog(x,y,X,Y,rad)
 brace(x,y,X,Y,rad,0)
 oval(j0,x,y,rad,rad)
 oval(w5,x,y,rad-1,rad-1)
 oval(w2,x,y,rad-2,rad-2)
 oval(w4,x-1,y,max(0,rad-3),max(0,rad-3))
 h(w7,x-2,x,y-rad+1) dot(w6,x-1,y)
end
local function foot()
 local r=prng(1443)
 h(j0,13,104,83)
 for i=1,21 do
  local u=r(10,98) local y=r(79,82)
  h(choose(r,{m2,j3,w3,t3}),u,u+r(1,5),y)
 end
 rock(12,83,4,-1) grass(20,83,6,6,39)
 grass(91,83,6,4,64) rock(83,83,5)
 grass(99,83,4,7,114)
end
local function blueprint(t)
 for _,x in ipairs({17,95}) do
  post(x-2,51,x+3,83)
  h(w5,x-2,x+3,51) h(w7,x-1,x+1,51)
  h(w2,x-1,x+2,52)
  bind(x-2,57,x+3)
 end
 rope(j0,20,61,93,61,7)
 rope(w6,20,60,93,60,7)
 for i=0,2 do
  local x,y=33+i*23,65+cycle(i,0,2,0)
  local drift=cycle(t+i,0,1,2,1,0,-1,-2,-1)
  poly(b1,{x-3,y,x+4,y,x+drift,y+7})
  poly(b4,{x-2,y,x+3,y,x+drift,y+5})
  h(b6,x-2,x+1,y)
 end
end
local function timber()
 for _,x in ipairs({17,57,97}) do
  cedar(x,x==57 and 9 or 17,5,83)
  bind(x-5,35,x+5); bind(x-5,70,x+5,true)
 end
 brace(21,70,53,41,3,-1)
 brace(61,42,94,70,3,-1)
 beam(10,40,103,47,0)
 beam(10,66,103,73,-1)
 for _,x in ipairs({17,57,97}) do
  peg(x,43,true) peg(x,69)
 end
end
local function damaged()
 for i=0,7 do
  local x=23+i*10
  local y=cycle(i,19,24,23,38,46,53,37,61)
  if i<3 then cedar(x,y,5,82) else snapped(x,y,5,82) end
 end
 beam(14,67,102,74,-1)
end
local function pale(t,tag)
 ink('01  Stockade',j4,function()
  if tag=='Survey' then blueprint(t*2)
  elseif tag=='Frame' then timber()
  elseif tag=='Whole' then oldpart(wallID,t+1,1)
  elseif tag=='Cracked' then damaged()
  else
   for i=0,5 do snapped(20+i*13,cycle(i,49,57,61,63,68,58),5,82) end
   brace(7,75,46,51,4,-1)
  end
 end)
 ink('02  Braces & supplies',w5,function()
  if tag=='Whole' then oldpart(wallID,t+1,2)
  elseif tag=='Survey' then
   cutlog(34,77,75,77,5)
   cutlog(41,74,81,74,4)
   cutlog(51,77,88,77,5)
   bind(60,72,70)
   vert(w2,63,74,81) vert(w6,64,74,81)
  elseif tag=='Frame' then
   ladder(73,36,83,13)
   cutlog(25,77,63,77,5) cutlog(33,69,61,69,4)
   peg(44,44,true)
   rope(w2,17,31,96,33,6) rope(w5,17,30,96,32,6)
  elseif tag=='Cracked' then
   brace(19,74,60,49,5,0)
   beam(12,40,49,47,0)
   brace(52,45,98,69,4,0)
   beam(12,69,98,76)
   cedar(17,11,6,83)
   bind(11,30,23,true) bind(11,42,23) bind(11,69,23,true)
   snapped(57,37,6,83) bind(51,70,63,true)
   snapped(97,47,6,83) bind(91,70,103,true)
   peg(40,44) peg(73,56) peg(30,72)
   poly(j0,{44,40,52,42,48,44,52,45,45,47})
   line(w6,44,40,50,42)
   line(w4,49,45,54,44)
   path(j0,{34,41,32,43,35,44,31,47})
   path(j0,{68,51,69,55,66,57,70,59})
   line(w5,70,55,67,57)
   rope(w6,80,64,96,65,9)
   rope(j1,80,65,96,66,9)
   cutlog(75,78,102,77,4)
  else
   cutlog(14,76,65,67,5)
   cutlog(61,74,30,56,4)
   cutlog(81,78,44,78,5)
   cutlog(28,70,63,54,4)
   cutlog(90,70,104,77,4)
   bind(14,63,25,true)
   bind(79,71,90,true)
   for _,a in ipairs({{32,77,21,82},{45,74,64,81},{85,61,102,64},{81,59,102,61},{43,60,34,49}}) do
    local x,y,X,Y=table.unpack(a) lineband(j1,x,y,X,Y,3)
    line(w5,x,y-1,X,Y-1) dot(w7,x,y)
   end
  end
 end)
 ink('03  Standard',b5,function()
  if tag=='Whole' then oldpart(wallID,t+1,3)
  elseif tag=='Cracked' then
   drape(39,46,13,19,b,true)
   beam(28,43,51,47) peg(31,45,true) peg(47,45,true)
   poly(Z,{43,55,45,58,48,58,43,64,40,66,37,59,40,61})
   line(b5,43,54,42,58)
   poly(b1,{43,61,45,60,44,66,42,68})
   dot(g4,43,64)
  elseif tag=='Ruin' then
   poly(b0,{32,70,43,68,58,75,67,76,58,81,48,80,39,76})
   poly(b3,{35,70,41,69,56,76,64,76,59,79,49,79,43,75})
   path(b5,{36,70,44,71,51,75,57,75,63,77})
   path(g4,{38,73,47,78,55,80,59,79})
   loz(g5,50,76,4,1) dot(b2,50,76)
   brace(28,65,43,78,2,0)
  elseif tag=='Frame' then
   drape(57,18,11,18,b,true)
   h(w2,50,64,18) h(w6,50,64,17)
   if t==1 then star(g7,56,25,1) dot(g6,59,27) end
  end
 end)
 ink('04  Verge',l4,function()
  if tag=='Whole' then oldpart(wallID,t+1,4) else
   foot()
   if tag=='Cracked' then
    foliage(22,76,9,5,71,-1)
    ivy(33,47,10,328)
   end
  end
 end)
 ink('05  Flame and embers',g4,function()
  if tag=='Whole' then oldpart(wallID,t+1,5)
  elseif tag=='Cracked' or tag=='Ruin' then
   local x=tag=='Ruin' and 63 or 70
   local y=tag=='Ruin' and 68 or 54
   for i=1,4 do
    local f=(t+i*2)%8
    local u=x+round(i*4-9+sin(f*.83+i)*4)
    dot(cycle(f,g4,g5,r5,g3,r4,m3,e3,e2),u,y-2*f-i)
    if f<2 then dot(g6,u,y-2*f-i-1) end
   end
   h(r2,x-3,x+7,y)
   dots(g3,{x+2,y,x+5,y-1,x-2,y})
  end
 end)
end
job('Defense','Palisade',112,88,56,84,tags({'Survey',4,170},{'Frame',2,250},{'Whole',8,150},{'Cracked',8,150},{'Ruin',8,160}),pale,10)

