local strongPopQueueMgr = Class("strongPopQueueMgr")
local sort = strongPopQueueSort
local preLoad = strongPopQueuePreload
local setGroup = strongPopQueueSetGroup
local checkView = strongPopCheckCanPop
local hasNerTask = false
local allData = {}
local downLoadCompleteDate = {}

function strongPopQueueMgr:OnSetComplete(_allData)
  allData = _allData
  sort:Invoke(allData, strongPopQueueCfg.sortType_AllData)
end

function strongPopQueueMgr:OnSortComplete(sortType)
  if sortType == strongPopQueueCfg.sortType_AllData then
    allData = strongPopCheckCanPop:CheckByPreLoad(allData)
    preLoad:Invoke(allData)
    return
  end
  if sortType == strongPopQueueCfg.sortType_DownLoadData then
    setGroup:Invoke(downLoadCompleteDate)
    return
  end
end

function strongPopQueueMgr:OnPreLoadComplete(_downLoadCompleteDate)
  downLoadCompleteDate = _downLoadCompleteDate
  sort:Invoke(downLoadCompleteDate, strongPopQueueCfg.sortType_DownLoadData)
end

function strongPopQueueMgr:OnSetGroupComplete()
  MiniLog("OnSetGroupComplete length ", #downLoadCompleteDate)
  checkView:Invoke(downLoadCompleteDate)
end

function strongPopQueueMgr:OnCheckComplete()
  self:InvokeQueue()
end

function strongPopQueueMgr:InvokeQueue()
  MiniLog("strongPopQueueMgr:InvokeQueue length ", #downLoadCompleteDate)
  if GetInst("jumpMgr"):GetRuningCmd() and GetInst("jumpMgr"):GetRuningCmd().className ~= "cmdWaitPageClose" then
    GetInst("jumpMgr"):clearQueue(true)
  else
    GetInst("jumpMgr"):clearQueue()
  end
  local ctrl = GetMainV2LobbyCtrl()
  if ctrl and ctrl.activityBarCtrl then
    ctrl.activityBarCtrl:RefreshComeBack()
  end
  if not strongPopCheckCanPop:GetPopViewOk() then
    return
  end
  for i, v in ipairs(downLoadCompleteDate) do
    v.addPopFunc(v)
  end
  self:AddOtherQueue()
  GetInst("jumpMgr"):runQueue()
end

function strongPopQueueMgr:AddOtherQueue()
  if not CanViewActivity.activityConfig then
    return
  end
  if GetInst("MainV2Config") and GetInst("MainV2Config"):isUseMainV2() then
    return
  end
  local jumpMgr = GetInst("jumpMgr")
  local cmd = ClassList[jumpMgr.jumpTypeToFunction[jumpMgr_eJumpType.eHomeLandEnterGuide].cmd]
  local func = jumpMgr.jumpTypeToFunction[jumpMgr_eJumpType.eHomeLandEnterGuide].func
  local cmd = cmd.new({
    callBack = bind(func, self)
  })
  jumpMgr.mQueueForStrongPopup:pushCmd(cmd)
  jumpMgr.mQueueForStrongPopup:pushCmd(ClassList.cmdWaitPageClose.new({pageName = "GuideTips"}))
  local cmd = ClassList[jumpMgr.jumpTypeToFunction[jumpMgr_eJumpType.eSocialHallEnterGuide].cmd]
  local func = jumpMgr.jumpTypeToFunction[jumpMgr_eJumpType.eSocialHallEnterGuide].func
  local cmd = cmd.new({
    callBack = bind(func, self)
  })
  jumpMgr.mQueueForStrongPopup:pushCmd(cmd)
end

function strongPopQueueMgr:OnEnterLobby()
  self.OnSwitchAccount()
  strongPopQueueSet:OnEnterLobby()
end

function strongPopQueueMgr:OnSwitchAccount()
  MiniLog("strongPopQueueMgr:OnSwitchAccount")
  strongPopQueueSet:OnSwitchAccount()
  strongPopQueueSetGroup:OnSwitchAccount()
  strongPopQueuePreload:OnSwitchAccount()
  strongPopQueueRecord:OnSwitchAccount()
  strongPopCheckCanPop:OnSwitchAccount()
  GetInst("jumpMgr"):stopRuningQueue()
end

function strongPopQueueMgr:RegisterEvent()
  local eventMgr = GetInst("eventMgr")
  eventMgr:register(EnumGameEvent.MiniLobby_OnShowImmediately, self.OnEnterLobby, self)
end

if not _G.strongPopQueueMgr then
  _G.strongPopQueueMgr = strongPopQueueMgr.new()
  _G.strongPopQueueMgr:RegisterEvent()
end
