local ParamButton = ClassEx("ParamButton", ClassList.ParamBase)
local paramLayer = _G.ParamTypeDef.paramLayer
local ParamsManager = GetInst("ParamsManager")

function ParamButton:Init(params)
  self.isRunAction = false
  self:CreateUI()
end

function ParamButton:CreateUI()
  self.uiNode = UIPackage:createObject("ugc_resourcesidebar", "button_param")
  self.preview = self.uiNode:getChild("preview")
  self.stopAction = self.uiNode:getChild("stopAction")
  self.controller = self.uiNode:getController("status")
  self:UpdateActionStatus()
  self.uiNode:addEventListener(UIEventType_Click, function(context)
    if self.isRunAction then
      GetInst("SceneTreeInterface"):OpenSelectEffect()
      self._msgHandler:dispatcher(SceneEditorUIDef.common.Preview_Notify_Stop_Action)
    else
      local property = self:GetSceneNodeProperty()
      if property then
        local component = property:GetInstanceComponent()
        if component and component.Preview then
          component:Preview(self.config.arrayIdx)
          GetInst("SceneTreeInterface"):CloseSelectEffect()
          self.isRunAction = true
          self:UpdateActionStatus()
        end
      end
    end
  end)
  self._msgHandler = GetInst("SceneEditorMsgHandler")
  self.eventData = self:GetEvents()
  self._msgHandler:regByEventTab(self.eventData)
  self:RegisterUIEvent()
  ClassList.ParamBase.CreateUI(self)
end

function ParamButton:UpdateActionStatus()
  if self.isRunAction then
    self.controller:setSelectedIndex(1)
  else
    self.controller:setSelectedIndex(0)
  end
end

function ParamButton:RegisterUIEvent()
end

function ParamButton:UnRegisterUIEvent()
end

function ParamButton:OnRemove()
  self:UnRegisterUIEvent()
  self.curIndex = nil
  self._msgHandler:unregByEventTab(self.eventData)
end

function ParamButton:GetEvents()
  local events = {
    [SceneEditorUIDef.common.Preview_Notify_Stop_Action] = function(eventName, param)
      self.isRunAction = false
      self:UpdateActionStatus()
    end
  }
  return events
end
