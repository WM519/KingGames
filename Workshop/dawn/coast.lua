-- The tidal road. Both ends of each module use the same hand-drawn cut.
local function fixedEdge()
 for _,x in ipairs({0,img.width-1}) do
  local v=x==0 and 1 or img.width-2
  for y=0,img.height-1 do
   if x>0 then dot(get(0,y),x,y) end
  end
 end
end
local function road(k,name,i)
 local key=7367+i*37
 local function edge(u)
  local grassA=(i==3 or i==4)
  local blend=sin(pi*u/127)^2
  local p=(i==3 or i==5) and 1 or -1
  return round(blend*(sin(.18*u+i)*1.5+sin(.044*u+i)*.7+p*(grassA and 4 or 0)))
 end
 local rd=prng(key)
 ink('01  Earth',w4,function()
  for x=0,127 do
   local lean=edge(x)
   local shade=lean<0 and t4 or t5
   vert(w0,x,5,31)
   vert(w2,x,11,23)
   vert(w3,x,7,18)
   vert(w4,x,8+lean,15)
   vert(shade,x,9+lean,13)
   dot(t6,x,10+floor(lean/2))
   if lean==0 then dot(t5,x,11) end
  end
  for a=1,46 do
   local x=rd(2,118);local v=rd(8,17)
   local c=v<12 and choose(rd,{w5,t5,t6,w6}) or choose(rd,{w4,w3,w5,t4})
   h(c,x,min(126,x+rd(1,15)),v)
  end
  h(t6,0,4,10) h(t6,123,127,10)
  fixedEdge()
 end)
 ink('02  Road detail',t6,function()
  local rng=prng(key+271)
  if i==1 or i==5 then
   local x=16
   for j=1,3 do
    while x<=110 do
     local y=6+j*3+rng(-1,0)
     local w0=rng(6,17)
     local c=choose(rng,{m4,m5,t4,m5})
     h(w2,x,x+w0-1,y+2)
     h(c,x-1,x+w0,y+1)
     h(c,x+1,x+w0-2,y)
     h(m6,x+2,x+rng(3,w0-1),y)
     if rng(2)==1 then dot(t7,x,y+1) end
     x=x+w0+rng(1,4)
    end
    x=10+rng(1,10)
   end
  elseif i==2 then
   for j=1,18 do
    local x,y=rng(10,112),rng(8,16)
    h(choose(rng,{m3,t3,w3}),x,x+2,y)
    dot(w7,x+1,y-1)
    if j%4==0 then h(w6,x+1,x+6,y-1) end
   end
   h(t4,20,105,13)
   h(w6,26,78,12)
  else
   for j=1,24 do
    local x,y=rng(3,123),rng(8,16)
    dot(choose(rng,{w4,j3,w6,t6,w5}),x,y)
    if j%3==1 then h(w6,x-1,x+2,y) end
   end
   if i==0 then
    for j=0,2 do
     local u=19+j*33
     line(w3,u,15,u+8,15) line(t5,u+2,14,u+14,14)
    end
   end
  end
 end)
 ink('03  Far verge',l5,function()
  local r=prng(14227+i*39)
  for x=0,127 do
   local g0=round(4+edge(x)*.65)
   vert(l2,x,4,6+max(g0-4,0))
   vert(l4,x,4,4+max(g0-4,0))
   if x>=2 and x<=125 then
    local y0=r(1,4)
    if i==3 then y0=2 end
    line(choose(r,{l3,l4,l4,l5}),x,4,x+r(-1,1),y0)
    if r(4)==3 then dot(l6,x,y0) end
    if (i==3 or i==4) and g0>4 then
     vert(i==3 and l5 or l4,x,5,g0)
     if r(2)==1 then h(l6,x,x+1,g0) end
    end
   end
  end
  if i==4 then
   for j=1,34 do
    local x=r(28,98) local y=r(6,12)
    h(choose(r,{l3,l4,l5,l6}),x,x+r(1,5),y)
   end
  end
  fixedEdge()
 end)
 ink('04  Undercut & gravel',m2,function()
  local r=prng(1111+i*427)
  for x=0,127 do
   local f=sin(x*pi/127)^2
   local rise=round(f*(1+1.4*cos(x*.16+i)+2*sin(x*.07)))
   local p=19-rise
   vert(j1,x,p,28)
   vert(j2,x,p,p+2)
   vert(n0,x,27+floor(rise/2),31)
   dot(w3,x,p-1)
   dot(l2,x,p)
   dot(l4,x,p-1)
  end
  for j=1,19 do
   local u=r(5,119) local y=r(21,26)
   local e=min(u+r(2,11),126)
   h(choose(r,{m2,m1,j2,m0}),u,e,y)
   h(j0,u+1,e-1,y+1)
   if j%3==0 then h(m3,u+1,u+3,y-1) end
  end
  if i==5 then
   for u=3,114,13 do
    brick(u,21,u+11,27,2,1341*u)
    dots(m4,{u+1,21,u+2,21})
   end
  end
  fixedEdge()
 end)
 ink('05  Turf & sedge',l3,function()
  local r=prng(key+1228)
  for j=1,(i==4 and 83 or 41) do
   local u=r(5,121);local y=r(18,21)
   local c=choose(r,{l2,l3,l3,l4,l4,l5})
   line(c,u,y,u+r(-2,2),y-r(1,3))
   if r(3)==1 then dot(l6,u,y-2) end
   if r(4)==1 then h(l3,u-1,u+4,y+1) end
  end
  if i==3 or i==2 then
   for v=1,7 do
    local x=r(12,110)
    dots(g6,{x,16,x+1,16})
    dot(r5,x+1,15)
   end
  end
  if i==1 then
   for j=0,5 do
    local u=11+j*20
    h(w4,u,u+4,18)
    dot(g6,u+1,18)
   end
  end
 end)
end
job('Coast','Causeway',128,32,64,13,tags('Sand','Cobbles','Shingle','MeadowWest','MeadowEast','OldQuay'),road,3)
local function reedsAt(x,y,height,dir,rseed)
 local rr=prng(rseed)
 for i=1,27 do
  local hgt=rr(4,height) local d=rr(-8,7)
  local lean=dir+rr(-5,6)
  local u=x+d+round(lean*.67)
  local c=choose(rr,{l1,l2,l3,l4,l4})
  poly(c,{x+d-1,y,x+d,y-hgt//2,u,y-hgt,x+d+1,y-hgt//2,x+d+2,y})
  if i%2==1 then line(l5,x+d,y-1,u,y-hgt) end
 end
 for i=1,4 do
  local hgt=height+rr(1,6)
  local u=x+dir+rr(-5,6)
  line(l3,x+i,y,u,y-hgt)
  vert(t2,u,y-hgt-3,y-hgt+3)
  vert(w4,u+1,y-hgt-3,y-hgt+2)
  dot(w6,u+1,y-hgt-3)
 end
end
function plant(k,name,i)
 local rr=prng(2187+i*24)
 ink('01  Low leaves',l3,function()
  if i<3 then grass(32,43,16,8,321+i)
  elseif i==3 then rock(35,43,10,0) rock(20,43,5)
  elseif i<6 then foliage(32,34,17,7,9214+i,0,i==5 and b or nil)
  elseif i==6 then rock(25,43,7,-1) rock(42,43,5)
  elseif i<9 then grass(34,43,17,11,415+i)
  elseif i==9 then rock(30,43,6,0) rock(42,43,4,0)
  else
   foliage(31,38,14,4,91+i,-1)
   rock(45,43,5,-1)
   grass(24,43,6,7)
  end
 end)
 ink('02  Stems',l4,function()
  if i<3 then
   for j=1,14 do
    local x=rr(16,47) local v=rr(4,17)
    local a=rr(-4,4)
    path(choose(rr,{l1,l2,l3,l3}),{x,43,x+floor(a*.4),43-floor(v*.51),x+a,43-v})
    dot(l5,x+a,43-v)
    line(l4,x+a,min(43,48-v),x+a+3,45-v)
   end
  elseif i==3 then grass(25,43,10,10,735) grass(45,43,6,8,907)
  elseif i==4 or i==5 then
   foliage(24,31,7,6,74,0,i==5 and b or nil)
   foliage(40,26,10,8,97,0,i==5 and b or nil)
   grass(40,43,12,8,892)
  elseif i==6 then
   for j=0,4 do
    local x=19+j*6
    local y=cycle(j,32,25,35,26,31)
    line(s6,x+1,y,x,42)
    oval(r2,x,y,4,3)
    h(s7,x-3,x+3,y+1) oval(r4,x,y-1,3,2)
    dot(s7,x-1,y-2) dot(r7,x+1,y)
    h(r6,x-1,x+1,y-3)
   end
  elseif i==7 or i==8 then reedsAt(32,43,i==7 and 29 or 20,i==7 and -3 or 6,786*i)
  elseif i==9 then
   for j=1,6 do
    local x=rr(20,41)
    local len=rr(17,23)
    local a=rr(-3,3)
    line(l2,x,42,x+a,42-len)
    for q=1,5 do
     local f=q%2==1 and -1 or 1
     line(b5,x+a,44-len+q*3,x+a+f*(6-q//2),41-len+q*3)
     line(b3,x+a,45-len+q*3,x+a+f*(6-q//2),43-len+q*3)
     dot(b6,x+a+f*(6-q//2),41-len+q*3)
    end
   end
  elseif i==10 then
   post(22,18,29,41,0)
   post(36,9,42,42,0)
   bind(36,15,42)
   bind(22,21,29)
   rope(w3,28,26,39,21,6) rope(w6,28,25,39,20,6)
  else
   post(26,22,36,41)
   bind(26,29,36,true)
   oval(w2,31,21,6,2) oval(w5,31,21,5,1)
   h(w2,29,32,21)
  end
 end)
 ink('03  Petals and seed heads',g5,function()
  if i<3 then
   local rr=prng(2187+i*24)
   for j=1,14 do
    local x=rr(16,47) local v=rr(4,17)
    local a=rr(-4,4)
    rr(1,4)
    local u,y=x+a,43-v
    if j%2==1 or i==1 then
     local c=i==0 and s7 or i==1 and g5 or p5
     star(c,u,y,i==1 and 1 or (j%3==0 and 2 or 1))
     dot(i==0 and g4 or i==1 and t3 or s7,u,y)
    end
   end
  elseif i==4 then
   dots(r5,{18,31,24,28,40,23,43,25,38,31,32,34,27,32})
   dots(r3,{19,32,41,24,33,35,28,33})
  end
 end)
end
job('Coast','Verge',64,48,32,44,tags('Daisy','Goldcup','Heather','Stone','Holly','Myrtle','Amanita','TallReeds','Sedge','Bracken','Bollards','Stump'),plant,6)

