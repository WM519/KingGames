-- Tidewatch | The meeting at Goldenwater
dofile('Workshop/core.lua')
dofile('Workshop/structures.lua')
local W,H=1024,512
local sunX,sunY=352,192
local function C(code) return hex(code) end
local function lerp(u,v,t) return u+t*(v-u) end
local function stops(col,n,steps)
 local j=2
 while j<#col and n>col[j][1] do j=j+1 end
 local low,hi=col[j-1],col[j]
 local f=clamp((n-low[1])/(hi[1]-low[1]),0,1)
 if steps then f=round(f*steps)/steps end
 return tint(low[2],hi[2],f)
end
local function glow(x,y,rx,ry,c,amount,steps)
 for Y=math.max(0,y-ry),math.min(img.height-1,y+ry) do
  local q=(Y-y)^2/(ry^2)
  local e=round(math.sqrt(max(0,1-q))*rx)
  for X=math.max(0,x-e),math.min(img.width-1,x+e) do
   local k=1-math.sqrt(q+(X-x)^2/(rx^2))
   if k>0 then
    k=amount*k*k
    if steps then k=round(k*steps)/steps end
    if k>0 then dot(tint(get(X,Y),c,k),X,Y) end
   end
  end
 end
end
local function silhouette(base,seed,...)
 local points={...}
 local r=prng(seed)
 local values={}
 local function split(i,y,j,Y,variance)
  if j-i<=1 then values[i]=round(y) values[j]=round(Y) return end
  local k=(i+j)//2
  local t=(k-i)/(j-i)
  local yy=(y*(1-t)+Y*t)+variance*(r()-.5)*2
  split(i,y,k,yy,variance*.57)
  split(k,yy,j,Y,variance*.57)
 end
 for i=1,#points-2,2 do
  local x=points[i]
  local X=points[i+2]
  split(x,points[i+1],X,points[i+3],base*((X-x)/80)^.66)
 end
 return values
end
local function sky()
 local colours={
  {0,C'242657'},{63,C'514780'},{125,C'a46491'},{165,C'e47f83'},{226,C'ffb375'},{275,C'ffdc93'},{374,C'f3b288'}}
 for y=0,382 do h(stops(colours,y,19),0,W-1,y) end
 glow(sunX,sunY,305,240,C'ffba63',.65,87)
 glow(sunX,sunY,167,170,C'ffde79',.95,78)
 glow(sunX,sunY,90,92,C'ffec96',.95,59)
end
local function sun()
 local r=48
 for u=-r,r do
  local d=floor(math.sqrt((r+.32)^2-u*u))
  h(tint(C'fffcdc',C'fff09c',floor((r+u)*.2)/(2*r*.2)),sunX-d,sunX+d,sunY+u)
 end
end
local function patch(x,y,size,height,level,seed)
 local r=prng(seed)
 local c1,c2,c3,c4
 if level==1 then c1,c2,c3,c4=C'4b4075',C'6a4880',C'9b588c',C'ca6889'
 elseif level==2 then c1,c2,c3,c4=C'644675',C'955082',C'c46385',C'ff9380'
 elseif level==3 then c1,c2,c3,c4=C'c66382',C'eb7d78',C'ff9e74',C'ffca7b'
 else c1,c2,c3,c4=C'e27c78',C'ff9b71',C'ffba79',C'ffdb86' end
 local function dab(X,Y,w,ht,c)
  if ht<=0 then return end
  for j=0,ht do
   local span=round(w*math.sqrt(1-((ht-j)/(ht+.18))^2))
   local q=round((j-ht)*.6)
   local p=X+q-span
   local e=X+q+span
   if j%3==1 then p=p+r(-2,1) e=e+r(-1,2) end
   if j>0 then h(c,p,e,Y-ht+j) end
  end
 end
 local dots={}
 for i=1,16 do
  local center=r(0,size)
  local q=sin(pi*center/size)^1.4
  local ht=max(2,floor(height*(r()*.75+.25)*q))
  local rad=round(ht*1.6)+r(3,13)
  local yy=y+r(-3,2)
  dots[#dots+1]={x+center,yy,rad,ht}
  dab(x+center,yy,rad,ht,c3)
 end
 for _,p in ipairs(dots) do
  dab(p[1]-3,p[2]-2,p[3]-3,p[4]-1,c2)
 end
 for _,p in ipairs(dots) do
  dab(p[1]-6,p[2]-4,p[3]-6,p[4]-2,c1)
 end
 for i=0,16 do
  local X=x+r(-12,size)
  local Y=y+r(0,4)
  local q=abs(X-sunX)
  h((i%4==0 or q<144) and c4 or c3,X,X+r(8,48),Y)
 end
 for i=0,20 do
  local X=x+r(-42,size+28)
  local Y=y+r(4,10)
  h(r(3)==1 and c4 or c3,X,X+r(3,21),Y)
 end
end
local function clouds()
 patch(-59,41,184,25,1,192)
 patch(87,70,172,25,1,21)
 patch(476,88,237,29,2,642)
 patch(755,62,276,56,1,378)
 patch(-122,133,306,40,2,9761)
 patch(156,144,104,18,2,129)
 patch(395,149,152,21,3,146)
 patch(550,148,300,38,2,5373)
 patch(865,128,242,29,2,83)
 patch(-10,183,119,20,3,932)
 patch(42,212,186,24,3,666)
 patch(198,211,91,7,4,71)
 patch(406,212,132,21,4,119)
 patch(697,192,313,32,3,132)
 h(C'ffdf8c',248,314,216) h(C'ffc472',274,316,218)
 h(C'ffe27f',292,340,222) h(C'ffe994',291,343,223)
 h(C'ffe592',377,438,209) h(C'ffec9a',368,424,210)
 h(C'ffb173',405,481,218)
 h(C'ffd488',425,474,221)
end
local function stars(t)
 local r=prng(39241)
 for i=1,92 do
  local x,y=r(5,W-6),r(4,97)
  if y<51 or r(3)==2 then
   local q=cycle(t+i,1,1,2,2,3,2,2,1)
   dot(q==1 and C'9d87b6' or q==2 and C'c894b9' or C'ffc0ab',x,y)
  end
 end
 for _,p in ipairs({{281,39},{479,28},{772,25},{331,90},{652,60},{161,32},{924,77}}) do
  local x,y=table.unpack(p)
  local n=cycle(t+x,0,1,1,1,0,0,0,0)
  star(C'ec9da8',x,y,n)
  dot(n>0 and g7 or s6,x,y)
 end
end
local function ridge(hgt,c1,c2,y1,y2)
 for x=0,W-1 do
  local y=hgt[x]
  vert(c1,x,y,385)
  if c2 then
   local d=1
   for n=max(y,y1),min(y2,385),3 do
    local q=clamp((n-y1)/(y2-y1),0,1)
    vert(tint(c1,c2,q),x,n,n+2)
   end
   if y2<385 then vert(c2,x,y2,385) end
  end
 end
end
local function mountains()
 local hgt=silhouette(14,784,0,181,86,197,147,176,209,214,245,192,274,213,315,234,369,260,410,244,464,190,487,179,526,184,580,143,702,172,744,197,822,162,941,178,1023,117)
 ridge(hgt,C'ac6386',C'ffa376',165,278)
 local r=prng(1243)
 for i=0,73 do
  local x=r(66,630)
  local y=hgt[x]
  local d=r(7,27)
  if x>387 or x<255 then
   local dir=x>387 and 1 or -1
   local p=r(2,9)*dir
   local z=r(5,18)
   poly(tint(C'bc6d85',C'fb9a79',round(abs(y-170)/5)/20),{x,y,x+p,y+d,x+p*.68,y+d*.43,x+p*.42,y+d*.7})
  end
 end
 -- Sun gap between two distant ridges.
 local far=silhouette(9,471,0,182,76,203,121,222,176,201,213,234,251,247,289,256,328,259,375,283,407,256,440,252,497,215,555,198,700,239,789,210,886,231,954,178,1023,153)
 ridge(far,C'825581',C'd87881',201,305)
 for x=0,W-1 do
  if x%4==0 then
   local y=far[x]
   local s=r(2,9)
   poly(tint(C'845681',C'd47882',clamp((y-201)/104,0,1)),{x-2,y+1,x,y-s,x+2,y+1})
  end
 end
end
local function fir(x,y,ht,width,col,rng,high,depth)
 if ht<8 then line(col,x,y,x,y-ht) return end
 local a=rng
 local w=max(1,floor(width/13))
 rect(col,x-w,y-ht+2,x+w,y)
 local count=max(5,round(ht*.16))
 for i=1,count do
  local q=i/count
  local v=y-ht+round(ht*.75*q)
  local spread=math.max(1,round(width*q^.72))
  local sz=round(ht/count*1.25)
  local u=a(-2,2)
  local left=spread*a(7,12)//10
  local right=spread*a(7,12)//10
  local p=q<.25 and 1 or 2
  poly(col,{x+u,v-sz,x+round(right*.6),v,x+right,v+sz*.6,x+right*.6,v+sz*.52,x+right*.7,v+sz*.9,x+2,v+sz*.55,x-left*.66,v+sz*.95,x-left*.55,v+sz*.53,x-left,v+sz*.83,x-left*.56,v+1})
  if high and a(3)==1 then
   local k=x<sunX and 1 or -1
   local len=k>0 and right or left
   line(high,x+k*round(len*.57),v,x+k*(len+1),v+round(sz*.65))
  end
 end
 line(col,x,y-ht-3,x,y-ht+6)
end
local function pinebanks()
 local hgt=silhouette(8,664,0,215,120,247,206,265,245,275,299,292,357,301,426,287,482,268,519,246,595,246,674,270,805,253,881,249,950,228,1023,211)
 local r=prng(8754)
 for x=0,W-1,3 do
  local f=hgt[x]
  local ht=r(6,22)
  local c=tint(C'62497a',C'c1778e',clamp((f-229)/92,0,1))
  fir(x,f+1,ht,round(ht/6),c,r)
 end
 ridge(hgt,C'804f76',C'f49382',216,344)
 local near=silhouette(5,716,0,253,110,267,184,291,240,303,302,323,386,330,431,312,490,292,545,283,590,279,703,291,830,277,921,249,1023,211)
 for x=0,W-1,5 do
  local f=near[x]
  local ht=r(8,31)
  local c=tint(C'493e68',C'b16e89',clamp((f-259)/93,0,1))
  fir(x,f+2,ht,max(2,round(ht/5)),c,r)
 end
 ridge(near,C'574168',C'e18a87',245,354)
end
local function distantVillage()
 local r=prng(39138)
 local function hall(x,y,hgt,hw,f)
  local c=C'825272'
  local v=y-hgt
  rect(c,x-hw,v,x+hw,y)
  poly(C'6b4b77',{x-hw-3,v,x-hw//2,v-6,x,v-f,x+hw//2,v-6,x+hw+3,v})
  line(C'd97678',x,v-f,x+hw+3,v)
  for u=x-hw+2,x+hw-2,4 do
   if r(3)>1 then vert(r(2)==1 and C'ffb574' or C'ee936c',u,v+4,v+6) end
  end
  vert(c,x,v-f-4,v-f)
 end
 hall(244,304,25,8,17)
 hall(219,309,38,7,26)
 hall(268,313,18,15,8)
 hall(446,306,24,9,17)
 hall(456,305,15,10,9)
 hall(469,297,30,7,15)
end


local function birds(t)
 local c=C'654265'
 for _,q in ipairs({{282,161,3},{299,175,4},{310,167,5},{318,186,3},{333,157,3},{346,169,4},{409,125,4},{422,133,3},{428,113,3}}) do
  local x,y,w=table.unpack(q)
  local j=round(w*.6)
  path(c,{x-w-1,y-j,x-w+1,y-j,x,y,x+w-1,y-j-1,x+w+1,y-j-1})
  dot(c,x,y+1)
  if w>=4 then h(c,x-2,x+2,y-1) end
 end
end
local function lowforest()
 local r=prng(1943)
 local near=silhouette(5,129,0,274,85,295,154,320,221,330,267,343,335,360,381,359,440,340,493,322,568,278,654,308,733,301,814,303,895,287,963,250,1023,196)
 for x=0,W-1,7 do
  local ht=r(10,46)
  if x>=255 and x<=470 then ht=r(7,17) end
  local c=tint(C'242b52',C'aa6279',clamp((near[x]-270)/103,0,1))
  fir(x,near[x]+4,ht,round(ht*.21),c,r)
 end
 ridge(near,C'342e56',C'c67177',296,373)
 for j=1,14 do
  local x=r(180,546)
  local v=r(297,358)
  local L=r(28,146)
  local c=({C'ff9f77',C'ffbe87',C'e49092'})[j%3+1]
  for i=0,3 do
   local d=r(-11,12)
   local u=x+i*2
   local e=x+L+i*4
   local y=v+round(d*.24)
   for xx=u,e do
    local color=get(xx,y)
    if (color>>24)==255 then dot(tint(color,c,.25*math.sin(pi*(xx-u)/(e-u))),xx,y) end
   end
  end
 end
 -- Fir groups hold the slopes, leaving a veil of light behind the riders.
 for _,p in ipairs({{166,366,99},{182,364,71},{210,363,94},{237,366,48},{240,369,56},{260,369,32},{486,372,68},{510,370,112},{552,370,128},{576,369,76},{877,368,113},{895,369,125},{913,368,141},{944,362,176},{964,366,133},{1001,364,205},{18,360,158}}) do
  local x,y,ht=table.unpack(p)
  fir(x,y,ht,math.floor(ht*.19),C'393157',r,C'6c455f')
 end
end
local function paintback(t)
 local layers={{'01  Amber sky',sky},{'02  Stars',function() stars(t) end},{'03  Sundisc',sun},{'04  High clouds',clouds},{'05  Coast range',mountains},{'06  Valley pines',pinebanks},{'07  Village roofs',distantVillage},{'08  Dark pines',lowforest},{'09  Martins',function() birds(0) end}}
 for i,info in ipairs(layers) do
  if i==2 then layer(info[1],info[2],p5) else still(info[1],info[2],i<6 and p5 or v4) end
 end
end




local ground=380
local wet=397
local function valley()
 local r=prng(21426)
 local tall=silhouette(5,7931,0,289,118,314,182,317,217,346,257,352,314,365,379,367,431,359,496,354,581,309,811,342,898,318,963,311,1023,315)
 local shadow=C'2b2649'
 for x=0,W-2,9 do
  local y=tall[x]+r(-5,9)
  local w=r(7,21)
  local d=(x<242 or x>470) and r(5,14) or r(3,7)
  local c=shadow
  if x>228 and x<486 then c=C'955568' end
  oval(c,x,y,w,d)
  rect(c,x-w,y,x+w,380)
  for i=1,ceil(w/2) do
   local u=x+r(-w,w)
   local v=y-round(d*math.sqrt(1-((u-x)/w)^2))+r(-1,3)
   oval(c,u,v,r(1,5),r(1,4))
   h(tint(c,C'a85465',.44),u,v%4+u,v-1)
  end
 end
 for _,p in ipairs({{42,345,110},{173,372,61},{57,372,161},{182,372,58},{89,372,85},{510,370,90},{539,370,130},{907,367,123},{927,370,166},{957,370,152},{999,375,212},{1014,366,216}}) do
  local x,y,height=table.unpack(p)
  fir(x,y,height,floor(height*.21),C'242244',r,C'473659')
 end
 for u=0,W-1,20 do
  if (u<260 or u>482) and r(4)~=4 then
   local x=u+r(-5,6)
   foliage(x,362,r(9,18),r(7,14),r(9999),-2)
  end
 end
end
local function meadow()
 local r=prng(55771)
 local v=silhouette(2,5511,0,360,100,361,230,363,356,367,432,365,591,361,687,364,789,365,890,364,1023,347)
 local wetbank=silhouette(2,31,0,400,78,398,204,396,338,397,452,396,692,396,801,395,945,397,1023,401)
 local function lit(x)
  local dx=(x-sunX)/224
  return clamp(1-dx*dx,.08,1)
 end
 local function blend(x,c,d)
  return tint(c,d,round(lit(x)*14)/14)
 end
 for x=0,W-1 do
  local y=v[x]
  vert(blend(x,C'495048',C'e29460'),x,y,372)
  vert(blend(x,C'785151',C'f6ba76'),x,373,379)
  vert(blend(x,C'815242',C'cd7e58'),x,380,385)
  vert(blend(x,C'434044',C'925450'),x,386,389)
  vert(C'252037',x,390,wetbank[x])
  if r(4)<3 then 
   local d=r(0,4)
   line(blend(x,C'6c8046',C'e6bd61'),x,y+1,x+r(-1,2),y-d)
  end
 end
 -- Horizontal marks of shell sand and cart ruts.
 for i=1,612 do
  local x=r(0,W-1)
  local v=r(368,389)
  local L=r(2,16)
  local q=lit(x)
  local c
  if v<372 then c=blend(x,C'676446',C'ffce7f')
  elseif v<379 then c=r(3)==1 and blend(x,C'4e3545',C'de925e') or blend(x,C'996452',C'ffda86')
  elseif v<385 then c=r(3)==1 and blend(x,C'aa744e',C'ffc171') or blend(x,C'613b3d',C'b56150')
  else c=blend(x,C'4d3946',C'7e3940') end
  h(c,x,x+L,v)
 end
 for i=1,67 do
  local x=r(0,1023)
  local y=r(388,395)
  local w=r(3,15)
  oval(C'282036',x,y,w,3)
  if i%2==1 then h(C'372940',x-w+1,x+3,y-2) end
 end
 for u=0,W-1 do
  if r(3)>1 then
   local z=r(0,4)
   local v=387+r(-1,2)
   local c=r(4)==1 and blend(u,C'78733d',C'd89650') or blend(u,C'41383d',C'9f5650')
   line(c,u,v,u+r(-2,2),v-z)
  end
 end
end
local function grassbank()
 local r=prng(18861)
 for i=0,81 do
  local a=r(0,1023)
  local w=r(3,11)
  local e=r(4,10)
  local j=r(386,394)
  if a>258 and a<476 then e=e//2+1 end
  grass(a,j,w,e,r(9482),{C'171c30',C'252338',C'372938',C'4b3740',C'825048',C'af6946',C'd49452',C'ffcc6a'})
  if r(5)==1 then
   local x=a+r(-3,3)
   line(C'3f3438',a,j,x,j-e)
   dot(g5,x,j-e)
   dot(w6,x+1,j-e)
  end
 end
 for _,x in ipairs({17,49,185,217,493,508,859,910,978,1004}) do
  foliage(x,388,r(11,19),5,r(1371),-1)
  grass(x+5,391,6,10,r(318))
 end
end

local function sprite(name,group,id,w,num,x,y,flip,tintColor,power,persistent)
 local function pen()
  if group=="Characters" then num=num%8 end
  local p=asset(group,id,w,num)
  if tintColor and power>0 then
   local colours={}
   for pix in p:pixels() do
    local c=pix()
    if c~=0 and (c>>24)~=0 then
     local d=colours[c]
     if not d then
      local R,G,B=c&255,(c>>8)&255,(c>>16)&255
      local val=(R*.3+G*.5+B*.2)/255
      d=tint(c,tintColor,power*(.97-val*.3))
      if R>201 and G>112 and B<130 then d=tint(c,g6,.04) end
      colours[c]=d
     end
     pix(d)
    end
   end
  end
  imprint(p,x-w//2,y-p.height+4,flip)
 end
 if persistent then still(name,pen,b5) else layer(name,pen,group=='Buildings' and m5 or g5) end
end
local function contact(x,y,hw,dx)
 local darker=x>265 and x<450 and C'9d5051' or C'3f2b40'
 oval(darker,x,y,hw,1)
 h(darker,x-(dx or 6),x+(dx or 6),y+1)
 h(C'412537',x-round(hw*.67),x+round(hw*.67),y)
end
local function environment(t)
 still('10  Alder thickets',valley,l2)
 still('11  Goldenwater bank',meadow,w5)
 sprite('12  Sail mill','Buildings','B08_Windmill',216,t,114,367,false,C'59315f',.34)
 sprite('13  Highwater Keep','Buildings','B10_Highwater_Keep',384,16+t%8,704,369,false,C'4d2957',.29)
 still('14  Hill orchard',function()
  local g=prng(7124)
  for _,x in ipairs({13,36,74,145,163,201,206,222,232,479,495,510,551,565,601,819,828,861,882,898,920,953,980,1010}) do
   local ht=g(6,15)
   local off=g(8,14)
   if x>185 and x<234 or x>865 then ht=ht+5 end
   foliage(x,368-ht//2,off,round(ht*.57),g(8431),-1,l)
   grass(x,369,off,ht,g(3324))
  end
  fence(211,368,262,13,16)
  fence(465,368,518,13,16)
  grass(224,369,8,11)
  foliage(247,365,9,3,7412)
  foliage(478,364,9,5,6122)
  grass(504,369,9,12)
  for i=1,26 do
   local u=cycle(i,206,240,496,512,886,916,144)+g(-10,10)
   local y=g(360,369)
   h(i%3==0 and g6 or r5,u,u+1,y)
   dot(w7,u,y-1)
  end
 end,l4)
 still('15  Ground shadows',function()
  contact(316,380,43,22)
  contact(431,380,42,21)
  contact(218,375,16)
  contact(563,377,20)
  contact(675,374,13)
  contact(738,374,15)
  contact(839,378,22)
  contact(897,376,15)
 end,p3)
 sprite('16  Harvester','Characters','07_Farmer',96,t,218,375,false,C'632243',.1)
 sprite('17  The Dawn King','Characters','01_Dawn_King',112,t,316,380,false)
 sprite('18  The Tide Queen','Characters','02_Tide_Queen',112,t,431,380,true)
 sprite('19  Guard of the east','Characters','05_Knight',96,t,563,377,true)
 sprite('20  Treasury','Characters','09_Treasurer',64,t,675,374,false)
 sprite('21  Lamp bearer','Characters','10_Lantern_Keeper',88,t,738,374,true)
 sprite('22  Archer','Characters','03_Archer',72,t,839,378,true)
 sprite('23  Harbour guard','Characters','06_Pikeman',144,t,897,376,true)
 still('24  Shore grasses',grassbank,l4)
end



local function willow(x,y,w,ht,seed,level)
 local r=prng(seed)
 local c={C'10152e',C'151832',C'1c1e3e',C'272445',C'373051',C'483452',C'76415e',C'975365'}
 local mid=level or 1
 local function col(v) return c[clamp(mid+v,1,8)] end
 oval(col(1),x,y,w,ht)
 for k=1,round(w*ht/48) do
  local u=r(-w,w)
  local d=round(ht*math.sqrt(max(0,1-u*u/w/w)))
  local v=r(-d,d)
  local a=x+u
  local b=y+v
  local z=r(2,10)
  oval(col(v>ht*.25 and r(-1,1) or r(0,2)),a,b,z+2,ceil(z*.73))
 end
 for k=1,round(w*ht/18) do
  local u=r(-w,w)
  local d=round(ht*math.sqrt(max(0,1-u*u/w/w)))
  local v=r(-d,d)+1
  local a=x+u
  local b=y+v
  local k=clamp(round(1.1-v/ht+(x<sunX and u/w or -u/w)),0,3)
  local z=r(3,6)
  if r(3)==1 then
   h(col(k),a-z,a+1,b)
   h(col(k+1),a-3,a,b+1)
  else
   poly(col(k),{a-z,b,a-z-1,b-2,a+2,b-1,a,b+2})
  end
  if k>=2 and r(3)==1 then
   h(col(k+1),a-2,a,b-2)
   dot(col(k+2),a+1,b-1)
  end
 end
 for i=1,floor(w*.4) do
  local u=r(-w,w)
  local d=round(ht*math.sqrt(max(0,1-u*u/w/w)))
  local a=x+u local b=y+d
  local len=r(2,10)
  if u<-w+6 or u>w-6 or r(3)==1 then
   local z=r(0,1)
   for j=0,len do
    local p=a+round(j*.25)
    h(col(z),p,p+1,b+j)
    if j%3==0 then line(col(z+1),p-1,b+j-1,p-2,b+j+1) end
   end
   dot(col(3),a+round(len*.25)+1,b+len+1)
  end
 end
end
local function forestFrame()
 local shade=C'16152f'
 local fill=C'1f1b39'
 -- Right-hand alder. Large broken limbs deliberately crop at the canvas edge.
 poly(shade,{1023,0,979,0,989,86,982,154,976,245,985,328,958,363,910,388,984,383,1023,393})
 poly(fill,{1023,0,989,0,1000,90,992,153,990,231,997,308,1012,352,996,383,1023,385})
 poly(shade,{992,177,960,141,917,128,872,102,916,119,963,133,986,149})
 poly(shade,{990,105,965,85,918,61,915,46,941,64,951,68,945,31,971,79,989,84})
 poly(shade,{982,218,968,206,943,185,929,187,910,181,942,179,949,180,949,156,959,190,982,202})
 path(C'4d2d48',{976,263,977,226,979,179,984,173})
 path(C'453151',{982,284,981,257,985,240,983,213})
 path(C'4e3353',{997,256,993,232,997,201,999,194,998,146,1008,104})
 path(C'322043',{1014,271,1015,236,1009,208,1013,167})
 path(C'3a2848',{989,286,990,311,983,341,966,363,940,378})
 line(C'6a3856',978,233,977,248)
 line(C'754053',982,209,981,214)
 for _,a in ipairs({{887,19,50,21},{932,7,71,52},{1007,49,69,62},{919,94,44,34},{873,82,39,22},{890,113,30,15},{971,102,34,33},{1014,147,36,56},{938,175,27,17},{926,166,26,12},{1013,0,83,37},{802,-3,49,19},{845,17,37,18},{951,3,68,23}}) do
  willow(a[1],a[2],a[3],a[4],a[1]*11+a[2],1)
 end
 -- On the left the oak opens toward the travellers and the setting sun.
 poly(shade,{0,0,44,0,26,71,12,124,0,133})
 poly(shade,{9,76,99,31,173,23,141,32,100,39,49,66,27,99,23,160,17,207,23,272,13,328,44,377,54,395,0,408})
 poly(shade,{7,150,21,121,47,107,83,110,48,112,27,130,15,174})
 poly(shade,{51,63,88,58,111,63,92,62,79,58,46,72})
 for _,a in ipairs({{75,2,76,35},{118,18,57,23},{164,16,47,14},{188,5,37,9},{24,30,46,56},{28,81,38,30},{63,91,47,19},{82,99,25,14},{16,107,35,40},{0,157,23,32},{0,20,66,30}}) do
  willow(a[1],a[2],a[3],a[4],a[1]*87+a[2],1)
 end
 for _,a in ipairs({{22,354,28,26},{12,382,59,14},{964,338,30,24},{996,327,30,31},{948,363,47,18},{933,376,18,12},{1016,362,62,34},{1004,383,63,21}}) do
  willow(a[1],a[2],a[3],a[4],a[1]*33,1)
 end
end
local function blossoms(t)
 local r=prng(414)
 local c={p4,r6,w6,r5,p5,g5}
 for j=1,60 do
  local x,y=r(0,W-1),r(40,364)
  if x>117 and x<850 and (y<250 and j%7~=0 or y>=250 and j%3~=1) then goto skip end
  do
   local xx=x+round(6*sin(phase(t)*.5+j))
   local yy=y+round(3*cos(phase(t)*.5+j*.81))
   local col=c[r(1,#c)]
   dot(col,xx,yy)
   if j%2==0 then dot(col,xx+1,yy+1) end
  end
  ::skip::
 end
 local function mote(x,y,j)
  local xx=x+round(2*sin(phase(t)*.5+j))
  local yy=y+round(3*cos(phase(t)*.5+j*.81))
  local c=cycle(t+j,g4,g5,g6,g6,g5,w6,w6,w7)
  dot(c,xx,yy)
  if (t+j)%8==3 and j%2==1 then dot(g4,xx+1,yy) end
 end
 for i=1,34 do
  local x=r(1,W-3)
  local y=r(310,384)
  if x<300 or x>456 then mote(x,y,i) end
 end
end
local function warmLight(t)
 local function shine(x,y,sz,power,colour)
  local c=colour or C'ff892e'
  for v=-sz,sz do
   local endx=round(math.sqrt(sz*sz-v*v))
   for u=-endx,endx do
    local d=1-math.sqrt(u*u+v*v)/sz
    if d>0 then
     local a=round(power*d*d)
     dot((c&0xffffff)|(a<<24),x+u,y+v)
    end
   end
  end
 end
 shine(114,272,23,73)
 shine(81,335,18,84)
 shine(147,335,18,84)
 shine(704,131,22,32)
 for _,x in ipairs({678,704,730}) do shine(x,187,15,70) end
 for _,x in ipairs({549,583,825,859}) do shine(x,256,15,64) end
 for _,x in ipairs({643,765}) do shine(x,314,22,cycle(t,124,115,105,110,103,112,122,108)) end
 for _,x in ipairs({608,800}) do shine(x,279,14,105) end
 shine(715,348,18,cycle(t,156,165,178,170,156,150,145,139),C'ffba55')
end


local function reflection(t)
 local frame=flatFrame()
 local r=prng(173841)
 local base=C'27213f'
 local light=C'614273'
 local dusk=C'373968'
 local pink=C'a45d77'
 local hot=C'ed9162'
 local pale=C'f4c271'
 local deep=C'121c3d'
 for y=395,H-1 do
  local row=y-395
  local depth=row/117
  local k=round(depth*7)/7
  local refract=round(sin(row*1.37+phase(t)*.5)*(.67+depth*2.25)+sin(row*.33-phase(t)*.5)*depth*3.14)
  local ripple=r()-.5
  local stripe=tint(dusk,deep,clamp(.30+depth*.26+ripple*.17,0,1))
  local weight=clamp(.29+k*.32+ripple*.18,0,1)
  local a=round(row*1.08)
  local sourceY=394-a+round((.48+depth*3)*(sin(row*2-phase(t)*.5)+ripple))
  local cache={}
  local u=0
  local off=0
  local width=r(12,42)
  local bright=0
  local fx=0
  for x=0,W-1 do
   if x>=u then
    local d=r(-2,2)
    off=d*depth*2+refract
    width=r(9,48)
    u=x+width
    bright=r(-1,1)*depth
    fx=round(r(-2,2))
   end
   local dx=round(off+.9*sin(x*.033+row*.42+phase(t)*.5))
   local sourceX=clamp(x+dx,0,W-1)
   local cy=clamp(sourceY+round(bright),215,395)
   local c=frame:getPixel(sourceX,cy)
   local al=(c>>24)&255
   if al~=255 then c=base end
   local result=cache[c]
   if not result then
    local R,G,B=c&255,(c>>8)&255,(c>>16)&255
    if R>190 and G>110 and B<145 then 
     result=tint(c,base,weight*.93)
    else
     result=tint(c,stripe,weight)
    end
    cache[c]=result
   end
   local distance=abs(x-sunX+refract*2)
   if distance<147 then
    local glimmer=clamp((1-distance/147)*(.86+.17*sin(row*.41+phase(t)*.5)),0,1)
    local gap=sourceY>300 and .18 or .36
    if al>0 then result=tint(result,pink,glimmer*gap) end
   end
   if y<=398 and al==255 then
    local bank=frame:getPixel(x,y)
    if (bank>>24)==255 then result=bank end
   end
   img:drawPixel(x,y,result)
  end
 end
 -- Fine discontinuous ripples. Clusters follow the reflected sun.
 for j=1,332 do
  local y=r(397,H-1)
  local x=r(-10,W)
  local len=r(2,24)
  local c=({C'41345f',C'55416e',C'71557a',C'191d3f',C'312852'})[r(5)]
  local p=clamp((r(1,4)*.08+.2),.12,.66)
  local drift=round(sin(phase(t)*.5+y*.28+j)*4)
  for u=max(0,x+drift),min(W-1,x+len+drift) do dot(tint(get(u,y),c,p),u,y) end
 end
 for j=1,140 do
  local y=r(400,H-1)
  local x=sunX+(r(-53,53)+r(-47,47))//2
  local width=r(3,21)
  local v=abs(x-sunX)/69
  local t0=sin(phase(t)*.5+j*.75)
  local q=clamp(1-v*1.6+t0*.26,0,1)
  if q>.3 and y%3~=0 then
   local m=x+round(t0*9)
   local len=round(width*(.26+q*.72))
   local c=q>.87 and pale or q>.62 and hot or C'b66571'
   local amt=clamp(q*(.9-.002*(y-397)),.17,.94)
   for u=m-len//2,m+len//2 do dot(tint(get(u,y),c,amt),u,y) end
   if r(3)==1 and q>.85 then h(C'ffe28b',m-2,m+1,y) end
  end
 end
 for j=1,20 do
  local x=r(0,W-1)
  local d=round(4*sin(phase(t)*.5+j*12))
  local y=r(400,450)
  if j%3==1 then h(C'8f6081',x+d,x+d+2,y) end
 end
end
local function reeds()
 local r=prng(7316)
 local shadow=C'101429'
 local side=C'19203b'
 local accent=C'31274c'
 for _,a in ipairs({{12,494,93},{40,506,75},{83,513,54},{147,523,65},{198,522,36},{980,501,93},{931,518,84},{846,520,77},{786,524,43}}) do
  local x,y,w=table.unpack(a)
  local ht=round(w*.24)
  oval(shadow,x,y,w,ht)
  for i=1,w do
   local u=x+r(-w,w)
   local v=round(y-ht*math.sqrt(max(0,1-(u-x)^2/w/w)))+r(1,9)
   local hgt=round(r(5,36)*(1-abs(u-x)/w*.7))
   local sgn=r(0,1)==1 and 1 or -1
   local dx=r(2,14)*sgn
   if r(5)==1 then
    line(shadow,u,v,u+dx,v-hgt)
    line(shadow,u+dx+1,v-hgt,u+dx+1,v-hgt-9)
    vert(side,u+dx,v-hgt-9,v-hgt)
    vert(shadow,u+dx-1,v-hgt-8,v-hgt-2)
    dot(accent,u+dx-1,v-hgt-8)
   else
    poly(r(3)==1 and side or shadow,{u-2,v,u+round(dx*.4)-1,v-round(hgt*.66),u+dx,v-hgt,u+round(dx*.45)+1,v-round(hgt*.48),u+3,v})
   end
  end
 end
 for _,p in ipairs({{113,470,11},{204,492,8},{221,497,13},{272,501,7},{803,482,12},{824,489,9},{875,451,11},{963,458,7}}) do
  local x,y,w=table.unpack(p)
  oval(C'191832',x,y,w,2)
  h(C'423155',x-w+2,x+2,y-1)
  dot(C'e38d78',x-5,y-2)
  if w>10 then
   loz(C'542e51',x+2,y-2,4,3)
   line(C'd26b74',x,y-5,x+2,y-2)
   line(C'f4ad7e',x+3,y-3,x+4,y-5)
  end
 end
end
function scene_bake(bg)
 local count=bg and 1 or 16
 design('Preview','Twilight',W,H,380,{{'Dusk',count,150}},function(t)
  paintback(t)
  environment(t)
  still('25  Alder arch',forestFrame,v1)
  layer('26  Porch lights',function() warmLight(t) end,g5)
  blendLayer('26  Porch lights',BlendMode.SCREEN,255)
  layer('27  Drift & fireflies',function() blossoms(t) end,r6)
  layer('28  Ripples',function() reflection(t) end,b2)
  still('29  Reeds & lilies',reeds,n2)
 end)
end

