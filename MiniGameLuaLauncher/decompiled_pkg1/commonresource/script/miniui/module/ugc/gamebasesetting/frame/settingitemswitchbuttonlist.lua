local SettingItemSwitchButtonList = ClassEx("SettingItemSwitchButtonList", ClassList.SettingItemBase)

function SettingItemSwitchButtonList:Init(param)
  if not self._inited then
    self._inited = true
    self:InitView()
    self.msgHandler = GetInst("UgcMsgHandler"):GetGameSetting()
    self._EventList = self:EventTab()
    self.msgHandler:regByEventTab(self._EventList)
  end
  self:Refresh()
end

function SettingItemSwitchButtonList:InitView()
  self.isopen = true
  if self.root then
    self.widgets = {}
    self.widgets.switch = self.root:getChild("switch")
    self.widgets.shrinkBtn = self.root:getChild("shrinkBtn")
    self.widgets.title = self.root:getChild("title")
    self.widgets.list = self.root:getChild("list")
    self.controller = self.root:getController("c1")
    self.buttonController = self.root:getController("cButtonState")
    self:OnRemove()
    self.addhandle = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.switch, UIEventType_Click, function(obj, context)
      self:OnSwitchClick()
    end)
    self.shrinkhandle = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.shrinkBtn, UIEventType_Click, function(obj, context)
      self:OnSwitchClick()
    end)
    if self.controller and self.config and nil ~= self.config.margins then
      self.controller:setSelectedIndex(self.config.margins and 0 or 1)
    end
    local height = self.root:getHeight()
    if height < 80 then
      self.root:setHeight(80)
    end
    self:RefreshComponentList(self.widgets.list, self.config, self.param)
    self:RefreshSwitchBtn()
  end
end

function SettingItemSwitchButtonList:OnRemove()
  if self.addhandle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.switch, self.addhandle)
    self.addhandle = nil
  end
  if self.shrinkhandle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.shrinkBtn, self.addhandle)
    self.shrinkhandle = nil
  end
  self.msgHandler:unregByEventTab(self._EventList)
end

function SettingItemSwitchButtonList:EventTab()
  local switch = {
    [GameBaseSettingUIDef.common.SKY_CHANGE_TIME_NODE] = function(eventName, param)
      if self.config and self.config.refreshForChangeTime then
        self:Refresh()
      end
    end,
    [GameBaseSettingUIDef.common.SKY_CHANGE_TEMPLATE] = function(eventName, param)
      if self.config and self.config.refreshForSkyTemplate then
        self.isopen = self.config.getValue and self.config:getValue(self.param.teamid) or true
        if nil == self.isopen then
          self.isopen = true
        end
        self:Refresh()
      end
    end
  }
  return switch
end

function SettingItemSwitchButtonList:Refresh()
  if self.config then
    if self.config.useShrinkBtn then
      self.buttonController:setSelectedIndex(1)
    else
      self.buttonController:setSelectedIndex(0)
    end
    local titleText = self.config.text
    if self.config.timeText and titleText then
      local nodes = EnvSetData:GetTimeNodeTimes()
      local skyIdx = EnvSetData:GetCurSkyBoxIx()
      if nodes[skyIdx] then
        titleText = HandleString(titleText, nodes[skyIdx])
      end
    end
    self:RefreshSwitchBtn()
    self.widgets.title:setText(titleText or "")
    self:RefreshComponentList(self.widgets.list, self.config, self.param)
    self:DealShrink(not self.isopen)
    local height = self.root:getHeight()
    if height < 80 then
      self.root:setHeight(80)
    end
  end
end

function SettingItemSwitchButtonList:OnSwitchClick()
  self.isopen = not self.isopen
  self:DealShrink(not self.isopen)
  if self.config.setValue then
    local ret = self.config:setValue(self.isopen, self.param.teamid)
    if not ret or ret ~= 1 or self.config.ruleid == GMRULE_ALLOW_MIDWAYJOIN then
    end
  end
  if self.config.refreshForSkyTemplate and EnvSetData:IsSkyTemplateNotModify() then
    self.msgHandler:dispatcher(GameBaseSettingUIDef.common.SKY_PARAM_CHANGE)
  end
  if self.msgHandler then
    self.msgHandler:dispatcher(GameBaseSettingUIDef.common.GameSetting_RefreshMain)
  end
end

function SettingItemSwitchButtonList:RefreshSwitchBtn()
  if self.config.getValue then
    self.isopen = self.config:getValue(self.param.teamid)
  else
    self.isopen = true
  end
  if nil == self.isopen then
    self.isopen = true
  end
  self.widgets.switch:setSelected(self.isopen)
  self.widgets.shrinkBtn:setSelected(self.isopen)
end
