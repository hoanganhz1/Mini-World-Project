local SettingItemChooseListContentText = ClassEx("SettingItemChooseListContentText", ClassList.SettingItemBase)

function SettingItemChooseListContentText:Init(param)
  if not self._inited then
    self._inited = true
    self:InitView()
  end
  self:Refresh()
end

function SettingItemChooseListContentText:InitView()
  if self.root then
    self.widgets = {}
    self.widgets.title = self.root:getChild("title")
    self.widgets.comboBox = self.root:getChild("comboBox")
    self.widgets.contentText = self.root:getChild("content")
    self.widgets.linkBtn = self.root:getChild("linkBtn")
    self.widgets.list = self.root:getChild("childlist")
    GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.comboBox, UIEventType_Click, function(obj, context)
      if self.chaPosY and self.chaPosY > 5 then
        return
      end
      if self.config and self.config.checkIsUpdate and self.config:checkIsUpdate() then
        ShowGameTips(GetS(301128))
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
    GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.linkBtn, UIEventType_Click, function(obj, context)
      self:OnLinkBtnClick()
    end)
  end
end

function SettingItemChooseListContentText:Refresh()
  if self.root and self.config then
    if self.config.configData then
      self.config:configData()
    end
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
      if self.config and self.config.checkIsUpdate then
        if self.config:checkIsUpdate() then
          self.widgets.comboBox:setAlpha(0.6)
        else
          self.widgets.comboBox:setAlpha(1)
        end
      end
    end
    if self.widgets.contentText and self.config.getValue and self.config.optionDes then
      local curvalue = self.config:getValue(self.param)
      self.widgets.contentText:setText(GenerateUBBStr(self.config.optionDes[curvalue.ix]))
    end
    if self.widgets.linkBtn then
      self.widgets.linkBtn:setVisible(false)
      if self.config.optionLinkUrl and self.config.getValue then
        local curvalue = self.config:getValue(self.param)
        if self.config.optionLinkUrl[curvalue.ix] then
          self.widgets.linkBtn:setVisible(true)
        end
      end
    end
    self:RefreshComponentList(self.widgets.list, self.config, self.param, self.navigation)
  end
end

function SettingItemChooseListContentText:OnShowDropdown()
  if self.widgets.comboBox then
    local list = {}
    if self.config.checkoptionIds then
      self.config:checkoptionIds(self.param)
    end
    for i = 1, #self.config.optionNames do
      local param = {
        text = self.config.optionNames[i]
      }
      table.insert(list, param)
    end
    GetInst("GameBaseSettingUIInterface"):ShowCombobox(self.widgets.comboBox, list, self, self.OnTypeChanged)
  end
end

function SettingItemChooseListContentText:OnTypeChanged(index)
  local ret = self.config:setValue({ix = index}, self.param)
  if ret and ret == 1 then
    return
  end
  local title = self.widgets.comboBox:getChild("title")
  if title then
    title:setText(self.config.optionNames[index])
  end
  if self.widgets.contentText and self.config.getValue and self.config.optionDes then
    local curvalue = self.config:getValue(self.param)
    self.widgets.contentText:setText(GenerateUBBStr(self.config.optionDes[curvalue.ix]))
  end
  if self.widgets.linkBtn then
    self.widgets.linkBtn:setVisible(false)
    if self.config.optionLinkUrl and self.config.getValue then
      local curvalue = self.config:getValue(self.param)
      if self.config.optionLinkUrl[curvalue.ix] then
        self.widgets.linkBtn:setVisible(true)
      end
    end
  end
  self:Refresh()
end

function SettingItemChooseListContentText:OnLinkBtnClick()
  if self.config and self.config.linkBtnCallback then
    self.config:linkBtnCallback(self.param.ix)
  end
end
