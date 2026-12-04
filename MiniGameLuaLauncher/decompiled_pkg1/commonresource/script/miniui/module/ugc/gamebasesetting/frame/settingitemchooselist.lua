local SettingItemChooseList = ClassEx("SettingItemChooseList", ClassList.SettingItemBase)

function SettingItemChooseList:Init(param)
  if not self._inited then
    self._inited = true
    self:InitView()
  end
  self:Refresh()
end

function SettingItemChooseList:InitView()
  if self.root then
    self.widgets = {}
    self.widgets.title = self.root:getChild("title")
    self.widgets.comboBox = self.root:getChild("comboBox")
    GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.comboBox, UIEventType_Click, function(obj, context)
      if self.chaPosY and self.chaPosY > 5 then
        return
      end
      self:OnShowDropdown()
    end)
    self.comboBoxTouchBegin = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.comboBox, UIEventType_TouchBegin, function(obj, context)
      context:captureTouch()
      self.cur_pos = context:getInput():getPosition()
      self.chaPosY = 0
    end)
    self.comboBoxTouchEnd = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.comboBox, UIEventType_Changed, function(obj, context)
      self.cur_pos = context:getInput():getPosition()
      self.chaPosY = self.chaPosY + math.abs(self.cur_pos.y - self.start_pos.y)
    end)
  end
end

function SettingItemChooseList:Refresh()
  if self.root and self.config then
    if self.widgets.title then
      self.widgets.title:setText(self.config.text or "")
    end
    if self.config.checkoptionIds then
      self.config:checkoptionIds(self.param)
    end
    if self.widgets.comboBox and self.config.getValue and self.config.optionNames then
      local curvalue = self.config:getValue(self.param)
      local title = self.widgets.comboBox:getChild("title")
      if title then
        title:setText(self.config.optionNames[curvalue.ix])
      end
    end
  end
end

function SettingItemChooseList:OnShowDropdown()
  if self.widgets.comboBox then
    local list = {}
    if self.config.checkoptionIds then
      self.config:checkoptionIds(self.param)
    end
    for i = 1, #self.config.optionNames do
      local param = {
        text = self.config.optionNames[i]
      }
      if self.config.ruleid == GameBaseSettingUtils.RuleId.GameRankConent and i == #self.config.optionNames then
        param.controllerName = "camera"
        if self.config:checkSpcData(self.param) then
          param.selectedIndex = 2
        else
          param.selectedIndex = 1
        end
        param.obj = self
        
        function param.callback(obj, index)
          local ret = self.config:setValue({ix = index}, self.param)
          if ret and ret == 1 then
            return
          end
          self.msgHandler:dispatcher(GameBaseSettingUIDef.common.GameSetting_SwitchToBranch, {
            detailView = self.config.detailViews[4],
            param = {
              teamid = self.param.teamid,
              idx = self.param.ix
            }
          })
        end
        
        table.insert(list, param)
      else
        table.insert(list, param)
      end
    end
    GetInst("GameBaseSettingUIInterface"):ShowCombobox(self.widgets.comboBox, list, self, self.OnTypeChanged)
  end
end

function SettingItemChooseList:OnTypeChanged(index)
  local ret = self.config:setValue({ix = index}, self.param)
  if ret and ret == 1 then
    return
  end
  local title = self.widgets.comboBox:getChild("title")
  if title then
    title:setText(self.config.optionNames[index])
  end
  if self.config.ruleid == GameBaseSettingUtils.RuleId.GameRankConent and index == #self.config.optionNames and not self.config:checkSpcData(self.param) then
    self.msgHandler:dispatcher(GameBaseSettingUIDef.common.GameSetting_SwitchToBranch, {
      detailView = self.config.detailViews[4],
      param = {
        teamid = self.param.teamid,
        idx = self.param.ix
      }
    })
    return
  end
  if self.config.ruleid == GameBaseSettingUtils.RuleId.GameDescShow then
    self.msgHandler:dispatcher(GameBaseSettingUIDef.common.GameSetting_RefreshBranch)
  end
  if self.config.id == "GameExpCurve" then
    self.msgHandler:dispatcher(GameBaseSettingUIDef.common.GameSetting_ExpSetQuickSet)
  end
end
