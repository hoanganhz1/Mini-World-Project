if not SandboxClass then
  assert(false)
  return
end

local function onInit(context)
  local paramData = context:GetParamData()
  LuaGameRuntime:setGameState(LuaGameRuntime.GameState.GameState_Init)
end

local function PreTick(context)
  local paramData = context:GetParamData()
end

local function Tick(context)
  local paramData = context:GetParamData()
end

local function FrameUpdate(context)
  local paramData = context:GetParamData()
end

local function TickEnd(context)
  local paramData = context:GetParamData()
end

local function onStart(context)
  local paramData = context:GetParamData()
end

local function onStop(context)
  local paramData = context:GetParamData()
end

local function onStoping(context)
  local paramData = context:GetParamData()
end

local function onPause(context)
  local paramData = context:GetParamData()
end

local function onResume(context)
  local paramData = context:GetParamData()
end

local function onGameStateChanged(context)
  local paramData = context:GetParamData()
end

local function onUninit(context)
  local paramData = context:GetParamData()
end

local InitSystem = SandboxClass:Class("InitSystem", "SandboxLuaObject")

function InitSystem:constructor()
  self._super.constructor(self)
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "Init", self._sandboxobj, onInit)
end

function InitSystem:destructor()
end

PlayerSSDevGoods = {}

function AddTempPlayerSSDevGoods(uin, itemId)
  PlayerSSDevGoods[uin] = itemId
end

function OnClientTakeSSDevGoods(content)
  if WorldMgr and content and content.uin then
    local player = WorldMgr:getPlayerByUin(content.uin)
    if player and PlayerSSDevGoods[content.uin] then
      player:gainItems(PlayerSSDevGoods[content.uin], 1)
    end
  end
end

function OnClientTakeSSNpcShopGoods(content)
  if WorldMgr and content and content.uin and content.itemid then
    local shopid = GetPlayerNpcInteract(content.uin)
    if not shopid then
      return
    end
    local pNpcShopDef = DefMgr:getNpcShopDef(shopid)
    if not pNpcShopDef then
      return
    end
    local hasgoods = false
    local size = pNpcShopDef:getSkuSize()
    for i = 1, size do
      local skuinfo = pNpcShopDef:getNpcShopSkuDefByIdx(i - 1)
      if skuinfo.iItemID == content.itemid and skuinfo.iShowAD == 1 then
        hasgoods = true
        break
      end
    end
    if hasgoods then
      local player = WorldMgr:getPlayerByUin(content.uin)
      if player then
        player:gainItems(content.itemid, 1)
      end
    end
  end
end

function SubscribeLuaMsgs()
  SandboxLuaMsg:SubscibeMsgHandle("get_dev_goods", OnClientTakeSSDevGoods)
  SandboxLuaMsg:SubscibeMsgHandle("get_npcshop_goods", OnClientTakeSSNpcShopGoods)
  SandboxLuaMsg:SubscibeMsgHandle(_G.SANDBOX_LUAMSG_NAME.UGC.CONST_NET_EVENT_H2C_RSP_VIDEO_TIME, function(...)
    GetInst("DisplayBoardNetManager"):Host2ClientVideoTime(...)
  end)
  SandboxLuaMsg:SubscibeMsgHandle(_G.SANDBOX_LUAMSG_NAME.UGC.CONST_NET_EVENT_C2H_REQ_VIDEO_TIME, function(...)
    GetInst("DisplayBoardNetManager"):Client2HostVideoTime(...)
  end)
  LuaMsgHandler:SubscribeLuaMsg()
end

function InitSystem:InitGameData()
  local t1 = CommonUtil:getSystemTick()
  MiniLog("InitGameData tick=" .. t1)
  GetClientInfo():setSandboxEngineState(GAME_RES_LOADING)
  GetClientApp():InitPhysXMgr()
  GetClientApp():InitTriggerScriptMgr()
  GetClientApp():SetUserTypePointer()
  SubscribeLuaMsgs()
  if HttpFileUpDownMgr then
    HttpFileUpDownMgr:setProgressCallback()
  end
  if PlatformUtility:isPC() and MicroUpdateMgr then
    MicroUpdateMgr:initMicroUpdate()
  end
  if PlatformUtility:isPureServer() then
    RoomManager:setSeverProxyOwindex(tonumber(GetClientInfo():getEnterParam("owindex")))
    print("jackdebug: __cloudserver_hotfix__")
  end
  if SdkManager then
    SdkManager:createBodyAR(GetClientInfo():GetAppId())
  end
  if gFunc_IsExpObjTool() then
    GetClientInfo():setKeepOriginImage(true)
  end
  require("luascript.ugc.ugc_init")
  if not _G.IsServerBuild then
    require("sandboxengine.toc.uistages_init")
  end
  local t2 = CommonUtil:getSystemTick()
  MiniLog("InitGameData before initGameUI cost time =" .. t2 - t1)
  if LuaGameRuntime:getNeedShowGameUI() then
    if GetClientInfo():isEditorMode() then
      self:InitGameUI("sandboxengine/toc/game_start_editor_init.lua")
    else
      self:InitGameUI("ui/mobile/game_start_init.lua")
    end
  end
  if _G.IsServerBuild then
    require("luascript.server_afterusertype_init.lua")
  end
  require("sandboxengine.toc.gameCommon_init")
  local t3 = CommonUtil:getSystemTick()
  MiniLog("InitGameData initGameUI cost time =" .. t3 - t2)
  GetClientApp():InitGameData()
  GetClientInfo():setSandboxEngineState(GAME_WAITING)
  local t4 = CommonUtil:getSystemTick()
  MiniLog("InitGameData after initGameUI cost time =" .. t4 - t3)
  MiniLog("InitGameData total cost time =" .. t4 - t1)
end

function InitSystem:InitGameUI(tocFilePath)
  if not GameUI then
    return
  end
  GameUI:setApiId(GetClientInfo():GetAppId())
  if tocFilePath == nil then
    tocFilePath = "ui/mobile/game_start_init.lua"
  end
  local uitoc = tocFilePath
  local tocdir = GetClientInfo():getEnterParam("tocdir")
  if tocdir and string.len(tocdir) > 0 then
    uitoc = tocdir
  end
  local screenw, screenh = GetClientInfo():getClientWindowSize(0, 0)
  GameUI:Create(uitoc, 1280, 720, screenw, screenh, PlatformUtility:isMobile() and UI_PLATFORM_MOBILE or UI_PLATFORM_PC, GetIWorldConfig():getGameData("lang"))
  GameUI:SetCurrentCursor("normal")
end

_G.InitSystem = SandboxClass.InitSystem:new()
