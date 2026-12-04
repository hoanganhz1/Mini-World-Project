local SocialHallPuzzleCtrl = Class("SocialHallPuzzleCtrl", ClassList.UIBaseCtrl)
local rewardTipInfo = {}

function SocialHallPuzzleCtrl:Create(param)
  return ClassList[self.className].new(param)
end

function SocialHallPuzzleCtrl:Init(param)
  self.super.Init(self, param)
  self.define.rewardInfo = param
end

function SocialHallPuzzleCtrl:Refresh()
  self:RefreshPuzzleInfo()
  self:RefreshTaskInfo()
  self:RefreshTime()
  SocialHallActivityManager:PullPuzzleNum()
end

function SocialHallPuzzleCtrl:RefreshTime()
  local puzzleCfg = CanViewActivity:GetCfgById(1091)
  if puzzleCfg then
    local startTime, endTime = CanViewActivity:GetCfgTime(puzzleCfg)
    local startTime = TimerApi.getLocalTime("%m.%d", startTime)
    local endTime = TimerApi.getLocalTime("%m.%d", endTime)
    self.view:SetTimeRange(startTime, endTime)
  end
end

function SocialHallPuzzleCtrl:RefreshTaskInfo()
  if SocialHallActivityManager.taskCfg and SocialHallActivityManager.taskStatus then
    self.view.widgets.list_mission:setNumItems(#self:GetShowTaskInfo())
    local fragmentTask = self:GetFragmentTask()
    print("self.view.widgets.list_fragment_reward:setNumItems", #fragmentTask - 1)
    self.view.widgets.list_fragment_reward:setNumItems(#fragmentTask - 1)
    self.view:RefreshBigReward()
    self.view:RefreshReceiveAllBtn()
  end
end

function SocialHallPuzzleCtrl:RefreshPuzzleInfo()
  if SocialHallActivityManager.fragmentInfo and SocialHallActivityManager.taskStatus then
    self.view.widgets.list_puzzle:setNumItems(#SocialHallPuzzleLoader:GetData())
    self:SetFragmentNumTip()
    self.view:RefreshFragmentProcess()
  end
end

function SocialHallPuzzleCtrl:Start()
  self.model:OnStart()
end

function SocialHallPuzzleCtrl:GetShowTaskInfo()
  if self.showTaskInfo and #self.showTaskInfo ~= 0 then
    self.showTaskInfo = TaskApi:SortTask(self.showTaskInfo, SocialHallActivityManager.taskStatus)
    return self.showTaskInfo
  end
  if SocialHallActivityManager.taskCfg then
    self.showTaskInfo = {}
    for _, taskCfg in ipairs(SocialHallActivityManager.taskCfg) do
      for taskType, taskInfo in pairs(taskCfg.conditions) do
        if tonumber(taskType) ~= UserTaskReportType.SocialHallTask_GetFragment then
          table.insert(self.showTaskInfo, taskCfg)
        end
      end
    end
    self.showTaskInfo = TaskApi:SortTask(self.showTaskInfo, SocialHallActivityManager.taskStatus)
    print("showTaskInfo is", table2json(self.showTaskInfo))
    return self.showTaskInfo
  end
  return {}
end

function SocialHallPuzzleCtrl:RegisterUIEvents()
  MiniLog("SocialHallRewardCtrl:RegisterUIEvents invoke", tolua.isnull(self.view.widgets.list_puzzle))
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  local MiniUIComponents = GetInst("MiniUIComponents")
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_close, UIEventType_Click, self.CloseClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_get_all, UIEventType_Click, self.ReceiveAll, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.tipBg, UIEventType_Click, self.OnClickTipBg, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_questionmark, UIEventType_Click, self.OnClickTipBtn, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_gift, UIEventType_Click, self.ReceiveBigReward, self)
  MiniUIComponents:setCallbackWithCaller(self.view.widgets.list_mission, "GList.itemRenderer", self.TaskItemRender, self)
  MiniUIComponents:setCallbackWithCaller(self.view.widgets.list_puzzle, "GList.itemRenderer", self.PuzzleItemRender, self)
  MiniUIComponents:setCallbackWithCaller(self.view.widgets.list_fragment_reward, "GList.itemRenderer", self.FragmentRewardItemRender, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.list_fragment_reward, UIEventType_ClickItem, self.FragmentRewardClick, self)
end

function SocialHallPuzzleCtrl:OnPageClose(eventName, param)
  if param.pageName == "SocialHallReward" then
    local rewardInfo = param.pageContent
    rewardTipInfo = rewardInfo
    local csvCfg = SocialHallPuzzleLoader:GetData()
    local playAnimInfo = {}
    for _, value in ipairs(rewardInfo) do
      for _, cfg in ipairs(csvCfg) do
        if tonumber(cfg.ID) == tonumber(value.id) and self:GetOldFragmentNum(csvCfg.ID) == 0 then
          local position = tonumber(cfg.Position)
          local listPuzzle = self.view.widgets.list_puzzle
          local item = listPuzzle:getChildAt(position - 1)
          table.insert(playAnimInfo, {position = position, item = item})
          break
        end
      end
    end
    for i, v in ipairs(playAnimInfo) do
      local position = v.position
      local item = v.item
      self.view:PlayGetFragmentAnimation(item, position, i == #playAnimInfo)
    end
  end
end

function SocialHallPuzzleCtrl:RegisterEvents()
  local eventMgr = GetInst("eventMgr")
  eventMgr:register(GameEnum.eEvent.ePageClose, self.OnPageClose, self)
end

function SocialHallPuzzleCtrl:UnRegisterEvents()
  local eventMgr = GetInst("eventMgr")
  eventMgr:unRegister(GameEnum.eEvent.ePageClose, self.OnPageClose, self)
end

function SocialHallPuzzleCtrl:OnShow()
  self:RegisterEvents()
  self.view:SetRewardNum()
  self.view:SetTipeShow(false)
  self.view:OnShow()
  self:SavePuzzleComplete()
  standReportEvent("93", "MIAN_PAGE", "-", "view", {act_id = 52})
end

function SocialHallPuzzleCtrl:OnClickTipBtn()
  self.view:SetTipeShow(true)
end

function SocialHallPuzzleCtrl:OnClickTipBg()
  self.view:SetTipeShow(false)
end

function SocialHallPuzzleCtrl:onRemove()
  self.view:OnRemove()
end

function SocialHallPuzzleCtrl:RewardItemRender(comp, idx, obj)
  idx = idx + 1
  local item = tolua.cast(obj, "miniui.GComponent")
  local data = self.define.rewardInfo[idx]
  self.view:RewardItemRender(item, data)
end

function SocialHallPuzzleCtrl:TaskItemRender(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GComponent")
  local itemIndex = idx + 1
  self.view:TaskItemRender(item, itemIndex)
end

function SocialHallPuzzleCtrl:PuzzleItemRender(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GComponent")
  local itemIndex = idx + 1
  self.view:PuzzleItemRender(item, itemIndex)
end

function SocialHallPuzzleCtrl:FragmentRewardItemRender(comp, idx, obj)
  print("SocialHallPuzzleCtrl:FragmentRewardItemRender invoke", idx)
  local item = tolua.cast(obj, "miniui.GComponent")
  local itemIndex = idx + 1
  item:setCustomData(itemIndex)
  self.view:FragmentRewardItemRender(item, itemIndex)
end

function SocialHallPuzzleCtrl:FragmentRewardClick(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local itemIndex = item:getCustomData()
  local taskCfg = self:GetFragmentTask()[itemIndex]
  local taskStatus = TaskApi:GetTasksStatus(taskCfg.task_id, SocialHallActivityManager.taskStatus)
  if taskStatus.task_status == TaskStatueTreasureEnum.TaskCompleted then
    taskService:CreateTaskSendMsg(TaskType.socialevent)
    taskService:SetReceiveGift(taskCfg.task_id)
    taskService:SendTaskMsg()
  else
    print("task not complete")
  end
end

function SocialHallPuzzleCtrl:SetFragmentNumTip()
  print("GetFragmentNum invoke")
  local typeNum = SocialHallActivityManager:GetFragmentTypeNum()
  local repeatNum = 0
  for itemId, num in pairs(SocialHallActivityManager.fragmentInfo) do
    if 1 < num then
      repeatNum = repeatNum + num - 1
    end
  end
  local allNum = #SocialHallPuzzleLoader:GetData()
  self.view:SetFragmentTip(typeNum, repeatNum, allNum)
end

function SocialHallPuzzleCtrl:GetPuzzleCfg(idx)
  local csvCfg = SocialHallPuzzleLoader:GetData()
  for _, cfg in ipairs(csvCfg) do
    if tonumber(cfg.Position) == idx then
      return cfg
    end
  end
end

function SocialHallPuzzleCtrl:GetFragmentNum(fragmentId)
  local fragmentInfo = SocialHallActivityManager.fragmentInfo
  return fragmentInfo[tonumber(fragmentId)] or 0
end

function SocialHallPuzzleCtrl:GetOldFragmentNum(fragmentId)
  local fragmentInfo = SocialHallActivityManager.oldFragmentInfo
  if not fragmentInfo then
    return 0
  end
  return fragmentInfo[tonumber(fragmentId)] or 0
end

function SocialHallPuzzleCtrl:CloseClick(obj, context)
  MiniLog("invoke hide reward view")
  SocialHallActivityManager:HidePuzzel()
end

function SocialHallPuzzleCtrl:ReceiveAll()
  local reqTable = {}
  local taskCfgs = self:GetShowTaskInfo()
  for _, cfg in ipairs(taskCfgs) do
    local taskStatus = TaskApi:GetTasksStatus(cfg.task_id, SocialHallActivityManager.taskStatus)
    if taskStatus.task_status == TaskStatueTreasureEnum.TaskCompleted then
      table.insert(reqTable, cfg.task_id)
    end
  end
  if #reqTable == 0 then
    return
  end
  taskService:CreateTaskSendMsg(TaskType.socialevent)
  taskService:SetReceiveGiftListV2(reqTable)
  taskService:SendTaskMsg()
end

function SocialHallPuzzleCtrl:PlayAnim()
  if not getkv("socialHallAnimaComplete") then
    self.view.widgets.trans:play()
  end
  setkv("socialHallAnimaComplete", true)
end

function SocialHallPuzzleCtrl:CheckPuzzleComplete()
  MiniLog("CheckPuzzleComplete invoke")
  local needFragmentTable = {}
  local csvCfg = SocialHallPuzzleLoader:GetData()
  for _, cfg in ipairs(csvCfg) do
    needFragmentTable[tonumber(cfg.ID)] = self:GetFragmentNum(cfg.ID)
  end
  local rewardInfo = rewardTipInfo
  for _, value in ipairs(rewardInfo) do
    local key = tonumber(value.id)
    if needFragmentTable[key] then
      needFragmentTable[key] = needFragmentTable[key] + 1
    end
  end
  for _, value in pairs(needFragmentTable) do
    if value <= 0 then
      return
    end
  end
  self:PlayAnim()
end

function SocialHallPuzzleCtrl:SavePuzzleComplete()
  if not SocialHallActivityManager.fragmentInfo then
    return
  end
  local needFragmentTable = {}
  local csvCfg = SocialHallPuzzleLoader:GetData()
  for _, cfg in ipairs(csvCfg) do
    needFragmentTable[tonumber(cfg.ID)] = self:GetFragmentNum(cfg.ID)
  end
  for _, value in pairs(needFragmentTable) do
    if value <= 0 then
      return
    end
  end
  if not self.hasPlayAnimInfo then
    self.hasPlayAnimInfo = {}
  end
  if self.hasPlayAnimInfo[AccountManager:getUin()] then
    return
  end
  self.hasPlayAnimInfo[AccountManager:getUin()] = true
end

function SocialHallPuzzleCtrl:GetFragmentTask()
  if self.fragmentTask and self.fragmentTaskUin == AccountManager:getUin() then
    return self.fragmentTask
  end
  local taskCfg = SocialHallActivityManager.taskCfg
  local taskTable = {}
  local retTable = {}
  local maxNum = 0
  for _, cfg in pairs(taskCfg) do
    for taskType, taskInfo in pairs(cfg.conditions) do
      if tonumber(taskType) == UserTaskReportType.SocialHallTask_GetFragment then
        local needFragmentNum = tonumber(taskInfo["-1"].condition_value)
        taskTable[needFragmentNum] = cfg
        maxNum = math.max(maxNum, needFragmentNum)
        break
      end
    end
  end
  for i = 1, maxNum do
    if taskTable[i] then
      table.insert(retTable, taskTable[i])
    end
  end
  self.fragmentTask = retTable
  self.fragmentTaskUin = AccountManager:getUin()
  return retTable
end

function SocialHallPuzzleCtrl:GetCompleteFragmentTask()
  local fragmentTasks = self:GetFragmentTask()
  local completeTasks = {}
  for _, task in ipairs(fragmentTasks) do
    local taskStatus = TaskApi:GetTasksStatus(task.task_id, SocialHallActivityManager.taskStatus)
    if taskStatus.task_status == TaskStatueTreasureEnum.TaskRewardReceived or taskStatus.task_status == TaskStatueTreasureEnum.TaskCompleted then
      table.insert(completeTasks, task)
    end
  end
  return completeTasks
end

function SocialHallPuzzleCtrl:GetNextFragmentTaskNeedNum()
  local fragmentTasks = self:GetFragmentTask()
  local needCompleteTask, completeTask
  for _, task in ipairs(fragmentTasks) do
    local taskStatus = TaskApi:GetTasksStatus(task.task_id, SocialHallActivityManager.taskStatus)
    if tonumber(taskStatus.task_status) == tonumber(TaskStatueTreasureEnum.TaskRewardReceived) or tonumber(taskStatus.task_status) == tonumber(TaskStatueTreasureEnum.TaskCompleted) then
      completeTask = task
    else
      needCompleteTask = task
      break
    end
  end
  local needNum = 0
  if needCompleteTask then
    needNum = TaskApi:GetTaskConditionLimit(needCompleteTask)
  end
  local completeNum = 0
  if completeTask then
    completeNum = TaskApi:GetTaskConditionLimit(completeTask)
  end
  local typeNum = SocialHallActivityManager:GetFragmentTypeNum()
  return needNum - completeNum, typeNum - completeNum
end

function SocialHallPuzzleCtrl:GetFragmentProcess()
  local allTaskNum = #self:GetFragmentTask()
  local allFragmentNum = #SocialHallPuzzleLoader:GetData()
  local completeNum = #self:GetCompleteFragmentTask()
  local eachTaskProcess = allFragmentNum / allTaskNum
  local comPleteTaskProcess = eachTaskProcess * completeNum
  local taskNeedNum, haskCopleteNum = self:GetNextFragmentTaskNeedNum()
  return comPleteTaskProcess + eachTaskProcess / taskNeedNum * haskCopleteNum
end

function SocialHallPuzzleCtrl:ReceiveBigReward()
  local fragmentTask = self:GetFragmentTask()
  local bigRewardTask = fragmentTask[#fragmentTask]
  local taskStatus = TaskApi:GetTasksStatus(bigRewardTask.task_id, SocialHallActivityManager.taskStatus)
  if taskStatus.task_status == TaskStatueTreasureEnum.TaskCompleted then
    taskService:CreateTaskSendMsg(TaskType.socialevent)
    taskService:SetReceiveGift(bigRewardTask.task_id)
    taskService:SendTaskMsg()
  end
  if taskStatus.task_status == TaskStatueTreasureEnum.TaskReceived then
    ShowGameTips(GetS(55625))
  end
end

function SocialHallPuzzleCtrl:Reset()
  self.super.Reset(self)
  self:UnRegisterEvents()
end
