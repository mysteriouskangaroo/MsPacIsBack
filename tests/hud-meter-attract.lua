local cpu=manager.machine.devices[":maincpu"];local mem=cpu.spaces.program
local taps={};local unsafe=0
local frame=0;local screen=manager.machine.screens[":screen"]
emu.register_frame_done(function()
 frame=frame+1
 if frame==1 then taps[1]=mem:install_write_tap(0x4000,0x43ff,"attract_meter_glyph_guard",function(offset,data,mask)
  if frame>700 and (data==0x11 or data==0x15 or data==0x1f or data==0x24 or data==0x2f or (data>=0x74 and data<=0x77) or data==0x8f) then
   local expected={[0x436c]=0x74,[0x434c]=0x75,[0x432c]=0x76,[0x436f]=0x24,[0x434f]=0x15,[0x432f]=0x15}
   local help=mem:read_u8(0x4e00)==1 and mem:read_u8(0x4e02)==16 and mem:read_u8(0x4f01)==0x80
   if not help or expected[offset]~=data then unsafe=unsafe+1 end
  end
 end) end
 if frame>=1000 and frame%500==0 then screen:snapshot("attract-"..frame..".png") end
 if frame>=10000 then local f=assert(io.open("attract-glyph-audit.json","w"));f:write('{"frames":'..frame..',"unsafe_writes":'..unsafe..'}');f:close();manager.machine:exit() end
end,"frame")
