-- New character actions. Preserve layering in the first delivery, including
-- separate foreground hands so the game can take control of a tossed coin.
local function flash(amt,tone)
 local mapped={}
 for pix in img:pixels() do
  local a=pix()
  if a~=0 then
   if not mapped[a] then
    local lum=((a&255)*.32+((a>>8)&255)*.56+((a>>16)&255)*.12)/255
    local bright=clamp(round((lum+.18)*6),1,7)
    mapped[a]=tone[clamp(bright+amt,1,8)]
   end
   pix(mapped[a])
  end
 end
end
local function crownless(who,k,layer,dx,dy)
 if layer==9 then
  -- Patch the hair silhouette that is normally obscured by the diadem.
  local face=sample(who,k,layer)
  local pos=face:shrinkBounds()
  local y=pos.y
  local x=52+dx
  local base=who==kingID and w1 or w3
  local lit=who==kingID and w4 or w6
  local cap=sample(who,k,10):shrinkBounds()
  y=dy+cap.y+cap.height-1
  poly(w0,{x-5,y+3,x-5,y-1,x-2,y-3,x+2,y-3,x+5,y-1,x+5,y+2})
  poly(base,{x-4,y+2,x-4,y-1,x-2,y-2,x+2,y-2,x+4,y,x+3,y+2})
  h(lit,x-3,x,y-2)
  if who==queenID then h(g5,x-2,x+1,y-1) h(g6,x-4,x-2,y) end
 end
 oldpart(who,k,layer,dx,dy)
end
local function player(who)
 local onStag=who==queenID
 return function(k,tag)
  local noCrown=(tag=='Bare' or tag=='BareWalk' or tag=='BareRun' or tag=='Stripped')
  local hit=tag=='Hurt' or tag=='Stripped'
  local paying=tag=='Offer'
  local n=paying and 25+k or tag=='BareWalk' and 9+k or tag=='BareRun' and 17+k or k+1
  local dx=hit and cycle(k,0,-1,-2,-1,-1,0,0,0) or 0
  local fall=hit and cycle(k,0,-2,-4,-3,-2,0,1,0) or 0
  local lean=hit and cycle(k,-1,-2,-3,-2,-1,0,1,0) or 0
  local names={'Far legs','Tail','Near legs','Mount','Head','Harness','Mantle','Rider','Face and hair','Crown','Offering hand','Coin in hand'}
  for i,name in ipairs(names) do
   ink(string.format('%02d  %s',i,name),i<7 and n4 or i<10 and (onStag and b4 or r4) or g5,function()
    if i==10 and noCrown then return end
    if i==12 and (not paying or k>=6) then return end
    if i==11 and not paying then return end
    local u=(i==9 or i==10) and lean or (i==7 or i==8) and dx or 0
    local v=(i==5 and hit) and floor(fall*.5) or (i==9 or i==10) and floor(fall*.58) or i==7 and floor(fall*.5) or 0
    if i==9 and noCrown then crownless(who,n,i,u,v)
    else oldpart(who,n,i,u,v) end
    if hit and k==0 then flash(1,{n1,p1,p2,r3,r4,r5,r7,g7})
    elseif hit and k==1 then flash(0,{n0,v1,v2,v3,p4,p5,r7,g7}) end
   end)
  end
  ink('13  Impact',r6,function()
   if hit and k<=4 then
    local x,y=73+k*2,35-2*k
    star(k<2 and g7 or r5,x,y,max(0,3-k))
    line(r6,x+2,y+2,x+4,y+4)
    dot(g6,61+k,21-k)
   end
  end)
 end
end
local riderTags=tags({'Hurt',8,{60,65,65,70,70,85,100,100}},{'Stripped',8,{60,65,65,70,70,85,100,100}},{'Bare',8,150},{'BareWalk',8,110},{'BareRun',8,85},{'Offer',12,{105,90,90,100,80,75,80,85,90,85,80,90}})
job('Units','King_Reaction',112,88,56,84,riderTags,player(kingID),13)
job('Units','Queen_Reaction',112,88,56,84,riderTags,player(queenID),13)
job('Props','Crowns',32,28,16,23,tags({'Sun',8,140},{'Moon',8,140}),function(k,tag)
 ink('01  Halo',g3,function()
  local q=k%8
  local rx=9+cycle(q,0,0,1,1,2,2,1,0)
  h(tag=='Sun' and w4 or b4,16-rx,16+rx,23)
  h(tag=='Sun' and g5 or b6,10,22,23)
  h(g7,14,18,23)
 end)
 locked('02  Rim shadow',j2,function() h(j0,11,21,22) end)
 ink('03  Regalia',g5,function()
  oldpart(tag=='Sun' and kingID or queenID,1,10,-36,5+cycle(k,0,0,-1,-1,-1,0,0,0))
 end)
 ink('04  Particle lights',g6,function()
  local f=cycle(k,0,1,2,3,2,1,0,0)
  star(g7,14,14,f)
  for i=1,4 do
   local n=(k+i*2)%8
   local x=cycle(i,25,8,27,5)
   local y=20-round(1.7*n)
   if n<=6 then star(n==4 and g7 or g5,x,y,n==4 and 1 or 0) end
  end
 end)
end,8)
local function shell(k,tag)
 local hit=tag=='Hurt'
 local ix=hit and cycle(k,0,-2,-3,-2,-1,0) or cycle(k,0,-1,-2,-1,0,2,4,6,6,6)
 local dep=hit and cycle(k,-1,-3,-2,-1,0,0) or cycle(k,-1,-2,1,4,7,8,9,10,11,12)
 local function animated(name,i,x,y,tintC,cut)
  ink(name,tintC,function()
   if not hit and k>=cut then return end
   oldpart(hookID,1+k%8,i,x,y)
   if k==0 then flash(2,{n1,p1,p3,r4,r5,r7,g6,g7}) end
   if k==1 then flash(0,{n1,p1,p2,p3,p4,r4,r7,g6}) end
  end)
 end
 animated('01  Far legs',1,ix,0,b2,3)
 local function shellform()
  if hit or k<5 then
   oldpart(hookID,1+k%8,2,ix,dep)
   if k==0 then flash(1,{n0,p1,p3,r3,r4,r5,r7,g7}) end
   if k==1 then
    line(p6,28,13,30,20)
    path(p7,{29,22,32,27,29,32,37,37})
   end
  elseif k<8 then
   local x=26+ix local y=39+round((k-5)*3.5)
   local rx=cycle(k-5,18,15,11)
   local ry=cycle(k-5,15,12,9)
   oval(n0,x,y,rx,ry)
   oval(v1,x-1,y-1,rx-1,ry-1)
   oval(v3,x-3,y-4,rx-5,ry-5)
   local pathxy={}
   for j=1,38 do
    local a=.32*j+(k-5)*.8
    pathxy[#pathxy+1]=x+round(rx*.82*j/38*cos(a))
    pathxy[#pathxy+1]=y+round(ry*.82*j/38*sin(a))
   end
   chain(v0,pathxy,2)
   path(p5,{x-3,y-ry+2,x,y-4,x-3,y-2,x+3,y+2,x+1,y+ry-2})
   path(b4,{x-rx+4,y+1,x-rx+6,y+3,x-rx+10,y+2})
  end
 end
 ink('02  Carapace',v4,shellform)
 animated('03  Near legs',3,ix,0,b3,4)
 animated('04  Belt and claw',4,ix+(hit and 0 or -3*k),hit and 0 or k,b4,4)
 animated('05  Recoiling mask',5,ix+(hit and -1 or -3*k),dep+(hit and 0 or k*2),b5,5)
 animated('06  Hook',6,ix+(hit and -3 or -4*k),hit and -dep or k*3,g4,4)
 ink('07  Shards',p5,function()
  if not hit and k>=6 then
   local r=prng(7741)
   for i=0,15 do
    local x=30+round((k-5)*r(-6,7)) local y=54-round(max(0,1-(k-6)*.26)*r(1,17))
    local c=choose(r,{p5,b6,v4,b5})
    if k<9 or i%2==0 then
     loz(c,x,y,k<9 and 1 or 0,k<9 and 1 or 0) dot(q2,x+1,y+1)
    end
   end
  elseif k<4 then
   local x=45+2*k
   star(k==0 and g7 or g5,x,24-k,max(1,3-k))
   dot(g6,x+5,20) dot(r5,x+4,18-k)
  end
 end)
end
job('Units','Hook_Reaction',88,60,44,56,tags({'Hurt',6,{55,60,55,65,75,80}},{'Withdraw',10,{60,70,65,70,80,80,80,80,75,80}}),shell,8)

