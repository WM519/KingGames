-- The Moonwell: a natural sea arch retaken by a tide of living shellfish.
local function crescent(x,y,r,edge,base)
 oval(edge,x,y,r,r)
 oval(base,x+floor(r*.4),y-floor(r*.18),r-1,r-1)
end
local function archRock(x,y,sign,seed)
 local function chip(d,c0,faces)
  local function pathpts(q)
   local a={}
   for j=1,#q,2 do a[#a+1]=x+sign*q[j] a[#a+1]=y+q[j+1]-d end
   return a
  end
  local p=pathpts(faces)
  poly(c0,p,n0)
  for j=1,#p-2,2 do
   local u,v,X,Y=p[j],p[j+1],p[j+2],p[j+3]
   if (X-u)*sign>1 and Y<=v+4 then
    line(q4,u+sign,v+1,X-sign,Y+1)
    line(q3,u+sign,v+2,X-sign,Y+2)
   end
  end
 end
 chip(0,q1,{-26,0,-28,-8,-18,-24,-19,-41,-8,-51,9,-50,11,-27,20,-15,19,-3,14,0})
 chip(39,q2,{-21,2,-18,-19,-11,-27,-8,-37,8,-35,17,-22,14,-8,4,4,-5,8})
 chip(68,n2,{-14,2,-6,-16,4,-25,22,-27,26,-13,16,-6,10,5,2,10})
 chip(87,q2,{4,-3,17,-14,27,-16,36,-17,42,-11,41,2,30,7,22,9,16,3})
 chip(16,q2,{-35,9,-25,-4,-25,-14,-11,-18,1,-11,1,-3,-8,5,-18,11})
 local r=prng(seed)
 for i=1,24 do
  local u=x+sign*r(-14,4) local v=y-r(19,65)
  if get(u,v)~=0 then
   local cx,cy=u+sign*r(1,5),v-r(1,5)
   line(i%3==1 and q3 or q0,u,v,cx,cy)
   if i%5==1 then dot(q4,cx,cy) end
  end
 end
end
local function portal(t,tag)
 local active=tag=='Open'
 local p=cycle(t,1,2,3,3,2,2,1,1)
 locked('01  Grotto',n2,function()
  arch(q0,88,79,54,131,55)
  arch(v0,88,80,51,131,50)
  arch(n0,88,82,46,131,45)
  rect(n0,24,119,151,131)
  for x=21,155,19 do rock(x,131,7,-1) end
  local r=prng(417)
  for i=1,14 do
   local x=r(52,120)
   local y=round(78-math.sqrt(47^2-(x-88)^2))
   local len=r(6,17)
   poly(n1,{x-4,y-3,x+4,y-3,x+2,y+len})
   line(v1,x+3,y,x+2,y+len)
  end
 end)
 ink('02  Rotating rift',v4,function()
  if active then
   oval(v1,88,87,40,43)
   oval(p1,88,87,34,39)
   oval(v0,88,87,29,35)
   oval(n0,88,87,22,30)
   for j=0,3 do
    local pts={} local inner={}
    for i=1,44 do
     local a=phase(t)/4+i*.049+j*pi*.5
     local w0=11+i*.63
     local l0=8+i*.6
     pts[#pts+1]=88+round(w0*cos(a)) pts[#pts+1]=86+round(1.11*w0*sin(a))
     inner[#inner+1]=88+round(l0*cos(a)) inner[#inner+1]=86+round(1.11*l0*sin(a))
    end
    chain(p2,pts,3) path(v3,inner) path(p4,pts)
    for i=63,87,4 do dot(p6,pts[i],pts[i+1]) end
   end
   local q=phase(t)
   for j=1,6 do
    local z=q/6+j*pi/3 local d=round(21+4*sin(z*3))
    star(p6,88+round(d*cos(z)),85+round(1.2*d*sin(z)),1)
   end
   loz(p3,88,86,7,14+p)
   loz(r5,88,87,4,10+p)
   loz(g5,88,87,2,6+p) vert(g7,88,82,89)
  else
   for j=0,2 do
    local x=cycle(j,69,103,84) local y=cycle(j,91,101,114)
    if (t+j)%6>0 then
     h(p2,x-2,x,y) h(p2,x+4,x+6,y)
     dot(p5,x-1,y) dot(p5,x+5,y)
    end
   end
  end
 end)
 locked('03  Storm basalt',q3,function()
  archRock(46,129,1,941)
  archRock(130,129,-1,1542)
  poly(n0,{72,31,72,21,80,13,95,13,105,24,101,43,88,54,75,40})
  poly(q2,{73,30,75,21,82,14,94,14,103,24,100,42,88,52,76,39})
  poly(q3,{75,27,84,16,94,15,91,27,83,41,77,38})
  path(q5,{73,27,82,15,94,14})
  loz(q0,88,32,13,18) loz(q4,88,32,11,16) loz(n1,88,32,10,15)
  for i=1,2 do
   local dir=i==1 and -1 or 1
   local function mirrored(c,a,paint)
    for k=1,#a,2 do a[k]=88+dir*a[k] end
    if paint then poly(c,a) else path(c,a) end
   end
   mirrored(n1,{34,45,48,49,51,58,49,71,43,78,32,82,38,69},true)
   mirrored(q2,{34,44,43,47,47,53,42,69,36,77,38,63},true)
   mirrored(q4,{42,47,35,44,27,33,19,32})
   mirrored(q4,{39,42,32,35,32,30})
   mirrored(q1,{12,21,30,28,36,33,38,29,42,34,37,38,24,36,18,29},true)
   mirrored(q4,{17,27,25,31,34,32})
   mirrored(q5,{38,54,35,61,31,66})
   mirrored(q4,{53,55,58,68,56,74})
   mirrored(q3,{36,77,45,73,54,76})
   mirrored(q4,{51,76,55,79,54,84})
   mirrored(n0,{54,85,48,92,51,96,50,98})
   mirrored(q5,{37,84,31,90,34,98,36,96})
   mirrored(q3,{36,97,43,107,53,110})
   mirrored(q4,{59,110,56,102,60,96})
   mirrored(q1,{26,107,35,114,40,122,22,120},true)
   mirrored(q4,{26,106,34,114,38,120})
   mirrored(q2,{52,43,59,29,57,37,48,47},true)
   mirrored(q3,{46,41,57,30})
   mirrored(q3,{54,92,63,97,68,105})
   mirrored(q5,{32,77,30,77})
   local u=88+dir*37
   poly(q0,{u,39,u+dir*17,29,u+dir*21,15,u+dir*21,38,u+dir*9,46})
   path(q4,{u,39,u+dir*17,29,u+dir*21,15})
   path(q3,{u+dir*14,38,u+dir*19,30,u+dir*21,22})
   for j=0,2 do
    local x=u+dir*9
    local y=65+j*19
    loz(m1,x,y,5,8) loz(q4,x,y,4,7) loz(n0,x,y,3,5)
   end
  end
 end)
 ink('04  Runes',p4,function()
  local c=active and (t%4<2 and p6 or r6) or q4
  loz(c,88,32,8,13) loz(n1,88,32,6,10)
  if active then loz(r4,88,32,4,8) loz(g5,88,32,2,5) vert(g7,88,29,33)
  else crescent(88,32,5,q4,n1) end
  for j=0,5 do
   local x=42+(j//3)*92
   local y=65+j%3*19
   loz(c,x,y,(j+t)%3==1 and 2 or 1,4)
   if active then dot(g7,x,y-1) end
  end
 end)
 locked('05  Coral & wrack',l2,function()
  local r=prng(752)
  for i=0,5 do
   local x=cycle(i,26,32,39,137,144,151)
   local f=r(-1,1)
   local y=r(101,114)
   chain(p1,{x,127,x+3,y+4,x+f*4,y-6},3)
   path(r3,{x,126,x+2,y+4,x+f*4,y-7})
   path(r4,{x+1,y+4,x-5,y+3,x-6,y-3})
   dot(r6,x-6,y-3)
  end
  foliage(26,125,13,5,182,-1,b) foliage(141,123,10,6,701,-1,b)
  rock(19,131,7,-1) rock(148,131,7,-1) grass(160,131,6,16,451,b)
  grass(17,131,8,12,128,b)
  ivy(62,44,20,216,-1) ivy(53,45,10,178)
  ivy(124,48,26,221,-1) ivy(128,52,12,731)
 end)
 ink('06  Tide foam',b5,function()
  local r=prng(1218)
  for i=1,32 do
   local x0=r(49,116)+round(2*sin(phase(t)+i))
   local y=r(123,131)
   h(choose(r,active and {p2,p4,p5,b5} or {b1,b2,b3,b4}),x0,x0+r(3,10),y)
  end
  if active then
   for i=0,9 do
    local q=(t+i)%8
    local x=59+i*6+round(4*sin(q*.54+i))
    dot(q==2 and r7 or p5,x,121-q*3-i%3)
   end
  end
 end)
end
job('Defense','Moonwell',176,136,88,132,tags({'Quiet',8,200},{'Open',8,115}),portal,8)


local function beacon(t,tag)
 local lit=tag~='Dormant'
 locked('01  Carved platform',m5,function()
  stone(13,78,82,91,6,3,732)
  coping(9,86,86,5,-1)
  coping(14,74,81,5,0)
  beam(15,70,80,74)
  for _,x in ipairs({23,64}) do
   post(x,29,x+8,72)
   bind(x,60,x+8,true)
   bind(x,41,x+8)
   brace(x+4,49,x==23 and 40 or 55,30,3,-1)
   peg(x+4,69,true)
  end
 end)
 locked('02  Crooked eaves',b4,function()
  beam(12,27,83,33)
  roof(44,51,12,7,88,26,roof_pine)
  finial(48,8,2)
  for _,x in ipairs({16,78}) do
   vert(j0,x,33,45) lamp(x,48,0)
  end
  h(g4,28,68,30)
  loz(g2,48,31,4,4) loz(g5,48,31,3,3) dot(g7,48,30)
 end)
 ink('03  Bronze bell',g5,function()
  local v=tag=='Ring' and cycle(t,0,-3,-6,-3,2,5,3,1) or 0
  local c=lit and g or w
  local x=48+v
  lineband(j1,48,34,x,43,4)
  line(c[6],47,34,x-1,43)
  oval(w1,x-v//2,62,3,4) oval(g4,x-v//2,61,2,3)
  poly(j0,{x-14,59,x-10,55,x-8,43,x-4,39,x+4,39,x+8,43,x+10,55,x+14,59,x+14,62,x-14,62})
  poly(c[4],{x-13,60,x-9,55,x-7,44,x-3,40,x+3,40,x+7,44,x+9,55,x+13,60})
  poly(c[5],{x-10,58,x-6,44,x-4,42,x+3,43,x+5,57})
  line(c[7],x-7,56,x-5,45)
  h(c[3],x-8,x+8,46) h(c[6],x-8,x+6,45)
  h(c[6],x-12,x+11,59) h(c[7],x-10,x-3,59)
  loz(c[3],x,52,4,5) loz(c[7],x,52,3,4) dot(b2,x,52)
 end)
 ink('04  Air ripples',b5,function()
  if lit then
   if tag=='Ring' then
    for i=0,1 do
     for _,sign in ipairs({-1,1}) do
      local d=20+2*((t+3*i)%8)
      local x=48+sign*d
      local c=(t+3*i)%8<4 and g6 or t7
      path(c,{x,40,x+sign*3,44,x+sign*4,53,x+sign*2,60,x-sign,63})
     end
    end
   else
    local f=cycle(t,0,1,1,0,0,0,0,0)
    star(g7,42,46,f+1) dot(g7,48,52)
   end
  end
 end)
 locked('05  Shore flowers',l4,function()
  foliage(19,85,9,4,341,-1)
  grass(11,91,6,8)
  rock(28,91,4)
  grass(74,91,9,9)
  rock(84,91,6)
 end)
end
job('Defense','Tidebell',96,96,48,92,tags('Dormant',{'Ready',8,130},{'Ring',8,90}),beacon,17)
job('Defense','Breakwater',96,96,48,92,tags({'Beacon',8,120},'Unlit'),function(k,tag)
 locked('01  Capstones',m4,function()
  stone(27,73,67,91,7,4,254)
  coping(25,87,70,4,-1)
  coping(24,69,71,5)
  stone(33,51,62,68,6,3,621)
  coping(32,49,64,4,0)
  for x=35,62,9 do
   brick(x-3,53,x+3,57,4)
   brick(x-2,58,x+2,60,3)
   brick(x-1,61,x+1,63,2)
  end
  foliage(62,71,8,4,671)
  ivy(64,70,11,351)
  grass(26,91,9,11) rock(33,91,5)
  grass(71,91,9,7)
 end)
 ink('02  Fire',g4,function()
  if tag=='Beacon' then
   flame(54,39,21,k+2)
   flame(41,39,22,k+5)
   flame(47,39,30,k)
   sparks(47,26,k,11,20,915)
  end
 end)
 locked('03  Brazier',g2,function()
  poly(n0,{26,36,70,36,64,47,56,50,39,50,32,47})
  poly(n3,{28,38,68,38,63,46,56,48,38,48,33,46})
  h(g3,26,69,37) h(g6,29,55,37)
  h(n1,32,64,40) h(w4,36,59,46)
  for x=34,64,6 do vert(n0,x,41,44) dot(g3,x+1,42) end
  loz(n0,48,43,7,6) loz(g3,48,43,5,5) loz(g6,48,43,3,3) dot(b2,48,43)
 end)
end,9)

