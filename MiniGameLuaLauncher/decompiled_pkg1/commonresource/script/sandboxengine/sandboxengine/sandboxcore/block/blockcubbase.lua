local BaseClsName = "BlockSolidBase"
local BlockCubBase = SandboxClass:Class("BlockCubBase", BaseClsName)

function BlockCubBase:destroy()
  self._superList[BaseClsName].destroy(self)
  for i = 1, 6 do
    BlockUtil:OGRE_RELEASE(self.m_Mtl[i])
  end
  self.m_Mtls = {}
end

function BlockCubBase:constructor(root)
  self._superList[BaseClsName].constructor(self, root)
  self.m_Mtls = {}
end

function BlockCubBase:setFaceMtl(dir, rbmtl)
  BlockUtil:OGRE_RELEASE(self.m_Mtls[dir])
  if rbmtl then
    rbmtl:addRef()
    self.m_Mtls[dir] = rbmtl
  end
end

function BlockCubBase:getFaceMtl(biome, dir, blockdata, facecolor)
  if self.m_IsColorable then
    BlockMaterialUtil:assignBlockVector(facecolor, self.m_Colors[blockdata])
  end
  return self.m_Mtls[dir], facecolor
end

function BlockCubBase:onGetDestroyTexture(pblock, desc)
  if desc then
    desc.gray = false
    desc.blendmode = BlockMaterialUtil:convertMiniwBlendModeType(BlockUtil.G.BlendModeType.BLEND_OPAQUE)
  end
  local texElement
  if self.m_Mtl and self:onIsUseCustomModel() then
    texElement = self.m_Mtl:getTexElement()
  elseif self.m_Mtls[DIR_NEG_X] then
    texElement = self.m_Mtls[DIR_NEG_X]:getTexElement()
  end
  local result = MNSandbox.SandboxResult(nil, true)
  result:SetData_Userdata("BlockTexElement", texElement)
  return result
end
