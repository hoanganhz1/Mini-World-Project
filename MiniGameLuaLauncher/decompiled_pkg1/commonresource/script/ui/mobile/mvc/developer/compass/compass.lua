local Player_Max_Num = 40
local t_CompassUICache = {}

function UGCGetCompassUI(uiName)
  uiName = "UGC" .. uiName
  if not t_CompassUICache[uiName] then
    t_CompassUICache[uiName] = getglobal(uiName)
  end
  return t_CompassUICache[uiName]
end

function UGCCompass_OnLoad()
  this:RegisterEvent("GIE_COMPASS_CHANGE")
end

function UGCCompass_OnShow()
  UGCGetCompassUI("CompassCircle1"):Hide()
  UGCGetCompassUI("CompassCircle2"):Hide()
  UGCGetCompassUI("CompassHintLine"):Hide()
  if CurWorld and CurWorld:getCurMapID() >= 0 and CurWorld:getCurMapID() <= 2 then
    UGCGetCompassUI("CompassBirthplace"):Show()
  else
    UGCGetCompassUI("CompassBirthplace"):Hide()
  end
end

function UGCCompass_OnEvent()
  if arg1 == "GIE_COMPASS_CHANGE" then
    local ge = GameEventQue:getCurEvent()
    local compassData = ge.body.compass
    UGCUpdateCompass(compassData)
  end
end

function UGCCompassOpenMap_OnClick()
  if UGCModeMgr and UGCModeMgr:IsEditing() and GetInst("MiniUIManager"):IsShown("SceneEditorResourceMainFrameAutoGen") then
    return
  end
  ClientCurGame:enableMinimap(true)
  getglobal("MapFrame"):Show()
end

function UGCUpdateCompass(compassData)
  if ClientCurGame == nil then
    return
  end
  if not UGCGetCompassUI("Compass"):IsShown() then
    return
  end
  local angle = 90 - compassData.angle
  if compassData.rotmode == 0 then
    UGCGetCompassUI("CompassBkg"):SetAngle(angle)
    UGCGetCompassUI("CompassPointer"):SetAngle(0)
  else
    UGCGetCompassUI("CompassPointer"):SetAngle(90 - angle)
    UGCGetCompassUI("CompassBkg"):SetAngle(90)
  end
  local CompassBoss = UGCGetCompassUI("CompassBoss")
  if compassData.guidex == -1000 then
    CompassBoss:Hide()
  else
    CompassBoss:Show()
    CompassBoss:SetPoint("center", "CompassBkg", "center", compassData.guidex, compassData.guidey)
    if compassData.hasboss then
      CompassBoss:SetTexUV("lzy_09")
    else
      CompassBoss:SetTexUV("lzy_altar")
    end
    if CurMainPlayer:getCurWorldMapId() == 0 and not UGCGetCompassUI("InstanceTaskFrame"):IsShown() then
      UGCGetCompassUI("InstanceTaskFrame"):Show()
    end
  end
  UGCGetCompassUI("CompassBirthplace"):SetPoint("center", "CompassBkg", "center", compassData.spawnx, compassData.spawny)
  local CompassDeathplace = UGCGetCompassUI("CompassDeathplace")
  if compassData.deadx == -1000 then
    CompassDeathplace:Hide()
  else
    CompassDeathplace:Show()
    CompassDeathplace:SetPoint("center", "CompassBkg", "center", compassData.deadx, compassData.deady)
  end
  local totemnum = WorldMgr and WorldMgr:getTotemPointNum() or 0
  for i = 1, MAX_TOTEM_NUM do
    local totem = UGCGetCompassUI("CompassTotem" .. i)
    local totempos = compassData.totempos[i - 1]
    if totempos.px == -1000 then
      totem:Hide()
    else
      totem:Show()
      totem:SetPoint("center", "CompassBkg", "center", totempos.px, totempos.py)
      local size = 22
      size = size - math.ceil((totemnum - 1) * 1.7)
      if size < 8 then
        size = 8
      end
      totem:SetSize(size, size)
    end
  end
  local transfernum = 0
  for i = 1, MAX_TRANSFER_NUM do
    local transfer = UGCGetCompassUI("CompassTransfer" .. i)
    local transferpos = compassData.transferpos[i - 1]
    if transferpos.px == -1000 then
      transfer:Hide()
    else
      transfer:Show()
      transfer:SetPoint("center", "CompassBkg", "center", transferpos.px, transferpos.py)
      transfernum = transfernum + 1
    end
  end
  if ClientCurGame:isInGame() then
    local hour = ClientCurGame:getGameTimeHour()
    local surviveDay = CurMainPlayer:getSurviveDay()
    local CompassDay = UGCGetCompassUI("CompassDay")
    local CompassNight = UGCGetCompassUI("CompassNight")
    if surviveDay % 4 == 0 and (18 <= hour or hour < 6) then
      UGCGetCompassUI("CompassSpecialNight"):Show()
      CompassNight:Hide()
      CompassDay:Hide()
    else
      UGCGetCompassUI("CompassSpecialNight"):Hide()
      if 6 <= hour and hour < 20 then
        CompassDay:Show()
        CompassNight:Hide()
      else
        CompassDay:Hide()
        CompassNight:Show()
      end
    end
  end
  if ClientCurGame:isInGame() then
    local playerNum = ClientCurGame:getNumPlayerBriefInfo()
    for i = 1, Player_Max_Num do
      local player = UGCGetCompassUI("CompassPlayer" .. i)
      player:Hide()
      if i <= playerNum then
        local playerInfo = compassData.playerpos[i - 1]
        if playerInfo.px ~= -1000 then
          player:Show()
          player:SetPoint("center", "CompassBkg", "center", playerInfo.px, playerInfo.py)
          local size = 16
          if 5 < playerNum then
            size = size - math.ceil((playerNum - 5) * 0.3)
          end
          player:SetSize(size, size)
        end
      end
    end
  end
  if ClientCurGame:isInGame() and MAX_STARTSTATION_MAEKPOINT_NUM then
    for i = 1, MAX_STARTSTATION_MAEKPOINT_NUM do
      local starStation = UGCGetCompassUI("CompassStarStation" .. i)
      local pos = compassData.starstationpos[i - 1]
      if pos.px == -1000 then
        starStation:Hide()
      else
        starStation:Show()
        starStation:SetPoint("center", "CompassBkg", "center", pos.px, pos.py)
      end
    end
  end
end
