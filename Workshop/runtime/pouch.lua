-- Open leather purse of the tidal court. Back and front frame a pile
-- assembled in the HUD, so every visible coin comes from the wallet.
local function harness(k)
 local d=k
 -- The ends of the turned-out cuff and the wine-coloured lining.
 poly(n0,{11-d,26,7-d,18,9-d,14,15,13,19,9,30,11,35,8,47,8,54,11,61,10,65,13,72+d,14,73+d,18,69+d,25,70+d,39,62+d,56,39,61,17-d,54,9-d,37})
 poly(w2,{12-d,26,9-d,17,11,15,16,15,20,11,30,13,36,10,46,10,53,13,60,12,65,15,71+d,16,67+d,26,69+d,40,60,54,39,59,18,53,11-d,38})
 poly(w4,{10-d,16,16,14,20,10,29,12,36,9,46,9,53,12,60,11,66,14,70+d,15,68+d,20,55,15,41,13,23,16,13-d,23})
 path(w6,{10-d,16,16,15,20,11,29,13,36,10,44,10})
 path(w5,{48,11,53,13,60,12,66,15,71+d,16})
 path(w3,{19,12,21,15,26,16,31,14})
 path(w1,{11-d,17,15,20,17,21,25,19,34,16,45,16,58,17,64,22,69+d,18})
 path(w5,{12-d,18,14,21,21,18,30,16})
 oval(j1,40,34,29+d,19)
 oval(hex('28162a'),40,34,27+d,17)
 oval(hex('171525'),40,37,25+d,14)
 poly(hex('201429'),{17,34,23,25,30,23,33,21,45,20,55,24,64,34,60,32,54,26,43,24,36,25,30,29,23,29})
 path(w2,{14-d,28,17,23,28,18,39,15,53,17,61,21,66+d,26})
 path(t4,{26,17,32,16,36,14,44,14})
 path(w3,{58,16,62,17,66+d,21})
 path(j2,{15-d,32,16-d,29,18-d,27})
 dots(w3,{20,23,22,22,25,21,30,19,52,20,55,21,57,22})
end
local function belly(k)
 local d=k
 poly(n0,{9-d,27,11-d,21,13-d,24,14-d,35,18-d,42,27,45,39,47,54,45,63+d,41,66+d,32,67+d,23,70+d,21,71+d,30,69+d,38,73+d,51,72+d,60,66+d,67,56,71,41,73,23,71,14-d,67,7-d,59,6-d,51,11-d,38})
 poly(w2,{10-d,28,12-d,22,13-d,36,19-d,44,40,49,59,45,67+d,35,68+d,24,70+d,27,68+d,39,72+d,51,71+d,59,65+d,65,55,69,41,71,24,69,15-d,65,8-d,58,7-d,51,12-d,38})
 poly(w3,{11-d,45,18,46,25,50,41,53,63,46,69+d,43,70+d,57,63,63,52,67,33,68,19,65,11-d,60,9-d,55})
 poly(w4,{11-d,51,14-d,43,24,50,31,50,51,52,60,48,55,59,51,61,45,65,33,65,21,62,15-d,62,11-d,57})
 poly(w5,{13-d,52,17,48,19,52,22,55,28,52,31,54,26,59,20,61,14-d,58})
 poly(w3,{18,49,25,50,23,54,17,59,20,54})
 poly(w2,{28,49,36,50,30,56,28,62,28,56})
 poly(w2,{46,50,54,48,58,62,53,57,49,55})
 poly(w4,{57,53,62,46,67+d,46,64+d,55,60,58})
 path(w5,{10-d,54,11-d,59,14-d,61})
 path(g3,{13-d,63,21,67,31,69})
 path(w1,{64+d,63,60,65,51,67,40,68,31,67})
 path(w5,{66+d,45,68+d,50,68+d,54})
 path(w2,{13-d,38,13-d,30,11-d,26})
 path(w3,{67+d,31,69+d,25})
 path(w6,{12-d,26,12-d,32,14-d,38,17-d,41})
 for i=0,6 do
  local x=23+i*5
  local y=64+round(2*sin(i/6*pi))
  line(w6,x,y,x+2,y)
 end
end
local function braid(k)
 local d=k
 local rim={10-d,36,16-d,40,22,43,31,45,42,46,52,45,61+d,42,68+d,37}
 chain(w0,rim,7)
 chain(w4,rim,4)
 chain(w6,rim,2)
 path(g6,{14-d,38,21,42,31,44,41,45})
 path(w5,{53,44,61+d,41,66+d,37})
 for i=0,12 do
  local x=11+i*(58+d*2)/12-d
  local y=36+round(10*(1-(1-i/6)^2))
  line(w2,x,y+1,x+1,y-1) dot(w7,x+2,y-1)
 end
 local cord={10-d,41,16,45,24,48,36,50,46,50,56,48,64+d,44,70+d,39}
 chain(w0,cord,5) chain(b2,cord,3) path(b5,cord)
 path(b6,{21,47,29,49,34,49})
 -- Braided left knot and tassels.
 with(10-d,42,function()
  chain(n0,{0,0,-6,8,-3,14,-5,18},4)
  path(b4,{0,0,-6,8,-3,14,-5,18})
  path(b6,{-4,5,-6,8,-4,11})
  chain(n0,{1,0,4,7,2,12,3,14},4)
  path(b5,{1,0,4,7,2,12,3,14})
  for _,p in ipairs({{-5,18},{3,14}}) do
   local x,y=p[1],p[2]
   loz(w0,x,y,3,4) loz(g3,x,y,2,3) line(g6,x-1,y-1,x+1,y-1) dot(g5,x,y+1)
  end
  oval(n0,0,0,5,4) oval(b3,0,0,4,3) path(b6,{-3,0,-1,-2,1,-2})
  line(g4,-2,2,2,-2) line(g6,-1,2,3,-2)
 end)
 -- Enamel clasp, compass rose and crescent tide.
 loz(w0,40,54,10,10)
 loz(g2,40,53,9,9)
 loz(g5,40,52,8,8)
 loz(w1,40,52,7,7)
 loz(b2,40,52,6,6)
 path(g7,{33,51,40,44,43,47})
 path(b5,{36,53,38,55,41,55,43,53,44,53})
 loz(b6,40,51,2,4) loz(g6,40,51,4,1) loz(g7,40,51,1,2)
 dot(g7,40,60)
 for _,x in ipairs({24,56}) do oval(w1,x,51,2,2) oval(g4,x,51,1,1) dot(g7,x,50) end
end
local function piece(k)
 -- A shallow bevel and four differently tilted dies, all at (40,38).
 local angle=({0,-.23,.19,0})[k+1]
 local height=k==3 and 3 or 4
 for dx=-7,7 do
  local f=1-(dx/7)^2
  local a=round(math.sqrt(max(0,f))*height)
  local x=40+dx local y=38+round(dx*angle)
  vert(w0,x,y-a-1,y+a+2)
  if abs(dx)<7 then
   vert(g2,x,y-a,y+a+1)
   if dx%3~=0 then dot(g4,x,y+a+1) end
   vert(g4,x,y-a,y+a-1)
   dot(dx<2 and g7 or g5,x,y-a)
   dot(dx>1 and g3 or g5,x,y+a-1)
   if a>=3 then
    vert(g5,x,y-a+1,y+a-2)
    dot(g6,x,y-a+1)
   end
  end
 end
 loz(g3,40,38,2,2) loz(g5,40,37,1,1)
 dot(g7,36,36-round(4*angle))
 h(g6,35,37,37)
 dots(g7,{37,35,38,35})
end
job('UI','Tide_Pouch',80,76,40,38,tags({'Back',3,400},{'Front',3,400},{'Coin',4,400}),function(k,tag)
 ink('01  Turned cuff and lining',w2,function() if tag=='Back' then harness(k) end end)
 ink('02  Gathered leather',w4,function() if tag=='Front' then belly(k) end end)
 ink('03  Cord and compass clasp',b4,function() if tag=='Front' then braid(k) end end)
 ink('04  Embossed gold',g5,function() if tag=='Coin' then piece(k) end end)
end,5)
