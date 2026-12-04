local TaskSelectCtrl = Class("TaskSelectCtrl", ClassList.MiniUICommonNodeClass)
F12_RELOAD("TaskSelectCtrl")

function TaskSelectCtrl:init(param)
  print("TaskSelectCtrl:init", param)
  self.m_Param = param
  self.model:init(param)
  self.view:init(self.model.m_SelectTaskDef)
  local size = #self:getObjectiveListByGroup(self.model.m_SelectObjectiveDef.Group)
  self.view.list_objective:setNumItems(size)
  local sindex = param.objectiveIndex or 1
  self.view.list_objective:scrollToView(sindex - 1)
  self.m_SelectObjectiveIdx = sindex
end

function TaskSelectCtrl:onLoad()
  if not self.rootNode then
    return
  end
  self.model = ClassList.TaskSelectModel:new()
  self.view = ClassList.TaskSelectView:new()
  self.view.rootNode = self.rootNode
  self.view.ctrl = self
  self.model.ctrl = self
  self.model:onLoad()
  self.view:onLoad()
  self:registerEventCallbacks()
end

function TaskSelectCtrl:registerEventCallbacks()
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  self.m_EventList = {}
  local pair = {}
  pair.key = MiniUIEventDispatcher:addEventListener(self.view.btn_return, UIEventType_Click, function(obj, context)
    GetInst("MiniUIManager"):HideUI("TaskSelectCtrl")
    GetInst("MiniUIManager"):ShowUI("TaskMainCtrl")
  end)
  pair.obj = self.view.btn_return
  table.insert(self.m_EventList, pair)
  pair.key = MiniUIEventDispatcher:addEventListener(self.view.btn_reward, UIEventType_Click, function(obj, context)
    self:btnRewardOnClick()
  end)
  pair.obj = self.view.btn_reward
  table.insert(self.m_EventList, pair)
  pair.key = MiniUIEventDispatcher:addEventListener(self.view.btn_reward_all, UIEventType_Click, function(obj, context)
    self:btnRewardAllOnClick()
  end)
  pair.obj = self.view.btn_reward_all
  table.insert(self.m_EventList, pair)
  pair.key = MiniUIEventDispatcher:addEventListener(self.view.loader_scale, UIEventType_Click, function(obj, context)
    self:loaderScaleOnClick()
  end)
  pair.obj = self.view.loader_scale
  table.insert(self.m_EventList, pair)
  pair.key = MiniUIEventDispatcher:addEventListener(self.view.txt_task_front, UIEventType_ClickLink, function(obj, context)
    self:txtTaskFrontOnClickLink(obj, context)
  end)
  pair.obj = self.view.txt_task_front
  table.insert(self.m_EventList, pair)
  pair.key = MiniUIEventDispatcher:addEventListener(self.view.txt_task_content, UIEventType_ClickLink, function(obj, context)
    self:txtTaskContextOnClickLink(obj, context)
  end)
  pair.obj = self.view.txt_task_content
  table.insert(self.m_EventList, pair)
  pair.key = MiniUIEventDispatcher:addEventListener(self.view.btn_left, UIEventType_Click, function(obj, context)
    self:updateSelectTab(-1)
  end)
  pair.obj = self.view.btn_left
  table.insert(self.m_EventList, pair)
  pair.key = MiniUIEventDispatcher:addEventListener(self.view.btn_right, UIEventType_Click, function(obj, context)
    self:updateSelectTab(1)
  end)
  pair.obj = self.view.btn_right
  table.insert(self.m_EventList, pair)
  pair.key = MiniUIEventDispatcher:addEventListener(self.view.btn_tips, UIEventType_Click, function(obj, context)
    self.view:setTipsImgVisible(true)
  end)
  pair.obj = self.view.btn_tips
  table.insert(self.m_EventList, pair)
  pair.key = MiniUIEventDispatcher:addEventListener(self.view.task_title_txt, UIEventType_Click, function(obj, context)
    self.view:setTipsImgVisible(true)
  end)
  pair.obj = self.view.task_title_txt
  table.insert(self.m_EventList, pair)
  pair.key = MiniUIEventDispatcher:addEventListener(self.view.loader_tips_bg, UIEventType_Click, function(obj, context)
    self.view:setTipsImgVisible(false)
  end)
  pair.obj = self.view.loader_tips_bg
  table.insert(self.m_EventList, pair)
  pair.key = MiniUIEventDispatcher:addEventListener(self.view.comp_choice, UIEventType_Click, function(obj, context)
    self:compChoiceOnClick(obj, context)
  end)
  pair.obj = self.view.comp_choice
  table.insert(self.m_EventList, pair)
  pair.key = MiniUIEventDispatcher:addEventListener(self.view.list_task, UIEventType_MouseWheel, function(obj, context)
    self:listTaskOnMouseWheel(obj, context)
  end)
  pair.obj = self.view.list_task
  table.insert(self.m_EventList, pair)
  pair.key = MiniUIEventDispatcher:addEventListener(self.view.loader_rewardicon, UIEventType_Click, function(obj, context)
    self:loaderRewardIconOnClick(obj, context)
  end)
  pair.obj = self.view.loader_rewardicon
  table.insert(self.m_EventList, pair)
  pair.key = MiniUIEventDispatcher:addEventListener(self.view.slider, UIEventType_Changed, function(obj, context)
    self:sliderOnChanged(obj, context)
  end)
  pair.obj = self.view.slider
  table.insert(self.m_EventList, pair)
  GetInst("MiniUIComponents"):setCallback(self.view.list_objective, "GList.itemRenderer", function(comp, idx, obj)
    self:listObjectiveItemRenderer(comp, idx, obj)
  end)
  pair.key = MiniUIEventDispatcher:addEventListener(self.view.list_objective, UIEventType_ClickItem, function(obj, context)
    self:listObjectiveItemOnClick(obj, context)
  end)
  pair.obj = self.view.list_objective
  table.insert(self.m_EventList, pair)
  self.task_reward_event = SubscribeGameEvent(nil, "GE_TASK_REWARD", function(context)
    self:onTaskReward(context)
  end)
  self.task_complete_event = SubscribeGameEvent(nil, "GE_TASK_COMPLETE", function(context)
    self:onTaskComplete(context)
  end)
  self.task_update_event = SubscribeGameEvent(nil, "GE_TASK_UPDATE", function(context)
    self:onTaskUpdate(context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.closeBtn, UIEventType_Click, function(obj, context)
    RoleAttrFrameCloseBtn_OnClick()
  end)
end

function TaskSelectCtrl:unRegisterEventCallbacks()
  local size = #self.m_EventList
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  for i = 1, size do
    local event = self.m_EventList[i]
    MiniUIEventDispatcher:removeEventListener(event.obj, event.key)
  end
  UnsubscribeGameEvent(nil, "GE_TASK_COMPLETE", self.task_complete_event)
  UnsubscribeGameEvent(nil, "GE_TASK_UPDATE", self.task_update_event)
  UnsubscribeGameEvent(nil, "GE_TASK_REWARD", self.task_reward_event)
end

function TaskSelectCtrl:onShow()
  self.rootNode:SetFrameStrata(FS_MEDIUM)
  self.rootNode:SetFrameLevel(501)
  self:setOperateUI(true)
  self.rootNode:getTransition("t0"):play()
end

function TaskSelectCtrl:onHide()
  self:setOperateUI(false)
  self.view.m_NeedWait = true
  self.view:hideAllItems()
end

function TaskSelectCtrl:onRemove()
  print("askSelectCtrl:onRemo")
  self.view:destroyPanelList()
  self:unRegisterEventCallbacks()
  self:setOperateUI(false)
end

function TaskSelectCtrl:btnRewardOnClick()
  print("TaskSelectCtrl:btnRewardOnClick")
  if CurMainPlayer and TaskSubSystem:GetTaskRewardState(CurMainPlayer:getObjId(), self.model.m_SelectTaskDef.ID) == TASK_CAN_RECEIVE then
    TaskSubSystem:GetTaskReward(CurMainPlayer:getObjId(), self.model.m_SelectTaskDef.ID)
  end
  GetMusicManager():PlaySound2D("sounds/ui/info/achievement_complete.ogg", 1)
end

function TaskSelectCtrl:btnRewardAllOnClick()
  print("TaskSelectCtrl:btnRewardAllOnClick")
  if not CurMainPlayer then
    return
  end
  local list = self.model:getTaskList()
  local size = #list
  for i = 1, size do
    local def = list[i]
    if TaskSubSystem:GetTaskRewardState(CurMainPlayer:getObjId(), def.ID) == TASK_CAN_RECEIVE then
      TaskSubSystem:GetTaskReward(CurMainPlayer:getObjId(), def.ID)
    end
  end
end

function TaskSelectCtrl:listObjectiveItemRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GComponent")
  local list = self:getObjectiveListByGroup(self.model.m_SelectObjectiveDef.Group)
  print("TaskSelectCtrl:listObjectiveItemRenderer", idx, list)
  self.view:updateListObjectiveItemSelectInfo(item, list[idx + 1])
end

function TaskSelectCtrl:getObjectiveListByGroup(groupid)
  local list = GetInst("TaskSystemManager"):GetShowObjectiveTask(groupid)
  return list or {}
end

function TaskSelectCtrl:loaderScaleOnClick()
  self.view:updatePanelItemsScale(self.model.m_GridX, self.model.m_GridY)
end

function TaskSelectCtrl:listObjectiveItemOnClick(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local itemList = self.view.list_objective
  local index = itemList:getChildIndex(item) + 1
  local itemIndex = itemList:childIndexToItemIndex(index) or 1
  local itemData = GetInst("TaskSystemManager"):GetShowObjectiveTask(self.m_Param.curTab)
  local objectiveInfo = itemData[itemIndex] or nil
  if objectiveInfo and objectiveInfo.ID ~= self.m_Param.objectiveID then
    self:init({
      objectiveID = objectiveInfo.ID,
      curTab = self.m_Param.curTab,
      objectiveIndex = itemIndex
    })
  end
end

function TaskSelectCtrl:txtTaskFrontOnClickLink(obj, context)
  local idx = context:getDataValue()
  print("TaskSelectCtrl:txtTaskFrontOnClickLink", idx)
  if self.model.m_SelectTaskDef.ID == idx then
    return
  end
  self.model:changeSelectTaskDef(idx)
  self.view:selectItemByTask(self.model.m_SelectTaskDef)
end

function TaskSelectCtrl:updateSelectTab(value)
  local tabList = GetInst("TaskSystemManager"):GetTab()
  local size = #tabList
  if size < 2 then
    return
  end
  if 0 < value then
    for i = 1, size do
      if self.m_Param.curTab == tabList[i] then
        if i < size then
          self.m_Param.curTab = tabList[i + 1]
        else
          self.m_Param.curTab = tabList[1]
        end
        local itemData = GetInst("TaskSystemManager"):GetShowObjectiveTask(self.m_Param.curTab)
        local objectiveInfo = itemData[1] or nil
        if objectiveInfo and objectiveInfo.ID ~= self.m_Param.objectiveID then
          self:init({
            objectiveID = objectiveInfo.ID,
            curTab = self.m_Param.curTab
          })
        end
        break
      end
    end
  else
    for i = 1, size do
      if self.m_Param.curTab == tabList[i] then
        if 1 < i then
          self.m_Param.curTab = tabList[i - 1]
        else
          self.m_Param.curTab = tabList[size]
        end
        local itemData = GetInst("TaskSystemManager"):GetShowObjectiveTask(self.m_Param.curTab)
        local objectiveInfo = itemData[1] or nil
        if objectiveInfo and objectiveInfo.ID ~= self.m_Param.objectiveID then
          self:init({
            objectiveID = objectiveInfo.ID,
            curTab = self.m_Param.curTab
          })
        end
        break
      end
    end
  end
end

function TaskSelectCtrl:onTaskComplete(context)
  local data = context:GetParamData()
  local taskID = data.id
  MiniLog("TaskSelectCtrl:onTaskComplete", taskID)
  local taskDef = SurviveTaskDefCsv:get(taskID)
  if taskDef.NextTrack > 0 then
    local list = self.model:getTaskList()
    local len = #list
    for i = 1, len do
      local def = list[i]
      if def and def.ID == taskID then
        self.model:changeSelectTaskDef(def.ID)
        self.view:selectItemByTask(def)
      end
    end
  end
end

function TaskSelectCtrl:onTaskUpdate(context)
  local data = context:GetParamData()
  local taskID = data.id
  if taskID == self.model.m_SelectTaskDef.ID then
    self.view:updateView(self.model.m_SelectTaskDef)
  end
end

function TaskSelectCtrl:txtTaskContextOnClickLink(obj, context)
  local itemId = context:getDataValue()
  print("TaskSelectCtrl:txtTaskContextOnClickLink", itemId)
  if itemId ~= "" and tonumber(itemId) <= 0 then
    return
  end
  SetNewTips({
    id = tonumber(itemId),
    index = -1,
    isOutSideCall = true,
    mousePx = 0,
    mousePy = 0
  })
end

function TaskSelectCtrl:listTaskOnMouseWheel(obj, context)
  self.view:updateListTaskScaleOnMouse(context:getInput())
end

function TaskSelectCtrl:loaderRewardIconOnClick(obj, context)
  local itemId = self.model.m_SelectTaskDef.RewardID
  print("TaskSelectCtrl:loaderRewardIconOnClick", itemId)
  if itemId ~= "" and tonumber(itemId) <= 0 then
    return
  end
  SetNewTips({
    id = tonumber(itemId),
    index = -1,
    isOutSideCall = true,
    mousePx = 0,
    mousePy = 0
  })
end

function TaskSelectCtrl:compChoiceOnClick(obj, context)
  local objid = CurMainPlayer:getObjId()
  local trackID = TaskSubSystem:GetCurTrackTaskID(objid)
  if trackID == self.model.m_SelectTaskDef.ID then
    TaskSubSystem:SetCurTrackTaskID(objid, 0)
    self.view.single_choice_img:setVisible(false)
  else
    if TaskSubSystem:GetTaskState(objid, self.model.m_SelectTaskDef.ID) ~= TASK_UNCOMPLETE then
      return
    end
    TaskSubSystem:SetCurTrackTaskID(objid, self.model.m_SelectTaskDef.ID)
    self.view.single_choice_img:setVisible(true)
    local trackDef = SurviveTaskDefCsv:get(trackID)
    if trackDef and trackDef.ObjectiveID == self.model.m_SelectTaskDef.ObjectiveID then
      local list = self.model:getTaskList()
      for i = 1, #list do
        if list[i].ID == trackID then
          self.view:updateListTaskItemSelectByIndex(i, list[i])
        end
      end
    end
  end
  local size = #self:getObjectiveListByGroup(self.model.m_SelectObjectiveDef.Group)
  self.view.list_objective:setNumItems(size)
  self.view.list_objective:scrollToView(self.m_SelectObjectiveIdx - 1)
  self.view:updateListTaskSelectInfo(self.view.m_SelectItem, self.model.m_SelectTaskDef)
end

function TaskSelectCtrl:onTaskReward(context)
  local data = context:GetParamData()
  print("TaskSelectCtrl:onTaskReward", data)
  if data.type ~= 1 or not data.rewardRet then
    return
  end
  self.view:updateItem(data.id)
  self.view:playItemEffect(data.id)
end

function TaskSelectCtrl:sliderOnChanged(obj, context)
  self.view:sliderOnChanged()
end
