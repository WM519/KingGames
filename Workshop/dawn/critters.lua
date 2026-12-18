-- Woodland bestiary: animals at native world scale
local qf=Human.capsule
local function rabbit(k,tag)
 local hop=tag=='Bound';local alert=tag=='Listen'
 local rise=hop and cycle(k,0,-2,-6,-8,-8,-5,-1,0) or 0
 local lean=hop and cycle(k,0,1,1,3,3,1,1,0) or 0
 local nibble=alert and 0 or hop and 0 or cycle(k,3,4,4,3,4,4,2,0)
 local xoff=alert and -1 or 0
 local yoff=alert and -3 or nibble
 ink('01  Far paws',s3,function()
  local front=hop and cycle(k,1,3,5,7,6,4,2,-1) or 0
  local rear=hop and cycle(k,3,1,-3,-6,-4,-2,0,3) or -1
  move(0,rise)
  qf(23,23,24+front,30,1,s3) h(m6,24+front,27+front,31)
  qf(15,24,14+rear,30,1,s3) h(s4,14+rear,17+rear,31)
 end)
 ink('02  Winter coat',s5,function()
  move(0,rise)
  oval(s3,10-lean,23,4,4) oval(s7,9-lean,22,3,3)
  oval(s1,18,24,9+lean,7)
  oval(s5,18,24,8+lean,6)
  oval(s6,18,22,8+lean,5)
  path(s7,{11-lean,22,14-lean,19,18,18,22,19,25,20})
  oval(s4,15,25,5,5)
  oval(s6,15,24,4,4)
  h(s7,14,17,21)
  if alert then oval(s5,23,20,5,6) oval(s6,24,21,4,5) end
  line(s7,20,27,24,24)
 end)
 ink('03  Muzzle & ears',s6,function()
  local v=hop and cycle(k,2,1,1,0,1,2,3,3) or 0
  move(lean+xoff,rise+yoff+v)
  local dx=hop and -9 or cycle(k,0,0,1,0,0,-1,-1,0)
  local dy=hop and 5 or 0
  chain(s2,{25,18,21+dx,11+dy,20+dx,8+dy},4)
  chain(s5,{25,17,22+dx,11+dy,20+dx,8+dy},2)
  line(p4,21+dx,10+dy,24,16)
  qf(27,17,27+dx,8+dy,2,s3)
  qf(27,17,27+dx,8+dy,1,s7)
  line(p5,27+dx,9+dy,27,14)
  poly(s2,{22,17,26,14,31,16,33,20,34,21,32,24,28,25,23,23})
  poly(s6,{23,17,27,15,30,17,33,21,31,23,27,24,23,22})
  line(s7,24,17,27,15)
  oval(s7,31,22,2,1)
  h(n0,29,30,18)
  if not (k==5 and not hop) then h(n0,29,30,19) dot(g7,29,18) end
  h(p4,33,34,21) dot(w3,32,23)
  if nibble>2 then line(l5,32,24,35,25) line(l3,34,25,35,24) end
 end)
 ink('04  Near paws',m6,function()
  move(0,rise)
  local a=hop and cycle(k,2,-3,-4,-5,-4,-1,3,4) or 2
  local b=hop and cycle(k,0,-1,2,5,7,5,3,1) or 0
  qf(14,27,13+a,30,1,s4)
  h(s2,12+a,18+a,31) h(s6,13+a,17+a,30)
  qf(23,25,24+b,30,1,s4)
  line(s7,23,26,25+b,30)
  h(s1,23+b,27+b,31);h(s7,24+b,26+b,30)
 end)
end
job('Critters','Hare',44,36,22,32,tags({'Graze',8,165},{'Listen',8,130},{'Bound',8,80}),rabbit,8)

local function hart(k,tag)
 local run=tag=='Bound'
 local feeding=tag=='Graze'
 local bob=run and cycle(k,0,-2,-4,-5,-3,0,1,0) or 0
 local dip=feeding and cycle(k,18,26,31,33,31,32,28,20) or run and 3 or cycle(k,0,-1,-1,0,0,1,1,0)
 local H=75
 local function leg(front,far)
  local q=k+(front and 0 or 3)+(far and 1 or 0)
  local x=(front and 53 or 28)+(far and 2 or -1)
  local sway=run and cycle(q,10,5,-3,-8,-12,-5,4,13) or (front and (far and 5 or -1) or (far and -5 or 3))
  local lift=run and cycle(q,0,0,1,5,9,12,10,5) or 0
  if run and bob<-2 then lift=max(lift,3) end
  local ax=x+sway
  local y=H-lift
  local bend=(front and 0 or -5)+(run and (front and round(lift*.68) or round(lift*.22)) or 0)
  local jx=x+round(sway*.49)+bend local jy=59+floor(bob*.4)-round(lift*.48)
  qf(x,45+bob,jx,jy,2,w1)
  qf(x,45+bob,jx,jy,1,far and w2 or w4)
  qf(jx,jy,ax,y-2,1,w1)
  line(far and w2 or w5,jx,jy,ax,y-2)
  if not far then
   line(w6,x-1,49+bob,jx-1,jy-1)
   line(s6,ax-1,y-5,ax,y-3)
  end
  h(n0,ax-1,ax+2,y);h(n2,ax-1,ax+1,y-1)
 end
 ink('01  Far hooves',w2,function() leg(false,true) leg(true,true) end)
 ink('02  Rump & coat',w4,function()
  move(0,bob)
  poly(s4,{25,39,18,38,14,34,16,41,22,44})
  line(s7,15,35,21,40)
  poly(w1,{20,41,24,36,31,35,41,37,50,36,57,32,61,35,60,45,57,50,44,52,34,51,27,53,21,50})
  poly(w4,{21,42,25,37,31,36,42,38,53,36,59,34,59,44,56,49,43,51,33,49,26,52,22,49})
  poly(w5,{22,42,26,37,33,37,43,38,54,36,56,45,40,48,31,46,25,48})
  poly(t6,{22,42,25,38,32,36,38,38,31,39,26,42})
  poly(s5,{32,48,43,49,54,45,53,50,45,52,36,50})
  path(s7,{33,48,41,50,46,50,52,47})
  dots(s7,{26,41,27,41,29,39,31,42,33,39,35,41,39,42,30,45,34,44,44,41,46,44,49,40,24,44,40,45})
  dots(w3,{29,43,33,46,37,44,45,43,27,46})
 end)
 ink('03  Foreground legs',w5,function() leg(false,false);leg(true,false) end)
 ink('04  Neck & breast',t6,function()
  move(0,bob)
  local a=63+round(dip*.15) local y=29+dip
  if feeding then
   qf(53,39,a-3,y,6,w1) qf(53,39,a-3,y,5,w4)
   lineband(w5,50,39,a-6,y,4)
   line(w6,54,34,a,y-3)
   return
  end
  poly(w1,{47,37,53,32,a-5,y-3,a+3,y-3,a+4,y+4,60,45,58,48,57,51,52,51,49,46})
  poly(w4,{48,37,54,33,a-4,y-2,a+2,y-2,a+3,y+3,59,45,56,50,52,50,50,46})
  poly(w5,{49,37,55,33,a-2,y-2,a,y+1,56,40,54,47,51,46})
  path(w7,{50,36,54,33,a-4,y-2,a,y-3})
  if dip<6 then
   poly(s6,{63,35+dip,60,43,60,46,58,44,57,49,55,45,58,39})
   line(s7,60,37+dip,57,44)
  else
   line(s6,a-3,y+2,58,44)
   line(s7,a-1,y+2,a-3,y-3)
  end
 end)
 ink('05  Antler crown',t5,function()
  move(round(dip*.15),dip+bob)
  local tilt=feeding and 6 or 0
  local function antler(p)
   chain(w1,p,2);path(w6,p)
   dot(s7,p[#p-1],p[#p])
  end
  antler{64,26,67,19,66+tilt,12,68+tilt,7}
  antler{67,19,73,14,74+tilt,9}
  antler{65,26,60,22,53+tilt,19,49+tilt,14}
  antler{57,21,55+tilt,13,56+tilt,8}
  antler{61,22,61+tilt,14,59+tilt,10}
  antler{66+tilt,13,62+tilt,9}
  path(w7,{64,25,61,22,56,21})
 end)
 ink('06  Ears and muzzle',s6,function()
  move(round(dip*.15),dip+bob)
  local v=cycle(k,0,-1,0,1,1,0,0,0)
  poly(w1,{62,26,57,24,53,23+v,56,27+v,62,30})
  line(s6,54,24+v,59,26)
  poly(w2,{66,26,72,22-v,71,26,66,29})
  poly(w1,{59,27,64,24,68,25,71,29,77,32,77,35,72,37,64,35,60,32})
  poly(w5,{60,27,64,25,68,26,70,30,76,33,76,35,71,36,65,34,61,32})
  line(w7,62,26,66,25)
  oval(s6,72,34,4,2)
  line(s7,69,33,74,33)
  h(n0,66,68,29) h(n0,67,68,30)
  if k~=6 then dot(g7,67,29) end
  h(n0,75,77,33);h(n1,75,76,34)
  dot(n5,76,33) h(w3,72,75,35)
  if feeding then line(l4,73,36,77,38) dot(l6,76,37) end
 end)
end
job('Critters','Copper_Hart',92,80,46,76,tags({'Watch',8,155},{'Graze',8,150},{'Bound',8,82}),hart,8)

local function boar(k,tag)
 local charge=tag=='Charge'
 local bob=charge and cycle(k,0,-2,-3,-1,0,-1,-2,-1) or 0
 local dip=tag=='Root' and cycle(k,2,3,5,6,4,6,5,1) or charge and -1 or cycle(k,0,0,-1,-1,0,1,1,0)
 local function leg(front,far)
  local q=k+(front and 0 or 3)+(far and 4 or 0)
  local x=(front and 46 or 19)+(far and 4 or 0)
  local sway=charge and cycle(q,6,2,-2,-6,-8,-4,2,6) or (far and 3 or -2)
  local u=x+round(sway*.58)+(front and 1 or -2)
  local v=41+bob
  local x1=x+sway local y1=47-(charge and cycle(q,0,0,0,0,2,5,7,5) or 0)
  qf(x,34+bob,u,v,3,e0);qf(u,v,x1,y1-2,2,e0)
  if not far then qf(x,35+bob,u,v,2,e2);line(m3,u,v,x1,y1-1) end
  h(n0,x1-2,x1+3,y1) h(n2,x1,x1+2,y1-1)
 end
 ink('01  Far trotters',e3,function() leg(false,true) leg(true,true) end)
 ink('02  Bristles',m4,function()
  move(0,bob)
  local q=cycle(k,1,0,-1,-2,-1,0,1,2)
  path(w1,{16,25,9,20+q,6,21+q,6,24+q,9,23+q,8,19+q,5,18+q,3,21+q})
  poly(e0,{10,31,12,23,17,19,25,17,28,12,30,15,37,9,36,13,44,8,43,11,48,10,55,15,60,22,58,34,53,40,43,42,32,41,18,40,13,37})
  poly(m2,{11,31,13,24,18,20,27,17,31,16,42,12,49,13,55,18,57,24,56,34,51,38,43,41,33,39,19,39,14,36})
  poly(e3,{13,30,15,23,20,20,30,18,34,15,48,13,53,17,51,23,42,28,45,29,35,34,27,33,22,31,16,34})
  poly(m3,{15,26,20,20,33,17,39,14,46,13,39,19,32,21,29,24,28,21,20,26})
  path(m4,{16,24,20,21,30,18,36,14,44,12})
  path(s4,{28,14,30,16,35,12})
  for i=0,8 do
   local x=22+3*i local y=26-(i%3)*2
   line(m2,x,y,x-3,y+3)
  end
  line(m5,33,17,39,14)
  dots(m4,{25,19,20,23,43,14,29,16,31,17})
  poly(e1,{25,36,34,37,44,32,49,36,42,40,31,39})
 end)
 ink('03  Near trotters',e4,function() leg(false,false) leg(true,false) end)
 ink('04  Snout',m5,function()
  move(0,bob+dip)
  poly(e0,{43,18,47,16,55,18,62,26,72,27,76,32,74,37,67,38,61,41,55,40,47,35,43,28})
  poly(m2,{44,19,49,17,55,19,62,27,71,28,74,33,73,36,65,37,61,40,55,39,48,34,44,28})
  poly(m3,{46,19,52,18,56,21,62,28,72,29,71,32,62,33,56,30,53,34,47,30})
  poly(j1,{45,25,39,13,46,14,53,20})
  poly(p2,{46,22,42,15,48,17,51,20})
  line(m5,41,14,46,15)
  path(s4,{55,20,62,27,71,28})
  h(j0,54,59,26) h(j1,55,58,27)
  dot(charge and r5 or g6,57,26)
  oval(w1,71,33,5,4)
  oval(p3,72,32,3,3) vert(j0,73,31,33) dot(p6,71,31)
  line(j0,64,36,70,36)
  poly(s5,{61,37,63,35,63,31,64,27,66,33,65,37})
  line(g7,62,36,64,28);line(s7,63,36,64,33)
  path(m5,{47,25,49,30,51,28})
 end)
end
job('Critters','Bristleback',80,52,40,48,tags({'Idle',8,150},{'Root',8,145},{'Charge',8,84}),boar,8)
