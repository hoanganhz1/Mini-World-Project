local ParamColor = ClassEx("ParamColor", ClassList.ParamBase)
local paramLayer = _G.ParamTypeDef.paramLayer
local ParamsManager = GetInst("ParamsManager")

function ParamColor:Init(params)
  self.value = self:GetValue()
  self.openColorInput = false
  self:CreateUI()
end

function ParamColor:CreateUI()
  self.uiNode = UIPackage:createObject("ugc_resourcesidebar", "color_param")
  self.title = self.uiNode:getChild("title")
  self.colorValue = self.uiNode:getChild("color")
  self.editBtn = self.uiNode:getChild("editBtn")
  self.questionBtn = self.uiNode:getChild("questionBtn")
  self._msgHandler = GetInst("SceneEditorMsgHandler")
  self.eventData = self:GetEvents()
  self._msgHandler:regByEventTab(self.eventData)
  self:RegisterUIEvent()
  ClassList.ParamBase.CreateUI(self)
end

function ParamColor:RefreshValue()
  if self.colorValue and self.value then
    self.colorValue:setColor(self.value)
  end
end

function ParamColor:RefreshFromActor(value)
  self.value = value
  self:RefreshValue()
end

function ParamColor:RefreshStatus()
  self:RefreshValue()
end

function ParamColor:OnValueChanged(value)
  self.value = value
  self:RefreshValue()
  self:RefreshPureColorForModel(value)
end

function ParamColor:onColorChanged(data)
  self:PreviewComponentValue(data.color, self.config.ItemKey)
  self:RefreshPureColorForModel(data.color)
end

function ParamColor:onColorEnd(data)
  self.openColorInput = false
  self:CreateModifyPropertyCmd(data.color)
end

function ParamColor:ClickEditBtn(obj, context)
  if self._msgHandler then
    self.openColorInput = true
    self._msgHandler:dispatcher(SceneEditorUIDef.common.Open_ColorInput_View, {
      color = self.value,
      onColorChangeCallback = function(data)
        self:onColorChanged(data)
      end,
      onColorEndCallback = function(data)
        self:onColorEnd(data)
      end
    })
  end
end

function ParamColor:RegisterUIEvent()
  self.editBtnClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.editBtn, UIEventType_Click, function(obj, context)
    if self.ClickEditBtn then
      self:ClickEditBtn(obj, context)
    end
  end)
end

function ParamColor:UnRegisterUIEvent()
  if self.editBtnClick then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.editBtn, self.editBtnClick)
    self.editBtnClick = nil
  end
end

function ParamColor:GetEvents()
  local events = {
    [SceneEditorUIDef.common.OnHide_ColorInput_View] = function(eventName, param)
      if self.openColorInput then
        return
      end
      self.openColorInput = false
    end
  }
  return events
end

function ParamColor:OnRemove()
  self:UnRegisterUIEvent()
  self._msgHandler:unregByEventTab(self.eventData)
end

function ParamColor:ProcessModelColorGrayFlag(b)
  if self.componentId ~= "Model" then
    return
  end
  local component, property
  self.objId = GetInst("ParamsManager"):GetObjId()
  local SceneProject = GetInst("SceneProjectMgr"):GetCurProject()
  local sceneNode = SceneProject:GetNodeByInstanceId(self.objId)
  if sceneNode then
    component = sceneNode:GetComponentByName(self.componentId)
    if component then
      property = component:GetProperty(self.id)
      if property then
        local modelObj = property:GetInstanceComponent()
        if modelObj and modelObj.SetPureColorFlag then
          return modelObj:SetPureColorFlag(b)
        end
      end
    end
  end
end

function ParamColor:RefreshPureColorForModel(value)
  if self.componentId == "Model" then
    local flag = true
    if value and value.r and value.g and value.b and value.r == 255 and value.g == 255 and value.b == 255 then
      flag = false
    end
    local pureColorScirptNode = GetInst("ParamsManager"):GetParam("Model", "pureColor")
    if pureColorScirptNode and pureColorScirptNode.RefreshAttribute then
      pureColorScirptNode:RefreshAttribute(flag)
    end
  end
end
