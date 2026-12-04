local strongPopCheckCanPop = Class("strongPopCheckCanPop")

function strongPopCheckCanPop:Invoke(downLoadCompleteDate)
  local retTable = self:CheckPop(downLoadCompleteDate)
  self:CopyRetToComplete(retTable, downLoadCompleteDate)
  if ClientCurGame and ClientCurGame:isInGame() then
    MiniLog("isInGame not ok")
    return
  end
  if GetInst("MiniUIGuideMgr"):CheckGuideIsFinished(true, "lobby") or GetInst("MiniUIGuideMgr"):CheckGuideIsFinished(true, "homepage") then
  else
    MiniLog("CheckGuideIsFinished not ok")
    return
  end
  if not GetIsOldGuideFinish() then
    MiniLog("GetIsOldGuideFinish not ok")
    return
  end
  if GetInst("UIManager"):GetCtrl("StrongPopup", "uiCtrlOpenList") then
    return
  end
  if not self:GetPopViewOk() then
    return
  end
  strongPopQueueMgr:OnCheckComplete()
end

function strongPopCheckCanPop:CopyRetToComplete(retTable, downLoadCompleteDate)
  for i = 1, #downLoadCompleteDate do
    downLoadCompleteDate[i] = nil
  end
  for i = 1, #retTable do
    downLoadCompleteDate[i] = retTable[i]
  end
end

function strongPopCheckCanPop:GetPopViewOk()
  local oldUI = {
    "LoadingFrame",
    "RoomFrame",
    "MiniWorksFrame",
    "Shop",
    "FriendFrame",
    "NewBattlePass",
    "MailFrame",
    "SetMenuFrame",
    "ActivityMainFrame",
    "PlayerExhibitionCenter",
    "PlayMainFrame",
    "CreateWorldFrame",
    "StrongPopup",
    "lobbyMapArchiveList",
    "HomeChestFrame"
  }
  for i, v in ipairs(oldUI) do
    if IsUIFrameShown(v) then
      MiniLog("IsUIFrameShown", v)
      return
    end
  end
  local uiManagerViewList = GetInst("UIManager").uiCtrlOpenList
  if 0 < #uiManagerViewList then
    local hasChatCtrl = false
    for index, value in ipairs(uiManagerViewList) do
      MiniLog("open ui name is", value.className)
      if value.className == "ChatCtrl" then
        hasChatCtrl = true
      end
    end
    if not hasChatCtrl then
      MiniLog("#uiManagerViewList > 0")
      return
    end
  end
  if self:GetMiniUIManagerViewShow() then
    MiniLog("self:GetMiniUIManagerViewShow()")
    return
  end
  if MiniLobbyFrameCenterOpeningMultiplayer then
    return
  end
  return true
end

function strongPopCheckCanPop:GetMiniUIManagerViewShow()
  local miniUIManager = GetInst("MiniUIManager")
  for i, v in pairs(miniUIManager.uilist) do
    if v.node and v.node:isVisible() and i ~= "MainV2LobbyCtrl" then
      return true
    end
  end
  return false
end

function strongPopCheckCanPop:CheckPop(popTable)
  local retInfo = {}
  for i, v in ipairs(popTable) do
    if self:CheckPopItem(v) then
      table.insert(retInfo, v)
    end
  end
  return retInfo
end

function strongPopCheckCanPop:CheckBySet(popTable)
  return popTable
end

function strongPopCheckCanPop:CheckByPreLoad(popTable)
  local retInfo = {}
  for i, v in ipairs(popTable) do
    if not self:CheckCurrentFirstPop(v) then
      table.insert(retInfo, v)
    elseif self:checkPopCd(v) then
      table.insert(retInfo, v)
    end
  end
  return retInfo
end

function strongPopCheckCanPop:CheckPopItem(item)
  if not self:checkPopCd(item) then
    MiniLog("checkPopCd not ok")
    return
  end
  if not self:CheckCurrentFirstPop(item) then
    MiniLog("CheckCurrentFirstPop not ok")
    return
  end
  return true
end

function strongPopCheckCanPop:checkPopCd(cfg)
  local popRecord = strongPopQueueRecord:GetCfgPopRecord(cfg)
  if not self.hasPopId then
    self.hasPopId = {}
  end
  for i, v in ipairs(self.hasPopId) do
    if v == cfg.cfg.id then
      return false
    end
  end
  if not popRecord then
    return true
  end
  local now_ = getServerTime()
  local lastTime = popRecord.popTime
  local cd = strongPopQueueCfg.defaultSelfTime
  if cfg.popType == strongPopQueueCfg.popType_strongPopView then
    cd = CanViewNotice:GetCd(cfg.cfg) or 0
    MiniLog("pop cd is", cd)
  end
  if cfg.popType == strongPopQueueCfg.popType_fineActivity then
    cd = 1
  end
  MiniLog("lastTime is", lastTime)
  return now_ >= lastTime + cd
end

function strongPopCheckCanPop:CheckCurrentFirstPop(cfg)
  local hasPop = strongPopQueueRecord:GetCurrentPopRecord(cfg)
  return not hasPop
end

function strongPopCheckCanPop:CheckPageCDNext()
  if not self:GetPopViewOk() then
    return false
  end
  if ClientCurGame and ClientCurGame:isInGame() then
    MiniLog("isInGame not ok")
    return false
  end
  return true
end

function strongPopCheckCanPop:CheckCanPopNewerTask()
  DebugMissionLog("\230\150\176\230\137\139\228\187\187\229\138\161-CheckNewNoviceTask \230\163\128\230\181\139\230\139\141\232\132\184")
  local timesKey = "pop_skin_try_on_times" .. AccountManager:getUin()
  local times = getkv(timesKey) or 0
  if 3 <= times then
    GetInst("eventMgr"):dispatch(GameEnum.eEvent.ePageClose, {pageName = "NewerTask"})
    return
  end
  local lastTimeKey = "pop_skin_try_on_lasttime" .. AccountManager:getUin()
  local lasttime = getkv(lastTimeKey) or 0
  local curtime = os.time()
  local lastday = math.floor(lasttime / 86400)
  local curday = math.floor(curtime / 86400)
  if not GetInst("UserTaskDataManager").data.NewNoviceTaskData.init then
  elseif GetInst("UserTaskDataManager").data.NewNoviceTaskData.notice_flag == 0 and GetInst("MiniUIGuideMgr"):CheckGuideIsFinished() then
    return true
  end
  GetInst("eventMgr"):dispatch(GameEnum.eEvent.ePageClose, {pageName = "NewerTask"})
end

function strongPopCheckCanPop:OnSwitchAccount()
  self.hasPopId = {}
end

function strongPopCheckCanPop:SetHasPop(cfg)
  table.insert(self.hasPopId, cfg.cfg.id)
end

if not _G.strongPopCheckCanPop then
  _G.strongPopCheckCanPop = strongPopCheckCanPop.new()
end
