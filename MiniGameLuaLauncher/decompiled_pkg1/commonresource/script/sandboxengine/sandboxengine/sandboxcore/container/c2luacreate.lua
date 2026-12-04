g_WorldContainerLuaType = {WorldAlienTotem = 1}
local t = g_WorldContainerLuaType
local type2Class_config = {
  [t.WorldAlienTotem] = WorldAlienTotemContainerLua
}
local createWorldContainer_config = {
  [t.WorldAlienTotem] = true
}
local createVehicleWorldContainer_config = {}

function createWorldContainer(pType, pIsVehicle)
  print(pType, pIsVehicle)
  local config = pIsVehicle and createVehicleWorldContainer_config or createWorldContainer_config
  if not config[pType] then
    return nil
  end
  local class = type2Class_config[pType]
  if class then
    local instance = class.new(0)
    return instance
  end
end
