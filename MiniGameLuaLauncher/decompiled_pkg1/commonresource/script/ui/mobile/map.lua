function MapFrame_OnLoad()
  this:setUpdateTime(0.05)
  
  MapFrame_AddGameEvent()
end

function MapFrame_AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.MiniMapChange, function(context)
    NewEventBridgeOldEvent(GameEventType.MiniMapChange, context)
    arg1 = GameEventType.MiniMapChange
    MapFrame_OnEvent()
  end)
end

function MapFrame_OnEvent()
  if arg1 == "GIE_MINIMAP_CHANGE" and getglobal("MapFrame"):IsShown() then
    local ge = GameEventQue:getCurEvent()
    local mapData = ge.body.minimap
    UpdateMapIcon(mapData)
  end
end

function MapFrame_OnShow()
  local getglobal = _G.getglobal
  if getglobal("FriendFrame"):IsShown() then
    getglobal("FriendFrame"):Hide()
  end
  local headIndex = AccountManager:getRoleModel()
  local skinModel = AccountManager:getRoleSkinModel()
  if 0 < skinModel then
    local skinDef = RoleSkinCsv:get(skinModel)
    if skinDef ~= nil then
      headIndex = skinDef.Head
    end
  end
  local roleIcon = getglobal("MapFrameRoleIcon")
  roleIcon:SetTexture("ui/roleicons/" .. headIndex .. ".png")
  if CurWorld:isExtremityMode() then
    getglobal("MapFrameExtremityScoreTitle"):SetText(GetS(3192))
    local score = AccountManager:getAccountData():getOWScore(CurWorld:getOWID())
    getglobal("MapFrameExtremityScore"):SetText(score)
    getglobal("MapFrameBkg2"):Show()
  else
    getglobal("MapFrameExtremityScoreTitle"):SetText("")
    getglobal("MapFrameExtremityScore"):SetText("")
    getglobal("MapFrameBkg2"):Hide()
  end
  if CurWorld:getCurMapID() == 2 then
    MapFrameSurviveShow()
    getglobal("MapFrameBirthplace"):Hide()
  else
    MapFrameSurviveHide()
    getglobal("MapFrameBirthplace"):Show()
  end
  if not getglobal("MapFrame"):IsReshow() then
    ClientCurGame:setOperateUI(true)
  end
  GetInst("UIManager"):Push2HiddenFrame("ToolModeFrame")
  if GetInst("MiniUIManager"):GetCtrl("clubMain") then
    GetInst("MiniUIManager"):GetCtrl("clubMain"):SetShow(false)
  end
end

function MapFrame_OnHide()
  ShowMainFrame()
  ClientCurGame:enableMinimap(false)
  for i = 1, #t_UIName do
    local frame = getglobal(t_UIName[i])
    if t_UIName[i] == "PlayMainFrame" then
      PlayMainFrameUIShow()
    else
      frame:Show()
    end
  end
  if GetIWorldConfig():getGameData("hideui") == 1 then
    PixelMapInterface:HideCompass()
  end
  CurMainPlayer:setUIHide(false)
  if not getglobal("MapFrame"):IsRehide() then
    ClientCurGame:setOperateUI(false)
  end
  GetInst("UIManager"):PopLastFrame()
  if CurMainPlayer and CurMainPlayer:isSittingInStarStationCabin() then
    GetInst("StarStationManager"):openStarStationView(3)
  end
  if GetInst("MiniUIManager"):GetCtrl("clubMain") then
    GetInst("MiniUIManager"):GetCtrl("clubMain"):SetShow(true)
  end
end

local changeSpeed = 2
local changeOffset = changeSpeed
local curOffset = 0

function MapFrame_OnUpdate()
  local MapFrameDeathUv = getglobal("MapFrameDeathUv")
  if MapFrameDeathUv:IsShown() then
    local size = MapFrameDeathUv:GetWidth()
    size = size - 5
    if size <= 0 then
      size = 113
    end
    MapFrameDeathUv:SetSize(size, size)
  end
end

local t_CacheUIName = {
  "MapFrameRoleBkg",
  "MapFrameRoleIcon",
  "MapFrameBoss",
  "MapFrameBirthplace",
  "MapFrameDeathplace",
  "MapFrameDeathUv",
  "MapFrameTime",
  "MapFrameCoord",
  "MapFrameHeight",
  "MapFrameLight",
  "MapFrameDay",
  "MapFrameNight",
  "MapFrameSurviveDay",
  "MapFrameSpaceSurviveDay",
  "MapFrameMapTex"
}
local t_MapUICache = {}

function GetMapUI(uiName)
  if not t_MapUICache[uiName] then
    t_MapUICache[uiName] = getglobal(uiName)
  end
  return t_MapUICache[uiName]
end

local t_MapUITotemCache = {}

function GetMapUITotem(i)
  if not t_MapUITotemCache[i] then
    t_MapUITotemCache[i] = getglobal("MapFrameTotem" .. i)
  end
  return t_MapUITotemCache[i]
end

local t_MapUITransferCache = {}

function GetMapUITransfer(i)
  if not t_MapUITransferCache[i] then
    t_MapUITransferCache[i] = getglobal("MapFrameTransfer" .. i)
  end
  return t_MapUITransferCache[i]
end

local t_MapUIStationCache = {}

function GetMapUIStation(i)
  if not t_MapUIStationCache[i] then
    t_MapUIStationCache[i] = getglobal("MapFrameStarStation" .. i)
  end
  return t_MapUIStationCache[i]
end

function UpdateMapIcon(mapData)
  local GetMapUI = _G.GetMapUI
  local GetMapUITotem = _G.GetMapUITotem
  local GetMapUITransfer = _G.GetMapUITransfer
  local GetMapUIStation = _G.GetMapUIStation
  local ClientCurGame = _G.ClientCurGame
  local GetS = _G.GetS
  local MAX_TOTEM_NUM = _G.MAX_TOTEM_NUM
  local MAX_TRANSFER_NUM = _G.MAX_TRANSFER_NUM
  local MAX_STARTSTATION_MAEKPOINT_NUM = _G.MAX_STARTSTATION_MAEKPOINT_NUM
  GetMapUI("MapFrameMapTex"):SetTexture2D(MinimapRenderer:GetTexture())
  GetMapUI("MapFrameRoleBkg"):SetPoint("top", "$parent", "topleft", mapData.posx, mapData.posy)
  if mapData.mode == 1 then
    GetMapUI("MapFrameRoleBkg"):SetAngle(mapData.angle, 2)
    GetMapUI("MapFrameRoleIcon"):Hide()
  else
    GetMapUI("MapFrameRoleBkg"):SetAngle(0)
    GetMapUI("MapFrameRoleIcon"):Show()
  end
  if 0 > mapData.guidex then
    GetMapUI("MapFrameBoss"):Hide()
  else
    GetMapUI("MapFrameBoss"):Show()
    GetMapUI("MapFrameBoss"):SetPoint("topleft", "$parent", "topleft", mapData.guidex, mapData.guidey)
    if mapData.hasGetMapUI("MapFrameBoss") then
      GetMapUI("MapFrameBoss"):SetTexUV("lzy_09")
    else
      GetMapUI("MapFrameBoss"):SetTexUV("lzy_altar")
    end
  end
  GetMapUI("MapFrameBirthplace"):SetPoint("topleft", "$parent", "topleft", mapData.spawnx, mapData.spawny)
  if 0 > mapData.deadx then
    GetMapUI("MapFrameDeathplace"):Hide()
    GetMapUI("MapFrameDeathUv"):Hide()
  else
    GetMapUI("MapFrameDeathplace"):Show()
    GetMapUI("MapFrameDeathplace"):SetPoint("topleft", "$parent", "topleft", mapData.deadx, mapData.deady)
    GetMapUI("MapFrameDeathUv"):Show()
  end
  local hour = ClientCurGame:getGameTimeHour()
  GetMapUI("MapFrameTime"):SetText(hour .. ":" .. ClientCurGame:getGameTimeMinute())
  if 6 <= hour and hour < 20 then
    GetMapUI("MapFrameDay"):Show()
    GetMapUI("MapFrameNight"):Hide()
  else
    GetMapUI("MapFrameDay"):Hide()
    GetMapUI("MapFrameNight"):Show()
  end
  local text = "(" .. CurMainPlayer:getBlockX() .. "," .. CurMainPlayer:getBlockZ() .. ")"
  GetMapUI("MapFrameCoord"):SetText(text)
  GetMapUI("MapFrameHeight"):SetText(CurMainPlayer:getBlockY())
  if CurMainPlayer then
    local lightText = CurMainPlayer:getBlockLight()
    GetMapUI("MapFrameLight"):SetText(lightText)
  end
  local dayTitle = GetMapUI("MapFrameSurviveDayTitle")
  local dayIcon = GetMapUI("MapFrameSurviveIcon")
  if CurWorld ~= nil and CurWorld:isCreativeMode() then
    dayIcon:SetTexUV("icon_create_days")
    dayTitle:SetText(GetS(529) .. "\239\188\154")
  elseif CurWorld ~= nil and CurWorld:isGameMakerMode() then
    dayIcon:SetTexUV("icon_edit_days")
    dayTitle:SetText(GetS(746) .. "\239\188\154")
  elseif CurWorld ~= nil and CurWorld:isGameMakerRunMode() then
    dayIcon:SetTexUV("icon_htp_days")
    dayTitle:SetText(GetS(747) .. "\239\188\154")
  else
    dayIcon:SetTexUV("icon_survive_days")
    dayTitle:SetText(GetS(530) .. "\239\188\154")
  end
  local dayText = CurMainPlayer:getSurviveDay()
  local SpaceDayText = CurMainPlayer:getSurviveDay(2)
  GetMapUI("MapFrameSurviveDay"):SetText("#cfed700" .. dayText .. "#n" .. " " .. GetS(3118), 255, 253, 233)
  GetMapUI("MapFrameSpaceSurviveDay"):SetText("#cfed700" .. SpaceDayText .. "#n" .. GetS(3118), 255, 253, 233)
  for i = 1, MAX_TOTEM_NUM do
    local totem = GetMapUITotem(i)
    local totempos = mapData.totempos[i - 1]
    if 0 > totempos.px then
      totem:Hide()
    else
      totem:Show()
      totem:SetPoint("topleft", "$parent", "topleft", totempos.px, totempos.py)
    end
  end
  for i = 1, MAX_TRANSFER_NUM do
    local transfer = GetMapUITransfer(i)
    local transferpos = mapData.transferpos[i - 1]
    if 0 > transferpos.px then
      transfer:Hide()
    else
      transfer:Show()
      transfer:SetPoint("topleft", "$parent", "topleft", transferpos.px, transferpos.py)
    end
  end
  if MAX_STARTSTATION_MAEKPOINT_NUM then
    for i = 1, MAX_STARTSTATION_MAEKPOINT_NUM do
      local starStation = GetMapUIStation(i)
      local pos = mapData.starstationpos[i - 1]
      if 0 > pos.px then
        starStation:Hide()
      else
        starStation:Show()
        starStation:SetSize(52, 36)
        starStation:SetPoint("topleft", "$parent", "topleft", pos.px, pos.py)
      end
    end
  end
end

function MapFrameBackBtn_OnClick()
  getglobal("MapFrame"):Hide()
  local mapframestate = getglobal("MapFrame"):IsShown()
  if mapframestate == false and GetInst("MiniUIManager"):GetCtrl("pixemap") then
    local mapctrl = GetInst("MiniUIManager"):GetCtrl("pixemap")
    mapctrl:StandbyReport("SCREEN_MAP_3D", "Close", "click", nil)
  end
  if getkv("Sleep_Notice_Frame_Show") then
    getglobal("SleepNoticeFrame"):Show()
    setkv("Sleep_Notice_Frame_Show", false)
  end
  if getkv("GUN_Magazine_Show") then
    getglobal("GunMagazine"):Show()
    setkv("GUN_Magazine_Show", false)
  end
end

function MapFrameSurviveHide()
  getglobal("MapFrameBkg2"):Hide()
  getglobal("MapFrameSpaceSurviveDayTitle"):Hide()
  getglobal("MapFrameSpaceSurviveIcon"):Hide()
  getglobal("MapFrameSpaceSurviveDay"):Hide()
end

function MapFrameSurviveShow()
  getglobal("MapFrameBkg2"):Show()
  getglobal("MapFrameSpaceSurviveDayTitle"):Show()
  getglobal("MapFrameSpaceSurviveIcon"):Show()
  getglobal("MapFrameSpaceSurviveDay"):Show()
end
