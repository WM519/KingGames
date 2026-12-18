-- Aseprite brushes for the waterfront's timber and masonry.
local function salt(i,j,k)
 return ((i+217)*16807+(j+91)*1423+(k or 0)*7919)%999983+1
end
function post(x,y,X,Y,shade,seed)
 local d=shade or 0
 local r=prng(seed or salt(x,y,X))
 local width=X-x+1
 local function a(i) return j[clamp(i+d+1,1,8)] end
 rect(j0,x,y,X,Y)
 rect(a(3),x+1,y+1,X-1,Y-1)
 vert(a(5),x+1,y+1,Y-1)
 if width>5 then vert(a(4),x+2,y+1,Y-1) vert(a(2),X-1,y+1,Y-1) end
 if width>8 then vert(a(2),X-2,y+1,Y-1) end
 if y+3>=Y then return end
 for k=1,floor((Y-y)*width/38) do
  local u=r(x+1,X-1)
  local v=r(y+1,Y-2)
  local len=min(r(2,13),Y-v-1)
  local col=a(r(2,4))
  if u==x+1 then col=a(r(4,6)) elseif u>X-3 then col=a(r(1,3)) end
  vert(col,u,v,v+len)
  if width>=8 and len>=6 and (u>x+2 and u<X-2) and r(4)==1 then
   vert(a(2),u,v+1,v+4)
   vert(a(4),u-1,v+2,v+3)
   dot(a(2),u+1,v+4)
  end
 end
 if width>=6 then vert(a(6),x+1,y+1,min(y+4,Y-1)) end
 h(a(4),x+1,X-1,y+1)
end
function beam(x,y,X,Y,shade,seed)
 local d=shade or 0
 local r=prng(seed or salt(x,Y,X))
 local function a(i) return j[clamp(i+d+1,1,8)] end
 rect(j0,x,y,X,Y)
 rect(a(3),x+1,y+1,X-1,Y-1)
 h(a(5),x+1,X-1,y+1)
 if Y-y>=4 then h(a(2),x+1,X-1,Y-1) end
 if Y-y>=6 then h(a(4),x+1,X-2,y+2) end
 if X-x>6 then
  for k=1,floor((X-x)*(Y-y)/34) do
   local u=r(x+1,X-3)
   local v=r(y+1,Y-1)
   local len=min(r(3,14),X-u-1)
   local c=a(r(2,4))
   if v==y+1 then c=a(r(4,6)) elseif v==Y-1 then c=a(2) end
   h(c,u,u+len,v)
   if len>8 and v<Y-2 and r(3)==2 then
    h(a(2),u+2,u+6,v+1)
    h(a(4),u+3,u+4,v+2)
   end
  end
 end
end
function peg(x,y,bright)
 rect(j1,x-1,y-1,x+1,y+1)
 h(bright and g4 or n4,x-1,x,y-1)
 dot(bright and g6 or n6,x-1,y-1)
 dot(n3,x,y)
end
function bind(x,y,X,metal)
 if metal then
  rect(n0,x-1,y-1,X+1,y+3)
  rect(n3,x,y,X,y+2) h(n4,x,X-2,y)
  h(n5,x,x+2,y) h(n2,x,X,y+2)
  dots(n6,{x+1,y+1,X-1,y+1})
 else
  for k=0,1 do
   line(w1,x-1,y+k*2+1,X+1,y+k*2)
   line(w5,x-1,y+k*2,X+1,y+k*2-1)
   h(w7,x,x+2,y+k*2)
   line(w3,X-2,y+k*2-1,X,y+k*2-1)
  end
  line(w2,x+2,y-1,x+4,y+3)
  line(w6,x+1,y-1,x+3,y+3)
 end
end
function brace(x,y,X,Y,radius,shade)
 local dx,dy=X-x,Y-y
 local run=abs(dx)>abs(dy)
 local r=radius or 3
 local v=shade or 0
 local a=prng(salt(x,Y,y))
 local l=dx*dy>0 and -1 or 1
 for k=-r,r do
  local u=k*l
  local z=run and k or u
  local p=run and 0 or z
  local f=run and z or 0
  local j0=abs(k)==r and 1 or k==-r+1 and 6 or k==r-1 and 3 or 4
  if j0>1 then j0=clamp(j0+v,2,8) end
  line(j[j0],x+p,y+f,X+p,Y+f)
  if abs(k)<r and r>2 and a(3)~=1 then
   local q=a(8,65)*.01
   local e=q+.22
   line(j[clamp(j0+a(-1,1),2,8)],x+p+q*dx,y+f+q*dy,x+p+e*dx,y+f+e*dy)
  end
 end
end
function boards(x,y,X,Y,size,shade,wide)
 local r=prng(salt(x,y,X))
 local r0=shade or 0
 if wide then
  local v=y
  while v<=Y do
   local e=min(v+size-1,Y)
   if e-v>=2 then beam(x,v,X,e,r0+r(-1,0))
   else rect(j1,x,v,X,e) end
   v=e+1
  end
 else
  local u=x
  while u<=X do
   local e=min(u+size-1,X)
   if e-u>=2 then post(u,y,e,Y,r0+r(-1,0))
   else rect(j1,u,y,e,Y) end
   u=e+1
  end
 end
end

function brick(x,y,X,Y,light,seed,pal)
 local a=prng(seed or salt(x,y,Y))
 local b=pal or m
 local function c(n) return b[clamp(light+n+1,1,8)] end
 if X-x<=2 or Y-y<=1 then rect(c(0),x,y,X,Y) return end
 rect(c(0),x,y,X,Y)
 h(c(-1),x+1,X,Y)
 vert(c(-1),X,y+1,Y)
 local u=a(x+1,max(x+1,X-2))
 h(c(1),x+1,u,y)
 if a(3)~=1 then vert(c(1),x,y+1,Y-1) end
 if light>2 and a(3)==2 then h(c(2),x+1,min(X-1,x+3),y) end
 if a(3)==1 then dot(c(-2),x,y) else dot(c(-1),x,y) end
 if a(2)==1 then dot(c(-2),X,Y) end
 if X-x>=5 and Y-y>=4 then
  local i,j=a(x+2,X-2),a(y+1,Y-2)
  if a(3)~=1 then
   h(c(-1),i,min(i+a(0,3),X-1),j)
   if a(4)==1 then dot(c(-1),i-1,j+1) end
   if a(6)==1 then dot(c(1),i,j+1) end
  end
  if a(3)==2 then dot(c(1),x+1,Y-2) end
 end
end
function stone(x,y,X,Y,size,light,seed,shading)
 local r=prng(seed or salt(x,y,X))
 local q=light or 3
 local n=0
 local yy=y
 rect(m0,x,y,X,Y)
 while yy<=Y do
  n=n+1
  local v=yy+size-1
  if Y-v<size*.5 then v=Y end
  local xx=x
  while xx<X do
   local u=min(X,xx+r(size+1,2*size+2))
   if xx==x and n%2==0 then u=min(X,x+size) end
   if X-u<5 then u=X end
   local d=r(1,12)
   local a=q+(d<=3 and -1 or d>=11 and 1 or 0)
   if shading then a=a+shading(xx,yy,u,v) end
   local mat=r(1,5)==2 and s or m
   if a<3 and r(1,4)==1 then mat=e a=a+1 end
   brick(xx,yy,u-1,v-1,a,r(999999),mat)
   if r(2)==1 then h(mat[clamp(a-1,1,8)],xx+1,u-1,v) end
   xx=u+1
  end
  yy=v+1
 end
end
function coping(x,y,X,wide,shade)
 local r=prng(salt(x,y,X))
 local w=wide or 5
 local d=shade or 0
 rect(m0,x,y,X,y+w)
 local u=x+1
 while u<X do
  local E=min(X-1,u+r(8,17))
  if X-E<=5 then E=X-1 end
  brick(u,y,E,y+w-1,4+d,r(99999))
  u=E+2
 end
 h(m1,x+1,X-1,y+w)
end
function platform(x,y,X,ww,hh)
 for u=x+5,X-4,ww do
  post(u-3,y,u+3,y+hh,-1)
  peg(u,y+hh-3)
 end
 beam(x,y,X,y+6)
 h(w6,x+1,x+8,y+1)
end
function stair(x,y,X,levels)
 for k=0,levels-1 do
  local sx=x-k*3
  local sy=y+k*4
  local ex=X+k*3
  coping(sx,sy,ex,3,-1)
  h(m6,sx+1,sx+floor((ex-sx)/3),sy)
  h(m1,sx+1,ex-1,sy+3)
 end
end
function finial(x,y,rad)
 local r=rad or 2
 vert(j1,x-1,y,y+7)
 vert(w5,x,y,y+7)
 vert(w2,x+1,y,y+7)
 loz(g1,x,y,r+1,r+2)
 loz(g4,x,y,r,r+1)
 loz(g6,x-1,y-1,1,1)
 dot(g7,x-1,y-2)
 h(g2,x-r,x+r,y+r+2)
 h(g5,x-r,x+1,y+r+2)
end


-- Curved eaves and slate. Slates overlap on alternating, hand-broken courses.
roof_pine={b0,b1,b2,b3,b4,b5,b6,b7}
roof_blue={q0,q1,q2,q3,q4,q5,q6,q7}
roof_red={j1,w2,w3,w4,r4,r5,r6,a6}
roof_thatch={t0,t1,t2,t3,t4,t5,t6,t7}
roof_moss={l0,l1,l2,l3,l4,l5,l6,l7}
function roof(ll,rr,yt,L,R,Y,mat,seed,sag)
 local r=prng(seed or salt(ll,yt,R))
 local c=mat or roof_blue
 local thatch=(mat==roof_thatch)
 local height=Y-yt
 local ba=(ll+rr)/2
 local function edge(y)
  local p=clamp((y-yt)/height,0,1)
  local f=.76*p+.16*p^3+.08*p^12
  if sag==false then f=p end
  return round(ll+(L-ll)*f),round(rr+(R-rr)*f)
 end
 local function tone(x,y)
  local l,h=edge(y)
  local q=(x-l)/max(1,h-l)
  local v=math.floor(cos(x*.5)*.12+sin(y*.35)*.3+q*1.6+.15)
  if q<.045 then return 5 end
  if q<.19 then return 4 end
  if q<.38 then return 3.5 end
  if q<.58 then return 3 end
  if q<.72 then return 2.5 end
  if q<.9 then return 2 end
  return 1
 end
 local function step(v) return c[clamp(floor(v+1),1,8)] end
 for y=yt,Y do
  local x,U=edge(y)
  h(c[1],x-1,U+1,y)
  for a=x,U do dot(step(tone(a,y)),a,y) end
 end
 local course=0
 local y=Y
 while y>=yt do
  course=course+1
  local delta=thatch and 7 or (y-yt<=height*.22 and 3 or 5)
  if height<27 and not thatch then delta=4 end
  local a,b=edge(y)
  local xx=a-r(0,4)
  while xx<=b do
   local width=thatch and r(2,5) or r(5,9)
   local t=(max(a,xx)+min(xx+width,b))/2
   local base=tone(t,y)
   local tint=r(1,14)
   local m=base+(tint<=2 and -1 or tint>=13 and 1 or 0)
   local down=(r(4)==1 and -1 or 0)
   for k=0,delta-1 do
    local L1,R1=edge(y-k)
    local ratio=(R1-L1+1)/(b-a+1)
    local x1=L1+round((xx-a)*ratio)
    local x2=L1+round((xx+width-a)*ratio)-1
    local z=y-k
    if z>=yt then
     local p=max(L1,x1)
     local e=min(R1,x2)
     if e>=p then
      local v=m
      if thatch then
       if k==0 then v=v-1 elseif k==delta-1 then v=v-.5 end
       h(step(v),p,e,z)
       if r(3)==1 then dot(step(v+1),p,z) end
       if k<=1 then dot(step(v-1),e,z) end
      else
       if k==0 and down==0 then
        h(step(m-1.25),p,e,z)
        if e-p>=4 then h(step(m),p+1,e-2,z) end
       elseif k==-down and k~=0 then
        h(step(m-1.5),p,e,z)
       else
        if k==1-down then v=v+.5 end
        if k==delta-1 then v=v-.55 end
        h(step(v),p,e,z)
        if k<delta-1 then dot(step(m-1),e,z) end
        if k==1-down and p+1<e then
         h(step(m+1),p+1,min(e-1,p+r(1,4)),z)
        end
        if tint==14 and k==2 and p+2<e then h(step(m+1),p+1,p+2,z) end
       end
      end
     end
    end
   end
   xx=xx+width
  end
  y=y-delta
 end
 if thatch then
  for y=yt,Y do
   local a,U=edge(y)
   for i=1,floor((U-a)/16) do
    local x=r(a,U)
    local t=round((x-ba)*.03)
    local v=tone(x,y)+(r(3)==1 and -1 or 1)
    local dy=min(y-yt,r(2,6))
    if (x-2>a and x+2<U) then line(step(v),x,y,x-t,y-dy) end
   end
  end
 end
 -- Stitched copper ridge. Keep a dark silhouette on the leeward side.
 for y=yt,Y do
  local a,U=edge(y)
  local al,Ur=edge(y-1)
  h(c[1],a-1,max(al-1,a-1),y)
  h(c[1],min(Ur+1,U+1),U+1,y)
  h(step(r(4,6)),a,max(a,al),y)
  if y%7==0 then dot(step(3),a,y) end
  if U-a>5 then h(step(1),min(U,Ur),U,y) end
  if y<yt+4 then h(step(4),a,min(a+2,U),y) end
 end
 if rr-ll>=7 then
  h(c[1],ll-1,rr+1,yt-1)
  h(step(5),ll,rr,yt)
  h(step(3),ll,rr,yt+1)
  for i=ll+2,rr,6 do
   vert(step(2),i,yt,yt+1)
   h(step(6),i-2,i-1,yt)
  end
 end
 if thatch then
  for u=L+1,R-1 do
   local e=r(1,4)
   vert(t1,u,Y+1,Y+e)
   local cc=step(tone(u,Y))
   vert(cc,u,Y,Y+e-1)
  end
 else
  h(c[1],L-1,R+1,Y+1)
  h(c[2],L+1,R,Y+2)
  h(c[4],L+1,L+floor((R-L)*.6),Y+1)
  h(c[6],L+1,L+floor((R-L)*.14),Y+1)
 end
end
function crownroof(cx,y,half,Y,mat)
 roof(cx-1,cx+1,y,cx-half,cx+half,Y,mat or roof_blue)
 finial(cx,y-2,2)
end
function banner(x,y,length,width,t,c,sign,wind)
 c=c or r
 local f=wind or 1
 local function hem(d)
  return round(1.1+1.4*sin(d*.26-phase(t))*min(1,d/10)+d/length*2.0)
 end
 for i=1,length do
  local xx=x-i*f
  local v=y+hem(i)
  local gap=round((i-length*.67)*.68)
  local z=sin(i*.26-phase(t)+1.3)
  local band=clamp(round(3.5+z),2,5)
  for j=0,width do
   if i<=length*.67 or abs(j-width*.5)>gap then
    local c0=c[band+1]
    if j<2 then c0=c[band+2] end
    if j==width-1 then c0=g4 end
    if j==0 or j==width then c0=c[2] end
    if j==1 and sign then c0=g5 end
    if sign and i<4 then c0=g4 end
    if abs(i-floor(length*.35))*.75+abs(j-width*.5)<(width*.32) then c0=g5 end
    if sign and abs(i-floor(length*.35))+abs(j-width*.5)<=1.8 then c0=c[2] end
    if i>length*.7 and abs(j-width*.5)<=gap+1 then c0=c[2] end
    dot(c0,xx,v+j)
   end
  end
 end
 vert(g2,x-1,y+1,y+width)
 dots(g6,{x-1,y+1,x-1,y+width})
end
function pole(x,y,Y)
 vert(j1,x-1,y,Y) vert(w5,x,y,Y) vert(j2,x+1,y,Y)
 vert(w7,x,y+1,y+5)
 finial(x,y-1,1)
end
function drape(x,y,wid,len,colour,crest)
 local c=colour or r
 local m=wid//2
 for i=-m,m do
  local bottom=y+len-round(abs(i)*.8)
  local band=round(4+sin(i*.55)-i/wid)
  vert(c[band],x+i,y,bottom)
  if abs(i)==m then vert(c[1],x+i,y,bottom) end
  if abs(i)==m-1 then vert(g3,x+i,y,bottom-1) end
  vert(g4,x+i,bottom-2,bottom-1)
  dot(c[1],x+i,bottom)
 end
 h(g3,x-m,x+m,y) h(g6,x-m+1,x+2,y) h(c[2],x-m+2,x+m-2,y+1)
 if crest then
  local cy=y+round(len*.43)
  loz(g5,x,cy,m-3,2)
  loz(g5,x,cy,3,m-1)
  loz(c[3],x,cy,1,2)
  dots(g6,{x,cy-m+1,x-m+3,cy,x-1,cy-2})
 end
end


function foliage(x,y,rx,ry,seed,d,pal)
 local r=prng(seed or salt(x,y,ry))
 local c=pal or l
 local function clr(i) return c[clamp(i+(d or 0)+1,1,8)] end
 oval(clr(1),x,y,max(1,rx-2),max(1,ry-1))
 for level=0,2 do
  for i=1,round(rx*ry/6)+5 do
   local a=r(-rx+1,rx-1)
   local limit=max(0,round(ry*math.sqrt(max(0,1-a*a/rx/rx)))-1)
   local v=r(-limit,limit)
   local w=r(1,min(4,rx))
   local X,Y=x+a,y+v
   local b=clamp(round(2.9-a/rx-1.7*v/ry),1,5)
   if level==0 then
    oval(clr(1),X,Y,w,1)
   elseif level==1 and b>=2 then
    oval(clr(b-1),X,Y,w,r(1,2))
    if b>2 then h(clr(b),X-w+1,X+1,Y-1) end
   elseif b>=3 then
    h(clr(b),X-1,X+1,Y)
    line(clr(b+1),X-1,Y-1,X,Y)
    dot(clr(b),X+2,Y-1)
    if b>=5 then dot(clr(6),X-1,Y) end
   end
  end
 end
end
function ivy(x,y,len,seed,shade)
 local r=prng(seed or salt(x,y,len))
 local p=x
 local function c(i) return l[clamp(i+(shade or 0)+1,1,8)] end
 for j=0,len do
  local q=p
  if j%3==0 then p=q+r(-1,1) end
  line(c(1),q,y+j-1,p,y+j)
  if j%2==0 and r(5)>1 then
   local z=r(2)==1 and -1 or 1
   local v=r(2,min(5,3+floor((len-j)/5)))
   local w=r(1,2)
   line(c(v-1),p,y+j,p+z*w,y+j+1)
   line(c(v),p+z,y+j-1,p+z*w,y+j)
   dot(c(v+1),p+z*w,y+j-1)
  end
 end
end
function grass(x,y,spread,height,seed,pal)
 local r=prng(seed or salt(x,y,spread))
 local c=pal or l
 for k=0,1 do
  for j=1,spread*2 do
   local a=x+r(-spread,spread)
   local z=r(-3,3)
   local q=round(height*(1-.43*abs(a-x)/spread))
   local height=r(1,max(q,1))
   local v=k==0 and r(1,3) or r(3,6)
   line(c[v],a,y,a+z,y-height+1)
   if height>3 and k==1 then dot(c[min(8,v+2)],a+z,y-height+1) end
  end
 end
end
function rock(x,y,sz,shade)
 local q=shade or 0
 local function c(k) return m[clamp(k+q+1,1,8)] end
 local w=sz
 local t=round(w*.87)
 poly(m0,{x-w,y,x-w+1,y-t+1,x,y-t,x+w-1,y-t+1,x+w,y})
 poly(c(2),{x-w+1,y-1,x-w+2,y-t+1,x,y-t+1,x+w-2,y-t+1,x+w-1,y-1})
 h(c(4),x-w+2,x+1,y-t+1)
 if sz>3 then h(c(3),x-w+1,x-1,y-t+2) dot(c(5),x-2,y-t+1) end
end
function sillgarden(x,y,X,seed)
 local r=prng(seed or salt(x,y,X))
 h(e0,x+3,X-3,y)
 for k=1,round((X-x)/8) do
  local u=r(x+2,X-2)
  if r(3)<=2 then rock(u,y,r(2,4),r(-1,0)) else grass(u,y,r(2,4),r(3,7),r(99999)) end
 end
 for k=1,floor((X-x)/20) do
  local u=r(x+1,X-2)
  local j=r(4,6)
  vert(l3,u,y-j,y-1)
  dot(l5,u-1,y-j+1) dot(l4,u+1,y-j+2)
  h(r(3)==1 and r7 or g6,u-1,u+1,y-j)
  dot(g4,u,y-j-1)
 end
end
function flame(x,y,sz,t)
 local function c(a,b)
  local f=sz/12
  return round(x+a*f),round(y+b*f)
 end
 local function fire(col,pts)
  for i=1,#pts,2 do pts[i],pts[i+1]=c(pts[i],pts[i+1]) end
  poly(col,pts)
 end
 local k=cycle(t,-2,-1,1,2,2,0,-1,-2)
 local d=cycle(t,1,2,1,-1,0,2,0,-1)
 local a=cycle(t,0,-2,-1,1,2,0,1,2)
 fire(r3,{-4,-2,-5,-6+a,-3,-4,-1,-8,k,-12-d,k+2,-8,2,-5,4,-7-a,5,-4,4,-1,2,0,-3,0})
 fire(g3,{-4,-2,-4,-5+a,-2,-4,-1,-7,k,-10-d,1,-7,1,-3,4,-6-a,3,-2,1,-1,-3,-1})
 fire(g5,{-3,-1,-2,-4+a,-1,-3,k*.25,-7-d,1,-4,2,-5-a,2,-1})
 fire(g7,{-1,0,-1,-2,0,-5-d,1,-2,1,0})
end
function torch(x,y,t)
 with(x,y,function()
  line(j1,0,0,0,11)
  line(w5,-1,0,-1,10)
  rect(n1,-2,4,2,6)
  h(n4,-1,1,4)
  poly(n0,{-5,-2,5,-2,2,2,-2,2})
  h(g3,-4,4,-1)
  h(g5,-4,-1,-1)
  dot(g5,0,2)
  flame(0,-2,11,t)
  if t%4<=2 then dot(g5,-1+t%3,-14-t%4) end
 end)
end
function lamp(x,y,t)
 with(x,y,function()
  poly(j0,{-4,-3,-2,-5,2,-5,4,-3,3,4,0,6,-3,4})
  h(g2,-3,3,-3) h(g5,-3,-1,-3)
  rect(g3,-2,-2,2,3)
  rect(g5,-1,-2,1,2)
  h(g6,-1,1,1)
  vert(g7,0,cycle(t,-1,0,0,-1,-1,0,-1,-1),2)
  h(w5,-2,2,4) dot(g6,0,5)
 end)
end
function torchrack(x,y)
 post(x-2,y,x+2,y+24)
 bind(x-2,y+8,x+2,true)
end
function ladder(x,y,Y,wid)
 local e=x+(wid or 11)
 local j=(Y-y)//6
 post(x,y,x+3,Y)
 post(e-3,y,e,Y,-1)
 for i=0,j-1 do
  local sy=y+3+i*6
  h(j1,x+2,e-1,sy+1)
  h(w4,x+2,e-1,sy)
  h(w6,x+3,e-3,sy-1)
  dots(j2,{x+2,sy,e-2,sy})
 end
end


function cask(x,y,sz,light)
 local r=sz or 10
 local d=light or 0
 local function c(n) return j[clamp(n+d+1,1,8)] end
 local ht=round(r*2.55)
 with(x,y,function()
  for a=-ht,0 do
   local q=round(r*(1-.17*((a+ht*.5)/(ht*.5))^2))
   h(j0,-q,q,a)
   local list={2,4,5,4,3,2,2}
   for i=-q+1,q-1 do
    local f=(i+q)*6.5/(q*2)
    local n=list[clamp(floor(f)+1,1,7)]
    if f%1<.24 then n=n-2 end
    dot(c(n),i,a)
   end
  end
  oval(j1,0,-ht,r-1,2)
  oval(c(3),0,-ht,max(r-2,2),1)
  h(c(6),-r+2,-1,-ht+1)
  h(j0,-r+2,r-2,0)
  for _,a in ipairs({-ht+3,-4}) do
   h(n1,-r+1,r-1,a-1)
   rect(n2,-r+1,a,r-1,a+1)
   h(n4,-r+1,1,a)
   h(n5,-r+2,-r+4,a) dot(n6,-r+3,a+1)
   dot(n4,r-3,a+1)
   h(j1,-r+1,r-1,a+2)
  end
 end)
end
function crate(x,y,sz)
 local r=sz or 20
 boards(x+2,y-r+2,x+r-2,y-2,5,-1,true)
 brace(x+2,y-2,x+r-2,y-r+2,2,1)
 beam(x,y-r,x+r,y-r+4,1)
 beam(x,y-4,x+r,y)
 post(x,y-r,x+4,y,0)
 post(x+r-4,y-r,x+r,y,0)
 for _,u in ipairs({x+2,x+r-2}) do peg(u,y-r+2) peg(u,y-2) end
end
function smoke(x,y,t,span,pal)
 local c=pal or e
 for i=0,4 do
  local age=(i+t/8)%5
  local v=round(y-span*age/5)
  local u=round(x-(age^1.5)*1.9+sin(age*2)*1.6)
  local q=min(6,round(1+age*2))
  if age>3.3 then q=round(q*(5-age)/1.7) end
  local tone=clamp(round(4+age*.55),3,7)
  if q>0 then
   oval(c[tone],u,v,q,round(q*.7))
   oval(c[tone+1],u-q+1,v-2,max(1,q-2),max(1,q-2))
   if q>3 then oval(c[tone],u+q-1,v+1,q-2,q-2) end
  end
 end
end
function sparks(x,y,t,width,height,seed)
 local g=prng(seed or salt(x,y,19))
 for i=0,9 do
  local p=(g(1,8)+t)%8/8
  local xx=round(x+g(-width,width)+sin(i+p*5)*3-p*4)
  local yy=round(y-g(2,5)-p*(height+g(-5,3)))
  if p<.84 then
   dot(p<.5 and g5 or r5,xx,yy)
   if p<.35 and i%3==1 then dot(g6,xx,yy+1) end
  end
 end
end


-- Plastered facades. Columns are placed after the braces to cap the joints.
function limewash(x,y,X,Y,shade,seed)
 local r=prng(seed or salt(x,y,341))
 local function p(i) return m[clamp(i+(shade or 0)+1,1,8)] end
 rect(p(5),x,y,X,Y)
 rect(p(4),x,y,X,y+4)
 vert(p(4),x,y+2,Y) vert(p(4),X,y,Y)
 for i=0,floor((X-x)*(Y-y)/100) do
  local u=r(x+2,X-2)
  local v=r(y+1,Y-1)
  local c=p(r(3)==1 and 6 or 4)
  h(c,u,min(X,u+r(1,4)),v)
  if r(3)==2 then h(c,u-1,u+1,v+1) end
 end
 for i=0,floor((X-x)/17) do
  local u=r(x+2,X-5)
  local v=r(y+1,Y-2)
  if r(2)==1 then
   h(p(3),u,u+3,v+1)
   h(p(4),u,u+3,v)
   h(p(4),u-2,u+1,v-1)
  end
 end
end
function timberhouse(x,y,X,Y,panels,shade)
 local n=panels or 3
 local w=(X-x)/n
 limewash(x,y,X,Y,shade)
 for i=0,n-1 do
  local u,v=x+round(i*w),x+round((i+1)*w)
  if i==0 or i==n-1 then
   if i==0 then brace(u+3,y+3,v-1,Y-6,4,-1) else brace(v-3,y+3,u+3,Y-6,4,-1) end
  end
 end
 for i=0,n do
  local u=x+round(i*w)
  post(u-3,y,u+3,Y,i==0 and 1 or i==n and -1 or 0)
 end
 beam(x-4,y-1,X+4,y+5,-1)
 beam(x-4,Y-4,X+4,Y)
 for i=0,n do
  local u=x+round(i*w)
  peg(u,Y-2)
 end
end
function gable(cx,yt,w,Y,border,plaster)
 local x,X=cx-w,cx+w
 poly(j1,{x,Y,cx,yt,X,Y})
 poly(plaster or m5,{x+4,Y,cx,yt+4,X-4,Y})
 local thirds=floor(w/2)
 for _,u in ipairs({cx-thirds,cx,cx+thirds}) do
  local v=yt+round(abs(u-cx)*(Y-yt)/w)
  post(u-2,v+3,u+2,Y,-1)
 end
 beam(x-4,Y-3,X+4,Y+2)
 brace(x-4,Y+1,cx,yt-2,4,0)
 brace(cx,yt-2,X+4,Y+1,4,-1)
 brace(x-6,Y,cx,yt-5,2,1)
 brace(cx,yt-5,X+6,Y,2,0)
 if border then
  line(border,x-6,Y-2,cx,yt-7)
  line(border,cx,yt-7,X+6,Y-2)
 end
 for _,k in ipairs({-1,1}) do
  local xx=cx+k*(w+3)
  rect(w1,xx-2,Y-1,xx+2,Y+3) h(w5,xx-2,xx+2,Y-1)
  peg(xx,Y+1,true)
 end
 loz(j0,cx,yt-2,4,5) loz(w5,cx,yt-2,3,4) loz(g4,cx,yt-2,2,2) dot(g6,cx-1,yt-3)
end
function arch(c,x,y,w,Y,shape)
 local ht=shape or w
 for j=-ht,0 do
  local span=round(w*math.sqrt(max(0,1-(j/(ht+.28))^2)))
  h(c,x-span,x+span,y+j)
 end
 rect(c,x-w,y,x+w,Y)
end
function rim(x,y,rad,Y,wide)
 local br=wide or 5
 for _,q in ipairs({-1,1}) do
  local u=x+q*rad
  for j=y,Y,8 do
   local v=min(Y,j+7)
   brick(min(u,u+q*br),j,max(u,u+q*br),v,(q==-1 and 5 or 4)-floor((j%3)*.5))
  end
 end
 local num=2*max(3,round(rad/5))+1
 local function ring(a,l)
  return round(x+l*cos(a)),round(y-l*sin(a))
 end
 local function wedge(a,b,r1,r2,c)
  local x1,y1=ring(a,r1) local x2,y2=ring(a,r2)
  local x3,y3=ring(b,r2) local x4,y4=ring(b,r1)
  poly(c,{x1,y1,x2,y2,x3,y3,x4,y4})
  line(m1,x1,y1,x2,y2)
  line(m2,x1,y1,x4,y4)
  if r2-r1>3 then line(m6,x2,y2,x3,y3) end
 end
 for j=0,num-1 do
  local a=pi*j/num
  local b=pi*(j+1)/num
  local key=(j==num//2)
  wedge(a,b,key and rad-2 or rad,rad+br+(key and 2 or 0),key and m6 or j%2==0 and m4 or m5)
 end
end
function window(x,y,hw,ht,kind,bars)
 local w=hw or 7
 local Y=y+ht
 local lit=kind~='dark'
 local function opening(c,r,v)
  if kind=='square' then rect(c,x-r,y-w+v,x+r,Y-v)
  else arch(c,x,y,r,Y-v) end
 end
 opening(j0,w+2,-1)
 opening(w3,w+1,0)
 opening(j0,w,1)
 opening(lit and g2 or n1,w-1,2)
 if lit then
  rect(g4,x-w+2,y,x+w-2,Y-3)
  h(g3,x-w+2,x+w-2,Y-3)
  if w>4 then
   rect(g5,x-w+3,y-2,x-1,Y-5)
   rect(g6,x+1,y,x+w-3,Y-5)
   h(g7,x+1,x+w-3,y+1)
   h(g5,x-w+2,x-1,y+1)
  end
 else
  vert(n2,x-w+1,y,Y-3)
  h(n3,x-w+2,x+w-2,Y-2)
 end
 if w>=5 and bars~=false then
  vert(j1,x,y-w+1,Y-2)
  vert(w4,x-1,y-w+2,Y-2)
  h(j1,x-w+1,x+w-1,y+2)
  h(w4,x-w+1,x+w-1,y+3)
  if ht>=15 then h(j2,x-w+1,x+w-1,y+10) end
 end
 if w>=8 and bars==true then
  for _,d in ipairs({-1,1}) do vert(j2,x+d*4,y-w+4,Y-2) end
 end
 if w>=5 then
  beam(x-w-3,Y-1,x+w+3,Y+2)
  h(w6,x-w-2,x-1,Y)
 else
  h(m2,x-w-2,x+w+2,Y+1)
  h(m6,x-w-1,x+w+1,Y)
 end
end
function doorway(x,y,w,Y,style)
 arch(n0,x,y,w+3,Y)
 arch(j1,x,y,w+1,Y)
 arch(j0,x,y,w,Y)
 if style=='open' then
  arch(e0,x,y,w-1,Y)
  rect(j0,x-w+1,y+6,x+w-2,Y)
  rect(w1,x-w+3,Y-4,x+w-4,Y)
  h(w2,x-w+3,x+w-5,Y-4)
 else
  arch(j3,x,y,w-1,Y)
  for i=-w+1,w-1,4 do
   local v=y-floor(math.sqrt(max(0,(w-1)^2-i^2)))
   vert(j1,x+i,v,Y)
   vert(j4,x+i+1,v+1,Y-1)
  end
  if w>=13 then
   vert(j0,x,y-w+2,Y)
   vert(w5,x-1,y-w+2,Y-1)
  end
  for _,j in ipairs({y+3,Y-6}) do
   h(n1,x-w,x+w,j) h(n2,x-w,x+w,j+1)
   h(n3,x-w+1,x+w-1,j)
   for i=-w+2,w-2,5 do dot(n5,x+i,j) end
  end
  for _,k in ipairs({-1,1}) do
   local u=x+3*k
   if w<12 and k==-1 then break end
   local v=(Y+y)//2-1
   oval(w1,u,v,2,3)
   oval(g4,u,v,2,2)
   oval(w2,u,v,1,1)
   dot(g7,u-1,v-1)
  end
  if w<12 then loz(g4,x+floor(w*.5),y+10,1,2) dot(g6,x+floor(w*.5),y+9) end
 end
 if style=='stone' then rim(x,y,w+1,Y,4)
 else
  for _,k in ipairs({-1,1}) do
   local u=x+k*(w+1)
   post(u-1,y,u+1,Y)
  end
  for j=0,16 do
   local a=j*pi/16
   dot(w6,x+round((w+2)*cos(a)),y-round((w+2)*sin(a)))
  end
 end
end


function bullseye(x,y,r)
 brace(x-9,y+r+7,x-1,y,2,0)
 brace(x+9,y+r+7,x+1,y,2,-1)
 oval(j0,x,y,r+1,r+1)
 oval(t4,x,y,r,r)
 oval(t6,x,y,r-1,r-1)
 oval(r3,x,y,r-2,r-2)
 oval(s6,x,y,r-4,r-4)
 oval(r4,x,y,r-6,r-6)
 if r>9 then oval(s7,x,y,r-8,r-8) end
 oval(g4,x,y,2,2)
 dot(g6,x,y)
 line(t7,x-r+2,y-3,x-r+5,y-r+4)
end
function displaybow(x,y,c,right)
 local u=right and 1 or -1
 with(x,y,function()
  vert(s4,0,-13,13)
  for j=-1,1,2 do
   local p={1*u,13*j,0,11*j,4*u,8*j,6*u,4*j,6*u,0}
   path(j0,p)
   for a=1,#p,2 do p[a]=p[a]+u end
   path(c,p)
   dot(g6,3*u,11*j) dot(w7,6*u,6*j)
  end
  rect(j2,min(5*u,7*u),-2,max(5*u,7*u),2)
  dot(g5,6*u,-2) dot(g4,6*u,2)
 end)
end
function quiver(x,y)
 with(x,y,function()
  for i=0,4 do
   local a=i*2-4
   local u=round(a*1.8)
   local v=-26-(i%2==0 and 0 or 3)
   line(w1,a+1,-12,u+1,v)
   line(w6,a,-12,u,v)
   line(r3,u-1,v-1,u,v+2)
   line(s6,u+1,v-1,u+1,v+1)
   dot(g5,u,v)
  end
  poly(j0,{-7,-17,7,-17,5,0,-5,0})
  poly(j3,{-6,-16,6,-16,4,-1,-4,-1})
  line(w5,-5,-14,-4,-2)
  line(j2,4,-14,3,-1)
  h(w6,-6,6,-16) h(g3,-5,5,-4)
  h(w1,-5,5,-14)
  loz(j2,0,-10,3,3) loz(g4,0,-10,1,2)
 end)
end
function awning(x,y,X,Y,count,c1,c2)
 local i0=c1 or r
 local i1=c2 or m
 local n=count or 7
 local w=(X-x+1)/n
 for i=0,n-1 do
  local a=x+round(i*w)
  local b=x+round((i+1)*w)-1
  local da=round(6*(1-i*2/n))
  local db=round(6*(1-(i+1)*2/n))
  local c=i%2==0 and i0 or i1
  local level=i%2==0 and 4 or 6
  poly(c[level],{a+da,y,b+db,y,b,Y,a,Y})
  poly(c[level+1],{a+da,y+2,b+db-3,y+2,b-3,Y-2,a+1,Y-2})
  line(c[level+2],a+da+1,y+3,a+1,Y-3)
  line(c[level-1],b+db,y,b,Y)
  h(c[level+1],a+1,b-1,Y-1)
  poly(j0,{a,Y,b,Y,b,Y+4,b-3,Y+7,a+3,Y+7,a,Y+4})
  poly(c[level-1],{a,Y,b-1,Y,b-1,Y+4,b-3,Y+6,a+3,Y+6,a,Y+4})
  h(c[level],a+1,b-1,Y+1)
  h(c[level],a+3,b-3,Y+5)
  dot(g5,a+floor(w*.5),Y+6)
  if i>0 then dot(w7,a,Y) end
 end
 h(j0,x+4,X-4,y-1)
end


function ring(cx,cy,r,width,colors)
 for j=-r,r do
  local len=floor(math.sqrt((r+.37)^2-j*j))
  for i=-len,len do
   local a=math.sqrt(i*i+j*j)
   local colID=round(r-a)
   if colID>=0 and colID<width then
    local f=colors[math.min(#colors,colID+1)]
    dot(f,cx+i,cy+j)
   end
  end
 end
end
function radial(cx,cy,theta)
 local function map(x,y) return round(cx+cos(theta)*x-sin(theta)*y),round(cy+sin(theta)*x+cos(theta)*y) end
 local function edge(c,tab)
  for i=1,#tab,2 do tab[i],tab[i+1]=map(tab[i],tab[i+1]) end
  path(c,tab)
 end
 local function patch(c,tab)
  for i=1,#tab,2 do tab[i],tab[i+1]=map(tab[i],tab[i+1]) end
  poly(c,tab)
 end
 return map,edge,patch
end
function waterwheel(cx,cy,r,angle)
 -- A sixteen-paddle wheel. The full repeating design has eightfold symmetry.
 local function hub(x0,y0)
  for i=0,7 do
   local a=angle+i*pi/4
   local _,stroke,fill=radial(x0,y0,a)
   fill(j0,{3,-3,r-5,-3,r-5,3,3,3})
   fill(j3,{4,-2,r-5,-2,r-5,2,4,2})
   stroke(j5,{4,-1,r-5,-1})
   stroke(j2,{5,2,r-6,2})
  end
 end
 ring(cx+4,cy+1,r-1,8,{j0,j1,j2,j2,j1,j1,j0,j0})
 for i=0,15 do
  local a=angle+i*pi/8
  local pt,edge,patch=radial(cx,cy,a)
  patch(j0,{r-8,-6,r+3,-6,r+3,5,r-8,5})
  patch(j3,{r-7,-5,r+2,-5,r+2,4,r-7,4})
  edge(j5,{r+1,-5,r+1,4}) edge(w5,{r+2,-5,r+2,3})
  edge(j1,{r+3,-5,r+3,4})
 end
 hub(cx,cy)
 ring(cx,cy,r,8,{j0,j5,j4,j3,j3,j2,j1,j0})
 ring(cx,cy,r-8,2,{j5,j0})
 ring(cx,cy,r-3,2,{n1,n3})
 for i=0,15 do
  local a=angle+i*pi/8
  local pt,edge,patch=radial(cx,cy,a)
  edge(j1,{r-1,0,r-6,0})
  local x,y=pt(r-4,0)
  dot(n6,x,y)
  if i%2==0 then
   edge(w4,{r-6,-2,r-6,1})
   dot(g4,x-1,y-1)
   edge(j1,{r-9,-2,r-9,2})
  end
 end
 oval(j0,cx,cy,11,11)
 oval(w4,cx,cy,10,10)
 oval(j2,cx,cy,8,8)
 oval(n1,cx,cy,6,6)
 oval(n4,cx-1,cy-1,5,5)
 oval(n2,cx-1,cy,3,3)
 h(n6,cx-4,cx-1,cy-5)
 h(n5,cx-2,cx+1,cy+1)
 for i=0,7 do
  local a=angle+i*pi/4
  dot(w7,cx+round(cos(a)*8),cy+round(sin(a)*8))
 end
end
function patchofrye(x,y,wid,ht,rseed,frame)
 local g=prng(rseed)
 for i=1,wid do
  local u=x+g(0,wid)
  local len=g(floor(ht*.55),ht)
  local a=g(-4,3)+round(sin(phase(frame)+u*.08)*1.8)
  local col=g(2,4)
  local b=y-len
  line(l[col],u,y,u+a,b+1)
  line(t[col+1],u+1,y-2,u+a+1,b+2)
  line(l[col+1],u,y-4,u+a+g(-5,5),b+5)
  line(t[col+2],u+a,b+2,u+a*1.3,b-4)
  local v=u+a
  for k=0,2 do
   line(g4,v-1,b-3+k*2,v,b-2+k*2) dot(g5,v+1,b-4+k*2)
  end
  if g(3)>1 then dot(g6,v,b-4) end
 end
end
function fence(x,y,X,spacing,height)
 local n=floor((X-x)/(spacing or 15))
 local v=height or 19
 for _,a in ipairs({y-v+4,y-v+12}) do beam(x,a,X,a+4) end
 for i=0,n do
  local u=x+2+round((X-x-5)*i/n)
  local d=v+i%3
  post(u-2,y-d,u+2,y)
  h(w6,u-1,u+1,y-d)
  peg(u,y-v+6)
  peg(u,y-v+14)
 end
end
function squash(x,y,tint)
 with(x,y,function()
  oval(w1,0,-4,7,5)
  oval(g2,0,-4,6,4)
  oval(g3,-2,-4,4,4)
  oval(w3,0,-4,3,4)
  oval(g3,0,-4,2,4)
  vert(g4,-4,-6,-4)
  vert(g5,-1,-6,-5)
  line(l2,0,-8,1,-11)
  h(l4,-3,1,-9)
  dot(l6,-2,-10)
 end)
end
function flowerbox(x,y,wid,seed,blossom)
 beam(x,y,x+wid,y+6)
 beam(x-1,y-1,x+wid+1,y+2,1)
 for u=x+4,x+wid-1,6 do 
  foliage(u,y-2,4,2,seed+u*3)
 end
 local r=prng(seed)
 for i=1,floor(wid/3) do
  local u=r(x,x+wid)
  local a=y-r(2,5)
  local c=r(3)==1 and s7 or blossom or r5
  h(c,u-1,u+1,a)
  dot(c,u,a-1)
  dot(g4,u,a)
 end
 ivy(x+3,y,7,seed+2)
 ivy(x+wid-4,y,6,seed+3,-1)
end

