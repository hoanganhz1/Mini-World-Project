local CreatorTasksCtrl = Class("CreatorTasksCtrl", ClassList.UIBaseCtrl)

function CreatorTasksCtrl:Create(param)
  return ClassList.CreatorTasksCtrl.new(param)
end

function CreatorTasksCtrl:Init(param)
  self.super:Init(param)
  self.eventskey = {}
end

function CreatorTasksCtrl:ReportEventCallback(itemId, compId, eventName, standby1, standby2)
  local param = {}
  if standby1 then
    param.standby1 = tostring(standby1)
  end
  if standby2 then
    param.standby2 = tostring(standby2)
  end
  print("--wzlog--CreatorTasksCtrl--compId:", compId)
  print("--wzlog--CreatorTasksCtrl--eventName:", eventName)
  print("--wzlog--CreatorTasksCtrl--param:", param)
  standReportEvent("5", itemId, compId, eventName, param)
end

function CreatorTasksCtrl:Start()
  self.super:Start()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.giftBar:getChild("wkGift1Btn"), UIEventType_Click, function(obj, context)
    self:WkGift1BtnClick()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.giftBar:getChild("wkGift2Btn"), UIEventType_Click, function(obj, context)
    self:WkGift2BtnClick()
  end)
  GetInst("CreationCenterDataMgr"):ReqInterestsData(function()
    self:InitInfoPanel()
  end)
  self:InitHeadInfo()
end

function CreatorTasksCtrl:InitInfoPanel()
  local interestsBtn = self.view.widgets.interestsBtn
  interestsBtn:setVisible(false)
  GetInst("CreatorTasksService"):ReqGetLevelAwardState(function(lvlAdSInfo)
    if lvlAdSInfo then
      interestsBtn:setVisible(true)
      self:GetNewGift()
    end
  end)
  self.view.widgets.creatorList:setNumItems(0)
  threadpool:delay(0.02, function()
    self:RefreshInfoPanel()
  end)
end

function CreatorTasksCtrl:RefreshInfoPanel()
  local creatorInfo = self.model:GetCreatorInfo()
  self.view:InitView(creatorInfo)
  local taskInfoData = self.model:GetTaskInfoData()
  if creatorInfo.isCreator then
    local wkGiftData = self.model:GetWkGiftData()
    self.view:InitCreatorInfo(creatorInfo, wkGiftData)
    self:InitCratorTaskList(taskInfoData)
    self:ReportEventCallback("MINI_CREATIONCENTER_GROWTH_TASK", "-", "view", creatorInfo.curLvl)
  else
    self.view:InitNewInfo(creatorInfo, taskInfoData)
    self:InitNewTaskList(taskInfoData)
    self:ReportEventCallback("MINI_CREATIONCENTER_ROOKIE_TASK", "-", "view")
  end
end

function CreatorTasksCtrl:GetNewGift()
  local creatorInfo = self.model:GetCreatorInfo()
  local itsData = GetInst("CreationCenterDataMgr"):GetInterestsData()
  local lvlAdSInfo = GetInst("CreatorTasksService"):GetLevelAwardState()
  if itsData and itsData[1] and creatorInfo and creatorInfo.curLvl and creatorInfo.curLvl == 1 and lvlAdSInfo.tasks and next(lvlAdSInfo.tasks) ~= nil then
    local lvlData = lvlAdSInfo.tasks[1]
    if lvlData and lvlData.status == 1 then
      local awardBonus = {}
      for _, value in ipairs(itsData[1].levelAwardList) do
        table.insert(awardBonus, {
          itemId = value.id
        })
      end
      GetInst("CreatorTasksService"):ReqGetLevelAward(lvlData.id, 1, function(isSuc)
        if isSuc then
          GetInst("MiniUIManager"):OpenUI("TaskAward", "miniui/miniworld/CreationCenter", "TaskAwardAutoGen", {awardInfo = awardBonus, getType = 2})
        end
      end)
    end
  end
end

function CreatorTasksCtrl:Refresh()
  self.super:Refresh()
end

function CreatorTasksCtrl:Reset()
  self.super:Reset()
end

function CreatorTasksCtrl:InitHeadInfo()
  local uin = AccountManager:getUin() or get_default_uin()
  t_exhibition:GetPlayerProfileByUin(uin, function(ret)
    if ret and ret.ret then
      if ret.ret == 1 then
        return
      end
      t_exhibition.setRetToPoolByUin(ret, uin)
      local profile = ret.profile
      if profile then
        local playerInfo = {}
        if profile.RoleInfo then
          playerInfo.head_frame_id = profile.head_frame_id or 0
          playerInfo.NickName = profile.RoleInfo.NickName or ""
          playerInfo.attention_count = profile.relation.friend_beattention or 0
          GetInst("CreationCenterInterface"):SetMyFrameId(playerInfo.head_frame_id)
          self.view:InitHeadInfo(uin, playerInfo)
        end
      end
    end
  end)
end

function CreatorTasksCtrl:InitNewTaskList(taskInfoData)
  for _, value in ipairs(self.eventskey) do
    GetInst("MiniUIEventDispatcher"):removeEventListener(value[1], value[2])
  end
  self.eventskey = {}
  local itemCnt = self.view.widgets.newList:getNumItems()
  for index = 1, itemCnt do
    local itemObj = self.view.widgets.newList:getChildAt(index - 1)
    itemObj:setVisible(false)
  end
  for index, value in ipairs(taskInfoData) do
    if index > itemCnt then
      return
    end
    local itemObj = self.view.widgets.newList:getChildAt(index - 1)
    itemObj:setVisible(true)
    self.view:InitNewTaskItem(itemObj, value, taskInfoData.isFinish)
    self:AddNewTaskEvt(itemObj, value)
    local tId = itemObj:getController("task_controller"):getSelectedIndex()
    if tId == 0 then
      if value.info.event == 51 then
        self:ReportEventCallback("MINI_CREATIONCENTER_ROOKIE_TASK", "CertificationCreator", "view")
      else
        self:ReportEventCallback("MINI_CREATIONCENTER_ROOKIE_TASK", "TaskToComplete", "view")
      end
    elseif tId == 3 then
      self:ReportEventCallback("MINI_CREATIONCENTER_ROOKIE_TASK", "RookieReward", "view")
    end
  end
end

function CreatorTasksCtrl:AddNewTaskEvt(itemObj, data)
  local obj1 = itemObj:getChild("btn_dotask")
  local key1 = GetInst("MiniUIEventDispatcher"):addEventListener(obj1, UIEventType_Click, function(obj, context)
    if data.info.event == 51 then
      OpenDeveloperLink(1)
      self:ReportEventCallback("MINI_CREATIONCENTER_ROOKIE_TASK", "CertificationCreator", "click")
    else
      local jpId = data.data.jumpId
      if jpId and g_jump_ui_switch[jpId] then
        g_jump_ui_switch[jpId]()
      end
      self:ReturnBtnClick()
      self:ReportEventCallback("MINI_CREATIONCENTER_ROOKIE_TASK", "TaskToComplete", "click")
    end
  end)
  table.insert(self.eventskey, {obj1, key1})
  local obj2 = itemObj:getChild("btn_getaward")
  local key2 = GetInst("MiniUIEventDispatcher"):addEventListener(obj2, UIEventType_Click, function(obj, context)
    local isOpenUI = data.data.bonus and next(data.data.bonus) ~= nil
    GetInst("CreationCenterInterface"):OpenTaskAward(data.data, true, isOpenUI, function()
      if not isOpenUI then
        ShowGameTips(GetS(758))
      end
    end)
    self:ReportEventCallback("MINI_CREATIONCENTER_ROOKIE_TASK", "RookieReward", "click")
  end)
  table.insert(self.eventskey, {obj2, key2})
  local obj3 = itemObj:getChild("btn_lock")
  local key3 = GetInst("MiniUIEventDispatcher"):addEventListener(obj3, UIEventType_Click, function(obj, context)
    ShowGameTips(GetS(6660245))
  end)
  table.insert(self.eventskey, {obj3, key3})
end

function CreatorTasksCtrl:InitCratorTaskList(taskInfoData)
  for _, value in ipairs(self.eventskey) do
    GetInst("MiniUIEventDispatcher"):removeEventListener(value[1], value[2])
  end
  self.eventskey = {}
  self.view.widgets.creatorList:setNumItems(#taskInfoData)
end

function CreatorTasksCtrl:CreatorListItemRenderer(comp, idx, obj)
  local itemObj = tolua.cast(obj, "miniui.GComponent")
  local index = idx + 1
  local data = self.model:GetTaskInfoDataByIdx(index)
  self.view:InitCreatorTaskItem(itemObj, data)
  self:AddCreatorTaskEvt(itemObj, data)
  local tId = itemObj:getController("task_controller"):getSelectedIndex()
  local creatorInfo = self.model:GetCreatorInfo()
  if tId == 0 then
    self:ReportEventCallback("MINI_CREATIONCENTER_GROWTH_TASK", "TaskToComplete", "view", creatorInfo.curLvl, data.data.id)
  elseif tId == 1 then
    self:ReportEventCallback("MINI_CREATIONCENTER_GROWTH_TASK", "TaskUnfinished", "view", creatorInfo.curLvl, data.data.id)
  elseif tId == 2 then
  elseif tId == 3 then
    self:ReportEventCallback("MINI_CREATIONCENTER_GROWTH_TASK", "TaskToReceive", "view", creatorInfo.curLvl, data.data.id)
  end
end

function CreatorTasksCtrl:AddCreatorTaskEvt(itemObj, data)
  local obj1 = itemObj:getChild("btn_dotask")
  local key1 = GetInst("MiniUIEventDispatcher"):addEventListener(obj1, UIEventType_Click, function(obj, context)
    local jpId = data.data.jumpId
    if jpId and g_jump_ui_switch[jpId] then
      g_jump_ui_switch[jpId]()
    end
    self:ReturnBtnClick()
    local creatorInfo = self.model:GetCreatorInfo()
    self:ReportEventCallback("MINI_CREATIONCENTER_GROWTH_TASK", "TaskToComplete", "click", creatorInfo.curLvl, data.data.id)
  end)
  table.insert(self.eventskey, {obj1, key1})
  local obj2 = itemObj:getChild("btn_getaward")
  local key2 = GetInst("MiniUIEventDispatcher"):addEventListener(obj2, UIEventType_Click, function(obj, context)
    local isOpenUI = data.data.bonus and next(data.data.bonus) ~= nil
    if data.info.status == 1 then
      GetInst("CreationCenterInterface"):OpenTaskAward(data.data, true, isOpenUI, function()
        if not isOpenUI then
          ShowGameTips(GetS(758))
        end
      end)
      local creatorInfo = self.model:GetCreatorInfo()
      self:ReportEventCallback("MINI_CREATIONCENTER_GROWTH_TASK", "TaskToReceive", "click", creatorInfo.curLvl, data.data.id)
    end
  end)
  table.insert(self.eventskey, {obj2, key2})
end

function CreatorTasksCtrl:NewGiftBtnClick()
  local btnCtrl = self.view.widgets.newGiftBtn:getController("btn_controller")
  local btnStatus = btnCtrl:getSelectedIndex()
  local taskInfoData = self.model:GetTaskInfoData()
  local isGetAward = btnStatus == 1
  GetInst("CreationCenterInterface"):OpenTaskAward(taskInfoData.newAwardInfo, isGetAward, true)
end

function CreatorTasksCtrl:WkGift1BtnClick()
  local btn = self.view.widgets.giftBar:getChild("wkGift1Btn")
  local btnCtrl = btn:getController("btn_controller")
  local btnStatus = btnCtrl:getSelectedIndex()
  if btnStatus == 1 then
    local wkGiftData = self.model:GetWkGiftData()
    GetInst("CreationCenterInterface"):OpenTaskAward(wkGiftData[1].data, true, true, nil, 1)
    local creatorInfo = self.model:GetCreatorInfo()
    self:ReportEventCallback("MINI_CREATIONCENTER_GROWTH_TASK", "PrimaryActiveReward", "click", creatorInfo.curLvl)
  end
end

function CreatorTasksCtrl:WkGift2BtnClick()
  local btn = self.view.widgets.giftBar:getChild("wkGift2Btn")
  local btnCtrl = btn:getController("btn_controller")
  local btnStatus = btnCtrl:getSelectedIndex()
  if btnStatus == 1 then
    local wkGiftData = self.model:GetWkGiftData()
    GetInst("CreationCenterInterface"):OpenTaskAward(wkGiftData[2].data, true, true, nil, 2)
    local creatorInfo = self.model:GetCreatorInfo()
    self:ReportEventCallback("MINI_CREATIONCENTER_GROWTH_TASK", "HighActiveReward", "click", creatorInfo.curLvl)
  end
end

function CreatorTasksCtrl:ReturnBtnClick()
  GetInst("MiniUIManager"):CloseUI("CreatorTasksAutoGen")
end

function CreatorTasksCtrl:DescBtnClick()
  local creatorInfo = self.model:GetCreatorInfo()
  GetInst("MiniUIManager"):OpenUI("TaskHelp", "miniui/miniworld/CreationCenter", "TaskHelpAutoGen", {info = creatorInfo, modeType = 1})
end

function CreatorTasksCtrl:InterestsBtnClick()
  GetInst("MiniUIManager"):OpenUI("CreatorInterests", "miniui/miniworld/CreationCenter", "CreatorInterestsAutoGen")
  local creatorInfo = self.model:GetCreatorInfo()
  if creatorInfo.isCreator then
    self:ReportEventCallback("MINI_CREATIONCENTER_GROWTH_TASK", "LevelPermissions", "click", creatorInfo.curLvl)
  else
    self:ReportEventCallback("MINI_CREATIONCENTER_ROOKIE_TASK", "LevelPermissions", "click")
  end
end
