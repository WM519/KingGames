-- Deepwater host. The marsh thief, the plated guard, and the bell jelly
-- are separate silhouettes with their own cast, stagger, and retreat poses.
local function bristle(x,y,X,Y,color,w)
 lineband(color,x,y,X,Y,w)
 oval(color,x,y,floor(w/2),floor(w/2))
 oval(color,X,Y,floor(w/2),floor(w/2))
end
local function eye(x,y,size,k)
 oval(n0,x,y,size+1,size)
 oval(g3,x,y,size,size-1)
 h(g6,x-size+1,x+size-1,y)
 dot(g7,x-1,y-1)
 if k then vert(p1,x,y-1,y+1) end
end
local function flash(p,qty)
 local cache={}
 for a in img:pixels() do
  if a()~=0 then
   local c=a()
   if not cache[c] then
    local avg=((c&255)+((c>>8)&255)*2+((c>>16)&255))//4
    cache[c]=p[clamp(1+floor(avg/34)+qty,1,8)]
   end
   a(cache[c])
  end
 end
end
local function effectOn(k,s)
 if s=='Hurt' and k==0 then flash({r1,r2,r3,r4,r5,r6,g6,g7},2)
 elseif s=='Hurt' and k==1 then flash({n0,p1,p2,p3,p4,p5,r7,g7},0) end
end
local function flecks(k,x,y,amount,seed,clr)
 local r=prng(seed)
 for i=1,amount do
  local u=x+round(r(-19,19)*min(k,6)*.166)
  local v=y-round(r(3,17)*sin(k*pi/8))+round(k*.68)
  if i%3==1 or k<7 then
   loz(clr[r(3,5)],u,v, k<5 and 2 or 1, k<4 and 2 or 0)
   dot(clr[r(5,7)],u,v-1)
  end
 end
end

local function urchin(k,tag)
 local flee=tag=='Haul'
 local dash=tag=='Run' or flee
 local grab=tag=='Lift'
 local dead=tag=='Sink'
 local hurt=tag=='Hurt'
 local dip=grab and cycle(k,0,1,3,6,7,5,3,1) or dead and cycle(k,0,1,4,7,8,8,8,8) or 0
 local lean=grab and cycle(k,0,1,3,5,6,4,2,0) or hurt and cycle(k,0,-3,-3,-2,-1,0) or 0
 local drift=dash and cycle(k,1,-1,-3,-2,1,-1,-3,-2) or cycle(k,0,0,-1,-1,-1,0,0,0)
 local bob=drift+dip
 local function legs(far)
  if dead and k>=3 then return end
  local q=k+(far and 4 or 0)
  local x=far and 40 or 27
  local y=33+math.floor(bob*.5)
  local dx=dash and cycle(q,10,6,1,-4,-8,-9,-6,6) or far and 3 or -2
  local lift=dash and cycle(q,0,0,0,0,2,6,8,4) or 0
  local toe=x+dx
  local yy=43-lift
  local x1=x+floor(dx*.4)-3
  local cc=far and b1 or b3
  local p={x-1,y,x1,37+drift,toe,yy-1,toe+4,yy-1}
  chain(n0,p,3);path(cc,p);line(b5,x1,36+drift,toe,yy-2)
  h(n0,toe-1,toe+4,yy) dot(g5,toe+3,yy-1)
 end
 ink('01  Flipper feet',b2,function()
  legs(true)
  if dead and k>=4 then return end
  local y=bob+26
  local v=cycle(k,1,0,-1,-2,-1,0,1,2)
  poly(b0,{26,y,14,y+2,7,y+v,3,y-4+v,4,y+4+v,10,y+8,17,y+7,25,y+4})
  path(b4,{24,y+3,16,y+6,8,y+5+v,4,y+1+v})
  line(b5,17,y+2,23,y+2)
 end)
 ink('02  Tide leather',b4,function()
  if dead and k>=4 then return end
  move(lean,bob)
  oval(n0,32,27,13,9)
  oval(b2,32,27,12,8)
  poly(b3,{24,24,36,20,42,25,39,30,30,34,21,32})
  line(b6,24,24,36,21)
  path(w1,{21,28,28,31,41,28})
  path(w5,{21,27,28,30,41,27})
  loz(g4,36,29,2,2) dot(g7,36,28)
  effectOn(k,tag)
 end)
 ink('03  Running stride',b5,function() legs(false) end)
 ink('04  Snail hood',v5,function()
  if dead and k>4 then return end
  move(lean,bob)
  local u=cycle(k,0,1,1,0,-1,-1,0,0)
  poly(v0,{17,25,10,18+u,20,17,15,11+u,24,12,25,6,31,9,35,7,46,9,52,14,55,20,50,27,40,29,32,27,23,30})
  poly(v2,{19,25,13,19+u,23,18,18,13+u,26,14,27,8,32,11,37,8,44,10,51,17,49,23,42,26,31,24,23,28})
  poly(v3,{19,23,24,16,31,13,37,9,44,11,45,13,31,17,26,24})
  path(b5,{28,24,32,17,37,14,47,14,51,17})
  path(n6,{26,12,30,14,34,11,39,9})
  line(v5,17,14+u,22,15)
  poly(n0,{34,22,38,17,46,15,52,16,56,21,52,26,45,29,35,26})
  path(b3,{34,21,38,17,45,15,53,16})
  line(b7,43,15,49,15)
  if k==5 and not dash then
   h(g4,39,43,21);h(g4,49,51,20)
  else
   h(g4,39,44,20) h(g6,40,43,21)
   h(g4,48,52,19) h(g7,48,51,20)
   dot(g7,42,20) dot(g7,44,21)
  end
  h(b5,43,49,25) dot(s7,43,26) dot(s7,48,26)
  path(p4,{21,17,24,17,26,21,23,24,20,22,22,20,23,21})
  dot(g5,24,19)
  effectOn(k,tag)
 end)
 ink('05  Larceny',w5,function()
  if dead and k>3 then return end
  local x=grab and cycle(k,45,49,53,56,58,55,49,44) or dash and cycle(k,43,44,46,47,45,44,43,42) or 45
  local y=grab and cycle(k,31,33,36,38,40,37,33,31) or bob+31
  local p={29+lean,26+bob,34+lean,34+bob,x,y}
  chain(n0,p,5) chain(b3,p,3) path(b5,p)
  oval(n0,x,y,4,3);oval(p2,x,y,3,2)
  path(p5,{x-2,y-1,x+2,y,x+3,y-2})
  line(g3,x+1,y+1,x+4,y+1)
  if flee or (grab and k>=4) then
   stamped(x+1,y-5,0,k==5)
   h(p3,x-2,x+2,y-2)
  end
 end)
 ink('06  Sea pearls',b6,function()
  if dead and k>1 then flecks(k,33,33,21,531,b)
  elseif hurt and k<4 then star(g6,47+k*2,25-k*2,4-k) end
 end)
end
local fieldTags=tags({'Idle',8,145},{'Run',8,78},{'Lift',8,90},{'Haul',8,73},{'Hurt',6,65},{'Sink',8,90})
job('Adversaries','Glimmer_Thief',72,48,36,44,fieldTags,urchin,2)
local function scallop(k,tag)
 local hit=tag=='Ram'
 local stride=tag=='March'
 local dead=tag=='Crumble'
 local down=dead and cycle(k,0,3,6,10,11,11,11,11) or 0
 local off=hit and cycle(k,0,-3,-3,-3,2,9,5,1) or 0
 local db=hit and cycle(k,0,1,3,5,3,-1,1,0) or stride and cycle(k,0,-1,-2,-1,0,-1,-2,-1) or cycle(k,0,0,1,1,0,-1,-1,0)
 local dy=down+db
 local function leg(i)
  if dead and k>=3 then return end
  local q=k+floor(i/2)*2+i%2*4
  local x=28+11*i
  local f=x+(stride and cycle(q,8,4,0,-4,-8,-6,-3,5) or (i-2)*2)
  local g=75-(stride and cycle(q,0,0,0,0,0,5,8,5) or 0)
  local p={x+off,49+db,x-3+i,57+db,f,g-6,f+2,g-2}
  chain(n0,p,9);chain(v1,p,7);chain(i%2==1 and b3 or b1,p,4)
  loz(v0,x-3+i,57+db,7,7)
  loz(i%2==0 and q2 or v3,x-3+i,56+db,6,5)
  line(n5,x-7+i,55+db,x-3+i,52+db)
  poly(n0,{f-4,g-7,f+2,g-7,f+7,g,f-5,g})
  poly(v3,{f-3,g-6,f+1,g-5,f+5,g-1,f-4,g-1})
  h(n6,f-3,f+1,g-5)
  dot(n6,f+4,g-1)
 end
 ink('01  Iron legs',v4,function() for i=0,4,2 do leg(i) end end)
 ink('02  Dark mass',b2,function()
  if dead and k>=5 then return end
  move(off,dy)
  poly(n0,{13,51,17,32,28,21,44,16,67,20,82,33,90,49,80,59,65,62,41,63,22,60})
  poly(q1,{15,49,20,30,34,23,50,20,68,23,80,34,86,48,74,58,58,59,30,57})
  poly(b2,{21,40,33,26,59,24,70,39,65,53,51,59,23,54})
  h(b4,36,59,54)
 end)
 ink('03  Plated stride',q4,function() leg(1);leg(3) end)
 ink('04  Fan shell',v5,function()
  if dead and k>=5 then return end
  move(off,dy)
  local cx,cy=54,49
  local arcs={{14,50},{9,34},{15,19},{30,11},{45,6},{61,10},{75,16},{82,28}}
  for j=1,#arcs-1 do
   local x0,y0=table.unpack(arcs[j]);local x1,y1=table.unpack(arcs[j+1])
   local mx=round((x0+x1)/2)
   local my=round((y0+y1)/2)
   local v0= j<3 and 1 or j<6 and 2 or 1
   local root=cx+j-4
   poly(n0,{root,cy+2,x0,y0,mx-2,my-4,x1,y1})
   poly(v[v0+1],{root,cy,x0+1,y0,mx,my-2,x1-1,y1+1})
   poly(v[v0+2],{root-1,cy-7,x0+2,y0+2,mx,my-1,x1-4,y1+5})
   local qx=round(root*.3+x0*.7)
   local qy=round(cy*.3+y0*.7)
   line(v4,root,cy-4,qx,qy)
   path(v5,{x0+1,y0,mx,my-3,x1-1,y1})
   line(p4,x0+3,y0+1,mx,my-2)
   line(q1,qx,qy,x1-3,y1+4)
   dot(b6,qx+1,qy+1)
   if j==4 or j==3 or j==5 then line(n6,x0+1,y0,mx,my-3) end
  end
  poly(n0,{11,46,25,49,45,45,54,40,65,46,63,55,41,58,24,56,14,59})
  poly(q2,{13,48,25,50,47,46,53,42,64,47,61,53,40,56,24,54,16,57})
  path(q5,{12,47,24,50,43,46,54,41})
  for _,x in ipairs({19,28,38,48}) do
   local y=x>33 and 50 or 52
   loz(n0,x,y,2,2) dot(g3,x,y) dot(g6,x-1,y-1)
  end
  loz(n0,cx,cy,8,9) loz(w4,cx,cy,6,7) loz(q0,cx,cy,4,5)
  loz(b5,cx,cy,2,4);dot(b7,cx,cy-2)
  effectOn(k,tag)
 end)
 ink('05  Visor & horn',p4,function()
  if dead and k>=4 then return end
  move(off,dy)
  poly(n0,{54,41,63,28,79,24,89,31,94,48,91,56,76,62,62,58})
  poly(v1,{56,41,66,29,79,26,88,32,92,47,89,55,74,60,63,56})
  poly(v3,{57,41,68,29,78,27,87,35,81,36,75,42,60,47})
  poly(n0,{64,44,75,38,88,36,91,42,88,52,78,54,65,51})
  path(n5,{59,40,68,30,78,27,83,30})
  line(v5,63,42,83,35)
  path(p4,{64,41,68,38,76,36})
  poly(p1,{68,43,78,44,80,48,72,47})
  poly(g4,{69,43,77,44,78,46,73,46})
  line(g7,72,44,76,45)
  h(g4,83,89,42);h(g7,84,88,43)
  for i=0,2 do
   local x=72+i*6
   line(n0,x,50,x+3,56)
   line(n6,x+1,51,x+2,56)
  end
  poly(n1,{81,34,89,28,94,19,94,29,92,38,84,40})
  poly(s5,{82,35,90,29,93,22,93,30,90,36,85,39})
  line(s7,85,34,92,26)
  poly(n1,{91,41,101,35,106,29,104,40,98,47,88,49})
  poly(s5,{92,43,102,36,104,33,103,39,96,46,90,47})
  line(s7,96,40,103,35)
  if hit and k>=2 and k<=5 then
   loz(r5,76,36,3,4) dot(g7,76,34)
   line(g4,82,35,92,31)
  end
  effectOn(k,tag)
 end)
 ink('06  Fractures',r4,function()
  if dead then
   if k<=4 then
    move(off,dy)
    path(r5,{48,9,44,22,52,28,43,36,48,45})
    path(g6,{42,21,44,23,48,24,51,29})
    path(b5,{71,19,66,24,64,31})
   end
   move()
   if k>=3 then
    for j=0,3 do flecks(k,25+j*17,65,11,27+j*17,j%2==0 and b or v) end
   end
  elseif tag=='Hurt' and k<4 then star(g6,71,25,4-k) end
 end)
end
job('Adversaries','Shell_Warden',120,80,60,76,tags({'Idle',8,165},{'March',8,142},{'Ram',8,{150,110,140,190,110,90,150,240}},{'Hurt',6,85},{'Crumble',8,105}),scallop,19)


local function kite(t,tag)
 local dive=tag=='Dive'
 local vanish=tag=='Vanish'
 local charge=tag=='Pulse'
 local x=50+(dive and cycle(t,-1,-4,-5,-1,7,10,5,1) or 0)
 local y=34+cycle(t,0,-2,-3,-2,0,2,3,2)+(dive and cycle(t,0,-4,-6,1,6,10,7,3) or 0)
 local phase0=phase(t)
 local function fin(far)
  if vanish and t>=5 then return end
  local l=far and 1 or -1
  local v=cycle(t,-15,-21,-19,-10,4,12,9,0)+(vanish and t*3 or 0)
  local u=far and (dive and 18 or 26) or (dive and 39 or 42)
  local a=x+l*u
  local b=y+v
  local p={x-4,y+4,x+l*12,y-9,x+l*19,y-10+v*.35,a,b,x+l*(u-6),b+9,x+l*(u-14),b+8,x+l*(u-11),b+14,x+l*15,y+7,x-2,y+12}
  poly(v0,p)
  poly(far and p1 or p2,{x+l*4,y+1,x+l*16,y-6+v*.27,a-l*2,b+2,x+l*(u-7),b+6,x+l*(u-15),b+6,x+l*13,y+4})
  path(far and p3 or p5,{x+l*4,y-2,x+l*17,y-8+v*.27,a-l*1,b+1})
  for j=1,3 do
   line(far and v1 or v2,x+l*8,y+1,x+l*(u-j*5),b+2+j)
   dot(far and v3 or b6,x+l*(u-j*5),b+1+j)
  end
  effectOn(t,tag)
 end
 ink('01  Far ray',v3,function() fin(true) end)
 ink('02  Streamers',b4,function()
  if vanish and t>4 then return end
  for _,w in ipairs({-1,1}) do
   local p={x-5+w*4,y+6}
   for j=1,8 do
    p[#p+1]=x-4+w*6-j*1.9+4*sin(phase0+j*.5+w*2)
    p[#p+1]=y+5+j*3+2*sin(phase0+j*.34)
   end
   chain(n0,p,3) path(w==-1 and b4 or p4,p)
   loz(b1,p[#p-1],p[#p],2,2)
   dot(b6,p[#p-1],round(p[#p])-1)
  end
 end)
 ink('03  Near ray',p4,function() fin(false) end)
 ink('04  Moon hood',v5,function()
  if vanish and t>4 then return end
  move(x,y)
  local w=vanish and 12-t*2 or charge and 16+t%3 or 15
  oval(n0,0,-1,w+1,11)
  oval(b2,0,-2,w,10)
  oval(b3,1,-4,w-2,7)
  oval(b4,-1,-5,max(w-5,1),5)
  path(b7,{-w+2,-6,-w//2,-10,0,-12,w//2,-10})
  line(b5,-w+3,-2,-w/2,-7)
  poly(v1,{-w-1,1,-w/2,-2,0,-3,w-2,-2,w+4,3,w,6,2,4,-7,6,-w-3,5})
  path(b5,{-w-2,3,-6,-2,4,-3,13,-1,18,2})
  oval(n0,6,4,10,7)
  if t~=6 or dive then
   eye(4,4,2,false) eye(12,3,2,false)
  else h(g4,2,6,4) h(g4,10,14,3) end
  line(s5,9,9,9,14);line(s7,10,9,10,12)
  path(p5,{5,-8,9,-10,9,-13,14,-18})
  loz(p3,15,-18,3,3) loz(g6,15,-18,2,2) dot(g7,14,-19)
  effectOn(t,tag)
 end)
 ink('05  Electric veil',p5,function()
  if vanish and t>=2 then flecks(t,49,39,18,374,v)
  elseif charge then
   local r=cycle(t,1,2,3,5,7,9,4,2)
   oval(p1,x+7,y+18,r+1,r+1)
   oval(p5,x+7,y+18,r,r)
   loz(g6,x+7,y+18,r//2,r)
   if t>2 then star(g7,x+7,y+18,r//2) end
  elseif tag=='Hurt' then star(g6,x+13,y+2,max(0,4-t)) end
 end)
end
job('Adversaries','Moonray',100,88,50,44,tags({'Soar',8,115},{'Dive',8,95},{'Pulse',8,125},{'Hurt',6,62},{'Vanish',8,93}),kite,19)

local function sandram(t,tag)
 local smash=tag=='Crush'
 local walk=tag=='March'
 local charge=tag=='Brace'
 local dying=tag=='Fall'
 local x=68+(smash and cycle(t,0,-2,-4,-6,0,6,3,1) or 0)
 local y=52+(walk and cycle(t,0,-1,-2,-1,0,-1,-2,-1) or cycle(t,0,1,1,0,-1,-1,0,0))
 local flex=smash and cycle(t,1,4,10,16,6,-6,-3,0) or charge and cycle(t,0,1,4,6,6,5,3,0) or 0
 local speed=dying and cycle(t,0,2,4,6,9,13,13,13) or 0
 local function stride(j,side)
  if dying and t>=5 then return end
  local q=t+j*2+side*4
  local u=37+j*19+side*7
  local step=walk and cycle(q,9,5,0,-5,-9,-10,-4,6) or 0
  local lift=walk and cycle(q,0,0,0,0,0,6,9,5) or 0
  local root=x-27+22*j
  local f=u+step
  local v=91-lift
  local kneeX=u-8+round(step*.7)
  local kneeY=y+9-lift*.4
  local p={root,y+5,kneeX,kneeY,u-4,v-8,f,v-4}
  chain(n0,p,8)
  chain(b1,p,6)
  path(side==1 and b4 or b2,p)
  oval(n1,kneeX,kneeY,6,6)
  oval(side==1 and q4 or q2,kneeX-1,kneeY-1,5,4)
  h(n6,kneeX-3,kneeX+1,kneeY-4)
  poly(j0,{f-8,v-5,f+3,v-11,f+7,v-3,f+10,v,f-6,v})
  poly(q2,{f-6,v-5,f+2,v-9,f+6,v-3,f+8,v-1,f-4,v-1})
  h(q5,f-3,f+4,v-5)
  dot(n6,f-4,v-4)
 end
 ink('01  Crab legs',b2,function() for i=0,3 do stride(i,0) end end)
 ink('02  Lower armour',q4,function()
  if dying and t>=6 then return end
  move(x,y+speed)
  poly(n0,{-49,3,-48,-11,-24,-21,17,-18,39,-6,48,8,33,19,6,24,-28,21})
  poly(b1,{-48,2,-44,-10,6,-15,38,-4,42,8,31,16,-12,20,-34,14})
  for i=0,4 do
   local u=-34+i*15
   oval(n0,u,10,9,8) oval(q2,u-1,9,8,6)
   path(q4,{u-7,9,u-3,4,u+3,3})
   dot(n6,u-4,6)
  end
  effectOn(t,tag)
 end)
 ink('03  Near legs',b4,function() for i=0,3 do stride(i,1) end end)
 ink('04  Castle shell',m3,function()
  if dying and t>=6 then return end
  move(x,y+speed)
  poly(n0,{-53,-1,-46,-15,-40,-24,-23,-31,15,-27,35,-19,47,-5,39,7,-34,7,-55,4})
  poly(m1,{-51,0,-42,-15,-31,-24,4,-25,31,-19,44,-5,33,5,-29,5})
  stone(-36,-26,20,1,7,3,721)
  for j=0,3 do
   local u=-39+j*16
   local hgt=-37+(j%2)*3
   brick(u,hgt,u+10,hgt+12,3,315+j,e)
   brick(u-1,hgt-2,u+11,hgt+2,5,253+j,e)
   h(v5,u,u+7,hgt-2)
   vert(n0,u+4,hgt+4,hgt+10)
  end
  beam(-41,-7,31,1)
  h(m3,-40,31,1)
  for u=-36,16,13 do
   rect(n0,u,-8,u+3,3) vert(n4,u+1,-7,2) dot(n6,u+2,-4)
  end
  drape(-12,-19,17,29,p,true)
  beam(-25,-21,1,-17)
  path(j1,{-49,-1,-46,-13,-39,-19})
  line(m5,-47,-12,-40,-19)
  for i=0,2 do
   local u=16+i*8
   poly(q0,{u,-i*3,u+4,-27+i*5,u+11,-39+i*6,u+9,-13,u+11,0})
   line(q4,u+5,-26+i*5,u+10,-37+i*6)
   line(b5,u+3,-17+i*3,u+6,-24+i*5)
  end
  ivy(-33,-21,14,531,-1)
  effectOn(t,tag)
 end)
 ink('05  Tusk and visor',b4,function()
  if dying and t>=5 then return end
  move(x,y+speed)
  oval(n0,33,4,16,15) oval(v2,32,3,15,13)
  poly(q0,{19,-2,26,-10,42,-10,51,-2,39,3,33,1,25,6})
  poly(q3,{20,-3,27,-9,43,-8,48,-3,38,0,33,-1,24,4})
  line(q5,24,-7,34,-9)
  h(n0,27,47,5); h(n0,30,46,6)
  h(charge and r5 or g5,30,36,5) h(g6,41,45,5)
  dot(g7,34,6) dot(g7,44,6)
  path(s6,{32,12,35,15,35,18});path(s6,{44,12,43,16,40,18})
 end)
 ink('06  Battering beam',w4,function()
  if dying and t>=5 then return end
  move(x,y+speed)
  local u=55-round(flex*.91)
  local v=17-flex
  chain(n0,{-33,9,-23,21,-8,23,u,v},12)
  chain(w3,{-32,9,-23,21,-8,23,u,v},8)
  line(w5,-17,19,u, v-3)
  line(w1,-10,25,u,v+2)
  for j=0,2 do
   local a=-12+(u+11)*j*.34
   local b0=22+(v-22)*j*.34
   rect(n0,a-1,b0-6,a+5,b0+6)
   rect(q3,a,b0-5,a+4,b0+5)
   h(q5,a,a+4,b0-4)
   dot(n6,a+1,b0-1)
  end
  for _,j in ipairs({-28,11}) do
   rope(n0,j,-2,j+12,19,4)
   rope(n4,j+1,-1,j+13,19,4)
   loz(q0,j,0,4,4);loz(q4,j,-1,3,3);dot(g4,j,-1)
  end
  poly(n0,{u-5,v-10,u+5,v-13,u+16,v,u+5,v+12,u-5,v+10})
  poly(q3,{u-4,v-9,u+4,v-11,u+14,v,u+4,v+11,u-4,v+9})
  poly(q5,{u+3,v-10,u+13,v,u+3,v+9})
  line(n7,u+4,v-9,u+13,v)
  line(q1,u-3,v,u+11,v)
  line(n5,u-4,v-8,u-4,v+7)
  dot(g6,u,v-4);dot(g5,u,v+4)
 end)
 ink('07  Sundering',r6,function()
  if smash and t>=4 and t<=6 then
   star(g7,150,71,7-t) line(g6,146,69,151,64)
  elseif dying and t>=2 then
   if t<6 then path(r4,{54,29,61,39,55,44,58,51,50,58}) end
   if t>=4 then
    for j=0,4 do flecks(t,31+j*24,82,15,24+j*42,j%2==1 and q or m) end
   end
  elseif tag=='Hurt' then star(r7,80,44,5-t)
  elseif charge then star(t%2==0 and g7 or r5,85,43,cycle(t,0,1,2,4,5,4,3,1)) end
 end)
end
job('Adversaries','Bastion_Crab',160,96,80,92,tags({'Idle',8,145},{'March',8,142},{'Brace',8,127},{'Crush',8,{155,130,165,165,85,95,135,225}},{'Hurt',6,78},{'Fall',8,95}),sandram,2)


-- Orrery of the drowned: a hermit leviathan reclaims a sunken chapel bell.
local function lord(k,tag)
 local walk=tag=='Tidewalk'
 local prime=tag=='Gather'
 local snap=tag=='Slam'
 local broken=tag=='Shattered'
 local ender=tag=='Submerge'
 local sinking=ender and cycle(k,0,4,10,18,28,39,54,74,93,115,145,174) or 0
 local bob=cycle(k,0,-2,-3,-3,-1,1,1,0)
 local punch=snap and cycle(k,-5,-9,-8,-2,6,10,7,4,1,0) or 0
 local lift=prime and cycle(k,0,-2,-3,-6,-7,-7,-5,-2) or snap and cycle(k,-2,-8,-11,-6,4,10,6,2,-2,0) or broken and cycle(k,0,4,9,11,10,8,6,3) or 0
 local z=98+punch
 local y=118+bob+lift+sinking
 local function darkwash()
  if ender then
   for it in img:pixels() do
    local p=it()
    if p~=0 then
     if it.y>199 or k>9 then it(0)
     elseif it.y>175 and k>2 then it(tint(p,b0,.32)) end
    end
   end
  elseif broken and k<2 then effectOn(k,'Hurt') end
 end
 local function limb(i,far)
  local f=walk and (k+i*2+(far and 4 or 0))%8 or 2
  local dx=walk and cycle(f,14,7,0,-7,-13,-16,-6,9) or 0
  local hp=walk and cycle(f,0,0,0,0,1,9,15,7) or 0
  local a=55+24*i+(far and 11 or 0)
  local u,v=a+dx+(i-1)*7,203-hp+(far and -4 or 0)
  local jx=a+round(dx*.4)+(i-1)*9-13
  local jy=169+bob+floor(lift*.5)-round(hp*.44)
  local baseX=z-44+23*i
  local baseY=y+27
  local p={baseX,baseY,jx,jy,u-4,v-10,u+3,v-1}
  chain(n0,p,10)
  chain(far and n1 or b1,p,7)
  chain(far and n2 or b3,p,3)
  line(far and q2 or b5,jx-3,jy+2,u-7,v-9)
  oval(n0,jx,jy,8,9)
  oval(far and v1 or v2,jx,jy-1,7,7)
  path(far and v3 or v5,{jx-6,jy,jx-5,jy-5,jx-2,jy-7,jx+3,jy-7})
  loz(n0,jx+1,jy,4,4) loz(g3,jx+1,jy,2,2)
  dot(g6,jx+1,jy-1)
  poly(n0,{u-10,v-9,u-1,v-14,u+4,v-6,u+16,v,u-8,v})
  poly(far and n2 or q3,{u-8,v-9,u-2,v-13,u+3,v-5,u+13,v-1,u-6,v-1})
  path(far and n4 or q6,{u-8,v-9,u-2,v-13,u+2,v-5,u+12,v-1})
  line(g3,u+6,v-4,u+4,v-1)
 end
 ink('01  Distant stilts',q3,function()
  if not ender or k<=4 then for i=0,3 do limb(i,true) end end
 end)
 ink('02  Banner fins',p3,function()
  if ender and k>=8 then return end
  local w=sin(phase(k))
  local function tail(i)
   local x=z-54 local a=y-6+i*13
   local X=10+4*i+round(w*4)
   local Y=a-28+i*14+round(4*sin(phase(k)+i*1.7))
   poly(n0,{x+9,a+15,x-16,a+9,X+6,Y+15,X,Y,X+8,Y+5,X+11,Y-11,x-11,a-7,x+4,a-11})
   poly(p2,{x+5,a+11,x-15,a+6,X+7,Y+14,X+2,Y+3,X+10,Y+8,X+11,Y-8,x-12,a-4,x+4,a-9})
   poly(p4,{x,a+4,X+7,Y+9,X+14,Y+11,x-11,a-1})
   path(p5,{x,a-8,x-12,a-4,X+11,Y-9})
   line(v1,x-20,a+2,X+5,Y+7)
   dot(r6,X+3,Y+4)
  end
  for i=0,2 do tail(i) end
  darkwash()
 end)
 ink('03  Coiled mantle',b4,function()
  move(z,y)
  oval(q0,6,13,69,35)
  oval(b1,5,12,64,32)
  for i=0,5 do
   local u=-35+i*18
   oval(n0,u,21,12,16)
   oval(b2,u,19,11,14)
   oval(b3,u-1,18,9,12)
   path(b5,{u-7,20,u-5,13,u,9})
   line(q2,u+4,16,u+5,29)
   line(q0,u+1,27,u+6,26)
   dot(b6,u-4,14)
  end
  -- A curving neck joins the shell and the mask.
  poly(n0,{22,9,34,-29,53,-45,70,-46,81,-34,91,-13,81,28,44,37,23,26})
  poly(b2,{27,5,36,-28,54,-43,69,-43,79,-33,88,-11,78,25,46,34,23,24})
  for i=0,4 do
   local x=47+i*7
   local d=round(6*sin(i*.52))
   path(q0,{x-4,-28+d,x+4,-16+d,x+1,9+d,x-6,23+d})
   path(b4,{x-3,-29+d,x+5,-16+d,x+2,9+d,x-5,23+d})
  end
  move()
  darkwash()
 end)
 ink('04  Nautilus armour',v4,function()
  move(z-8,y-12)
  local dx=-4
  oval(n0,dx,0,58,60)
  oval(v1,dx,0,56,58)
  local function point(a,r) return dx+round(cos(a)*r),round(sin(a)*r) end
  local function fan(a,b,inner,outer,color)
   local x,y=point(a,inner);local x1,y1=point(a,outer)
   local u,v=point(b,outer);local u1,v1=point(b,inner)
   poly(color,{x,y,x1,y1,u,v,u1,v1})
  end
  for i=0,21 do
   local a=i*pi/11 local e=a+.269
   local far=56+round(3*sin(.79*i))
   local light=(i>9 and i<18) and 2 or (i>6 and i<19) and 1 or 0
   fan(a,e,29,far,v[light+2])
   fan(a+.032,e-.034,34,far-3,v[light+3])
   fan(a+.02,e,far-5,far,q[light+3])
   fan(a+.034,a+.08,30,far-2,v[light+4])
   local X,Y=point(a,far)
   local x1,y1=point(e,far)
   line(i>7 and i<18 and v5 or v3,X,Y,x1,y1)
   local x2,y2=point(a,34)
   line(n0,x2,y2,X,Y)
   if i%2==0 then
    local ex,ey=point(a+.13,far-8)
    loz(n0,ex,ey,2,3)
    loz(i%4==0 and b6 or g4,ex,ey,1,2)
   end
  end
  oval(n0,dx,0,39,39)
  ring(dx,0,38,4,{w2,g3,w4,j2})
  oval(v1,dx,0,34,34)
  oval(v2,dx-1,-1,31,31)
  local line1,line2={},{}
  for i=0,118 do
   local angle=pi*.31+.132*i
   local x,y=point(angle,3+.26*i)
   line1[#line1+1]=x line1[#line1+1]=y
   line2[#line2+1]=x-1 line2[#line2+1]=y-2
  end
  chain(n1,line1,5)
  chain(v4,line2,2)
  if prime or broken or snap then path(prime and p5 or r4,line2) end
  oval(g1,dx,0,8,8);oval(g4,dx,0,6,6);oval(n0,dx,0,5,5)
  loz(b5,dx,0,4,5);dot(b7,dx-2,-2)
  for _,p in ipairs({{-50,-5},{-25,-48},{9,-45},{32,-34},{-40,32}}) do
   star(s7,p[1],p[2],1)
  end
  if broken or ender then
   path(n0,{-33,-45,-26,-32,-28,-27,-11,-14,-8,-4,-3,-2,9,4,19,18,18,26,30,33})
   path(r5,{-32,-45,-25,-32,-27,-27,-10,-14,-7,-4,-2,-2,10,4,20,18,19,26,31,33})
   path(r6,{9,5,13,-8,10,-16,21,-32})
   path(r5,{-30,-26,-42,-28,-55,-22})
  end
  move()
  darkwash()
 end)
 ink('05  Drowned diadem',g4,function()
  move(z-9,y-61)
  local function tine(q,rise)
   poly(n0,{q-10,0,q-9,-16,q-3,-11,q,-rise,q+5,-11,q+9,-17,q+9,-2})
   poly(g2,{q-8,-2,q-8,-13,q-3,-9,q,-rise+3,q+5,-8,q+8,-13,q+7,-4})
   poly(g4,{q-6,-4,q-1,-10,q,-rise+5,q+3,-10,q+5,-7,q,-2})
   line(t7,q-3,-10,q,-rise+3)
   loz(g2,q,-rise+1,2,3) dot(g6,q-1,-rise)
   loz(p2,q,-9,2,4);dot(r6,q,-10)
  end
  if not broken and not ender then
   tine(-17,27) tine(17,29) tine(0,36)
  else
   tine(0,20)
   poly(j1,{-21,0,-24,-19,-19,-13,-16,-17,-12,-6,-9,-13,-4,1})
   path(g4,{-24,-18,-20,-9,-16,-15,-11,-6})
  end
  poly(n1,{-28,-6,0,-15,28,-6,23,4,0,-5,-23,4})
  poly(g3,{-26,-5,0,-13,26,-5,22,2,0,-6,-22,2})
  path(g6,{-25,-5,0,-13,25,-5})
  loz(n0,0,-8,8,10);loz(g5,0,-9,6,8);loz(p2,0,-9,5,7);loz(r5,0,-10,3,5)
  dot(g7,-2,-12)
  for _,u in ipairs({-20,-10,10,20}) do loz(b1,u,-6+abs(u)//5,2,3) dot(g7,u,-7+abs(u)//5) end
  move()
  darkwash()
 end)
 ink('06  Spines and corals',p4,function()
  for _,s in ipairs({-1,1}) do
   local x=z-8+s*42
   local v=y-43
   local drift=cycle(k+s,0,0,1,1,0,-1,-1,0)
   with(x,v,function()
    local q={s*2,12,s*8,1,s*10,-14,s*20,-25+drift,s*19,-36+drift}
    local p={s*10,-13,s*25,-11,s*29,-22+drift}
    for _,a in ipairs({q,p}) do chain(n0,a,6);chain(p2,a,4);path(r5,a) end
    line(r4,s*13,-17,s*12,-29+drift)
    line(r5,s*18,-28,s*23,-32+drift)
    dots(p6,{s*12,-28+drift,s*18,-34+drift,s*29,-23+drift})
    loz(p5,s*19,-35+drift,2,3) dot(g6,s*18,-36+drift)
   end)
  end
  darkwash()
 end)
 ink('07  Pillar legs',q4,function()
  if ender and k>=5 then return end
  for i=0,3 do limb(i,false) end
 end)
 local axisX=z+59 local axisY=y-16+lift//2
 ink('08  Pearl mask',p5,function()
  move(axisX,axisY)
  poly(n0,{-27,3,-16,-22,1,-31,19,-28,34,-13,45,-11,37,-7,44,6,37,22,18,30,0,23,-14,31,-15,19,-25,23,-23,15,-33,13})
  poly(v1,{-26,4,-14,-21,1,-29,18,-26,33,-12,41,-11,34,-6,41,6,36,20,19,28,0,21,-12,28,-14,17,-23,21,-19,11,-30,12})
  poly(q3,{-22,2,-13,-18,1,-27,14,-24,25,-17,36,-11,24,-12,1,1,-21,12})
  poly(q4,{-19,1,-12,-16,2,-26,11,-24,17,-20,1,-17,-6,-6})
  path(q6,{-19,-1,-12,-17,3,-27,16,-24})
  poly(n0,{-8,3,8,-8,29,-13,38,0,37,13,30,22,10,22,-2,18})
  poly(p1,{0,4,9,-5,28,-9,34,-2,29,8,22,14,6,14})
  local f=broken and 2 or prime and 10 or k==7 and 3 or 7
  oval(r3,18,3,13,f+1)
  oval(g4,18,3,11,f);oval(g6,18,3,9,max(1,f-2))
  loz(n0,19,3,2,f-1)
  dot(g7,14,0);h(g7,13,15,1)
  path(p5,{7,-3,11,-6,20,-8,27,-8,33,-4})
  path(g3,{9,14,17,17,25,16,32,10})
  for i=0,3 do
   local X=4+i*8 local length=cycle(i,10,15,13,8)
   poly(s3,{X,18,X+5,18,X+3,18+length})
   line(s7,X+1,18,X+3,17+length)
  end
  path(q6,{-19,5,-8,-4,-3,-12,6,-15})
  loz(g1,-12,-2,6,10) loz(g4,-12,-2,5,8)
  loz(b2,-12,-2,3,6) dot(g7,-13,-5)
  move()
  darkwash()
 end)
 ink('09  Braided tendrils',b6,function()
  for j=0,3 do
   local stroke={}
   local x=axisX+4+j*8
   local p=phase(k)+j
   for n=0,14 do
    local d=round(n*3+6*sin(p*.2+n*.21))
    stroke[#stroke+1]=x+round(n*.8+sin(p+n*.35)*min(n*1.3,8))
    stroke[#stroke+1]=axisY+16+d
   end
   chain(n0,stroke,4) chain(j%2==0 and b4 or p4,stroke,2)
   loz(j%2==0 and b6 or r6,stroke[29],stroke[30],2,4)
  end
  darkwash()
 end)
 ink('10  Crusher',p4,function()
  if ender and k>6 then return end
  local Y=y+42+lift
  local X=z+62+punch
  local stick={z+26,y+12,z+14,y+36,z+21,y+50,X-7,Y}
  chain(n0,stick,15)
  chain(b2,stick,10);chain(b4,stick,4);path(b6,stick)
  for i=3,7,2 do
   oval(q0,stick[i],stick[i+1],10,10)
   oval(q3,stick[i],stick[i+1]-2,8,8)
   oval(q2,stick[i]+2,stick[i+1],5,5)
   dot(g7,stick[i]-4,stick[i+1]-5)
  end
  move(X,Y)
  local reach=(prime or snap) and 3 or 0
  poly(n0,{-10,2,1,-12,14,-13,27,-8,38,-9-reach,31,0,16,1,24,6,42,5,30,16,10,20,-4,14})
  poly(p2,{-8,2,1,-10,13,-11,25,-6,34,-8-reach,30,-2,9,0,24,8,38,7,29,14,11,18,-3,13})
  poly(r3,{-5,2,2,-8,15,-9,22,-5,3,0,21,12,32,11,17,16,1,12})
  path(r6,{-8,4,1,-9,14,-11,24,-6,33,-8-reach})
  line(r5,8,4,25,11)
  path(g4,{0,-6,-2,2,1,9,10,13,10,16})
  loz(w1,6,1,4,5) loz(g5,6,1,3,4) dot(g7,5,0)
  line(s7,28,-3,36,-8-reach)
  line(s7,30,9,39,7)
  move()
  darkwash()
 end)
 ink('11  Tidal bolt and undertow',g4,function()
  if prime then
   local x=204 local v=axisY+15
   local d=cycle(k,1,3,6,9,12,14,15,14)
   oval(v0,x,v,d+1,d+1);oval(p3,x,v,d,d);oval(r5,x,v,max(1,d-2),max(1,d-2))
   oval(g5,x,v,max(1,d-4),max(1,d-4));star(g7,x,v,d)
   ring(x,v,d+6,1,{p6})
   for m=1,10 do
    local a=phase(k)+pi*.2*m
    dot(g6,x+cos(a)*(d+9),v+sin(a)*(d+9))
   end
  elseif snap and k>=4 and k<9 then
   flecks(k-2,203,184,25,321,b)
   star(g6,207,188,8-k)
   if k<=6 then h(g5,180,220,197) end
  elseif ender then
   local r=prng(8373)
   for i=1,57 do
    local x=r(18,202)
    local y0=r(190,203)
    local len=r(4,18)
    h(choose(r,{b2,q3,b5,q5}),x+round(2*sin(phase(k)+i)),x+len,y0)
   end
   for i=0,6 do flecks(min(k,7),42+i*23,193,12,i*142+2,b) end
  end
 end)
end
job('Adversaries','Abyss_Regent',240,208,120,204,tags({'Vigil',8,152},{'Tidewalk',8,132},{'Gather',8,136},{'Slam',10,{125,130,137,165,112,92,110,134,152,216}},{'Shattered',8,147},{'Submerge',12,137}),lord,9)

