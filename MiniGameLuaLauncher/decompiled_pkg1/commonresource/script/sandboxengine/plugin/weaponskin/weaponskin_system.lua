local CONST_PULGIN_NAME = "WeaponSkin_System"
local WeaponSkin_System = MNIPlugin(CONST_PULGIN_NAME)
_G.WeaponSkin_System = WeaponSkin_System

function WeaponSkin_System:GetPluginName()
  return CONST_PULGIN_NAME
end

function WeaponSkin_System:Install()
  self:AddElement("WeaponSkin_HelperModule", WeaponSkin_HelperModule)
  self:AddElement("WeaponSkin_PlayModule", WeaponSkin_PlayModule)
end

function WeaponSkin_System:Uninstall()
  self:RemoveElement("WeaponSkin_HelperModule")
  self:RemoveElement("WeaponSkin_PlayModule")
end
