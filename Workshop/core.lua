-- Tidewatch | integer brushes for the Aseprite Lua runtime, v1.3
local rgba=app.pixelColor.rgba
round=function(n) return math.floor(n+.5) end
max,min,abs,sin,cos,pi=math.max,math.min,math.abs,math.sin,math.cos,math.pi
floor,ceil=math.floor,math.ceil
function clamp(n,a,b) return min(b,max(a,n)) end
function phase(t) return t*math.pi*.25 end
function cycle(t,...) local q={...} return q[t%#q+1] end
function hex(v,a)
 if type(v)=="string" then v=tonumber(v,16) end
 return rgba((v>>16)&255,(v>>8)&255,v&255,a or 255)
end
local ramps={
 {'n','151729 22223a 30304e 414664 566588 7992ac acc5cb e0ede0'}, -- night, mail
 {'s','302839 47394b 615368 817082 a18e93 c4afb0 e4d1bc f8e7c7'}, -- warm stone
 {'w','301e2d 4a2831 683437 894336 a75a3e c37c4b e1a55e f2cd83'}, -- cedar
 {'g','542635 873d31 b9612b d9862c f4ad32 ffd458 ffed90 fffacc'}, -- gold
 {'r','391f3c 5e2141 8e2847 b43346 d94843 ed6648 ff9161 ffb881'}, -- scarlet
 {'b','14243b 1b394b 205163 266c77 328789 4ba69a 7bc7ad bde9c2'}, -- tide
 {'l','182337 203743 2c504b 436854 688457 93a755 b7c660 dfde88'}, -- pine
 {'a','472539 68303b 904038 b8573d d47449 e99861 f4b77b ffdb9c'}, -- flesh
 {'v','242343 332f5a 494775 626298 8386b2 a8abce d2d5e3 f2f3e9'}, -- cloud
 {'p','35223c 533055 774066 9d5477 c27085 dc8995 f5a9a2 ffccaf'}, -- heather
 {'m','27233a 3b3249 564859 74616b 947d79 b49784 d3b794 ebd5ae'}, -- limestone
 {'q','1b2137 25314b 304763 3a5e76 46758a 59929a 80b1b1 b1cec2'}, -- roof slate
 {'t','382435 543039 784137 9a583b b37343 cd9052 e5b162 f7d487'}, -- straw
 {'j','241c2d 392333 502d37 6b3936 844637 9e5841 c67847 e39958'}, -- beams
 {'e','1a2035 282a40 39374f 4e485f 675e71 817685 a49696 c5b3ac'}, -- dusk stone
 {'z','1c2536 263546 354855 4c5b60 667069 828972 a6a577 cabd8b'}, -- lichen
}
Z=0
swatches={0}
for _,r in ipairs(ramps) do
 local t={}
 for col in r[2]:gmatch('%x+') do
  _G[r[1]..#t]=hex(col)
  swatches[#swatches+1]=hex(col)
  t[#t+1]=hex(col)
 end
 _G[r[1]]=t
end
function col(c) return Color{r=c&255,g=(c>>8)&255,b=(c>>16)&255,a=(c>>24)&255} end
function setpal(s,list)
 local pal=Palette(#list)
 for i,c in ipairs(list) do pal:setColor(i-1,col(c)) end
 s:setPalette(pal)
 return pal
end
function prng(seed)
 return function(lo,hi)
  seed=(seed*16807)%2147483647
  if not lo then return seed/2147483647 end
  if not hi then hi=lo lo=1 end
  return lo+(seed%(hi-lo+1))
 end
end
function choose(r,t) return t[r(1,#t)] end
img=nil
DX,DY=0,0
function move(x,y) DX=x or 0 DY=y or 0 end
function shift(x,y) DX=DX+x DY=DY+y end
function with(x,y,fn,...)
 local tx,ty=DX,DY
 shift(x,y)
 fn(...)
 move(tx,ty)
end
function dot(c,x,y)
 if not c then error('Missing colour at '..x..','..y) end
 x,y=round(x)+DX,round(y)+DY
 if x>=0 and x<img.width and y>=0 and y<img.height then img:drawPixel(x,y,c) end
end
function get(x,y)
 x,y=round(x)+DX,round(y)+DY
 if x>=0 and x<img.width and y>=0 and y<img.height then return img:getPixel(x,y) end
 return 0
end
function dots(c,p)
 for k=1,#p,2 do dot(c,p[k],p[k+1]) end
end
function line(c,x,y,X,Y)
 x,y,X,Y=round(x),round(y),round(X),round(Y)
 local dx,dy=abs(X-x),abs(Y-y)
 local sx,sy=x<X and 1 or -1,y<Y and 1 or -1
 local err=dx-dy
 while true do
  dot(c,x,y)
  if x==X and y==Y then break end
  local e=2*err
  if e > -dy then err=err-dy x=x+sx end
  if e < dx then err=err+dx y=y+sy end
 end
end
function path(c,p)
 for k=3,#p,2 do line(c,p[k-2],p[k-1],p[k],p[k+1]) end
end
function rect(c,x,y,X,Y)
 if x>X or y>Y then return end
 x,y,X,Y=round(x)+DX,round(y)+DY,round(X)+DX,round(Y)+DY
 if not c then error("rect: nil color") end
 x,y=max(0,x),max(0,y)
 X,Y=min(img.width-1,X),min(img.height-1,Y)
 if x<=X and y<=Y then
  if X-x>5 and Y-y>=1 then
   img:clear(Rectangle(x,y,X-x+1,Y-y+1),c)
  else
   for j=y,Y do for i=x,X do img:drawPixel(i,j,c) end end
  end
 end
end
function h(c,x,X,y) rect(c,x,y,X,y) end
function vert(c,x,y,Y) rect(c,x,y,x,Y) end
function box(c,x,y,X,Y)
 h(c,x,X,y) h(c,x,X,Y) vert(c,x,y,Y) vert(c,X,y,Y)
end
function poly(c,p,edge)
 local m,M=1e8,-1e8
 for k=2,#p,2 do m=min(m,p[k]) M=max(M,p[k]) end
 for y=ceil(m),floor(M) do
  local xx={}
  local j=#p
  for k=2,#p,2 do
   local a,b=p[j],p[k]
   if (a<=y and b>y) or (a>y and b<=y) then
    xx[#xx+1]=p[j-1]+(p[k-1]-p[j-1])*(y-a)/(b-a)
   end
   j=k
  end
  table.sort(xx)
  for k=1,#xx,2 do h(c,round(xx[k]),round(xx[k+1]),y) end
 end
 if edge~=false then
  path(edge or c,p)
  line(edge or c,p[1],p[2],p[#p-1],p[#p])
 end
end
function oval(c,x,y,rx,ry)
 if ry==0 then h(c,x-rx,x+rx,y) return end
 for j=-ry,ry do
  local d=floor((rx+.43)*math.sqrt(1-j*j/((ry+.39)^2)))
  h(c,x-d,x+d,y+j)
 end
end
function loz(c,x,y,rx,ry)
 for j=-ry,ry do
  local d=round(rx*(1-abs(j)/max(1,ry)))
  h(c,x-d,x+d,y+j)
 end
end
function mask(x,y,pal,rows)
 local j=y
 for row in rows:gmatch('[^\n]+') do
  for i=1,#row do
   local k=row:sub(i,i)
   if k~='.' and k~=' ' then
    local c=pal[k] or _G[k]
    if type(c)~="number" then error('Unknown brush '..k..' ('..row..')') end
    dot(c,x+i-1,j)
   end
  end
  j=j+1
 end
end
function imprint(src,x,y,flip)
 if flip then
  local t=src:clone()
  t:flip(FlipType.HORIZONTAL)
  src=t
 end
 img:drawImage(src,Point(x+DX,y+DY))
end
function rope(c,x,y,X,Y,d)
 local prev
 local span=max(abs(X-x),abs(Y-y),1)
 for z=0,span do
  local t=z/span
  local xx,yy=round(x+(X-x)*t),round(y+(Y-y)*t+d*4*t*(1-t))
  if prev then line(c,prev[1],prev[2],xx,yy) end
  prev={xx,yy}
 end
end
function star(c,x,y,r)
 h(c,x-r,x+r,y) vert(c,x,y-r,y+r)
end
function tint(c,other,q)
 local v=0
 for i=0,24,8 do
  local a,b=(c>>i)&255,(other>>i)&255
  v=v|(clamp(round(a+(b-a)*q),0,255)<<i)
 end
 return v
end

local base=app.fs.currentPath..'/Tidewatch/'
dest=base
local fno,layers,sp
local function match(name)
 local sel=app.params.id or 'all'
 return sel=='all' or sel:find(name,1,true)
end
function flatFrame()
 local frame=Image(sp.spec)
 frame:drawSprite(sp,fno)
 return frame
end
function blendLayer(name,mode,opacity)
 local ly=layers[name]
 ly.blendMode=mode
 ly.opacity=opacity
end
function layer(name,paint,tint)
 local ly=layers[name]
 if not ly then
  ly=next(layers) and sp:newLayer() or sp.layers[1]
  ly.name=name
  ly.isContinuous=true
  if tint then ly.color=col(tint) end
  layers[name]=ly
 end
 if not paint then return end
 move()
 img=Image(sp.spec)
 paint()
 local bounds=img:shrinkBounds()
 local old=ly:cel(fno)
 if bounds.width>0 and bounds.height>0 then
  local piece=Image(img,bounds)
  if not (old and old.position.x==bounds.x and old.position.y==bounds.y and piece:isEqual(old.image)) then
   sp:newCel(ly,fno,piece,Point(bounds.x,bounds.y))
  end
 elseif old then sp:deleteCel(old) end
 move()
end
function alternate(name,paint,tint)
 layer(name,paint,tint)
 layers[name].isVisible=false
end
local library={}
function asset(part,id,ww,t)
 local name=id
 if not library[name] then library[name]=Image{fromFile='Workshop/test/'..name..'_sheet.png'} end
 local sh=library[name]
 return Image(sh,Rectangle((t%floor(sh.width/ww))*ww,0,ww,sh.height))
end
function still(name,paint,tint)
 if fno==1 then layer(name,paint,tint) end
end
function design(category,id,ww,hh,ground,timeline,fn)
 if not match(id) and not match(category) then return end
 print('Drawing '..category..'/'..id)
 sp=Sprite(ww,hh,ColorMode.RGB)
 layers={}
 local pal=setpal(sp,swatches)
 local path=category..'/'..id
 local preview=(category=='Preview')
 local prefix=base..'Aseprite/'..(preview and id or path)
 if category=='Characters' or category=='Buildings' then
  pal:saveAs(base..'Info/Tidewatch.gpl')
 end
 local total=0
 for _,tag in ipairs(timeline) do total=total+tag[2] end
 local sheet=Image(ww*total,hh,ColorMode.RGB)
 fno=0
 for k,tag in ipairs(timeline) do
  local first=fno+1
  for i=0,tag[2]-1 do
   fno=fno+1
   if fno>1 then sp:newFrame() end
   sp.frames[fno].duration=(type(tag[3])=='number' and tag[3] or tag[3][i+1])*.001
   fn(i,tag[1],fno)
   local flat=Image(sp.spec)
   flat:drawSprite(sp,fno)
   if fno==1 then
    flat:saveAs(preview and (base..'Preview/'..id..'_native.png') or (base..'PNG/'..path..'.png'))
   end
   sheet:drawImage(flat,Point((fno-1)*ww,0))
  end
 end
 local pos=1
 for k,tag in ipairs(timeline) do
  local tg=sp:newTag(pos,pos+tag[2]-1)
  tg.name=tag[1]
  tg.color=col(({b5,g4,r4,v5})[k] or l5)
  pos=pos+tag[2]
 end
 local slice=sp:newSlice(Rectangle(0,0,ww,hh))
 slice.name=id
 slice.pivot=Point(ww//2,ground)
 local m=0
 for _,ly in ipairs(sp.layers) do
  ly.isContinuous=false
  m=m+1
 end
 sp:saveAs(prefix..'.aseprite')
 sheet:saveAs('Workshop/test/'..id..'_sheet.png')
 print('  '..ww..' x '..hh..', '..fno..' frames, '..m..' layers')
 sp:close()
end
function character(id,ww,hh,fn,timeline)
 design('Characters',id,ww,hh,hh-4,timeline or {{'Idle',8,150},{'Walk',8,110}},fn)
end
function building(id,ww,hh,fn,timeline)
 design('Buildings',id,ww,hh,hh-4,timeline or {{'Loop',8,150}},fn)
end

