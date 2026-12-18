dofile('Workshop/core.lua')
dofile('Workshop/mounts.lua')
for _,script in ipairs({'people','structures','town','landmarks'}) do
 local name='Workshop/'..script..'.lua'
 if app.fs.isFile(name) then dofile(name) end
end
print('Completed.')
