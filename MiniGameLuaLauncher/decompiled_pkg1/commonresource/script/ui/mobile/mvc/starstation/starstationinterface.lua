function OnPlayerEnterStarStationCabin(status, starStationID, cabinPosX, cabinPosY, cabinPosZ)
  GetInst("StarStationManager"):setCabinPos(cabinPosX, cabinPosY, cabinPosZ)
  
  local destStarStationID, destMapID
  local unfinishedTransferRecord = StarStationTransferMgr:getUnfinishedTransferRecord(starStationID, cabinPosX, cabinPosY, cabinPosZ)
  if unfinishedTransferRecord then
    destStarStationID = unfinishedTransferRecord.destStarStationID
    destMapID = unfinishedTransferRecord.destMapID
    if StarStationTransferMgr.addStarStationTransferDesc and 0 < starStationID and 0 < destStarStationID and 0 < AccountManager:getUin() then
      StarStationTransferMgr:addStarStationTransferDesc(starStationID, destStarStationID, AccountManager:getUin())
    end
  end
  local param = {
    status = status,
    starStationID = starStationID,
    destStarStationID = destStarStationID,
    destMapID = destMapID,
    disableOperateUI = false
  }
  GetInst("StarStationManager"):openStarStationView(3, param)
end

function OnPlayerLeaveStarStationCabin(status)
  if GetInst("MiniUIManager"):GetCtrl("StarStationInfoFrame") then
    GetInst("MiniUIManager"):GetCtrl("StarStationInfoFrame"):OnPlayerLeaveStarStationCabin(status)
  end
  GetInst("StarStationManager"):closeStarStationView(2)
  GetInst("StarStationManager"):closeStarStationView(1)
  GetInst("StarStationManager"):setCabinPos(0, 0, 0)
end

function OnStarStationActivated(curMapId, curStarStationID, biomeName)
  local starStationName = GetStarStationName(curMapId, curStarStationID, biomeName)
  if GetInst("MiniUIManager") and GetInst("MiniUIManager"):GetCtrl("StarStationInfoFrame") then
    GetInst("MiniUIManager"):GetCtrl("StarStationInfoFrame"):OnStarStationActivated(curStarStationID)
  end
  return starStationName
end

function OnStarStationConsoleRemoved(starStationID)
  if GetInst("MiniUIManager"):GetCtrl("StarStationInfoFrame") then
    GetInst("MiniUIManager"):GetCtrl("StarStationInfoFrame"):OnStarStationConsoleRemoved(starStationID)
  end
end

function OnStarStationCabinRemoved(mapID, cabinPosX, cabinPosY, cabinPosZ)
  if GetInst("MiniUIManager"):GetCtrl("StarStationInfoFrame") then
    GetInst("MiniUIManager"):GetCtrl("StarStationInfoFrame"):OnStarStationCabinRemoved(mapID, cabinPosX, cabinPosY, cabinPosZ)
  end
end

function OnBlockStarStationConsoleTrigger(isActive)
  GetInst("StarStationManager"):openStarStationView(1, {readOnly = true})
end

function OnLeaveWorld()
  if GetInst("StarStationManager") then
    GetInst("StarStationManager"):closeStarStationView(3)
    GetInst("StarStationManager"):closeStarStationView(2)
    GetInst("StarStationManager"):closeStarStationView(1)
  end
end

function OnStarStationTeleportSuccess(destMapID)
  local gDestStarStationID = GetInst("StarStationManager"):getDefine("gDestStarStationID")
  if gDestStarStationID == -1 then
    return
  end
  if gDestStarStationID == 0 then
    local strMapName = ""
    for i = 1, #StarInfoList do
      if destMapID == StarInfoList[i].id then
        strMapName = GetS(StarInfoList[i].name)
        break
      end
    end
    if ShowGameTips then
      ShowGameTips(GetS(80034, strMapName), 3)
    end
  else
    local starStationDef = StarStationTransferMgr:getStarStationDef(gDestStarStationID)
    if not starStationDef then
      return
    end
    if ShowGameTips then
      ShowGameTips(GetS(80033, starStationDef.starStationName), 3)
    end
  end
  local ugcRuntime = UGCRuntime:GetInst()
  if UGCEnvMgr and ugcRuntime and ugcRuntime.IsUGCGame and ugcRuntime:IsUGCGame() then
    GetInst("UGCEnvInterface"):RefreshPostProcessData()
    if destMapID == StarList.STAR_EARTH then
      GetInst("UGCEnvInterface"):RefreshSkyData()
    end
  end
  GetInst("StarStationManager"):setDefine("gDestStarStationID", -1)
end

function GetStarStationTransferCostStar(srcMapID, destMapID)
  if srcMapID == nil or destMapID == nil then
    return nil
  end
  local costStar
  if srcMapID == destMapID then
    costStar = StarStationTransferCost.TRANSFERCOST_SAMESTAR
  elseif destMapID == StarList.STAR_EARTH then
    costStar = StarStationTransferCost.TRANSFERCOST_CROSSSTAR_DEST_EARTH
  elseif destMapID == StarList.STAR_LIEYAN then
    costStar = StarStationTransferCost.TRANSFERCOST_CROSSSTAR_DEST_LIEYAN
  elseif destMapID == StarList.STAR_MENGYAN then
    costStar = StarStationTransferCost.TRANSFERCOST_CROSSSTAR_DEST_MENGYAN
  end
  return costStar
end

function OnStarStationTransferResult(transferType, result)
  if GetInst("MiniUIManager"):GetCtrl("StarStationTransferFrame") then
    GetInst("MiniUIManager"):GetCtrl("StarStationTransferFrame"):OnStarStationTransferResult(transferType, result)
  end
end

function SanJiaoMenCountDown(player, x, y, z)
  if not (player and x and y) or not z then
    return
  end
  player:gotoPosEx(player:getWorld(), x, y, z)
  local tooldef = ToolDefCsv:get(ITEM_SANJIAOMEN)
  if tooldef and tooldef.ID > 0 and 0 < tooldef.SkillCD then
    player:setSkillCD(tooldef.ID, tooldef.SkillCD)
  end
end
