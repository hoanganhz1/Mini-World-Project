local CONST_PULGIN_NAME = "Genius_System"
local Genius_System = MNIPlugin(CONST_PULGIN_NAME)

function Genius_System:GetPluginName()
  return CONST_PULGIN_NAME
end

function Genius_System:Install()
  self:AddElement("Genius_PlayModule", Genius_PlayModule)
end

function Genius_System:Uninstall()
  self:RemoveElement("Genius_PlayModule", Genius_PlayModule)
end

_G.Genius_System = Genius_System
