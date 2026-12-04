local ActionGroup = ComponentClass("ActionGroup")
ActionGroup.displayName = "\232\191\144\229\138\168\229\153\168\231\187\132\228\187\182"
ActionGroup.propertys = {
  jump_jump2 = {
    type = Mini.GroupView,
    style = ComponentUIStyle.Jump,
    displayName = UGCTools.GetS(305027),
    sort = 1,
    children = {"center"},
    output = {
      format = UGCTools.GetS(300504),
      children = {"center"}
    }
  },
  center = {
    type = Mini.Vec3,
    default = Mini.Vec3(0, 50, 0),
    displayName = UGCTools.GetS(305027),
    minValue = {
      x = -(math.pow(2, 31) - 1),
      y = -(math.pow(2, 31) - 1),
      z = -(math.pow(2, 31) - 1)
    },
    maxValue = {
      x = math.pow(2, 31) - 1,
      y = math.pow(2, 31) - 1,
      z = math.pow(2, 31) - 1
    },
    style = ComponentUIStyle.Vector3AnchorPoint,
    format = "%.1f",
    stride = 0.1
  },
  actionArray = {
    type = Mini.Array,
    itemType = Mini.Action,
    default = Mini.Array(Mini.Action, Mini.Action({
      paths = Mini.Array(Mini.PathPoint, Mini.PathPoint()):ToTable()
    })),
    displayName = UGCTools.GetS(300500),
    maxNum = 20,
    style = ComponentUIStyle.ActionArray,
    canEdit = true,
    sort = 2
  }
}

function ActionGroup:Init(data)
  self.isPreviewIn = false
  self.isRun = false
  self.isLoad = false
  if data and data.actionArray then
    data.actionArray:AddEvent(function(event, index, value)
      self:StopPreview()
    end)
  end
end

function ActionGroup:OnSave()
  if self.isPreviewIn and self.backupData then
    local data = {}
    data.isPreviewIn = true
    data.pos = Mini.Vec3.Serialize(self.backupData.pos)
    data.rotation = Mini.Vec3.Serialize(self.backupData.rotationEuler)
    data.scale = Mini.Vec3.Serialize(self.backupData.scale)
    return data
  end
  if self.isRun then
    local saveData = {}
    saveData.center = Mini.Vec3.Serialize(self.centerWorld)
    saveData.action = {}
    if self.actionList then
      for i = 1, #self.actionList do
        if self.actionList[i]:IsRuning() then
          saveData.action[i] = self.actionList[i]:BaseSave()
        end
      end
    end
    return saveData
  end
  return nil
end

function ActionGroup:OnLoad(data)
  if not data then
    return
  end
  if data.isPreviewIn then
    if data.rotation then
      local rotation = Mini.Vec3.UnSerialize(data.rotation)
      self.gameObject:SetRotationEuler(rotation.x, rotation.y, rotation.z)
    end
    if data.pos then
      local pos = Mini.Vec3.UnSerialize(data.pos)
      self.gameObject:SetPosition(pos.x, pos.y, pos.z)
    end
    if data.scale then
      local scale = Mini.Vec3.UnSerialize(data.scale)
      self.gameObject:SetScale(scale.x, scale.y, scale.z)
    end
    return
  end
  self.isLoad = true
  if data.center then
    self.centerWorld = Mini.Vec3.UnSerialize(data.center)
  end
  if data.action then
    self:InitActionList(nil, true)
    self.startList = {}
    for i = 1, #self.actionList do
      if data.action[i] then
        local isStart = self.actionList[i]:BaseLoad(data.action[i])
        if isStart then
          table.insert(self.startList, self.actionList[i])
        end
      end
    end
  end
end

function ActionGroup:OnStart()
  if self.isPreviewIn then
    self:StopPreview()
  end
  if self.actionArray and self.actionArray.Size() > 0 then
    self:InitCenter()
    self:CheckSetPhysicsType(self.gameObject)
    if self.isLoad then
      if self.startList then
        for i = 1, #self.startList do
          self.startList[i]:Start()
        end
      end
      self.startList = nil
    else
      self:InitActionList()
    end
    self.isRun = true
  end
end

function ActionGroup:CheckSetPhysicsType(object)
  if object then
    local physics = object:GetComponent("Physics")
    if physics then
      local ptype = physics.physicsType
      if ptype == CmpEnum.Physics.PhysicsType.Static then
        physics.physicsType = CmpEnum.Physics.PhysicsType.Dynamic
        physics.isKinematic = true
      elseif ptype == CmpEnum.Physics.PhysicsType.Dynamic then
        physics.isKinematic = true
      end
      physics:SetPlatform(true)
    end
    if object.actor then
      object.actor:SetCanBeInteracted(true)
      object.actor:SetIgnoreUpdateFrequencyCtrl(true)
    end
    local children = object:GetChildren()
    if children and 0 < #children then
      for i = 1, #children do
        self:CheckSetPhysicsType(children[i])
      end
    end
  end
end

function ActionGroup:InitActionList(index, isLoad, isPreview)
  self.actionList = {}
  self.msgList = {}
  if self.actionArray then
    if type(index) == "number" then
      local action = self:CreateAction(self.actionArray[index], index, nil)
      if action then
        self.actionList[1] = action
        action:Start()
      end
    else
      local size = self.actionArray.Size()
      
      local function handler(obj, method)
        return function(...)
          return method(obj, ...)
        end
      end
      
      self.startList = {}
      local aIndex = 0
      for i = 1, size do
        aIndex = aIndex + 1
        if self.actionArray[i] and self.actionArray[i].isEnable then
          local beginType = self.actionArray[i].beginType
          local action = self:CreateAction(self.actionArray[i], aIndex, handler(self, self.OnActionEvent))
          if action then
            if beginType == Mini.Action.BeginType.Now then
              table.insert(self.actionList, action)
              table.insert(self.startList, action)
            else
              table.insert(self.actionList, action)
            end
            if isPreview and beginType == Mini.Action.BeginType.Msg then
              table.insert(self.startList, action)
            end
          end
        end
      end
      if not isLoad then
        if self.startList then
          for i = 1, #self.startList do
            self.startList[i]:Start()
          end
        end
        self.startList = nil
      end
    end
  end
end

function ActionGroup:CreateAction(actionCfg, index, callBack)
  if actionCfg and actionCfg.actionType then
    local action
    if actionCfg.actionType == Mini.Action.ActionType.Line then
      action = UGCClassList.ActionLine(actionCfg, self.centerWorld, self.gameObject, index, callBack)
    elseif actionCfg.actionType == Mini.Action.ActionType.Circle then
      action = UGCClassList.ActionCircle(actionCfg, self.centerWorld, self.gameObject, index, callBack)
    elseif actionCfg.actionType == Mini.Action.ActionType.Pendulum then
      action = UGCClassList.ActionPendulum(actionCfg, self.centerWorld, self.gameObject, index, callBack)
    elseif actionCfg.actionType == Mini.Action.ActionType.ScaleAll or actionCfg.actionType == Mini.Action.ActionType.Scale then
      action = UGCClassList.ActionScale(actionCfg, self.centerWorld, self.gameObject, index, callBack)
    elseif actionCfg.actionType == Mini.Action.ActionType.Path then
      action = UGCClassList.ActionPath(actionCfg, self.centerWorld, self.gameObject, index, callBack)
    end
    if action then
      self:DealActionMsg(action, actionCfg)
      return action
    end
  end
end

function ActionGroup:DealActionMsg(action, actionCfg)
  if not self.msgList or self.isPreviewIn then
    return
  end
  if actionCfg.startMsg then
    local list = self.msgList[actionCfg.startMsg]
    if not list then
      list = {}
      self.msgList[actionCfg.startMsg] = list
      self:AddEvent(actionCfg.startMsg, self.OnEvent)
    end
    table.insert(list, {action = action, isStart = true})
  end
  if actionCfg.stopMsg then
    local list = self.msgList[actionCfg.stopMsg]
    if not list then
      list = {}
      self.msgList[actionCfg.stopMsg] = list
      self:AddEvent(actionCfg.stopMsg, self.OnEvent)
    end
    table.insert(list, {action = action, isStart = false})
  end
end

function ActionGroup:OnEvent(event)
  if self.msgList then
    local events = self.msgList[event]
    if events then
      for i = 1, #events do
        events[i].action:OnEvent(events[i].isStart)
      end
    end
  end
end

function ActionGroup:OnActionEvent(index, isStart)
  local action = self.actionList[index + 1]
  if not action then
    return
  end
  local startType = Mini.Action.BeginType.PreActionEnd
  if isStart then
    startType = Mini.Action.BeginType.PreActionBegin
  end
  if startType == action:GetBeginType() then
    action:Start()
  end
end

function ActionGroup:OnTick(dt)
  if not self.isRun then
    return
  end
  if self.actionList then
    for i = 1, #self.actionList do
      self.actionList[i]:OnUpdate(dt)
    end
  end
end

function ActionGroup:OnEditUpdate(dt)
  self:OnTick(dt)
end

function ActionGroup:OnDestroy()
  self:StopPreview()
  self.actionList = nil
  self.msgList = nil
end

function ActionGroup:StopPreview()
  if self.isPreviewIn then
    self:UnRegStopEvent()
    UGCGetInst("GameObjectMgr"):RemoveEditUpdate(self)
    self.isPreviewIn = false
    self.isRun = false
    self.actionList = nil
    self.msgList = nil
    self.centerWorld = nil
    if self.backupData then
      if self.backupData.pos then
        self.gameObject:SetPosition(self.backupData.pos.x, self.backupData.pos.y, self.backupData.pos.z)
      end
      if self.backupData.rotationEuler then
        self.gameObject:SetRotationEuler(self.backupData.rotationEuler.x, self.backupData.rotationEuler.y, self.backupData.rotationEuler.z)
      end
      if self.backupData.scale then
        self.gameObject:SetScale(self.backupData.scale.x, self.backupData.scale.y, self.backupData.scale.z)
      end
    end
  end
end

function ActionGroup:Preview(index, isPreviewChild)
  if not self.isPreviewIn then
    self.isPreviewIn = true
    self:UnRegStopEvent()
    local handler = GetInst("SceneEditorMsgHandler")
    if handler then
      function self.stopfn()
        self:StopPreview()
      end
      
      GetInst("SceneEditorMsgHandler"):regEvent(SceneEditorUIDef.common.Preview_Notify_Stop_Action, self.stopfn)
    end
    UGCGetInst("GameObjectMgr"):AddEditUpdate(self.gameObject, self)
    self.backupData = {}
    self.backupData.pos = self.gameObject:GetPosition()
    self.backupData.rotationEuler = self.gameObject:GetRotationEuler()
    self.backupData.scale = self.gameObject:GetScale()
    self:InitCenter()
    self:InitActionList(index, false, true)
    self.isRun = true
    if index == nil and isPreviewChild then
      self:PreviewChildren(self.gameObject)
    end
  end
end

function ActionGroup:PreviewChildren(object, isPreview)
  if object then
    if isPreview then
      local actionGroup = object:GetComponent("ActionGroup")
      if actionGroup then
        actionGroup:Preview(nil, false)
      end
    end
    local children = object:GetChildren()
    if children and 0 < #children then
      for i = 1, #children do
        self:PreviewChildren(children[i], true)
      end
    end
  end
end

function ActionGroup:InitCenter()
  if self.centerWorld == nil then
    local pos = self.gameObject:GetWorldPosition()
    self.centerWorld = self.gameObject.actor:InverseTransformPoint(self.center.x + pos.x, self.center.y + pos.y, self.center.z + pos.z)
  end
end

function ActionGroup:UnRegStopEvent()
  if self.stopfn then
    local handler = GetInst("SceneEditorMsgHandler")
    if handler then
      GetInst("SceneEditorMsgHandler"):unRegEvent(SceneEditorUIDef.common.Preview_Notify_Stop_Action, self.stopfn)
    end
    self.stopfn = nil
  end
end
