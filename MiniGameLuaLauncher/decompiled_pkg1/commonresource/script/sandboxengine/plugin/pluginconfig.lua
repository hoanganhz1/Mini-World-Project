local PluginConfig = {}
_G.PluginConfig = PluginConfig

function CreatePlugin()
  PluginManager:Register(WeaponSkin_System)
  PluginManager:Register(SkinIllusionSystem)
  PluginManager:Register(Genius_System)
  PluginManager:OnAwake()
end

CreatePlugin()
