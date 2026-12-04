local SettingItemTemplateList = ClassEx("SettingItemTemplateList", ClassList.SettingItemBase)

function SettingItemTemplateList:Init(param)
  if not self._inited then
    self._inited = true
    self:InitView()
    self.msgHandler = GetInst("UgcMsgHandler"):GetGameSetting()
    self._EventList = self:EventTab()
    self.msgHandler:regByEventTab(self._EventList)
  end
  self:Refresh()
end

function SettingItemTemplateList:InitView()
  if self.root then
    self.widgets = {}
    self.widgets.list = self.root:getChild("list")
    GetInst("MiniUIComponents"):setCallback(self.widgets.list, "GList.itemRenderer", function(comp, idx, obj)
      self:listItemRenderer(comp, idx, obj)
    end)
    self.evKeyClickItem = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.list, UIEventType_ClickItem, function(obj, context)
      self:listItemClicked()
    end)
  end
end

function SettingItemTemplateList:Refresh()
  if self.root and self.config and self.widgets.list and self.config.getValue and self.config.getItemNum then
    local num = self.config:getItemNum()
    self.widgets.list:setNumItems(num)
    local row = math.floor(num / 3)
    if row < num / 3 then
      row = row + 1
    end
    local height = 120
    local h = row * height
    if 0 < row then
      h = h + (row - 1) * self.widgets.list:getLineGap()
    end
    self.widgets.list:setHeight(h)
    local curvalue = self.config:getValue()
    if curvalue then
      self.widgets.list:setSelectedIndex(curvalue - 1)
      local item = self.widgets.list:getChildAt(curvalue - 1)
      if item and 0 < curvalue then
        self.prevClickedIdx = curvalue
        self:RefreshEditState(item, curvalue, true)
      end
    end
  end
end

function SettingItemTemplateList:OnRemove()
  if self.evKeyClickItem then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.list, self.evKeyClickItem)
    self.evKeyClickItem = nil
  end
  self.msgHandler:unregByEventTab(self._EventList)
end

function SettingItemTemplateList:EventTab()
  local switch = {
    [GameBaseSettingUIDef.common.SKY_PARAM_CHANGE] = function(eventName, param)
      if self.config.id ~= GameBaseSettingUtils.RuleId.GameSkyTemplate then
        return
      end
      self:TemplateParamChange()
    end,
    [GameBaseSettingUIDef.common.POSTPROCESS_PARAM_CHANGE] = function(eventName, param)
      if self.config.id ~= GameBaseSettingUtils.RuleId.GamePostProcessTemplate then
        return
      end
      self:TemplateParamChange()
    end,
    [GameBaseSettingUIDef.common.SKY_RESTORE_TEMPLATE] = function(eventName, param)
      if self.config.id == GameBaseSettingUtils.RuleId.GameSkyTemplate then
        self:RestoreTemplate()
      end
    end,
    [GameBaseSettingUIDef.common.POSTPROCESS_RESTORE_TEMPLATE] = function(eventName, param)
      if self.config.id == GameBaseSettingUtils.RuleId.GamePostProcessTemplate then
        self:RestoreTemplate()
      end
    end
  }
  return switch
end

function SettingItemTemplateList:listItemRenderer(comp, idx, obj)
  if self.config and self.config.getIcon and self.config.getName then
    local item = tolua.cast(obj, "miniui.GButton")
    if item then
      local iconPath = self.config:getIcon(idx + 1)
      local name = self.config:getName(idx + 1)
      if iconPath then
        item:setIcon(iconPath)
      end
      if name then
        item:setTitle(name)
      end
      if self.config.getCustom and self.config:getCustom(idx + 1) then
        self:RefreshModifyState(item, true)
      else
        self:RefreshModifyState(item, false)
      end
      if item.editKey then
        GetInst("MiniUIEventDispatcher"):removeEventListener(item, item.editKey)
        item.editKey = nil
      end
      local selectedIdx = self.widgets.list:getSelectedIndex()
      if selectedIdx == idx then
        self.prevClickedIdx = selectedIdx + 1
        self:RefreshEditState(item, idx + 1, true)
      end
      item.editBtn = item:getChild("editBtn")
      if item.editBtn then
        item.editKey = GetInst("MiniUIEventDispatcher"):addEventListener(item.editBtn, UIEventType_click, function(obj, context)
          context:stopPropagation()
          self:OnItemEditClicked(idx)
        end)
      end
    end
  end
end

function SettingItemTemplateList:listItemClicked()
  local idx = self.widgets.list:getSelectedIndex() + 1
  local item = self.widgets.list:getChildAt(idx - 1)
  if item then
    local selectedIdx = item:getController("editState"):getSelectedIndex()
    if selectedIdx == 1 then
      self:OnItemEditClicked(idx - 1)
    end
  end
  if self.prevClickedIdx then
    local item = self.widgets.list:getChildAt(self.prevClickedIdx - 1)
    if item then
      self:RefreshEditState(item, self.prevClickedIdx, false)
    end
  end
  self.prevClickedIdx = idx
  if item then
    self:RefreshEditState(item, self.prevClickedIdx, true)
  end
  self:OnItemClicked(idx)
end

function SettingItemTemplateList:OnItemClicked(idx)
  if self.config and self.config.setValue then
    self.config:setValue(idx)
  end
end

function SettingItemTemplateList:OnItemEditClicked(idx)
  if idx < 0 then
    return
  end
  if self.config.id == GameBaseSettingUtils.RuleId.GameSkyTemplate then
    local timeNodes = EnvSetData:GetTimeNodeTimes()
    local timeIdx = EnvSetData:GetCurSkyBoxIx()
    if timeNodes[timeIdx] then
      CurWorld:setGameRule(GMRULE_CURTIME, 8, timeNodes[timeIdx])
    end
  end
  self.msgHandler:dispatcher(GameBaseSettingUIDef.common.GameSetting_SwitchToBranch, {
    detailView = self.config.childView
  })
end

function SettingItemTemplateList:RestoreTemplate()
  local idx = self.widgets.list:getSelectedIndex()
  local item = self.widgets.list:getChildAt(idx)
  if item then
    self:RefreshModifyState(item, false)
  end
  if self.config.OnRestore then
    self.config:OnRestore()
  end
end

function SettingItemTemplateList:TemplateParamChange()
  if self.config.setCustom then
    self.config:setCustom()
  end
  local idx = self.widgets.list:getSelectedIndex()
  local item = self.widgets.list:getChildAt(idx)
  if item then
    self:RefreshModifyState(item, true)
  end
  local name = self.config:getName(idx + 1)
  if name then
    item:setTitle(name)
  end
end

function SettingItemTemplateList:RefreshModifyState(item, isVisible)
  if not item then
    return
  end
  local modifyIcon = item:getChild("modifyIcon")
  local modifyText = item:getChild("modifyText")
  if modifyIcon and modifyText then
    modifyIcon:setVisible(isVisible)
    modifyText:setVisible(isVisible)
  end
end

function SettingItemTemplateList:RefreshEditState(item, idx, isVisible)
  if not item then
    return
  end
  if not isVisible then
    item:getController("editState"):setSelectedIndex(0)
  elseif self.config.id == GameBaseSettingUtils.RuleId.GameSkyTemplate and EnvSetData:IsDefaultSky(idx) or self.config.id == GameBaseSettingUtils.RuleId.GamePostProcessTemplate and EnvSetData:IsDefaultPostProcess(idx) then
    item:getController("editState"):setSelectedIndex(0)
  else
    item:getController("editState"):setSelectedIndex(1)
  end
end
