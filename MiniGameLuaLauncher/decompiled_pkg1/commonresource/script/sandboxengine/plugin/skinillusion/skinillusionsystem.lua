local CONST_PULGIN_NAME = "SkinIllusionSystem"
local SkinIllusionSystem = MNIPlugin(CONST_PULGIN_NAME)
_G.SkinIllusionSystem = SkinIllusionSystem

function SkinIllusionSystem:GetPluginName()
  return CONST_PULGIN_NAME
end

function SkinIllusionSystem:Install()
  self:AddElement("SkinIllusionManager", SkinIllusionManager)
end

function SkinIllusionSystem:Uninstall()
  self:RemoveElement("SkinIllusionManager")
end
