local ParamEffect = ClassEx("ParamEffect", ClassList.ParamBase)
local paramLayer = _G.ParamTypeDef.paramLayer
local ParamsManager = GetInst("ParamsManager")

function ParamEffect:Init(params)
  self.value = self:GetValue()
  self.openSelector = false
  self:CreateUI()
  self:RefreshValue(self.value)
end

function ParamEffect:CreateUI()
  self.uiNode = UIPackage:createObject("ugc_resourcesidebar", "effect_param")
  self.questionBtn = self.uiNode:getChild("questionBtn")
  self.selectBtn = self.uiNode:getChild("selector")
  self.icon = self.uiNode:getChild("icon")
  self.text = self.uiNode:getChild("value")
  self.controller = self.uiNode:getController("status")
  self._msgHandler = GetInst("SceneEditorMsgHandler")
  self.eventData = self:GetEvents()
  self._msgHandler:regByEventTab(self.eventData)
  self:RegisterUIEvent()
  ClassList.ParamBase.CreateUI(self)
end

function ParamEffect:RefreshValue(value)
  if type(value) ~= "number" then
    return
  end
  local def = DefMgr:getParticleDef(value)
  if not def then
    self.text:setText("")
    self.icon:setURL("ui://clear")
    return
  end
  self.controller:setSelectedIndex(0)
  self.text:setText(def.Name or "")
  local size = self.text:getTextSize()
  self.text:setWidth(size.width)
  GetInst("UGCCommon"):RefItemIcon(self.icon, UGCSelectorDef.selectorResource.effect, value)
end

function ParamEffect:OnValueChanged(value)
  self:RefreshValue(value)
end

function ParamEffect:SetData(value)
  if value == nil then
    return
  end
  self:CreateModifyPropertyCmd(value)
end

function ParamEffect:RegisterUIEvent()
  self.selectClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.selectBtn, UIEventType_Click, function(obj, context)
    self._msgHandler:dispatcher(SceneEditorUIDef.common.Open_Selector_View, {
      obj = GetInst("ParamsManager"):GetObjId(),
      value = self:GetValue(),
      selectCfg = ComponentSelectorCfg.SelectorCfg.EFFECT
    })
    self.openSelector = true
  end)
end

function ParamEffect:OnRemove()
  self:UnRegisterUIEvent()
  self._msgHandler:unregByEventTab(self.eventData)
end

function ParamEffect:UnRegisterUIEvent()
  if self.selectClick then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.selectBtn, self.selectClick)
    self.selectClick = nil
  end
end

function ParamEffect:GetEvents()
  local events = {
    [SceneEditorUIDef.common.OnHide_Selector_View] = function(eventName, param)
      if not self.openSelector then
        return
      end
      self.openSelector = false
      self:onSelectEnd()
    end,
    [SceneEditorUIDef.common.OnSelected_Selector_Item] = function(eventName, param)
      if not self.openSelector or not param then
        return
      end
      self:onSelectEffect(param.value)
    end
  }
  return events
end

function ParamEffect:onSelectEnd()
  self:CreateModifyPropertyCmd(self.value)
end

function ParamEffect:onSelectEffect(value)
  self.value = value
  self:PreviewComponentValue(value, self.config.ItemKey)
end
