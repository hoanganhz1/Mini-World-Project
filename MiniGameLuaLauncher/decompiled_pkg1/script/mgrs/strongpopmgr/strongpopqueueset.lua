local strongPopQueueSet = Class("strongPopQueueSet")
local lastGetCfgTime, refreshTime
local minRefreshTime = 3600
local maxRefreshTime = 7200
local currentPopUin
local hasAddNewer = false

function strongPopQueueSet:CheckPopCfgRefresh()
  MiniLog("strongPopQueueSet:CheckPopCfgRefresh")
  if self:CheckNextTime() then
    MiniLog("strongPopQueueSet:CheckPopCfgRefresh next time")
    self:CheckNextGroupTime()
  end
end

function strongPopQueueSet:OnEnterLobby()
  if currentPopUin ~= AccountManager:getUin() then
    return
  end
  self:CheckNextGroupTime()
end

function strongPopQueueSet:CheckNextTime()
  if not lastGetCfgTime or lastGetCfgTime == 0 then
    return true
  end
  if not refreshTime then
    self:SetRefreshTime()
  end
  return getServerTime() >= refreshTime + lastGetCfgTime
end

function strongPopQueueSet:AddInfo()
  if not CanViewNoticeFineNotice.fineCfg then
    return
  end
  if not taskService.taskTypeStatus or not taskService.taskTypeStatus[TaskType.timeLimitRecharge] then
    return
  end
  if not GetInst("UserTaskDataManager").data.hasReceiveNewTask then
    MiniLog("AddInfo check new task init not ok")
    return
  end
  self.retInfo = {}
  self:AddCanViewActivityInfo()
  self:AddStrongPopViewInfo()
  self:AddFineNotice()
  self:AddNewerTask()
  self.retInfo = strongPopCheckCanPop:CheckBySet(self.retInfo)
  self:OnSetInfo()
  currentPopUin = AccountManager:getUin()
end

function strongPopQueueSet:AddNewerTask()
  if strongPopCheckCanPop:CheckCanPopNewerTask() or hasAddNewer then
    hasAddNewer = true
    MiniLog("has add newer task")
    local popCfg = {}
    popCfg.cfg = {id = 1}
    popCfg.index = strongPopQueueCfg.newer_Task_Order_Num
    popCfg.popType = strongPopQueueCfg.popType_newerWindow
    
    function popCfg.addPopFunc(cfg)
      GetInst("jumpMgr"):tryExecuteNewerTask(cfg)
      self:AddWaitPage()
    end
    
    table.insert(self.retInfo, popCfg)
  end
end

function strongPopQueueSet:CheckNextGroupTime()
  local lastTime = strongPopQueueRecord:GetLastPopTime()
  local currentTime = getServerTime()
  self:AddInfo()
end

function strongPopQueueSet:AddStrongPopViewInfo()
  for i, v in ipairs(CanViewNoticeStrongPop.mArray_strongPopupConfig or {}) do
    local popCfg = {}
    popCfg.cfg = v
    popCfg.index = v.properties.orderNum
    popCfg.popType = strongPopQueueCfg.popType_strongPopView
    
    function popCfg.addPopFunc(cfg)
      GetInst("jumpMgr"):tryExecuteStrongPopupV2(cfg)
      self:AddWaitPage()
    end
    
    table.insert(self.retInfo, popCfg)
  end
end

function strongPopQueueSet:AddWaitPage()
  local cmdPageCD = ClassList.cmdPageCD.new()
  GetInst("jumpMgr").mQueueForStrongPopup:pushCmd(cmdPageCD)
end

function strongPopQueueSet:AddWaitPageToNext()
  local cmdPageCD = ClassList.cmdPageCD.new()
  local runingCmdArr = GetInst("jumpMgr").mQueueForStrongPopup.mCmdArray
  table.insert(runingCmdArr, 2, cmdPageCD)
end

function strongPopQueueSet:AddCanViewActivityInfo()
  for i, v in ipairs(CanViewActivity:GetUseCfg() or {}) do
    if v.activityCfg.properties.autoPop == 1 then
      local popCfg = {}
      popCfg.cfg = v.activityCfg
      popCfg.index = v.activityCfg.properties.popOrderNum
      popCfg.popType = strongPopQueueCfg.popType_activity
      
      function popCfg.addPopFunc(cfg)
        GetInst("jumpMgr"):tryExecuteActivity(cfg)
        self:AddWaitPage()
      end
      
      table.insert(self.retInfo, popCfg)
    end
  end
end

function strongPopQueueSet:AddFineNotice()
  local fineActivityPopItem = CanViewNoticeFineNotice:getPopItem()
  if fineActivityPopItem then
    local popCfg = {}
    popCfg.cfg = fineActivityPopItem
    popCfg.index = strongPopQueueCfg.fineActivity_Order_Num
    popCfg.popType = strongPopQueueCfg.popType_fineActivity
    
    function popCfg.addPopFunc(cfg)
      GetInst("jumpMgr"):tryExecuteFineActivity(cfg)
      self:AddWaitPage()
    end
    
    table.insert(self.retInfo, popCfg)
  end
end

function strongPopQueueSet:SetRefreshTime()
  refreshTime = math.random(minRefreshTime, maxRefreshTime)
end

function strongPopQueueSet:OnSetInfo()
  lastGetCfgTime = getServerTime()
  self:SetRefreshTime()
  strongPopQueueMgr:OnSetComplete(self.retInfo)
end

function strongPopQueueSet:SetHasPop(cfg)
  strongPopQueueRecord:SetItemHasPop(cfg)
  strongPopCheckCanPop:SetHasPop(cfg)
end

function strongPopQueueSet:SetNewerTaskInfoComplete()
  GetInst("UserTaskDataManager").data.hasReceiveNewTask = true
  threadpool:work(function()
    threadpool:wait(0.05)
    strongPopQueueSet:AddInfo()
  end)
end

function strongPopQueueSet:OnSwitchAccount()
  lastGetCfgTime = nil
  refreshTime = nil
  hasAddNewer = false
  GetInst("UserTaskDataManager").data.hasReceiveNewTask = false
end

if not _G.strongPopQueueSet then
  _G.strongPopQueueSet = strongPopQueueSet.new()
end
