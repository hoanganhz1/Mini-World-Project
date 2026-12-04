local lobbyConfig = Class("lobbyConfig")
local instance

function lobbyConfig:GetInst()
  if instance == nil then
    instance = ClassList.lobbyConfig.instance()
  end
  return instance
end

function lobbyConfig:Init()
end
