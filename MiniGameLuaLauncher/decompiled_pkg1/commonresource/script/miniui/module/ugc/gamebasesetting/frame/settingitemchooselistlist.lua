local SettingItemChooseListList = ClassEx("SettingItemChooseListList", ClassList.SettingItemBase)

function SettingItemChooseListList:Init(param)
  if not self._inited then
    self._inited = true
    self:InitView()
  end
  self:Refresh()
end

function SettingItemChooseListList:InitView()
  if self.root then
    self.widgets = {}
    self.widgets.title = self.root:getChild("title")
    self.widgets.list = self.root:getChild("list")
    self.widgets.comboBox = self.root:getChild("comboBox")
    GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.comboBox, UIEventType_Click, function(obj, context)
      self:OnShowDropdown()
    end)
    self.controller = self.root:getController("c1")
    if self.controller and self.config and nil ~= self.config.margins then
      self.controller:setSelectedIndex(self.config.margins and 0 or 1)
    else
      self.controller:setSelectedIndex(0)
    end
  end
end

function SettingItemChooseListList:Refresh()
  if self.config then
    self.widgets.title:setText(self.config.text or "")
    self:RefreshComponentList(self.widgets.list, self.config, self.param)
    self:DealShrink(false)
    if self.widgets.comboBox and self.config.getValue and self.config.optionNames then
      local curvalue = self.config:getValue(self.param)
      local title = self.widgets.comboBox:getChild("title")
      if title then
        title:setText(self.config.optionNames[curvalue.ix])
      end
    end
    if self.controller and self.config and nil ~= self.config.margins then
      self.controller:setSelectedIndex(self.config.margins and 0 or 1)
    else
      self.controller:setSelectedIndex(0)
    end
  end
end

function SettingItemChooseListList:OnShowDropdown()
  if self.widgets.comboBox then
    local list = {}
    if self.config.checkoptionIds then
      self.config:checkoptionIds(self.param)
    end
    for i = 1, #self.config.optionNames do
      table.insert(list, {
        text = self.config.optionNames[i]
      })
    end
    GetInst("GameBaseSettingUIInterface"):ShowCombobox(self.widgets.comboBox, list, self, self.OnTypeChanged)
  end
end

function SettingItemChooseListList:OnTypeChanged(index)
  local ret = self.config:setValue({ix = index}, self.param)
  if ret then
    if ret == 1 then
      if self.config.id == GameBaseSettingUtils.RuleId.GamePlayerLimitType then
        ShowGameTipsWithoutFilter(GetS(34267), 3)
        return
      end
    elseif ret == 2 and self.config.id == GameBaseSettingUtils.RuleId.GamePlayerLimitType then
      ShowGameTipsWithoutFilter(GetS(34270), 3)
      return
    end
  end
  local title = self.widgets.comboBox:getChild("title")
  if title then
    title:setText(self.config.optionNames[index])
  end
  if self.config.id == "GMRULE_STARTMODE" or self.config.id == "GamePlayerLimitType" or self.config.id == "LEVEL_MODE_ISOPEN" then
    GetInst("UgcMsgHandler"):GetGameSetting():dispatcher(GameBaseSettingUIDef.common.GameSetting_RefreshMain)
  end
  if self.config.id == GameBaseSettingUtils.RuleId.GameRankScope or self.config.id == GameBaseSettingUtils.RuleId.GameRankClassify or self.config.id == GameBaseSettingUtils.RuleId.GameRankConent then
    GetInst("UgcMsgHandler"):GetGameSetting():dispatcher(GameBaseSettingUIDef.common.GameSetting_RefreshBranch)
  end
end
