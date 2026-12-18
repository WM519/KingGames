dofile('Workshop/dawn/base.lua')
for _,name in ipairs({'trades','ui','defense','fx','combat','coast','timber','port','stages','village','actors','critters','creatures','wild','monsters','harbour','isles','elements','traits','player_ui','extras','cover'}) do
 local p='Workshop/dawn/'..name..'.lua'
 if app.fs.isFile(p) then dofile(p) end
end
releaseOld()
print('FirstNight complete.')
