local s=app.open('Tidewatch/Aseprite/Twilight.aseprite')
for i,l in ipairs(s.layers) do
 l.isVisible=(i<=10 or i==11 or i==24 or i==25 or i==27)
end
local img=Image(s.spec)
img:drawSprite(s,1)
local back=Image(img,Rectangle(0,0,s.width,395))
back:saveAs('Workshop/test/backdrop.png')
s:close()
print(back.width,back.height)
