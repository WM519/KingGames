-- Tidewatch 0.1.1. New cels only. No first-batch sprites are written.
dofile('Workshop/dawn/base.lua')
ROOT=app.fs.currentPath..'/Workshop/runtime/v011/'
TEMP=ROOT..'tmp/'

-- Sample the existing articulated brushes at half beats. All joints are
-- quantized before drawing. Only the feet sweep the full range of the gait.
local integer_cycle=cycle
local function stride(t,...)
 local i=floor(t)
 local v=integer_cycle(i,...)
 return round(v+(integer_cycle(i+1,...)-v)*(t-i))
end
dofile('Workshop/dawn/brush_mounts.lua')
local mount=Equine
local function riding(who,id)
 local stag=who==queenID
 local u=stag and mount.light or mount.dark
 local c=stag and mount.sea or mount.claret
 local reaction=app.open('FirstNight/Aseprite/Units/'..id..'_Reaction.aseprite')
 local labels={'Far legs','Tail','Near legs','Mount','Head','Harness','Mantle','Rider','Face and hair','Crown','Throwing arm'}
 job('Actors',id..'_Ride',112,88,56,84,tags({'Gallop',16,25},{'BareRun',16,25},{'Toss',6,50}),function(k,tag)
  local beat=k/2
  local old=floor(beat)
  local bob=stride(beat,-1,-1,0,1,1,0,-1,-1)
  local dip=stride(beat,1,1,0,0,-1,0,1,1)
  local oldbob=integer_cycle(old,-2,-1,1,2,1,0,-1,-2)
  local oldrise=integer_cycle(old,-2,-2,-1,1,2,0,0,-1)
  local oldlean=integer_cycle(old,2,2,2,1,1,1,2,2)
  local rise=stride(beat,-1,-1,-1,0,0,0,-1,-1)
  for j,label in ipairs(labels) do
   ink(string.format('%02d  %s',j,label),j<=6 and n4 or j<10 and c[5] or g4,function()
    if tag=='Toss' then
     -- Overlay. The game owns the projectile from the very first cel.
     if j==11 then oldpart(who,31+k,11) end
     return
    end
    if j==1 or j==3 then
     mount.leg(u,beat,false,j==1,true,bob,stag,true)
     mount.leg(u,beat,true,j==1,true,bob,stag,true)
    elseif j==2 then move(0,bob) mount.tail(u,beat,true,stag)
    elseif j==4 then move(0,bob) mount.flank(u,stag) mount.neck(u,beat,dip,stag)
    elseif j==5 then move(0,bob+dip) mount.head(u,beat,stag,false)
    elseif j==6 then move(0,bob) mount.saddle(c,stag) mount.bridle(dip,stag)
    elseif j==7 then oldpart(who,17+old,7,0,rise-oldrise)
    elseif j==8 then oldpart(who,17+old,8,0,bob-oldbob)
    elseif j==9 and tag=='BareRun' then
     local cel=reaction.layers[9]:cel(33+old)
     imprint(cel.image,cel.position.x+2-oldlean,cel.position.y+rise-oldrise)
    elseif j==9 or (j==10 and tag=='Gallop') then
     oldpart(who,17+old,j,2-oldlean,rise-oldrise)
    end
   end)
  end
 end,19)
 reaction:close()
end
cycle=stride
riding(kingID,'King')
riding(queenID,'Queen')
cycle=integer_cycle
releaseOld()
dofile('Workshop/runtime/pouch.lua')
