-- Shore wildlife and trader's inventory
function fishForm(k,tag)
 local swift=tag=='Dart'
 local y=cycle(k,0,0,-1,-2,-1,0,1,1)
 local x=cycle(k,0,1,1,0,-1,-1,0,0)
 local colour=tag=='Gilt' and t or q
 ink('01  Fins',r4,function()
  move(0,y)
  local u=cycle(k,5,8,9,6,4,3,4,6)
  local v=cycle(k,0,1,0,-1,-2,-1,0,0)
  poly(r1,{16,14,u,7+v,u+2,13,2+u,14,u,21+v,16,16})
  poly(r4,{15,14,u+2,10+v,u+4,14,u+2,18+v,15,15})
  line(r6,u+2,10+v,15,15)
  poly(r2,{16,11,18,5,25,7,30,11})
  line(r5,19,6,25,8)
  poly(r3,{18,19,16,23,21,22,25,19})
 end)
 ink('02  Scales',b4,function()
  move(x,y)
  poly(colour[1],{10,14,17,10,24,8,31,9,36,12,40,15,35,20,27,21,19,20,15,17,11,17})
  poly(colour[4],{11,14,18,11,24,9,30,10,36,13,39,15,34,19,26,20,20,19,15,16,12,16})
  poly(colour[5],{13,14,19,11,25,10,33,12,37,15,26,17,19,16})
  poly(colour[6],{15,15,19,13,29,11,35,14,27,15,22,16})
  poly(s6,{17,17,26,18,34,17,37,16,34,19,29,20,22,19})
  path(n7,{20,18,27,19,34,18})
  path(colour[3],{30,11,28,14,29,17,32,18})
  for i=0,4 do dot(i==(k%5) and g7 or colour[7],17+i*2,14+i%2) end
  h(n0,33,35,13) dot(g7,34,13) h(colour[1],37,39,16)
 end)
 ink('03  Pectoral',r5,function()
  move(x,y)
  poly(r3,{28,16,24,17,23,20,27,19}) path(r6,{24,19,26,17,28,17})
  if swift then
   dots(b6,{4,13,6,20,2,16})
   h(q6,6,9,13)
  end
 end)
end
job('Critters','Silverside',44,28,22,14,tags({'Swim',8,118},{'Dart',8,74},{'Gilt',8,128}),fishForm,8)
job('Critters','Shoal',144,64,72,32,tags({'School',12,120}),function(t)
 for i,tab in ipairs({{7,9,1},{86,16,0},{50,39,0},{20,38,1},{63,6,1},{104,34,1}}) do
  ink('0'..i..'  Fish',i%2==1 and q4 or b5,function()
   local x,y,z=table.unpack(tab)
   local a=(i+2*t)*pi/12
   local src=readart('Silverside',(floor(t*8/12)+i)%8+(i==3 and 16 or 0))
   local ratio=z==1 and .55 or .81
   for j=0,round(27*ratio) do
    for k=0,round(43*ratio) do
     local c=src:getPixel(min(43,floor(k/ratio)),min(27,floor(j/ratio)))
     if c~=0 then dot(c,x+k+round(4*cos(a)),y+j+round(3*sin(a))) end
    end
   end
  end)
 end
 ink('07  Bubbles',b6,function()
  for i=0,7 do
   local n=(i+t)%12
   dot(b5,round(12+i*16+3*sin(n)),45-3*n)
  end
 end)
end,6)
job('Critters','Tern',56,48,28,24,tags({'Fly',8,110},{'Glide',8,155}),function(k,tag)
 local q=tag=='Fly' and k or 1
 local a=cycle(q,0,5,8,15,16,12,7,2)
 local y=cycle(k,1,0,0,-1,0,1,1,0)
 local function wing(far)
  local x=far and 32 or 24
  local v=far and -1 or 1
  local u=x+v*cycle(q,-5,-8,-12,-11,-7,-8,-15,-11)
  local b=x+v*cycle(q,-10,-18,-22,-20,-14,-16,-18,-13)
  local hh=5+a*2
  local cc=far and n5 or n7
  poly(n2,{x-5,25,u,round((hh+25)/2)-3,b,hh,b+v*2,hh+5,u,round((hh+25)/2)+5,x+6,27})
  poly(cc,{x-4,25,u,round((hh+25)/2)-2,b+v*3,hh+3,u,round((hh+25)/2)+3,x+4,26})
  line(far and v4 or n5,u,round((hh+25)/2)+4,x+5,26)
  line(n1,b,hh,b+v*5,hh+3)
  line(n2,b+v,hh+4,b+v*6,hh+5)
 end
 ink('01  Offshore wing',n5,function() move(0,y) wing(true) end)
 ink('02  Body and beak',n7,function()
  move(0,y)
  poly(n3,{9,22,19,23,28,22,37,19,42,19,46,21,46,24,41,24,34,29,27,30,20,27,8,29,13,25})
  poly(n6,{12,23,20,24,27,23,38,20,42,20,45,22,40,24,33,28,28,29,20,26,13,27,15,25})
  poly(s7,{22,25,37,20,43,21,41,24,32,27,26,28})
  h(n0,39,43,20) h(n0,41,43,21) dot(n0,42,22)
  line(g3,44,22,51,23) h(g5,45,49,22)
  line(r4,26,29,23,31);line(r4,30,29,27,31)
 end)
 ink('03  Near wing',n6,function() move(0,y) wing(false) end)
end,8)
local function loot(k,tag)
 ink('01  Silhouette',w3,function()
  if tag=='Fur' then
   poly(w2,{5,7,10,6,15,9,21,6,27,8,23,14,23,21,26,25,22,27,15,23,9,26,5,24,8,18,7,12})
   poly(t5,{6,8,10,7,16,11,22,8,26,9,21,15,22,20,24,24,21,25,15,22,9,25,7,23,10,16})
   poly(t6,{9,9,14,12,19,11,22,10,17,15,19,22,15,20,9,23,11,15})
   path(s7,{10,8,15,12,19,10})
  elseif tag=='Feather' then
   poly(q1,{6,26,6,17,14,7,25,3,24,12,19,20,11,23})
   poly(n6,{7,24,7,17,15,7,24,4,23,11,18,19,11,22})
   poly(n4,{7,24,24,5,23,12,16,19,13,19})
   line(s7,5,27,22,7) line(n3,12,21,16,22) line(n7,13,13,13,9)
  elseif tag=='Antler' then
   local points={{7,26,16,21,19,13,26,6},{15,21,12,10,13,5},{19,15,24,15,27,12},{15,18,9,17,6,11}}
   for _,p in ipairs(points) do chain(w2,p,4) chain(t5,p,2) path(w7,p) end
  elseif tag=='Shell' then
   oval(n0,16,16,11,10) oval(p2,16,15,10,9) oval(p4,15,13,8,7)
   local p={}
   for i=1,27 do p[#p+1]=16+round(i*.35*cos(i*.42));p[#p+1]=16+round(i*.35*sin(i*.42)) end
   chain(v1,p,2) path(p7,p)
   line(s7,9,11,14,8)
  elseif tag=='Pearl' then
   oval(v2,16,16,10,10);oval(n6,16,15,9,9);oval(s7,15,14,7,7)
   oval(v6,17,17,5,4);oval(g7,12,12,3,3)
   h(b5,13,20,23)
  elseif tag=='Fish' then
   local s=readart('Silverside',1)
   for y=1,22 do for x=0,30 do local c=s:getPixel(floor(x*1.27),floor(y*1.2)) if c~=0 then dot(c,x,4+y) end end end
  end
 end)
 ink('02  Price glint',g5,function()
  star(g7,23,7,2)
  dot(g4,26,10)
 end)
end
job('Production','Forage',32,32,16,28,tags('Fur','Feather','Antler','Shell','Pearl','Fish'),loot,6)

