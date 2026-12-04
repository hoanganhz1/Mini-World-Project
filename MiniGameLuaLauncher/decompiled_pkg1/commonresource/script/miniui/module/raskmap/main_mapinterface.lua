PixelMapInterface = {}
PixelMapInterface.__private = {}
local __private = PixelMapInterface.__private

function PixelMapInterface:OnEnterWorld()
  if PixelMapInterface:IsShowCompass() then
    PixelMapInterface:HideCompass()
    PixelMapInterface:ShowCompass()
    PixelMapInterface:HideMiniMap()
  end
end

function PixelMapInterface:OnLeaveWorld()
end

function PixelMapInterface:UseNewSmallMap()
  local curOwid
  if CurWorld then
    curOwid = CurWorld:getOWID()
  end
  return PixelMapMgr:GetInstanceLua():IsEnable() and not IsNewbieWorld(curOwid)
end

function PixelMapInterface:ShowMiniMap()
  if PixelMapInterface:UseNewSmallMap() then
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/common",
      "miniui/miniworld/c_ingame",
      "miniui/miniworld/common_comp",
      "miniui/miniworld/adventure"
    })
    GetInst("MiniUIManager"):OpenUI("pixelmap", "miniui/miniworld/adventure", "pixelmapAutoGen", {})
    HideNewSleepNoticeFrame(true)
    local ctrl = GetInst("MiniUIManager"):GetCtrl("main_minimap")
    if ctrl then
      local infos = ctrl:GetAllTriggerGraphsInfo()
      local ctrl1 = GetInst("MiniUIManager"):GetCtrl("pixelmap")
      if ctrl1 then
        ctrl1:RefMapGraphs(infos)
      end
    end
  else
    if ClientCurGame and ClientCurGame.enableMinimap then
      ClientCurGame:enableMinimap(true)
    end
    getglobal("MapFrame"):Show()
  end
end

function PixelMapInterface:IsShowMiniMap()
  if PixelMapInterface:UseNewSmallMap() then
    return GetInst("MiniUIManager"):IsShown("pixelmapAutoGen")
  else
    return getglobal("MapFrame"):IsShown()
  end
end

function PixelMapInterface:HideMiniMap()
  if PixelMapInterface:UseNewSmallMap() then
    if getglobal("MapFrame"):IsShown() then
      getglobal("MapFrame"):Hide()
      ClientCurGame:enableMinimap(false)
    end
    GetInst("MiniUIManager"):CloseUI("pixelmapAutoGen")
  else
    if ClientCurGame and ClientCurGame.enableMinimap then
      ClientCurGame:enableMinimap(false)
    end
    getglobal("MapFrame"):Hide()
  end
end

function PixelMapInterface:ShowCompass()
  if PixelMapInterface:UseNewSmallMap() then
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/common",
      "miniui/miniworld/c_ingame",
      "miniui/miniworld/common_comp",
      "miniui/miniworld/adventure"
    })
    GetInst("MiniUIManager"):OpenUI("main_minimap", "miniui/miniworld/adventure", "main_minimapAutoGen", {})
  else
    getglobal("Compass"):Show()
  end
end

function PixelMapInterface:IsShowCompass()
  if PixelMapInterface:UseNewSmallMap() then
    return GetInst("MiniUIManager"):IsShown("main_minimapAutoGen")
  else
    return getglobal("Compass"):IsShown()
  end
end

function PixelMapInterface:HideCompass()
  if PixelMapInterface:UseNewSmallMap() then
    GetInst("MiniUIManager"):CloseUI("main_minimapAutoGen")
  else
    getglobal("Compass"):Hide()
  end
end

function PixelMapInterface:InitOfficialMakerBorth(pData)
  local coord = MapInfoRefreshCenter:GetBirthPos(CurWorld._cptr)
  local x, y, z = CoordDivBlock(coord.x, coord.y, coord.z)
  table.insert(pData, {
    type = "Birth",
    posX = x,
    posZ = z
  })
end

function PixelMapInterface:InitOfficialMakerStation(pData)
  local transferDefnum = StarStationTransferMgr:getStarStationDefNum()
  for i = 1, transferDefnum do
    local StarStationDef = StarStationTransferMgr:getStarStationDefByIndex(i - 1)
    if CurWorld and CurWorld:getCurMapID() == StarStationDef.mapID and StarStationDef.isSign then
      table.insert(pData, {
        type = "StarStation",
        posX = StarStationDef.consolePosX,
        posZ = StarStationDef.consolePosZ
      })
    end
  end
end

function PixelMapInterface:InitOfficialMakerDeath(pData)
  if WorldMgr and WorldMgr:isSurviveMode() then
    return
  end
  if CurMainPlayer.m_DieRecordTicks >= 0 then
    local x, y, z = CoordDivBlock(CurMainPlayer.m_DiePos.x, 0, CurMainPlayer.m_DiePos.z)
    table.insert(pData, {
      type = "Death",
      posX = x,
      posZ = z
    })
  end
end

function PixelMapInterface:InitOfficialMakerTotem(pData)
  local totemnum = WorldMgr:getTotemPointNum()
  for i = 1, totemnum do
    if CurWorld and CurWorld:getCurMapID() == WorldMgr:getTotemPointMap(i - 1) then
      local coord = WorldMgr:getTotemPoint(i - 1)
      table.insert(pData, {
        type = "Totem",
        posX = coord.x,
        posZ = coord.z
      })
    end
  end
end

function PixelMapInterface:InitOfficialMakerTransfer(pData)
  local portalnum = TransferMgr:getTransferDefNum()
  for i = 1, portalnum do
    local potaldef = TransferMgr:getTransferDef(i - 1, true)
    if CurWorld and CurWorld:getCurMapID() == potaldef.MapID then
      table.insert(pData, {
        type = "Portal",
        posX = potaldef.x,
        posZ = potaldef.z
      })
    end
  end
end

function PixelMapInterface:InitOfficialMakerOtherPlayer(pData)
  if not ClientCurGame or not ClientCurGame.getNumPlayerBriefInfo then
    return
  end
  local enemy_hide = WorldMgr:isGameMakerRunMode() and ClientCurGame:getRuleOptionVal(GMRULE_MINIMAP_TEAMS) == 1
  local nplayers = ClientCurGame:getNumPlayerBriefInfo()
  for i = 1, nplayers do
    local player = ClientCurGame:getPlayerBriefInfo(i - 1)
    if not (player.uin ~= AccountManager:getUin() and player.exposePosToOther) or CurMainPlayer:getCurWorldMapId() ~= player.mapid or enemy_hide and (CurMainPlayer:getTeam() ~= player.teamid or player.teamid == 0) then
    else
      x, y, z = CoordDivBlock(player.x, player.y, player.z)
      table.insert(pData, {
        type = "OtherPlayer",
        posX = x,
        posZ = z,
        pixelMapScale = 0.5
      })
    end
  end
end

function PixelMapInterface:InitOfficialMakerBoss(pData)
  if not CurWorld then
    return
  end
  local actorManage = CurWorld:getActorMgr()
  local bossNum = actorManage:getNumBoss()
  for i = 1, bossNum do
    local boss = actorManage:getBoss(i - 1)
    local pos = tolua.cast(boss, "ClientActor"):getPosition()
    x, y, z = CoordDivBlock(pos.x, pos.y, pos.z)
    table.insert(pData, {
      type = "Boss",
      posX = x,
      posZ = z
    })
  end
  local pos = WCoord()
  local isHave = false
  isHave = CurWorld:getBossInfo(pos)
  if isHave and bossNum == 0 then
    table.insert(pData, {
      type = "Boss",
      posX = pos.x,
      posZ = pos.z
    })
  end
end

function PixelMapInterface:InitOfficialMakerDeathJar(pData)
  if not CurWorld then
    return
  end
  if not WorldMgr or not WorldMgr:isSurviveMode() then
    return
  end
  local jarNum = CurWorld:getDeathJarNum()
  for i = 1, jarNum do
    local blockpos = CurWorld:getDeathJarPosByIdx(i - 1)
    local jarType = i == jarNum and "DeathJarNewest" or "DeathJar"
    table.insert(pData, {
      type = jarType,
      posX = blockpos.x,
      posZ = blockpos.z
    })
  end
end

function PixelMapInterface:InitOfficialMaker(pData)
  self:InitOfficialMakerBorth(pData)
  self:InitOfficialMakerStation(pData)
  self:InitOfficialMakerDeath(pData)
  self:InitOfficialMakerTotem(pData)
  self:InitOfficialMakerTransfer(pData)
  self:InitOfficialMakerOtherPlayer(pData)
  self:InitOfficialMakerBoss(pData)
  self:InitOfficialMakerDeathJar(pData)
  for k, v in pairs(pData) do
    self:FillMakerData(v)
  end
end

function PixelMapInterface:FillMakerData(pMakerData)
  pMakerData.name = pMakerData.name and pMakerData.name or OfficialMakerConfig[pMakerData.type].name
  pMakerData.iconName = pMakerData.iconName and pMakerData.iconName or OfficialMakerConfig[pMakerData.type].iconName
  pMakerData.zoomMin = pMakerData.zoomMin and pMakerData.zoomMin or OfficialMakerConfig[pMakerData.type].zoomMin
  pMakerData.zoomMax = pMakerData.zoomMax and pMakerData.zoomMax or OfficialMakerConfig[pMakerData.type].zoomMax
  pMakerData.isTrace = pMakerData.isTrace ~= nil and pMakerData.isTrace or OfficialMakerConfig[pMakerData.type].isTrace
  pMakerData.isRadarTrace = pMakerData.isRadarTrace ~= nil and pMakerData.isRadarTrace or OfficialMakerConfig[pMakerData.type].isRadarTrace
  pMakerData.appearInBlockFog = pMakerData.appearInBlockFog ~= nil and pMakerData.appearInBlockFog or OfficialMakerConfig[pMakerData.type].appearInBlockFog
  pMakerData.isCanUI = pMakerData.isCanUI and pMakerData.isCanUI or OfficialMakerConfig[pMakerData.type].isCanUI
  pMakerData.desc = pMakerData.desc and pMakerData.desc or OfficialMakerConfig[pMakerData.type].desc
  pMakerData.level = pMakerData.level and pMakerData.level or OfficialMakerConfig[pMakerData.type].level
  if pMakerData.type ~= "CustomMark" then
    local owid = CurWorld:getOWID()
    local mapId = CurWorld:getCurMapID()
    local path = "data/" .. "pixelMapMarker/w" .. owid .. "/" .. "m_" .. mapId
    local localData = GetInst("LocalDataManager"):CreatePlayerData("root", path):SetEncryptFlag("xxtea_64")
    local localDataChunk = localData:GetDataChunk()
    if not localDataChunk.officialMarkerDataFill then
      return
    else
      local fillData = self:FindCustomOfficialData(localDataChunk.officialMarkerDataFill, pMakerData.posX, pMakerData.posZ, pMakerData.type)
      if fillData then
        for k, v in pairs(fillData) do
          pMakerData[k] = v
        end
      end
    end
  end
end

function PixelMapInterface:FindCustomOfficialData(pData, pX, pZ, pType)
  if not pData then
    return nil
  end
  for k, data in pairs(pData) do
    if data.posX == pX and data.posZ == pZ and data.type == pType then
      return data
    end
  end
end

function PixelMapInterface:newShape(shapeid, type, isshow, r, g, b, a)
  if PixelMapInterface:UseNewSmallMap() then
    local ctrl = GetInst("MiniUIManager"):GetCtrl("main_minimap")
    if ctrl then
      ctrl:newShape(shapeid, type, isshow, r, g, b, a)
    end
    local ctrl1 = GetInst("MiniUIManager"):GetCtrl("pixelmap")
    if ctrl1 then
      ctrl1:newShape(shapeid, type, isshow, r, g, b, a)
    end
  end
end

function PixelMapInterface:updateCircle(shapeid, cx, cz, r)
  if PixelMapInterface:UseNewSmallMap() then
    local ctrl = GetInst("MiniUIManager"):GetCtrl("main_minimap")
    if ctrl then
      ctrl:updateCircle(shapeid, cx, cz, r)
    end
    local ctrl1 = GetInst("MiniUIManager"):GetCtrl("pixelmap")
    if ctrl1 then
      ctrl1:updateCircle(shapeid, cx, cz, r)
    end
  end
end

function PixelMapInterface:showShape(shapeid, showflag)
  if PixelMapInterface:UseNewSmallMap() then
    local ctrl = GetInst("MiniUIManager"):GetCtrl("main_minimap")
    if ctrl then
      ctrl:showShape(shapeid, showflag)
    end
    local ctrl1 = GetInst("MiniUIManager"):GetCtrl("pixelmap")
    if ctrl1 then
      ctrl1:showShape(shapeid, showflag)
    end
  end
end

function PixelMapInterface:deleteShape(shapeid)
  if PixelMapInterface:UseNewSmallMap() then
    local ctrl = GetInst("MiniUIManager"):GetCtrl("main_minimap")
    if ctrl then
      ctrl:deleteShape(shapeid)
    end
    local ctrl1 = GetInst("MiniUIManager"):GetCtrl("pixelmap")
    if ctrl1 then
      ctrl1:deleteShape(shapeid)
    end
  end
end

function PixelMapInterface:updateLine(shapeid, sx, sz, ex, ez)
  if PixelMapInterface:UseNewSmallMap() then
    local ctrl = GetInst("MiniUIManager"):GetCtrl("main_minimap")
    if ctrl then
      ctrl:updateLine(shapeid, sx, sz, ex, ez)
    end
    local ctrl1 = GetInst("MiniUIManager"):GetCtrl("pixelmap")
    if ctrl1 then
      ctrl1:updateLine(shapeid, sx, sz, ex, ez)
    end
  end
end

function PixelMapInterface:updateRectangle(shapeid, sx, sz, w, h)
  if PixelMapInterface:UseNewSmallMap() then
    local ctrl = GetInst("MiniUIManager"):GetCtrl("main_minimap")
    if ctrl then
      ctrl:updateRectangle(shapeid, sx, sz, w, h)
    end
    local ctrl1 = GetInst("MiniUIManager"):GetCtrl("pixelmap")
    if ctrl1 then
      ctrl1:updateRectangle(shapeid, sx, sz, w, h)
    end
  end
end

function PixelMapInterface:setShapeColor(shapeid, r, g, b, a)
  if PixelMapInterface:UseNewSmallMap() then
    local ctrl = GetInst("MiniUIManager"):GetCtrl("main_minimap")
    if ctrl then
      ctrl:setShapeColor(shapeid, r, g, b, a)
    end
  end
end
