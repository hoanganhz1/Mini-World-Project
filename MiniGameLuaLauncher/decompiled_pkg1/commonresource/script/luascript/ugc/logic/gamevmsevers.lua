if not class then
  return
end
local SeverList = {
  actor = "SSActor",
  area = "Area",
  backpack = "Backpack",
  block = "Block",
  buff = "SSBuff",
  chat = "Chat",
  mob = "Mob",
  objgroup = "SSObjGroup",
  creaturegroup2 = "SSCreatureGroup2",
  debug = "SSDebug",
  game = "Game",
  gameeventque = "GameEventQue",
  gamerule = "GameRule",
  graphics = "graphics",
  item = "Item",
  mapmark = "MapMark",
  minitimer2 = "SSMiniTimer2",
  objlib = "ObjectLib",
  player = "Player",
  playergroup2 = "SSPlayerGroup2",
  spawnport = "Spawnport",
  team = "Team",
  ui = "UIService",
  valuegroup = "SSValueGroup",
  varlib2 = "SSSVariableLib2",
  world = "World",
  worldcontainer = "WorldContainer",
  Customui = "SSCustomUI",
  DisPlayBoard = "SSDisplayBoard",
  minicode = "MiniCode",
  CloudSever = "SSCloudSever",
  dynamic = "Dynamic",
  TriggerHttp = "SSTriggerHttp"
}
local Severfiles = {
  SSCustomUI = "services.customui",
  SSDisplayBoard = "services.displayboard",
  SSCloudSever = "services.cloudsever",
  Dynamic = "services.dynamic",
  SSTriggerHttp = "services.triggerhttp"
}
_G.GameVMClassSevers = {}
GameVMClassSevers.__index = GameVMClassSevers
_G.GameVmSeversList = {}

function GameVMClassSevers:Instance()
  local ins = {}
  setmetatable(ins, self)
  ins:Init()
  return ins
end

function GameVMClassSevers:Init()
  for severname, classname in pairs(SeverList) do
    local cls = class[classname] or loadwwwcache(Severfiles[classname])
    if cls then
      _G.GameVmSeversList[severname] = class[classname].new()
    end
  end
end

function GameVMClassSevers:Singleton()
  if not _G.GameVmSevers then
    _G.GameVmSevers = GameVMClassSevers:Instance()
  end
end
