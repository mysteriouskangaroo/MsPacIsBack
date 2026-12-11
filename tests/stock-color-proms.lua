-- Read-only audit of the actual PROM region after cold boot. No RAM/ROM patches.
local frame=0
emu.register_frame_done(function()
 frame=frame+1
 if frame==720 then
  local proms=assert(manager.machine.memory.regions[':proms'])
  for _,part in ipairs({{'loaded-4a.bin',32,256},{'loaded-7f.bin',0,32}})do
   local f=assert(io.open(part[1],'wb'))
   for i=part[2],part[2]+part[3]-1 do f:write(string.char(proms:read_u8(i)))end
   f:close()
  end
  manager.machine:exit()
 end
end,'frame')
