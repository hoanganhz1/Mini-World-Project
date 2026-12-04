local ParamSwitch = ClassEx("ParamSwitch", ClassList.ParamBase)
local paramLayer = _G.ParamTypeDef.paramLayer
local ParamsManager = GetInst("ParamsManager")

function ParamSwitch:Init(params)
  self.value = self:GetValue() or false
  self:CreateUI()
  self:RefreshAttribute()
end

function ParamSwitch:CreateUI()
  self.uiNode = UIPackage:createObject("ugc_resourcesidebar", "switch_param")
  self.switchBtn = self.uiNode:getChild("switch")
  self.switchBtn:addEventListener(UIEventType_Click, function(context)
    self:SetData()
  end)
  self._msgHandler = GetInst("SceneEditorMsgHandler")
  self.eventData = self:GetEvents()
  self._msgHandler:regByEventTab(self.eventData)
  ClassList.ParamBase.CreateUI(self)
end

function ParamSwitch:IsChildVisible(childId)
  local switchCloseShowChildren = self.config.switchCloseShowChildren
  for index, id in ipairs(switchCloseShowChildren) do
    if id == childId then
      return true
    end
  end
  return false
end

function ParamSwitch:RefreshStatus()
  self.switchBtn:setSelected(self.value)
  if not self.value then
    local switchCloseShowChildren = self.config.switchCloseShowChildren
    if switchCloseShowChildren and type(switchCloseShowChildren) == "table" then
      for i, child in ipairs(self.children) do
        if self:IsChildVisible(child.id) then
          child:SetVisible(true)
        else
          child:SetVisible(false)
        end
      end
    else
      for i, child in ipairs(self.children) do
        child:SetVisible(false)
      end
    end
  else
    for i, child in ipairs(self.children) do
      child:SetVisible(true)
    end
  end
  if self.componentId == "Physics" and self.id == "isOpenEvent" then
    local objId = GetInst("ParamsManager"):GetObjId()
    local SceneProject = GetInst("SceneProjectMgr"):GetCurProject()
    local sceneNode = SceneProject:GetNodeByInstanceId(objId)
    if sceneNode then
      local component = sceneNode:GetComponentByName(self.componentId)
      if component then
        local property = component:GetProperty("physicsType")
        local type = property:GetValue()
        if type == CmpEnum.Physics.PhysicsType.Dynamic or type == CmpEnum.Physics.PhysicsType.Static then
          self:SetChildrenVisible({"enterMsg", "leaveMsg"}, false)
        elseif type == CmpEnum.Physics.PhysicsType.Trigger then
          self:SetChildrenVisible({"collideMsg"}, false)
        elseif type == CmpEnum.Physics.PhysicsType.None then
        end
      end
    end
  end
end

function ParamSwitch:UpdateUI(value)
  if value == nil then
    return
  end
  self.value = value
  ClassList.ParamBase.SetValue(self)
  if self.layerNumber == ParamTypeDef.paramLayer.two then
    self.config.value = self.value
  end
end

function ParamSwitch:SetData()
  if not (self.objId and self.componentId) or not self.id then
    return
  end
  local value = not self.value
  self:CreateModifyPropertyCmd(value)
end

function ParamSwitch:OnValueChanged(value)
  self:UpdateUI(value)
end

function ParamSwitch:RefreshAttribute(val)
  if not self.componentId or self.componentId ~= "Model" then
    return true
  end
  local flag = true
  self.modelScriptNode = GetInst("ParamsManager"):GetParam("Model", "model")
  if self.modelScriptNode and self.modelScriptNode.IsShowMatAndColor then
    flag = self.modelScriptNode:IsShowMatAndColor(self.modelScriptNode.value)
    self:SetVisible(flag)
  end
  if val ~= nil then
    self:SetComponentValue(val)
    self.value = val
    self:RefreshStatus()
  end
end

function ParamSwitch:GetChildByName(propertyId)
  for _, child in ipairs(self.children) do
    if child.id == propertyId then
      return child
    end
  end
end

function ParamSwitch:SetChildrenVisible(propertys, visible)
  for _, property in ipairs(propertys) do
    local child = self:GetChildByName(property)
    if child then
      child:SetVisible(visible)
    end
  end
end

function ParamSwitch:GetEvents()
  local events = {
    [SceneEditorUIDef.common.Notify_Physics_Type_Change] = function(eventName, param)
      if type(param) ~= "number" then
        return
      end
      if self.id == "isOpenEvent" and self.componentId == "Physics" then
        self:UpdateUI(self.value)
      end
    end
  }
  return events
end

function ParamSwitch:OnRemove()
  self._msgHandler:unregByEventTab(self.eventData)
end
