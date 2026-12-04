local TaskSelectView = Class("TaskSelectView")

function TaskSelectView:onLoad()
  if not self.rootNode then
    return
  end
  self.rootNode:SetFrameStrata(FS_MEDIUM)
  self.rootNode:SetFrameLevel(501)
  self.rootNode:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.m_ItemWidth = 200
  self.rootNode:getChild("title_task_assignment"):setText(GetS(90015))
  self.title_task_zhuizong = self.rootNode:getChild("title_task_zhuizong")
  self.title_task_zhuizong:setText(GetS(90017))
  self.rootNode:getChild("title_task_reward"):setText(GetS(90005))
  self.rootNode:getChild("btn_reward"):getChild("title"):setText(GetS(492))
  self.rootNode:getChild("btn_reward_all"):getChild("title"):setText(GetS(90016))
  self.txt_objective_title = self.rootNode:getChild("txt_objective_title")
  self.txt_task_title = self.rootNode:getChild("txt_task_title")
  self.txt_task_content = self.rootNode:getChild("n76"):getChild("txt_task_content")
  self.txt_task_front = self.rootNode:getChild("txt_task_front")
  self.btn_return = self.rootNode:getChild("btn_return")
  self.btn_reward = self.rootNode:getChild("btn_reward")
  self.loader_rewardicon = self.rootNode:getChild("loader_rewardicon")
  self.loader_pic = self.rootNode:getChild("loader_pic")
  self.loader_star = self.rootNode:getChild("loader_star")
  self.title_reward_num = self.rootNode:getChild("title_reward_num")
  self.loader_scale = self.rootNode:getChild("loader_scale")
  self.comp_choice = self.rootNode:getChild("comp_choice")
  self.single_choice_img = self.comp_choice:getChild("n1")
  self.btn_reward_all = self.rootNode:getChild("btn_reward_all")
  self.btn_tips = self.rootNode:getChild("btn_tips")
  self.loader_tips_bg = self.rootNode:getChild("loader_tips_bg")
  self.slider = self.rootNode:getChild("slider")
  self.list_task = self.rootNode:getChild("list_task")
  self.list_task:getScrollPane():setMouseWheelEnabled(false)
  self.com_task_list = self.list_task:getChild("com_list")
  self.list_scrollPanel = self.list_task:getScrollPane()
  self.n2 = self.rootNode:getChild("n2")
  self.list_objective = self.rootNode:getChild("list_objective")
  self.btn_left = self.rootNode:getChild("btn_left")
  self.btn_right = self.rootNode:getChild("btn_right")
  self.txt_time = self.rootNode:getChild("txt_time")
  self.closeBtn = self.rootNode:getChild("closetab"):getChild("btn")
  self.rootNode:getChild("closetab"):getChild("title"):setText(GetS(90014))
  self.m_GraphsList = {}
  self.m_GraphIndex = 1
  self.m_ItemsList = {}
  self.select_item_effect = UIPackage:createObject("newTaskSystem", "itemsSelect")
  self.select_item_effect:setSize(150, 150)
  self.select_item_effect:retain()
  self.select_item_effect:setPosition(-33, -36)
  self.m_NeedWait = true
  self.m_ItemOffset = {x = 50, y = 50}
  self.m_MinScale = 0.1
  self.m_MaxScale = 2
end

function TaskSelectView:init(taskDef)
  self:updateView(taskDef)
  self:updateListTaskSize(self.ctrl.model.m_GridX, self.ctrl.model.m_GridY)
  self:updateListTask(self.ctrl.model:getTaskList())
  self.rootNode:getController("c3"):setSelectedIndex(1)
end

function TaskSelectView:updateView(taskDef)
  if taskDef == nil then
    return
  end
  self.m_TaskDef = taskDef
  self.m_ObjectiveDef = SurviveObjectiveDefCsv:get(self.m_TaskDef.ObjectiveID)
  self:updateText()
  self:updateTaskRewardState()
end

TaskSelectView.m_TitleName = {
  GetS(90019),
  GetS(90020),
  GetS(90021),
  GetS(90022)
}

function TaskSelectView:updateText()
  local titleName = self.m_TaskDef.Name
  local objId = CurMainPlayer:getObjId()
  local state = TaskSubSystem:GetTaskState(objId, self.m_TaskDef.ID)
  if state == TASK_UNCOMPLETE then
    titleName = titleName + "(" + GetS(90002) + ")"
  end
  self.single_choice_img:setVisible(TaskSubSystem:GetCurTrackTaskID(CurMainPlayer:getObjId()) == self.m_TaskDef.ID)
  self.txt_task_title:setText(titleName)
  local finishNum = TaskSubSystem:GetTaskArryNum(CurMainPlayer:getObjId(), self.m_TaskDef.ID)
  ParseItemTipsString(self.txt_task_content, self.m_TaskDef.Desc, "#FF8E2C", "#FF8E2C", finishNum, self.m_TaskDef.GoalNum)
  local frontStr = GetS(11046) .. ": "
  local size = SurviveTaskDefCsv:getFrontTaskNum(self.m_TaskDef.ID)
  for i = 1, size do
    local frontDef = SurviveTaskDefCsv:get(self.m_TaskDef.FrontIDs[i - 1])
    local point = ""
    if i < size then
      point = ", "
    end
    local str = string.format("<a href='%s'><font color='#FF8E2C'>%s</font></a>", frontDef.ID, frontDef.Name)
    frontStr = frontStr .. str .. point
  end
  if size == 0 then
    frontStr = ""
  end
  self.txt_task_front:setText(frontStr)
  self.title_reward_num:setText("X " .. self.m_TaskDef.RewardNum)
  if self.m_TaskDef.RewardID == 0 then
    self.loader_star:setVisible(true)
    self.loader_rewardicon:setVisible(false)
  else
    self.loader_rewardicon:setTexture(MiniuiGetItemIconTexture(self.m_TaskDef.RewardID))
    self.loader_star:setVisible(false)
    self.loader_rewardicon:setVisible(true)
  end
  local GuidePicture = self.m_TaskDef.GuidePicture
  print("TaskSelectView:updateText", self.m_TaskDef.GuidePicture)
  if GuidePicture ~= "" then
    self.loader_pic:setURL("ui/survivetaskguide/" .. GuidePicture .. ".png")
    self.rootNode:getController("c4"):setSelectedIndex(0)
  else
    self.rootNode:getController("c4"):setSelectedIndex(1)
  end
  self.txt_objective_title:setText(self.m_TitleName[self.m_ObjectiveDef.Group])
  local dateJson = TaskSubSystem:GetTaskCompleteDate(objId, self.m_TaskDef.ID)
  local date = JSON:decode(dateJson)
  if not date or date.year == 0 then
    self.txt_time:setText("")
  else
    local str = string.format("%d/%02d/%02d", date.year, date.mon, date.day)
    self.txt_time:setText(str)
  end
end

function TaskSelectView:updateTaskRewardState()
  local objId = CurMainPlayer:getObjId()
  local state = TaskSubSystem:GetTaskState(objId, self.m_TaskDef.ID)
  print("TaskSelectView:updateTaskRewardState", state)
  if state < TASK_UNCOMPLETE then
    self.comp_choice:setVisible(false)
    self.title_task_zhuizong:setVisible(false)
  else
    self.comp_choice:setVisible(true)
    self.title_task_zhuizong:setVisible(true)
  end
  if state <= TASK_UNCOMPLETE then
    self.rootNode:getController("c2"):setSelectedIndex(0)
    self.btn_reward:setGrayed(true)
    self.btn_reward:setTouchable(false)
  else
    self.btn_reward:setGrayed(false)
    self.btn_reward:setTouchable(true)
    local reward_state = TaskSubSystem:GetTaskRewardState(objId, self.m_TaskDef.ID)
    if reward_state == TASK_RECEIVED then
      self.rootNode:getController("c2"):setSelectedIndex(2)
    else
      self.rootNode:getController("c2"):setSelectedIndex(1)
    end
  end
  local list = self.ctrl.model:getTaskList()
  local len = #list
  local canReward = false
  for i = 1, len do
    if TaskSubSystem:GetTaskRewardState(objId, list[i].ID) == TASK_CAN_RECEIVE then
      canReward = true
      break
    end
  end
  self.btn_reward_all:setGrayed(not canReward)
  self.btn_reward_all:setTouchable(canReward)
end

function TaskSelectView:updateListTaskSize(gridX, gridY)
  local width = gridX * self.m_ItemWidth
  local height = gridY * self.m_ItemWidth
  if width < self.list_task:getWidth() then
    width = self.list_task:getWidth()
  end
  if height < self.list_task:getHeight() then
    height = self.list_task:getHeight()
  end
  local widthScale = self.list_task:getWidth() / width
  local heightScale = self.list_task:getHeight() / height
  self.m_MinScale = widthScale > heightScale and heightScale or widthScale
  self.com_task_list:setSize(width, height)
  self:updateTaskListScale(1)
end

function TaskSelectView:updateListTaskSelectInfo(item, taskDef)
  if taskDef == nil then
    item:setVisible(false)
    return
  end
  item:setVisible(true)
  if self.m_TaskDef.ID == taskDef.ID then
    self.m_SelectItem = item
    self.m_SelectItem:addChildAt(self.select_item_effect, 2)
  end
  local loader_items = item:getChild("loader_items")
  if string.find(taskDef.Icon, "#") then
    local str = taskDef.Icon
    loader_items:setURL("ui/roleicons/" .. string.sub(str, 2) .. ".png")
  elseif taskDef.Icon ~= "" then
    loader_items:setTexture(MiniuiGetItemIconTexture(taskDef.Icon))
  end
  local playerObjId = CurMainPlayer:getObjId()
  local state = TaskSubSystem:GetTaskState(playerObjId, taskDef.ID)
  print("TaskSelectView:updateListTaskSelectInfo", state)
  if state == TASK_LOCK then
    item:getController("c1"):setSelectedIndex(3)
  elseif state == TASK_UNLOCK_UNTASK then
    item:getController("c1"):setSelectedIndex(3)
  elseif state == TASK_UNCOMPLETE then
    if TaskSubSystem:GetCurTrackTaskID(CurMainPlayer:getObjId()) == taskDef.ID then
      item:getController("c1"):setSelectedIndex(2)
    else
      item:getController("c1"):setSelectedIndex(4)
    end
  elseif state == TASK_COMPLETE then
    local reward_state = TaskSubSystem:GetTaskRewardState(playerObjId, taskDef.ID)
    print("TaskSelectView:updateListTaskSelectInfo", reward_state)
    if reward_state == TASK_CAN_RECEIVE then
      item:getController("c1"):setSelectedIndex(1)
    else
      item:getController("c1"):setSelectedIndex(0)
    end
  end
end

function TaskSelectView:updateListTaskItemSelectByIndex(index, taskDef)
  local item = self.m_ItemsList[index].item
  self:updateListTaskSelectInfo(item, taskDef)
end

function TaskSelectView:updateListObjectiveItemSelectInfo(item, itemData)
  local objectiveID = itemData.ID
  if objectiveID == self.m_ObjectiveDef.ID then
    self.m_SelectObjectiveItem = item
    item:getController("c1"):setSelectedIndex(1)
  else
    item:getController("c1"):setSelectedIndex(0)
  end
  GetInst("TaskSystemManager"):UpdateListObjectiveItemInfo(item, itemData)
end

function TaskSelectView:setTipsImgVisible(show)
  local index = show and 1 or 0
  self.rootNode:getController("c1"):setSelectedIndex(index)
end

function TaskSelectView:getListTaskItems(idx)
  local size = #self.m_ItemsList
  local item
  if idx > size then
    item = UIPackage:createObject("newTaskSystem", "items")
    self.com_task_list:addChild(item)
    item:setPosition(-2000, -2000)
    item:retain()
    item:getChild("title_zhuizong"):setText(GetS(90012))
    item:getChild("title_completed"):setText(GetS(90010))
    item:getChild("title_available"):setText(GetS(90011))
    local tab = {}
    tab.item = item
    tab.key = GetInst("MiniUIEventDispatcher"):addEventListener(item, UIEventType_Click, function(obj, context)
      self:listTaskItemOnClick(obj, context, idx)
    end)
    table.insert(self.m_ItemsList, tab)
  else
    item = self.m_ItemsList[idx]
  end
  return item
end

function TaskSelectView:updateListTask(list)
  local size = #list
  if size < 1 then
    return
  end
  local length = #self.m_GraphsList
  for i = 1, length do
    self.m_GraphsList[i]:setPosition(-2000, -2000)
  end
  self.m_GraphIndex = 1
  if not self.m_ItemsList then
    return
  end
  local itemsSize = #self.m_ItemsList
  if size > itemsSize then
    for i = itemsSize, size do
      self:getListTaskItems(i)
    end
  end
  local len = #self.m_ItemsList
  if self.ctrl.model.m_GridY == 1 then
    self.m_ItemOffset.y = 120
  else
    self.m_ItemOffset.y = 50
  end
  for i = 1, len do
    local taskDef = list[i]
    local item = self.m_ItemsList[i].item
    if taskDef then
      item:setPosition(self.m_ItemOffset.x + (taskDef.GridX - 1) * self.m_ItemWidth, self.m_ItemOffset.y + (taskDef.GridY - 1) * self.m_ItemWidth)
      self:updateListTaskSelectInfo(item, taskDef)
      item:setName(taskDef.ID)
    else
      item:setPosition(-2000, -2000)
    end
  end
  self:selectItemByTask(self.m_TaskDef)
  threadpool:work(function()
    while true do
      local alpha = self.n2:getAlpha()
      if 0.99 < alpha then
        local len = #self.m_ItemsList
        for i = 1, len do
          local taskDef = list[i]
          local item = self.m_ItemsList[i].item
          if taskDef then
            self:graphLine(item, taskDef)
          end
        end
        return
      end
      threadpool:wait(0.1)
    end
  end)
end

function TaskSelectView:getLineObj()
  local size = #self.m_GraphsList
  local graph
  if size < self.m_GraphIndex then
    graph = GGraph:create()
    self.com_task_list:addChild(graph)
    graph:retain()
    table.insert(self.m_GraphsList, graph)
  else
    graph = self.m_GraphsList[self.m_GraphIndex]
  end
  self.m_GraphIndex = self.m_GraphIndex + 1
  return graph
end

function TaskSelectView:graphLine(item, taskDef)
  local startPos = item:getPosition()
  local height = 4
  startPos.y = startPos.y + item:getHeight() / 2 - height / 2
  local gap = 15
  startPos.x = startPos.x - gap
  local len = SurviveTaskDefCsv:getFrontTaskNum(taskDef.ID)
  local arrowSize = height * 6
  local lineColor = cc.c4f(0, 0, 0, 1)
  local fillColor = cc.c4f(0, 0, 0, 1)
  local objid = CurMainPlayer:getObjId()
  for i = 1, len do
    local frontDef = SurviveTaskDefCsv:get(taskDef.FrontIDs[i - 1])
    local state = TaskSubSystem:GetTaskState(objid, frontDef.ID)
    if state == TASK_COMPLETE then
      fillColor = cc.c4f(0.1450980392156863, 0.6078431372549019, 0, 1)
    else
      fillColor = cc.c4f(0, 0, 0, 1)
    end
    local gridY = taskDef.GridY - frontDef.GridY
    local gridX = taskDef.GridX - frontDef.GridX
    local w = gridX * self.m_ItemWidth - item:getWidth() - gap * 2 + 15
    if gridY ~= 0 then
      local offw = (self.m_ItemWidth - item:getWidth() - gap * 2 + 15 + height) / 2
      local graph = self:getLineObj()
      graph:setPosition(startPos.x - offw, startPos.y)
      graph:drawRect(offw, height, 0, lineColor, fillColor)
      local graph_1 = self:getLineObj()
      local offy = gridY * self.m_ItemWidth
      if gridY < 0 then
        offy = -height
      end
      graph_1:setPosition(startPos.x - offw, startPos.y - offy)
      graph_1:drawRect(height, math.abs(gridY) * self.m_ItemWidth, 0, lineColor, fillColor)
      local graph_2 = self:getLineObj()
      graph_2:setPosition(startPos.x - w, startPos.y - gridY * self.m_ItemWidth)
      graph_2:drawRect(w - offw, height, 0, lineColor, fillColor)
    else
      local graph = self:getLineObj()
      graph:setPosition(startPos.x - w, startPos.y)
      graph:drawRect(w, height, 0, lineColor, fillColor)
    end
  end
  if 0 < len then
    local graph_1 = self:getLineObj()
    graph_1:setSize(arrowSize, arrowSize)
    graph_1:drawRegularPolygon(0, lineColor, fillColor, 3)
    graph_1:setPosition(startPos.x - gap, startPos.y - arrowSize / 2 + 2)
  end
end

function TaskSelectView:listTaskItemOnClick(obj, context, idx)
  local item = tolua.cast(obj, "miniui.GComponent")
  local list = self.ctrl.model:getTaskList()
  if list then
    local def = list[idx]
    if def then
      self:updateView(def)
      self.m_SelectItem = item
      self:updateListTaskSelectInfo(item, def)
      self.ctrl.model:changeSelectTaskDef(def.ID)
      self.m_SelectItem:addChildAt(self.select_item_effect, 2)
    end
  end
end

function TaskSelectView:selectItemByTask(def)
  self:updateView(def)
  local list = self.ctrl.model:getTaskList()
  local len = #list
  for i = 1, len do
    local taskDef = list[i]
    if taskDef.ID == def.ID then
      local item = self.m_ItemsList[i].item
      self.m_SelectItem = item
      self.m_SelectItem:addChildAt(self.select_item_effect, 2)
      self:scrollToTargetItem(def.ID)
      break
    end
  end
end

function TaskSelectView:updatePanelItemsScale(gridX, gridY)
  if self.com_task_list:getScaleX() < 1 then
    self:updateTaskListScale(1)
  else
    self:updateTaskListScale(self.m_MinScale)
  end
end

function TaskSelectView:updateListTaskScaleOnMouse(input)
  delta = input:getMouseWheelDelta()
  local scale = self.com_task_list:getScaleX()
  local listOffPos = {
    x = self.list_task:getPosition().x + self.rootNode:getPosition().x,
    y = self.list_task:getPosition().y + self.rootNode:getPosition().y
  }
  local mousePos = {
    x = input:getX(),
    y = input:getY()
  }
  local mouseOffPos = {
    x = mousePos.x - listOffPos.x,
    y = mousePos.y - listOffPos.y
  }
  if delta == 0 then
    scale = scale + 0.05
    if scale > self.m_MaxScale then
      scale = self.m_MaxScale
    end
  else
    scale = scale - 0.05
    if scale < self.m_MinScale then
      scale = self.m_MinScale
    end
  end
  self:updateTaskListScale(scale, mouseOffPos)
end

function TaskSelectView:destroyPanelList()
  local size = #self.m_ItemsList
  for i = 1, size do
    local table = self.m_ItemsList[i]
    GetInst("MiniUIEventDispatcher"):removeEventListener(table.item, table.key)
  end
  self.m_ItemsList = nil
  self.m_GraphsList = nil
end

function TaskSelectView:updateSelectItem()
  self:updateView(self.m_TaskDef)
  self:updateListTaskSelectInfo(self.m_SelectItem, self.m_TaskDef)
end

function TaskSelectView:hideAllItems()
  local size = #self.m_GraphsList
  for i = 1, size do
    self.m_GraphsList[i]:setPosition(-2000, -2000)
  end
  size = #self.m_ItemsList
  for i = 1, size do
    self.m_ItemsList[i].item:setPosition(-2000, -2000)
  end
end

function TaskSelectView:scrollToTargetItem(taskID)
  local item = self.com_task_list:getChild(taskID)
  if item then
    self.list_scrollPanel:scrollToView(item)
  end
end

function TaskSelectView:sliderOnChanged()
  local value = self.slider:getValue() / 100
  local scale = self.m_MaxScale - (self.m_MaxScale - self.m_MinScale) * value
  self:updateTaskListScale(scale)
end

function TaskSelectView:updateTaskListScale(scale, pos)
  local oldScale = self.com_task_list:getScaleX()
  local comSize = {
    x = self.com_task_list:getWidth(),
    y = self.com_task_list:getHeight()
  }
  local tSize = {
    x = self.list_task:getWidth(),
    y = self.list_task:getHeight()
  }
  local scrollPos = {
    x = self.list_scrollPanel:getPosX(),
    y = self.list_scrollPanel:getPosY()
  }
  local contentSize = self.list_scrollPanel:getContentSize()
  pos = pos or {
    x = tSize.x / 2,
    y = tSize.y / 2
  }
  local offScale = {
    x = (pos.x + scrollPos.x) / contentSize.width,
    y = (pos.y + scrollPos.y) / contentSize.height
  }
  local offPos = {
    x = (scale - oldScale) * comSize.x * offScale.x,
    y = (scale - oldScale) * comSize.y * offScale.y
  }
  self.com_task_list:setScale(scale, scale)
  self.list_task:setBoundsChangedFlag()
  self.list_task:ensureBoundsCorrect()
  local _x = 0
  local _y = 0
  if comSize.x * scale < tSize.x then
    _x = (tSize.x - comSize.x * scale) / 2
  end
  self.com_task_list:setX(_x)
  if comSize.y * scale < tSize.y then
    _y = (tSize.y - comSize.y * scale) / 2
  end
  self.com_task_list:setY(_y)
  self.list_scrollPanel:setPosX(scrollPos.x + offPos.x + _x)
  self.list_scrollPanel:setPosY(scrollPos.y + offPos.y + _y)
  if self.list_scrollPanel.doRefresh then
    self.list_scrollPanel:doRefresh()
  end
  self.slider:setValue((self.m_MaxScale - scale) * 100 / (self.m_MaxScale - self.m_MinScale))
end

function TaskSelectView:playItemEffect(taskID)
  local item = self.com_task_list:getChild(taskID)
  if item then
    local effect = item:getChild("effect")
    effect:setPlaySettings(0, -1, 1, -1)
    effect:setPlaying(true)
  end
end

function TaskSelectView:updateItem(taskID)
  local item = self.com_task_list:getChild(taskID)
  if item then
    local def = SurviveTaskDefCsv:get(taskID)
    if def then
      self:updateListTaskSelectInfo(item, def)
    end
    if taskID == self.m_TaskDef.ID then
      self:updateView(self.m_TaskDef)
    end
  end
end
