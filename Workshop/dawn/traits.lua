-- Foxfire of the tidal pines. Two distinct tails are kept apart.
local H=Human
local function foot(k,front,far,run,still,bob)
 local q=k+(front and 0 or (run and 3 or 2))+(far and (run and 1 or 4) or 0)
 local dx=still and (far and 4 or -4) or run and cycle(q,16,10,1,-9,-15,-11,-4,10) or cycle(q,8,4,0,-4,-8,-8,-4,5)
 local h0=still and 0 or run and cycle(q,6,0,0,0,3,9,13,9) or cycle(q,0,0,0,0,1,4,6,3)
 local top=(front and 94 or 54)+(far and 2 or -1)
 local x=top+dx+(front and 2 or -2)
 local y=91-h0
 local u=(front and top+round(dx*.49)-2 or top+round(dx*.33)+6)
 local v=74+round(bob*.31)-round(h0*.47)
 local jx=front and round(.33*u+.67*x)-3 or round((u+x)*.5)-7
 local jy=y-8
 local mid=far and w1 or r2
 H.capsule(top,59+bob,u,v,5,r0)
 H.capsule(top,59+bob,u,v,4,far and w2 or r4)
 H.capsule(u,v,jx,jy,3,w0);H.capsule(u,v,jx,jy,2,mid)
 H.capsule(jx,jy,x,y-3,2,n0);H.capsule(jx,jy,x,y-3,1,w1)
 if not far then
  line(r6,top-3,62+bob,u-3,v)
  line(w5,u-1,v,jx,jy-1);line(g3,jx-2,jy,jx+2,jy-1)
  dot(g6,jx,jy-1)
 end
 poly(n0,{x-3,y-4,x+2,y-5,x+6,y-2,x+6,y,x-3,y})
 poly(far and n1 or w1,{x-2,y-4,x+2,y-4,x+5,y-2,x+5,y-1,x-2,y-1})
 h(far and w2 or t5,x+1,x+4,y-2)
 if not far then dot(s6,x+4,y-1) end
end
local function tails(k,far,run,bob)
 local d=round(3*sin(phase(k)+(far and 1.6 or 0)))
 local y=run and -7 or 0
 local u=far and 1 or 6
 local function sweep(col,p)
  poly(col,p)
 end
 if far then
  sweep(r0,{52,55,38,54,29,51,25,45+d,18,44+d,12,39+d,7,30+d,15,34+d,19,34+d,17,31+d,29,34+d,43,45,54,47})
  sweep(r2,{52,54,38,53,30,49,25,44+d,17,43+d,10,33+d,16,36+d,25,38+d,20,33+d,30,37+d,41,45,48,48})
  sweep(w6,{23,42+d,18,42+d,14,39+d,10,33+d,16,36+d,25,37+d,20,33+d,24,35+d,29,39+d})
  path(s6,{11,34+d,16,36+d,20,36+d,25,37+d})
  path(r5,{25,36+d,29,37+d,39,45,43,46})
  return
 end
 sweep(r0,{55,54,43,55,32,60+y,25,61+y,16,57+d+y,19,62+d+y,7,55+d+y,10,63+d+y,18,71+d+y,26,73+d+y,24,76+d+y,39,72+y,49,67,55,62})
 sweep(r4,{54,55,43,56,32,61+y,25,62+y,18,59+d+y,21,64+d+y,9,57+d+y,12,64+d+y,19,70+d+y,28,72+d+y,27,74+d+y,39,71+y,49,65,54,60})
 sweep(r2,{17,66+d+y,28,69+d+y,33,68+y,43,64+y,51,62,47,66,34,71+y,27,74+d+y,29,71+d+y,21,69+d+y})
 sweep(r5,{17,62+d+y,26,62+y,33,62+y,44,56,49,57,40,61+y,34,65+y,25,65+y})
 sweep(s6,{9,57+d+y,21,64+d+y,18,59+d+y,25,62+y,29,64+y,26,65+y,31,69+y,25,68+y,27,71+d+y,19,70+d+y,12,64+d+y})
 path(s7,{10,58+d+y,18,63+d+y,21,64+d+y,20,61+d+y,25,63+y})
 path(s4,{14,66+d+y,19,69+d+y,23,70+d+y,22,68+d+y,28,68+y})
 path(r6,{29,61+y,33,61+y,43,56,50,56})
end
local function fox(k,tag,rider)
 local run=tag=='Dash'
 local walk=tag=='Walk'
 local still=not (run or walk)
 local bob=run and cycle(k,0,-3,-4,-2,0,1,0,-1) or walk and cycle(k,0,-1,-1,0,0,-1,-1,0) or 0
 local dip=tag=='Howl' and cycle(k,0,-4,-8,-10,-10,-9,-5,-2) or cycle(k,0,0,-1,-1,-1,0,0,0)
 local d=cycle(k,1,0,-1,-1,-1,0,1,1)
 ink('01  Far tail',p4,function() move(0,bob) tails(k,true,run,bob) end)
 ink('02  Far paws',r2,function() foot(k,true,true,run,still,bob) foot(k,false,true,run,still,bob) end)
 ink('03  Near tail',r5,function() move(0,bob) tails(k,false,run,bob) end)
 ink('04  Near paws',w4,function() foot(k,true,false,run,still,bob) foot(k,false,false,run,still,bob) end)
 ink('05  Russet coat',r4,function()
  move(0,bob)
  poly(r0,{41,58,44,51,52,48,63,49,75,50,84,48,90,40,97,35,106,37,111,49,108,58,103,66,97,70,85,69,72,66,66,66,56,71,47,69})
  poly(r3,{42,58,45,52,53,49,65,50,75,51,83,49,93,39,104,39,109,48,107,57,100,66,94,69,83,67,75,64,69,64,57,70,48,68})
  poly(r4,{42,57,46,52,53,49,61,50,73,52,85,49,94,40,101,41,105,49,96,60,91,63,80,63,66,60,57,67,51,68,46,64})
  poly(r5,{44,55,49,51,55,50,62,52,87,50,89,55,66,56,59,59,51,62,47,60})
  path(r6,{43,56,47,52,53,49,60,50,68,52})
  line(r7,48,51,54,50)
  poly(t6,{62,63,72,64,83,61,91,61,96,67,91,68,76,65,68,65})
  path(s7,{69,64,77,64,89,62})
  line(r3,49,66,55,60)
  h(r6,48,53,57)
  oval(r2,94,64,4,4)
  poly(r5,{89,58,97,57,98,60,95,66,91,65})
  line(r6,90,61,92,65)
 end)
 ink('06  Ruff',s6,function()
  move(0,bob)
  poly(r0,{84,47,91,42+dip,88,38+dip,101,34+dip,113,36+dip,113,45+dip,116,54+dip,112,53,114,60,110,58,104,68,100,64,96,66,95,60,89,62,90,56,82,55})
  poly(s4,{86,47,93,43+dip,90,39+dip,101,35+dip,111,37+dip,111,46+dip,114,52+dip,110,51,112,58,109,56,103,66,101,62,97,64,96,58,90,60,92,55,85,54})
  poly(s6,{87,49,95,43+dip,105,40+dip,111,46+dip,113,51+dip,108,49,110,55,103,62,102,59,98,62,97,55,92,57,94,53,86,53})
  path(s7,{90,51,98,47+dip,104,45+dip,111,46+dip})
  poly(t7,{95,49,100,50,98,55,104,51,102,58,110,51,108,47,101,46})
  path(b1,{91,45+dip,95,52,102,57,110,55})
  path(b5,{92,45+dip,96,51,102,56,109,54})
  loz(j1,101,57,4,5);loz(g5,101,57,3,4);loz(b2,101,57,2,3);dot(b7,100,56)
 end)
 ink('07  Ears and muzzle',r5,function()
  move(0,bob+dip)
  local lift=tag=='Howl' and -dip or 0
  poly(w0,{99,37,92,28,92-d,18,103,24,107,29,113,26,121,16+d,122,27,118,34,124,39,132,42-lift,133,46-lift,126,50-lift//2,115,52,105,48,94,48,98,43,90,41})
  poly(r4,{100,38,94,28,94-d,21,102,26,106,30,114,28,120,19+d,121,26,117,34,123,40,130,42-lift,126,47-lift//2,112,49,106,46,97,47,100,42,93,41})
  poly(w1,{94-d,21,100,25,104,33,96,29})
  poly(p4,{96-d,24,100,27,102,31,98,29})
  poly(w1,{115,28,120,19+d,119,26,117,31})
  poly(p5,{117,28,119,23+d,119,27})
  poly(r5,{96,39,103,32,111,29,117,32,121,39,110,38,107,42,99,40})
  poly(s6,{95,41,107,41,112,37,119,42,126,42-lift,132,43-lift,129,47-lift,124,49-lift//2,116,51,105,47,98,47,102,44})
  path(s7,{96,41,106,42,111,38,117,42,124,44-lift,128,43-lift})
  poly(r6,{102,33,108,29,115,30,118,35,112,33,109,35})
  line(r7,104,32,111,30)
  poly(n0,{107,36,112,37,115,38,114,40,110,39})
  if k~=6 then h(g5,111,113,38);dot(g7,112,38) end
  dot(n0,120,37)
  line(w1,120,47,129,46-lift)
  if lift>5 then
   poly(w0,{119,47,129,43-lift,127,47,122,48})
   line(r4,123,46,126,45)
   dot(s7,126,40)
  end
  oval(n0,131,43-lift,2,1)
  h(n5,130,131,42-lift)
  path(r5,{101,43,104,43,107,45})
  dot(t7,106,37)
 end)
 ink('08  Saddle & reins',b5,function()
  move(22,7+bob)
  Equine.saddle(rider==queenID and Equine.sea or Equine.claret,false)
  if rider then
   rope(w2,64,38,90,39+dip,4)
   rope(w6,65,38,89,38+dip,4)
   loz(g4,90,39+dip,1,1)
  end
 end)
 if rider then
  for j=7,10 do
   ink(string.format('%02d  ',j+2)..({'Mantle','Rider','Hair','Crown'})[j-6],j==10 and g5 or w5,function()
    local f=run and k+17 or walk and k+9 or k+1
    local v=cycle(k,0,-1,-1,0,0,-1,-1,0)
    local a=run and cycle(k,-2,-1,1,2,1,0,-1,-2) or walk and v or 0
    oldpart(rider,f,j,22,7+bob-a)
   end)
  end
 end
 ink('13  Foxfire',b6,function()
  for i=0,5 do
   local p=(k+3*i)%8
   local u=17+i*6+round(3*cos(phase(k+i)))
   local h=61-p*2-(run and 7 or 0)
   if p==3 then star(b7,u,h,1) else dot(p<4 and b5 or b6,u,h) end
  end
  if tag=='Howl' and k>=2 then
   for j=0,2 do
    local d=(j+k)%5
    local x=131+d*2
    path(t7,{x,24-d,x+2,29-d,x+1,33-d})
   end
  end
 end)
end
local foxTags=tags({'Idle',8,151},{'Walk',8,110},{'Dash',8,78},{'Howl',8,135})
job('Relics','Foxfire',144,96,72,92,foxTags,function(k,s) fox(k,s,nil) end,8)
job('Relics','Fox_King',144,96,72,92,foxTags,function(k,s) fox(k,s,kingID) end,8)
job('Relics','Fox_Queen',144,96,72,92,foxTags,function(k,s) fox(k,s,queenID) end,8)
for _,id in ipairs({kingID,queenID}) do
 local stag=id==queenID
 job('Relics',stag and 'White_Stag' or 'Night_Mare',112,88,56,84,tags({'Idle',8,150},{'Walk',8,110},{'Gallop',8,85}),function(k,s,i)
  for j=1,5 do
   ink(olddoc(id).layers[j].name,n4,function()
    oldpart(id,i+1,j)
    if j==4 then
     local bob=s=='Gallop' and cycle(k,-2,-1,1,2,1,0,-1,-2) or s=='Walk' and cycle(k,0,-1,-1,0,0,-1,-1,0) or 0
     move(0,bob)
     local c=stag and s7 or n4
     path(c,{40,44,46,44,52,45,59,44,63,43})
     line(stag and s6 or n3,44,46,53,47)
     if stag then dots(s7,{45,48,48,51,52,48,55,47,56,50}) end
    end
   end)
  end
 end,8)
end


local function spirit(k,tag)
 local open=tag=='Awake'
 local half=tag=='Offering'
 local y=round(2*sin(phase(k)))
 local sigil=open and b6 or half and t5 or q4
 locked('01  Stepped dais',m5,function()
  stone(38,138,153,171,8,3,126)
  coping(32,136,159,6,0)
  coping(30,147,162,6,-1)
  coping(26,154,166,7,-1)
  coping(22,162,170,9,-1)
  for _,x in ipairs({41,151}) do
   stone(x-9,87,x+9,140,8,3,711+x)
   coping(x-12,81,x+12,6)
   coping(x-11,96,x+11,6,-1)
   coping(x-12,126,x+12,5)
   coping(x-13,131,x+13,5,0)
   loz(q0,x,111,8,11);loz(q4,x,111,7,9);loz(q1,x,111,5,7)
   rect(q1,x-3,71,x+3,79)
   loz(w3,x,76,10,5)
   h(g3,x-12,x+12,73);h(w6,x-10,x+10,74)
  end
  for i=0,8 do
   local x=64+i*8
   stone(x-2,126,x+3,134,6,4,x*5)
  end
 end)
 locked('02  Shrine back',q4,function()
  arch(e0,96,77,39,131)
  arch(q2,96,77,36,130)
  arch(q1,96,77,30,130)
  arch(e0,96,77,25,128)
  rim(96,77,37,132,6)
  for _,x in ipairs({56,136}) do
   post(x-3,71,x+3,131,-1)
   h(t7,x-3,x+3,71)
   bind(x-3,87,x+3,true)
   bind(x-3,115,x+3,true)
  end
  for _,x in ipairs({60,132}) do
   pole(x,40,71)
   finial(x,37,2)
  end
  brace(60,45,96,20,4,0);brace(132,45,96,20,4,-1)
  brace(51,44,96,15,3,1);brace(141,44,96,15,3,0)
  h(w7,94,98,12)
  finial(96,11,3)
  rope(w2,40,80,75,57,5);rope(w2,150,80,117,57,5)
  for _,x in ipairs({72,120}) do
   post(x-6,126,x+6,136,1)
   h(w6,x-5,x+5,127)
  end
 end)
 ink('03  Stone fox mask',q5,function()
  move(96,78)
  local f=tag=='Awake' and q or e
  for _,d in ipairs({-1,1}) do
   local function half(c,p)
    for j=1,#p,2 do p[j]=d*p[j] end
    poly(c,p)
   end
   half(n0,{0,-36,12,-33,27,-45,29,-50,32,-39,31,-21,27,-9,38,-3,31,1,40,9,28,8,30,18,14,15,10,28,0,35})
   half(f[4],{0,-35,13,-31,25,-42,29,-47,30,-37,29,-23,24,-9,35,-3,27,1,36,7,24,6,27,15,12,13,8,26,0,32})
   half(f[6],{0,-32,15,-28,27,-40,29,-44,26,-25,20,-8,27,-4,21,1,13,-2,6,9,0,17})
   half(f[2],{16,-27,28,-41,25,-25,20,-19,21,-27})
   half(f[5],{0,-27,7,-19,15,-17,19,-12,7,-9,3,4,0,12})
   half(n1,{5,0,7,-6,24,-10,17,-2,10,1})
   half(sigil,{7,-2,10,-5,21,-8,16,-4,10,-2})
   half(f[7],{3,11,9,4,20,4,24,2,31,6,20,6,15,10,11,8,6,19,0,20})
   path(f[6],{d*25,10,d*19,10,d*10,15,d*5,26})
   line(f[7],d*12,-30,d*21,-34)
   path(f[4],{d*3,-13,d*7,-19,d*16,-22})
   if open then line(g7,d*11,-4,d*16,-5) end
  end
  loz(g1,0,-20,9,13) loz(g4,0,-20,7,11) loz(q0,0,-20,6,9)
  loz(sigil,0,-20,4,7)
  loz(n0,0,15,7,5) loz(q2,0,14,5,3) h(n5,-3,3,13)
  vert(n1,0,18,29)
  path(f[6],{-4,21,0,22,4,21})
  if open then star(g7,0,-20,cycle(k,0,1,2,3,4,3,2,1)) end
 end)
 ink('04  Totem and offerings',g5,function()
  for _,x in ipairs({41,151}) do
   loz(sigil,x,111,3,5)
   if open then
    flame(x,72,21,k+(x%7))
    dot(g7,x,111)
   elseif half then flame(x,72,10,k) end
  end
  beam(69,123,123,129)
  for i=0,2 do
   local x=80+i*16
   if open or half and i<2 then stamped(x,118,i==0 and 7 or i==1 and 0 or 1,k==i+2)
   else oval(n0,x,119,5,5);oval(q3,x,119,4,4);oval(q1,x,119,3,3) end
  end
  if open then
   for i=0,13 do
    local a=(i+k)%8
    local x=47+i*7+round(3*sin(i+a*.6))
    star(a%2==1 and b7 or b5,x,125-(a*9+i%5*4),a==3 and 1 or 0)
   end
  end
 end)
 locked('05  Climbing vines',l5,function()
  for _,x in ipairs({36,154}) do
   foliage(x,83,8,4,131+x);ivy(x-5,83,25,513+x);ivy(x+2,84,13,51+x)
   foliage(x,136,15,5,761+x,-1);ivy(x-5,138,18,92+x)
   foliage(x,161,20,8,123+x,-1)
   grass(x+5,171,10,8,x)
  end
  sillgarden(10,171,65,624);sillgarden(118,171,182,442)
  foliage(62,38,6,4,221);ivy(58,38,23,755)
  foliage(130,42,7,3,83);ivy(132,43,27,931)
 end)
end
job('Relics','Fox_Shrine',192,176,96,172,tags('Dormant',{'Offering',8,126},{'Awake',8,136}),spirit,17)
-- A standing beacon stone and six relics give map designers an activation set.
job('Relics','Waystone',104,136,52,132,tags('Sealed',{'Kindled',8,142}),function(k,tag)
 locked('01  Granite',q4,function()
  stone(22,110,82,131,7,4,941)
  coping(18,121,86,6,0);coping(15,126,89,5,-1)
  poly(n0,{30,106,33,29,37,14,53,7,70,20,76,107})
  poly(m3,{31,105,34,30,38,16,53,9,68,21,74,106})
  poly(m5,{33,102,36,31,39,17,52,10,54,30,52,93})
  poly(m4,{39,91,40,27,56,14,64,23,66,92})
  line(m6,33,84,37,22)
  coping(27,105,77,6,0); coping(25,110,79,6,-1)
  loz(m1,52,52,18,34);loz(m5,52,51,16,32);loz(q1,52,51,14,29)
  for _,u in ipairs({42,52,62}) do loz(e1,u,92,4,7) end
  path(m2,{34,80,41,76,44,79,53,81})
  h(m3,57,62,24);h(m6,38,46,28)
 end)
 ink('02  Lens',b5,function()
  local active=tag=='Kindled'
  local c=active and b6 or q3
  ring(52,51,11,2,{c,c})
  loz(c,52,51,5,21);loz(q0,52,51,3,9)
  for j=0,2 do loz(c,42+j*10,92,2,5) end
  if active then
   loz(b5,52,51,2,7);loz(g6,52,51,1,5)
   star(g7,52,51,cycle(k,0,1,2,3,4,3,2,1))
   for i=1,8 do
    local a=(i+k)%8
    dot(a%2==1 and q6 or b7,22+i*7+round(3*cos(i+a)),120-a*7-i%3*10)
   end
  end
 end)
 locked('03  Ivy',l3,function()
  foliage(36,97,10,4,327);ivy(35,99,18,421)
  foliage(70,114,9,6,723);ivy(74,116,10,341)
  grass(21,131,9,9);grass(84,131,8,6);rock(72,131,4)
 end)
end,9)
job('Relics','Keepsakes',40,40,20,20,tags('Sun','Moon','Feather','Pearl','Compass','Key','Bell','Cinder'),function(k,tag,i)
 ink('01  Ornamental frame',g4,function()
  local c=cycle(i,r,b,q,p,t,w,g,r)
  oval(n0,20,20,16,16);oval(g3,20,20,15,15)
  oval(c[2],20,20,13,13);ring(20,20,12,1,{c[4]})
  for j=0,3 do
   local x=20+round(cos(j*pi*.5)*15) local y=20+round(sin(j*pi*.5)*15)
   loz(w1,x,y,3,3);loz(g5,x,y,2,3);dot(g7,x-1,y)
  end
 end)
 ink('02  Charm',b5,function()
  if i==0 then
   oval(g5,20,20,7,7);oval(g6,19,19,5,5)
   for j=0,7 do
    local a=phase(j)
    line(g5,20+9*cos(a),20+9*sin(a),20+12*cos(a),20+12*sin(a))
   end
  elseif i==1 then
   oval(b7,20,19,9,9);oval(b1,24,16,8,8);star(g7,23,17,2)
  elseif i==2 then useart('Forage',1,4,4)
  elseif i==3 then useart('Forage',4,4,4)
  elseif i==4 then
   loz(g6,20,20,10,3);loz(g5,20,20,3,12)
   line(r5,20,20,25,13);oval(w2,20,20,2,2)
  elseif i==5 then
   ring(24,15,5,3,{t5,g5,t7});lineband(g5,21,18,12,28,3)
   lineband(g6,14,26,17,29,2);lineband(g6,17,23,20,26,2)
  elseif i==6 then
   poly(g4,{12,25,15,20,16,14,20,11,24,14,25,20,28,25})
   h(g6,12,28,25);h(g2,15,25,21);line(g6,13,23,17,14);loz(g5,20,27,2,2)
  else flame(20,30,21,2) end
 end)
end,4)

