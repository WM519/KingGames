dofile('Workshop/dawn/brush_people.lua')
dofile('Workshop/dawn/brush_mounts.lua')
local H=Human
local iron,skin,linen,cedar=H.iron,H.warm,H.linen,H.cedar
local function runner(t,d,far,ox,oy,plate)
 local q=t+(far and 4 or 0)
 local ankle=cycle(q,9,5,0,-5,-10,-12,-7,4)
 local rise=cycle(q,1,0,0,0,1,6,9,7)
 local u,v=ox+(far and 2 or -1),oy-16+d
 local ex=ox+cycle(q,6,5,4,1,-3,-4,3,8)
 local ey=oy-10+cycle(q,-1,0,1,1,0,-2,-3,-2)
 local x,y=ox+ankle,oy-rise
 local c=n
 local t0=far and 2 or 4
 H.capsule(u,v,ex,ey,3,n0)
 H.capsule(ex,ey,x,y-4,2,n0)
 H.capsule(u,v,ex,ey,2,c[t0])
 H.capsule(ex,ey,x,y-4,1,c[t0])
 line(c[t0+2],u-1,v,ex-1,ey)
 if not far then line(c[t0+1],ex-1,ey+1,x-1,y-4) end
 H.boot(x,y,far,plate,rise)
end
local function smalltool(u,v,q,axe)
 local sx=sin(q) local sy=-cos(q)
 local function pt(x,y) return round(u+x*sx-y*sy),round(v+x*sy+y*sx) end
 local function edge(c,x,y,X,Y,wt)
  local a,b=pt(x,y) local x1,y1=pt(X,Y)
  lineband(c,a,b,x1,y1,wt or 1)
 end
 local function face(c,p)
  for i=1,#p,2 do p[i],p[i+1]=pt(p[i],p[i+1]) end
  poly(c,p)
 end
 edge(w0,-6,0,11,0,3) edge(w5,-6,0,11,0)
 if axe then
  face(n1,{7,-3,11,-3,12,2,14,5,7,6,6,4,8,2})
  face(n4,{8,-2,10,-2,11,3,13,5,8,5,8,3})
  edge(n7,8,5,13,5)
 else
  edge(n0,9,-5,9,5,6) edge(n4,9,-4,9,4,4) edge(n6,11,-4,11,3)
  edge(n2,8,3,10,3)
 end
 edge(g4,8,0,11,0)
end
local function villager(k,tag)
 local dash=tag=='Flee'
 local walk=tag=='Walk'
 local pick=tag=='Take'
 local lose=tag=='Drop'
 local dip=pick and cycle(k,0,2,5,8,8,5,2,0) or 0
 local drift=(dash and cycle(k,0,-1,-2,-1,0,-1,-2,-1)) or (walk and cycle(k,0,-1,-2,-1,0,-1,-2,-1)) or cycle(k,0,0,-1,-1,-1,0,0,0)
 if lose then drift=cycle(k,0,-2,-3,-2,-1,0,1,0) end
 local s=walk and cycle(k,-4,-2,0,2,4,2,0,-2) or dash and cycle(k,-7,-5,0,4,7,5,0,-4) or 0
 local dx=(dash and 3 or pick and dip//2 or lose and cycle(k,-1,-2,-3,-2,-1,0,0,0) or 0)
 local d={t=k,walk=walk,dy=drift+round(dip*.57),trousers=iron,blink=k==5,heavy=false}
 local actX=pick and cycle(k,45,45,45,46,46,45,44,43) or lose and cycle(k,43,44,43,40,39,36,35,33) or 42
 local actY=pick and cycle(k,51,51,51,51,51,42,39,36) or lose and cycle(k,36,32,30,29,31,34,38,40) or 40
 ink('01  Footwork',n5,function()
  if dash then runner(k,drift,true,32,59,false) runner(k,drift,false,32,59,false)
  else H.steps(d,true) H.steps(d,false) end
 end)
 ink('02  Far sleeve',w4,function()
  shift(dx,d.dy)
  H.arm(35,31,37-s//2,37,38-s,40-abs(s)//2,cedar,skin)
 end)
 ink('03  Vest and satchel',w5,function()
  shift(dx,d.dy)
  H.torso(linen,d)
  poly(w1,{29,29,34,29,31,36,32,42,28,46,23,44,26,37,24,31})
  poly(w4,{29,29,33,29,29,36,31,42,28,44,24,44,28,36,26,31})
  line(w6,28,31,31,29)
  H.belt(33)
  H.pouch(23,39)
 end)
 ink('04  Face and kerchief',b4,function()
  shift(dx+(dash and 2 or 0)+dip//3,drift+dip)
  H.profile(d,skin,cedar,true)
  poly(w1,{25,23,24,18,27,18,27,16,30,17,33,14,34,17,39,18,38,21,35,20,32,23,31,21,28,23,27,25})
  path(w4,{25,21,29,18,32,18,34,17})
  h(w5,28,30,19)
  H.scarf(H.ocean,d,dash)
 end)
 ink('05  Picked up hammer',q4,function()
  if pick then smalltool(actX,actY,cycle(k,1.86,1.86,1.86,1.86,1.86,1.04,.57,.3))
  elseif lose then
   smalltool(cycle(k,43,44,46,48,49,49,49,49),cycle(k,36,32,31,33,36,41,46,51),cycle(k,.3,.5,1,1.36,1.8,2.15,2,1.86))
  end
 end)
 ink('06  Near sleeve',s6,function()
  local x,y=30+s+dx,41-abs(s)//2+drift+dip//2
  if dash then x,y=31+s*2,36+s//2 end
  if pick and k>=2 or lose then x,y=actX,actY end
  local elbow=26+dx+(s//2)+(pick and 7 or lose and 4 or 0)
  H.arm(27+dx,32+d.dy,elbow,37+d.dy,x,y,linen,skin)
  if pick and k>=4 and k<7 then star(g6,47,actY-5,1) end
 end)
end
job('Units','Settler',64,64,32,60,tags({'Idle',8,150},{'Walk',8,110},{'Take',8,115},{'Drop',8,90},{'Flee',8,80}),villager,8)
local function recolorHit(k)
 if k>1 then return end
 local pal=k==0 and {p1,p2,r3,r4,r5,r6,a7,g7} or {n0,v1,p2,p3,p4,p5,s6,s7}
 for px in img:pixels() do
  local c=px()
  if c~=0 then
   local lum=(c&255)*.35+((c>>8)&255)*.51+((c>>16)&255)*.14
   px(pal[clamp(floor(lum/33)+1,1,8)])
  end
 end
end
local function kat(k,tag)
 local id='05_Knight'
 local hurt=tag=='Hurt'
 local guard=tag=='Counter'
 local d=hurt and cycle(k,-2,-4,-4,-3,-2,-1,0,0) or cycle(k,0,-1,-2,0,4,6,4,1)
 local y=hurt and cycle(k,0,0,1,1,0,0,0,0) or cycle(k,0,1,0,-1,1,2,1,0)
 local a=guard and cycle(k,.23,.08,.27,.72,1.27,1.39,1,.56) or cycle(k,.35,.08,-.44,-.12,.77,1.62,2.04,1.21)
 local armx=16+cycle(k,44,42,39,41,45,48,45,43)+d
 local army=8+cycle(k,37,33,29,25,25,34,40,37)+y
 if hurt then a=.44+d*.05 armx=60+d army=45+y end
 if guard then army=46+y-round(4*sin(phase(k))) end
 ink('01  Legs',n4,function()
  local f={t=k,plate=true,heavy=true,dy=y,walk=false}
  move(16,8)
  H.steps(f,true);H.steps(f,false)
 end)
 ink('02  Cape',r4,function()
  oldpart(id,k+1,2,d,y)
  rect(Z,51+d,34+y,84+d,52+y)
  if hurt then recolorHit(k) end
 end)
 ink('03  Sword arm and blade',q5,function()
  H.arm(51+d,39+y,round((51+d+armx)*.5),round((39+y+army)*.5)+3,armx,army,iron,iron)
  H.sword(armx,army,k,a)
  H.hand(armx,army,iron,true)
 end)
 ink('04  Surcoat',q4,function()
  oldpart(id,k+1,4,d,y)
  if hurt then recolorHit(k) end
 end)
 ink('05  Parade helm',n6,function()
  oldpart(id,k+1,5,d+round(d*.25),y)
  if hurt then recolorHit(k) end
 end)
 ink('06  Shield',g5,function()
  local u=guard and cycle(k,8,12,15,10,5,-2,-3,3) or cycle(k,0,2,4,0,-3,-6,-3,0)
  if hurt then u=cycle(k,9,11,8,5,3,1,0,0) end
  H.heater(41+d+u,47+y-max(0,u//3))
  if hurt then recolorHit(k) end
 end)
 ink('07  Arc and contact',g6,function()
  if hurt then
   if k<=3 then star(g7,57,45-k,4-k) end
  elseif k==4 or k==5 then
   if guard then
    path(n6,{79,35,88,37,91,40,87,41})
    h(g7,81,89,40)
   else
    local pt={}
    for j=0,13 do
     local t0=(k==4 and -.2 or .8)+j*.055
     pt[#pt+1]=armx+round(26*sin(t0))
     pt[#pt+1]=army-round(26*cos(t0))
    end
    path(s7,pt)
    line(g7,pt[23],pt[24],pt[27],pt[28])
   end
  end
 end)
end
job('Units','Knight_Arms',112,80,56,76,tags({'Slash',8,{110,115,115,90,65,70,110,155}},{'Counter',8,{105,90,140,80,75,85,115,145}},{'Hurt',8,75}),function(k,tag)
 local save=ink
 -- Original wearer is 96×72. Keep an eight-pixel margin for a fully extended sword.
 ink=function(n,c,p)
  save(n,c,function()
   local raw=raster(112,80,p)
   imprint(raw,8,8)
  end)
 end
 kat(k,tag)
 ink=save
end,8)

local function flee(id,shade,k,tag)
 local hurt=tag=='Hurt'
 local ox=id=='03_Archer' and 36 or 72
 local hh=id=='03_Archer' and 64 or 88
 local y=hurt and cycle(k,0,1,2,1,1,0,0,0) or cycle(k,0,-1,-2,-1,0,-1,-2,-1)
 local x=hurt and cycle(k,-1,-3,-4,-3,-1,0,0,0) or 1
 local frame=hurt and k+1 or k+9
 ink('01  Stride',q3,function()
  if hurt then oldpart(id,frame,1);recolorHit(k)
  else runner(k,y,true,ox,hh-5,id~='03_Archer') runner(k,y,false,ox,hh-5,id~='03_Archer') end
 end)
 local source=olddoc(id)
 for i=2,#source.layers do
  ink(source.layers[i].name,shade,function()
   local v=i==4 and x+floor(x*.3) or x
   oldpart(id,frame,i,v,hurt and y or 0)
   if hurt then recolorHit(k) end
  end)
 end
 ink('07  Deflection',g5,function()
  if hurt and k<4 then
   star(k<2 and g7 or r5,ox+14,hh-31-k*2,max(0,3-k))
   dot(g5,ox+13+k,hh-38)
  end
 end)
end
for _,role in ipairs({{'03_Archer','Archer_Fallback',72,64,l5},{'06_Pikeman','Pike_Fallback',144,88,b4}}) do
 job('Units',role[2],role[3],role[4],role[3]//2,role[4]-4,tags({'Hurt',8,75},{'Retreat',8,82}),function(k,tag) flee(role[1],role[5],k,tag) end,8)
end

local function caravan(k,tag)
 local src='11_Caravan'
 for i=1,9 do
  if i~=6 then
   local old=olddoc(src)
   ink(old.layers[i].name,n4,oldpart,src,(i==9 and tag~='Unladen' and 17 or 1)+k,i)
  else
   ink('06  Pack',w4,function()
    if tag=='Trade' and k<4 then oldpart(src,k+1,i) else
     poly(p0,{29,30,47,29,52,32,49,42,38,45,28,41})
     poly(p3,{30,31,48,30,51,32,48,41,39,44,29,40})
     path(g5,{30,39,39,43,48,40})
     line(w1,37,31,36,41) h(g3,35,37,37)
    end
   end)
  end
 end
 ink('10  Handed over crate',g4,function()
  if tag=='Trade' then
   local u=cycle(k,29,31,35,40,47,56,64,68)
   local v=cycle(k,24,22,20,19,23,31,43,59)
   crate(u,v,14)
   if k==7 then star(g7,67,47,2) end
  end
 end)
end
job('Units','Merchant_Delivery',128,64,64,60,tags({'Trade',8,145},{'Unladen',8,160}),caravan,8)


-- The mounted pair: an in-place half turn is redrawn frontally at the two key poses.
local E=Equine
local function mountedRest(who)
 local elk=who==queenID
 local c=elk and E.light or E.dark
 local cloth=elk and E.sea or E.claret
 return function(k,tag)
  local dip=tag=='Spent' and cycle(k,4,6,8,9,10,10,8,6) or tag=='Graze' and cycle(k,12,20,27,33,35,34,35,33,31,25,19,13) or tag=='Stop' and cycle(k,2,0,-1,-2,-1,0,1,0) or 0
  local turn=tag=='Turn'
  local middle=turn and k>=2 and k<=5
  local mir=turn and k>=4
  local old=tag=='Stop' and cycle(k,20,21,22,23,13,14,15,1) or turn and cycle(k,1,11,12,1,1,13,11,1) or (k%8+1)
  local idx=turn and (mir and 7-k or k) or 0
  local skew=idx==2 and 9 or 3
  local riderOffset=tag=='Stop' and cycle(k,3,1,-1,-3,-2,-1,0,0) or tag=='Spent' and cycle(k,1,2,2,2,2,1,1,1) or 0
  local faceX=56+skew
  local function layerpart(str,hue,fn)
   ink(str,hue,function()
    fn()
    if mir then img:flip(FlipType.HORIZONTAL) end
   end)
  end
  layerpart('01  Far legs and tail',q3,function()
   if not middle then
    oldpart(who,old,{1,2})
    return
   end
   local x=46-skew
   if not elk then
    poly(n0,{x,49,x-4,59,x-12,65,x-20,65,x-13,69,x-10,68,x-15,72,x-6,69,x+3,59,x+7,48})
    path(n3,{x+1,52,x-2,61,x-9,66,x-15,66})
   else
    poly(s4,{x,46,x-7,42,x-5,48,x+1,53,x+4,50})
    line(s7,x-7,42,x-1,46)
   end
   for j=0,1 do
    local hx=49-skew+j*13
    local kx=hx-4
    local foot=hx+(j==0 and -3 or 2)
    local fy=80+2*j
    H.capsule(hx,51,kx,67,3,c[1]);H.capsule(hx,53,kx,65,2,c[2])
    H.capsule(kx,66,foot,fy-2,1,c[1]);line(c[3],kx,67,foot,fy-1)
    rect(n0,foot-1,fy-2,foot+2,fy)
    h(n4,foot-1,foot+1,fy-1)
   end
  end)
  layerpart('02  Barrel and forelegs',n4,function()
   if not middle then
    oldpart(who,old,3)
    if tag=='Stop' or turn then oldpart(who,old,4) else
     E.flank(c,elk)
     local x=86+min(8,round(dip*.25));local y=32+dip
     local a=round((x-69)*.55)+69
     poly(c[1],{60,48,65,41,71,37,78,36,x-1,y-6,x+3,y,x-1,y+6,x-8,y+4,a,52,73,61,64,60})
     poly(c[3],{63,48,66,41,72,38,78,37,x-1,y-5,x+1,y,x-2,y+5,x-7,y+3,a-2,50,73,60,65,59})
     poly(c[4],{64,47,70,39,76,38,x-2,y-4,x-5,y+1,77,49,70,54,65,54})
     poly(c[5],{64,48,69,41,76,39,80,39,x-4,y-5,77,45,71,44,68,52})
     path(c[6],{64,48,68,42,73,40,78,39,x-3,y-5})
     path(c[5],{65,56,69,58,73,54})
     if not elk then
      poly(n1,{58,42,62,36,67,34,74,34,80,35,x,y-5,x-4,y-4,76,38,70,38,67,41,64,39})
      path(n4,{61,39,66,35,75,35,80,36,x-2,y-4})
      h(w5,68,73,35)
     end
    end
    return
   end
   local x=55-skew//2
   oval(c[1],x,51,14+skew,13)
   oval(c[3],x,50,13+skew,11)
   oval(c[4],x-5,48,8+skew,8)
   h(c[6],x-skew-7,x-skew-1,41)
   if elk then dots(s7,{x-8,45,x-6,48,x-11,47,x-10,50}) end
   local cx=faceX-3
   for _,d in ipairs({1,-1}) do
    local hx=cx+d*6
    local bend=d==-1 and idx==2
    local X=hx+1+2*d local Y=bend and 75 or 83
    local jx=X+1+(bend and 4 or 0)
    H.capsule(hx,52,jx,67,3,c[1])
    H.capsule(hx,53,jx,67,2,c[3])
    H.capsule(jx,66,X,Y-1,1,c[1])
    line(c[5],jx,66,X,Y-3)
    line(c[4],hx-1,55,jx-1,65)
    rect(n0,X-2,Y-2,X+2,Y);h(n4,X-1,X+1,Y-2)
   end
   oval(c[1],cx,52,11,13) oval(c[4],cx,51,10,12)
   oval(c[5],cx-4,49,4,9) oval(c[3],cx+4,55,5,7)
  end)
  layerpart('03  Tack',w4,function()
   if middle then
    poly(cloth[1],{39,41,62,40,66,51,58,58,43,54})
    poly(cloth[3],{40,42,61,41,64,51,59,56,44,53})
    path(g4,{43,53,55,56,64,52})
   elseif turn or tag=='Stop' then
    oldpart(who,old,6)
   else
    E.saddle(cloth,elk)
    path(w0,{63,43,66,46,73,50,76,50})
    path(g3,{65,44,70,47,75,49})
    dots(g6,{66,44,69,46,73,48})
    loz(w1,74,50,2,3) loz(g4,74,50,1,2) dot(g7,74,49)
   end
  end)
  layerpart('04  Mantle',cloth[4],function()
   if middle then
    local dx=idx==2 and 16 or 24
    poly(cloth[1],{56,25,44,28,28,37,dx,51,dx+9,49,dx+7,54,41,50,50,42,58,45})
    poly(cloth[4],{55,27,45,29,30,37,dx+3,49,dx+12,47,dx+10,52,42,48,47,42})
    path(cloth[6],{48,28,34,38,dx+5,46})
    line(g5,dx+10,52,41,48)
   else oldpart(who,old,7,riderOffset,0) end
  end)
  layerpart('05  Rider',cloth[5],function()
   if middle then
    local x=54
    oldpart(who,1,8,1,0)
    poly(cloth[1],{45,29,53,26,61,29,60,40,49,40,43,37})
    poly(cloth[4],{45,30,54,27,60,29,58,37,50,38,45,36})
    line(g5,53,27,53,38)
    oval(s6,49,28,5,3) path(s7,{45,28,49,26,54,27})
    loz(g4,54,29,2,2) dot(g7,54,28)
    H.arm(46,31,44,38,54,38,cloth,skin)
    H.capsule(48,43,44,51,3,n0);H.capsule(48,42,44,51,2,n3)
    H.boot(44,55,false,true)
   else oldpart(who,old,8,riderOffset//2,0) end
  end)
  layerpart('06  Face',a5,function()
   if middle then
    local x=54
    oval(w0,x,22,6,6);oval(a5,x,21,5,5)
    rect(a6,x-3,19,x+3,24)
    for _,j in ipairs({-1,1}) do
     vert(n0,x+j*2+1,20,21)
     h(w2,x+j*2,x+j*2+1,19)
     vert(elk and w5 or w1,x+j*5,18,23)
    end
    dot(a4,55,22)
    if not elk then
     poly(w1,{48,22,52,24,54,23,56,23,58,24,60,22,58,26,54,28,50,26})
     line(w3,53,24,54,27)
    else
     h(r3,54,56,24)
     line(w5,49,22,45,25);line(g5,48,22,46,24)
    end
   else oldpart(who,old,9,riderOffset,0) end
  end)
  layerpart('07  Circlet',g5,function()
   if middle then oldpart(who,1,10,2,0)
   else oldpart(who,old,10,riderOffset,0) end
  end)
  layerpart('08  Steed and bridle',n4,function()
   if not middle then
    if tag=='Stop' or turn then
     oldpart(who,old,5)
     local c0=sample(who,old,6)
     imprint(Image(c0,Rectangle(76,20,26,29)),76,20)
    else
     local offset=round(dip*.14)
     move(offset,dip)
     E.head(c,k,elk,k==4 or k==5)
     local base=elk and 37 or 41
     line(w1,79,26,83,34)
     line(w4,83,34,89,base)
     line(g4,89,base,93,base-4)
     loz(g5,84,34,1,1)
     move()
     rope(w0,65,37,90+offset,base+dip,6)
     rope(w5,65,37,90+offset,base-1+dip,6)
    end
    return
   end
   local x=faceX+1
   poly(c[1],{x-11,50,x-9,36,x+6,34,x+6,49,x+3,56,x-5,59})
   poly(c[4],{x-10,50,x-8,38,x+5,35,x+6,48,x,54,x-7,57})
   line(c[6],x-9,41,x-10,50)
   if elk then
    for _,d in ipairs({-1,1}) do
     local u=x+d*5
     local function horn(path0)
      for j=1,#path0,2 do path0[j]=u+d*path0[j] end
      chain(w3,path0,2) path(g5,path0)
      dot(g7,path0[#path0-1],path0[#path0])
     end
     horn{1,32,9,26,12,17,16,12}
     horn{10,22,18,21,23,15}
     horn{12,17,10,11}
     horn{5,28,4,19}
     horn{18,21,20,10}
    end
   end
   for _,d in ipairs({-1,1}) do
    poly(c[1],{x+d*4,35,x+d*11,24,x+d*13,31,x+d*8,36})
    line(c[5],x+d*11,27,x+d*8,33)
   end
   oval(c[1],x,39,9,10);oval(c[4],x,39,8,9)
   oval(c[3],x+1,46,6,8)
   poly(c[5],{x-5,33,x,31,x+3,33,x+1,44,x-2,45})
   vert(c[6],x-1,35,44)
   for _,d in ipairs({-1,1}) do
    local u=x+d*6
    h(n0,u-1,u+1,37) h(n0,u-1,u+1,38) dot(g7,u,37)
    line(w2,u,34,u-d*2,46)
    dot(g5,u,41) dot(g7,u,37) dot(n0,u,38)
   end
   line(g4,x-7,33,x+6,33)
   oval(elk and s4 or n2,x+1,49,6,4)
   h(g5,x-4,x+6,46);h(j1,x-4,x+6,47)
   dots(n0,{x-2,50,x-1,50,x+3,50,x+4,50})
   rope(w5,x-4,46,52,39,9)
   vert(c[7],x-2,35,41)
   line(c[5],x+2,44,x+3,39)
   loz(g3,x,56,3,3) dot(g6,x,55)
  end)
  layerpart('09  Breath',n7,function()
   if tag=='Spent' and k>=2 and k<=6 then
    local x=98+(k-2)*2
    local y=44+dip-(elk and 4 or 0)
    h(s6,x,x+2,y) dot(q5,x+1,y+2)
    dot(s7,x+2,y+3)
    if k==4 then h(s6,x-2,x+1,y+5) end
   elseif tag=='Graze' and k>3 and k<10 then
    line(l3,99,82,96+(k%3),79);line(l6,101,80,105,76)
   elseif tag=='Stop' and k>2 then
    for i=0,3 do
     local x=25+i*2-k
     local y=80-i-k%2
     h(t5,x,x+1,y)
    end
   end
  end)
 end
end
local tagsRest=tags({'Spent',8,165},{'Graze',12,{150,140,130,165,190,225,190,220,160,140,140,155}},{'Stop',8,87},{'Turn',8,{70,70,95,105,100,95,70,70}})
job('Units','Mare_Rest',112,88,56,84,tagsRest,mountedRest(kingID),9)
job('Units','Stag_Rest',112,88,56,84,tagsRest,mountedRest(queenID),9)

