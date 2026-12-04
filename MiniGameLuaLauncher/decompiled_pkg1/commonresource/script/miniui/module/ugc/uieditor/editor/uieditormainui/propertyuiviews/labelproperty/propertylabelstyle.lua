local PropertyLabelStyle = ClassEx("PropertyLabelStyle", ClassList.UIEditorBaseNode)

function PropertyLabelStyle:Init(param)
  if param.rootNode then
    self.rootNode = param.rootNode
  end
  self:InitData()
  self:InitUI()
  self:registerMsg()
end

function PropertyLabelStyle:InitData()
  self.outlineSizeBig = 4
  self.outlineSizeSmall = 1
  self.labelStatus = {
    showAll = 0,
    pack = 1,
    hideAll = 2,
    onlySwitch = 3
  }
end

function PropertyLabelStyle:Show(param)
  self.data = param.data
  self.componentType = param.componentType
  self.rootNode:setVisible(true)
  self:RefreshBaseItem()
end

function PropertyLabelStyle:Hide()
  self.rootNode:setVisible(false)
end

function PropertyLabelStyle:Remove()
  if self.gameBaseMsgHandle then
    self.gameBaseMsgHandle:unregByEventTab()
    self.gameBaseMsgHandle = nil
  end
end

function PropertyLabelStyle:InitUI()
  GetInst("UGCCommon"):SetScrollPaneAndroidParam(self.rootNode)
  self.gameBaseMsgHandle = GetInst("UgcMsgHandler"):GetGameSetting()
  local msgTab = {
    [GameBaseSettingUIDef.common.NUMBER_INPUT_RES] = function(eventName, param)
      local uiNode = param.uiNode
      uiNode:setText(tostring(param.result))
    end
  }
  self.gameBaseMsgHandle:regByEventTab(msgTab)
  self.base = self.rootNode:getChildByPath("base")
  self.baseTitle = self.base:getChild("title")
  if self.baseTitle then
    self.baseTitle:setText(GetS(587))
  end
  self.baseName = self.base:getChild("width_txt") or self.base:getChild("name_txt")
  if self.baseName then
    self.baseName:setText(GetS(961))
  end
  self.baseInputName = self.base:getChild("input_name")
  if self.baseInputName then
    self:AddEventListener(self.baseInputName, UIEventType_LostFocus, function(context)
      local text = self.baseInputName:getText()
      local clampedText = GetInst("UGCCommon"):ClampString(text)
      if clampedText ~= text then
        self.baseInputName:setText(clampedText)
      end
      local strText = ReplaceFilterString(clampedText)
      self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_name_ctl, strText)
    end)
  end
  self.baseInputTitle = self.base:getChild("input_title")
  if self.baseInputTitle then
    self:AddEventListener(self.baseInputTitle, UIEventType_LostFocus, function(context)
      local text = self.baseInputTitle:getText()
      local strText = ReplaceFilterString(text)
      if strText == "" then
        self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_txt_ctl, strText)
      elseif isAbroadEvn() then
        self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_txt_ctl, strText)
      else
        self:CheckTextInputBox(strText, {
          msgid = UIEditorMsg.UIEDITOR_MSG.set_ui_attr_txt_ctl,
          nodeid = self.data.id
        })
      end
    end)
  end
  self.baseVisible = self.base:getChild("visible")
  if self.baseVisible then
    self:AddEventListener(self.baseVisible, UIEventType_Click, function(contex)
      local visible = not self.data.attrs.visible
      self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_visible_ctl, {visible = visible})
    end)
  end
  self.baseFontSlider = self.base:getChild("front")
  GetInst("UGCCommon"):SetSliderOperateOffset(self.baseFontSlider)
  self.fontSizeText = self.baseFontSlider:getChild("value")
  self.fontSizeInput = self.baseFontSlider:getChild("inputBtn")
  if self.baseFontSlider then
    self:AddSliderEvent({
      slider = self.baseFontSlider,
      changeCB = function(context)
        local curValue = self.baseFontSlider:getValue()
        if type(curValue) ~= "number" then
          return
        end
        if curValue < self.baseFontSlider:getMin() or curValue > self.baseFontSlider:getMax() then
          return
        end
        self.fontSizeText:setText(tostring(math.floor(curValue)))
        if self.data and self.data.pComponentNode then
          self.data.pComponentNode:setFontSize(math.floor(curValue))
        end
      end,
      touchEndCB = function(context)
        local curValue = self.baseFontSlider:getValue()
        if type(curValue) ~= "number" then
          return
        end
        if curValue < self.baseFontSlider:getMin() or curValue > self.baseFontSlider:getMax() then
          return
        end
        self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_text_size_ctl, math.floor(curValue))
      end,
      inputCB = function(context)
        self:ShowNumberInputPanel({
          node = self.fontSizeText,
          minValue = 0,
          maxValue = 256,
          defaultValue = self.data.attrs.fontSize,
          customData = "fontSize"
        })
      end
    })
  end
  self.baseFontColor = self.base:getChild("color")
  local btn = self.baseFontColor:getChild("btn")
  self:AddEventListener(btn, UIEventType_Click, function(contex)
    if self.data then
      self:dispatcher(UIEditorMsg.UIEDITOR_MSG.show_colorpanel_popup, {
        componentId = self.data.id,
        color = self.data.attrs.color,
        changeEvent = UIEditorMsg.UIEDITOR_MSG.set_ui_attr_color,
        touchEndEvent = UIEditorMsg.UIEDITOR_MSG.set_ui_attr_color_ctl
      })
    end
  end)
  self.baseAlpha = self.base:getChild("alpha")
  GetInst("UGCCommon"):SetSliderOperateOffset(self.baseAlpha)
  self.alphaText = self.baseAlpha:getChild("value")
  self.alphaInput = self.baseAlpha:getChild("inputBtn")
  if self.baseAlpha then
    self:AddSliderEvent({
      slider = self.baseAlpha,
      changeCB = function(context)
        local curValue = self.baseAlpha:getValue()
        if type(curValue) ~= "number" then
          return
        end
        if curValue < self.baseAlpha:getMin() or curValue > self.baseAlpha:getMax() then
          return
        end
        self.alphaText:setText(tostring(math.floor(curValue)))
        if self.data and self.data.pComponentNode then
          self.data.pComponentNode:setAlpha(math.floor(curValue))
        end
      end,
      touchEndCB = function(context)
        local curValue = self.baseAlpha:getValue()
        if type(curValue) ~= "number" then
          return
        end
        if curValue < self.baseAlpha:getMin() or curValue > self.baseAlpha:getMax() then
          return
        end
        self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_alpha_ctl, math.floor(curValue))
      end,
      inputCB = function(context)
        self:ShowNumberInputPanel({
          node = self.alphaText,
          minValue = 0,
          maxValue = 100,
          defaultValue = self.data.attrs.alpha,
          customData = "alpha"
        })
      end
    })
  end
  self.outline = self.rootNode:getChild("outline")
  local title = self.outline:getChild("title")
  if title then
    title:setText(GetS(305020))
  end
  self.outlineSwitch = self.outline:getChild("outline")
  local switch = self.outlineSwitch:getChild("btn")
  self:AddEventListener(switch, UIEventType_Click, function(context)
    local gpos = self:GetOffsetPos(self.outlineSwitch)
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.quick_btn_show_outline_set, {pos = gpos, isRightAlign = true})
  end)
  local btn = self.outline:getChild("shrink_btn")
  self:AddEventListener(btn, UIEventType_Click, function(context)
    self:RefreshLabelStatus(self.outline, btn, self.data.attrs.enableOutline)
  end)
  self.outlineColor = self.outline:getChild("color")
  local btn = self.outlineColor:getChild("btn")
  self:AddEventListener(btn, UIEventType_Click, function(contex)
    if self.data then
      self:dispatcher(UIEditorMsg.UIEDITOR_MSG.show_colorpanel_popup, {
        componentId = self.data.id,
        color = self.data.attrs.outlineColor,
        changeEvent = UIEditorMsg.UIEDITOR_MSG.set_ui_attr_text_outline,
        touchEndEvent = UIEditorMsg.UIEDITOR_MSG.set_ui_attr_text_outline_color
      })
    end
  end)
  self.shadow = self.rootNode:getChild("shadow")
  local title = self.shadow:getChild("title")
  if title then
    title:setText(GetS(305021))
  end
  self.shadowSwitch = self.shadow:getChild("shadow")
  local switch = self.shadowSwitch:getChild("btn")
  self:AddEventListener(switch, UIEventType_Click, function(context)
    local gpos = self:GetOffsetPos(self.shadowSwitch)
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.quick_btn_show_shadow_set, {pos = gpos, isRightAlign = true})
  end)
  local btn = self.shadow:getChild("shrink_btn")
  self:AddEventListener(btn, UIEventType_Click, function(context)
    self:RefreshLabelStatus(self.shadow, btn, self.data.attrs.enableShadow)
  end)
  self.shadowColor = self.shadow:getChild("color")
  local btn = self.shadowColor:getChild("btn")
  self:AddEventListener(btn, UIEventType_Click, function(contex)
    if self.data then
      self:dispatcher(UIEditorMsg.UIEDITOR_MSG.show_colorpanel_popup, {
        componentId = self.data.id,
        color = self.data.attrs.shadowColor,
        changeEvent = UIEditorMsg.UIEDITOR_MSG.set_ui_attr_text_shadow,
        touchEndEvent = UIEditorMsg.UIEDITOR_MSG.set_ui_attr_text_shadow_color
      })
    end
  end)
  self.shadowDistance = self.shadow:getChild("distance")
  GetInst("UGCCommon"):SetSliderOperateOffset(self.shadowDistance)
  self.distanceText = self.shadowDistance:getChild("value")
  self.distanceInput = self.shadowDistance:getChild("inputBtn")
  if self.shadowDistance then
    self:AddSliderEvent({
      slider = self.shadowDistance,
      changeCB = function(context)
        local curValue = self.shadowDistance:getValue()
        if type(curValue) ~= "number" then
          return
        end
        if curValue < self.shadowDistance:getMin() or curValue > self.shadowDistance:getMax() then
          return
        end
        self.distanceText:setText(tostring(math.floor(curValue)))
        if self.data and self.data.pComponentNode then
          self.data.pComponentNode:setShadowOffset(self.data.attrs.shadowOffsetAngle, math.floor(curValue))
          self.data.pComponentNode:applyTextFormat()
        end
      end,
      touchEndCB = function(context)
        local curValue = self.shadowDistance:getValue()
        if type(curValue) ~= "number" then
          return
        end
        if curValue < self.shadowDistance:getMin() or curValue > self.shadowDistance:getMax() then
          return
        end
        self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_text_shadow_ctl, {
          enableShadow = self.data.attrs.enableShadow,
          shadowColor = self.data.attrs.shadowColor,
          shadowOffsetAngle = self.data.attrs.shadowOffsetAngle,
          shadowOffsetLength = math.floor(curValue)
        })
      end,
      inputCB = function()
        self:ShowNumberInputPanel({
          node = self.distanceText,
          minValue = 0,
          maxValue = 100,
          defaultValue = self.data.attrs.shadowOffsetLength,
          customData = "distance"
        })
      end
    })
  end
  self.shadowAngle = self.shadow:getChild("angle")
  GetInst("UGCCommon"):SetSliderOperateOffset(self.shadowAngle)
  self.angleText = self.shadowAngle:getChild("value")
  self.angleInput = self.shadowAngle:getChild("inputBtn")
  if self.shadowAngle then
    self:AddSliderEvent({
      slider = self.shadowAngle,
      changeCB = function(context)
        local curValue = self.shadowAngle:getValue()
        if type(curValue) ~= "number" then
          return
        end
        self.angleText:setText(tostring(math.floor(curValue)))
        if self.data and self.data.pComponentNode then
          self.data.pComponentNode:setShadowOffset(math.floor(curValue), self.data.attrs.shadowOffsetLength)
          self.data.pComponentNode:applyTextFormat()
        end
      end,
      touchEndCB = function(context)
        local curValue = self.shadowAngle:getValue()
        if type(curValue) ~= "number" then
          return
        end
        self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_text_shadow_ctl, {
          enableShadow = self.data.attrs.enableShadow,
          shadowColor = self.data.attrs.shadowColor,
          shadowOffsetAngle = math.floor(curValue),
          shadowOffsetLength = self.data.attrs.shadowOffsetLength
        })
      end,
      inputCB = function()
        self:ShowNumberInputPanel({
          node = self.angleText,
          minValue = 0,
          maxValue = 360,
          defaultValue = self.data.attrs.shadowOffsetAngle,
          customData = "angle"
        })
      end
    })
  end
  self.align = self.rootNode:getChild("align")
  self.horizontalBtns = {}
  self.verticalBtns = {}
  table.insert(self.horizontalBtns, self.align:getChild("left"))
  table.insert(self.horizontalBtns, self.align:getChild("horizontal_center"))
  table.insert(self.horizontalBtns, self.align:getChild("right"))
  table.insert(self.verticalBtns, self.align:getChild("top"))
  table.insert(self.verticalBtns, self.align:getChild("vertical_center"))
  table.insert(self.verticalBtns, self.align:getChild("buttom"))
  for selectIdx, btn in ipairs(self.horizontalBtns) do
    self:AddEventListener(btn, UIEventType_Click, function(context)
      self:RefreshAlignBtn(self.horizontalBtns, selectIdx)
      self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_text_align_ctl, {
        horizontal = selectIdx - 1,
        vertical = self.data.attrs.verticalAlign
      })
    end)
  end
  for selectIdx, btn in ipairs(self.verticalBtns) do
    self:AddEventListener(btn, UIEventType_Click, function(context)
      self:RefreshAlignBtn(self.verticalBtns, selectIdx)
      self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_text_align_ctl, {
        horizontal = self.data.attrs.horizontalAlign,
        vertical = selectIdx - 1
      })
    end)
  end
  local btn = self.align:getChild("shrink_btn")
  self:AddEventListener(btn, UIEventType_Click, function()
    self:RefreshAlignStatus(self.align, btn, self.data.attrs.autoSizeType)
  end)
  self.highLevel = self.rootNode:getChild("highLevel")
  local title = self.highLevel:getChild("title")
  if title then
    title:setText(GetS(589))
  end
  local nameText = self.highLevel:getChild("name_txt")
  if nameText then
    nameText:setText(GetS(100950))
  end
  self.overFlowSwitch = self.highLevel:getChild("n35")
  self:AddEventListener(self.overFlowSwitch, UIEventType_Click, function(context)
    local switch = HIDDEN_OverflowType
    if self.data.attrs.overflowType == HIDDEN_OverflowType then
      switch = VISIBLE_OverflowType
    end
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_iscrop_ctl, switch)
  end)
end

function PropertyLabelStyle:DoMsgHandler()
  local switch = {
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_name] = function(eventName, param)
      if self.baseInputName then
        self.baseInputName:setText(param)
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_txt] = function(eventName, param)
      if param == "" then
        self.baseInputTitle:setText(param)
        self.baseInputTitle:setPlaceHolder(GetS(11027))
      else
        self.baseInputTitle:setText(param)
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_visible] = function(eventName, param)
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_text_size] = function(eventName, param)
      if self.baseFontSlider then
        self.baseFontSlider:setValue(tostring(math.floor(param)))
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_color] = function(eventName, param)
      if not self.data then
        return
      end
      if param.componentId and self.data and param.componentId == self.data.id then
        self:RefreshColorItem({
          panel = self.baseFontColor,
          title = GetS(111911),
          isColor = true,
          color = param.color,
          text = ""
        })
        if self.data and self.data.pComponentNode then
          self.data.pComponentNode:setColor(param.color)
        end
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_alpha] = function(eventName, param)
      if self.baseAlpha then
        self:RefreshSliderItem(self.baseAlpha, param, tostring(math.floor(param)), GetS(305022))
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_text_outline] = function(eventName, param)
      if not self.data then
        return
      end
      if param.id and self.data.id ~= param.id then
        return
      end
      local color = param.color or param.outlineColor or self.data.attrs.outlineColor
      local enableOutline = param.enableOutline or self.data.attrs.enableOutline
      local outlineSize = param.outlineSize or self.data.attrs.outlineSize
      self:RefreshOutline(enableOutline, outlineSize, color)
      if self.data and self.data.pComponentNode then
        self.data.pComponentNode:setOutlineColor(color.r, color.g, color.b)
        self.data.pComponentNode:enableOutline(enableOutline)
        self.data.pComponentNode:setOutlineSize(outlineSize)
        self.data.pComponentNode:applyTextFormat()
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_text_outline_color] = function(eventName, param)
      if not self.data then
        return
      end
      self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_text_outline_ctl, {
        enableOutline = self.data.attrs.enableOutline,
        outlineColor = param.color,
        outlineSize = self.data.attrs.outlineSize,
        componentId = param.componentId
      })
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_text_shadow] = function(eventName, param)
      if not self.data then
        return
      end
      if param.id and self.data.id ~= param.id then
        return
      end
      local shadowColor = param.color or param.shadowColor or self.data.attrs.shadowColor
      local enableShadow = param.enableShadow or self.data.attrs.enableShadow
      local shadowOffsetAngle = param.shadowOffsetAngle or self.data.attrs.shadowOffsetAngle
      local shadowOffsetLength = param.shadowOffsetLength or self.data.attrs.shadowOffsetLength
      self:RefreshShadow(enableShadow, shadowColor, shadowOffsetAngle, shadowOffsetLength)
      if self.data and self.data.pComponentNode then
        self.data.pComponentNode:enableShadow(enableShadow)
        self.data.pComponentNode:setShadowColor(shadowColor.r, shadowColor.g, shadowColor.b)
        self.data.pComponentNode:setShadowOffset(shadowOffsetAngle, shadowOffsetLength)
        self.data.pComponentNode:applyTextFormat()
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_text_shadow_color] = function(eventName, param)
      if not self.data then
        return
      end
      self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_text_shadow_ctl, {
        enableShadow = self.data.attrs.enableShadow,
        shadowColor = param.color,
        shadowOffsetAngle = self.data.attrs.shadowOffsetAngle,
        shadowOffsetLength = self.data.attrs.shadowOffsetLength,
        componentId = param.componentId
      })
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_text_align] = function(eventName, param)
      self:RefreshAlignBtn(self.horizontalBtns, param.horizontal)
      self:RefreshAlignBtn(self.verticalBtns, param.vertical)
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_iscrop] = function(eventName, param)
      self:RefreshOverFlowSwitch(param)
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_select_outline_result] = function(eventName, idx)
      if not self.data then
        return
      end
      local enableOutline = self.data.attrs.enableOutline
      local outlineSize = self.data.attrs.outlineSize
      if idx == 1 then
        enableOutline = false
      elseif idx == 2 then
        outlineSize = self.outlineSizeSmall
        enableOutline = true
      elseif idx == 3 then
        outlineSize = self.outlineSizeBig
        enableOutline = true
      end
      local controller = self.outline:getController("shrink")
      if controller and enableOutline == false then
        controller:setSelectedIndex(3)
      else
        controller:setSelectedIndex(0)
      end
      self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_text_outline_ctl, {
        enableOutline = enableOutline,
        outlineColor = self.data.attrs.outlineColor,
        outlineSize = outlineSize
      })
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_select_shadow_result] = function(eventName, idx)
      if not self.data then
        return
      end
      local enableShadow = self.data.attrs.enableShadow
      if idx == 1 then
        enableShadow = false
      elseif idx == 2 then
        enableShadow = true
      end
      self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_text_shadow_ctl, {
        enableShadow = enableShadow,
        shadowColor = self.data.attrs.shadowColor,
        shadowOffsetAngle = self.data.attrs.shadowOffsetAngle,
        shadowOffsetLength = self.data.attrs.shadowOffsetLength
      })
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_input_number_result] = function(eventName, param)
      if not param or not self.data then
        return
      end
      local node = param.uiNode
      local result = param.result
      local customData = node:getCustomData()
      if customData == "fontSize" then
        self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_text_size_ctl, math.floor(result))
      elseif customData == "alpha" then
        self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_alpha_ctl, math.floor(result))
      elseif customData == "distance" then
        self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_text_shadow_ctl, {
          enableShadow = self.data.attrs.enableShadow,
          shadowColor = self.data.attrs.shadowColor,
          shadowOffsetAngle = self.data.attrs.shadowOffsetAngle,
          shadowOffsetLength = math.floor(result)
        })
      elseif customData == "angle" then
        self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_text_shadow_ctl, {
          enableShadow = self.data.attrs.enableShadow,
          shadowColor = self.data.attrs.shadowColor,
          shadowOffsetAngle = math.floor(result),
          shadowOffsetLength = self.data.attrs.shadowOffsetLength
        })
      end
    end
  }
  return switch
end

function PropertyLabelStyle:RefreshBaseItem()
  if self.baseInputName then
    self.baseInputName:setText(self.data.name)
  end
  if self.baseInputTitle then
    if self.data.attrs.text == "" then
      self.baseInputTitle:setPlaceHolder(GetS(11027))
    else
      self.baseInputTitle:setText(self.data.attrs.text)
    end
  end
  if self.baseVisible then
    local visible = self.data.attrs.visible
    self.baseVisible:setSelected(visible)
  end
  self:RefreshSliderItem(self.baseFontSlider, self.data.attrs.fontSize, tostring(math.floor(self.data.attrs.fontSize)), GetS(305019))
  self:RefreshColorItem({
    panel = self.baseFontColor,
    title = GetS(111911),
    isColor = true,
    color = self.data.attrs.color,
    text = ""
  })
  self:RefreshSliderItem(self.baseAlpha, self.data.attrs.alpha, tostring(math.floor(self.data.attrs.alpha)), GetS(305022))
  self:RefreshOutline(self.data.attrs.enableOutline, self.data.attrs.outlineSize, self.data.attrs.outlineColor)
  self:RefreshShadow(self.data.attrs.enableShadow, self.data.attrs.shadowColor, self.data.attrs.shadowOffsetAngle, self.data.attrs.shadowOffsetLength)
  self:RefreshSliderItem(self.shadowDistance, self.data.attrs.shadowOffsetLength, tostring(math.floor(self.data.attrs.shadowOffsetLength)), GetS(305025))
  self:RefreshSliderItem(self.shadowAngle, self.data.attrs.shadowOffsetAngle, tostring(math.floor(self.data.attrs.shadowOffsetAngle)), GetS(305026))
  self:RefreshAlignBtn(self.horizontalBtns, self.data.attrs.horizontalAlign)
  self:RefreshAlignBtn(self.verticalBtns, self.data.attrs.verticalAlign)
  self:RefreshAlignStatus(self.align, self.align:getChild("shrink_btn"), self.data.attrs.autoSizeType)
  self:RefreshOverFlowSwitch(self.data.attrs.overflowType)
end

function PropertyLabelStyle:RefreshShadow(enableShadow, shadowColor, shadowOffsetAngle, shadowOffsetLength)
  local text = GetS(305052)
  if enableShadow then
    text = GetS(305051)
  end
  self:RefreshColorItem({
    panel = self.shadowSwitch,
    title = GetS(305021),
    isColor = false,
    color = nil,
    text = text
  })
  self:RefreshColorItem({
    panel = self.shadowColor,
    title = GetS(111911),
    isColor = true,
    color = shadowColor,
    text = ""
  })
  self:RefreshLabelStatus(self.shadow, self.shadow:getChild("shrink_btn"), enableShadow)
end

function PropertyLabelStyle:RefreshOutline(enableOutline, outlineSize, outlineColor)
  local text = GetS(305052)
  if enableOutline then
    if outlineSize == self.outlineSizeSmall then
      text = GetS(305054)
    elseif outlineSize == self.outlineSizeBig then
      text = GetS(305053)
    end
  end
  self:RefreshColorItem({
    panel = self.outlineSwitch,
    title = GetS(305020),
    isColor = false,
    color = nil,
    text = text
  })
  self:RefreshColorItem({
    panel = self.outlineColor,
    title = GetS(111911),
    isColor = true,
    color = outlineColor,
    text = ""
  })
  self:RefreshLabelStatus(self.outline, self.outline:getChild("shrink_btn"), enableOutline)
end

function PropertyLabelStyle:RefreshAlignBtn(btns, selectIdx)
  for idx, btn in ipairs(btns or {}) do
    if idx ~= selectIdx + 1 then
      btn:setSelected(false)
    else
      btn:setSelected(true)
    end
  end
end

function PropertyLabelStyle:AddSliderEvent(param)
  local slider = param.slider
  local changeCB = param.changeCB
  local touchEndCB = param.touchEndCB
  local inputCB = param.inputCB
  local grip = slider:getChild("grip")
  local inputBtn = slider:getChild("inputBtn")
  if slider then
    self:AddEventListener(slider, UIEventType_Changed, changeCB)
  end
  if grip then
    self:AddEventListener(grip, UIEventType_TouchEnd, touchEndCB)
  end
  if inputBtn and inputCB then
    self:AddEventListener(inputBtn, UIEventType_Click, inputCB)
  end
end

function PropertyLabelStyle:RefreshSliderItem(slider, value, str, name)
  if not (slider and value and str) or not name then
    return
  end
  if slider then
    slider:setValue(value)
    local text = slider:getChild("value")
    if text then
      text:setText(str)
    end
    local title = slider:getChild("name_txt")
    if title then
      title:setText(tostring(name))
    end
  end
end

function PropertyLabelStyle:RefreshColorItem(param)
  local panel = param.panel
  local title = param.title
  local isColor = param.isColor
  local color = param.color
  local text = param.text
  if not panel or not title then
    return
  end
  panel:getChild("name_txt"):setText(title)
  local controller = panel:getController("isLabel")
  if isColor then
    controller:setSelectedIndex(0)
    panel:getChild("color"):setColor(color)
  else
    controller:setSelectedIndex(1)
    panel:getChild("text"):setText(text)
  end
end

function PropertyLabelStyle:RefreshOverFlowSwitch(overflowType)
  if self.overFlowSwitch then
    local switch = true
    if overflowType == VISIBLE_OverflowType then
      switch = false
    end
    self.overFlowSwitch:setSelected(switch)
  end
end

function PropertyLabelStyle:RefreshLabelStatus(uiComponent, uiSwitchBtn, enableOutline)
  if not (uiComponent and uiSwitchBtn) or not enableOutline == nil then
    return
  end
  local controller = uiComponent:getController("shrink")
  if self.componentType == UICOMPONENT_INPUT then
    controller:setSelectedIndex(self.labelStatus.hideAll)
  elseif uiSwitchBtn:isSelected() then
    controller:setSelectedIndex(self.labelStatus.pack)
  elseif enableOutline then
    controller:setSelectedIndex(self.labelStatus.showAll)
  else
    controller:setSelectedIndex(self.labelStatus.onlySwitch)
  end
end

function PropertyLabelStyle:RefreshAlignStatus(uiComponent, uiSwitchBtn, autoSizeType)
  if not (uiComponent and uiSwitchBtn) or not autoSizeType then
    return
  end
  local controller = uiComponent:getController("shrink")
  if uiSwitchBtn:isSelected() then
    controller:setSelectedIndex(1)
  elseif autoSizeType == 0 then
    controller:setSelectedIndex(0)
  else
    controller:setSelectedIndex(2)
  end
end

function PropertyLabelStyle:GetOffsetPos(item)
  local rootGlobalPos = self.rootNode:localToGlobal({x = 0, y = 0})
  local offsetX = rootGlobalPos.x
  local rootWidth = self.rootNode:getWidth()
  if self.rootNode:isPivotAsAnchor() then
    local pivot = self.rootNode:getPivot()
    rootWidth = rootWidth * (1 - pivot.x)
  end
  offsetX = offsetX + rootWidth
  local itemGlobalPos = item:localToGlobal({x = 0, y = 0})
  local offsetY = itemGlobalPos.y
  local itemHeight = item:getHeight()
  if item:isPivotAsAnchor() then
    local pivot = item:getPivot()
    itemHeight = itemHeight * (1 - pivot.y)
  end
  offsetY = offsetY + itemHeight
  return {x = offsetX, y = offsetY}
end

function PropertyLabelStyle:ShowNumberInputPanel(param)
  local node = param.node
  node:setCustomData(param.customData)
  local gpos = node:localToGlobal({
    x = node:getWidth() / 2,
    y = node:getHeight() / 2
  })
  local pos = self.rootNode:getParent():getParent():globalToLocal(gpos)
  local cfg = {
    minValue = param.minValue,
    maxValue = param.maxValue,
    enablePoint = false,
    defaultValue = math.floor(param.defaultValue)
  }
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.quick_btn_show_inputNumber)
  self.gameBaseMsgHandle:dispatcher(GameBaseSettingUIDef.common.TOGGLE_NUMBER_INPUT, {
    cfg = cfg,
    pos = pos,
    uiNode = node
  })
end

function PropertyLabelStyle:CheckTextInputBox(content, extendData)
  local time = AccountManager:getSvrTime()
  local env = GetIWorldConfig():getGameData("game_env")
  local url = g_http_check_string .. "miniw/wordwall?act=checktxt&key=%s&time=%d&env=%d&token=0&source=1"
  local uin = AccountManager:getUin()
  local cfg = GetInst("VisualCfgMgr"):GetCfg("ComPolicyTestABkeys")
  if cfg and cfg.ComPolicyTestABkeys and cfg.ComPolicyTestABkeys.SensitiveKeyCheck then
    if cfg.ComPolicyTestABkeys.SensitiveKeyCheck.bolCheckColor then
      content = string.gsub(content, "#c[0-9a-zA-Z][0-9a-zA-Z][0-9a-zA-Z][0-9a-zA-Z][0-9a-zA-Z][0-9a-zA-Z]", "")
    end
    if cfg.ComPolicyTestABkeys.SensitiveKeyCheck.bolCheckChar then
      content = string.gsub(content, "#[bnrBNR]", "")
    end
  end
  url = string.format(url, content, time, env)
  url = url .. "&" .. http_getRealNameMobileSum(content)
  local ostime = getServerTime()
  local s2_, s2t_, pure_s2t_ = get_login_sign()
  local uin = AccountManager:getUin() or get_default_uin()
  local md5 = gFunc_getmd5(ostime .. s2_ .. uin)
  url = url .. "&s2t=" .. tostring(pure_s2t_)
  url = url .. "&auth=" .. md5
  
  local function callback(ret, extendData)
    local retTable = JSON:decode(ret)
    if retTable then
      if retTable.ret ~= 0 then
        if retTable.ret == 6 then
          ShowGameTips(GetS(121))
        elseif retTable.ret == 25 then
          ShowGameTipsWithoutFilter(GetS(100218))
        elseif retTable.ret == 26 then
          ShowGameTipsWithoutFilter(GetS(10643))
        elseif retTable.ret == 27 then
          ShowGameTipsWithoutFilter(GetS(22037))
        elseif retTable.ret == 4 then
          ShowGameTips(GetS(3893))
        else
          ShowGameTips(GetS(3468) .. "(" .. retTable.ret .. ")")
        end
        if extendData and extendData.msgid and GetInst("UgcMsgHandler"):GetUIEditor() then
          GetInst("UgcMsgHandler"):GetUIEditor():dispatcher(extendData.msgid, {
            content = "",
            nodeid = extendData.nodeid
          })
        end
        return
      elseif extendData and extendData.msgid and GetInst("UgcMsgHandler"):GetUIEditor() then
        GetInst("UgcMsgHandler"):GetUIEditor():dispatcher(extendData.msgid, {
          content = content,
          nodeid = extendData.nodeid
        })
      end
    else
      ShowGameTipsWithoutFilter(GetS(37), 3)
      GetInst("UgcMsgHandler"):GetUIEditor():dispatcher(extendData.msgid, {
        content = "",
        nodeid = extendData.nodeid
      })
    end
  end
  
  ns_http.func.rpc_string(url, callback, extendData, nil, ns_http.SecurityTypeHigh)
end
