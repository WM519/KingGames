-- Tidewatch · the purse, carved coin slots and issued equipment
job('HUD','Purse',40,40,20,20,tags('Empty','Light','Half','Rich','Full'),function(k,tag,jj)
 local mid=22
 local left,right=10-jj,29+jj
 local bottom=31+jj
 ink('01  Rawhide bag',w4,function()
  poly(j0,{11,6,17,8,22,7,27,5,29,7,26,13,26,16,right,21,right+1,27,right-1,bottom-3,right-6,bottom,13,bottom,left+1,bottom-3,left-2,26,left,21,14,16,14,12,10,8})
  poly(w3,{12,8,17,10,23,8,27,7,25,13,25,16,right-1,21,right,26,right-2,bottom-4,right-6,bottom-1,14,bottom-1,left+2,bottom-4,left-1,26,left+1,21,15,16,15,12})
  poly(w4,{15,15,23,15,right-3,22,right-3,26,right-5,bottom-4,18,bottom-2,left+4,bottom-4,left,26,left+2,20})
  poly(w5,{15,16,19,18,14,21,left+4,26,left+7,bottom-3,left+2,bottom-6,left+1,24})
  path(w6,{15,17,left+3,21,left+1,25,left+2,27})
  path(w2,{20,16,18,20,19,22}) path(w3,{23,18,right-6,21,right-5,25})
  h(w2,15,24,bottom-2)
  if jj==0 then
   line(w1,13,24,19,28) h(w2,14,24,27) h(w5,19,24,26)
  end
 end)
 ink('02  Opening & change',g5,function()
  poly(w1,{10,8,14,6,19,8,25,5,30,8,26,14,15,14})
  if jj>0 then
   for i=1,jj do
    local x=cycle(i-1,18,24,14,21)
    local y=cycle(i-1,12,10,9,7)
    oval(g1,x,y,4,4) oval(g4,x,y-1,3,3)
    h(g6,x-2,x+1,y-3) vert(g5,x-2,y-2,y+1)
    dot(g7,x-1,y-3) vert(g2,x,y-1,y+1)
   end
  end
  poly(w2,{10,8,17,12,21,10,25,12,29,8,26,15,15,15})
  path(w5,{11,9,17,12,21,11,25,12,28,9})
 end)
 ink('03  Knotted cord',b4,function()
  rect(j0,13,13,27,16) h(b3,13,27,14)
  h(b5,14,21,14) h(b6,15,18,13)
  path(b2,{15,15,11,17,10,20,12,21,15,18,15,15,16,18,14,23})
  path(b5,{16,15,12,17,11,20,13,19,15,17,14,22})
  dot(g5,14,23)
  oval(j1,21,16,2,2)
  vert(g5,21,15,19)
 end)
 ink('04  Coin seal',g5,function()
  if jj>0 then
   oval(g1,21,23,6,6) stamped(21,23,0,false)
   if jj==4 then star(g7,25,19,1) end
  else
   oval(w1,21,22,5,5) oval(w3,21,22,4,4)
   h(w6,18,24,21) h(j1,18,24,22)
  end
 end)
end,5)
job('HUD','Cost',22,22,11,11,tags('Open','Paid','Short','Next','Locked','Refund'),function(k,tag)
 ink('01  Rim',w4,function() shift(1,1)
  oval(n0,10,10,9,9)
  oval(tag=='Paid' and g3 or tag=='Short' and r3 or tag=='Next' and b5 or tag=='Locked' and n3 or w5,10,10,8,8)
  oval(n1,10,10,7,7)
  if tag=='Open' or tag=='Next' then
   local c=tag=='Next' and b7 or g6
   path(c,{3,8,5,5,8,3,12,3,15,5})
   dot(c,16,14)
  end
 end)
 ink('02  Value',g5,function() shift(1,1)
  if tag=='Paid' then stamped(10,10,0,true)
  elseif tag=='Short' then
   chain(r4,{6,6,14,14},3) chain(r4,{6,14,14,6},3)
   line(r7,6,5,13,12) line(r6,7,12,14,5)
  elseif tag=='Next' then
   loz(b3,10,10,5,5) loz(b6,10,10,3,3) dot(b7,10,10)
  elseif tag=='Locked' then
   box(n5,8,6,12,10) rect(n4,6,9,14,14)
   h(n6,7,13,9) vert(n0,10,11,13)
  elseif tag=='Refund' then
   path(b6,{5,9,9,6,13,7,15,10,13,14,8,14}) poly(b6,{5,6,5,11,9,10})
  else oval(n3,10,10,4,4) oval(n1,10,10,3,3) end
 end)
end)
local function warningArrow(x,y,left,t)
 local f=left and 1 or -1
 local a=cycle(t,0,1,2,2,1,0,0,0)
 with(x-a*f,y,function()
  local function fill(c,p)
   for j=1,#p,2 do p[j]=p[j]*f end
   poly(c,p)
  end
  fill(r0,{-11,0,2,-11,2,-7,12,-7,7,0,12,7,2,7,2,11})
  fill(r3,{-9,0,1,-9,1,-6,10,-6,5,0,10,6,1,6,1,9})
  fill(r4,{-8,0,-1,-6,0,-5,8,-5,4,0,8,4,-1,4,-1,6})
  path(g5,{-7*f,0,-1*f,-5,-1*f,5,-7*f,0})
  h(g6,-1,1,0)
  if a==2 then dot(g7,-7*f,0) h(g6,-1,1,-5) end
 end)
end
job('HUD','Alarm',40,32,20,16,tags({'Left',8,96},{'Right',8,96}),function(k,tag)
 local left=tag=='Left'
 ink('01  Pennant',r4,function() warningArrow(20,16,left,k) end)
 ink('02  Horn signal',g5,function()
  local u=left and 23 or 17
  vert(n0,u-1,12,16) vert(g6,u,12,16) h(g7,u-1,u,12) h(g5,u-1,u,19)
  local d=cycle(k,0,2,3,2,0,0,-1,-1)
  local dir=left and 1 or -1
  if d>0 then
   line(r6,20-14*dir,16-d,20-16*dir,16)
   line(r6,20-14*dir,16+d,20-16*dir,16)
  end
 end)
end,8)
job('HUD','Signals',24,24,12,12,tags('Recruit','Build','Repair','Attack','Guard','Collect','Left','Right','Continue','Retry','Aim','Rest'),function(k,tag)
 ink('01  Compass setting',n4,function()
  local c=(tag=='Attack' or tag=='Retry') and r or b
  poly(n0,{1,12,4,4,12,1,20,4,22,12,20,20,12,22,4,20})
  oval(c[3],12,12,10,10) oval(c[2],12,12,8,8)
  path(c[6],{3,9,6,5,10,3}) h(c[5],16,18,19)
 end)
 ink('02  Glyph',g6,function()
  if tag=='Recruit' then
   oval(s7,10,9,3,3)
   poly(s6,{4,17,7,13,13,13,15,17,10,19})
   h(g5,14,20,11) vert(g5,17,8,14) dot(g7,17,11)
  elseif tag=='Build' then
   lineband(w5,7,18,15,8,3) line(w7,7,17,15,9)
   chain(n5,{9,6,18,14},5) line(n7,10,5,18,12) line(g4,12,11,15,8)
  elseif tag=='Repair' then
   rect(b6,5,10,19,14) rect(b6,10,5,14,19)
   h(s7,5,18,10) h(s7,10,14,5)
  elseif tag=='Attack' then
   for _,f in ipairs({-1,1}) do
    lineband(n5,12-6*f,6,12+5*f,17,3)
    line(n7,12-6*f,6,12+5*f,17)
    line(g5,12+1*f,17,12+5*f,13)
   end
  elseif tag=='Guard' then
   poly(g4,{6,6,12,5,18,6,17,15,12,20,7,15})
   poly(b3,{7,7,12,6,17,7,16,14,12,18,8,14})
   loz(g6,12,11,2,4) h(g5,8,16,11)
  elseif tag=='Collect' then stamped(12,12,0,true)
  elseif tag=='Continue' then chain(g6,{6,11,11,16,18,7},3)
  elseif tag=='Retry' then
   chain(g5,{6,10,10,6,15,6,19,11,17,16,13,19,9,18},2)
   poly(g6,{5,6,5,13,12,12})
  elseif tag=='Aim' then
   ring(12,12,6,2,{g4,g6}) star(g6,12,12,2)
   vert(g5,12,4,7) vert(g5,12,17,20) h(g5,4,7,12) h(g5,17,20,12)
  elseif tag=='Rest' then
   oval(g6,12,12,6,6) oval(b1,15,9,5,5) star(g7,15,9,1)
  else
   local f=tag=='Left' and -1 or 1
   chain(g6,{12-3*f,5,12+4*f,12,12-3*f,19},4)
  end
 end)
end,6)


-- Decorative award plaques. No text is baked into the art.
function panel(x,y,X,Y,tone)
 local c=tone or b
 local function frame(co,d)
  local x1,y1,x2,y2=x+d,y+d,X-d,Y-d
  rect(co,x1+2,y1,x2-2,y2)
  rect(co,x1,y1+2,x2,y2-2)
  rect(co,x1+1,y1+1,x2-1,y2-1)
 end
 frame(n0,0) frame(w3,1) frame(g4,2) frame(j1,3) frame(c[2],4)
 h(c[3],x+6,X-6,y+5)
 h(n1,x+7,X-7,Y-5)
 for _,xx in ipairs({x+5,X-5}) do
  for _,yy in ipairs({y+5,Y-5}) do
   loz(j0,xx,yy,4,4) loz(g3,xx,yy,3,3)
   loz(g6,xx,yy,2,2) dot(c[3],xx,yy)
   dot(g7,xx,yy-1)
  end
 end
 h(g6,x+9,x+14,y+2); h(g6,X-14,X-9,y+2)
end
job('HUD','Panel',80,40,40,20,tags('Tide','Ruby','Slate'),function(k,tag)
 ink('01  Nine patch',w5,function() panel(1,1,78,38,tag=='Tide' and b or tag=='Slate' and q or r) end)
 ink('02  Highlights',g6,function() h(g7,10,13,3) h(g6,64,68,36) end)
end)
job('HUD','Outcome',104,84,52,42,tags({'Dawn',8,145},{'Broken',8,145}),function(k,tag)
 local good=tag=='Dawn'
 local c=good and b or r
 ink('01  Swallowtails',c[4],function()
  for _,f in ipairs({1,-1}) do
   local function p(co,pts)
    for i=1,#pts,2 do pts[i]=52+f*pts[i] end
    poly(co,pts)
   end
   p(n0,{5,39,27,38,47,31,44,42,49,48,34,51,17,51})
   p(c[4],{6,40,26,40,45,33,42,42,46,47,32,49,16,50})
   p(c[3],{25,40,42,36,39,43,43,47,24,47})
   line(g4,52+35*f,48,52+44*f,46)
   line(c[6],52+32*f,39,52+44*f,34)
   p(c[2],{18,44,35,51,33,56,23,59,6,52})
   p(n0,{15,40,19,58,12,78,8,71,0,75,2,51})
   p(c[3],{14,41,18,58,12,75,9,69,1,73,3,51})
   line(g5,52+4*f,60,52+3*f,71)
   line(c[6],52+14*f,58,52+11*f,70)
  end
 end)
 locked('02  Bronze compass',g4,function()
  oval(j0,52,38,28,28)
  oval(w3,52,38,27,27)
  oval(g4,52,37,26,26)
  oval(g6,52,36,25,25)
  oval(j1,52,37,24,24)
  oval(q0,52,37,22,22)
  for i=0,15 do
   local a=i*pi/8
   local x=52+round(25*cos(a)) local y=37+round(25*sin(a))
   if i%4==0 then
    loz(j0,x,y,5,5) loz(g4,x,y,4,4) loz(g6,x,y,2,2) dot(j2,x,y)
   else dot(w2,x,y) dot(g7,x,y-1) end
  end
 end)
 ink('03  Sun and crown',g6,function()
  if good then
   local rise=cycle(k,1,1,0,0,-1,-1,0,0)
   oval(b2,52,37,21,21)
   for j=0,8 do
    local a=pi+j*pi/8
    local rad=16+cycle(j+k,1,2,3,2,1,0,0,0)
    line(g5,52+round(cos(a)*12),41+round(sin(a)*12),52+round(cos(a)*rad),41+round(sin(a)*rad))
   end
   oval(g3,52,41+rise,11,11) oval(g5,52,41+rise,10,10) oval(g6,52,41+rise,8,8)
   oval(g7,52,41+rise,5,5)
   h(g7,33,71,41)
   for i=0,12 do
    local w0=round(math.sqrt(22^2-(i+5)^2))-1
    h(i<5 and b4 or b3,52-w0,52+w0,42+i)
    local q=round(2*sin(phase(k)+i*4))
    if i%2==1 then h(i<7 and g6 or g4,47+q+i//3,56+q-i//5,i+42) end
   end
   h(b6,37,43,44);h(b5,61,66,47)
  else
   oval(r1,52,37,21,21)
   poly(r2,{36,34,45,29,60,31,70,34,67,45,60,53,42,49})
   poly(j1,{36,29,45,34,49,26,53,37,48,40,50,46,41,48})
   poly(g4,{37,31,45,36,49,29,51,36,46,40,49,45,41,46})
   path(g6,{38,33,42,43,48,43})
   poly(j1,{54,31,59,37,69,30,64,47,54,46,51,40,56,38})
   poly(g5,{56,33,59,39,67,33,63,45,55,44,53,41,58,39})
   line(g7,65,36,62,43)
   loz(r2,45,40,1,2) loz(r2,60,41,2,1)
   path(r6,{53,26,56,33,52,38,49,40,52,46,50,53})
   dots(g7,{51,36,52,37,51,42})
   for i=0,3 do
    local j=(k+2*i)%8
    dot(j<4 and g4 or r4,38+i*8+round(sin(i+j)),32-j-i%2*4)
   end
  end
 end)
 ink('04  Glint',g6,function()
  local x,y=good and 33 or 66,good and 21 or 36
  star(g7,x,y,cycle(k,0,1,2,1,0,0,1,0))
  if k>=5 then star(g6,71,49,k==6 and 1 or 0) end
 end)
end,8)


-- Four hand-lettered 32-pixel characters. The cut brass edge is also editable.
local function titleGlyph()
 local function li(x,y,X,Y,w) lineband(g5,x,y,X,Y,w or 3) end
 local function horiz(x,y,X,ht)
  rect(g5,x,y,X,y+(ht or 2)-1)
  dot(g5,X-1,y-1)
 end
 local function down(x,y,Y,w) rect(g5,x,y,x+(w or 3)-1,Y) end
 local function tail(x,y,n)
  h(g5,x-n,x+1,y) h(g5,x-n+1,x+1,y+1) h(g5,x-1,x+1,y+2)
 end
 -- 守
 with(10,7,function()
  li(13,1,16,4,4)
  horiz(3,6,29)
  li(3,5,1,11) dot(g5,0,12)
  poly(g5,{26,7,31,6,27,11,24,12})
  horiz(1,14,30,3)
  down(20,10,28,4) tail(22,28,6)
  poly(g5,{6,18,10,19,14,23,12,26,10,26,9,23})
 end)
 -- 潮
 with(50,7,function()
  poly(g5,{0,2,4,3,6,5,5,7,3,7}) poly(g5,{0,11,4,12,6,15,3,16})
  poly(g5,{0,25,2,25,6,18,5,29,2,31})
  horiz(7,5,18);down(12,1,9)
  down(8,9,20);down(15,9,20)
  horiz(9,9,17);horiz(9,14,17);horiz(9,19,17)
  horiz(6,23,19);down(12,20,31)
  down(21,3,19);li(22,19,20,26)
  li(20,26,17,31,2)
  down(29,3,29);horiz(21,3,31)
  horiz(23,10,30);horiz(23,18,30)
  tail(30,29,5)
 end)
 -- 之
 with(91,7,function()
  poly(g5,{11,1,16,3,18,6,15,8,13,7})
  horiz(4,10,27,3)
  poly(g5,{22,11,26,10,28,12,19,19,10,23,16,18})
  poly(g5,{1,25,5,22,10,22,17,25,22,26,32,25,29,30,23,31,16,30,8,25,4,27,2,30,0,29})
  line(g5,28,10,29,12)
 end)
 -- 夜
 with(132,7,function()
  li(13,1,16,4,4);horiz(2,6,31,2)
  poly(g5,{7,9,11,9,7,16,1,21,0,20,5,13})
  down(6,15,31,3)
  poly(g5,{16,8,20,9,14,17,10,20,10,18})
  horiz(16,12,28,2)
  poly(g5,{25,13,29,12,28,15,24,22,20,26,15,29,10,31,11,29,17,25,22,19})
  poly(g5,{13,16,18,21,23,24,32,27,30,30,27,31,20,27,15,22})
  li(18,16,20,18,2)
 end)
end
job('HUD','Night_Title',176,48,88,24,tags({'Sheen',12,155}),function(t)
 local body=raster(176,48,titleGlyph)
 locked('01  Inked contour',n1,function()
  for pass=0,1 do
   for px in body:pixels() do
    if px()~=0 then
     local x,y=px.x,px.y
     local r=pass==0 and 2 or 1
     rect(pass==0 and n0 or w1,x-r,y-r+1,x+r,y+3+r)
    end
   end
  end
 end)
 locked('02  Gilded faces',g5,function()
  for p in body:pixels() do
   local x,y=p.x,p.y
   if p()~=0 then
    local c=(y<17 and g7 or y<25 and g6 or y<33 and g5 or g4)
    if body:getPixel(x,y-1)==0 then c=g7
    elseif body:getPixel(x,y+1)==0 then c=g3
    elseif body:getPixel(x-1,y)==0 then c=g6 end
    dot(c,x,y)
   end
  end
 end)
 ink('03  Gliding light',g6,function()
  for p in body:pixels() do
   local x,y=p.x,p.y
   local v=x+y*.37-t*19
   if p()~=0 and abs(v)<5 then dot(g7,x,y) end
  end
  if t==2 or t==3 or t==9 then
   local x,y=t==9 and 159 or 39,t==9 and 13 or 13
   star(g7,x,y,t==3 and 1 or 3)
  end
 end)
end,4)

