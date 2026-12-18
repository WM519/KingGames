-- Study boards. Aseprite separates the light, shoreline and both parallax bands.
-- Each colour key represents one time of day, with a stable camera.
local function gradeArt(im,tag,amount)
 if tag=='Day' or not amount or amount==0 then return im end
 local tintColor=tag=='Dusk' and hex('592f5c') or tag=='Night' and hex('102453') or hex('884862')
 local a=amount*(tag=='Dusk' and .69 or tag=='Night' and 1 or .43)
 local map={}
 for px in im:pixels() do
  local c=px()
  if c~=0 then
   local result=map[c]
   if not result then
    local R,G,B=c&255,(c>>8)&255,(c>>16)&255
    local keep=(R>223 and G>120 and B<130) or (R>240 and G>202 and B>155)
    local weight=keep and .034 or a*(.93-(R+G+B)/3900)
    result=tint(c,tintColor,weight)
    map[c]=result
   end
   px(result)
  end
 end
 return im
end
local function show(id,i,x,ground,tag,q,flip,prior)
 local art=prior and sample(id,i+1) or readart(id,i)
 if q and tag~='Day' then gradeArt(art,tag,q) end
 imprint(art,x-art.width//2,ground-art.height+4,flip)
end
local function scroll(id,i,dx,Y)
 local source=readart(id,i)
 for u=-(dx%source.width),img.width,source.width do imprint(source,u,Y) end
end
local G=370
local function reflection(index)
 local scene=getFlat()
 local W,H=scene.width,scene.height
 local key=cycle(index,hex('254861'),hex('452c56'),hex('111737'),hex('38355a'))
 local deep=cycle(index,hex('153450'),hex('252341'),hex('0a102a'),hex('222844'))
 local sun=cycle(index,hex('fbe39b'),hex('f9a465'),hex('8ecadb'),hex('f3ad87'))
 local sunX=411
 local rng=prng(7337)
 for y=G+19,H-1 do
  local j=y-G-19
  local depth=j/97
  local dark=tint(key,deep,round(depth*16)/16)
  local dy=round((rng()-.5)*depth*4)
  local sy=G+16-j+dy
  local shift=round((1.1+depth*3)*sin(j*.64))
  local cache={}
  for x=0,W-1 do
   if x%28==0 then shift=round((.8+depth*3)*sin(j*.64+x*.02))+rng(-1,1) end
   local n=scene:getPixel(clamp(x+shift,0,W-1),sy)
   if not cache[n] then cache[n]=tint(n,dark,.45+.35*depth) end
   dot(cache[n],x,y)
  end
 end
 for j=1,290 do
  local x=rng(2,855) local y=rng(390,485)
  local v=choose(rng,{b4,b6,s6,q5,p4,v5})
  local t=rng(2,11)*.024
  for u=x,min(863,x+rng(4,25)) do dot(tint(get(u,y),v,t),u,y) end
 end
 for j=1,90 do
  local x=sunX+rng(-43,43)
  local y=rng(394,484)
  local a=rng(2,9)*.08
  for u=x,x+rng(3,21) do dot(tint(get(u,y),sun,a),u,y) end
 end
end
local times=tags({'Day',1,900},{'Dusk',1,900},{'Night',1,900},{'Dawn',1,900})
job('Scenes','First_Watch',864,486,432,G,times,function(k,tag,i)
 ink('01  Sky',v5,scroll,'Firmament',i,0,0)
 ink('02  Sun and moon',g5,useart,'Celestial',i,291,cycle(i,111,178,106,175)-120)
 ink('03  Sail clouds',s6,scroll,'Cloudbank',i,219,0)
 ink('04  Headlands',v4,scroll,'Pinnacles',i,300,90)
 ink('05  Woodland',l4,scroll,'Firwood',i,357,152)
 ink('06  Grove',b3,scroll,'Orchard',i,513,203)
 ink('07  Trees',l4,function()
  show('Trees',1,32,G-7,tag,.5) show('Trees',5,369,G-7,tag,.54)
  show('Trees',2,791,G-11,tag,.51) show('Trees',4,845,G-9,tag,.39)
 end)
 ink('08  Bank',t5,function()
  for u=0,6 do
   local piece=readart('Causeway',cycle(u,5,1,0,2,3,4,0))
   imprint(gradeArt(piece,tag,.59),u*128,G-13)
  end
 end)
 ink('09  Highwater Keep',m5,show,'B10_Highwater_Keep',16,175,G-7,tag,.42,false,true)
 ink('10  Bell',g4,show,'Tidebell',4,394,G-7,tag,.34)
 ink('11  West lantern',g5,show,'Breakwater',1,300,G-3,tag,.3)
 ink('12  Palisade',w4,show,'Palisade',6,648,G-3,tag,.19)
 ink('13  Plants',l5,function()
  for _,p in ipairs({{4,21},{5,51},{0,75},{3,255},{2,255},{7,348},{8,357},{1,423},{6,469},{0,512},{2,606},{4,689},{9,756},{6,829},{8,812},{4,853}}) do
   show('Verge',p[1],p[2],G-3,tag,.49)
  end
 end)
 ink('14  Contact shadows',n1,function()
  for _,x in ipairs({139,236,474,559,726,812}) do oval(tag=='Night' and n1 or w2,x,G, x==139 and 39 or x==474 and 38 or 16,1) end
 end)
 ink('15  Dawn King',r5,show,kingID,0,139,G,tag,.07,false,true)
 ink('16  Tide Queen',b5,show,queenID,1,474,G,tag,.09,false,true)
 ink('17  Archer',l4,show,'03_Archer',20,559,G,tag,.08,false,true)
 ink('18  Builder',w5,show,'04_Builder',2,236,G,tag,.08,true,true)
 ink('19  Reef hooks',p5,function()
  show(hookID,3,739,G,tag,.05,true,true)
  show(hookID,13,821,G,tag,.15,true,true)
 end)
 ink('20  Loot',g6,function()
  for j=0,2 do useart('Gold',8+j,318+j*14,357) end
 end)
 ink('21  Window glow',g3,function()
  if i==0 then return end
  local alpha=cycle(i,0,77,145,64)
  for _,p in ipairs({{300,310,44},{670,327,35},{394,325,33},{367,321,26},{425,321,25},{175,180,35},{149,180,28},{201,180,28},{114,312,24},{236,312,24}}) do
   brushGlow(p[1],p[2],p[3],p[3],g4,alpha,2.2)
  end
 end)
 ink('22  Running water',q4,reflection,i)
 ink('23  Foreground',b3,function()
  for j,x in ipairs({5,18,61,123,744,788,847,862}) do
   show('Verge',j%2==1 and 7 or 8,x,cycle(j,491,481,493,489),tag,.7)
  end
 end)
end,2)

