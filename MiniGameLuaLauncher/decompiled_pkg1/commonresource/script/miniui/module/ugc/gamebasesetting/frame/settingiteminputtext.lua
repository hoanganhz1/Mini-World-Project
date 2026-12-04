local SettingItemInputText = ClassEx("SettingItemInputText", ClassList.SettingItemBase)

function SettingItemInputText:Init(param)
  if not self._inited then
    self._inited = true
    self:InitView()
    self.msgHandler = GetInst("UgcMsgHandler"):GetGameSetting()
  end
  self:Refresh()
end

function SettingItemInputText:InitView()
  if self.root then
    self.widgets = {}
    self.widgets.input = self.root:getChild("input")
    self.keyGainFocus = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.input, UIEventType_GainFocus, function(obj, context)
      self:onGainFocus(context)
    end)
    self.keyLostFocus = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.input, UIEventType_LostFocus, function(obj, context)
      self:onLostFocus(context)
    end)
  end
end

function SettingItemInputText:OnRemove()
  if self.keyGainFocus then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.input, self.keyGainFocus)
    self.keyGainFocus = nil
  end
  if self.keyLostFocus then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.input, self.keyLostFocus)
    self.keyLostFocus = nil
  end
end

function SettingItemInputText:Refresh()
  if self.root and self.config then
    if self.config.ruleid == "GameDescInputText" then
      local value = self.config:getValue(self.param)
      if value then
        self.widgets.input:setText(value)
        self.widgets.input:setColor(self.param.enabletxt and {
          r = 0,
          g = 0,
          b = 0
        } or {
          r = 255,
          g = 255,
          b = 255
        })
      end
    else
      local value = self.config:getValue()
      if value then
        self.widgets.input:setText(value)
        self.widgets.input:setColor(self.param.enabletxt and {
          r = 0,
          g = 0,
          b = 0
        } or {
          r = 255,
          g = 255,
          b = 255
        })
      end
    end
  end
end

function SettingItemInputText:onGainFocus()
  self.lastText = self.widgets.input:getText()
end

function SettingItemInputText:onLostFocus()
  if AdvancedCreationPlayInputDisabled("") then
    if self.lastText then
      self.widgets.input:setText(self.lastText)
    end
    return
  end
  local msg = self.widgets.input:getText()
  if self.config.ruleid == "GameDescInputText" then
    msg = DefMgr:filterString(msg, false)
  else
    msg = DefMgr:filterString(msg)
  end
  self.widgets.input:setText(msg)
  if self.config.ruleid == "GameDescInputText" then
    self.widgets.input:setText(msg)
    self.config:setValue(msg, self.param)
  else
    self.config:setValue(self.widgets.input:getText())
  end
end
