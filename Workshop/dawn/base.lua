-- First Night / native pixel art tools, Aseprite 1.3.
dofile('Workshop/core.lua')
dofile('Workshop/structures.lua')
ROOT=app.fs.currentPath..'/FirstNight/'
TEMP=app.fs.currentPath..'/Workshop/dawn/tmp/'
local old={}
function olddoc(name)
 if not old[name] then
  local grp=name:match('^B%d') and 'Buildings/' or name=='Twilight' and '' or 'Characters/'
  old[name]=app.open('Tidewatch/Aseprite/'..grp..name..'.aseprite')
 end
 return old[name]
end
function releaseOld()
 for _,s in pairs(old) do s:close() end
 old={}
end
function oldpart(name,num,idx,x,y)
 local sp=olddoc(name)
 if type(idx)=='number' then
  local c=sp.layers[idx]:cel(num)
  if c then imprint(c.image,(x or 0)+c.position.x,(y or 0)+c.position.y) end
 elseif idx then
  for _,i in ipairs(idx) do oldpart(name,num,i,x,y) end
 else
  local z=Image(sp.spec)
  z:drawSprite(sp,num)
  imprint(z,x or 0,y or 0)
 end
end
function raster(wid,ht,painter,...)
 local o,u,v=img,DX,DY
 img=Image(wid,ht,ColorMode.RGB)
 move()
 painter(...)
 local im=img
 img=o move(u,v)
 return im
end
function sample(name,num,idx)
 local sp=olddoc(name)
 return raster(sp.width,sp.height,oldpart,name,num,idx)
end
function swapcolors(im,map)
 for pix in im:pixels() do if map[pix()] then pix(map[pix()]) end end
end
local art,stack,no,flags
function ink(name,hue,paint,...)
 local ly=stack[name]
 if not ly then
  ly=next(stack) and art:newLayer() or art.layers[1]
  ly.name=name
  ly.color=col(hue)
  ly.isContinuous=true
  stack[name]=ly
 end
 img=Image(art.spec)
 move()
 if paint then paint(...) end
 move()
 local bx=img:shrinkBounds()
 local prev=ly:cel(no)
 if bx.width>0 and bx.height>0 then
  local piece=Image(img,bx)
  if not (prev and prev.position.x==bx.x and prev.position.y==bx.y and piece:isEqual(prev.image)) then
   art:newCel(ly,no,piece,Point(bx.x,bx.y))
  end
  flags[name]=true
 elseif prev then art:deleteCel(prev) end
end
function locked(name,hue,fn,...) if no==1 then ink(name,hue,fn,...) end end
function tags(...)
 local t={}
 for _,a in ipairs({...}) do t[#t+1]=type(a)=='string' and {a,1,400} or a end
 return t
end
function getFlat()
 local f=Image(art.spec)
 f:drawSprite(art,no)
 return f
end
local cache={}
function readart(id,index)
 if not cache[id] then
  local spec=assert(io.open(TEMP..id..'.csv','r'))
  local w,h,cl,n=spec:read('*n','*n','*n','*n');spec:close()
  local s=Image{fromFile=TEMP..id..'.png'}
  cache[id]={s,w,h,cl,n}
 end
 local s,w,h,cl,n=table.unpack(cache[id])
 local i=(index or 0)%n
 return Image(s,Rectangle((i%cl)*w,(i//cl)*h,w,h))
end
function useart(id,index,x,y,flip) imprint(readart(id,index),x,y,flip) end
function job(group,id,wid,ht,ox,oy,timeline,fn,ncol,colors)
 local sel=app.params.id or 'all'
 if sel~='all' and not (sel:find(group,1,true) or sel:find(id,1,true) or sel:find(id:match('^%w+'),1,true)) then return end
 art=Sprite(wid,ht,ColorMode.RGB)
 setpal(art,colors or swatches)
 stack={} flags={} no=0
 local count=0
 for _,tg in ipairs(timeline) do count=count+tg[2] end
 local cl=ncol or count
 while cl*wid>4096 or count%cl~=0 do cl=cl-1 end
 assert(cl>=1 and count//cl*ht<=4096)
 local strip=Image(wid*cl,ht*(count//cl),ColorMode.RGB)
 for _,tg in ipairs(timeline) do
  for t=0,tg[2]-1 do
   no=no+1
   if no>1 then art:newFrame() end
   art.frames[no].duration=(type(tg[3])=='number' and tg[3] or tg[3][t+1])*.001
   fn(t,tg[1],no-1)
   local flat=getFlat()
   assert(flat:shrinkBounds().width>0,id..' empty frame '..no)
   strip:drawImage(flat,Point(((no-1)%cl)*wid,((no-1)//cl)*ht))
   if no==1 then flat:saveAs(ROOT..'PNG/'..group..'/'..id..'.png') end
  end
 end
 for name,ly in pairs(stack) do
  ly.isContinuous=false
  if not flags[name] then error('No paint '..id..' '..name) end
 end
 local k=1
 for idx,d in ipairs(timeline) do
  local tag=art:newTag(k,k+d[2]-1)
  tag.name=d[1] tag.color=col(cycle(idx-1,b5,g4,r4,v5,l5,w6,p4))
  k=k+d[2]
 end
 local slice=art:newSlice(Rectangle(0,0,wid,ht))
 slice.name=id slice.pivot=Point(ox,oy)
 art:saveAs(ROOT..'Aseprite/'..group..'/'..id..'.aseprite')
 strip:saveAs(TEMP..id..'.png')
 local spec=assert(io.open(TEMP..id..'.csv','w'))
 spec:write(wid..' '..ht..' '..cl..' '..count..' '..ox..' '..oy..' '..#art.layers..'\n')
 for _,tg in ipairs(timeline) do spec:write(tg[1]..' '..tg[2]..'\n') end
 spec:close()
 print(id, count, #art.layers)
 art:close()
end
function lineband(c,x,y,X,Y,w)
 local major=abs(X-x)>=abs(Y-y)
 for i=-(w//2),floor((w-1)/2) do
  if major then line(c,x,y+i,X,Y+i) else line(c,x+i,y,X+i,Y) end
 end
end
function chain(c,p,w)
 for i=3,#p,2 do lineband(c,p[i-2],p[i-1],p[i],p[i+1],w) end
end
function brushGlow(x,y,w,h,colr,alpha,curve)
 for v=-h,h do
  local edge=round(w*math.sqrt(1-(v/h)^2))
  for u=-edge,edge do
   local d=math.sqrt((u/w)^2+(v/h)^2)
   local a=clamp(round(alpha*max(1-d,0)^(curve or 1.6)),0,255)
   if a>0 then dot((colr&0xffffff)|(a<<24),x+u,y+v) end
  end
 end
end
kingID='01_Dawn_King'
queenID='02_Tide_Queen'
hookID='12_Reef_Hook'
wallID='B02_Palisade'

