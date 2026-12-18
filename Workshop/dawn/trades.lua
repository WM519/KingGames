-- Sun minted coins. The source silhouettes are re-centred from the riding cycle.
function stamped(x,y,a,high)
 local rx=cycle(a,4,3,2,1,1,2,3,4)
 with(x,y,function()
  oval(g0,0,0,rx+1,5)
  oval(g2,0,0,rx,4)
  oval(g4,0,-1,rx-1,3)
  if rx>=3 then
   local side=a>3 and -1 or 1
   vert(g5,-side*(rx-1),-2,2)
   vert(g6,-side*(rx-2),-2,1)
   h(g6,-rx+2,rx-2,-3)
   h(g3,-rx+2,rx-2,3)
   loz(g2,0,0,1,2)
   vert(g5,0,-1,1)
   dot(g7,-side*(rx-2),-2) dot(g7,side*(rx-1),1)
   dot(g5,0,3)
  elseif rx==2 then
   vert(g6,-1,-2,1) vert(g3,1,-2,2) dot(g7,-1,-2) dot(g5,0,3)
  else
   vert(g6,0,-3,3) vert(g3,1,-2,2) dot(g7,0,-2)
  end
  if high then star(g7,-2,-3,1) end
 end)
end
job('Props','Gold',16,16,8,8,tags({'Turn',8,85},{'Rest',4,{380,100,110,320}},{'Mint',4,90}),function(k,tag)
 ink('01  Coin face',g4,function()
  if tag=='Mint' then
   local f=cycle(k,5,6,3,4)
   oldpart(kingID,24+f,12,8-cycle(k,65,69,60,61),8-cycle(k,28,21,37,34))
  else stamped(8,8,tag=='Rest' and 0 or k,false) end
 end)
 ink('02  Rim glint',g6,function()
  if tag=='Rest' and k==1 then star(g7,5,5,1) end
  if tag=='Rest' and k==2 then dot(g7,8,4) dot(g6,10,5) end
  if tag=='Turn' and k==0 then star(g7,5,5,2) end
  if tag=='Turn' and k==1 then dot(g7,7,4) end
 end)
end,8)
local function jewel(c,x,y)
 poly(c[1],{x-6,y-2,x-3,y-6,x+3,y-6,x+6,y-2,x,y+6})
 poly(c[3],{x-5,y-2,x-3,y-5,x+3,y-5,x+5,y-2,x,y+5})
 poly(c[5],{x-4,y-2,x-2,y-5,x+1,y-5,x+3,y-2,x,y+4})
 line(c[6],x-2,y-2,x,y+2) h(c[7],x-4,x+3,y-2)
 line(c[8],x-3,y-3,x-2,y-5)
 dot(c[8],x+1,y-3) dot(c[2],x,y+5)
end
job('Props','Treasures',24,24,12,21,tags('Pile','Moonstone','Garnet','Seal'),function(k,name)
 ink('01  Setting',w3,function()
  if name=='Seal' then
   oval(j0,12,11,9,8) oval(g3,12,11,8,7) oval(g5,12,10,7,6) oval(w1,12,11,6,5)
  else
   oval(w0,12,18,8,2) oval(w4,12,17,7,2) h(g6,8,14,16) h(g3,10,16,18)
  end
 end)
 ink('02  Inlay',g5,function()
  if name=='Pile' then
   for i=1,3 do
    local x=9-i%2
    oval(w1,x,18-i*3,6,3) oval(g3,x,18-i*3,5,2)
    oval(g5,x,17-i*3,5,1)
    h(g7,x-4,x-2,17-i*3)
   end
   stamped(16,14,1,true)
  elseif name=='Seal' then
   oval(r3,12,11,5,4) loz(g5,12,11,4,1) loz(g6,12,11,1,4) dot(r1,12,11)
  else jewel(name=='Moonstone' and b or r,12,10) end
 end)
 ink('03  Highlights',g6,function() star(g7,7,name=='Pile' and 6 or 5,1) end)
end)
function hammer(x,y)
 with(x,y,function()
  chain(w0,{-9,10,5,-4},5)
  chain(w4,{-9,10,5,-4},3)
  line(w6,-10,9,4,-5)
  line(g2,-10,7,-6,11) line(g5,-10,6,-6,10)
  for i=0,2 do line(w1,-7+i*2,6-i*2,-5+i*2,8-i*2) end
  poly(n0,{-5,-7,2,-14,15,-1,8,6})
  poly(n3,{-3,-7,2,-12,13,-1,8,4})
  poly(n5,{-3,-7,2,-12,10,-4,5,1})
  line(n7,-3,-7,2,-12)
  line(n6,2,-11,12,-1)
  line(n4,-1,-5,4,-10)
  line(n2,1,-2,7,-8)
  line(n2,7,3,12,-2)
  line(n6,8,4,13,-1)
  poly(w1,{0,-3,5,-8,8,-5,3,0})
  line(g4,2,-3,5,-6) line(g6,3,-3,6,-6)
 end)
end
function curvedBow(x,y)
 with(x,y,function()
  local p={-10,-12,-8,-10,-4,-10,1,-8,5,-5,7,0,6,5,3,9,0,10,-2,13}
  line(s6,-10,-12,-2,13)
  chain(w0,p,4) chain(t3,p,2)
  path(t6,{-9,-12,-7,-11,-4,-11,1,-9,6,-5,8,0,7,5,4,9,1,10,-1,13})
  line(r3,5,-3,6,2) line(j1,6,-3,7,2) h(g5,5,8,-3) h(g5,5,8,2)
  dot(g7,6,-3) h(g4,-8,-6,-10) h(g5,-3,-1,11)
  line(n5,-9,6,8,-11) line(w5,-8,7,9,-10)
  line(l5,-10,8,-10,5) h(l4,-10,-7,9)
  line(l7,-8,7,-8,5) h(l6,-9,-6,8)
  poly(n1,{6,-11,11,-14,10,-8})
  line(n6,7,-11,10,-13) dot(n7,8,-11)
 end)
end
local function scythe()
 chain(j1,{6,28,23,6},4) chain(t4,{6,28,23,6},2)
 line(t6,5,27,22,5) line(w3,11,18,7,15) line(n1,12,18,8,15)
 poly(n0,{5,4,12,2,21,4,27,10,29,18,28,26,25,16,20,11,14,7})
 poly(n4,{8,4,13,3,21,5,26,10,28,17,28,21,24,13,17,8})
 path(n7,{7,4,13,3,20,5,25,9,28,15,28,20})
 line(n6,19,7,23,10) line(g4,18,7,22,10)
end
local function bladeIcon()
 chain(w0,{5,27,13,19},4) line(w5,5,27,13,19)
 loz(g1,5,27,3,3) loz(g4,5,27,2,2) dot(g7,4,26)
 poly(n0,{9,17,21,5,29,2,27,10,15,23})
 poly(n5,{10,17,22,6,28,3,26,9,15,21})
 poly(n3,{13,19,27,5,25,9,15,21})
 line(n7,11,17,22,6) line(n6,13,18,25,6)
 chain(g1,{6,14,18,26},4) line(g4,6,14,18,26) line(g6,7,14,19,26)
 loz(b5,12,20,2,2) dot(b7,12,19)
end
job('Props','Tools',32,32,16,16,tags('Hammer','Bow','Scythe','Sword','Shield','Pike','Axe','Lantern'),function(k,tag)
 ink('01  Gear',w5,function()
  if tag=='Hammer' then hammer(14,16)
  elseif tag=='Bow' then curvedBow(16,16)
  elseif tag=='Scythe' then scythe()
  elseif tag=='Sword' then bladeIcon()
  elseif tag=='Shield' then oldpart('05_Knight',1,6,-25,-31)
  elseif tag=='Pike' then
   lineband(w1,4,28,24,8,4) line(w6,4,28,24,8)
   poly(b1,{19,12,14,10,5,11,10,8,4,7,15,6,21,9})
   poly(b4,{19,11,14,9,9,10,12,8,8,7,15,7,20,9})
   h(g6,15,18,9)
   poly(n0,{20,7,29,2,25,13,20,12})
   poly(n5,{21,8,28,4,24,11,21,11}) line(s7,21,10,27,5) line(g5,18,10,22,14)
  elseif tag=='Axe' then
   chain(w1,{7,28,21,4},4) chain(w5,{7,28,21,4},2)
   poly(n0,{9,3,18,6,24,8,28,7,27,14,24,17,19,21,18,15,14,11,7,10})
   poly(n3,{10,4,17,7,23,9,27,8,26,13,23,16,20,18,19,14,15,11,9,9})
   poly(n6,{21,17,25,11,27,9,26,14,21,18}) line(n7,21,18,25,14)
   line(g4,14,11,17,6) line(w7,13,10,16,5)
  else
   ring(16,8,5,2,{w2,w6}) rect(j0,9,11,23,26)
   rect(g3,11,12,21,23) rect(g5,12,13,20,22) rect(g6,14,14,18,21) vert(g7,16,16,22)
   poly(j1,{7,12,12,8,20,8,25,12}) h(w6,8,23,11)
   rect(w3,8,24,24,26) h(g5,11,21,24)
   loz(g4,16,27,2,2) dot(g7,16,26)
  end
 end)
 ink('02  Edge glint',g6,function()
  local pos={Hammer={15,5},Bow={22,11},Scythe={18,4},Sword={23,6},Shield={10,8},Pike={24,7},Axe={24,15},Lantern={12,11}}
  local p=pos[tag] dot(g7,p[1],p[2])
 end)
end,4)
job('Props','Tool_Rack',96,64,48,60,tags('Stocked','Bows','Hammers','Empty'),function(k,tag)
 locked('01  Rear timber',w2,function()
  for _,x in ipairs({14,77}) do
   post(x,14,x+6,59)
   bind(x,50,x+6,true)
   brace(x+3,40,x+(x<20 and -7 or 14),57,3,-1)
  end
  beam(10,17,86,22)
  beam(10,37,86,42,-1)
  for i=0,3 do
   local x=24+i*16;vert(n1,x,20,28) h(n3,x,x+3,28) vert(n5,x+3,25,28)
  end
 end)
 ink('02  Bow stock',l5,function()
  if tag=='Stocked' or tag=='Bows' then
   displaybow(24,29,w7,true) displaybow(35,29,w6,true)
  end
 end)
 ink('03  Hammer stock',n5,function()
  if tag=='Stocked' or tag=='Hammers' then
   for _,x in ipairs({57,70}) do
    post(x-1,25,x+2,45,0) rect(n1,x-5,20,x+6,26) rect(n4,x-4,21,x+5,24)
    h(n7,x-4,x+4,21) vert(n2,x+4,22,25) vert(g3,x,21,26) dot(g6,x,22)
   end
  end
 end)
 locked('04  Rail & pegs',w5,function()
  beam(10,43,86,48,0);beam(10,11,86,17,1)
  for _,x in ipairs({17,80}) do peg(x,14,true) peg(x,46) end
  post(45,12,50,49) bind(45,39,50)
  loz(j1,48,13,7,8) loz(g3,48,13,6,7) loz(b2,48,13,4,5) loz(g6,48,13,1,3)
  h(g5,45,51,13) dot(g7,48,12)
 end)
 locked('05  Underfoot',l5,function()
  grass(15,59,7,7) rock(78,59,4) grass(85,59,6,6)
 end)
end)

