-- Tidal watch | The people of the harbour
local linen={n1,s2,s3,s5,s6,s7,g7}
local iron={n0,n1,n2,n3,n4,n5,n6,n7}
local cedar={w0,w1,w2,w3,w4,w5,w6,w7}
local rose={r0,r1,r2,r3,r4,r5,r6,r7}
local pine={l0,l1,l2,l3,l4,l5,l6,l7}
local ocean={b0,b1,b2,b3,b4,b5,b6,b7}
local plum={p0,p1,p2,p3,p4,p5,p6,p7}
local dusk={v0,v1,v2,v3,v4,v5,v6,v7}
local honey={w0,w2,g1,g2,g3,g4,g5,g6}
local skin={a0,a1,a2,a3,a4,a5,a6,a7}
local warm={w0,a0,a1,a2,a3,a4,a5,a6}
local bronze={w0,a0,w1,a1,w2,a3,a4,a5}
local function capsule(x1,y1,x2,y2,r,c)
 local dx,dy=x2-x1,y2-y1
 local len=max(.1,math.sqrt(dx*dx+dy*dy))
 local u,v=round(-dy*r/len),round(dx*r/len)
 poly(c,{x1-u,y1-v,x1+u,y1+v,x2+u,y2+v,x2-u,y2-v})
 oval(c,x1,y1,r,r) oval(c,x2,y2,r,r)
end
local function boot(x,y,far,mail,up)
 with(x,y,function()
  local m=mail and iron or cedar
  poly(n0,{-2,-4,1,-4,1,-2,4,-1,4,0,-2,0})
  if far then
   rect(m[2],-1,-4,0,-2)
   h(m[3],-1,2,-1)
  else
   rect(m[3],-1,-4,1,-2)
   h(m[4],-1,3,-1)
   dot(m[5],-1,-3)
   h(m[6],1,2,-2)
   h(m[5],-2,1,-4)
   if mail then h(m[7],0,2,-2) dot(g5,-2,-4) end
  end
 end)
end
local function steps(d,far)
 local q=(d.t+(far and 4 or 0))%8
 local ankle,up,flex
 local spread=(d.heavy and 1 or 0)
 if d.walk then
  ankle=cycle(q,6,3,0,-3,-6,-7,-3,4)
  up=cycle(q,0,0,0,0,0,3,5,3)
  flex=cycle(q,0,1,1,1,2,4,5,2)
 else
  ankle=(far and (3+spread) or (-3-spread))
  up=0 flex=0
 end
 local hx=32+ankle+(far and 1 or -1)
 local hy=59-up
 local j=32+(far and 2 or -2)
 local kx=round(hx*.44+j*.56)+flex
 local ky=50+d.dy-round(up*.56)
 local dx=32+(far and 2 or -2)
 local colr=d.plate and iron or (d.trousers or cedar)
 local size=d.heavy and 3 or 2
 capsule(dx,41+d.dy,kx,ky-1,size+1,colr[1])
 capsule(dx,41+d.dy,kx,ky-1,size,far and colr[2] or colr[3])
 capsule(kx,ky-1,hx,hy-4,2,colr[1])
 capsule(kx,ky-1,hx,hy-4,1,colr[2])
 if far then
  line(colr[3],dx,45+d.dy,kx,ky-1)
  line(colr[3],kx,ky,hx,hy-4)
 else
  capsule(dx-1,43+d.dy,kx-1,ky-2,1,colr[4])
  line(colr[5],dx-2,45+d.dy,kx-2,ky-2)
  line(colr[4],kx-1,ky,hx-1,hy-4)
  if d.plate then
   loz(n3,kx,ky,3,2) h(n5,kx-2,kx+2,ky-1) dot(n7,kx-2,ky)
   line(n6,kx,ky+1,hx,hy-4)
   h(n2,hx-2,hx+1,hy-3)
  else
   h(colr[2],kx-2,kx+1,ky-1) dot(colr[5],kx-1,ky)
  end
 end
 boot(hx,hy,far,d.plate,up)
end
local function torso(c,d,broad)
 local f=broad and 2 or 0
 poly(c[1],{27-f,29,31,28,36,28,39+f,31,38+f,37,37+f,39,39+f,44,35,46,29,46,24-f,44,26-f,39,24-f,34})
 poly(c[3],{27-f,30,35,29,38+f,31,37+f,38,36+f,40,38+f,44,33,45,26-f,44,27-f,40,25-f,34})
 poly(c[4],{27-f,30,34,29,38+f,31,35,38,31,38,29,35,26-f,34})
 poly(c[5],{27-f,31,32,30,35,31,33,33,29,34,26-f,33})
 line(c[6],28-f,30,32,30)
 line(c[5],36,32,37+f,33)
 line(c[2],30,34,32,37)
 line(c[4],29,43,34,44)
 line(c[6],27-f,41,26-f,43)
 path(c[3],{27-f,37,31,38,35,37})
end
local function belt(sx,wide,sash)
 local d=wide and 2 or 0
 rect(w0,26-d,38,37+d,40)
 h(sash and r4 or w4,27-d,37+d,39)
 h(sash and r5 or w6,27-d,30,38)
 rect(g4,sx,38,sx+3,40)
 h(g6,sx,sx+2,38) h(w1,sx+1,sx+2,39)
end
local function pouch(x,y)
 with(x,y,function()
  rect(w0,0,0,6,5)
  h(w0,1,5,6)
  rect(w3,1,1,5,5)
  h(w2,1,5,3)
  h(w5,1,5,1)
  h(w4,2,4,2)
  dot(g5,3,3)
  dot(w6,1,2)
 end)
end
local function hand(x,y,pal,wrapped,far)
 local c=pal or skin
 with(x,y,function()
  poly(c[1],{-2,-1,0,-2,2,-1,2,1,1,2,-1,2,-2,1})
  rect(far and c[4] or c[5],-1,-1,1,1)
  h(far and c[5] or c[7],-1,1,-1)
  dot(c[6],1,0)
  if wrapped then h(c[3],0,1,1) dot(c[7],-1,0) end
 end)
end
local function arm(x,y,a,b,j,k,c,palf,opts)
 opts=opts or {}
 local wide=opts.wide and 1 or 0
 local low=opts.brace or palf
 capsule(x,y,a,b,3+wide,c[1])
 capsule(x,y,a,b,2+wide,c[4])
 capsule(x-1,y-1,a-1,b-1,1+wide,c[5])
 line(c[6],x-2,y-1,a-2,b-1)
 capsule(a,b,j,k,2+wide,low[1])
 capsule(a,b,j,k,1+wide,low[4])
 line(low[6],a,b-1,j,k-1)
 if not opts.skip then hand(j,k,palf,true) end
end
local function profile(d,c,hair,beard)
 local face=c or skin
 local m=hair or cedar
 poly(face[1],{28,19,33,17,37,19,37,22,38,24,39,25,37,26,37,28,36,29,32,29,30,27,27,25})
 rect(face[5],30,21,36,27)
 h(face[5],32,36,28)
 rect(face[6],33,20,36,25)
 h(face[6],35,38,25)
 h(face[7],33,36,21)
 h(face[3],35,36,26)
 dot(face[7],37,25) dot(face[4],33,25)
 if d.blink then h(m[2],34,36,24)
 else vert(n0,35,23,24) end
 h(m[2],34,36,22)
 poly(m[2],{26,19,28,17,34,17,37,20,34,21,32,23,30,24,29,28,26,26,25,23})
 poly(m[4],{27,20,30,18,34,18,34,19,29,21,28,25,26,24})
 line(m[5],27,19,30,18)
 vert(m[4],31,21,23)
 rect(face[4],29,23,30,25) h(face[6],29,30,23)
 if beard then
  poly(m[2],{30,25,33,26,35,26,37,27,38,27,37,30,35,31,31,29})
  line(m[4],32,27,35,30) h(m[4],34,36,26)
  dot(m[5],33,28)
 end
end
local function plume(x,y,c,t,flop)
 local d=cycle(t,0,0,-1,-1,0,0,1,1)
 with(x,y,function()
  if flop then
   poly(c[1],{0,0,-1,-5,-5,-7,-10,-7+d,-16,-4+d,-19,1+d,-17,1+d,-21,5+d,-13,2+d,-13,0+d,-7,-1+d,-3,-2})
   poly(c[4],{-1,-1,-3,-5,-9,-6+d,-14,-4+d,-17,0+d,-12,-2+d,-16,2+d,-6,-3+d})
   path(c[6],{-2,-4,-6,-6,-10,-6+d,-15,-3+d})
   h(c[5],-8,-4,-4)
   line(c[5],-10,-2+d,-14,0+d)
   line(c[2],-19,3+d,-22,5+d)
  else
   poly(c[2],{0,0,-7,-3+d,-10,-8+d,-5,-7+d,-1,-4})
   line(c[6],-9,-8+d,-3,-5)
   line(c[5],-7,-5+d,-2,-2)
   line(c[7],-10,-8+d,-6,-7+d)
   dot(c[7],-4,-4)
  end
 end)
end
local function scarf(c,d,long)
 local f=cycle(d.t,0,0,-1,-1,0,1,1,0)
 if long then
  poly(c[1],{28,27,20,29+f,13,28+f,8,30+f,13,31+f,9,33+f,20,33+f,29,30})
  poly(c[4],{28,28,20,30+f,13,29+f,11,30+f,16,31+f,12,32+f,21,32+f,28,30})
  h(c[6],15,20,30+f)
 end
 poly(c[2],{26,26,31,27,36,28,36,31,33,32,27,30,25,28})
 poly(c[4],{26,27,30,28,35,29,35,31,28,29})
 line(c[6],27,27,33,29)
end


local function paint(name,d,fn,tint)
 layer(name,function() move(d.ox,d.oy+d.dy) fn() end,tint)
end
local function person(id,ww,hh,def,fn,act)
 local tl={{'Idle',8,150},{'Walk',8,110}}
 if act then tl[3]={act[1],8,act[2] or 120} end
 character(id,ww,hh,function(t,tag)
  local walk=tag=='Walk'
  local d={walk=walk,t=t,tag=tag,act=not walk and tag~='Idle',ox=(ww-64)//2,oy=hh-64}
  d.dy=walk and cycle(t,0,-1,-2,-1,0,-1,-2,-1) or cycle(t,0,0,-1,-1,-1,0,0,0)
  d.blink=tag=='Idle' and t==(def.blink or 5)
  d.swing=walk and cycle(t,-3,-2,0,2,3,2,0,-2) or 0
  for k,c in pairs(def) do d[k]=c end
  if d.act then d.dy=def.dips and def.dips[t+1] or 0 d.swing=0 end
  layer('01  Boots & stride',function() move(d.ox,d.oy) steps(d,true) steps(d,false) end,n4)
  fn(d)
 end,tl)
end
local function bow(x,y,draw,bend)
 with(x,y,function()
  local r=round(bend*.12)
  local tip=-5-round(bend*.3)
  path(s4,{tip,-15+r,draw,0,tip,15-r})
  for j=-1,1,2 do
   local curve={0,0,1,5*j,-1,9*j,tip,12*j,tip,(15-r)*j}
   path(w0,curve)
   for k=1,#curve,2 do curve[k]=curve[k]+1 end
   path(w5,curve)
   line(g5,0,8*j,-1,9*j)
   line(w0,tip-1,(14-r)*j,tip,(15-r)*j)
   dot(g6,tip,(14-r)*j)
   dot(g7,2,5*j)
  end
  rect(w1,-1,-3,1,3)
  h(g4,-1,1,-3) h(g5,-1,1,3)
 end)
end
local function archer(d)
 local pull=d.act and cycle(d.t,0,4,9,14,16,16,0,0) or 0
 local lift=d.act and cycle(d.t,0,-3,-6,-8,-8,-8,-7,-4) or 0
 local fx=46+round(d.swing*.45)+round(pull*.18)
 local fy=35+lift
 paint('02  Quiver',d,function()
  for i=0,2 do
   local x=10+i*4
   line(w6,x,19-i,28+i*2,37)
   line(s6,x,20-i,x+3,23-i)
   line(n3,x+1,19-i,x+4,22-i)
   h(g6,x+1,x+3,21-i)
  end
  poly(w0,{15,27,22,23,33,38,28,43})
  poly(w3,{17,28,22,25,31,38,28,41})
  line(w5,19,28,26,37) line(g5,16,27,22,23)
  line(g2,18,30,24,26)
  arm(35,31,39,34+round(lift*.5),fx,fy,pine,skin,{brace=cedar})
 end,w4)
 paint('03  Cloak & tunic',d,function()
  torso(pine,d)
  local f=cycle(d.t,0,0,-1,-1,0,1,1,0)
  poly(l0,{29,26,23,30,22,36,14,44+f,20,43+f,18,46+f,26,43,28,40,28,34,31,29})
  poly(l2,{28,28,24,31,23,36,17,43+f,23,40,21,44+f,26,42,26,33})
  path(l4,{26,30,24,34,22,39,19,41+f})
  path(l3,{26,35,25,41,22,43})
  path(l5,{30,30,34,34,37,35})
  line(w0,35,30,26,39) line(w5,36,30,27,39)
  belt(32)
  pouch(24,38)
 end,l3)
 paint('04  Hood & feather',d,function()
  profile(d,skin,cedar)
  scarf(ocean,d)
  poly(l0,{22,24,24,18,29,15,35,16,39,20,35,20,31,22,31,27,33,29,28,30,24,28,21,28,23,26})
  poly(l3,{23,23,25,18,31,16,36,18,37,19,32,20,29,23,30,27,31,28,26,27,23,27,25,25})
  poly(l4,{24,22,27,18,31,17,35,18,27,21,26,24})
  line(l5,26,18,32,16) h(l6,28,31,17)
  path(l5,{23,27,28,26,31,29})
  line(l2,26,24,27,26)
  plume(27,19,rose,d.t,false)
  loz(g5,27,20,1,1) dot(g7,27,19)
  dot(g6,31,30) dot(a7,37,25)
 end,l5)
 local ax=fx-5-pull+round(pull*.3)
 local ay=fy-1
 if d.act and d.t==6 then ax=33 ay=26 end
 if d.act and d.t==7 then ax=34 ay=31 end
 paint('05  Bow & shaft',d,function()
  bow(fx,fy,-5-pull+round(pull*.3),pull)
  hand(fx,fy,skin,true)
  if not d.act or d.t<6 then
   local len=d.act and 21 or 15
   h(w1,ax-2,ax+len,ay)
   h(w7,ax+1,ax+len-3,ay-1)
   line(l5,ax,ay-2,ax+3,ay-1)
   line(s7,ax-1,ay+1,ax+2,ay)
   loz(n3,ax+len,ay-1,3,1)
   h(n7,ax+len-1,ax+len+1,ay-2)
  end
 end,w6)
 paint('06  Bow arm',d,function()
  arm(28,32,31-round(pull*.45),37+lift,ax,ay,pine,skin,{brace=cedar})
  line(g4,28,32,30,31)
  dot(g6,28,31)
 end,l4)
end
person('03_Archer',72,64,{trousers=iron},archer,{'Shoot',{130,100,100,150,140,180,75,140}})

local function mallet(x,y,ang)
 local dx,dy=sin(ang),-cos(ang)
 local function pt(a,b) return round(x+a*dx-b*dy),round(y+a*dy+b*dx) end
 local function lineAt(c,a,b,u,v)
  local m,n=pt(a,b) line(c,m,n,pt(u,v))
 end
 local function part(c,a,b,u,v)
  local x1,y1=pt(a,b) local x2,y2=pt(a,v)
  local x3,y3=pt(u,v) local x4,y4=pt(u,b)
  poly(c,{x1,y1,x2,y2,x3,y3,x4,y4})
 end
 part(w0,-6,-1,15,1)
 lineAt(w5,-5,0,15,0)
 lineAt(g4,-5,-1,-5,1)
 part(n0,10,-6,16,6)
 part(n3,11,-5,15,5)
 part(n4,13,-5,15,5)
 lineAt(n6,15,-5,15,4)
 lineAt(n5,11,-5,15,-5)
 lineAt(n1,11,3,15,3)
 lineAt(n6,14,5,15,5)
 lineAt(n7,15,-5,15,-3)
 part(w1,11,-1,15,1)
 lineAt(g5,12,0,14,0)
end
local function builder(d)
 local ang=d.act and cycle(d.t,.16,-.63,-1.07,-.62,.48,1.53,1.35,.34) or .22+d.swing*.035
 local x=d.act and cycle(d.t,44,40,37,42,46,46,45,44) or 45+round(d.swing*.65)
 local y=d.act and cycle(d.t,31,24,21,23,30,38,37,34) or 33
 paint('02  Folded sleeve',d,function()
  arm(37,31,39,36,39,40,linen,warm,{wide=true})
 end,s5)
 paint('03  Work apron',d,function()
  torso(linen,d,true)
  poly(w0,{30,28,32,28,34,34,39,34,39,39,41,46,36,48,27,47,26,41,29,36})
  poly(w3,{31,30,32,34,38,35,38,39,40,45,36,47,28,46,28,41,30,36})
  line(w5,30,30,30,34)
  line(w5,33,35,37,35)
  path(w4,{30,44,36,45,39,44})
  h(w2,30,34,45) dots(w6,{31,36,37,36,38,43})
  belt(35,true)
  pouch(23,39)
  line(n3,25,38,25,42) line(n6,26,38,26,40)
 end,w5)
 paint('04  Beard & kerchief',d,function()
  profile(d,warm,cedar,true)
  poly(w1,{31,25,35,27,38,26,38,30,35,33,32,31})
  line(w3,32,28,34,30) dot(w5,35,30) h(w4,34,37,26)
  dot(a6,37,25) dot(a5,36,25)
  local v=cycle(d.t,0,-1,-1,0,1,1,0,0)
  poly(r1,{25,20,23,18,17,18+v,21,21,15,24+v,22,24+v,25,22,29,22})
  line(r5,20,19+v,25,21)
  line(r4,18,23+v,24,21)
  poly(r0,{24,21,25,17,29,15,35,16,37,19,38,21,31,21,26,23})
  poly(r3,{25,21,27,17,31,16,35,17,36,20,30,20})
  path(r5,{26,19,30,17,33,17})
  h(r4,26,37,20) line(r6,28,20,32,19)
  dot(g5,25,21) dot(g6,30,25)
 end,r4)
 paint('05  Sledgehammer',d,function()
  mallet(x,y,ang)
 end,n5)
 paint('06  Hammer arm',d,function()
  local ex,ey=31,38
  if d.act then ex=cycle(d.t,30,29,28,30,34,36,35,33) ey=cycle(d.t,36,31,28,31,34,38,38,37) end
  arm(27,32,ex,ey,x,y,linen,warm,{wide=true})
  line(s7,24,31,27,30)
  line(a5,ex,ey-2,round((x+ex)*.5),round((y+ey)*.5)-2)
  hand(x,y,warm,true)
 end,a5)
end
person('04_Builder',80,64,{heavy=true,blink=3,dips={0,0,-1,0,1,3,2,1}},builder,{'Strike',{120,100,160,100,70,80,140,120}})


local function sword(x,y,t,theta)
 local dx,dy=sin(theta),-cos(theta)
 local function pos(a,b)
  return round(x+dx*a-dy*b),round(y+dy*a+dx*b)
 end
 local function edge(c,a,b,k,m)
  local i,j=pos(a,b)
  line(c,i,j,pos(k,m))
 end
 local function kite(c,...)
  local p={...}
  for i=1,#p,2 do p[i],p[i+1]=pos(p[i],p[i+1]) end
  poly(c,p)
 end
 local px,py=pos(-5,0)
 loz(g1,px,py,2,2) loz(g5,px,py,1,1)
 edge(w1,-4,-1,4,-1) edge(w3,-4,0,4,0) edge(n1,-4,1,4,1)
 kite(n1,4,-2,22,-2,28,0,22,2,4,2)
 kite(n5,5,-1,22,-1,26,0,22,1,5,1)
 edge(n7,6,-1,22,-1) edge(n4,6,1,22,1)
 edge(n6,21,0,26,0)
 edge(g1,2,-5,3,5) edge(g3,4,-5,4,5) edge(g6,4,-5,4,2)
 edge(g5,3,-6,2,-6) edge(g4,3,6,2,6)
 dot(r4,pos(4,0))
 if t==3 or t==4 then
  local xx,yy=pos(t==3 and 18 or 23,-1)
  star(g7,xx,yy,t==3 and 1 or 2)
 end
end
local function heater(x,y)
 with(x,y,function()
  poly(n0,{-9,-8,0,-10,8,-9,9,-2,8,3,5,8,0,12,-6,8,-9,2})
  poly(g2,{-8,-7,0,-9,7,-8,8,-2,7,3,4,8,0,11,-5,7,-8,1})
  poly(g4,{-8,-7,0,-9,7,-8,7,2,5,6,0,10,-5,6,-8,0})
  poly(r1,{-7,-6,0,-8,6,-7,6,2,4,6,0,9,-5,5,-7,0})
  poly(r3,{-6,-5,0,-7,5,-6,5,2,3,5,0,7,-4,4,-6,0})
  poly(r4,{-6,-5,-2,-7,-2,5,-5,3,-6,-1})
  path(g6,{-8,0,-8,-7,-1,-9,4,-8})
  path(g5,{-7,3,-4,7,-1,9})
  dots(g7,{-8,-7,-7,-7,-1,-9,6,-8,-7,2,1,9})
  loz(g5,-1,-1,3,5)
  loz(g5,-1,-1,5,2)
  loz(r2,-1,-1,1,2)
  dots(g7,{-1,-5,-2,-3,-4,-1,-1,3,2,-1})
  dots(g6,{-5,-4,3,-4,-4,3,2,3})
  h(g7,-3,-2,-2)
 end)
end
local function knight(d)
 local adv=d.act and cycle(d.t,0,4,9,13,15,14,9,3) or 0
 local x,y=45+round(d.swing*.5)+round(adv*.28),37-round(adv*.3)
 local a=d.act and .32+adv*.061 or .32+d.swing*.025
 paint('02  Crimson mantle',d,function()
  local q=cycle(d.t,0,-1,-1,-1,0,1,1,0)
  poly(r0,{30,25,24,26,19,32,15,40,7,46+q,17,46+q,14,50+q,23,48,32,43,35,29})
  poly(r2,{27,27,23,29,19,37,10,45+q,21,43+q,16,49+q,27,44,31,35})
  poly(r4,{26,27,22,32,19,40,14,44+q,20,42,27,33})
  path(r5,{25,28,20,35,17,40,14,42+q})
  path(g4,{12,45+q,20,44+q,16,49+q,23,47})
  dot(g6,15,45+q)
  arm(37,31,40,36,x,y,iron,iron)
 end,r3)
 paint('03  Broadsword',d,function()
  sword(x,y,d.t,a)
  hand(x,y,iron,true)
  line(n6,x-2,y-2,x+1,y-2)
 end,n6)
 paint('04  Plate & surcoat',d,function()
  torso(iron,d,true)
  poly(n2,{28,29,38,29,41,34,38,39,32,40,25,35})
  poly(n4,{31,30,37,30,40,33,37,37,33,38,27,34})
  path(n6,{31,30,37,31,38,32})
  line(n5,34,36,39,33)
  line(n2,36,34,36,36)
  poly(r2,{31,39,38,39,39,46,36,50,30,47})
  path(g5,{37,40,38,46,36,48,33,47})
  h(n5,26,30,44)
  belt(35,true)
  h(w5,26,31,40)
  rect(n2,23,32,29,36)
  h(n6,24,29,32) h(n3,24,28,34)
  loz(g5,33,32,2,2)
  dot(g7,32,31) dot(r2,33,32)
 end,n4)
 paint('05  Helm & panache',d,function()
  plume(31,14,rose,d.t,true)
  rect(g2,29,13,33,16) rect(g5,30,13,32,14)
  poly(n0,{23,20,25,16,30,14,35,15,39,19,39,22,40,24,39,29,34,31,26,29,24,27})
  poly(n3,{24,21,26,17,31,15,36,17,38,20,37,25,33,29,26,28})
  poly(n5,{25,20,28,16,32,15,35,16,30,18,29,21})
  path(n7,{25,19,28,16,32,15})
  line(n6,27,22,27,26)
  path(n1,{28,24,30,22,39,21})
  poly(n1,{29,21,39,21,40,23,35,25,29,24})
  h(n0,32,39,22)
  h(g6,35,36,22)
  h(n5,29,39,20)
  h(n7,30,36,20)
  poly(n4,{30,24,39,23,38,28,34,30,31,28})
  line(n6,31,24,39,23)
  for i=0,2 do vert(n1,33+i*2,25,27) end
  line(n5,31,27,34,29)
  path(g4,{25,21,28,20,29,23,30,25})
  loz(g3,28,22,2,2) loz(g6,28,22,1,1) dot(g7,28,21)
  h(n2,25,28,26)
  dots(n6,{25,27,27,27,29,28,37,18})
 end,n5)
 paint('06  Sun shield',d,function()
  local cx,cy=25+adv+round(d.swing*.36),39-round(adv*.24)
  if adv>4 then arm(27,33,30,37,cx,cy,iron,iron) end
  heater(cx,cy)
 end,g4)
end
person('05_Knight',96,72,{plate=true,heavy=true,dips={0,0,1,2,2,2,1,0}},knight,{'Guard',{100,95,90,120,210,220,135,110}})


local function pikeman(d)
 local t=d.t
 local x,y=43+round(d.swing*.4),35
 local theta=.10+round(d.swing*.5)*.035
 if d.act then
  x=cycle(t,43,40,36,39,44,47,44,42)
  y=cycle(t,35,35,37,36,35,34,35,36)
  theta=cycle(t,.13,.48,1.12,1.45,1.53,1.55,1.28,.61)
 end
 local dx,dy=sin(theta),-cos(theta)
 local function pt(a,b)
  return round(x+dx*a-dy*b),round(y+dy*a+dx*b)
 end
 local function mark(c,a,b,u,v)
  local m,j=pt(a,b) line(c,m,j,pt(u,v))
 end
 local function patch(c,tab)
  for i=1,#tab,2 do tab[i],tab[i+1]=pt(tab[i],tab[i+1]) end
  poly(c,tab)
 end
 paint('02  Brigandine',d,function()
  arm(36,31,39,37,x,y,iron,skin)
  torso(ocean,d)
  rect(n2,26,31,36,37)
  h(n4,27,36,31)
  h(n3,27,36,35)
  for j=32,37,3 do
   for i=28,36,3 do dot(n6,i,j) dot(n3,i-1,j) end
  end
  poly(b3,{28,40,34,40,38,44,32,49,27,44})
  path(g4,{35,41,37,44,32,48,28,45})
  h(b6,27,32,42) dot(g6,32,46)
  belt(34) pouch(23,39)
  line(n4,25,41,15,49)
  line(w0,26,41,16,49)
  line(g4,22,41,25,44)
 end,b3)
 paint('03  Kettle helm',d,function()
  profile(d,warm,cedar)
  scarf(ocean,d,true)
  poly(n1,{23,21,26,16,30,15,32,13,34,15,37,16,39,20,43,22,39,23,22,23,20,22})
  poly(n3,{26,21,27,17,31,15,36,17,38,21})
  poly(n5,{26,20,28,17,31,16,30,20})
  line(n7,26,19,29,16)
  line(n5,34,16,36,19)
  h(g4,25,38,20)
  h(n4,23,41,21) h(n6,23,32,21) h(n7,24,27,21)
  vert(n4,30,23,27) dot(g5,30,25)
  h(n3,24,28,24)
  dot(g5,32,14)
  dot(n0,35,23)
  h(g5,29,31,30)
 end,n5)
 paint('04  Ash pike',d,function()
  mark(w0,-23,-1,34,-1)
  mark(w2,-23,1,34,1)
  mark(w5,-23,0,34,0)
  mark(g4,-22,-1,-22,1) mark(n4,-23,-1,-23,1)
  mark(w1,-12,0,-7,0)
  mark(g5,-12,-1,-12,1)
  mark(g4,31,-1,31,1)
  patch(n1,{34,-1,38,-3,48,0,38,3,34,1})
  patch(n4,{35,0,38,-2,46,0,38,2})
  mark(n7,38,-2,47,0)
  mark(n6,36,0,44,0)
  mark(g4,34,-2,34,2)
  mark(g6,34,-2,34,0)
  local sx,sy=pt(33,0)
  local drift=cycle(t,0,0,1,1,0,-1,-1,0)
  local len=theta<.5 and 21 or 12
  with(sx,sy,function()
   poly(b0,{0,0,-8,1,-len,4+drift,-len+5,6+drift,-len-2,10+drift,-7,8,-1,5})
   poly(b3,{-1,1,-8,2,-len+2,4+drift,-len+7,6+drift,-len+2,9+drift,-8,7,-2,5})
   line(b5,-3,2,-len+3,4+drift)
   line(g5,-1,5,-len+2,9+drift)
   loz(g5,-6,4,2,2) dot(g7,-6,3)
   h(g4,-2,1,0)
  end)
 end,w5)
 paint('05  Grip & vambrace',d,function()
  local u,j=pt(-5,0)
  if d.act then
   hand(x,y,cedar,true)
   u,j=pt(-16,0)
  end
  arm(27,32,30,39,u,j,iron,warm,{brace=cedar})
  line(n6,25,31,28,30)
  line(n5,27,35,30,33)
  line(g5,u-3,j-1,u-3,j+1)
 end,n4)
end
person('06_Pikeman',144,88,{trousers=iron,dips={0,0,1,2,1,0,1,1}},pikeman,{'Thrust',{100,100,120,130,80,100,150,150}})


local function wheat(x,y,slope)
 with(x,y,function()
  local f=round(slope*.35)
  line(w2,0,0,slope,14)
  line(w6,-1,1,slope-1,13)
  for k=0,3 do
   local j=round(k*slope/7)
   line(g3,j-1,k*2,j,k*2+1)
   line(g4,j+2,k*2-1,j+1,k*2+1)
   dot(g6,j-1,k*2)
  end
  vert(g5,0,-2,1)
 end)
end
local function harvest(d)
 local k=d.t
 local x,y=46+round(d.swing*.35),37
 local a=.06+d.swing*.06
 if d.act then
  a=cycle(k,.04,.32,.74,1.3,1.72,1.93,1.78,1.05)
  x=cycle(k,46,47,47,47,47,43,42,44)
  y=cycle(k,37,34,34,34,36,36,35,35)
 end
 paint('02  Rye basket',d,function()
  wheat(17,21+d.swing//2,4) wheat(22,18,1) wheat(11,24-d.swing//2,7)
  poly(w0,{14,30,26,27,29,41,19,44,16,39})
  poly(w4,{15,31,25,28,28,40,20,43,17,39})
  for i=0,3 do line(w2,16+round(.8*i),32+i*3,25,30+i*3) end
  line(w6,15,31,26,28)
  line(w6,17,33,20,40) line(w5,20,32,22,41)
  line(w2,22,32,25,41)
  line(w6,21,35,21,39)
  arm(36,32,39,36,x,y,linen,skin)
 end,g4)
 paint('03  Skirt & apron',d,function()
  torso(linen,d)
  poly(b0,{27,35,34,34,38,38,39,44,43,49,33,51,22,49,24,46,26,41})
  poly(b3,{27,36,34,35,37,37,38,43,41,49,33,50,24,48,27,42})
  poly(b5,{27,41,30,40,28,48,24,48})
  line(b4,30,43,30,48)
  path(b1,{28,43,28,46,27,48})
  line(b6,24,48,31,49)
  poly(w4,{32,39,37,38,39,45,42,47,35,49,32,48})
  poly(s6,{33,39,37,39,38,44,40,47,35,48,33,47})
  line(s4,35,42,35,46)
  h(s7,36,38,46)
  line(b4,29,30,33,38)
  belt(33,false,true)
  h(r3,26,29,40)
 end,b4)
 paint('04  Straw hat & braid',d,function()
  profile(d,skin,cedar)
  local j=cycle(k,0,-1,-1,0,1,1,1,0)
  for i=0,3 do
   local px=27-i+round(i*j/2)
   local py=25+i*2
   oval(w2,px,py,2,2)
   line(w5,px-1,py-1,px+1,py)
   dot(w6,px-1,py)
  end
  h(r5,23+j*2,25+j*2,32)
  dot(g5,30,25)
  dot(a6,33,25) h(r3,36,37,27)
  poly(w2,{18,22,24,19,27,15,32,14,35,15,38,19,44,21,42,22,22,23})
  poly(w5,{19,22,25,19,27,16,31,15,35,16,37,19,43,21,40,22,24,22})
  poly(w6,{24,20,28,16,31,15,34,16,31,18,31,20})
  h(w7,28,33,15)
  h(g6,27,29,16)
  h(r3,26,37,19) h(r5,26,30,19)
  line(g5,20,21,29,20) h(w7,23,35,21) h(w6,36,42,21)
  h(g6,20,26,22) dot(w5,18,22)
  star(s7,27,18,1) dot(g4,27,18)
  h(w2,34,37,22)
  dot(n0,35,23)
 end,g5)
 paint('05  Scythe',d,function()
  local function xy(u,v)
   if d.act and v>2 then v=v*cycle(k,1,1,1,.93,.78,.81,.86,.96) end
   return round(x+u*sin(a)+v*cos(a)),round(y-u*cos(a)+v*sin(a))
  end
  local function edge(c,p)
   for i=1,#p,2 do p[i],p[i+1]=xy(p[i],p[i+1]) end
   path(c,p)
  end
  edge(w0,{-20,-1,2,-1,6,0,22,0})
  edge(w4,{-20,0,2,0,6,1,22,1})
  edge(w6,{-18,1,0,1,5,2,18,2})
  edge(w2,{-18,1,-15,1})
  edge(w1,{-4,-1,-4,-6})
  edge(w6,{-5,-1,-5,-5})
  edge(n0,{18,-1,21,1,22,9,21,14,17,19,11,24})
  edge(n3,{17,1,18,8,17,14,11,24})
  edge(n4,{18,0,20,4,20,12,18,16,13,22})
  edge(n5,{19,2,19,12,17,17})
  edge(n6,{20,2,21,9,20,14,17,18,11,24})
  edge(n7,{21,4,21,9,20,13})
  edge(g4,{19,-1,19,2})
  edge(g6,{20,0,20,1})
  hand(x,y,skin,true,true)
  local ax,ay=xy(-4,-4)
  arm(28,32,30,38,ax,ay,linen,skin)
  h(s7,26,29,31)
 end,n5)
end
person('07_Farmer',96,64,{trousers=cedar,blink=6,dips={0,0,0,1,2,1,1,0}},harvest,{'Reap',{120,120,110,90,85,110,120,140}})


local function wanderer(d)
 local t=d.t
 local lift=d.act and cycle(t,0,2,6,10,12,12,8,4) or 0
 local off=d.walk and d.swing or 0
 local x,y=39+off+round(lift*.55),41-lift
 paint('02  Bindle',d,function()
  local f=cycle(t,0,-1,-1,0,0,1,1,0)
  line(w0,7,16+f,44,39) line(w3,7,15+f,44,38)
  line(w6,8,15+f,43,37)
  with(0,f,function()
   poly(p0,{12,18,11,21,6,25,5,30,9,34,16,35,21,31,21,26,17,22,15,20,18,17,15,16,13,18,10,15,9,16})
   poly(p2,{12,18,13,21,7,26,6,30,10,33,15,34,20,31,20,27,16,22,15,19,16,17,13,19})
   poly(p3,{13,21,10,24,8,28,10,31,15,31,18,28,15,23,15,27})
   line(p4,8,27,11,23)
   line(p5,9,25,12,22)
   path(p1,{16,31,17,28,16,25})
   h(w7,12,16,20) line(g4,12,19,15,20)
   dots(p5,{11,17,14,29,9,29,12,26,18,28})
  end)
  arm(35,31,38,36,x,y,cedar,warm)
  if lift>5 then
   h(a5,x+1,x+4,y-1) h(a3,x+1,x+3,y)
  end
 end,p3)
 paint('03  Patched jerkin',d,function()
  torso(linen,d)
  poly(w0,{28,26,34,28,36,31,34,40,35,44,32,43,30,47,28,44,22,46,23,41,20,43,24,32})
  poly(w3,{28,27,33,28,35,31,33,38,34,43,31,42,30,45,29,42,24,44,25,39,22,41,25,33})
  line(w5,27,31,24,38)
  line(w4,29,30,25,41)
  rect(s3,24,39,27,42)
  line(s5,24,39,27,41)
  dots(s1,{23,40,25,38,26,42,28,41})
  line(w0,30,38,37,39)
  rect(w2,32,41,37,43)
  h(w5,34,36,41)
  h(w1,29,32,44)
 end,w3)
 paint('04  Hair & neckerchief',d,function()
  shift(2,1)
  profile(d,warm,cedar,true)
  poly(w0,{25,25,23,26,24,23,23,20,27,19,26,17,30,17,30,15,33,17,38,16,36,18,40,18,37,22,35,21,34,24,33,21,28,24,28,26})
  poly(w2,{25,22,28,20,28,18,31,19,32,17,33,19,38,18,34,21,31,21,28,23})
  line(w4,26,21,31,19)
  line(w3,27,23,30,21) dot(w5,29,20)
  h(w1,34,37,24)
  dot(a6,36,25) dot(a4,37,27)
  shift(-2,-1)
  path(b2,{24,27,29,30,33,30,34,33,30,35,23,29})
  path(b4,{23,28,28,31,33,32,31,34})
  line(b5,26,29,30,31)
 end,w4)
 paint('05  Shoulder grip',d,function()
  line(w1,35,33,45,39)
  line(w5,35,32,45,38)
  arm(27,32,32,39,40,35,linen,warm)
  line(w6,27,33,28,32) h(a6,38,41,34)
 end,s5)
end
person('08_Wayfarer',64,64,{trousers=iron,blink=2,dips={0,0,-1,-1,-2,-2,-1,0}},wanderer,{'Ask',{140,120,115,150,200,240,150,120}})

local function coin(x,y,t)
 local d=cycle(t,2,2,1,0)
 oval(g2,x,y,d+1,3)
 oval(g4,x,y,d,2)
 vert(g6,x-d,y-1,y+1)
 h(g7,x-d,x,y-2)
 if d>0 then vert(g3,x,y-1,y+1) end
 dot(g6,x,y+2)
 if t==4 then star(g7,x+2,y-3,1) end
end
local function treasurer(d)
 local t=d.t
 local x,y=43+d.swing,36
 if d.act then
  x=cycle(t,43,43,44,45,45,45,44,43)
  y=cycle(t,36,37,33,30,34,35,36,36)
 end
 paint('02  Coin purse & hand',d,function()
  arm(36,31,40,37,x,y,plum,skin)
  if d.act then
   h(a6,x,x+3,y-1) h(a3,x,x+2,y)
   if t<=6 then coin(x+2,y+cycle(t,-4,-4,-8,-14,-20,-13,-6,-4),t) end
  else
   h(g4,x-2,x+2,y-1)
   h(g6,x-1,x+2,y-2)
   dot(g7,x+1,y-2)
  end
 end,g5)
 paint('03  Brocade coat',d,function()
  torso(plum,d,true)
  poly(p0,{25,33,40,34,40,41,43,50,37,52,26,52,21,50,24,41})
  poly(p2,{25,35,39,37,40,44,42,49,36,51,26,51,22,50,25,43})
  poly(p3,{31,31,38,32,39,38,38,41,40,49,34,50})
  poly(p4,{26,41,30,40,28,48,25,49})
  path(g3,{24,49,30,50,37,50,41,49})
  path(g5,{35,33,35,40,37,46,37,50})
  h(g6,27,30,50)
  belt(36,true)
  poly(w2,{24,39,29,39,32,44,31,48,25,49,22,47,22,44})
  oval(w4,26,45,4,3) oval(w5,25,45,2,2)
  h(g4,23,28,41) dot(g7,25,41)
  line(w6,26,43,26,47)
  for j=32,36,2 do dot(g5,37,j) dot(g6,34,j) end
 end,p3)
 paint('04  Velvet cap & beard',d,function()
  profile(d,skin,linen,true)
  poly(s4,{30,26,32,25,34,27,38,27,37,33,34,36,33,34,30,34})
  poly(s6,{30,26,33,27,37,28,36,32,34,34,31,32})
  line(s7,31,27,32,31)
  h(s7,34,37,26)
  rect(n1,34,22,37,25) rect(g4,34,22,36,24) dot(n3,35,23) dot(g7,34,22)
  h(s4,30,33,23)
  poly(p0,{23,21,21,17,26,13,34,13,40,16,39,20,41,21,36,22,24,22})
  poly(p2,{24,20,22,17,28,14,34,14,39,16,37,20})
  poly(p4,{23,17,28,14,33,14,27,18})
  h(p5,26,30,14)
  h(p3,25,38,19) h(g4,24,39,20) h(g6,25,30,20)
  plume(26,19,ocean,t,false)
  loz(g4,26,19,2,2) dot(g6,26,18)
 end,p5)
 paint('05  Ledger',d,function()
  poly(w0,{30,35,38,33,42,42,33,45})
  poly(b1,{31,35,37,34,41,42,33,44})
  line(s6,32,36,37,34)
  line(g4,37,35,40,42) dot(g5,35,38)
  arm(26,33,29,39,36,40,plum,skin,{brace=plum})
  vert(g5,33,38,41) vert(g6,32,38,41)
  dot(g7,32,38)
 end,b4)
end
person('09_Treasurer',64,64,{heavy=true,blink=4,dips={0,1,0,-1,-1,0,0,0}},treasurer,{'Coin',{130,110,90,100,125,105,100,150}})


local function keeper(d)
 local t=d.t
 local bob=cycle(t,1,0,-1,-2,-2,-1,0,1)
 local u=d.act and cycle(t,0,4,9,13,15,15,9,5) or 0
 local dx=round(d.swing*.6)
 local layerWind=cycle(t,0,-1,-1,0,1,1,1,0)
 local x=45+dx
 local f=round(u*.3)
 paint('02  Indigo train',d,function()
  local m=layerWind
  poly(n0,{28,28,22,36,19,44,12,49+m,16,49+m,7,54+m,17,53+m,22,55,25,52,31,54,38,52,40,54,43,51,38,44,36,32,32,28})
  poly(v1,{27,31,23,38,20,46,15,49+m,19,48+m,12,53+m,18,51+m,22,54,25,51,32,53,38,50,40,52,42,51,36,41,35,32})
  poly(v2,{27,31,25,42,20,49,16,52+m,23,50,22,53,28,47,30,36})
  line(v3,26,38,22,46)
  poly(v3,{32,36,34,40,36,46,35,50,33,51,32,44,30,50})
  path(g3,{13,52+m,19,51+m,22,53,25,50,31,52,38,49,41,51})
  dots(g5,{20,51+m,26,50,30,51,34,50,38,49,28,48,35,47})
  arm(36,32,40,35-f,x,35-f,ocean,bronze)
 end,v3)
 paint('03  Robe & braid',d,function()
  torso(dusk,d)
  poly(v1,{23,27,32,27,38,31,40,39,35,38,31,40,28,38,21,40,23,33,18,34})
  poly(v3,{24,28,31,28,37,31,39,37,35,36,31,38,27,36,23,38,25,32,21,33})
  path(v4,{22,33,25,30,30,29,33,30})
  path(v2,{26,31,30,34,35,35})
  path(g5,{24,37,28,35,31,37,36,35,38,36})
  loz(g5,33,33,2,3) loz(b5,33,33,1,2) dot(g7,33,32)
  h(w2,26,37,40) h(g3,30,37,39)
  loz(g5,35,40,1,1)
  pouch(23,39)
 end,b5)
 paint('04  Cowl & silvery locks',d,function()
  profile(d,bronze,linen)
  local m=layerWind
  poly(v0,{37,21,34,18,29,21,30,25,27,29,20,30+m,22,27,17,28+m,21,22,19,20+m,12,22+m,16,17,20,16,26,13,29,12,35,14,38,17,40,20})
  poly(v2,{36,20,34,17,28,20,29,24,26,28,21,29+m,23,26,19,27+m,23,21,20,19+m,15,20+m,18,17,26,15,29,13,35,15,39,19})
  poly(v3,{16,19+m,25,15,29,13,34,15,28,16,26,18,21,18})
  path(v5,{17,18+m,25,15,29,13,34,15})
  path(v4,{22,27,24,23,24,21,27,18})
  path(g5,{26,28,28,25,28,20,33,17,39,19})
  path(w6,{27,28,29,26,29,20,33,18,37,20})
  line(g6,30,19,33,17)
  loz(g5,31,15,1,2) dot(g7,31,14)
  path(s6,{33,19,30,21,31,25,29,29,30,31})
  line(s7,30,21,30,24) dot(s7,29,28)
  dot(g6,35,24)
  dot(a6,37,25)
  line(w1,34,22,37,22)
  line(a2,34,27,36,27)
 end,v4)
 paint('05  Crook',d,function()
  local j=35-f
  local m=d.walk and -2*d.swing or 0
  local endx=x+m-2
  local sy=59-d.dy-(d.walk and abs(d.swing) or 0)-f
  path(w0,{endx,sy,x-1,j+4,x,j-15,x+3,j-20,x+8,j-20,x+11,j-17,x+11,j-14})
  path(w4,{endx+1,sy,x,j+4,x+1,j-15,x+4,j-19,x+8,j-19,x+10,j-17,x+10,j-14})
  line(w6,x+1,j-4,x+1,j-15)
  line(g6,x+2,j-17,x+5,j-20)
  h(g3,x+9,x+12,j-14)
  h(g5,x-1,x+2,j-4)
  h(g3,x-2,x+1,j+3)
  hand(x,j,bronze,true)
 end,w5)
 paint('06  Lamp & fireflies',d,function()
  local j=35-f
  local z=x+10+round(1.3*sin(phase(t)))
  line(w1,x+10,j-13,z,j-8+bob)
  with(z,j-4+bob,function()
   poly(n0,{-5,-1,-2,-4,2,-4,5,-1,4,5,2,7,-2,7,-4,5})
   h(w5,-2,2,-4)
   h(g4,-4,4,-1)
   h(g6,-4,0,-1)
   rect(g3,-3,0,3,5)
   rect(g5,-2,0,2,4)
   rect(g6,-1,0,1,4)
   vert(g7,0,1+round(bob*.5),4)
   dot(g7,1,2)
   h(g4,-2,2,6)
   dot(g6,0,7)
   dots(r4,{-3,0,3,4})
   if d.act then
    for i=0,4 do
     local ax=round(11*cos(phase(t)+i*1.3))
     local ay=round(8*sin(phase(t)+i*1.3))-(t+i)%6
     if i%2==0 then dot(g6,ax,ay) else star(g7,ax,ay,1) end
    end
   end
  end)
 end,g5)
 paint('07  Reaching hand',d,function()
  local ax,ay=34+round(u*.98),41-round(u*.53)
  arm(26,33,28+round(u*.45),40,ax,ay,dusk,bronze,{brace=dusk,wide=true})
  vert(g4,ax-3,ay-1,ay+2) h(a5,ax,ax+2,ay-1)
  if u>8 then h(a5,ax,ax+4,ay-1) dot(g7,ax+3,ay-2) end
 end,b4)
end
person('10_Lantern_Keeper',88,72,{trousers=dusk,blink=6},keeper,{'Kindle',{160,130,120,175,200,180,125,130}})


local function donkey(d)
 local t=d.t
 local walk=d.walk
 local lift=cycle(t,0,0,1,1,1,0,0,0)
 local bob=walk and cycle(t,0,-1,-1,0,0,-1,-1,0) or 0
 local x=d.act and cycle(t,0,-1,-2,-2,-1,0,0,0) or 0
 local flap=cycle(t,0,1,1,1,0,-1,-1,0)
 local function leg(u,fore,far)
  local k=(t+(fore and 0 or 2)+(far and 4 or 0))%8
  local v=walk and cycle(k,6,3,0,-3,-6,-7,-3,4) or (far and 3 or -3)
  local dy=walk and cycle(k,0,0,0,0,0,4,6,4) or 0
  local x0=u+v
  local y0=59-dy
  local u1=u+round(v*.5)+(fore and round(dy*.55) or -2)
  local v1=50-floor(dy*.5)
  capsule(u,42+bob,u1,v1,2,w0)
  capsule(u,42+bob,u1,v1,1,far and s1 or s3)
  capsule(u1,v1,x0,y0-2,1,s1)
  line(far and m2 or s4,u1,v1,x0,y0-2)
  if not far then
   line(m5,u-1,44+bob,u1-1,v1-1)
   line(m6,x0-1,y0-3,x0,y0-2)
  end
  h(n0,x0-1,x0+2,y0)
  h(far and n1 or n2,x0-1,x0+1,y0-1)
 end
 layer('01  Far hooves',function()
  leg(30,false,true) leg(57,true,true)
 end,s2)
 layer('02  Tail & coat',function()
  move(0,bob)
  path(j1,{25,33,22,34,19,39,18,44,16+flap,47})
  path(s4,{26,33,22,35,19,43,17+flap,47})
  poly(j1,{18+flap,44,14+flap,45,11+flap,50,15+flap,51,18+flap,49})
  line(j4,16+flap,45,13+flap,49)
  poly(j0,{20,37,22,34,27,31,43,32,50,30,58,28,61,32,61,41,57,45,54,44,50,46,34,46,30,44,26,46,21,42})
  poly(s3,{21,38,23,34,27,32,43,33,55,30,60,32,60,40,57,44,51,44,48,45,35,45,31,43,26,45,22,42})
  poly(m5,{21,38,24,34,29,33,33,36,31,40,27,42,23,41})
  path(m6,{21,37,24,34,30,33})
  poly(m4,{51,37,57,31,59,37,56,43,54,42})
  h(s6,35,47,44)
  line(s5,33,43,37,44)
 end,m4)
 layer('03  Near hooves',function()
  leg(26,false,false) leg(54,true,false)
 end,m3)
 layer('04  Velvet ears',function()
  move(0,bob+lift)
  poly(j0,{51,36,49,30,53,26,54,22,58,23,62,20,58,14+flap,59,10+flap,63,12+flap,66,20,69,20,71,11-flap,74,9-flap,75,13-flap,72,22,74,25,75,29,82,35,82,39,79,41,76,41,72,38,66,37,64,35,61,42,58,43,53,41})
  poly(s4,{53,35,52,31,56,26,64,22,60,15+flap,60,12+flap,63,15+flap,65,21,70,22,72,13-flap,74,11-flap,73,17-flap,71,23,73,26,74,30,81,36,81,39,77,40,73,36,66,35,63,34,60,41,57,42})
  poly(s5,{54,32,59,27,64,23,69,23,65,30,58,34,54,38})
  line(s7,56,30,62,24)
  line(p4,61,14+flap,64,20) line(p5,73,14-flap,71,20)
  poly(s6,{66,31,72,30,78,34,81,37,80,39,77,40,73,37,65,35,63,37,64,33})
  poly(m3,{76,35,80,35,81,38,79,39,77,39,74,37})
  h(n1,78,79,36) h(j1,76,79,39)
  h(s7,69,72,26) h(n0,69,72,27)
  if t~=6 then h(n0,70,71,28) dot(g7,70,27) end
  path(j1,{49,31,52,27,52,25,55,25,55,22,58,23,60,20,64,21,58,25,56,29,52,32})
  path(j4,{52,29,58,24,61,23})
  path(w2,{63,22,67,31,75,36,78,33})
  path(w6,{64,22,68,31,75,35})
  loz(g5,68,31,1,1)
  line(r3,75,34,77,32)
  path(r3,{52,33,56,39,61,41})
  loz(g2,61,42,2,2) loz(g5,61,41,1,2)
  dot(g7,61,40)
 end,m5)
 layer('05  Luggage',function()
  move(0,bob)
  poly(p0,{27,29,48,27,53,30,51,41,43,45,33,44,27,39})
  poly(p3,{28,30,48,28,52,31,50,40,43,44,34,43,28,38})
  path(g5,{28,35,32,41,43,43,50,39})
  rect(w1,25,20,44,32)
  rect(w4,26,21,43,31)
  rect(w3,26,25,43,30)
  rect(j2,24,24,45,26)
  h(w6,25,24+18,21)
  for _,xx in ipairs({28,39}) do
   vert(n1,xx,20,31) vert(n4,xx+1,21,31)
   dot(g5,xx+1,25)
   dot(n5,xx+1,30)
  end
  oval(b2,27,17,5,4) rect(b4,27,13,40,19)
  h(b6,26,39,14) h(b1,26,40,19)
  vert(w2,30,13,19) vert(g4,31,13,19)
  vert(w2,37,13,19) vert(g4,38,13,19)
  oval(b1,25,17,5,4) oval(b5,25,16,4,3)
  oval(b3,25,16,3,2) h(b6,24,26,15) dot(b5,26,16)
  poly(t2,{35,33,32,31,37,28,40,30,44,28,42,34,47,38,46,42,36,43,33,40})
  oval(t4,40,39,6,4)
  h(t6,36,40,37) h(w2,35,42,33)
  loz(r2,40,39,2,2)
  dot(g4,40,39)
  rect(w2,23,30,34,40)
  rect(w4,24,31,33,38)
  h(w6,24,31,31) h(w1,24,33,34)
  rect(n2,27,33,30,36) h(g4,28,29,34)
  h(g6,28,29,33)
  dot(w6,25,35)
  rect(j1,45,21,51,34)
  h(g4,44,52,23) h(w7,45,51,22)
  vert(w4,46,24,32)
  oval(m5,48,18,4,4) oval(m2,48,18,2,2)
  dot(m7,47,15)
 end,w5)
 layer('06  Lead rope',function()
  rope(w1,74,36+lift+bob,92+x,36+d.dy,5)
  rope(w6,74,35+lift+bob,92+x,35+d.dy,5)
 end,w6)
end
local function caravan(d)
 donkey(d)
 local t=d.t
 local u=d.swing
 local tip=d.act and cycle(t,0,2,6,8,10,10,7,2) or 0
 local function inlay(name,fn,c)
  layer(name,function() move(d.ox,d.dy) fn() end,c)
 end
 inlay('07  Travelling merchant',function()
  torso(ocean,d)
  poly(p0,{28,27,34,27,37,29,40,40,43,46,39,49,32,50,25,49,20,46,24,37})
  poly(p3,{29,28,33,28,36,29,39,40,42,46,39,48,32,49,25,48,21,46,25,37})
  poly(p2,{29,34,29,41,26,47,23,46,26,42})
  line(p5,31,39,28,47)
  path(g4,{35,29,36,39,40,47,33,48,25,47})
  h(g6,26,32,47)
  belt(35,false)
  pouch(26,39)
  scarf(honey,d)
  profile(d,skin,iron,true)
  oval(p1,31,17,8,5)
  oval(p3,31,18,7,4)
  oval(p4,30,17,6,3)
  path(p5,{25,20,28,17,32,15})
  line(p2,28,20,32,16)
  h(w1,24,39,21)
  h(g4,26,38,20)
  h(g6,27,32,20)
  loz(g3,35,18,2,3)
  loz(b6,35,18,1,2)
  dot(g7,35,17)
  plume(32,17,honey,t,false)
  h(n2,31,32,28)
  dot(w6,30,25)
  dot(g7,30,26)
  h(s4,33,34,27)
  h(a6,32,34,23)
  h(a7,36,37,24)
  h(a6,35,38,25)
  dot(a7,30,23)
 end,p4)
 inlay('08  Greeting',function()
  arm(28,32,24,36,23,36,ocean,warm)
  hand(23,36,warm,true)
  arm(36,32,39+round(u*.5),37-tip,42+u+round(tip*.23),40-tip*2,ocean,warm,{brace=ocean})
  if tip>7 then
   h(a5,43,46,39-tip*2) vert(a5,44,37-tip*2,40-tip*2)
   dot(g5,43,42-tip*2)
  end
  dot(g6,26,31)
 end,b4)
end
person('11_Caravan',128,64,{blink=4,ox=69,trousers=cedar},caravan,{'Greet',130})


-- A scavenger wearing a whelk's shell and a brass fishing hook.
local function reefsneak(t,tag)
 local walk,act=tag=='Skitter',tag=='Hook'
 local drift=walk and cycle(t,0,-1,-2,-1,0,-1,-2,-1) or cycle(t,0,0,-1,-1,-1,0,0,0)
 local lean=act and cycle(t,0,-2,-3,1,4,5,3,1) or 0
 local drop=act and cycle(t,0,0,1,1,0,-1,0,0) or 0
 local function clawleg(i)
  local far=i%2==0
  local z=(t+floor(i/2)*2+(far and 4 or 0))%8
  local u=21+i*5
  local dx=walk and cycle(z,6,3,0,-3,-6,-6,-2,4) or 0
  local dy=walk and cycle(z,0,0,0,0,0,4,5,3) or 0
  local foot=u+dx+round((i-2.5)*3)
  local x=u+round(dx*.5+(i-2.5)*2)
  local y=43+drift-round(dy*.6)+i%2
  capsule(32+lean,43+drift,x,y,2,far and n0 or v0)
  line(far and n2 or v3,31+lean,42+drift,x,y-1)
  poly(n0,{x-2,y-1,x,y-3,x+2,y-1,foot+1,54-dy,foot-1,55-dy,x-1,y+4})
  line(far and b1 or b3,x,y-1,foot,52-dy)
  line(far and q2 or b5,x-1,y,foot-1,51-dy)
  if not far then
   loz(b2,x,y,2,2)
   dot(b6,x-1,y-1)
   dot(g3,foot,53-dy)
  end
 end
 layer('01  Far legs',function()
  for i=0,4,2 do clawleg(i) end
 end,b2)
 layer('02  Whelk shell',function()
  move(lean,drift)
  poly(n0,{9,37,9,29,12,23,7,18,16,19,23,16,21,9,30,14,36,13,39,7,43,18,45,23,47,37,41,45,28,47,16,44,7,48,11,41,5,39})
  poly(v1,{10,36,11,29,14,23,10,20,17,21,24,17,23,12,30,16,36,15,39,10,42,19,44,25,44,35,40,44,27,45,18,43,10,45,14,40,8,39})
  poly(v2,{11,34,13,26,19,21,28,17,35,17,41,20,40,30,34,39,25,41,16,38})
  poly(v3,{13,33,15,26,21,21,30,18,34,18,38,21,34,24,23,24,17,29,17,34})
  path(p4,{11,20,18,20,26,16,24,13,31,16,36,15})
  path(v5,{13,29,18,23,24,20,29,19})
  path(p3,{35,21,39,16,39,12})
  path(v0,{37,21,33,20,27,21,21,25,18,30,19,36,24,39,30,38,34,34,34,29,31,26,27,26,24,29,25,33,28,34,30,32})
  path(v4,{32,21,27,22,22,25,20,29,20,33,23,36,28,37,32,34,33,31})
  path(p5,{17,30,18,36,23,40,29,40})
  path(v3,{28,28,26,30,27,32,29,31})
  dots(v5,{16,25,21,22,25,20,27,20,23,35,32,32})
  dot(p7,14,27)
  line(b1,12,34,17,39)
  line(b4,9,39,14,39)
  dots(b5,{10,39,21,42,34,36,37,20})
 end,v4)
 layer('03  Near legs',function()
  for i=1,5,2 do clawleg(i) end
 end,b4)
 layer('04  Claw & belt',function()
  move(lean,drift)
  poly(b0,{35,32,42,27,51,30,53,36,50,41,47,43,48,46,40,46,33,43,30,40})
  path(b3,{31,39,35,34,42,32,46,35})
  path(w3,{29,42,36,43,43,39,48,40})
  path(g4,{31,42,36,42,42,39,49,39})
  loz(g3,40,42,2,2)
  dot(g7,39,41)
  poly(p0,{43,34,48,36,54,40,59,37,61,36,59,41,54,44,48,41})
  path(p3,{48,36,54,42,58,40,60,37})
  h(v5,53,55,41)
 end,b3)
 layer('05  Coral mask',function()
  move(lean,drift+drop)
  poly(b0,{37,26,32,23,36,22,34,18,41,21,48,18,54,19,59,23,60,30,55,34,46,35,42,39,38,36,34,38})
  poly(b2,{38,26,34,24,39,23,37,20,43,22,50,19,54,20,58,23,59,29,54,33,45,34,41,37,41,34,36,36})
  poly(b3,{38,28,40,24,48,20,54,21,57,23,47,26,40,30})
  poly(n0,{43,27,50,26,56,23,59,24,58,32,51,35,44,32})
  poly(b5,{39,28,45,23,51,20,55,21,49,22,46,25})
  line(b6,41,25,48,21)
  line(b4,42,31,46,34)
  line(b3,47,35,54,36)
  path(q1,{59,26,61,21,63,22,60,31,56,35})
  local v=(t==4 and not act) and 1 or 0
  h(g4,47,50,28)
  h(g4,54,57,27)
  if v==0 then
   h(g7,48,50,29)
   h(g7,54,56,28)
   dot(g6,50,30) dot(g6,55,29)
  end
  line(e4,46,33,47,36) line(m6,54,34,53,37)
  line(s6,57,32,56,35)
  h(b5,42,45,28)
  dots(g6,{40,27,41,25})
  local d=cycle(t,-1,0,1,1,1,0,-1,-1)
  path(p2,{42,23,38,17,39,13,35+d,9})
  path(r5,{43,23,39,17,40,13,36+d,9})
  path(r4,{39,15,45,14,46+d,9})
  line(p6,42,14,45,13)
  dots(r7,{36+d,9,46+d,9})
 end,b5)
 layer('06  Brass hook',function()
  local armx=act and cycle(t,51,48,45,53,61,62,55,52) or 51
  local army=40+drift+(act and cycle(t,0,0,-2,-2,-1,-1,1,0) or 0)
  local a=act and cycle(t,1.26,1.43,1.52,1.54,1.55,1.55,1.41,1.32) or 1.25
  local u,v=sin(a),-cos(a)
  local function pos(k,j) return round(armx+k*u-j*v),round(army+k*v+j*u) end
  local function edge(c,p)
   for i=1,#p,2 do p[i],p[i+1]=pos(p[i],p[i+1]) end
   path(c,p)
  end
  edge(j0,{-7,-1,15,-1})
  edge(w4,{-7,0,15,0})
  edge(j1,{-7,1,15,1})
  edge(g2,{12,-2,17,-2,21,1,21,6,17,9,14,8,19,5,18,2,12,1})
  edge(g4,{12,-1,17,-1,20,1,20,6,16,8})
  edge(g6,{13,-2,16,-2,20,0,21,3})
  edge(w7,{17,0,19,2,19,4})
  edge(g4,{11,-1,11,1})
  capsule(35+lean,38+drift,armx-4,army+2,3,b0)
  capsule(35+lean,38+drift,armx-4,army+2,2,b2)
  line(b5,35+lean,36+drift,armx-4,army)
  oval(p0,armx,army,5,4)
  oval(p3,armx,army,4,3)
  h(p5,armx-3,armx,army-2)
  h(p1,armx+1,armx+5,army)
  dot(g5,armx+3,army-2)
 end,g4)
end
character('12_Reef_Hook',88,60,reefsneak,{{'Idle',8,150},{'Skitter',8,95},{'Hook',8,{110,90,120,85,75,90,90,160}}})

