local BaseClsName = "BlockBase"
local BlockAirBase = SandboxClass:Class("BlockAirBase", BaseClsName)

function BlockAirBase:onGetRenderType()
  return BLOCKRENDER_NONE
end

function BlockAirBase:onIsAir()
  return true
end

function BlockBase:onIsSolid()
  return false
end
