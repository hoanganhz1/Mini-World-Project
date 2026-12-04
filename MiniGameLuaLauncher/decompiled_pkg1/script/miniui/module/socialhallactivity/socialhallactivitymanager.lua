local SocialHallActivityManager = Class("SocialHallActivityManager")
local fromActivityJoinSocialHall = false

function SocialHallActivityManager:ShowPuzzel(param)
  MiniLog("SocialHallActivityManager:ShowPuzzel invoke")
  local miniUIManager = GetInst("MiniUIManager")
  miniUIManager:OpenUI("main", "miniui/miniworld/socialHallActivity", "SocialHallPuzzleAutoGen")
end

function SocialHallActivityManager:HidePuzzel()
  local miniUIManager = GetInst("MiniUIManager")
  miniUIManager:HideUI("SocialHallPuzzleAutoGen")
  GetInst("eventMgr"):dispatch(GameEnum.eEvent.ePageClose, {
    pageName = "SocialHallPuzzel"
  })
end

function SocialHallActivityManager:ShowRewardView(rewardInfo)
  local param = rewardInfo
  local miniUIManager = GetInst("MiniUIManager")
  miniUIManager:OpenUI("Comp_reward", "miniui/miniworld/socialHallActivity", "SocialHallRewardAutoGen", param)
end

function SocialHallActivityManager:HideRewardView()
  local miniUIManager = GetInst("MiniUIManager")
  miniUIManager:HideUI("SocialHallRewardAutoGen")
end

function SocialHallActivityManager:PullMsg()
  taskService:CreateTaskSendMsg(TaskType.socialevent)
  taskService:SetGetTaskCfg()
  taskService:SendTaskMsg()
end

function SocialHallActivityManager:RegisterEvent()
  local eventMgr = GetInst("eventMgr")
  self:RegisterMarketActivityEvent(EnumGameEvent.TaskService_GetTaskCfg, self.OnGetTaskCfgByEvent, self)
  self:RegisterMarketActivityEvent(EnumGameEvent.TaskService_GetTaskStatus, self.OnGetTaskStatus, self)
  self:RegisterMarketActivityEvent(EnumGameEvent.TaskService_GetReceiveGifts, self.OnGetReceiveGift, self)
  self:RegisterMarketActivityEvent(EnumGameEvent.TaskService_GetGiftState, self.OnGetGiftNum, self)
  eventMgr:register(EnumGameEvent.MiniLobby_OnShowImmediately, self.OnEnterLobby, self)
end

function SocialHallActivityManager:OnGetGiftNum(eventName, param)
  self.fragmentInfo = {}
  if param.data then
    for itemId, info in pairs(param.data) do
      local num = 0
      for _, v in pairs(info) do
        num = num + v.num
      end
      self.fragmentInfo[tonumber(itemId)] = num
    end
  end
  print("SocialHallActivityManager gift info is", self.fragmentInfo)
  local miniUIManager = GetInst("MiniUIManager")
  if miniUIManager:IsShown("SocialHallPuzzleAutoGen") then
    miniUIManager:GetCtrl("SocialHallPuzzle"):RefreshPuzzleInfo()
  end
  local taskMgr = ClassList.UserTaskTriggerManager:GetInst()
  taskMgr:TriggerUserTask(UserTaskReportType.SocialHallTask_GetFragment, nil, self:GetFragmentTypeNum())
end

function SocialHallActivityManager:RegisterMarketActivityEvent(eventName, callback)
  local eventMgr = GetInst("eventMgr")
  eventMgr:register(eventName .. "_" .. TaskType.socialevent, callback, self)
end

function SocialHallActivityManager:OnGetTaskCfgByEvent(event, param)
  local cfg = param.data
  self.taskCfg = {}
  self.uin = AccountManager:getUin()
  table.sort(cfg, function(key1, key2)
    return key1.task_id > key2.task_id
  end)
  self.taskCfg = cfg
end

function SocialHallActivityManager:OnGetTaskStatus(event, param)
  self.taskStatus = deep_copy_table(param)
  local miniUIManager = GetInst("MiniUIManager")
  if miniUIManager:IsShown("SocialHallPuzzleAutoGen") then
    miniUIManager:GetCtrl("SocialHallPuzzle"):RefreshTaskInfo()
    miniUIManager:GetCtrl("SocialHallPuzzle"):RefreshPuzzleInfo()
  end
  if not self.fragmentInfo then
    self:PullPuzzleNum()
  end
end

function SocialHallActivityManager:PullPuzzleNum()
  local fragmentIds = {}
  local csvCfg = SocialHallPuzzleLoader:GetData()
  for _, cfg in pairs(csvCfg) do
    table.insert(fragmentIds, tonumber(cfg.ID))
  end
  taskService:CreateTaskSendMsg(TaskType.socialevent)
  taskService:SetGetGiftInfoByIds(fragmentIds)
  taskService:SendTaskMsg()
end

function SocialHallActivityManager:OnGetReceiveGift(event, param)
  local fragmentIds = {}
  local csvCfg = SocialHallPuzzleLoader:GetData()
  for _, cfg in pairs(csvCfg) do
    table.insert(fragmentIds, tonumber(cfg.ID))
  end
  self:SaveOldFragmentInfo()
  self:ResetInfoByReceiveGift()
  self:SetFragmentInfo(param.data)
  self:ShowRewardView(param.data)
end

function SocialHallActivityManager:IsFragment(itemID)
  local is = 100055 <= itemID and itemID <= 100070
  return is
end

function SocialHallActivityManager:MergeGetItem(rewardInfo)
  local itemTable = {}
  for _, value in ipairs(rewardInfo) do
    local itemId = 100071
    if not self:IsFragment(value.id) then
      itemId = value.id
    end
    if not itemTable[itemId] then
      itemTable[itemId] = value
    else
      itemTable[itemId].num = value.num + itemTable[itemId].num
    end
  end
  local retTable = {}
  for key, value in pairs(itemTable) do
    table.insert(retTable, value)
  end
  return retTable
end

function SocialHallActivityManager:SaveOldFragmentInfo()
  self.oldFragmentInfo = {}
  for index, value in pairs(self.fragmentInfo) do
    self.oldFragmentInfo[index] = value
  end
end

function SocialHallActivityManager:SetFragmentInfo(receiveGifts)
  local csvCfg = SocialHallPuzzleLoader:GetData()
  for _, cfg in pairs(csvCfg) do
    local cfgId = tonumber(cfg.ID)
    if not self.fragmentInfo[cfgId] then
      self.fragmentInfo[cfgId] = 0
    end
  end
  for _, v in pairs(receiveGifts) do
    if self.fragmentInfo[tonumber(v.id)] then
      self.fragmentInfo[tonumber(v.id)] = self.fragmentInfo[tonumber(v.id)] + v.num
    end
  end
  local miniUIManager = GetInst("MiniUIManager")
  if miniUIManager:IsShown("SocialHallPuzzleAutoGen") then
    miniUIManager:GetCtrl("SocialHallPuzzle"):RefreshPuzzleInfo()
  end
  local taskMgr = ClassList.UserTaskTriggerManager:GetInst()
  taskMgr:TriggerUserTask(UserTaskReportType.SocialHallTask_GetFragment, nil, self:GetFragmentTypeNum())
end

function SocialHallActivityManager:ResetInfoByReceiveGift()
  self.taskStatus = nil
end

function SocialHallActivityManager:OnEnterLobby(event, param)
  if getglobal("LoadingFrame"):IsShown() then
    return
  end
  if getglobal("PlayMainFrame"):IsShown() then
    return
  end
  if fromActivityJoinSocialHall and not ClientCurGame:isInGame() then
    fromActivityJoinSocialHall = false
    self:ShowPuzzel()
  end
end

function SocialHallActivityManager:GetFragmentTypeNum()
  local fragmentTypeNum = 0
  for fragmentId, fragmentNum in pairs(self.fragmentInfo) do
    if 0 < fragmentNum then
      fragmentTypeNum = fragmentTypeNum + 1
    end
  end
  return fragmentTypeNum
end

function SocialHallActivityManager:PreLoadImg()
  local csvCfg = SocialHallPuzzleLoader:GetData()
  for _, cfg in ipairs(csvCfg) do
    self:DownloadImg(cfg.ImgUrl, cfg.ImgMd5)
    self:DownloadImg(cfg.GreyImgUrl, cfg.GreyMd5)
  end
end

function SocialHallActivityManager:DownloadImg(url, md5)
  local url_list = {url}
  local cache_file_path = mapservice.downloadThumbnailRoot .. ns_advert.func.trimUrlFile(url)
  LoadDownloadThumbnail(url_list, cache_file_path, nil, md5)
end

function SocialHallActivityManager:OnEnterSocialHall()
  local miniUIManager = GetInst("MiniUIManager")
  if miniUIManager:IsShown("SocialHallPuzzleAutoGen") then
    self:HidePuzzel()
    fromActivityJoinSocialHall = true
  end
end

if not _G.SocialHallActivityManager then
  _G.SocialHallActivityManager = SocialHallActivityManager.new()
  _G.SocialHallActivityManager:RegisterEvent()
end
