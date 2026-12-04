local SettingItemRename = ClassEx("SettingItemRename", ClassList.SettingItemBase)

function SettingItemRename:Init(param)
  if not self._inited then
    self._inited = true
    self:InitView()
  end
  self.msgHandler = GetInst("UgcMsgHandler"):GetGameSetting()
  self._EventList = self:EventTab()
  self.msgHandler:regByEventTab(self._EventList)
  self:Refresh()
end

function SettingItemRename:InitView()
  if self.root then
    self.widgets = {}
    self.widgets.input = self.root:getChild("input")
    self.widgets.title = self.root:getChild("title")
    self.widgets.editBtn = self.root:getChild("editBtn")
    self.keyGainFocus = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.input, UIEventType_GainFocus, function(obj, context)
      self:onGainFocus(context)
    end)
    self.keyLostFocus = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.input, UIEventType_LostFocus, function(obj, context)
      self:onLostFocus(context)
    end)
    self.btnhandle = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.editBtn, UIEventType_Click, function(obj, context)
      self:OnEditName(obj, context)
    end)
  end
end

function SettingItemRename:OnRemove()
  if self.keyGainFocus then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.input, self.keyGainFocus)
    self.keyGainFocus = nil
  end
  if self.keyLostFocus then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.input, self.keyLostFocus)
    self.keyLostFocus = nil
  end
  if self.btnhandle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.editBtn, self.btnhandle)
    self.btnhandle = nil
  end
  self.msgHandler:unregByEventTab(self._EventList)
end

function SettingItemRename:EventTab()
  local switch = {
    [GameBaseSettingUIDef.common.SKY_CHANGE_TEMPLATE] = function(eventName, param)
      if self.config and self.config.refreshForSkyTemplate then
        self:Refresh()
      end
    end,
    [GameBaseSettingUIDef.common.POSTPROCESS_CHANGE_TEMPLATE] = function(eventName, param)
      if self.config and self.config.refreshForPostProcessTemplate then
        self:Refresh()
      end
    end
  }
  return switch
end

function SettingItemRename:Refresh()
  if self.root and self.config then
    if self.config.ruleid == "GameDescInputText" then
      local value = self.config:getValue(self.param)
      if value then
        self.widgets.input:setText(value)
        self.widgets.input:setColor(self.param.enableimg and {
          r = 0,
          g = 0,
          b = 0
        } or {
          r = 255,
          g = 255,
          b = 255
        })
      end
    elseif self.config.ruleid == "GameTeamName" then
      self.widgets.title:setText(self.config.text)
      local value = self.config:getValue(self.param.teamid) or ""
      self.widgets.input:setText(value)
    elseif self.config.ruleid == GameBaseSettingUtils.RuleId.GameRankName then
      self.widgets.title:setText(self.config.text)
      local value = self.config:getValue(self.param.ix) or ""
      self.widgets.input:setText(value)
    else
      self.widgets.title:setText(self.config.text)
      local value = self.config:getValue() or ""
      self.widgets.input:setText(value)
    end
  end
end

function SettingItemRename:onGainFocus()
  self.lastText = self.widgets.input:getText()
end

function SettingItemRename:onLostFocus()
  if AdvancedCreationPlayInputDisabled("") then
    if self.lastText then
      self.widgets.input:setText(self.lastText)
    end
    return
  end
  local msg = DefMgr:filterString(self.widgets.input:getText())
  self.widgets.input:setText(msg)
  if self.config.ruleid == "GameDescInputText" then
    local msg = DefMgr:filterString(self.widgets.input:getText())
    self.widgets.input:setText(msg)
    self.config:setValue(msg, self.param)
  elseif self.config.ruleid == "GameTeamName" then
    local msg = DefMgr:filterString(self.widgets.input:getText(), false)
    self.widgets.input:setText(msg)
    self.config:setValue(msg, self.param.teamid)
  elseif self.config.ruleid == GameBaseSettingUtils.RuleId.GameRankName then
    local msg = DefMgr:filterString(self.widgets.input:getText())
    self.widgets.input:setText(msg)
    self.config:setValue(msg, self.param.ix)
  else
    local msg = DefMgr:filterString(self.widgets.input:getText())
    self.widgets.input:setText(msg)
    self.config:setValue(msg)
  end
  if self.config.refreshForSkyTemplate then
    self.msgHandler:dispatcher(GameBaseSettingUIDef.common.SKY_PARAM_CHANGE)
  elseif self.config.refreshForPostProcessTemplate then
    self.msgHandler:dispatcher(GameBaseSettingUIDef.common.POSTPROCESS_PARAM_CHANGE)
  end
end

function SettingItemRename:OnEditName()
  if self.widgets.input then
    self.widgets.input:setFocus(true)
  end
end
