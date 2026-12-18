-- Loose shafts, impacts and signal pulses.
job('FX','Arrow',32,8,29,4,tags('Flight','Frost','Flare','Spent'),function(k,tag)
 ink('01  Shaft & flight',w5,function()
  h(w0,3,26,4) h(t6,5,27,3)
  h(g6,8,14,3)
  line(n1,2,1,5,3) line(n1,2,6,5,4)
  line(l4,3,1,7,3);line(l5,3,6,7,4)
  line(l6,5,1,9,3)
  if tag=='Frost' then line(q6,3,2,8,3) h(b6,7,14,4)
  elseif tag=='Flare' then line(r5,4,2,8,3) h(g4,10,24,4)
  elseif tag=='Spent' then h(m3,17,25,3) end
 end)
 ink('02  Bodkin',n6,function()
  if tag=='Spent' then
   line(w4,24,1,24,6) line(w6,22,2,23,5)
  else
   local a=tag=='Frost' and b or tag=='Flare' and g or n
   poly(a[1],{23,1,26,2,30,4,23,6,24,4})
   line(a[7],24,2,29,4) h(a[5],25,28,4)
   dot(a[8],25,2)
   h(a[4],24,26,5)
   vert(w3,22,3,4) dot(g6,22,3)
  end
 end)
end)
local function burst(tag,k)
 local c=tag=='Coin' and g or tag=='Impact' and r or tag=='Recruit' and b or q
 local f=(k+1)/8
 local x,y=20,20
 ink('01  Spark core',c[5],function()
  local size=cycle(k,3,6,4,3,2,1,0,0)
  if size>0 then
   loz(c[4],x,y,size,size)
   loz(c[6],x,y,size-1,size)
   star(g7,x,y,size)
   if k<3 then
    h(g6,x-size-3,x+size+3,y)
    vert(g7,x,y-size-3,y+size+3)
   end
  end
 end)
 ink('02  Ejecta',c[6],function()
  local rng=prng(4247)
  for i=0,9 do
   local a=pi*.2*(i+.12)+rng()*.31
   local l=rng(12,18)
   local L=round(l*(1-(1-f)^2))
   local R=max(1,L-round((1-f)*6))
   local v=tag=='Coin' and -k*.33 or k^2/24
   local ux,uy=round(x+L*cos(a)),round(y+L*sin(a)+v)
   if k<6 or i%2==0 then
    line(k<3 and c[6] or c[5],round(x+R*cos(a)),round(y+R*sin(a)+v),ux,uy)
    if k==2 or k==4 then dot(g7,ux,uy) end
    if i%3==1 and k<5 then dot(c[4],ux+1,uy) end
   end
  end
 end)
 ink('03  Halo',c[4],function()
  if k>0 and k<6 and tag~='Impact' then
   for i=0,34 do
    if (i+k*2)%5<5-k*.7 then
     local a=i*pi*2/35
     dot(c[6],x+cos(a)*(3+k*2),y+sin(a)*(3+k*2))
    end
   end
  end
 end)
end
job('FX','Burst',40,40,20,20,tags({'Impact',8,55},{'Coin',8,60},{'Recruit',8,75},{'Ward',8,65}),function(t,s) burst(s,t) end,8)
job('FX','Debris',56,48,28,28,tags({'Wood',8,75},{'Stone',8,80},{'Shell',8,80}),function(k,tag)
 local c=tag=='Wood' and w or tag=='Stone' and m or v
 local a=tag=='Wood' and j or tag=='Stone' and e or b
 local function chunks(first)
  local rr=prng(first and 417 or 332)
  for i=1,8 do
   local sign=i%2==0 and 1 or -1
   local dx=rr(7,22)*sign
   local dy=rr(11,22)
   local f=clamp((k+(i%2==0 and .7 or .3))*.13,0,1)
   local u=28+round(dx*f)
   local y=26+round(-dy*3.2*f*(1-f)+11*f^2)
   local rot=rr()*.6+sign*(i*.5+f*5)
   local xx,yy=round(cos(rot)*(first and 3 or 2)),round(sin(rot)*(first and 3 or 2))
   local colr=i%3==1 and a or c
   if k<6 or i%3==1 then
    if tag=='Wood' then
     lineband(colr[2],u-xx,y-yy,u+xx,y+yy,k<5 and 3 or 1)
     line(colr[k<6 and 5 or 4],u-xx,y-yy,u+xx,y+yy)
     if k<5 then dot(colr[7],u+xx,y+yy) end
    else
     poly(colr[2],{u-xx,y-yy,u+yy,y-xx,u+xx,y+yy,u-yy,y+xx})
     line(colr[5],u-xx,y-yy,u+yy,y-xx)
     dot(colr[6],u+yy,y-xx)
    end
   end
  end
 end
 ink('01  Outer debris',c[4],chunks,false)
 ink('02  Inner chips',a[5],chunks,true)
end,8)
job('FX','Footfall',48,32,24,28,tags({'Dust',8,78},{'Water',8,78}),function(k,tag)
 local c=tag=='Dust' and t or b
 ink('01  Curl',c[4],function()
  local rng=prng(4717)
  for i=1,5 do
   local v=clamp((k+((i-1)%3)*.2)/7,0,1)
   local xx=round(24-(rng(4,15)+k)*v+i*1.5-3)
   local yy=round(24-rng(5,12)*v)
   local sz=cycle(k,1,2,3,4,4,3,2,1)
   if k<6 or i%2==0 then
    oval(c[3],xx,yy,sz+1,sz) oval(c[5],xx,yy-1,sz,max(0,sz-1))
    line(c[6],xx-sz,yy-1,xx-1,yy-sz)
   end
  end
 end)
 ink('02  Flecks',c[6],function()
  local rng=prng(188)
  for i=1,10 do
   local x=round(21+rng(-17,12)*(k+1)/8)
   local y=round(26-rng(3,8)*sin((k+1)*pi/10)-k)
   if i%2==1 or k<=5 then dot(c[6],x,y) end
  end
 end)
end,8)

