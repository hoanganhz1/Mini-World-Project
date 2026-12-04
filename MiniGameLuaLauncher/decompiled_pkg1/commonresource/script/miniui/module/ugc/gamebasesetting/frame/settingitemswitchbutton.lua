local SettingItemSwitchButton = ClassEx("SettingItemSwitchButton", ClassList.SettingItemBase)

function SettingItemSwitchButton:Init(param)
  if not self._inited then
    self._inited = true
    self:InitView()
  end
  self:Refresh()
end

function SettingItemSwitchButton:InitView()
  self.isopen = true
  if self.root then
    self.widgets = {}
    self.widgets.title = self.root:getChild("title")
    self.widgets.switch = self.root:getChild("switch")
    self:OnRemove()
    self.addhandle = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.switch, UIEventType_Click, function(obj, context)
      self:OnSwitchClick()
    end)
  end
end

function SettingItemSwitchButton:OnRemove()
  if self.addhandle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.switch, self.addhandle)
    self.addhandle = nil
  end
end

function SettingItemSwitchButton:Refresh()
  if self.config then
    self.widgets.title:setText(self.config.text or "")
    if self.config.id == GameBaseSettingUtils.RuleId.GameRankSelfShow then
      self.isopen = self.config:getValue(self.param)
    else
      self.isopen = self.config:getValue(self.param.teamid)
    end
    self.widgets.switch:setSelected(self.isopen)
    if self.config.ruleid == "cloudMapSwitch" and self.isopen then
      self.widgets.title:setColor({
        r = 142,
        g = 142,
        b = 142
      })
    end
    if self.config.id == GameBaseSettingUtils.RuleId.GameRuleMidwayJoin and self.parent and self.parent.config and self.parent.config.id == "GMRULE_STARTMODE" then
      local value = self.parent.config:getValue()
      if value.ix == 3 then
        self.widgets.title:setColor({
          r = 142,
          g = 142,
          b = 142
        })
      else
        self.widgets.title:setColor({
          r = 44,
          g = 44,
          b = 44
        })
      end
    end
  end
end

function SettingItemSwitchButton:OnSwitchClick()
  if self.config.ruleid == "cloudMapSwitch" then
    if self.isopen then
      self.widgets.switch:setSelected(true)
    else
      self.widgets.switch:setSelected(false)
      GetInst("GameBaseSettingUIInterface"):ShowMessageBox(GetS(301074), self, function()
        self.isopen = not self.isopen
        local ret = self.config:setValue(self.isopen, self.param.teamid)
        self.widgets.switch:setSelected(true)
        self.widgets.title:setColor({
          r = 110,
          g = 110,
          b = 110
        })
      end)
    end
    return
  end
  if (self.config.id == GameBaseSettingUtils.RuleId.PlayerPhysType or self.config.id == GameBaseSettingUtils.RuleId.PlayerCollision) and self.config.checkCanSetValue then
    local ret = self.config:checkCanSetValue(not self.isopen)
    if not ret then
      self.widgets.switch:setSelected(self.isopen)
      return
    end
  end
  self.isopen = not self.isopen
  local ret = 0
  if self.config.id == GameBaseSettingUtils.RuleId.GameRankSelfShow then
    ret = self.config:setValue(self.isopen, self.param)
  else
    ret = self.config:setValue(self.isopen, self.param.teamid)
  end
  if ret and ret == 1 and self.config.id == GameBaseSettingUtils.RuleId.GameRuleMidwayJoin then
    self:Refresh()
    ShowGameTips(GetS(34273))
  end
end
