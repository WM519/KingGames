-- Sky studies over the narrows. All panorama layers have a one-pixel matching
-- edge. Celestial bodies live in their own document, never on a repeating sky.
local function colors(str)
 local p={}
 for code in str:gmatch('%x%x%x%x%x%x') do p[#p+1]=hex(code) end
 return p
end
local usePal={}
local function addPalette(a)
 for _,c in ipairs(a) do usePal[#usePal+1]=c end
 return a
end
usePal={0}
skytones={
 Day=addPalette(colors('25508b 387cb1 65adc7 a3d9dd fce4aa f7cc91')),
 Dusk=addPalette(colors('393066 76518c c66d8b f6957b ffd48a f7aa79')),
 Night=addPalette(colors('101437 192352 243f6e 3e7088 5d99a5 a9b5b3')),
 Dawn=addPalette(colors('2b3466 665989 b582a1 f2ab99 ffd299 fddca1'))
}
cloudtones={
 Day=addPalette(colors('77abc5 a2c8d6 d4e3e0 f3efe0 fff6db fffbdc')),
 Dusk=addPalette(colors('553c73 884579 b15978 e37978 ffab73 ffd587')),
 Night=addPalette(colors('171d43 222850 28385c 314f76 497290 6895a4')),
 Dawn=addPalette(colors('544671 815784 a77090 d18d9a ffbb90 ffe3a3'))
}
hilltones={
 Day=addPalette(colors('516892 6183a3 759ab2 8dacb8 b5c1bb e0d0ab f9daa4')),
 Dusk=addPalette(colors('6c487d 875482 a86086 c87487 ea8a78 f8aa79 ffd082')),
 Night=addPalette(colors('192448 243458 274269 32557a 456987 618397 8fb8ba')),
 Dawn=addPalette(colors('55497b 775886 936b8f b88093 e59887 f6ba93 ffdb99'))
}
treetones={
 Day=addPalette(colors('1c3446 254959 2f5f6b 427784 59919a 77a5a6 9fc1af c2d2b0')),
 Dusk=addPalette(colors('292145 3e3058 553864 75456d 93536e aa677a d6847b e6977a')),
 Night=addPalette(colors('0d1431 131c3c 17284a 20365c 264667 2f5a79 39718a 588d99')),
 Dawn=addPalette(colors('272342 3c3055 544068 6a5173 876280 a67688 c89493 d9a89b'))
}
local function lerpRamp(ramp,y,rungs)
 local z=clamp(y*(#ramp-1),0,#ramp-1)
 local i=floor(z)+1
 if i>=#ramp then return ramp[#ramp] end
 return tint(ramp[i],ramp[i+1],round((z-floor(z))*rungs)/rungs)
end
local landscape=tags('Day','Dusk','Night','Dawn')
local function panorama(w,h)
 for y=0,h-1 do dot(get(0,y),w-1,y) end
end
local function wrapPainter(width,fn,x,...)
 with(x,0,fn,...)
 if x<185 then with(x+width,0,fn,...) end
 if x>width-185 then with(x-width,0,fn,...) end
end
job('Coast','Firmament',864,386,432,386,landscape,function(k,tag)
 local ramp=skytones[tag]
 ink('01  Horizon',v3,function()
  for y=0,385 do h(lerpRamp(ramp,y/398,19),0,863,y) end
 end)
 ink('02  Polaris',v5,function()
  local rng=prng(4317)
  if tag=='Night' or tag=='Dawn' then
   local lim=tag=='Night' and 428 or 76
   for i=1,lim do
    local x=rng(3,860) local y=rng(0,227)
    if tag=='Dawn' then y=floor(y*.4) end
    local c=choose(rng,tag=='Night' and {q5,v5,v4,q4,v4,b6,n6,g6} or {p4,v4,v4,v3})
    dot(c,x,y)
    if i%38==7 then star(n7,x,y,1) end
   end
   if tag=='Night' then
    local p=prng(2073)
    for i=1,1460 do
     local x=p(4,860)
     local y=round(229-.37*x+(p(-62,62)+p(-64,64))*.5)
     if y>0 and y<221 then dot(choose(p,{v2,q2,q3,v3,v4,q3,q3,v2}),x,y) end
    end
    for _,p in ipairs({{135,99},{581,61},{764,134},{380,47},{276,128},{64,56},{607,82},{435,150}}) do
     star(q5,p[1],p[2],2) star(v6,p[1],p[2],1) dot(g7,p[1],p[2])
    end
   end
  end
 end)
 ink('03  Aurora',b6,function()
  if tag~='Night' then return end
  -- Broken curtains of cold light, held behind the playable silhouette.
  for x=0,863 do
   local q=x/863*pi*2
   for j=0,1 do
    local y0=round(94+21*cos(q*2-1.3)+9*sin(q*4+.5)+3*sin(q*9+.5)+j*22)
    local a=.62+.16*cos(q*37)+.07*sin(q*128+.4)+.11*cos(q*17)
    local power=math.max(0,.35+.4*sin(q*2-.2)+.19*cos(q*3-.8))
    local height=round((34+20*cos(3*q-2)+3*cos(q*55))*a*1.6)
    for y=0,height do
     local strength=clamp((1-y/(height+1))^1.42*a*power*(j==1 and .44 or 1),0,1)
     local color=tint(j==1 and b4 or hex('58efc0'),v4,y/(height+1))
     if strength>.04 then dot((color&0xffffff)|(round(strength*19)*10<<24),x,y0-y) end
    end
   end
  end
  panorama(864,386)
 end)
end,2,usePal)
job('Coast','Celestial',240,240,120,120,landscape,function(k,tag)
 local night=tag=='Night'
 local day=tag=='Day'
 local radius=night and 32 or day and 28 or 42
 ink('01  Light corona',g5,function()
  brushGlow(120,120,119,118,night and q6 or day and g7 or g5,night and 142 or 191,1.6)
 end)
 ink('02  Golden orb',g6,function()
  local p=night and colors('e0fbef c4e6e7 a0d5e0 8cbace') or colors('fffef2 fff7ca ffe895 ffd579')
  for j=-radius,radius do
   local d=round(math.sqrt((radius+.23)^2-j*j))
   h(lerpRamp(p,(j+radius)/(radius*2),4),120-d,120+d,120+j)
  end
 end)
 ink('03  Lunar seas',q5,function()
  if night then
   local rng=prng(47221)
   for _,p in ipairs({{-9,-14,6,5},{-20,7,3,3},{6,17,10,6},{13,-5,7,5},{18,9,4,5},{-1,-2,5,3},{-16,-7,6,6}}) do
    local x,y,w,h=table.unpack(p)
    local c=y<0 and hex('b5dfe4') or hex('93c7d4')
    oval(c,120+x,120+y,w,h)
    for i=0,4 do oval(c,120+x+rng(-w,w),120+y+rng(-h,h),rng(1,4),rng(1,3)) end
   end
   path(n7,{93,105,99,97,107,92,116,89})
  else
   local Y=day and 105 or 135
   h(g7,99,127,Y) h(g7,108,136,Y+3)
  end
 end)
end,4,usePal)
local function cloudBank(c,x,y,width,height,seed)
 local function run(c,y,width,height,seed)
  local r=prng(seed)
  local l={}
  for i=1,16 do
   local u=r(-width,width)
   local d=(1-abs(u)/width)
   local hgt=round(height*d*r(34,105)*.01)+2
   local rad=round(hgt*1.19)+r(4,16)
   local py=y+r(-3,1)
   l[i]={u,py,hgt,rad}
  end
  for i=0,2 do
   local color=c[4-i]
   for _,p in ipairs(l) do
    local u,py,hgt,rad=table.unpack(p)
    local ht=hgt-i*2
    local hh=rad-i*3
    if ht>=1 and hh>2 then
     for j=0,ht do
      local d=round(hh*math.sqrt(1-((ht-j)/(ht+.15))^2))
      local x0=round(u+j*.45-i*3)
      h(color,x0-d,x0+d,py-ht+j-i*4)
     end
    end
   end
  end
  for i=1,38 do
   local u=r(-width-22,width+7)
   local v=y+r(-6,7)
   local w=r(4,28)
   h(v>=y+2 and c[5] or c[3],u,u+w,v)
   if i%3==1 then h(c[6],u+1,u+w-r(1,4),v+1) end
  end
 end
 wrapPainter(1280,run,x,c,y,width,height,seed)
end
job('Coast','Cloudbank',1280,256,0,0,landscape,function(k,tag)
 local c=cloudtones[tag]
 ink('01  Upper veil',q6,function()
  cloudBank(c,4,56,114,23,176)
  cloudBank(c,327,76,111,32,732)
  cloudBank(c,812,67,150,48,722)
  cloudBank(c,1068,104,101,19,575)
  panorama(1280,256)
 end)
 ink('02  Low cloud',p4,function()
  local d={c[2],c[3],c[4],c[5],c[6],c[6]}
  if tag=='Night' then d={c[1],c[2],c[2],c[3],c[4],c[5]} end
  cloudBank(d,162,151,104,26,152)
  cloudBank(d,445,125,80,17,414)
  cloudBank(d,578,155,68,17,105)
  cloudBank(d,902,158,140,29,307)
  cloudBank(d,1238,184,83,17,844)
  panorama(1280,256)
 end)
 ink('03  Wind strokes',s7,function()
  local r=prng(597)
  for i=1,83 do
   local x,y=r(8,1214),r(105,224)
   if i%3==0 or y>174 then
    local c0=tag=='Night' and c[4] or c[5]
    h(c0,x,x+r(3,42),y)
    if i%3==1 then h(c0,x-4,x+4,y+2) end
   end
  end
 end)
end,2,usePal)
local function skyline(points,rough,seed)
 local f={} local r=prng(seed)
 local function branch(x,y,X,Y,s)
  if X-x<2 then f[x]=round(y) f[X]=round(Y) return end
  local m=(x+X)//2 local t=(m-x)/(X-x)
  local p=y+(Y-y)*t+s*(2*r()-1)
  branch(x,y,m,p,s*.58) branch(m,p,X,Y,s*.58)
 end
 for i=1,#points-3,2 do
  local x,y,u,v=points[i],points[i+1],points[i+2],points[i+3]
  branch(x,y,u,v,rough*((u-x)/80)^.67)
 end
 return f
end
local far=skyline({0,106,76,72,156,114,264,137,309,94,356,108,455,48,519,90,603,96,681,151,781,105,842,120,916,67,958,88,1026,46,1128,118,1242,85,1357,41,1423,80,1485,89,1535,106},12,723)
local near=skyline({0,168,119,144,190,171,276,203,370,160,493,126,602,147,687,201,794,149,857,159,893,114,970,135,1094,175,1195,156,1244,182,1366,118,1473,153,1535,168},9,418)
job('Coast','Pinnacles',1536,288,0,288,landscape,function(k,tag)
 local c=hilltones[tag]
 ink('01  Distant rock',v4,function()
  for x=0,1535 do
   for y=far[x],287 do dot(lerpRamp({c[2],c[4],c[6]},(y-42)/172,9),x,y) end
  end
  panorama(1536,288)
 end)
 ink('02  Sunlit facets',m6,function()
  local r=prng(56218)
  for x=6,1527 do
   if far[x]>far[x+2] then
    local hgt=clamp(round((far[x]-far[x+2])*5+10*math.sin(x*.076)),2,21)
    for j=0,hgt+3 do
     local u=x-round(j*.43)
     local v=far[x]+j
     if u>0 and v>=far[u] then
      local q=lerpRamp({c[4],c[5],c[6]},(v-65)/129,6)
      dot(q,u,v)
     end
    end
   end
  end
  for i=0,219 do
   local u=r(4,1527)
   local hgt=far[u]
   local dr=r(3,13)
   local hh=r(7,31)
   for j=0,hh do
    local x=u+round(dr*(j/hh)^1.05)
    if x<1533 and hgt+j>far[x] and far[u]<134 then
     h(lerpRamp({c[1],c[3],c[5]},(hgt+j-63)/124,6),x,max(x,x+3-j//6),hgt+j)
    end
   end
  end
  for _,pos in ipairs({{443,477},{1005,1048},{1335,1371}}) do
   for x=pos[1],pos[2] do
    local y=far[x]
    if y<57 then
     local bright=tag=='Night' and c[5] or c[7]
     vert(bright,x,y,y+r(1,6)+round(1.9*sin(x*1.05)))
    end
   end
  end
 end)
 ink('03  Second ridge',p3,function()
  local r=prng(927)
  for x=0,1535 do
   for y=near[x],287 do dot(lerpRamp({c[1],c[3],c[5]},(y-109)/131,10),x,y) end
   if x%3==1 then
    local y=near[x] local ht=r(2,7)
    local c0=lerpRamp({c[1],c[3],c[5]},(y-109)/131,10)
    poly(c0,{x-2,y+1,x,y-ht,x+2,y+1})
   end
  end
  panorama(1536,288)
 end)
end,2,usePal)


-- Broken bough silhouettes on a cyclic ridgeline
local function pine(c,x,y,ht,hw,r,lit,shade)
 local a=r
 local b0=c[shade]
 local b1=c[shade+1]
 local b2=c[shade+2] or b1
 local trunk=max(0,round(hw/11))
 rect(b0,x-trunk,y-ht+1,x+trunk,y)
 if trunk>0 then vert(b1,x-trunk,y-ht+4,y) end
 local n=clamp(floor(ht*.158),4,20)
 for i=1,n do
  local p=i/n
  local v=y-ht+round(ht*.80*p)
  local h1=max(1,round(ht/n))
  local w1=round(hw*p^.87)
  local le=max(1,round(w1*(.66+.53*r())))
  local ri=max(1,round(w1*(.72+.44*r())))
  local t=a(-1,1)
  poly(b0,{x+t,v-h1*1.9,x+ri*.56,v-h1*.43,x+ri,v+h1*.21,x+ri*.55,v+.11*h1,x+ri*.78,v+h1*.64,x+ri*.34,v+.4*h1,x+ri*.31,v+.78*h1,x-1,v+.35*h1,x-le*.62,v+.64*h1,x-le*.46,v+.10*h1,x-le,v+.36*h1,x-le*.59,v-.19*h1})
  if lit and w1>2 and a(4)~=1 then
   line(b1,x-le,v+round(h1*.39),x-le*.33,v-h1*.58)
   line(b1,x-le*.68,v+h1*.36,x-le*.36,v-.15*h1)
   if a(3)~=1 then
    h(b2,x-le+1,x-le+1+floor(le*.21),v+round(h1*.25))
    if i>4 and a(2)==1 then h(b1,x+1,x+floor(ri*.56),v+h1*.55) end
   end
  end
 end
 vert(b0,x,y-ht-3,y-ht+6)
 if ht>30 and lit then vert(b1,x-1,y-ht,y-ht+5) end
end
local function littlecity(x,y,tag,c,seed)
 local rng=prng(seed)
 for n=0,6 do
  local u=x+n*11
  local w=rng(4,9)
  local r=y-rng(16,35)
  if n==2 or n==5 then w=6 r=r-18 end
  rect(c[4],u-w,r,u+w,y+4)
  rect(c[3],u+1,r,u+w,y+5)
  h(c[5],u-w,u+w,r+2)
  local spire=n==2 or n==5
  local ht=spire and 17 or 8
  poly(c[3],{u-w-3,r,u-2,r-ht,u+2,r-ht,u+w+3,r})
  line(c[6],u-w-2,r,u-1,r-ht)
  if spire then vert(c[3],u,r-ht-5,r-ht) dot(c[7],u,r-ht-5) end
  for j=r+6,y-5,7 do
   for k=u-w+2,u+w-1,4 do
    local colr=tag=='Night' and choose(rng,{t5,t4,t6,c[5],c[4]}) or c[6]
    vert(colr,k,j,j+2)
   end
  end
 end
end
local function makeFirs(tag)
 local c=treetones[tag]
 local W=1280
 local f=skyline({0,100,105,67,172,93,319,142,397,101,525,88,708,142,818,117,896,74,994,87,1121,125,1279,100},7.5,2401)
 local s=skyline({0,121,60,147,136,155,261,124,355,182,480,153,608,166,700,171,822,131,927,146,1033,161,1177,81,1279,121},7.9,970)
 local rng=prng(314159)
 ink('01  Still meadows',l3,function()
  for x=0,W-1 do
   for y=f[x],231 do dot(lerpRamp({c[4],c[6],c[7]},(y-68)/102,12),x,y) end
   if x%3==1 then
    local ht=rng(9,24)
    local tone=clamp(4+floor((f[x]-68)/31),4,6)
    pine(c,x,f[x]+2,ht,max(2,round(ht*.18)),rng,false,tone)
   end
  end
  panorama(W,232)
 end)
 ink('02  River hamlets',w5,function()
  littlecity(177,143,tag,c,553)
  littlecity(494,162,tag,c,1821)
  littlecity(743,160,tag,c,1910)
  littlecity(1014,156,tag,c,426)
 end)
 ink('03  Pines',b3,function()
  for x=0,W-1 do
   local y0=s[x]
   vert(c[3],x,y0,231)
   for y=y0,231 do dot(lerpRamp({c[3],c[5],c[7]},(y-128)/92,14),x,y) end
   if x%6==0 then
    local ht=rng(11,33)
    pine(c,x,y0+5,ht,max(2,round(ht*.21)),rng,true,rng(3,4))
   end
  end
  for i=1,106 do
   local x=rng(9,1270)
   local y=s[x]+rng(-2,7)
   local ht=rng(13,40)
   pine(c,x,y+3,ht,round(ht*.19),rng,true,3)
  end
  panorama(W,232)
 end)
 ink('04  Mist',b6,function()
  local r=prng(2117)
  for j=0,34 do
   local x=r(7,1120)
   local v=r(119,191)
   local colr=tag=='Night' and b6 or tag=='Day' and n7 or r7
   local w=r(13,72)
   for a=0,3 do
    local u=x+r(-4,12)
    local y=v+r(-2,3)
    local len=w+r(-10,18)
    for i=1,len do
     local t=math.floor(34*math.sin(pi*i/len))
     if t>0 then dot((colr&0xffffff)|(t<<24),u+i,y) end
    end
   end
  end
 end)
end
job('Coast','Firwood',1280,232,0,232,landscape,function(k,t) makeFirs(t) end,2,usePal)
local function coppice(c,x,y,wid,hgt,r,base)
 local a=c[base] local b=c[base+1] local d=c[base+2]
 oval(a,x,y,wid,hgt)
 for i=0,round(wid*hgt/8) do
  local u=r(-wid+1,wid-1)
  local v=round(hgt*math.sqrt(1-(u/wid)^2))
  local v0=r(-v,v)
  local w=r(2,6)
  local z=v0<0 and b or a
  oval(z,x+u,y+v0,w,w//2)
  if v0<-1 then
   h(d,x+u-w+1,x+u+1,y+v0-2)
   dot(d,x+u-1,y+v0-3)
   if i%4==0 then h(c[base+3],x+u-1,x+u+2,y+v0-2) end
  end
 end
end
job('Coast','Orchard',1024,176,0,176,landscape,function(k,tag)
 local c=treetones[tag]
 local a=skyline({0,141,91,123,174,143,261,138,376,154,431,119,532,135,601,139,752,145,853,112,975,135,1023,141},6,3117)
 local r=prng(4123)
 ink('01  Ridge',q4,function()
  for i=0,1023 do
   vert(c[3],i,a[i],175)
   if i%8==4 then
    local ht=r(13,27)
    pine(c,i,a[i]+4,ht,ht//6,r,false,3)
   end
  end
  for i=1,27 do
   local x=r(25,997)
   local tall=clamp(round((157-a[x])*1.8),16,71)
   pine(c,x,a[x]+5,tall,round(tall*.22),r,true,2)
  end
  panorama(1024,176)
 end)
 ink('02  Fir clusters',l3,function()
  for _,v in ipairs({{41,99},{64,78},{182,92},{201,51},{218,80},{421,91},{448,104},{459,72},{569,66},{583,81},{609,43},{800,87},{822,63},{831,101},{851,93},{880,63},{939,69},{985,95}}) do
   pine(c,v[1],157,v[2],round(v[2]*.19),r,true,2)
  end
  for x=0,1023 do
   local v=round(148+3*cos(2*x*pi/128)+4*sin(2*x*pi/512))
   for j=v,175 do dot(lerpRamp({c[2],c[3],c[5]},(j-v)/25,8),x,j) end
  end
  panorama(1024,176)
 end)
 ink('03  Hedgerow',l4,function()
  for j=0,83 do
   local x=r(14,1010)
   local y=r(136,152)
   if x%500<253 then coppice(c,x,y,r(6,13),r(4,8),r,2) end
  end
  for j=0,255 do
   local x=r(4,1019)
   local y=r(150,158)
   h(c[r(3,4)],x,x+r(1,4),y)
   if j%8==1 then dot(c[6],x,y-2) end
  end
  panorama(1024,176)
 end)
end,2,usePal)
local function alder(x,y,seed,right)
 local r=prng(seed)
 local c={n0,n1,b0,l1,l2,l3,l4,l5,l6}
 local dir=right and 1 or -1
 local function edge(z,tab,w)
  for i=1,#tab,2 do tab[i],tab[i+1]=x+dir*tab[i],y+tab[i+1] end
  chain(z,tab,w)
 end
 edge(w0,{0,-1,4,-22,-6,-68,-5,-86,12,-122},14)
 edge(j3,{2,0,6,-22,-3,-66,-2,-86,15,-120},6)
 edge(j4,{4,-10,8,-21,1,-62},2)
 edge(w0,{-4,-60,-23,-89,-26,-111,-33,-120},6)
 edge(j3,{-2,-60,-20,-90,-23,-112},2)
 edge(w0,{1,-29,19,-56,26,-84},8)
 edge(w0,{24,-68,43,-77,53,-82},4)
 edge(j3,{6,-28,21,-56,27,-79},3)
 edge(w0,{-2,-31,-18,-43,-44,-42},4)
 edge(w0,{-9,-83,-28,-99,-51,-104},5)
 edge(j2,{-7,-86,-26,-96,-42,-100},2)
 edge(w0,{2,-18,-12,-6,-27,0},5)
 edge(j3,{-1,-10,-17,-1},3)
 for _,v in ipairs({{-20,-57,21,14},{-42,-53,13,12},{-20,-86,29,21},{21,-88,27,22},{35,-81,20,13},{41,-99,18,13},{-47,-102,13,12},{-27,-113,26,17},{23,-116,24,19},{7,-130,28,19},{-17,-122,22,17},{-3,-99,21,16}}) do
  coppice(c,x+dir*v[1],y+v[2],v[3],v[4],r,clamp(4+floor((-v[2]-100)/30),2,5))
 end
 for j=1,16 do
  local px=x+r(-45,40)
  local py=y-r(76,90)
  if get(px,py)~=0 then ivy(px,py,r(6,28),r(739),-1) end
 end
end
job('Coast','Trees',160,200,80,196,tags('Alder','Pine','TwinPine','Rowan','Snag','Willow'),function(k,tag)
 local r=prng(13454+#tag)
 local c={e0,l1,l2,l3,l4,l5,l6,l7}
 ink('01  Roots and trunk',w3,function()
  if tag=='Alder' or tag=='Willow' or tag=='Rowan' then
   alder(80,193,381+tag:len()*218,tag~='Willow')
  elseif tag=='Snag' then
   poly(j0,{47,193,68,185,76,164,71,124,73,109,62,104,45,83,21,71,45,75,58,84,48,57,49,37,54,62,68,89,76,93,81,61,79,48,84,38,87,50,105,20,97,49,116,38,89,67,85,99,111,84,119,61,120,80,137,75,111,98,86,118,89,168,102,186,126,193,96,192,80,186,72,193})
   chain(w2,{60,190,76,176,76,140,74,120,80,78,85,53},5)
   path(w4,{63,186,73,179,78,159,74,122,75,108,78,98,84,66,84,55})
   path(w3,{74,102,55,85,49,81,38,75})
   path(w3,{85,110,115,89,122,82})
   path(w3,{106,190,91,181,85,154,82,127})
   for j=0,20 do
    local x,y=r(68,96),r(50,169)
    if get(x,y)==j0 then vert(j2,x,y,y+4) end
   end
   ivy(117,84,29,715,-1) ivy(62,90,11,331,0)
  else
   pine(c,80,194,tag=='Pine' and 179 or 159,tag=='Pine' and 42 or 38,r,true,2)
   if tag=='TwinPine' then pine(c,119,194,104,25,r,true,3) end
  end
 end)
 ink('02  Branch lights',l5,function()
  if tag=='Alder' or tag=='Willow' or tag=='Rowan' then
   local a=tag=='Rowan' and {l2,l3,t3,t4,t5,t6,t7} or c
   for i=1,44 do
    local x=r(41,118)
    local y=r(53,122)
    coppice(a,x,y,r(6,16),r(4,11),r,y<86 and 4 or 3)
    if tag=='Rowan' and i%2==1 then
     dots(r5,{x,y+4,x+2,y+4,x+1,y+6})
     dot(r7,x+3,y+4)
    end
   end
   if tag=='Willow' then
    for x=39,128,4 do ivy(x,r(86,111),r(22,52),x*83,r(-1,0)) end
   end
  else
   if tag~='Snag' then
    local function branchTips(x,base,H,w)
     local top=base-H
     for i=2,17 do
      local y=top+round(H*i*.045)
      local span=round(w*(i/20)^.94)
      local depth=clamp(floor(span*.27),2,7)
      if i%3==1 then vert(j2,x,y,y+2) end
      for _,q in ipairs({-1,1}) do
       local u=x+q*round(span*r(48,85)/100)
       local Y=y+r(-3,3)
       local sc=q<0 and 1 or 0
       local e=1
       if q==1 and i%3~=0 then e=-1 end
       poly(c[3+sc],{x+q,Y-depth-2,x+q*2,Y-depth-4,u-q,Y+1,u+q*4,Y+3,u-4*q,Y+2,x+q,Y})
       h(c[3+sc],min(u,u-q*3),max(u,u-q*3),Y+3)
       line(c[4+sc],u-q*round(span*.35),Y-depth,u,Y+1)
       if q<0 then
        h(c[5],u-2,u+2,Y+2)
        line(c[4],u+3,Y-2,u-1,Y)
        if i%3==1 then dot(c[6],u-1,Y+1) end
       elseif i%3==1 then line(c[4],u-4,Y-1,u+2,Y+1) end
      end
     end
     vert(j1,x,top+round(H*.85),base-5)
     vert(w3,x-1,top+round(H*.85),base-6)
     line(j2,x,base-9,x-4,base)
     line(w2,x+1,base-6,x+5,base)
    end
    branchTips(80,194,tag=='Pine' and 179 or 159,tag=='Pine' and 42 or 38)
    if tag=='TwinPine' then branchTips(119,194,104,25) end
   end
  end
 end)
 ink('03  Windfall',l4,function()
  foliage(63,184,16,6,202,-1) foliage(91,184,11,6,281,-1)
  grass(74,195,16,9,477) rock(60,195,5) grass(99,195,11,11,984)
 end)
end,3)

