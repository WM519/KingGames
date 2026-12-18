-- Extra actors for the first playable build, made from our layered Tidewatch originals.
dofile('Workshop/dawn/base.lua')
ROOT=app.fs.currentPath..'/Workshop/runtime/p0/'
TEMP=ROOT..'tmp/'
local villager=app.open('FirstNight/Aseprite/Units/Settler.aseprite')
local bell=app.open('FirstNight/Aseprite/Defense/Tidebell.aseprite')
local function piece(doc,num,layer,x,y)
 local c=doc.layers[layer]:cel(num)
 if c then imprint(c.image,c.position.x+(x or 0),c.position.y+(y or 0)) end
end
job('Actors','Settler_Bow',64,64,32,60,tags({'Take',8,90}),function(k)
 ink('Villager',w5,function() for i=1,4 do piece(villager,k+17,i) end end)
 ink('Ash bow and string',g5,function()
  local cx=cycle(k,45,45,45,46,46,45,44,43)
  local cy=cycle(k,51,51,51,51,51,42,39,36)
  local a=cycle(k,1.52,1.52,1.52,1.52,1.3,.71,.19,.04)
  local function pt(x,y) return round(cx+x*cos(a)-y*sin(a)),round(cy+x*sin(a)+y*cos(a)) end
  local u,v=pt(-4,-12) local U,V=pt(-4,12)
  line(n1,u,v,U,V) line(n6,u+1,v,U+1,V)
  local function seg(shade,thick,dx)
   for _,sign in ipairs({1,-1}) do
    local x,y=pt(dx,-1*sign)
    for _,coord in ipairs({{1,3},{1,7},{-1,10},{-4,12},{-4,13}}) do
     local x2,y2=pt(dx+coord[1],coord[2]*sign)
     lineband(shade,x,y,x2,y2,thick) x,y=x2,y2
    end
   end
  end
  seg(w0,3,0) seg(g5,1,0)
  dot(g6,u,v) dot(g6,U,V)
 end)
 ink('Near arm',w4,function() piece(villager,k+17,6) end)
end,8)
job('Actors','Builder_Fallback',80,64,40,60,tags({'Hurt',6,65},{'Retreat',8,90}),function(k,tag)
 local impact=tag=='Hurt'
 local dx=impact and cycle(k,-1,-5,-5,-4,-2,0) or 2
 local dy=impact and cycle(k,-1,-2,-1,0,0,0) or 0
 local f=impact and k+1 or k+9
 ink('Legs',n5,function() if impact then oldpart('04_Builder',f,1,dx,0) else piece(villager,k+33,1,8,0) end end)
 ink('Apron and scarf',r4,function()
  oldpart('04_Builder',f,{2,3},dx,dy)
  oldpart('04_Builder',f,4,dx+(impact and -1 or 2),dy)
  if impact and k==0 then
   for px in img:pixels() do if px()~=0 then px(tint(px(),r6,.62)) end end
  end
 end)
 ink('Hammer',w5,function() oldpart('04_Builder',f,{5,6},dx,dy) end)
 ink('Debris',g5,function() if impact and k<3 then star(g7,56+k*4,29-k*2,2) dot(g5,60+k*3,36+k) end end)
end,7)
job('Sites','Bell_Events',96,96,48,92,tags('Damaged','Critical',{'Break',8,90},{'Mend',8,90}),function(k,tag)
 local broken=tag=='Break'
 local flake=tag=='Critical' or broken
 local fall=broken and min(19,k*k) or 0
 local shift=broken and min(k,5) or 0
 locked('Carved pillars',w3,function() for _,i in ipairs({1,2,5}) do piece(bell,1,i) end end)
 ink('Bronze',g5,function()
  piece(bell,broken and 1 or 2,3,shift,fall)
  if broken and k>0 then rect(Z,42+shift,34+fall,53+shift,39+fall) end
 end)
 ink('Fault',r4,function()
  shift=shift or 0
  if tag=='Mend' and k>4 then return end
  move(shift,fall)
  chain(n0,{51,40,47,46,51,50,45,54,47,58,44,61},2)
  path(g7,{52,41,49,46,52,50,47,54})
  if flake then
   chain(j0,{39,47,43,48,44,51,49,52,54,55,57,54},2)
   path(r5,{39,47,43,48,44,51,49,52,54,55,57,54})
   path(r6,{50,41,47,46,50,50,45,54,47,58,44,61})
  end
 end)
 ink('Scattered fragments',g5,function()
  if broken then
   for n=1,13 do
    local x=48+round((n%2==1 and -1 or 1)*(4+k*(2+n%4)))
    local y=min(87,55+round(k*k*1.91-(n%5+4)*k+n*.38))
    loz(w1,x,y,3,2) loz(n%2==1 and g4 or w4,x,y,2,1) dot(g6,x,y-1)
   end
  elseif tag=='Mend' then
   for n=1,3 do star(g7,36+n*6+round(5*sin(k+n)),64-((4*k+9*n)%28),1+n%2) end
  end
 end)
end,6)
bell:close() villager:close() releaseOld()
