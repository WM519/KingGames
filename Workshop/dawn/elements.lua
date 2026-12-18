-- Overlay tiles. Draw on the torus, including the endpoints, for clean panning.
local function rgba(c,a) return (c&0xffffff)|(clamp(round(a),0,255)<<24) end
local function wrapdot(c,x,y)
 local w,h=img.width-1,img.height-1
 x=round(x)%w y=round(y)%h
 dot(c,x,y)
 if x==0 then dot(c,w,y) end
 if y==0 then dot(c,x,h) end
 if x==0 and y==0 then dot(c,w,h) end
end
local function equalEdges(x,y)
 if x then for v=0,img.height-1 do dot(get(0,v),img.width-1,v) end end
 if y then for u=0,img.width-1 do dot(get(u,0),u,img.height-1) end end
end
local function rain(t,tag)
 local function drops(far)
  local rr=prng(far and 4212 or 54271)
  local speed=far and 1 or 2
  local amount=far and 58 or 24
  for i=1,amount do
   local x=rr(0,255) local y=rr(0,191)
   local depth=rr(1,3)
   local px=x-round(255*t/12) local py=y+round(speed*t*191/12)
   local len=rr(3,8)+(far and 0 or 5)
   local slant=far and .68 or .47
   for j=0,len do
    local q=(far and 55 or 102)+7*depth
    if j==0 or j==len then q=q*.5 end
    wrapdot(rgba(far and q6 or n7,q),px-j*slant,py+j)
   end
  end
 end
 ink('01  Far drops',q5,drops,true)
 ink('02  Gusts',q6,drops,false)
end
job('Weather','Rain',256,192,0,0,tags({'Shower',12,74}),rain,4)
local function winter(t,tag)
 local function snow(i,amount)
  local rr=prng(9813+i*237)
  for j=1,amount do
   local p=t*pi*2/24
   local x=rr(1,255)+round(sin(p+j*1.52)*(i+1)*8)-floor((t+1)*255/24)
   local y=rr(1,191)+round(t*191/24)+round(3*cos(p+j))
   local alpha=rr(90,148)+i*32
   wrapdot(rgba(i==0 and n6 or n7,alpha),x,y)
   if i>0 then wrapdot(rgba(v6,alpha-43),x-1,y-1) end
   if i==2 then
    for f=-1,1 do
     wrapdot(rgba(n7,alpha-12),x+f,y)
     wrapdot(rgba(n7,alpha-25),x,y+f)
    end
   end
  end
 end
 ink('01  Powder',q5,snow,0,107)
 ink('02  Drifting flakes',n6,snow,1,65)
 ink('03  Near flakes',n7,snow,2,21)
end
job('Weather','Snow',256,192,0,0,tags({'Snowfall',24,121}),winter,6)
job('Weather','Mist',384,128,0,96,tags({'Veil',16,175}),function(t)
 local function draw(far)
  local r=prng(far and 241 or 5457)
  for i=1,18 do
   local x=r(0,380) local y=r(25,99)+round(sin(phase(t)/2+i)*4)
   local radius=r(26,112)
   local ht=r(4,19)
   local alpha=r(33,68)
   for j=-ht,ht do
    local f=round(radius*math.sqrt(1-(j/(ht+.3))^2))
    local drift=round((far and 383 or 766)*t/16)+round(7*sin(t*pi/8+i))
    local phase=round(5*sin(j*.47+i))
    for u=-f,f do
     local v=(x+u+drift+phase)%383
     local p=1-math.sqrt((u/radius)^2+(j/ht)^2)
     local a=round(max(0,p)*alpha/5)*5
     if a>((get(v,y+j)>>24)&255) then dot(rgba(far and b6 or n7,a),v,y+j) end
    end
   end
  end
  equalEdges(true,false)
 end
 ink('01  Distant sea mist',b6,draw,true)
 ink('02  Pale mist',n7,draw,false)
end,4)
job('Weather','Petals',256,192,0,0,tags({'Fall',24,116},{'Petal',24,110},{'Firefly',24,120}),function(t,tag)
 local function group(part)
  local r=prng(5716+3*part)
  for i=1,part==1 and 24 or 12 do
   local tau=t*pi/12 local u=round(16*cos(tau+i*3)) local v=round(8*sin(tau+i*1.35))
   local x=r(1,254)+u local y=r(1,190)+v
   local color=tag=='Fall' and choose(r,{r5,r6,g4,g5,w5,t6}) or choose(r,{s7,p7,p6,v7})
   local a=round(4*sin(i*3+tau))
   if tag=='Firefly' then
    local l=cos(tau+2*i)
    if l>-.62 then
     wrapdot(l>.2 and g6 or g4,x,y)
     if l>.85 then
      wrapdot(g7,x,y) wrapdot(g5,x-1,y)
      wrapdot(g4,x,y+1)
     end
    end
   else
    x=x+round(255*t/24);y=y+round(191*t/24)
    local d=tag=='Fall' and 3 or 2
    for j=0,d do
     local p=x+round(a*j/4)
     wrapdot(color,p,y+j)
     if part==2 and j>0 then wrapdot(tag=='Fall' and g3 or p5,p+1,y+j) end
     if j==1 then wrapdot(tag=='Fall' and g6 or n7,p-1,y+j) end
    end
   end
  end
 end
 ink('01  Far drift',p6,group,1)
 ink('02  Near drift',g4,group,2)
end,8)
job('Weather','Lightning',192,240,96,236,tags({'Fork',8,{45,60,75,48,60,75,95,150}}),function(k)
 local nodes={114,4,109,20,92,38,96,41,76,67,97,65,90,80,60,112,65,111,57,128,89,112,73,139,77,144,62,172,82,163,53,201,54,206,38,232}
 local side={{92,38,110,45,119,62,125,56,149,84,151,95,166,100},{57,128,51,134,45,127,28,147,14,157},{73,139,88,150,100,157,108,169,111,166,138,198},{92,77,111,87,133,80,131,92,154,119}}
 local g=cycle(k,1,3,4,2,4,3,2,1)
 ink('01  Forks',v4,function()
  for i,p in ipairs(side) do
   if i==1 or k>0 and k<6 then chain(rgba(v5,68+g*30),p,3) path(rgba(v7,43+g*45),p) end
  end
 end)
 ink('02  Stroke',q6,function()
  local p={}
  local ct=k==0 and 10 or k==1 and 26 or #nodes
  for i=1,ct do p[i]=nodes[i] end
  chain(rgba(q5,g*42),p,7)
  chain(rgba(v6,50+g*40),p,3)
  path(k==7 and v5 or v7,p)
  if k==2 or k==4 then star(g7,54,205,7);star(g7,96,65,5) end
 end)
end,4)
job('Weather','Wind',160,64,0,32,tags({'Gust',16,82}),function(t)
 for i=1,3 do
  ink('0'..i..'  Stream',q5,function()
   local q=(t+5*i)%16
   local x=round(q*8)-45
   for j=0,61 do
    local u=x+j
    local y=round(8+12*i+3*sin(i+j*.08+q*.26))
    local a=round(188*sin(pi*j/61))
    if u>1 and u<158 then dot(rgba(n7,a),u,y) end
   end
   local ex=x+61 local ey=round(8+12*i+3*sin(i+61*.08+q*.26))
   for j=0,14 do
    local a=j*.28
    local v=ey+round((1-cos(a))*4)
    if (ex+round(sin(a)*5))>1 then dot(rgba(b7,128-4*j),ex+round(sin(a)*5),v) end
   end
  end)
 end
end,8)
-- Lower water and lighting are compositing pieces. No actors are baked into these tiles.
local function tide(t,tag)
 local light=tag=='Day'
 local c=light and {q1,q2,q3,b3,b4,b5,b6,b7} or tag=='Night' and {n0,v0,q1,v1,q3,q5,b5,b6} or {v0,v1,p2,p3,p4,p5,w6,g5}
 ink('01  Water depth',q4,function()
  for y=0,95 do
   local f=1-y/95
   h(tint(c[1],c[4],round(f*.85*17)/17),0,255,y)
  end
 end)
 local function chop(far)
  local r=prng(far and 922 or 422)
  for i=1,far and 196 or 84 do
   local u=r(0,254)
   local v=r(0,94)
   local w=r(3,far and 28 or 14)
   local k=sin(t*pi/6+u*.23+i)
   local dx=round(k*6)
   local hgt=far and r(1,4) or r(3,7)
   local x=u+dx
   local len=round(w*(.75+.25*k))
   for j=1,len do
    local cc=c[hgt]
    local a0=(x+j)%255
    local old=get(a0,v)
    if not old or old==0 then old=c[1] end
    wrapdot(tint(c[1],cc,far and .58 or .72),a0,v)
   end
  end
 end
 ink('02  Small waves',q4,chop,true)
 ink('03  Reflected light',b5,chop,false)
end
job('Weather','Inlet',256,96,0,0,tags({'Day',12,115},{'Dusk',12,115},{'Night',12,115}),tide,6)
job('Weather','Ripples',192,64,0,0,tags({'Rings',16,90},{'Foam',16,110}),function(t,name)
 for j=1,2 do
  ink(j==1 and '01  Deep ripples' or '02  Near ripples',q5,function()
   local r=prng(7592+5*j)
   for i=1,(name=='Foam' and 59 or 13) do
    local a=(i*3+t)%16
    local x=r(0,190) local y=r(0,62)
    if name=='Rings' then
     local alpha=230-12*a
     for i=0,38 do
      if i%12<8 then
       local u=round(x+cos(i*pi/19)*(a+2))
       local v=round(y+sin(i*pi/19)*(.24*a+1))
       wrapdot(rgba(j==1 and b6 or s7,alpha),u,v)
      end
     end
    else
     if a<13 then
      for z=0,r(1,10) do wrapdot(rgba(j==1 and q5 or b6,60+round(130*sin(a*pi/13))),x+z+a,y) end
     end
    end
   end
  end)
 end
end,8)
job('FX','Halo',112,112,56,56,tags({'Amber',8,130},{'Frost',8,155},{'Scarlet',8,116}),function(k,tag)
 local c=tag=='Frost' and b or tag=='Amber' and g or r
 local a=cycle(k,0,2,3,1,0,-2,-3,-1)
 ink('01  Broad light',c[5],function() brushGlow(56,56,51+a,51+a,c[4],137+5*a,2.5) end)
 ink('02  Hot core',c[7],function() brushGlow(56,56,20+a,24+a,c[7],175+a*6,1.8) end)
end,8)
job('FX','Shadows',128,24,64,12,tags('Foot','Hoof','Building','Crate'),function(k,tag,i)
 local z=cycle(i,14,40,62,22)
 ink('01  Soft edge',q1,function()
  oval(rgba(n0,65),64,13,z,cycle(i,3,4,6,3))
 end)
 ink('02  Contact',n1,function()
  oval(rgba(n0,118),64,12,z-4,cycle(i,2,2,4,2))
 end)
end)


-- Saltmarsh and seasonal passes, keyed to the same road at y=13.
local function brine(k,tag,i)
 local xoffset=0
 local function roadpatch(layer)
  local tile=readart('Causeway',cycle(i,0,2,4,1,3,0))
  local saltMap={
   [l2]=b2,[l3]=b3,[l4]=l3,[l5]=l4,[l6]=z6,[w2]=m1,[w3]=m3,[w4]=m5,[w5]=m6,[w6]=s6,[t5]=m6,[t6]=s7,[j1]=q1,[j2]=q2,[w0]=q0,[j0]=b0,[n0]=b0
  }
  swapcolors(tile,saltMap)
  imprint(tile,0,0)
  if tag=='Estuary' then
   local src=readart('Causeway',0)
   imprint(Image(src,Rectangle(0,0,63,32)),0,0)
   for x=53,72 do
    for y=0,31 do if (x+y*5)%19>(x-53) then dot(src:getPixel(x,y),x,y) end end
   end
  end
 end
 ink('01  Salt crust',m6,roadpatch)
 ink('02  Puddles and scarp',b5,function()
  local r=prng(48777+i*573)
  if i==3 then
   for x=6,117,10 do
    local dy=r(-1,1)
    poly(j1,{x,7+dy,x+7,7+dy,x+10,17,x+2,17})
    h(w6,x+1,x+6,8+dy) lineband(t4,x+4,9+dy,x+5,15,5)
    dot(w2,x+4,11)
   end
  else
   for q=1,i==4 and 6 or 3 do
    local x=r(21,103)
    local y=r(9,16)
    oval(m4,x,y,r(7,18),2)
    oval(i==1 and b5 or b4,x,y,r(6,13),1)
    h(b6,x-4,x+5,y-1)
    h(v7,x-5,x-3,y)
   end
  end
  for u=1,12 do
   local x=r(5,119)
   local y=r(19,24)
   h(i==2 and b4 or m5,x-2,x+3,y)
   if u%2==1 then vert(s6,x+1,y-1,y+1) end
  end
 end)
 ink('03  Saltflowers',p6,function()
  local r=prng(9781+i*3851)
  for q=1,9 do
   local x=r(5,123)
   local y=r(4,7)
   line(z4,x,y,x+2,2)
   if i%2==0 then dot(p6,x+1,3) dot(p5,x+2,4) else h(l6,x,x+1,2) end
  end
  if tag=='Crystal' then
   for x=25,120,21 do
    poly(q4,{x-3,19,x-1,13,x+3,17,x+3,20})
    line(n7,x-2,17,x,14);h(v6,x-1,x+2,18)
   end
  end
 end)
end
job('Coast','Salt_Path',128,32,64,13,tags('WhiteSalt','TidePools','Crystal','Footbridge','Bog','Estuary'),brine,3)
local function reeds(k,tag)
 local r=prng(7612)
 ink('01  Shoal',b2,function()
  local c=tag=='Day' and {q3,b3,b4,b5} or tag=='Night' and {q0,q1,q2,q3} or {p1,p2,p3,p4}
  for y=64,159 do
   h(tint(c[1],c[3],round((y-64)/5)/19),0,767,y)
  end
  for i=1,230 do
   local x=r(0,762) local y=r(66,155)
   h(choose(r,c),x,min(767,x+r(2,29)),y)
  end
  equalEdges(true,false)
 end)
 ink('02  Channels',l3,function()
  local c=tag=='Night' and b or tag=='Dusk' and z or l
  for j=1,6 do
   local yy=49+j*18
   local speed=r(20,44)
   for x=0,767 do
    local q=x*pi*2/767
    local strength=sin(q*4+j)+.5*sin(q*12+j*2.34)+.35*cos(q*8)
    if strength>-.1 then
     local y=round(yy-3*sin(5*q+j))
     local u=round(1+4*strength)
     vert(c[2],x,y-u,y+1)
     vert(c[3],x,y-u,y-1)
     dot(c[5],x,y-u)
     if x%4==1 then dot(c[4],x,y-u-1) end
    end
   end
  end
  equalEdges(true,false)
 end)
 ink('03  Grass tufts',l5,function()
  local c=tag=='Night' and q or tag=='Dusk' and t or l
  for j=0,44 do
   local u=r(13,752) local v=r(67,150)
   local ht=r(4,18)
   for i=1,r(6,11) do
    local x=u+r(-6,6)
    local y=v-r(2,ht)
    line(c[r(2,4)],x,v,x-2,y)
    dot(c[5],x-2,y-1)
   end
   h(c[2],u-4,u+4,v)
  end
 end)
 ink('04  Salt pans',s6,function()
  local c=tag=='Night' and q or tag=='Dusk' and p or m
  for _,a in ipairs({{133,81},{173,82},{474,114},{538,110},{584,111}}) do
   local x,y=table.unpack(a)
   local ht=r(10,22)
   poly(c[3],{x-22,y,x+1,y-ht,x+20,y})
   poly(c[5],{x-21,y,x,y-ht,x+7,y})
   line(c[7],x-18,y-2,x,y-ht)
   h(c[6],x-20,x+7,y)
  end
  for _,x in ipairs({216,232,312,664,674}) do
   vert(q1,x,41,74);vert(q3,x-1,40,73)
   h(t4,x-3,x+2,43)
  end
  rope(q1,216,48,232,48,6)
  rope(q2,232,45,312,45,16)
  rope(q1,664,48,674,49,3)
  h(q4,581,595,104)
 end)
end
job('Coast','Salt_Marsh',768,160,0,160,tags('Day','Dusk','Night','Dawn'),reeds,2)
local seasons=tags('Spring','Summer','Autumn','Winter')
local function toneLeaves(pic,i)
 local map={}
 for j=1,8 do
  map[l[j]]=({b,l,t,q})[i+1][j]
  if i==2 then
   map[b[j]]=j>3 and r[j] or w[j]
  elseif i==3 then
   if j>=5 then map[l[j]]=n[min(8,j+1)] end
   map[b[j]]=q[j]
  end
 end
 swapcolors(pic,map)
 return pic
end
job('Coast','Calendar_Trees',160,200,80,196,seasons,function(k,tag,i)
 local tree=toneLeaves(readart('Trees',0),i)
 ink('01  Alder',l4,imprint,tree,0,0)
 ink('02  Pollen & rime',s6,function()
  local rng=prng(7427)
  for x=9,149 do
   for y=29,151 do
    if tree:getPixel(x,y-1)==0 and tree:getPixel(x,y)~=0 then
     if i==3 then
      local d=clamp(round(2+1.4*sin(x*.41)+.72*cos(y*.53)),1,4)
      vert(n6,x,y-d,y+1);vert(v7,x,y-d-1,y-d+1)
     elseif i<=2 and rng(4)==1 then
      local color=i==0 and p7 or i==1 and l5 or r6
      h(color,x-2,x+1,y-1)
      dot(i==0 and s7 or i==1 and l6 or g5,x-1,y-2)
     end
    end
   end
  end
  for j=1,256 do
   local x=rng(22,138) local y=rng(52,136)
   if tree:getPixel(x,y)~=0 then
    if i==0 then
     local color=rng(2)==1 and p6 or s7
     star(color,x,y,rng(0,1));dot(rng(2)==1 and p4 or g4,x,y)
    elseif i==1 then
     if j%5==0 then oval(r2,x,y,1,1);dot(r5,x-1,y-1) end
    elseif i==2 then h(rng(3)==1 and r4 or t6,x,x+2,y) dot(t5,x+1,y+1)
    elseif j%3==0 then h(n6,x,x+3,y);h(v7,x-1,x+2,y-1) end
   end
  end
 end)
 ink('03  Forest floor',l5,function()
  if i==3 then
   oval(n5,79,192,33,3)
   oval(n7,67,192,22,2)
   oval(n6,100,193,17,2)
   h(v7,60,76,190)
  elseif i==2 then
   local r=prng(9716)
   for j=1,67 do local u=r(35,121);local v=r(187,195);h(choose(r,{t4,g5,r4,w5}),u,u+3,v) end
  else
   useart('Verge',i==0 and 2 or 0,42,152)
  end
 end)
end,4)
-- Snow loads taken from the upper contour of each editable building.
local function icicle(id,code,ww,hh,static,ledges)
 local face=sample(code,1,static)
 job('Weather',id,ww,hh,ww//2,hh-4,tags('Dusting','Deep'),function(t,tag,i)
  local r=prng(2785)
  local depth=i==0 and 1 or 4
  ink('01  Eave cap',n7,function()
   for x=3,ww-4 do
    for y=8,hh-12 do
     local pix=face:getPixel(x,y)
     local d=clamp(round(depth*(.7+.23*cos(x*.19)+.2*sin(x*.08))),1,depth)
     if pix~=0 and face:getPixel(x,y-1)==0 and face:getPixel(x,y+2)~=0 and y>8 and (face:getPixel(x-1,y+1)~=0 or face:getPixel(x+1,y+1)~=0) then
      vert(n6,x,y-d,y)
      dot(v7,x,y-d)
      if y%3==0 and i==1 then dot(n5,x,y+1) end
     end
    end
   end
  end)
  ink('02  Ledges',q6,function()
   for j=0,ww*3 do
    local x=r(7,ww-9) local y=r(27,hh-25)
    local px=face:getPixel(x,y)
    local colr=px==j5 or px==w5 or px==m6 or px==w6 or px==t6
    if colr and face:getPixel(x,y+1)~=0 then
     for v=-3,3 do
      if face:getPixel(x+v,y)==px then
       dot(n6,x+v,y);if i==1 then dot(n7,x+v,y-1) end
      end
     end
    end
   end
   for _,q in ipairs(ledges) do
    local u,U,v=q[1],q[2],q[3]
    for X=u,U do
     if face:getPixel(X,v)~=0 then
      local a=round((1+sin(.4*X)+cos(.096*X))*.93)
      vert(q6,X,v-1,v+1)
      vert(n6,X,v-1-i*2,v)
      vert(n7,X,v-1-i*max(0,2+a),v-1)
      if i==1 and r(12)==1 then
       local d0=r(3,9)
       vert(q6,X,v+1,v+d0)
       vert(n7,X-1,v+1,v+d0-1)
      end
     end
    end
   end
   for x=10,ww-10 do
    if face:getPixel(x,hh-7)~=0 then
     local d=round(i*2+1+sin(x*.17))
     vert(n6,x,hh-5-d,hh-5)
     dot(v7,x,hh-6-d)
    end
   end
  end)
 end)
end
icicle('Snow_Keep','B10_Highwater_Keep',384,320,{1,3,4,6,7,8,10},{{16,94,141},{290,369,141},{100,280,174},{126,256,96},{97,280,193},{20,86,244},{296,359,244}})
icicle('Snow_Lodge','B07_Watermill_Farm',256,184,{2,4,5,6,11},{{31,173,90},{80,123,98},{52,72,137},{18,70,165}})
icicle('Snow_Tower','B04_Watchtower',144,224,{1,2,3,5,6,7,8,10},{{23,120,123},{26,118,138},{20,123,73}})
icicle('Snow_Mill','B08_Windmill',216,240,{1,2,3,5,7},{{65,150,75},{47,168,149},{49,163,166},{20,68,221},{156,196,221}})
icicle('Snow_Camp','B01_Camp',176,112,{1,2,4,6},{{57,72,35},{43,47,51},{85,94,79}})
icicle('Snow_Wood','B02_Palisade',112,88,{1,2,3,4},{{13,101,40},{14,99,69}})
icicle('Snow_Stone','B03_Rampart',128,112,{1,2,3,4},{{12,114,27},{12,114,42},{16,112,90}})
icicle('Snow_Bowyer','B05_Bowyer',168,128,{1,2,3,4,5,6},{{21,146,50},{20,109,66},{27,72,95}})
icicle('Snow_Forge','B06_Smithy',208,168,{2,3,4,6,7},{{12,144,82},{129,177,81},{123,187,89},{132,176,35}})
icicle('Snow_Hall','B09_Guildhall',256,240,{1,2,3,5,6,8},{{30,88,110},{165,227,110},{33,82,139},{172,217,139},{82,171,84},{89,169,141}})
icicle('Snow_Slip','B11_Shipyard',288,208,{1,2,3,5,7,8},{{15,84,64},{10,86,169},{50,275,186},{60,92,108}})
icicle('Snow_Cape','B12_Lighthouse',184,288,{1,2,3,5,7},{{68,142,48},{62,149,75},{60,149,93},{25,77,198},{59,154,242}})


job('Coast','Season_Path',128,32,64,13,tags('Spring','Summer','Autumn','Winter'),function(k,tag,i)
 ink('01  Road',t5,function()
  local frame=readart('Causeway',0)
  if i==0 then
   swapcolors(frame,{[l5]=b5,[l3]=b3,[l6]=b6,[w3]=w4})
  elseif i==2 then
   swapcolors(frame,{[l5]=w6,[l3]=w3,[l4]=t4,[l6]=g5,[l2]=w1,[t5]=w5})
  elseif i==3 then
   swapcolors(frame,{[l3]=v4,[l4]=n5,[l6]=n7,[t6]=v7,[t5]=n7,[w4]=n6,[w5]=n6,[w6]=s6,[w3]=n5,[w2]=q2,[l5]=n7,[j1]=q0,[j2]=v1})
  end
  imprint(frame,0,0)
 end)
 ink('02  Ground cover',l6,function()
  local r=prng(4873)
  for j=1,26 do
   local x=r(3,119) local y=j%2==0 and r(4,7) or r(17,20)
   if i==0 then dot(s7,x,y);dot(p6,x+1,y);dot(p5,x+1,y+1)
   elseif i==1 then h(l6,x,x+1,y);dot(g4,x+2,y-1)
   elseif i==2 then
    h(choose(r,{w6,r5,r4}),x,x+3,y);dot(g5,x+1,y-1)
    line(r4,x+4,y,x+3,y+1)
   else
    h(n7,x-2,x+4,y-1);h(v7,x-1,x+3,y);h(n6,x,x+4,y+1)
    if j%4==1 then vert(n6,x+1,21,25) end
   end
  end
 end)
end)

