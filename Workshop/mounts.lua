-- Two rulers of the tidal isles, both drawn facing the sea.
local dark={n0,n1,n2,n3,n4,n5,v5} 
local light={n1,s2,v4,s5,s6,s7,g7}
local claret={r0,r1,r2,r3,r4,r5,g5}
local sea={b0,b1,b2,b3,b4,b5,b6}
local function hoof(x,y,u,far,elk,tip)
 local d=elk and 1 or 2
 with(x,y,function()
  poly(n0,{-d,-1,-1,-3,1,-3,d+1,0,-d,0})
  h(far and n2 or n3,-d+1,d,-1)
  if elk then dot(w2,1,0) elseif not far then h(n5,0,1,-2) end
  if tip then dot(n0,d+2,0) end
 end)
end
local function leg(u,t,front,far,walk,bob,elk,gallop)
 local q=(t+(front and 0 or 2)+(far and 4 or 0))%8
 local x=(front and 67 or 38)+(far and 2 or -1)
 local m=front and 1 or -1
 -- Four beats, alternating support. Each planted hoof travels at 4 px / cel.
 local swing=cycle(q,8,4,0,-4,-8,-9,-3,5)
 local bend=cycle(q,0,0,0,1,2,4,6,4)
 local lift=cycle(q,0,0,0,0,0,4,7,5)
 if not walk then 
  swing=front and (far and 3 or -2) or (far and 3 or -4)
  bend=0 lift=0
  if elk and front then
   if far then swing=-4 else swing=8 bend=10 lift=6 end
  end
 end
 if gallop then
  if front then
   q=(t+(far and 1 or 0))%8
   swing=cycle(q,18,13,4,-5,-13,-12,-4,8)
   lift=cycle(q,5,0,0,0,3,8,12,10)
   bend=cycle(q,0,0,0,0,0,4,10,8)
  else
   q=(t+(far and 1 or 0))%8
   swing=cycle(q,-18,-12,-3,7,12,6,-3,-12)
   lift=cycle(q,6,10,12,8,3,0,0,0)
   bend=cycle(q,0,1,2,5,1,0,0,0)
  end
 end
 local hx=x+swing+(front and 1 or -1)
 local hy=83-lift
 local ax=hx-1-(lift>=4 and 1 or 0)
 local ay=hy-3
 local kx=x+(front and round(swing*.4)+bend or round(swing*.54)-4+round(bend*.25))
 local ky=68+round(bob*.35)-round(lift*.6)
 if not front then ky=ky+1 end
 if gallop and not front then
  kx=x+round(.45*swing)-cycle(q,2,4,6,3,0,1,3,4)
  ky=ky+cycle(q,-1,0,0,0,0,0,0,-1)
 end
 if gallop and front then
  ky=ky+cycle(q,-1,0,0,0,-1,-1,-2,-1)
 end
 local tx=x+(front and 0 or 2)+round(swing*.2)
 local ty=59+bob
 local c0,c1,c2,c3=u[1],u[2],u[3],u[4]
 if far then c1,c2,c3=elk and s1 or n0,u[2],u[3] end
 local d=2
 local trail=abs(kx-ax)>=(ay-ky)*.45
 if trail then
  line(c0,kx-1,ky,ax-1,ay)
  line(c0,kx+1,ky,ax+1,ay)
  line(c0,kx,ky-1,ax,ay-1)
  line(c0,kx,ky+1,ax,ay+1)
  if kx>ax then line(c0,kx+1,ky+1,ax+1,ay+1)
  else line(c0,kx-1,ky+1,ax-1,ay+1) end
  line(c1,kx,ky,ax,ay)
 end
 poly(c0,{tx-4,ty-6,tx+4,ty-6,tx+3,ty+2,kx+d,ky-1,kx+1,ky+2,ax+1,ay-2,ax+2,ay,ax+1,ay+2,ax-2,ay+1,ax-1,ay-1,kx-1,ky+2,kx-d,ky,tx-3,ty+1})
 poly(c1,{tx-3,ty-4,tx+3,ty-4,tx+2,ty+1,kx+1,ky-1,kx,ky+2,kx-1,ky-1,tx-2,ty+1})
 path(c2,{tx-1,ty+1,kx-1,ky-1,kx,ky+1,ax,ay-1,ax+1,ay})
 line(c1,kx,ky+1,ax-1,ay)
 if trail then line(c2,kx,ky,ax,ay) end
 if not far then
  line(c3,tx-2,ty+2,kx-1,ky-1)
  dot(c3,kx,ky)
  if not trail then line(c3,kx,ky+2,ax,ay-1)
  else line(c3,kx,ky,ax,ay) end
  line(c1,ax-1,ay,ax+1,ay+1)
  if elk then
   line(s3,ax-1,ay,ax+1,ay-1)
   dot(g5,kx,ky+2)
  else
   line(n5,ax-1,ay-1,ax+1,ay)
   dot(n6,ax,ay-1)
  end
 end
 hoof(hx,hy,u,far,elk,q==5 and walk)
end

local function tail(u,t,walk,elk)
 local sw=cycle(t,0,-1,-2,-2,-1,0,1,1)
 local d=walk and -4 or 0
 if elk then
  poly(s3,{34,46,26,46+sw,22,43+sw,24,49,29,52,34,51})
  poly(s6,{34,45,29,46,23,43+sw,25,48,30,50})
  path(g7,{24,44+sw,28,46,33,45})
  return
 end
 poly(n0,{37,45,31,44,26,46,23,51,20,57,16+sw,61+d,8+sw,63+d,14+sw,65+d,20+sw,63+d,17+sw,66+d,13+sw,69+d,21+sw,66+d,27,61,25,66,29,61,31,53,36,50})
 poly(n2,{34,46,29,46,26,50,23,56,19+sw,61+d,12+sw,63+d,18+sw,63+d,24,59,27,56,23,62+d,28,58,31,50})
 path(n3,{32,45,28,47,24,55,19+sw,60+d,14+sw,62+d})
 path(n4,{30,46,26,49,23,55})
 path(n3,{24,60,20+sw,64+d,15+sw,67+d})
 path(n1,{28,53,26,59,23,62})
 line(w5,22,55,20+sw,58+d)
 dot(w6,19+sw,59+d)
end
local function flank(u,elk)
 local o,sh,mid,body,lit,shine,white=table.unpack(u)
 poly(o,{29,53,30,49,33,45,37,43,46,43,50,44,60,43,68,40,74,42,77,49,75,56,72,60,68,62,64,61,56,63,49,63,43,61,39,63,35,62,31,59})
 poly(mid,{30,53,31,49,35,45,41,44,51,45,61,44,69,41,74,44,75,52,73,57,69,60,63,60,55,62,48,62,44,60,37,61,33,59})
 poly(body,{31,51,35,46,40,44,47,45,56,46,64,43,69,43,72,52,67,57,60,56,53,59,48,59,45,56,43,53,42,56,39,59,36,59,32,56})
 poly(lit,{31,52,33,48,36,45,42,44,45,46,44,49,41,49,37,50,33,53})
 path(shine,{31,50,35,46,39,45,42,45})
 path(white,{34,46,37,45,40,45})
 poly(lit,{39,54,43,52,41,55,38,57,34,56})
 path(mid,{34,60,37,60,41,58,44,54})
 line(sh,40,61,44,58)
 line(shine,33,54,33,55)
 h(lit,52,58,58) h(shine,55,57,58)
 if elk then
  dots(g7,{34,50,37,49,40,47,39,52,42,50,36,53,40,54,37,56,43,52})
  dots(s4,{34,52,36,51,40,51,37,55})
  h(s7,47,56,61)
 end
end


local function neck(u,t,dip,elk)
 local o,sh,mid,body,lit,shine,white=table.unpack(u)
 local yy=26+dip
 if not elk then
  local d=cycle(t,1,1,0,-1,-1,0,1,1)
  poly(n0,{84,yy+2,79,yy-2,73,yy-1,68,yy+1,63,yy+2,67,yy+3,61,yy+7+d,65,yy+6,60,yy+11,62,yy+10,58,42,63,40,65,46,75,37})
  poly(n2,{79,yy-1,73,yy,67,yy+2,71,yy+2,64,yy+6,68,yy+5,62,yy+10,66,yy+8,64,yy+12,75,yy+4})
  path(n4,{65,yy+2,72,yy-1,79,yy-2})
  path(n3,{66,yy+5,73,yy+1,77,yy})
  path(w6,{69,yy,74,yy-1,76,yy-1})
  h(n5,65,67,yy+5)
 end
 local j=elk and 3 or 0
 poly(o,{60,46,66,41,71,yy+6,76,yy+1,83,yy-1,86,yy+5,82,yy+10,80,yy+11,77-j,48,77-j,52,74-j,57,70,61,65,62,62,59})
 poly(mid,{61,46,67,41,71,yy+7,77,yy+1,82,yy,84,yy+6,78,yy+14,76-j,50,74-j,56,69,60,65,60,63,57,65,52})
 poly(body,{63,46,70,36+dip,74,yy+5,80,yy+2,80,yy+9,75-j,49,72-j,54,69,55,68,51,66,51})
 poly(lit,{66,43,71,yy+8,76,yy+2,80,yy+1,76,yy+8,74,yy+12,70,yy+15})
 line(shine,68,40,73,yy+6)
 line(white,71,yy+7,75,yy+3)
 poly(lit,{65,48,68,47,70,51,69,56,66,58,63,55,64,51})
 path(shine,{64,55,64,51,66,49,68,49})
 line(body,65,58,66,60)
 line(mid,70,59,72,56)
 if elk then
  poly(s6,{74,37+dip,80,yy+8,78,45,76,49,76,46,73,53,74,48,71,50})
  path(s7,{75,38+dip,78,yy+9,76,43})
  path(s6,{75,43,74,49,72,53,72,49})
  line(s7,74,41,73,46)
  path(s3,{76,yy+11,75,yy+15,72,49})
 end
end

local function antlers(t)
 -- Pale gilded antler crown. Tines branch rather than sharing one fan.
 for k=1,2 do
  local col0=k==1 and w2 or w3
  local col1=k==1 and w6 or g5
  local col2=k==1 and g5 or g7
  local function branch(p)
   for i=1,#p,2 do p[i+1]=p[i+1]+1 end
   path(col0,p)
   for i=1,#p,2 do p[i+1]=p[i+1]-1 end
   path(col1,p)
  end
  if k==1 then
   branch{84,27,85,20,82,16,82,12,85,7}
   branch{85,21,89,17,91,11}
   branch{88,18,88,14}
   branch{82,15,79,10,79,8}
   dots(col2,{85,6,91,10,78,8})
  else
   branch{82,27,80,22,74,20,68,16,65,11}
   branch{80,24,74,21,69,18,65,17,62,14}
   branch{75,21,74,15,71,11,71,6}
   branch{74,17,76,13,76,9}
   branch{80,22,79,18,80,15}
   path(col2,{72,19,76,21,80,22})
   path(col2,{70,17,66,13,65,10})
   path(col2,{72,12,71,9,71,5})
   line(w5,78,24,82,27)
   dots(col2,{76,8,62,13,80,14,65,9})
  end
 end
end
local function head(u,t,elk,blink)
 local o,sh,mid,body,lit,shine,white=table.unpack(u)
 local f=cycle(t,0,0,-1,0,0,1,0,0)
 if elk then
  antlers(t)
  poly(s2,{79,30,74,27,69,25+f,73,30+f,78,31})
  path(s7,{78,28,75,26,70,25+f})
  line(p4,73,28+f,77,30)
  poly(s3,{86,28,89,25,93,24-f,91,28,85,30})
  line(s6,89,26,92,24-f)
 else
  poly(o,{79,29,77,25,77+f,20,80+f,23,81,26,84,25,87,21,87,26,85,30})
  path(lit,{79,27,78+f,22,81,26})
  line(body,84,26,86,23)
  line(w6,77+f,21,77,24)
 end
 local mz=elk and -4 or 0
 poly(o,{78,29,80,26,85,26,88,29,89,32,95,39+mz,98,41+mz,97,45+mz,94,46+mz,90,44+mz,87,41+mz,83,39+mz,80,39+mz,77,36,77,32})
 poly(mid,{79,29,81,27,85,27,88,31,93,38+mz,97,41+mz,96,44+mz,94,45+mz,91,43+mz,88,40+mz,83,38+mz,79,37+mz,78,34})
 poly(body,{80,29,83,27,85,28,88,32,95,40+mz,92,42+mz,88,39+mz,84,37+mz,80,36+mz,79,33})
 poly(lit,{79,32,81,29,84,30,85,33,82,35+mz*.5,80,35+mz*.5})
 path(shine,{79,33,80,30,82,29})
 line(lit,87,32,93,39+mz)
 line(elk and s7 or n6,88,32,94,39+mz)
 if elk then h(g7,87,89,33) end
 h(o,84,87,31)
 if not blink then
  h(o,85,86,32) dot(g7,85,31)
 else dot(sh,85,32) end
 line(mid,82,33,84,34)
 poly(elk and n1 or n2,{93,40+mz,96,40+mz,97,41+mz,96,44+mz,94,44+mz,92,42+mz})
 h(o,94,95,41+mz) dot(elk and s3 or n4,96,41+mz)
 h(o,92,95,44+mz) dot(elk and s4 or n3,94,45+mz)
 if elk then
  poly(s4,{88,35,92,35,96,36,97,38,96,40,93,40,90,38})
  line(s7,90,34,95,36)
  h(s6,92,95,37)
  line(n0,95,36,97,37)
  h(n0,95,97,38)
  dot(n5,96,37)
  line(s2,93,40,96,40)
  h(s6,94,95,41)
  h(n1,93,95,42)
  dot(s5,88,36)
  h(n0,84,86,30)
  dot(g7,85,31)
 end
 if not elk then
  poly(n1,{76,26,80,24,84,25,89,27+f,86,27,89,30+f,84,28,81,30,80,28,76,32})
  path(n3,{76,27,80,25,84,26,86,27+f})
  h(n5,79,81,25)
  line(w6,80,25,83,25)
 else
  path(s6,{79,28,81,27,84,27})
  h(s7,81,83,27)
 end
end


local function bridle(dip,elk)
 local mz=elk and -4 or 0
 local a=elk and b2 or w2
 local b=elk and b5 or w5
 shift(0,dip)
 path(w0,{79,27,84,36+mz*.5,90,41+mz,94,38+mz})
 line(a,80,28,84,35+mz*.5)
 line(b,86,37+mz*.5,89,39+mz)
 line(g3,89,40+mz,93,37+mz)
 line(g6,91,38+mz,92,37+mz)
 loz(w1,83,35+mz*.5,2,2)
 loz(g4,83,35+mz*.5,1,1)
 dot(g7,83,34+mz*.5)
 loz(g5,90,41+mz,1,1) dot(g7,90,40+mz)
 shift(0,-dip)
 rope(w0,64,38,90,42+mz+dip,6)
 rope(b,65,38,89,42+mz+dip,5)
 path(w0,{63,43,66,46,73,50,76,50})
 path(g3,{65,44,70,47,75,49})
 dots(g6,{66,44,69,46,73,48})
 loz(w1,74,50,2,3)
 loz(g4,74,50,1,2) dot(g7,74,49) dot(elk and b4 or r3,74,50)
end
local function saddle(c,elk)
 poly(n0,{40,42,49,41,60,41,63,43,62,52,57,57,51,58,43,55,40,52})
 poly(c[2],{41,43,61,43,61,51,56,56,51,57,42,53})
 poly(c[4],{43,44,59,44,59,52,53,54,44,51})
 path(g4,{41,48,42,53,51,56,54,56,61,51})
 path(g6,{42,52,46,54,51,55})
 path(c[5],{43,48,45,51,50,52})
 loz(g4,46,50,2,2) loz(g6,46,50,1,2) dot(c[2],46,50)
 rect(w0,44,41,60,46)
 rect(w3,45,42,60,44)
 h(w5,46,60,42)
 poly(w1,{58,40,61,39,62,44,60,46,57,46})
 h(g4,59,61,40) dot(g6,59,40)
 -- Back roll
 rect(w0,38,41,46,46)
 rect(w4,39,41,45,45)
 h(w6,39,45,42)
 h(w2,39,45,45)
 vert(w1,41,41,45) dot(g4,41,43)
 vert(w1,44,41,45) dot(g5,44,42)
end
local function cape(c,t,walk,elk)
 local v=cycle(t,0,1,2,2,1,0,-1,-1)
 local z=cycle(t,1,1,0,-1,-1,-1,0,1)
 local d=walk and -4 or 0
 local aa=elk and 3 or 0
 -- Wind layered across four folds, each cloth edge following the last.
 poly(c[1],{52,26,45,25,37,28+z,31,29+z,23,28+v,14,31+v+d,6+aa,37+v+d,14+aa,36+z+d,19,38+z+d,12+aa,44+v+d,22,41+v+d,31,42+z,39,39,44,41,51,35})
 poly(c[3],{50,26,46,26,36,29+z,29,30+z,23,29+v,14,32+v+d,9+aa,35+v+d,17,34+v+d,25,36+z,17+aa,41+v+d,24,39+v+d,30,41+z,38,38,44,39,48,34})
 poly(c[5],{46,26,39,28+z,31,31+z,23,29+v,16,31+v+d,11+aa,34+v+d,22,32+v+d,29,34+z,38,32+z,34,35,30,39+z,39,36,43,33,49,31})
 poly(c[4],{32,33+z,39,32,28,37+z,22,38+v+d,24,35+z})
 path(c[6],{15+aa,32+v+d,22,30+v,32,32+z,38,30+z,43,28})
 line(c[6],34,37+z,41,33)
 path(g4,{9+aa,36+v+d,17,35+z+d,22,37+z,16+aa,42+v+d,23,40+v+d,31,41+z,39,38})
 line(g6,26,40+z,30,41+z)
 line(g5,17,31+v+d,22,29+v)
 dot(g7,23,29+v)
 if elk then
  path(c[6],{44,30,36,35,30,36+z})
  path(g6,{28,32+z,26,34+z,26,36+z,29,37+z,32,36+z})
  dot(g7,30,34+z)
 else
  loz(g4,29,35+z,3,2)
  loz(g6,29,35+z,1,3)
  dot(r2,29,35+z)
 end
end


local function tunic(c,elk)
 -- Back sleeve and a hand holding the reins.
 path(n0,{55,29,58,30,60,34,65,34,66,37,60,38,58,39,54,35})
 poly(c[2],{55,30,58,31,60,35,65,35,65,37,58,37,56,35})
 rect(a3,63,33,66,36)
 h(a6,64,66,33) dot(a7,66,34)
 poly(n0,{48,26,55,25,59,29,58,37,56,40,60,43,59,47,63,53,62,56,57,56,54,51,50,47,45,45,45,41,48,37,46,32})
 poly(c[3],{48,28,54,26,58,29,56,37,54,39,49,39,47,34})
 poly(c[5],{51,28,55,27,58,30,56,33,55,36,52,34})
 line(g5,53,29,54,36)
 line(c[2],57,31,57,34)
 rect(w1,47,37,56,40) h(w4,47,55,38)
 rect(g4,53,37,55,39) h(g6,53,55,37) dot(w2,54,38)
 poly(n3,{49,40,55,40,59,43,58,47,53,46,48,45,46,43})
 poly(n4,{52,40,56,41,59,44,55,45,51,43})
 line(n6,54,41,58,43)
 poly(n1,{46,40,50,40,53,44,50,46,46,45})
 poly(c[3],{48,39,52,40,48,44,44,46,39,45,44,42})
 path(g4,{47,40,43,43,40,45,45,45,49,42})
 dot(g7,41,44)
 poly(w1,{54,45,58,44,60,49,59,52,63,53,63,55,57,55})
 line(w4,57,48,58,52)
 line(w5,59,53,62,53)
 line(g4,54,46,58,45)
 h(g5,57,63,55)
 h(g7,61,62,55)
 line(n2,56,46,56,53)
 line(n5,55,46,56,52)
 -- Fur-edged mantle, elbow and gilded clasp
 poly(c[1],{46,26,51,24,55,25,56,29,53,33,54,35,61,36,61,39,54,39,49,36,45,34,43,30})
 poly(c[4],{46,27,50,25,54,26,53,30,51,33,55,36,59,36,59,38,53,38,49,35,45,33,44,30})
 line(c[6],46,28,47,32)
 line(c[5],48,34,51,36)
 line(c[2],49,34,52,31)
 poly(n3,{52,34,54,34,60,36,60,39,54,38})
 line(n6,53,34,59,36)
 line(g4,55,35,54,38)
 line(g5,60,35,59,39)
 rect(w1,61,35,65,38) rect(a5,61,35,64,37)
 h(a7,62,64,35) dot(a4,63,37) dot(a6,65,36)
 path(s2,{42,29,43,27,46,25,52,25,55,27,55,30,52,30,49,32,48,30,45,31,45,29,42,30})
 poly(elk and s6 or s5,{43,28,46,25,51,25,54,27,53,29,51,28,49,30,47,29,45,29})
 path(s7,{43,28,46,26,50,26,53,27})
 dots(g7,{45,27,47,26,48,28,51,27,44,29})
 loz(g2,53,29,2,2) loz(g5,53,29,1,2) dot(g7,53,28) dot(c[3],53,29)
 if elk then
  -- Pale sleeve and an asymmetric side skirt
  poly(s5,{48,31,51,30,52,33,56,35,54,38,50,36})
  path(s7,{49,31,51,33,54,35})
  line(b5,51,36,53,37)
  poly(b0,{48,40,54,40,58,43,55,44,55,51,52,55,50,50,44,48})
  poly(b3,{48,40,54,40,57,43,54,44,54,50,52,53,51,49,45,47})
  poly(b5,{49,41,54,41,56,43,51,44,47,46})
  line(b4,52,44,53,50)
  path(g5,{44,47,50,49,52,54,55,50})
  dots(g7,{50,49,52,53})
  h(b6,56,58,47)
 end
end
local function face(elk,t,blink)
 local hair=elk and w4 or w1
 local shine=elk and g5 or w4
 -- Face in profile
 poly(w0,{48,17,52,15,57,17,58,21,59,22,58,23,57,26,54,27,50,25,48,22})
 rect(elk and a5 or a4,51,18,57,24)
 rect(a6,54,18,57,21)
 h(a7,55,57,19)
 h(a6,56,58,22) dot(a7,58,22) dot(a5,55,23)
 h(a3,55,57,23)
 if not blink then vert(n0,56,20,21) else h(w1,55,56,21) end
 if elk then h(w3,55,56,19) end 
 rect(hair,47,17,52,23)
 rect(hair,48,23,51,24)
 h(hair,49,54,18)
 vert(shine,49,19,22)
 vert(a5,51,21,22) dot(a6,51,21)
 line(shine,47,20,49,18)
 if not elk then
  poly(w1,{51,23,53,22,54,23,56,23,56,24,58,24,57,27,55,29,51,26})
  h(w2,54,57,23) h(w4,53,54,24) h(w4,56,57,24)
  line(w3,52,25,54,27)
  dot(w5,55,27)
  line(w2,48,21,47,24) dot(w4,46,23)
  h(w0,54,56,19)
 else
  h(a6,54,57,24) h(a5,54,56,25) dot(r3,57,23)
  dot(g5,51,23) dot(g7,51,24)
  vert(w3,52,19,22)
  line(g4,50,19,53,18)
  h(g5,47,50,19)
  local f=cycle(t,0,1,1,1,0,0,-1,-1)
  poly(w3,{48,20,48,24,43,27,39,27+f,34,24+f,30,26+f,35,22+f,41,24+f,46,21})
  path(w6,{47,21,44,24,40,25+f,35,23+f,31,25+f})
  path(g6,{48,23,43,26,39,26+f,36,24+f})
  line(w5,42,27,37,28+f)
  dot(g7,46,24)
 end
end
local function crown(elk,t)
 if elk then
  mask(45,9,{d=w2,f=g3,y=g5,w=g7,t=b4,h=b6},[[
.........w....
......w..y..w.
...w..yy.ww.y.
.w.yy.fwywyfy.
..yywyfytwyyy.
...ffyyhtwyyy.
...dffffffyyd.
...yywwyywyy..
....ddddddd...]])
 else
  mask(45,9,{d=w2,f=g3,y=g5,w=g7,t=r3,h=r5},[[
.......w......
..w...wyw...w.
..y...fyf...y.
..fy.fyyyf.yy.
..fywyywyywyy.
...fyffhffyyd.
...dfyftfyfyd.
...yywwyywwyy.
....dddddddd..]])
 end
 if t==2 and not elk then star(g7,52,10,1) elseif t==3 then dot(g7,52,9) end
end
local function alms(t,elk)
 local c=elk and sea or claret
 local u=cycle(t,62,60,59,60,64,68,70,71,69,67,65,63)
 local v=cycle(t,36,37,39,38,34,29,25,25,28,31,34,36)
 local x=cycle(t,53,51,50,51,54,58,60,61,60,58,55,54)
 local y=cycle(t,35,36,37,36,35,34,32,33,34,34,35,35)
 poly(c[1],{48,31,51,30,x,y-2,u+1,v-2,u+2,v+1,x+1,y+3,x-2,y+3,48,35})
 poly(c[4],{49,32,51,31,x,y-1,u,v-1,u,v+1,x,y+2,x-1,y+2,49,34})
 line(c[6],49,32,x,y-1)
 line(n4,x,y,u-1,v)
 line(n6,x,y-1,u-1,v-1)
 line(n3,x,y+1,u-1,v+1)
 line(g5,u-3,v-1,u-2,v+1)
 oval(w1,u,v,2,2)
 h(a5,u-1,u+2,v) h(a7,u,u+2,v-1)
 if t==6 or t==7 or t==8 then
  h(a6,u+1,u+4,v-1)
  h(a4,u,u+3,v)
 end
end
local function shilling(t,elk)
 if t<2 then return end
 local cx=cycle(t,0,0,60,61,65,69,74,80,86,93,99,105)
 local cy=cycle(t,0,0,37,34,28,21,16,17,24,37,56,80)
 local a=cycle(t,2,2,1,0)
 oval(elk and b0 or w1,cx,cy,a+1,3)
 oval(g4,cx,cy,a,2)
 h(g6,cx-a,cx+a,cy-1)
 vert(g6,cx-a,cy-1,cy+1)
 if a>0 then vert(elk and b3 or g2,cx,cy,cy+1) end
 if t==11 then dots(g6,{101,82,108,81}) dot(g7,103,80) end
 dot(g7,cx-a,cy-1)
 if t==7 then star(g7,cx+2,cy-2,2) end
 if t==8 then star(g6,cx-3,cy-3,1) end
 if t>7 then dot(g5,cx-3,cy-5) end
end
local function royal(elk)
 local u=elk and light or dark
 local c=elk and sea or claret
 return function(t,tag)
  local gallop=tag=='Gallop'
  local walk=tag=='Walk' or gallop
  local gift=tag=='Give'
  local bob=walk and cycle(t,0,-1,-1,0,0,-1,-1,0) or 0
  local dip=walk and cycle(t,1,1,0,-1,0,0,1,1) or cycle(t,0,0,0,1,1,1,0,0)
  local rise=bob+(walk and cycle(t,0,0,-1,0,0,0,-1,0) or cycle(t,0,0,-1,-1,-1,0,0,0))
  local lean=0
  if gallop then
   bob=cycle(t,-2,-1,1,2,1,0,-1,-2)
   dip=cycle(t,2,2,1,0,-1,0,1,2)
   rise=cycle(t,-2,-2,-1,1,2,0,0,-1)
   lean=cycle(t,2,2,2,1,1,1,2,2)
  elseif gift then
   rise=cycle(t,0,0,1,1,0,-1,-1,-1,-1,0,0,0)
   lean=cycle(t,0,0,0,0,1,2,2,2,1,1,0,0)
   dip=cycle(t,0,0,0,0,1,1,2,2,2,1,1,0)
  end
  layer('01  Far legs',function()
   leg(u,t,false,true,walk,bob,elk,gallop) leg(u,t,true,true,walk,bob,elk,gallop)
  end,n3)
  layer(elk and '02  Tail' or '02  Tail & wisps',function() move(0,bob) tail(u,t,walk,elk) end,n3)
  layer('03  Near legs',function()
   leg(u,t,false,false,walk,bob,elk,gallop) leg(u,t,true,false,walk,bob,elk,gallop)
  end,n3)
  layer(elk and '04  Ivory stag' or '04  Midnight mare',function()
   move(0,bob)
   flank(u,elk) neck(u,t,dip,elk)
  end,n4)
  layer(elk and '05  Head & antlers' or '05  Head & forelock',function() move(0,bob+dip) head(u,t,elk,t==5 and not walk) end,n4)
  layer('06  Saddle & reins',function() move(0,bob) saddle(c,elk) bridle(dip,elk) end,w4)
  layer('07  Mantle',function() move(0,rise) cape(c,t,walk,elk) end,c[4])
  layer('08  Rider & boots',function() move(0,bob) tunic(c,elk) end,c[5])
  layer('09  Face & hair',function() move(lean,rise) face(elk,t,not walk and t==(elk and 6 or 4)) end,a5)
  layer('10  Crown',function() move(lean,rise) crown(elk,t) end,g5)
  layer('11  Offering hand',function() if gift then alms(t,elk) end end,a5)
  layer('12  Coin',function() if gift then shilling(t,elk) end end,g5)
 end
end
local royal_tags={{'Idle',8,150},{'Walk',8,110},{'Gallop',8,85},{'Give',12,{105,90,90,100,80,75,80,85,90,85,80,90}}}
character('01_Dawn_King',112,88,royal(false),royal_tags)
character('02_Tide_Queen',112,88,royal(true),royal_tags)

