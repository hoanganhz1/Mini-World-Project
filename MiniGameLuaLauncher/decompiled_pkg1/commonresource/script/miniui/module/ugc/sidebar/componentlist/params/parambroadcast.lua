local ParamBroadcast = ClassEx("ParamBroadcast", ClassList.ParamBase)
local paramLayer = _G.ParamTypeDef.paramLayer
local ParamsManager = GetInst("ParamsManager")

function ParamBroadcast:Init(params)
  self.value = self:GetValue()
  self.openSelector = false
  self:CreateUI()
end

function ParamBroadcast:CreateUI()
  self.uiNode = UIPackage:createObject("ugc_resourcesidebar", "broadcast_param")
  self.title = self.uiNode:getChild("title")
  self.editBtn = self.uiNode:getChild("select")
  self.questionBtn = self.uiNode:getChild("questionBtn")
  self.name = self.uiNode:getChild("name")
  if self.value and self.value ~= "" then
    local msg = GetInst("VCCustomMsgMgr"):GetMsgById(self.value)
    local name = msg and msg.name or GetS(33021)
    self.name:setText(name)
    if msg and msg.name then
      self.name:setColor({
        r = 44,
        g = 44,
        b = 44
      })
    else
      self.name:setColor({
        r = 136,
        g = 136,
        b = 136
      })
    end
  end
  self._msgHandler = GetInst("SceneEditorMsgHandler")
  self.eventData = self:GetEvents()
  self._msgHandler:regByEventTab(self.eventData)
  self:RegisterUIEvent()
  ClassList.ParamBase.CreateUI(self)
end

function ParamBroadcast:RefreshValue()
  if self.name then
    if self.value and self.value ~= "" then
      local msg = GetInst("VCCustomMsgMgr"):GetMsgById(self.value)
      local name = msg and msg.name or GetS(33021)
      self.name:setText(name)
      if msg and msg.name then
        self.name:setColor({
          r = 44,
          g = 44,
          b = 44
        })
      else
        self.name:setColor({
          r = 136,
          g = 136,
          b = 136
        })
      end
    else
      self.name:setText(GetS(33021))
      self.name:setColor({
        r = 136,
        g = 136,
        b = 136
      })
    end
  end
end

function ParamBroadcast:RefreshStatus()
  self:RefreshValue()
end

function ParamBroadcast:OnValueChanged(value)
  local msg_table = GetInst("VCCustomMsgMgr"):GetMsgList()
  local msgIsValid = false
  for index, msg in ipairs(msg_table) do
    if value == msg.id then
      msgIsValid = true
      break
    end
  end
  if not msgIsValid then
    self.value = nil
    self:SetComponentNilValue()
  else
    self.value = value
  end
  self:RefreshValue()
end

function ParamBroadcast:onSelectBoardcast(value)
  self.value = value
  self:PreviewComponentValue(value, self.config.ItemKey)
end

function ParamBroadcast:onSelectEnd()
  self.openSelector = false
  self:CreateModifyPropertyCmd(self.value)
end

function ParamBroadcast:clickEditBtn(obj, context)
  if self._msgHandler then
    self.openSelector = true
    self._msgHandler:dispatcher(SceneEditorUIDef.common.Open_Selector_View, {
      obj = self.objId,
      value = self.value,
      selectCfg = ComponentSelectorCfg.SelectorCfg.BROADCAST
    })
  end
end

function ParamBroadcast:RegisterUIEvent()
  self.editBtnClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.editBtn, UIEventType_Click, function(obj, context)
    if self.clickEditBtn then
      self:clickEditBtn(obj, context)
    end
  end)
end

function ParamBroadcast:UnRegisterUIEvent()
  if self.editBtnClick then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.editBtn, self.editBtnClick)
    self.editBtnClick = nil
  end
end

function ParamBroadcast:GetEvents()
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
      self:onSelectBoardcast(param.value)
    end,
    [SceneEditorUIDef.common.OnDeleted_Selector_Item] = function(eventName, param)
      if not self.openSelector or not param then
        return
      end
      if self.value == param.id then
        self:onSelectBoardcast(nil)
      end
    end
  }
  return events
end

function ParamBroadcast:OnRemove()
  self:UnRegisterUIEvent()
  self._msgHandler:unregByEventTab(self.eventData)
end
