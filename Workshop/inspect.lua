-- Reopen final files independently of the drawing program.
local base=app.params['asepath'] or (app.fs.currentPath..'/Tidewatch/Aseprite')
local out=assert(io.open('Workshop/test/structure.tsv','w'))
local count=0
local function inspect(p)
 local s=app.open(p)
 local id=app.fs.fileTitle(p)
 assert(s)
 local pal=s.palettes[1]
 local layerCount=#s.layers
 local hidden=0
 local frameCount=#s.frames
 assert(#pal==129 and pal:getColor(0).alpha==0)
 for i,ly in ipairs(s.layers) do
  local frames=0
  local uniques={}
  local uniqueCount=0
  for j=1,#s.frames do
   local cel=ly:cel(j)
   if cel then
    frames=frames+1
    if not uniques[cel.image.id] then
     uniqueCount=uniqueCount+1
     uniques[cel.image.id]=true
    end
   end
  end
  assert(frames>0,id..': empty layer '..ly.name)
  if not ly.isVisible then
   hidden=hidden+1
   assert(id=='B04_Watchtower' or id=='B06_Smithy')
   assert(ly.name:find('optional',1,true))
  end
  out:write(table.concat({id,ly.name,ly.isVisible and '1' or '0',frames,uniqueCount,ly.opacity},'\t')..'\n')
 end
 for i,fr in ipairs(s.frames) do
  assert(fr.duration>0)
 end
 if id=='B04_Watchtower' or id=='B06_Smithy' then assert(hidden==1,id) end
 assert(#s.slices==1 and s.slices[1].pivot.x==s.width//2)
 print(id,layerCount,frameCount,'hidden',hidden)
 s:close()
 count=count+1
end
for _,group in ipairs({'Characters','Buildings'}) do
 local folder=app.fs.joinPath(base,group)
 for _,fn in ipairs(app.fs.listFiles(folder)) do
  if app.fs.fileExtension(fn)=='aseprite' then inspect(app.fs.joinPath(folder,fn)) end
 end
end
inspect(base..'/Twilight.aseprite')
out:close()
assert(count==25)
print('Checked',count)

