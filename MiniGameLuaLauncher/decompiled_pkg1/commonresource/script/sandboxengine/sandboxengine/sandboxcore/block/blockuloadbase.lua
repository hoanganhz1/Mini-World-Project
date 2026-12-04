local BaseClsName = "BlockBase"
local BlockUloadBase = SandboxClass:Class("BlockUloadBase", BaseClsName)

function BlockUloadBase:onInitMaterial(resid)
  self.m_TypeName = "unload"
  self.m_BlockResID = resid
  self.m_Def = BlockDefCsv:get(resid)
end

function BlockUloadBase:onCanBlocksMovement(pworld, blockpos)
  return true
end

function BlockUloadBase:onCoverNeighbor(curblockdata, neighbor, neighbor_data, dir)
  return true
end

function BlockUloadBase:onGetRenderType()
  return BLOCKRENDER_NONE
end
