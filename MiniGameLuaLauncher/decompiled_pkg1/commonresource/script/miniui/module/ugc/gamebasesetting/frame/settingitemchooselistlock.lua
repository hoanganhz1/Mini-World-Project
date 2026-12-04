local SettingItemChooseListLock = ClassEx("SettingItemChooseListLock", ClassList.SettingItemBase)

function SettingItemChooseListLock:Init(param)
  if not self._inited then
    self._inited = true
    self:InitView()
  end
  self.cameraAngleCustomOptionIds = 106
  self.cameraAngleCustomLockOptionIds = 88
  self:Refresh()
end

function SettingItemChooseListLock:InitView()
  if self.root then
    self.widgets = {}
    self.widgets.title = self.root:getChild("title")
    self.widgets.comboBox = self.root:getChild("comboBox")
    GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.comboBox, UIEventType_Click, function(obj, context)
      self:OnShowDropdown()
    end)
    self.widgets.lockCheck = self.root:getChild("buttonLock")
    GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.lockCheck, UIEventType_click, function(obj, context)
      self:OnLockBtnClicked(obj, context)
    end)
  end
end

function SettingItemChooseListLock:Refresh()
  self.widgets.title:setText(self.config.text or "")
  if self.widgets.comboBox and self.config.getValue and self.config.optionNames then
    local curvalue = self.config:getValue(self.param)
    local title = self.widgets.comboBox:getChild("title")
    if title then
      title:setText(self.config.optionNames[curvalue.ix])
    end
    local isLock = false
    if self.config.getlock then
      isLock = self.config:getlock()
    end
    if self.widgets.lockCheck then
      self.widgets.lockCheck:setSelected(isLock)
    end
  end
end

function SettingItemChooseListLock:OnShowDropdown()
  if self.widgets.comboBox then
    local list = {}
    for i = 1, #self.config.optionNames do
      local param = {
        text = self.config.optionNames[i]
      }
      if i <= #self.config.optionIds and (self.cameraAngleCustomOptionIds == self.config.optionIds[i] or self.cameraAngleCustomLockOptionIds == self.config.optionIds[i]) then
        param.controllerName = "camera"
        if self:IsNewCustomCameraAngle() then
          param.selectedIndex = 1
          param.text = "+" .. param.text
        else
          param.selectedIndex = 2
          param.obj = self
          param.callback = self.EditCameraAngleCustom
        end
      end
      table.insert(list, param)
    end
    GetInst("GameBaseSettingUIInterface"):ShowCombobox(self.widgets.comboBox, list, self, self.OnTypeChanged)
  end
end

function SettingItemChooseListLock:MenulistItemRender(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GButton")
  local index = idx + 1
  if item and self.config and self.config.optionNames and self.config.optionNames[index] then
    local text = self.config.optionNames[index]
    item:setTitle("ceshi itemrenderer")
  end
end

function SettingItemChooseListLock:OnTypeChanged(index)
  local title = self.widgets.comboBox:getChild("title")
  if title then
    title:setText(self.config.optionNames[index])
  end
  self:UpdateSelectedOption(index)
  if self.config and self.config.ruleid and self.config.ruleid == GMRULE_CAMERA and self.config.optionIds and (self.config.optionIds[index] == self.cameraAngleCustomOptionIds or self.config.optionIds[index] == self.cameraAngleCustomLockOptionIds) and self:IsNewCustomCameraAngle() then
    self:EditCameraAngleCustom()
  end
end

function SettingItemChooseListLock:EditCameraAngleCustom()
  if self.widgets.lockCheck then
    self.widgets.lockCheck:setSelected(true)
  end
  if self.config and self.config.ruleid and self.config.ruleid == GMRULE_CAMERA then
    local mainFrame = GetInst("MiniUIManager"):GetCtrl("SceneEditorMainframe")
    if mainFrame then
      mainFrame:ChangeGameType(SceneEditorUIDef.GAME_TYPE.CREATE)
    end
    CameraFrameShowForUGCCameraSetting()
  end
end

function SettingItemChooseListLock:UpdateSelectedOption(index)
  if self.config and self.config.setValue then
    self.config:setValue({ix = index})
  end
  local title = self.widgets.comboBox:getChild("title")
  if title then
    title:setText(self.config.optionNames[index])
  end
end

function SettingItemChooseListLock:IsNewCustomCameraAngle()
  if not CurWorld then
    return true
  end
  local config_saved = CurWorld:getCustomCameraConfig()
  if config_saved and CCG_SYSTEM_DEFAULT == config_saved:getOption(CAMERA_OPTION_INDEX_CONFIG_SET) then
    return true
  end
  return false
end

function SettingItemChooseListLock:OnLockBtnClicked(obj, context)
  local isSelected = self.widgets.lockCheck:isSelected()
  if self.config and self.config.setlock then
    self.config:setlock(isSelected)
  end
end
