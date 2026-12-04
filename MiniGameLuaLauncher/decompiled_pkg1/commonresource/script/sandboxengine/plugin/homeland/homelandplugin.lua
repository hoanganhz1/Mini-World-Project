local HomelandPlugin = MNIPlugin("HomelandPlugin")
_G.HomelandPlugin = HomelandPlugin

function HomelandPlugin:GetPluginName()
  return "HomelandPlugin"
end

function HomelandPlugin:Install()
  local HomelandPetModule = require("res/sandboxengine/plugin/homeland/HomelandPetModule")
  PluginManager:AddModule("HomelandPetModule", HomelandPetModule)
  self:AddElement(HomelandPetModule)
end

function HomelandPlugin:Uninstall()
end
