-- Nautical chart pieces, drawn on a grid smaller than the side view.
local function cone(x,y,r,hgt,c)
 poly(c[1],{x-r,y,x+1,y-hgt,x+r,y})
 poly(c[3],{x-r+1,y,x,y-hgt+2,x+r-1,y})
 poly(c[5],{x-r+1,y,x,y-hgt+2,x-1,y-4})
 h(c[6],x-r+2,x-1,y-1)
end
local function pinelet(x,y,ht)
 vert(w1,x,y-ht,y)
 for i=0,2 do
  local d=round(ht*.23)-i
  cone(x,y-3-i*3,d,ht-6-i,b)
 end
 dot(l6,x-1,y-ht)
end
local function hill(x,y,hw,ht,coat)
 local c=coat or q
 poly(e0,{x-hw,y,x-3,y-ht+1,x+1,y-ht,x+hw,y})
 poly(c[3],{x-hw+1,y-1,x-1,y-ht+2,x+hw-2,y-1})
 poly(c[5],{x-hw+3,y-1,x-2,y-ht+2,x-3,y-ht*.38,x-hw*.5,y-4})
 poly(c[6],{x-hw+3,y-1,x-hw*.37,y-ht*.61,x-hw*.6,y-5})
 poly(n7,{x-hw*.5,y-ht*.52,x-2,y-ht,x+hw*.45,y-ht*.5,x+1,y-ht*.65,x-4,y-ht*.45,x-3,y-ht*.69})
end
local function islet(i)
 local r=prng(5861+i*443)
 local p={}
 for k=0,47 do
  local a=k*pi/24
  local v=.86+.10*sin(a*4+i*2)+.1*cos(a*6-i)+r()*.08
  p[#p+1]=round(64+51*v*cos(a))
  p[#p+1]=round(59+21*v*sin(a))
 end
 local function inside(c,k,dy)
  local path={}
  for j=1,#p,2 do
   path[j]=round(64+(p[j]-64)*k)
   path[j+1]=round(59+(p[j+1]-59)*k)+dy
  end
  poly(c,path)
 end
 local land=({l,b,t,q,v,l})[i+1]
 ink('01  Shoals',b4,function()
  inside(b1,1.12,3) inside(b5,1.1,2)
  inside(b7,1.08,1)
  for k=0,30 do
   local x=r(8,107)
   local y=r(55,86)
   h(k%4==0 and b7 or b5,x,x+r(3,9),y)
  end
 end)
 ink('02  Cliffs',w3,function()
  inside(j0,1,0);inside(m3,.98,0)
  inside(w6,.98,-4);inside(t7,.94,-5)
  inside(land[3],.9,-6);inside(land[5],.84,-7)
  for j=22,107,3 do
   for y=83,55,-1 do
    if get(j,y)==m3 then
     vert(j%2==0 and m2 or t5,j,y-r(1,3),y)
     break
    end
   end
  end
  for m1=1,45 do
   local x=r(26,101);local y=r(38,63)
   if get(x,y)==land[5] then
    h(land[r(4,6)],x,x+r(1,3),y)
    if m1%3==1 then dot(land[7],x,y-1) end
   end
  end
 end)
 ink('03  Landmark',q4,function()
  if i==0 then
   for x=34,89,12 do pinelet(x,50,r(14,22)) end
   for _,x in ipairs({44,62,81}) do
    local hgt=x==62 and 24 or 17
    rect(e1,x-6,58-hgt,x+6,59)
    rect(m5,x-5,58-hgt,x+2,58) rect(m3,x+3,59-hgt,x+5,58)
    cone(x,58-hgt,9,14,x==62 and b or q)
    vert(j0,x,61-hgt,65-hgt) dot(g5,x,62-hgt)
   end
   vert(w0,62,10,22);banner(62,11,16,5,2,_G.r,true)
   rect(e1,41,50,86,61)
   rect(m4,42,49,85,59)
   for x=42,84,6 do rect(m5,x,47,x+3,50) end
   arch(j1,63,55,6,61);arch(n0,63,55,4,61)
   path(t7,{62,61,66,65,75,68})
   pinelet(89,59,13)
   pinelet(33,63,17)
  elseif i==1 then
   for j=1,18 do pinelet(r(27,91),r(45,62),r(10,28)) end
   for _,x in ipairs({41,76}) do
    rect(w2,x-6,48,x+6,57)
    rect(t5,x-5,49,x+4,56)
    cone(x,48,9,11,w);rect(w1,x-1,52,x+1,57)
    dot(g6,x-4,51)
   end
   path(b6,{48,35,52,41,54,42,55,49,67,53,63,59,57,61,59,67})
   path(b7,{60,62,57,63,59,67})
  elseif i==2 then
   poly(t4,{28,57,40,38,52,55,69,43,85,57})
   for _,x in ipairs({39,60,82}) do
    poly(m4,{x-8,54,x-3,17+x%8,x+3,17+x%8,x+6,54})
    poly(m6,{x-7,53,x-2,20+x%8,x,21+x%8,x+1,53})
    for j=1,3 do
     h(j1,x-5,x+4,29+j*7);h(t3,x-4,x+3,30+j*7)
    end
    rect(w2,x-6,16+x%8,x+5,18+x%8);h(g5,x-3,x+3,15+x%8)
   end
   for j=0,2 do
    local x=45+j*14
    poly(b3,{x-7,53,x+8,53,x+4,58,x-1,58})
    h(n7,x-4,x+6,54)
   end
   vert(w2,39,11,19);banner(39,11,15,5,1,b,true)
   for j=0,4 do h(q6,29+j*11,36+j*11,61+j%3) end
  elseif i==3 then
   hill(46,50,20,35,q);hill(83,53,19,33,q);hill(66,58,23,47,q)
   for j=1,10 do pinelet(r(24,97),r(54,65),r(11,20)) end
   line(n7,44,64,55,66)
   for i=1,15 do dot(v7,r(34,92),r(45,64)) end
  elseif i==4 then
   hill(44,54,16,28,v);hill(84,53,14,26,v)
   arch(v0,65,39,21,61);arch(p2,65,40,17,61);arch(n0,65,42,13,61)
   ring(65,43,13,2,{p4,v2});loz(r4,65,43,5,10);loz(g6,65,43,2,5)
   for _,x in ipairs({43,88}) do
    chain(p2,{x,57,x,39,x-8,29,x-8,20},3)
    path(r5,{x,50,x,38,x-7,28,x-7,19})
    line(p4,x-4,31,x+3,22)
   end
   for i=1,20 do dot(p5,r(43,84),r(58,63)) end
  else
   for _,x in ipairs({35,48,75,84}) do pinelet(x,r(46,56),r(9,23)) end
   poly(m1,{51,59,57,21,70,21,77,59})
   poly(s6,{53,59,58,22,65,21,67,58})
   for j=0,2 do
    local v=30+j*10
    poly(_G.r[4],{57-j,v,71+j,v-4,72+j,v+1,56-j,v+5})
   end
   rect(n0,53,13,74,24);rect(g5,58,16,69,21)
   cone(64,14,13,10,b)
   star(g7,64,18,4)
   h(w2,48,85,60) h(w4,49,83,59)
   vert(w1,80,61,66)
   poly(s6,{89,52,92,40,98,52})
   h(w2,87,99,54)
  end
 end)
 ink('04  Pier',t5,function()
  if i~=4 then
   local x=84+floor(i*1.2)
   for j=0,5 do
    h(w2,x-4,x+4,61+2*j);h(t5,x-3,x+3,60+2*j)
   end
   vert(j1,x-4,61,73);vert(j1,x+4,61,73)
   dot(g5,x+4,63)
  else
   h(p3,45,67,66) h(p4,53,62,68)
  end
 end)
end
job('Harbor','Archipelago',128,96,64,56,tags('Highwater','Pines','Saltern','Frost','Abyss','Lantern'),function(k,tag,i) islet(i) end,3)

local function rose(x,y,L)
 with(x,y,function()
  ring(0,0,L-4,3,{w1,t5,w2})
  ring(0,0,L-8,1,{t4})
  for j=0,15 do
   local a=j*pi/8
   local len=j%4==0 and L or j%2==0 and round(L*.72) or round(L*.43)
   local pos,stroke,fill=radial(0,0,a)
   local w=round(len*.22)
   fill(j1,{0,-w,len,0,0,w,-3,0})
   fill(j%4==0 and s6 or t5,{0,-w+1,len-2,0,0,0})
   fill(j%4==0 and r3 or b2,{0,0,len-2,0,0,w-1})
   dot(g7,pos(len-2,0))
  end
  oval(w1,0,0,8,8);oval(g4,0,0,6,6);oval(b1,0,0,4,4);loz(g6,0,0,2,3)
  dot(g7,-1,-2)
 end)
end
local function pennant(t)
 vert(j0,20,8,30);vert(w5,21,8,30)
 loz(t6,20,6,2,2)
 banner(20,8,15,8,t,r,true)
 oval(n0,20,31,5,1);h(t5,17,22,30)
end
job('Harbor','Waymarks',40,40,20,32,tags({'Arrival',8,155},'Safe','Storm','Beacon','Lock','Ship','Reef','Path','Vault'),function(t,tag)
 ink('01  Icon',w4,function()
  if tag=='Arrival' then pennant(t)
  elseif tag=='Safe' then
   poly(b0,{6,17,20,4,34,17,31,18,31,31,9,31,9,18})
   rect(w5,11,16,29,30)
   cone(20,17,13,11,b) arch(w2,20,23,4,30)
  elseif tag=='Storm' then
   for i=0,4 do
    oval(n1,9+i*5,15-i%2*3,6,6)
    oval(v3,9+i*5,14-i%2*3,5,5)
   end
   poly(g5,{21,16,26,16,22,22,26,22,15,34,18,26,14,26})
  elseif tag=='Beacon' then
   poly(s6,{14,31,17,14,23,14,27,31}) rect(r3,16,21,24,25)
   rect(j1,12,10,28,16);rect(g5,16,10,24,15)
   cone(20,10,10,7,b)
  elseif tag=='Lock' then
   ring(20,15,9,3,{w2,w6,w3})
   rect(n0,8,16,32,31) rect(t5,10,18,30,29)
   oval(j0,20,22,3,3);rect(j1,19,22,21,27)
  elseif tag=='Ship' then
   poly(w1,{4,23,35,23,30,30,10,30})
   h(t5,6,33,24);h(b6,8,35,32)
   vert(w3,20,5,25)
   poly(s7,{18,7,8,21,18,21})
   poly(b6,{22,7,32,21,22,21})
  elseif tag=='Reef' then
   hill(15,31,12,20);hill(26,30,10,14)
  elseif tag=='Path' then
   loz(b0,20,20,10,10);loz(t5,20,20,8,8);loz(g6,20,20,5,5)
  else
   oval(j1,20,16,13,8)
   rect(w1,7,16,33,31);rect(t4,9,17,31,29);rect(w4,10,11,30,17)
   for _,u in ipairs({12,26}) do rect(g3,u,11,u+2,29);vert(g6,u,12,28) end
   h(n1,7,33,19);loz(g5,20,20,3,4);vert(n0,20,20,22)
  end
 end)
 ink('02  Highlight',g5,function()
  if tag=='Arrival' then dot(g7,21,5)
  elseif tag=='Beacon' then star(g7,20,12,3)
  elseif tag=='Storm' then line(g7,18,23,22,16)
  else h(g6,17,22,30);dot(w7,19,29) end
 end)
end,8)
local nodes={{91,216},{214,119},{365,210},{474,95},{615,179},{496,298}}
local function chart(k,tag)
 locked('01  Soundings',b2,function()
  local rng=prng(13071)
  for y=0,391 do h(tint(q0,b2,round((.3+.69*sin(y*pi/392))*24)/24),0,703,y) end
  for x=38,693,45 do vert(q2,x,23,370) end
  for y=38,372,45 do h(q2,24,679,y) end
  for j=1,1760 do
   local x=rng(21,670);local y=rng(20,369)
   h(choose(rng,{q2,q2,q1,b2,b3,b2,b2}),x,x+rng(1,12),y)
  end
  for i=1,220 do
   local x=rng(26,666) local y=rng(30,361)
   path(q3,{x,y,x+2,y-1,x+4,y,x+6,y-1,x+8,y})
  end
  for _,p in ipairs(nodes) do
   local cx,cy=p[1],p[2]
   for j=1,3 do
    local rx=59+j*6 local ry=25+j*5
    for a=1,114 do
     local t=a*pi/57
     local u=cos(t)*rx local v=sin(t)*ry
     if sin(a*.19+j)>.02 then
      h(j==1 and b5 or b3,cx+u,cx+u+1,cy+v+14)
     end
    end
   end
  end
 end)
 locked('02  Compass & border',g5,function()
  for j=0,3 do box(({j0,w3,g4,j1})[j+1],5+j,5+j,698-j,386-j) end
  box(t4,14,14,689,377)
  for _,x in ipairs({15,688}) do
   for _,y in ipairs({15,376}) do
    loz(w1,x,y,11,11);loz(g4,x,y,8,8);loz(b1,x,y,6,6);loz(g6,x,y,3,4)
   end
  end
  for x=36,680,16 do
   h(t6,x,x+5,11);h(t6,x,x+5,380)
  end
  rose(76,76,43)
  for _,x in ipairs({211,293,641}) do
   oval(b2,x,302,12,4);h(q0,x-13,x+12,301)
   path(b4,{x-10,302,x-4,299,x,302,x+4,299,x+9,302})
  end
 end)
 locked('03  Sailing routes',t6,function()
  local function leg(i,j,dy)
   local p,a=nodes[i],nodes[j]
   for t=0,36 do
    if t%3<2 then
     local k=t/36
     local x=round(p[1]+(a[1]-p[1])*k)
     local y=round(p[2]+(a[2]-p[2])*k+dy*sin(k*pi))+8
     h(t6,x-1,x+1,y) dot(g6,x,y-1)
    end
   end
  end
  leg(1,2,-15);leg(2,3,-28);leg(3,4,-22);leg(4,5,-21);leg(5,6,17);leg(1,6,56);leg(3,6,21)
 end)
 for j,p in ipairs(nodes) do
  locked('0'..(j+3)..'  Island '..j,l4,useart,'Archipelago',j-1,p[1]-64,p[2]-48)
 end
 ink('10  Port flag',r4,function()
  useart('Waymarks',k,90,146)
  useart('Waymarks',10,467,25)
  useart('Waymarks',11,599,111)
  useart('Waymarks',12,270,102+cycle(k,0,1,2,1,0,-1,-2,-1))
  useart('Waymarks',15,211,272)
  useart('Waymarks',9,518,169)
 end)
 ink('11  Echoes',g6,function()
  for i=1,15 do
   local x=160+round(270*(1+cos(i*3.87))*.85)
   local y=55+round(232*(1+sin(i*2.7))*.5)
   if k==i%8 then star(b7,x,y,1) else dot(b4,x,y) end
  end
 end)
end
job('Harbor','Sea_Chart',704,392,352,196,tags({'Voyage',8,150}),chart,4)

