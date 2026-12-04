local TaskTrackCtrl = Class("TaskTrackCtrl", ClassList.MiniUICommonNodeClass)

function TaskTrackCtrl:init()
  self.model:init()
  self.view:init()
  self:updateTrackState()
end

function TaskTrackCtrl:onLoad()
  print("TaskTrackCtrl:onLoad")
  if not self.rootNode then
    return
  end
  self.model = ClassList.TaskTrackModel:new()
  self.view = ClassList.TaskTrackView:new()
  self.view.rootNode = self.rootNode
  self.view.main = self
  self.model:onLoad()
  self.view:onLoad()
  self:registerEventCallbacks()
end

function TaskTrackCtrl:registerEventCallbacks()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.rootNode, UIEventType_Click, function(obj, context)
    self:trackBtnClick(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.rootNode, UIEventType_TouchBegin, function(obj, context)
    if self.viewTouchBegin then
      self:viewTouchBegin(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.rootNode, UIEventType_TouchMove, function(obj, context)
    if self.viewTouchMove then
      self:viewTouchMove(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.rootNode, UIEventType_TouchEnd, function(obj, context)
    if self.viewTouchEnd then
      self:viewTouchEnd(obj, context)
    end
  end)
  self.taskUpdate = SubscribeGameEvent(nil, GameEventType.TaskUpdate, function(context)
    self:onGameEvent(GameEventType.TaskUpdate, context:GetParamData())
  end)
  self.taskComplete = SubscribeGameEvent(nil, GameEventType.TaskComplete, function(context)
    self:onGameEvent(GameEventType.TaskComplete, context:GetParamData())
  end)
  self.taskObjectiveComplete = SubscribeGameEvent(nil, GameEventType.TaskObjectiveComplete, function(context)
    self:onGameEvent(GameEventType.TaskObjectiveComplete, context:GetParamData())
  end)
  self.taskTrack = SubscribeGameEvent(nil, GameEventType.TaskTrack, function(context)
    self:onGameEvent(GameEventType.TaskTrack, context:GetParamData())
  end)
  if self.rootNode.getWidth then
    self.width = self.rootNode:getWidth()
  end
  if self.rootNode.getHeight then
    self.height = self.rootNode:getHeight()
  end
end

function TaskTrackCtrl:clearCallback()
  self.model:setTrackId(0)
  self.model:setObjectiveId(0)
  TaskSubSystem:SetCurTrackTaskID(CurMainPlayer:getObjId(), 0)
  GetInst("MiniUIManager"):HideUI("TaskTrackCtrl")
end

function TaskTrackCtrl:onGameEvent(eventName, param)
  if eventName == "GE_TASK_UPDATE" then
    local taskID = self.model:getTrackId()
    if taskID == param.id then
      local taskDef = SurviveTaskDefCsv:get(taskID)
      if taskDef then
        self.view:updateTrackViewInfo(taskDef)
      end
    end
  elseif eventName == "GE_TASK_COMPLETE" then
    local taskDef = SurviveTaskDefCsv:get(param.id) or nil
    if not taskDef then
      return
    end
    GetInst("TaskSystemManager"):OpenTaskFinishView({def = taskDef})
    local taskID = self.model:getTrackId()
    MiniLog("taskIDtaskIDtaskID = ", taskID, param.id)
    if taskID == param.id or taskID == 0 then
      local nextTrackId = TaskSubSystem:GetNextTrackTaskID(param.id)
      if nextTrackId == 0 then
        self:clearCallback()
      else
        TaskSubSystem:SetCurTrackTaskID(CurMainPlayer:getObjId(), nextTrackId)
      end
    end
  elseif eventName == "GE_TASK_OBJECTIVE_COMPLETE" then
    local objectDef = SurviveObjectiveDefCsv:get(param.id or 0)
    if objectDef then
      GetInst("TaskSystemManager"):OpenObjectiveFinishView({def = objectDef})
    end
  elseif eventName == "GE_TASK_TRACK" then
    GetInst("TaskSystemManager"):UpdateTrack()
  end
end

function TaskTrackCtrl:viewTouchBegin(obj, context)
  if context.getInput then
    local evt = context:getInput()
    context:captureTouch()
    if evt and evt.getPosition then
      self.beginPos = evt:getPosition()
      self.lastPos = evt:getPosition()
    end
  end
end

function TaskTrackCtrl:viewTouchMove(obj, context)
  if context and context.getInput then
    local evt = context:getInput()
    if evt and evt.getPosition then
      local pos = evt:getPosition()
      local fScale = UIFrameMgr:GetScreenScale()
      local screenWidth = GetScreenWidth() / fScale
      local screenHeight = GetScreenHeight() / fScale
      local y = self.rootNode:getPosition().y - self.lastPos.y + pos.y
      local x = self.rootNode:getPosition().x - self.lastPos.x + pos.x
      local miny = 0
      if y < miny then
        y = miny
      end
      local maxy = screenHeight - (self.height or 0)
      if y > maxy then
        y = maxy
      end
      local maxx = 0
      if x < maxx then
        x = maxx
      end
      local maxx = screenWidth - (self.width or 0)
      if x > maxx then
        x = maxx
      end
      self.rootNode:setPosition(x, y)
      self.lastPos = evt:getPosition()
    end
  end
end

function TaskTrackCtrl:viewTouchEnd(obj, context)
  if context.getInput then
    local evt = context:getInput()
    if evt and evt.getPosition then
      self.endPos = evt:getPosition()
    end
  end
end

function TaskTrackCtrl:unRegister()
  UnsubscribeGameEvent(nil, GameEventType.TaskUpdate, self.taskUpdate)
  UnsubscribeGameEvent(nil, GameEventType.TaskComplete, self.taskComplete)
  UnsubscribeGameEvent(nil, GameEventType.TaskObjectiveComplete, self.taskObjectiveComplete)
  UnsubscribeGameEvent(nil, GameEventType.TaskTrack, self.taskTrack)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.rootNode, UIEventType_Click)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.rootNode, UIEventType_TouchBegin)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.rootNode, UIEventType_TouchMove)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.rootNode, UIEventType_TouchEnd)
end

local loc_self, loc_objDef, loc_objectiveid, loc_idx

function TaskTrackCtrl_trackBtnClick()
  local self = loc_self
  local objDef = loc_objDef
  local objectiveid = loc_objectiveid
  local idx = loc_idx
  if GetInst("RoleAttrManager"):IsOpenNewRoleFrame() then
    GetInst("RoleAttrManager"):OpenRoleAttrFrame(3)
  else
    getglobal("RoleAttrFrame"):Show()
    RoleattrTabBtnTemplate_OnClick(3)
    GetInst("MiniUIManager"):OpenUI("task_main", "miniui/miniworld/newTaskSystem", "TaskMainCtrl", {
      tab = objDef.Group
    })
  end
  GetInst("TaskSystemManager"):OpenTaskSelectView({
    objectiveID = objectiveid,
    curTab = objDef.Group,
    objectiveIndex = idx
  })
  GetInst("MiniUIManager"):HideUI("TaskMainCtrl")
end

function TaskTrackCtrl:trackBtnClick(obj, context)
  local objectiveid = self.model:getObjectiveId()
  local trackid = self.model:getTrackId()
  local objDef = SurviveObjectiveDefCsv:get(objectiveid)
  if not objDef then
    return
  end
  GetInst("TaskSystemManager"):GetShowObjective()
  local itemData = GetInst("TaskSystemManager"):GetShowObjectiveTask(objDef.Group)
  if #itemData <= 0 then
    return
  end
  local idx = 1
  for i, v in ipairs(itemData) do
    if v and v.ID == objectiveid then
      idx = i
      break
    end
  end
  loc_self = self
  loc_objDef = objDef
  loc_objectiveid = objectiveid
  loc_idx = idx
  AdventureMode_OperCtrlPanel(1, "TaskTrackCtrl_trackBtnClick")
end

function TaskTrackCtrl:updateTrackState()
  local taskID = TaskSubSystem:GetCurTrackTaskID(CurMainPlayer:getObjId()) or 0
  MiniLog("updateTrackStateupdateTrackState", taskID)
  local taskDef = SurviveTaskDefCsv:get(taskID) or nil
  if not taskDef then
    self:clearCallback()
    return
  end
  if not TaskSubSystem:IsShowObjective(taskDef.ObjectiveID) then
    self:clearCallback()
    return
  end
  self:setTrackStateInfo(taskDef)
end

function TaskTrackCtrl:setTrackStateInfo(taskDef)
  self.view:updateTrackViewInfo(taskDef)
  self.model:setTrackId(taskDef.ID)
  self.model:setObjectiveId(taskDef.ObjectiveID)
end

function TaskTrackCtrl:updateRootNodePos()
  self.view:resetRootNodePos()
end

function TaskTrackCtrl:onShow()
  self:updateTrackState()
end

function TaskTrackCtrl:onHide()
  self.model:setTrackId(0)
  self.model:setObjectiveId(0)
end

function TaskTrackCtrl:onRemove()
  self.model:setTrackId(0)
  self.model:setObjectiveId(0)
  self:unRegister()
end
