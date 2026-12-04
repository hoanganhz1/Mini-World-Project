local activityTreasureMgr = Class("activityTreasureMgr")
activityTreasureMgr.act_id = 13
local instance
local defaultUseLobbyTreasure = false

function activityTreasureMgr:RegisterEvent()
  local eventMgr = GetInst("eventMgr")
  self:RegisterBaokuEvent(EnumGameEvent.TaskService_GetTaskCfg, self.OnGetTaskCfgByEvent, self)
  self:RegisterBaokuEvent(EnumGameEvent.TaskService_GetTaskStatus, self.OnGetTaskStatueByEvent, self)
  self:RegisterBaokuEvent(EnumGameEvent.TaskService_GetGiftState, self.OnGetTaskGift)
  convertService:SetRegisterInfo(NoticeExchangeType.baoKu, self)
  convertService:RegisterEvent(EnumGameEvent.TreasureActivity_GetRecord, self.OnGetConvertRecord)
end

function activityTreasureMgr:RegisterBaokuEvent(eventName, callback)
  local eventMgr = GetInst("eventMgr")
  eventMgr:register(eventName .. "_" .. TaskType.baoku, callback, self)
end

function activityTreasureMgr:MiniLobbyTreasureActivityBtn_OnClick()
  MiniLog("MiniLobby treasure activity click")
  local miniUIManager = GetInst("MiniUIManager")
  local treasureActivityConf = {}
  HideMiniLobby()
  miniUIManager:OpenUI("main_view", "miniui/miniworld/common_mini_treasure", "activityTreasureMainAutoGen", treasureActivityConf)
  standReportEvent("9999", "MINI_HOMEPAGE_TELESCOPICLIST_1", "MiniTreasure", "click", {
    standby1 = treasureActivityConf.id
  })
end

function activityTreasureMgr:JumpToTreasure()
  local noticeModeData = ClassList.NoticeModeByExchange:GetInst()
  if noticeModeData.data and not self.noticeModeExchangeInfo then
    self:setNoticeModeExchangeInfo(noticeModeData.data)
  end
  self:MiniLobbyTreasureActivityBtn_OnClick()
end

function activityTreasureMgr:CloseTreasureView()
  local miniUIManager = GetInst("MiniUIManager")
  miniUIManager:HideUI("activityTreasureMainAutoGen")
  ShowMiniLobby()
  GetInst("eventMgr"):dispatch(GameEnum.eEvent.ePageClose, {
    pageName = "activityTreasure"
  })
end

function activityTreasureMgr:OpenRemindView()
  local miniUIManager = GetInst("MiniUIManager")
  miniUIManager:OpenUI("main_remind", "miniui/miniworld/common_mini_treasure", "activityTreasureRemindAutoGen", {})
end

function activityTreasureMgr:CloseRemindView()
  local miniUIManager = GetInst("MiniUIManager")
  miniUIManager:CloseUI("activityTreasureRemindAutoGen")
end

function activityTreasureMgr:OnEnterLobby()
end

function activityTreasureMgr:TestCode()
  print("invoke activityTreasureMainView test code")
  local taskTriggerMgr = GetInst("UserTaskTriggerManager")
  local taskContent = {}
  
  function taskContent.callback(...)
    self:TestCallback(...)
  end
  
  taskContent.regStr = self.className
  taskContent.taskId = ""
  for i, v in pairs(UserTaskReportType) do
    print("invoke reg task", i)
    taskTriggerMgr:RegUserTask(v, nil, taskContent)
  end
end

function activityTreasureMgr:TestCallback(taskInfo, taskValue)
  print("activityTreasureMgr:TestCallback task has been trigger info", taskInfo)
  print("activityTreasureMgr:TestCallback task has been trigger value", taskValue)
end

function activityTreasureMgr:SetUseMiniLobbyTreasure(isUse, actId)
  defaultUseLobbyTreasure = isUse
  if defaultUseLobbyTreasure then
    self.act_id = actId
    self.service:CreateTaskSendMsg()
    self.service:SetGetTaskCfg()
    self.service:SendTaskMsg()
  end
end

function activityTreasureMgr:GetUseMiniLobbyTreasure()
  local marketActivityType = IModuleConf:getString(GameEnumMarketActivityVersion.version1, "MarketActivity.Version")
  local useLobbyTreasure = defaultUseLobbyTreasure
  useLobbyTreasure = useLobbyTreasure and marketActivityType == GameEnumMarketActivityVersion.version2
  print("get use minilobby treasure is", useLobbyTreasure)
  return useLobbyTreasure
end

function activityTreasureMgr:OnGetConvertRecord(eventName, msg)
  self.convertRecodeMsg = deep_copy_table(msg)
  local miniUIManager = GetInst("MiniUIManager")
  if miniUIManager:IsShown("activityTreasureMainAutoGen") then
    local ctrl = miniUIManager:GetCtrl("activityTreasureMain")
    ctrl:OnGetRecord()
  end
end

function activityTreasureMgr:OnGetConvertCount(msg)
  self.convertCountMsg = msg
end

function activityTreasureMgr:OnGetTaskCfgByEvent(eventName, msg)
  self.taskCfgData = msg
end

function activityTreasureMgr:OnGetTaskStatueByEvent(eventName, msg)
  self:OnGetTaskStatue(msg)
  local miniUIManager = GetInst("MiniUIManager")
  if miniUIManager:IsShown("activityTreasureMainAutoGen") then
    local ctrl = miniUIManager:GetCtrl("activityTreasureMain")
    ctrl:OnGetTaskStatus(eventName, msg)
  end
end

function activityTreasureMgr:OnGetTaskStatue(msg)
  self.taskStatusData = msg
  local tempCfg = TaskApi:SortTask(self.taskCfgData.data, self.taskStatusData)
  self.taskCfgData = {}
  self.taskCfgData.data = tempCfg
  local getMsgType = TaskType.baoku
  local redDataType = NewRedDotConst.E_DataType.BaoKu
  NewRedDotMgr:CancelRedDot(redDataType)
  local groupDict = {}
  for i, v in ipairs(msg.data) do
    local taskCfg = TaskApi:getTaskCfgById(v.task_id, getMsgType)
    if taskCfg.task_group_s2c then
      groupDict[taskCfg.task_group_s2c.task_group_id] = {
        groupId = taskCfg.task_group_s2c.task_group_id,
        orderIdx = taskCfg.task_group_s2c.order_by,
        groupName = taskCfg.task_group_s2c.lang_config
      }
    end
    if v.task_status == TaskStatueTreasureEnum.TaskCompleted then
      NewRedDotMgr:UpdateRedDotItem(redDataType, v.task_id)
    else
      NewRedDotMgr:CancelRedDotItem(redDataType, v.task_id)
    end
  end
  NewRedDotMgr:RefreshRedDot(redDataType)
end

function activityTreasureMgr:OnGetTriggerTask(eventName, msg)
  self.service:RefreshTaskStatus()
end

function activityTreasureMgr:OnGetTaskGift(eventName, msg)
  print("treasure on get task gift ", msg)
  self.taskGiftData = msg
  local miniUIManager = GetInst("MiniUIManager")
  if miniUIManager:IsShown("activityTreasureMainAutoGen") then
    local ctrl = miniUIManager:GetCtrl("activityTreasureMain")
    ctrl:OnGetGifts(eventName, msg)
  end
end

function activityTreasureMgr:GetTaskStatueById(taskId)
  for i, v in ipairs(self.taskStatusData.data) do
    if v.task_id == taskId then
      return v
    end
  end
end

function activityTreasureMgr:getTaskCfgById(taskId)
  for i, v in ipairs(self.taskCfgData.data) do
    if v.task_id == taskId then
      return v
    end
  end
end

local saveImgKey = "TreasureBGImage"

function activityTreasureMgr:saveExchangeCanViewCfg(info)
  local retTable = {}
  for i, v in ipairs(info) do
    if v.basicCondition.redeemType == NoticeExchangeType.baoKu then
      table.insert(retTable, v)
    end
  end
  table.sort(retTable, function(a, b)
    return a.displayOrder < b.displayOrder
  end)
  self.noticeModeExchangeInfo = retTable
  if retTable[1] then
    local convertItemInfo1 = retTable[1]
    self.noticeExchangeBasicInfo = convertItemInfo1.basicCondition
    local costId = convertItemInfo1.consumes and convertItemInfo1.consumes[1].id
    costId = costId or nil
    self.costId = costId
  end
end

function activityTreasureMgr:setNoticeModeExchangeInfo(info)
  print("get exchange Info", info)
  self:saveExchangeCanViewCfg(info)
  self.service:CreateTaskSendMsg()
  self.service:SetGetGiftInfo()
  self.service:SendTaskMsg()
  self.service:CreateConvertSendMsg()
  self.service:SetRecordReq()
  self.service:SetConvertCount()
  self.service:SendTreasureMsg()
  if not info.languageImage or info.languageImage == "" then
    self:OnDownLoadBgImgSuccess(nil, "")
  else
    local cache_file_path = "data/http/thumbs/treasureActivityBg.png"
    
    local function downLoadImg()
      print("start download img", info.languageImage)
      ns_http.func.downloadPng(info.languageImage, cache_file_path, nil, nil, function()
        self:OnDownLoadBgImgSuccess(info.languageImage, cache_file_path)
      end)
    end
    
    if getkv(saveImgKey) == info.languageImage and gFunc_isStdioFileExist(cache_file_path) then
      self:OnDownLoadBgImgSuccess(nil, cache_file_path)
    else
      if gFunc_isStdioFileExist(cache_file_path) then
        gFunc_deleteStdioFile(cache_file_path)
      end
      downLoadImg()
    end
  end
end

function activityTreasureMgr:OnDownLoadBgImgSuccess(fileName, filePath)
  print("invoke down load bg success")
  if gFunc_isStdioFileExist(filePath) then
    print("start set image", filePath)
    self.BgImgPath = filePath
    local eventMgr = GetInst("eventMgr")
    eventMgr:dispatch(EnumGameEvent.TreasureActivity_BGDownLoadSuccess)
    setkv(saveImgKey, fileName)
  end
end

function activityTreasureMgr:CheckActId(actId)
  if not actId then
    return false
  end
  if not actId then
    return false
  end
  return tonumber(actId) == tonumber(self.act_id)
end

if not _G.activityTreasureMgr then
  _G.activityTreasureMgr = activityTreasureMgr.new()
  _G.activityTreasureMgr.service = ClassList.activityTreasureService:GetInst(self)
  _G.activityTreasureMgr:RegisterEvent()
end
