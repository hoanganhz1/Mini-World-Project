local TaskMainCtrl = Class("TaskMainCtrl", ClassList.MiniUICommonNodeClass)

function TaskMainCtrl:init(param)
  print("TaskMainCtrl:init", param)
  self.model:init()
  self.view:init()
  GetInst("TaskSystemManager"):GetShowObjective()
  local tabInfo = GetInst("TaskSystemManager"):GetTab()
  local curIndex = 0
  for k, v in pairs(tabInfo) do
    curIndex = v
    break
  end
  if param and param.tab then
    curIndex = param.tab
  end
  self.view:initTab(tabInfo)
  self:registerEventCallbacks()
  self:setTabTag(curIndex)
end

function TaskMainCtrl:onLoad()
  print("TaskMainCtrl:onLoad")
  if not self.rootNode then
    return
  end
  self.model = ClassList.TaskMainModel:new()
  self.view = ClassList.TaskMainView:new()
  self.view.rootNode = self.rootNode
  self.view.main = self
  self.view:onLoad()
end

function TaskMainCtrl:registerEventCallbacks()
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  GetInst("MiniUIComponents"):setCallback(self.view.list, "GList.itemRenderer", function(comp, idx, obj)
    if self.listItemRenderer then
      self:listItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.list, UIEventType_ClickItem, function(obj, context)
    if self.listItemClick then
      self:listItemClick(obj, context)
    end
  end)
  for k, v in pairs(self.view.tabBtn) do
    GetInst("MiniUIEventDispatcher"):addEventListener(v, UIEventType_Click, function(obj, context)
      if self.chooseBtnClick then
        self:chooseBtnClick(obj, context)
      end
    end)
  end
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.closeBtn, UIEventType_Click, function(obj, context)
    RoleAttrFrameCloseBtn_OnClick()
  end)
  self.taskObjectiveUpdate = SubscribeGameEvent(nil, GameEventType.TaskObjectiveUpdate, function(context)
    self:onGameEvent(GameEventType.TaskObjectiveUpdate, context:GetParamData())
  end)
  self.taskReward = SubscribeGameEvent(nil, GameEventType.TaskReward, function(context)
    self:onGameEvent(GameEventType.TaskReward, context:GetParamData())
  end)
end

function TaskMainCtrl:onGameEvent(eventName, param)
  if eventName == "GE_TASK_OBJECTIVE_UPDATE" then
  elseif eventName == "GE_TASK_REWARD" then
    if param.type ~= 2 or not param.rewardRet then
      return
    end
    local item = self.model:getCurSelectItem()
    if not item then
      return
    end
    local itemData = GetInst("TaskSystemManager"):GetShowObjectiveTask(self.model:getCurTab())
    local has = false
    for k, v in pairs(itemData) do
      if v.ID == param.id then
        has = true
      end
    end
    if has then
      local itemList = self.view.list
      local index = itemList:getChildIndex(item) + 1
      local itemIndex = itemList:childIndexToItemIndex(index) or 1
      local objectiveInfo = itemData[itemIndex] or nil
      self.view:updateSelectInfo(item, objectiveInfo)
      self.model:setCurSelectItem(nil)
    end
  end
end

function TaskMainCtrl:unRegister()
  UnsubscribeGameEvent(nil, GameEventType.TaskObjectiveUpdate, self.taskObjectiveUpdate)
  UnsubscribeGameEvent(nil, GameEventType.TaskReward, self.taskReward)
  for k, v in pairs(self.view.tabBtn) do
    GetInst("MiniUIEventDispatcher"):removeEventListener(v, UIEventType_Click)
  end
  GetInst("MiniUIComponents"):clearCallback(self.view.list, "GList.itemRenderer", nil)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.list, UIEventType_ClickItem)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.closeBtn, UIEventType_ClickItem)
end

function TaskMainCtrl:chooseBtnClick(obj, context)
  local key = obj:getCustomData() or 0
  local curKey = self.model:getCurTab()
  if key == curKey then
    return
  end
  self:setTabTag(key)
end

function TaskMainCtrl:listItemRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GComponent")
  local itemData = GetInst("TaskSystemManager"):GetShowObjectiveTask(self.model:getCurTab())
  self.view:updateSelectInfo(item, itemData[idx + 1])
  self.model:setCurItemComp(item)
end

function TaskMainCtrl:setTabTag(key)
  self.model:setCurTab(key)
  self.view:selectInitTab(key)
  self.model:clearCurItemComp()
  local task = GetInst("TaskSystemManager"):GetShowObjectiveTask(key)
  self.view.list:setNumItems(#task)
end

function TaskMainCtrl:listItemClick(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local itemList = self.view.list
  local index = itemList:getChildIndex(item) + 1
  local itemIndex = itemList:childIndexToItemIndex(index) or 1
  local itemData = GetInst("TaskSystemManager"):GetShowObjectiveTask(self.model:getCurTab())
  local objectiveInfo = itemData[itemIndex] or nil
  local id = 0
  if objectiveInfo then
    id = objectiveInfo.ID
    local objid = CurMainPlayer:getObjId()
    repeat
      do break end -- pseudo-goto
      if TaskSubSystem:GetObjectiveTaskRewardState(objid, id) == TASK_CAN_RECEIVE then
        self.model:setCurSelectItem(item)
        TaskSubSystem:GetObjectiveReward(objid, id)
    until true
    else
      GetInst("TaskSystemManager"):OpenTaskSelectView({
        objectiveID = id,
        curTab = self.model:getCurTab(),
        objectiveIndex = itemIndex
      })
      GetInst("MiniUIManager"):HideUI("TaskMainCtrl")
    end
  end
end

function TaskMainCtrl:onShow()
  self.rootNode:SetFrameStrata(FS_MEDIUM)
  self.rootNode:SetFrameLevel(501)
  self:setOperateUI(true)
  local items = self.model:getCurItemComp()
  local itemData = GetInst("TaskSystemManager"):GetShowObjectiveTask(self.model:getCurTab())
  if #itemData ~= #items then
    return
  end
  for k, v in pairs(itemData) do
    self.view:updateSelectInfo(items[k], v)
  end
end

function TaskMainCtrl:onHide()
  self:setOperateUI(false)
end

function TaskMainCtrl:onRemove()
  self:unRegister()
  self:setOperateUI(false)
end

function TaskMainCtrl:onUpdateItem()
  self:unRegister()
end
