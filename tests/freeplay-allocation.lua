-- Reuse the cold-boot/attract/54-board/all-scene/fruit/service read audit.
-- Only the remaining HIGH physical6J padding is proposed for free-play code.
local root=assert(os.getenv('MSPAC_PROJECT_ROOT'))
local path=root..'/tests/continue-allocation.lua'
local f=assert(io.open(path));local source=f:read('*a');f:close()
source=source:gsub('0xb92a,0xb9d1','0xbacd,0xbae1')
source=source:gsub('0xba4f,0xbae1','0xbc70,0xbc7f')
source=source:gsub('continue%-allocation.json','freeplay-allocation.json')
assert(load(source,'@'..path))()
