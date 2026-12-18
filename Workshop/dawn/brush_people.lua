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

Human={capsule=capsule,boot=boot,steps=steps,torso=torso,arm=arm,hand=hand,sword=sword,heater=heater,profile=profile,scarf=scarf,pouch=pouch,belt=belt,linen=linen,iron=iron,cedar=cedar,ocean=ocean,rose=rose,honey=honey,skin=skin,warm=warm,pine=pine,plum=plum}
