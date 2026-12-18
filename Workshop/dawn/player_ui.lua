-- Keyboard legends are bitmap drawings and can be edited individually.
local five={
 A={'01110','11011','11011','11111','11011','11011','11011'},
 B={'11110','11001','11001','11110','11001','11001','11110'},
 D={'11110','11001','11001','11001','11001','11001','11110'},
 E={'11111','11000','11000','11110','11000','11000','11111'},
 C={'01111','11000','11000','11000','11000','11000','01111'},
 F={'11111','11000','11000','11110','11000','11000','11000'},
 I={'11111','00100','00100','00100','00100','00100','11111'},
 L={'11000','11000','11000','11000','11000','11000','11111'},
 M={'10001','11011','10101','10101','10001','10001','10001'},
 O={'01110','11001','11001','11001','11001','11001','01110'},
 P={'11110','11001','11001','11110','11000','11000','11000'},
 R={'11110','11001','11001','11110','11100','11010','11001'},
 S={'01111','11000','11000','01110','00001','00001','11110'},
 T={'11111','00100','00100','00100','00100','00100','00100'},
 U={'11001','11001','11001','11001','11001','11001','01110'},
 Q={'01110','11001','11001','11001','11101','11010','01101'},
 W={'10001','10001','10001','10101','10101','10101','01010'},
 X={'10001','10001','01010','00100','01010','10001','10001'},
 Y={'10001','10001','01010','00100','00100','00100','00100'},
 [0]={'01110','11001','11001','11001','11001','11001','01110'},
 [1]={'00100','01100','00100','00100','00100','00100','01110'},
 [2]={'11110','00001','00001','01110','10000','10000','11111'},
 [3]={'11110','00001','00001','01110','00001','00001','11110'},
 [4]={'00010','00110','01010','10010','11111','00010','00010'},
 [5]={'11111','10000','10000','11110','00001','00001','11110'},
 [6]={'01110','10000','10000','11110','10001','10001','01110'},
 [7]={'11111','00001','00010','00100','01000','01000','01000'},
 [8]={'01110','10001','10001','01110','10001','10001','01110'},
 [9]={'01110','10001','10001','01111','00001','00001','01110'}
}
function glyph5(ch,x,y,c,f)
 local rows=five[ch]
 assert(rows,tostring(ch))
 for j,row in ipairs(rows) do
  for i=1,#row do
   if row:sub(i,i)=='1' then
    rect(c,x+(i-1)*f,y+(j-1)*f,x+i*f-1,y+j*f-1)
   end
  end
 end
end
function smallword(word,x,y,colr,scale)
 local sc=scale or 1
 local xx=x-round((#word*6-1)*sc*.5)
 for i=1,#word do glyph5(word:sub(i,i),xx+(i-1)*6*sc,y,colr,sc) end
end
local function arrowDir(x,y,i,c,s)
 local function pos(a,b)
  local ix,iy=cos(pi*.5*i),sin(pi*.5*i)
  return x+round(ix*a-iy*b),y+round(iy*a+ix*b)
 end
 local p={};local function append(a,b) local xx,yy=pos(a,b);p[#p+1]=xx;p[#p+1]=yy end
 append(-s,-1);append(0,-1);append(0,-s*.8);append(s,0);append(0,s*.8);append(0,1);append(-s,1)
 poly(c,p)
end
job('Interface','Keyboard',40,32,20,16,tags('A','D','W','S','Left','Right','Up','Down','Space','Shift','E','Q','Esc','Enter','Tab','Blank'),function(t,tag,i)
 locked('01  Keycap bevel',q3,function()
  rect(n0,4,5,35,28);rect(n0,6,3,33,29)
  rect(n3,5,6,34,26);rect(q2,7,4,32,28)
  rect(n1,6,5,33,23);rect(q3,6,4,33,6)
  h(q6,7,32,4);h(n4,8,31,24);h(q4,10,29,27)
  dots(n5,{5,7,34,7})
 end)
 ink('02  Legend',g6,function()
  if tag=='Blank' then return end
  if #tag==1 then glyph5(tag,15,8,s7,2)
  elseif i<8 then arrowDir(20,14,cycle(i,2,0,3,1),g6,8)
  elseif tag=='Shift' then
   poly(s7,{12,15,20,7,28,15,24,15,24,20,16,20,16,15})
   h(n5,15,24,22)
  elseif tag=='Space' then
   chain(s7,{10,14,10,18,29,18,29,14},2)
  elseif tag=='Enter' then
   chain(g6,{28,9,28,16,15,16},2)
   poly(s7,{16,11,10,16,16,21})
  elseif tag=='Tab' then
   arrowDir(19,14,0,s7,7);vert(g5,29,9,19)
  else smallword('ESC',20,11,s7) end
 end)
end,8)
job('Interface','Gamepad',40,36,20,18,tags('A','B','X','Y','DLeft','DRight','DUp','DDown','LB','RB','LT','RT','Menu','View','LS','RS'),function(k,tag,i)
 local c=cycle(i,b,r,q,g)
 ink('01  Socket',q4,function()
  if i<4 then
   oval(n0,20,18,15,15)
   oval(c[3],20,17,14,14);oval(c[5],20,16,13,13)
   oval(n1,20,17,11,11)
   h(c[7],16,21,4)
  elseif i<=7 then
   rect(n0,4,12,35,23);rect(n0,14,2,25,33)
   rect(q3,5,13,34,22);rect(q3,15,3,24,32)
   rect(n1,6,14,33,21);rect(n1,16,4,23,31)
  elseif i<=11 then
   poly(n0,{3,10,10,5,30,5,36,10,36,27,31,30,8,30,3,27})
   rect(n4,5,10,34,26);rect(n1,6,11,33,24)
   h(n6,10,29,7)
  else
   oval(n0,20,18,15,14);oval(n3,20,17,14,13);oval(n1,20,17,12,10)
  end
 end)
 ink('02  Input',g5,function()
  if i<4 then glyph5(tag,15,10,c[7],2)
  elseif i<8 then
   local j=cycle(i,2,0,3,1);local x,y=round(9*cos(j*pi*.5)),round(9*sin(j*pi*.5))
   arrowDir(20+x,18+y,j,g5,5)
  elseif tag=='Menu' then
   for y=12,23,5 do rect(g6,13,y,27,y+1) end
  elseif tag=='View' then
   box(n7,12,11,23,20);rect(n1,17,15,29,24);box(g6,17,15,29,24)
  else smallword(tag,20,14,s7) end
 end)
end,8)
job('Interface','Mouse',32,40,16,20,tags('Left','Right','Middle','Scroll'),function(k,tag)
 locked('01  Mouse',q5,function()
  oval(n0,16,20,12,17);rect(n0,4,14,28,25)
  oval(q4,16,20,11,16);rect(q4,5,14,27,25)
  oval(n2,16,20,10,14);rect(n2,6,14,26,25)
  vert(n0,16,5,21);h(n0,5,27,20)
  h(q5,13,19,34)
 end)
 ink('02  Pressed',g5,function()
  if tag=='Left' or tag=='Right' then
   local f=tag=='Left' and -1 or 1
   poly(g4,{16+f,6,16+f*6,8,16+f*10,13,16+f*10,19,16+f,19})
   line(g6,16+f*6,9,16+f*9,13)
  end
  oval(j0,16,14,3,6);oval(tag=='Middle' and g5 or q5,16,14,2,5)
  if tag=='Scroll' then arrowDir(16,10,3,g6,5);arrowDir(16,22,1,g6,5) end
 end)
end)
job('Interface','Digits',16,20,8,18,tags('Zero','One','Two','Three','Four','Five','Six','Seven','Eight','Nine','Plus','Minus','Slash','Colon','Infinity','Cross'),function(t,tag,i)
 local function digit(c)
  if i<10 then glyph5(i,3,3,c,2)
  elseif tag=='Plus' then rect(c,2,9,13,10);rect(c,7,4,8,15)
  elseif tag=='Minus' then rect(c,3,9,12,10)
  elseif tag=='Slash' then lineband(c,3,16,12,3,2)
  elseif tag=='Colon' then rect(c,6,5,9,8);rect(c,6,12,9,15)
  elseif tag=='Infinity' then
   chain(c,{8,10,5,7,3,7,2,10,3,13,5,13,8,10,11,7,13,7,14,10,13,13,11,13,8,10},2)
  else lineband(c,3,5,13,15,3);lineband(c,3,15,13,5,3) end
 end
 ink('01  Shadow',n2,function() shift(0,1);digit(j0) end)
 ink('02  Numeral',g5,function() digit(g6) end)
end,8)
local function sigil(x,y,kind)
 with(x,y,function()
  if kind=='Dawn' then
   poly(j0,{-13,-9,0,-13,13,-9,10,5,0,15,-10,5})
   poly(g4,{-12,-8,0,-12,12,-8,9,5,0,14,-9,5})
   poly(r3,{-10,-7,0,-10,10,-7,7,5,0,12,-7,5})
   loz(g5,0,0,8,2);loz(g5,0,0,2,10);loz(g6,0,0,4,4);dot(r3,0,0)
   dots(g7,{-2,-1,0,-6,4,0})
  else
   oval(n0,0,0,14,14);oval(b5,0,0,13,13);oval(b2,0,0,11,11)
   oval(b7,0,0,9,9);oval(b2,4,-3,8,8)
   star(g6,4,-3,3);dot(g7,4,-3)
  end
 end)
end
job('Interface','Coop_Sigils',48,40,24,20,tags('Dawn','Tide','SunLeft','SunRight','MoonLeft','MoonRight','SunMarker','MoonMarker'),function(k,tag,i)
 local sun=i==0 or i==2 or i==3 or i==6
 local dir=(i==3 or i==5) and 1 or -1
 local xx=i>1 and i<6 and 24-5*dir or 24
 ink('01  Player crest',g4,function() sigil(xx,i>5 and 15 or 19,sun and 'Dawn' or 'Moon') end)
 ink('02  Direction',b6,function()
  if i>1 and i<6 then
   local x=xx+dir*18
   poly(n0,{x-dir*3,11,x+dir*7,19,x-dir*3,27})
   poly(sun and g5 or b6,{x-dir*2,13,x+dir*5,19,x-dir*2,25})
   dot(g7,x+dir*4,19)
  elseif i>=6 then
   poly(j1,{18,30,30,30,24,38})
   poly(sun and g5 or b6,{19,31,29,31,24,36})
  else
   loz(j0,35,29,8,9);loz(g3,35,29,7,8);loz(n1,35,29,6,7)
   glyph5(i+1,33,26,s7,1)
  end
 end)
end,4)
job('Interface','Bars',96,24,48,12,tags('Empty','Dawn','Tide','Health','Stamina','Threat','Gold','Ghost'),function(k,tag,i)
 ink('01  Track',n2,function()
  panel(1,1,94,22,q)
  rect(n0,12,7,83,16)
 end)
 ink('02  Gauge',b5,function()
  if i==0 then return end
  local c=cycle(i,q,r,b,r,l,p,g,v)
  rect(c[3],13,8,82,15)
  rect(c[5],13,8,82,13)
  h(c[6],13,82,9);h(c[7],14,29,9)
  for x=23,80,10 do vert(c[3],x,12,15) end
 end)
end,4)
-- Border ornaments are separated from the center fill for resizable windows.
local function controls(t,tag,i)
 local c=({b,r,q,v,g})[i+1]
 ink('01  Border',c[5],function()
  panel(3,4,140,43,c)
  if tag=='Focus' then
   for _,x in ipairs({4,139}) do
    local d=x>72 and -1 or 1
    poly(g5,{x,16,x+d*6,23,x,30})
   end
  end
 end)
 ink('02  Inset',c[3],function()
  rect(tag=='Disabled' and e2 or c[3],14,11,129,36)
  h(c[4],15,128,12)
  if tag=='Pressed' then h(q0,15,128,13);h(q1,15,128,14) end
  h(c[2],15,128,35)
  for _,x in ipairs({11,132}) do
   loz(j1,x,24,4,7);loz(c[6],x,24,2,5)
  end
 end)
end
job('Interface','Buttons',144,48,72,24,tags('Normal','Danger','Pressed','Disabled','Focus'),controls,5)
job('Interface','Selections',144,48,72,24,tags({'Glow',8,135},'Disabled'),function(k,tag)
 local c=tag=='Disabled' and n or g
 ink('01  Corner brackets',c[5],function()
  local n=tag=='Disabled' and 0 or cycle(k,0,1,2,2,2,1,0,0)
  for _,f in ipairs({-1,1}) do
   for _,q in ipairs({-1,1}) do
    local x=72+f*(66+n) local y=24+q*(17+n)
    chain(c[2],{x-f*15,y,x,y,x,y-q*12},4)
    chain(c[5],{x-f*15,y,x,y,x,y-q*12},2)
    line(c[7],x,y,x-f*5,y)
    loz(c[6],x,y,2,2)
   end
  end
 end)
 ink('02  Cursor points',c[5],function()
  for _,x in ipairs({7,136}) do
   local f=x<72 and 1 or -1
   poly(c[2],{x,18,x+f*8,24,x,30})
   poly(c[6],{x+f,20,x+f*6,24,x+f,28})
  end
 end)
end,3)
job('Interface','Toggles',64,32,32,16,tags('Off','On','Check','Blank','Radio','Selected','Audio','Muted'),function(k,tag,i)
 ink('01  Socket',q4,function()
  if i<2 then
   oval(n0,17,16,13,13);oval(n0,47,16,13,13);rect(n0,17,3,47,29)
   local c=i==1 and b3 or q2
   oval(c,17,16,11,11); oval(c,47,16,11,11);rect(c,17,5,47,27)
  elseif i<4 then panel(18,2,45,29,q)
  else oval(n0,32,16,14,14);oval(q4,32,16,13,13);oval(n1,32,16,11,11) end
 end)
 ink('02  Controls',g6,function()
  if i<2 then
   local x=i==0 and 17 or 47
   oval(n0,x,16,10,10);oval(i==0 and n5 or g4,x,16,9,9);oval(i==0 and n6 or g6,x-1,15,7,7);h(s7,x-4,x,10)
  elseif tag=='Check' then chain(b6,{25,15,30,20,39,11},4)
  elseif tag=='Selected' then loz(g5,32,16,7,7);loz(g6,31,15,3,4)
  elseif i>=6 then
   poly(s7,{23,13,27,13,32,8,32,24,27,19,23,19})
   if tag=='Audio' then path(g6,{34,12,36,16,34,20});path(g6,{37,10,40,16,37,22})
   else lineband(r5,34,12,41,19,2);lineband(r5,41,12,34,19,2) end
  end
 end)
end,4)

