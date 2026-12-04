local SettingItemShowHide = ClassEx("SettingItemShowHide", ClassList.SettingItemBase)

function SettingItemShowHide:Init(param)
  if not self._inited then
    self._inited = true
    self:InitView()
    self.msgHandler = GetInst("UgcMsgHandler"):GetGameSetting()
    self._EventList = self:EventTab()
    self.msgHandler:regByEventTab(self._EventList)
  end
  self:Refresh()
end

function SettingItemShowHide:InitView()
  if self.root then
    self.widgets = {}
    self.widgets.shrinkBtn = self.root:getChild("shrinkBtn")
    self.widgets.title = self.root:getChild("title")
    self.widgets.list = self.root:getChild("list")
    GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.shrinkBtn, UIEventType_Click, function(obj, context)
      if self.OnShrinkBtnClick then
        self:OnShrinkBtnClick(obj, context)
      end
    end)
    self:RefreshComponentList(self.widgets.list, self.config, self.param)
    self:DealShrink(self.config.bShrink)
    if self.config.id == "GameQuickSetExp" then
      self:DealShrink(true)
      self.widgets.shrinkBtn:setSelected(true)
    end
  end
end

function SettingItemShowHide:Refresh()
  if self.config then
    self.widgets.title:setText(self.config.text or "")
    self:RefreshComponentList(self.widgets.list, self.config, self.param)
    self:DealShrink(self.config.bShrink)
    if self.config.id == "GameQuickSetExp" then
      self:DealShrink(true)
      self.widgets.shrinkBtn:setSelected(true)
    end
  end
end

function SettingItemShowHide:OnRemove()
  self.msgHandler:unregByEventTab(self._EventList)
end

function SettingItemShowHide:EventTab()
  local switch = {
    [GameBaseSettingUIDef.common.GameSetting_ExpSetQuickSet] = function()
      if self.config and self.config.id == "GameQuickSetExp" then
        local levelmin, levelmax = GetInst("GameBaseSettingUIInterface"):GetLevelMinMax()
        local expmin, expmax = GetInst("GameBaseSettingUIInterface"):GetExpMinMax()
        local expcurve = GetInst("GameBaseSettingUIInterface"):GetExpCurve()
        if self.config.setValue then
          self.config:setValue(expcurve, levelmin, levelmax, expmin, expmax)
          self.msgHandler:dispatcher(GameBaseSettingUIDef.common.GameSetting_RefreshBranch)
        end
      end
    end
  }
  return switch
end

function SettingItemShowHide:OnShrinkBtnClick(obj, context)
  if self.widgets.shrinkBtn and self.widgets.list then
    local isSelected = self.widgets.shrinkBtn:isSelected()
    self:DealShrink(isSelected, true)
    if self.config then
      self.config.bShrink = isSelected
    end
    if self.msgHandler then
      self.msgHandler:dispatcher(GameBaseSettingUIDef.common.GameSetting_RefreshMain)
    end
  end
end
