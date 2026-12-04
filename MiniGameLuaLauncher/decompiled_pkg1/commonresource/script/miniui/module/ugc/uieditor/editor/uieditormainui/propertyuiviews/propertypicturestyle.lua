local PropertyPictureStyle = ClassEx("PropertyPictureStyle", ClassList.UIEditorBaseNode)

function PropertyPictureStyle:Init(param)
  if type(param) ~= "table" then
    return
  end
  if not param.rootNode then
    return
  end
  if type(param.model) ~= "table" and type(param.model.data) ~= "table" then
    return
  end
  if tolua.type(param.rootNode) ~= "miniui.GComponent" then
    return
  end
  self.model = param.model
  self.data = param.model.data
  self.rootNode = param.rootNode
  self:InitData()
  self:InitUI()
  self:InitBtnListener()
  self:registerMsg()
end

function PropertyPictureStyle:InitData()
end

function PropertyPictureStyle:InitUI()
  if not self.rootNode then
    return
  end
  if type(self.rootNode.getChild) ~= "function" then
    return
  end
  self.widgets = {}
  GetInst("UGCCommon"):SetScrollPaneAndroidParam(self.rootNode)
  local itemName = self.rootNode:getChild("item_name")
  if not itemName then
    return
  end
  self.widgets.itemName = itemName
  self:UpdateTitle(itemName, GetS(587))
  self:UpdateNameTxt(itemName, GetS(961))
  local inputName = itemName:getChild("input_name")
  if inputName then
    self.widgets.inputName = inputName
  end
  local visibleBtn = itemName:getChild("visible")
  if visibleBtn then
    self.widgets.visibleBtn = visibleBtn
  end
  local itemChoosePic = self.rootNode:getChild("item_choose_pic")
  if not itemChoosePic then
    return
  end
  self.widgets.itemChoosePic = itemChoosePic
  self:UpdateTitle(itemChoosePic, GetS(111914))
  local itemColor = itemChoosePic:getChild("color")
  if not itemColor then
    return
  end
  self.widgets.itemColor = itemColor
  self:UpdateNameTxt(itemColor, GetS(111911))
  self:UpdateControllerIndex(itemColor, "isLabel", 0)
  local colorBtn = itemColor:getChild("btn")
  if colorBtn then
    self.widgets.colorBtn = colorBtn
  end
  local colorIndicator = itemColor:getChild("color")
  if colorIndicator then
    self.widgets.colorIndicator = colorIndicator
  end
  local sliderAlpha = itemChoosePic:getChild("alpha")
  if not sliderAlpha then
    return
  end
  self.widgets.sliderAlpha = sliderAlpha
  self.widgets.sliderAlphaValue = self.widgets.sliderAlpha:getChild("value")
  self.widgets.sliderAlpha:setMouseWheelEnabled(false)
  local sliderAlphaTxt = sliderAlpha:getChild("value")
  if sliderAlphaTxt then
    self.widgets.sliderAlphaTxt = sliderAlphaTxt
  end
  self:UpdateNameTxt(sliderAlpha, GetS(305022))
  local itemChangePic = itemChoosePic:getChild("item")
  if not itemChangePic then
    return
  end
  self.widgets.itemChangePic = itemChangePic
  local exhibitionLoader = itemChangePic:getChild("exhibition")
  if exhibitionLoader then
    self.widgets.exhibitionLoader = exhibitionLoader
  end
  local choosePicBtn = itemChangePic:getChild("btn")
  if choosePicBtn then
    self.widgets.choosePicBtn = choosePicBtn
  end
  local itemHigh = self.rootNode:getChild("item_high")
  if not itemHigh then
    return
  end
  self.widgets.itemHigh = itemHigh
  self:UpdateTitle(itemHigh, GetS(305024))
  self:UpdateNameTxt(itemHigh, GetS(100950))
  local isCropOverBtn = itemHigh:getChild("n35")
  if isCropOverBtn then
    self.widgets.isCropOverBtn = isCropOverBtn
  end
  self.gameBaseMsgHandle = GetInst("UgcMsgHandler"):GetGameSetting()
  local msgTab = {
    [GameBaseSettingUIDef.common.NUMBER_INPUT_RES] = function(eventName, param)
      local uiNode = param.uiNode
      uiNode:setText(tostring(param.result))
    end
  }
  self.gameBaseMsgHandle:regByEventTab(msgTab)
end

function PropertyPictureStyle:AddSliderEvent(param)
  if type(param) ~= "table" then
    return
  end
  if type(param.changeCB) ~= "function" then
    return
  end
  if type(param.touchEndCB) ~= "function" then
    return
  end
  if not param.slider then
    return
  end
  local grip = param.slider:getChild("grip")
  if not grip then
    return
  end
  self:AddEventListener(param.slider, UIEventType_Changed, param.changeCB)
  self:AddEventListener(grip, UIEventType_TouchEnd, param.touchEndCB)
  local alphaInputBtn = param.slider:getChild("inputBtn")
  if alphaInputBtn and param.inputCB then
    self:AddEventListener(alphaInputBtn, UIEventType_Click, param.inputCB)
  end
end

function PropertyPictureStyle:InitBtnListener()
  if type(self.widgets) ~= "table" then
    return
  end
  if self.widgets.inputName then
    self:AddEventListener(self.widgets.inputName, UIEventType_LostFocus, function(context)
      local compName = self.widgets.inputName:getText()
      local clampedText = GetInst("UGCCommon"):ClampString(compName)
      if clampedText ~= compName then
        self.widgets.inputName:setText(clampedText)
      end
      local strText = ReplaceFilterString(clampedText)
      self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_name_ctl, strText)
    end)
  end
  if self.widgets.visibleBtn then
    self:AddEventListener(self.widgets.visibleBtn, UIEventType_Click, function(context)
      if type(self.data) ~= "table" then
        return
      end
      if type(self.data.attrs) ~= "table" then
        return
      end
      self.data.attrs.visible = not self.data.attrs.visible
      if (self.data.attrs.visible and self.data.uiType == UIEditorDef.TREE_ITEM_TYPE.MAIN or self.data.attrs.visible and self.data.uiType == UIEditorDef.TREE_ITEM_TYPE.TOPRIGHT or self.data.attrs.visible and self.data.uiType == UIEditorDef.TREE_ITEM_TYPE.STATUS or self.data.attrs.visible and self.data.uiType == UIEditorDef.TREE_ITEM_TYPE.NEWOPERATION or self.data.attrs.visible and self.data.uiType == UIEditorDef.TREE_ITEM_TYPE.OPERATION) and type(self.data.children) == "table" then
        for _, son in pairs(self.data.children) do
          son.attrs.visible = self.data.attrs.visible
          if type(son.children) == "table" then
            for _, grandson in pairs(son.children) do
              grandson.attrs.visible = self.data.attrs.visible
            end
          end
        end
      end
      self:dispatcher(UIEditorMsg.UIEDITOR_MSG.quick_btn_hide_and_show_clicked_ctl, self.data)
    end)
  end
  if self.widgets.colorBtn then
    self:AddEventListener(self.widgets.colorBtn, UIEventType_Click, function(context)
      if type(self.data) ~= "table" then
        return
      end
      if type(self.data.attrs) ~= "table" then
        return
      end
      if type(self.data.attrs.color) ~= "table" then
        return
      end
      if type(self.data.attrs.color.r) ~= "number" or type(self.data.attrs.color.g) ~= "number" or type(self.data.attrs.color.b) ~= "number" then
        return
      end
      self:dispatcher(UIEditorMsg.UIEDITOR_MSG.show_colorpanel_popup, {
        componentId = self.data.id,
        color = self.data.attrs.color,
        changeEvent = UIEditorMsg.UIEDITOR_MSG.set_ui_attr_color,
        touchEndEvent = UIEditorMsg.UIEDITOR_MSG.set_ui_attr_color_ctl
      })
    end)
  end
  if self.widgets.choosePicBtn then
    self:AddEventListener(self.widgets.choosePicBtn, UIEventType_Click, function(context)
      if type(self.model) ~= "table" and type(self.model.data) ~= "table" then
        return
      end
      local param = {}
      param.openType = 3
      param.model = self.model
      
      function param.callbackSelectItem(_type, _url, b_add, resid)
        if nil == resid then
          return
        end
        if self.widgets.exhibitionLoader then
          GetInst("UIEditorPicSelectorMgr"):setCellIconById(resid, self.widgets.exhibitionLoader)
        end
        self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_texture, {url = _url, id = resid})
        self:UpdateScale9Grid(resid)
      end
      
      self:dispatcher(UIEditorMsg.UIEDITOR_MSG.open_pic_selector, param)
    end)
  end
  if self.widgets.isCropOverBtn then
    self:AddEventListener(self.widgets.isCropOverBtn, UIEventType_Click, function(context)
      if not self.widgets.isCropOverBtn then
        return
      end
      if type(self.widgets.isCropOverBtn.isSelected) ~= "function" then
        return
      end
      local isSelected = self.widgets.isCropOverBtn:isSelected()
      local overflowType = VISIBLE_OverflowType
      if isSelected then
        overflowType = HIDDEN_OverflowType
      end
      self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_iscrop_ctl, overflowType)
    end)
  end
  if self.widgets.sliderAlpha then
    self:AddSliderEvent({
      slider = self.widgets.sliderAlpha,
      changeCB = function(context)
        if not self.widgets.sliderAlpha then
          return
        end
        if not self.widgets.sliderAlphaTxt then
          return
        end
        local curAlphaValue = self.widgets.sliderAlpha:getValue()
        if type(curAlphaValue) ~= "number" then
          return
        end
        self.widgets.sliderAlphaTxt:setText(tostring(math.floor(curAlphaValue)))
      end,
      touchEndCB = function(context)
        if not self.widgets.sliderAlpha then
          return
        end
        local curAlphaValue = self.widgets.sliderAlpha:getValue()
        if type(curAlphaValue) ~= "number" then
          return
        end
        if curAlphaValue < 0 then
          curAlphaValue = 0
        end
        if 100 < curAlphaValue then
          curAlphaValue = 100
        end
        self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_alpha_ctl, curAlphaValue)
      end,
      inputCB = function(context)
        if not self.widgets.sliderAlphaValue then
          return
        end
        self:ShowNumberInputPanel({
          node = self.widgets.sliderAlphaValue,
          minValue = 0,
          maxValue = 100,
          defaultValue = self.data.attrs.alpha,
          customData = "alpha"
        })
      end
    })
  end
end

function PropertyPictureStyle:UpdateTitle(parent, titleName)
  if tolua.type(parent) ~= "miniui.GComponent" then
    return
  end
  local titleNode = parent:getChild("title")
  if tolua.type(titleNode) ~= "miniui.GBasicTextField" then
    return
  end
  titleNode:setText(titleName)
end

function PropertyPictureStyle:UpdateNameTxt(parent, name)
  if not parent or type(parent.getChild) ~= "function" then
    return
  end
  local nameTxtNode = parent:getChild("name_txt")
  if tolua.type(nameTxtNode) ~= "miniui.GBasicTextField" then
    return
  end
  nameTxtNode:setText(name)
end

function PropertyPictureStyle:UpdateCompName()
  if not self.widgets.inputName then
    return
  end
  if type(self.data) ~= "table" then
    return
  end
  local compName = ""
  if type(self.data.name) == "string" then
    compName = self.data.name
  end
  self.widgets.inputName:setText(compName)
end

function PropertyPictureStyle:UpdateCompVisible()
  if not self.widgets.visibleBtn then
    return
  end
  if type(self.data.attrs) ~= "table" then
    return
  end
  if type(self.data.attrs.visible) ~= "boolean" then
    return
  end
  self.widgets.visibleBtn:setSelected(self.data.attrs.visible)
end

function PropertyPictureStyle:UpdateControllerIndex(comp, controllerName, index)
  if tolua.type(comp) ~= "miniui.GComponent" then
    return
  end
  if type(controllerName) ~= "string" or #controllerName == 0 then
    return
  end
  if type(index) ~= "number" then
    return
  end
  if index < 0 then
    return
  end
  local controller = comp:getController(controllerName)
  if not controller then
    return
  end
  local pageCount = controller:getPageCount()
  if index >= pageCount then
    return
  end
  controller:setSelectedIndex(index)
end

function PropertyPictureStyle:UpdateCompColor()
  if type(self.data) ~= "table" then
    return
  end
  if type(self.data.attrs) ~= "table" then
    return
  end
  if type(self.data.attrs.color) ~= "table" then
    return
  end
  if type(self.data.attrs.color.r) ~= "number" or type(self.data.attrs.color.g) ~= "number" or type(self.data.attrs.color.b) ~= "number" then
    return
  end
  if not self.widgets.colorIndicator then
    return
  end
  self.widgets.colorIndicator:setColor(self.data.attrs.color)
end

function PropertyPictureStyle:UpdateCompAlpha()
  if type(self.data) ~= "table" then
    return
  end
  if type(self.data.attrs) ~= "table" then
    return
  end
  if type(self.data.attrs.alpha) ~= "number" then
    return
  end
  if self.widgets.sliderAlphaTxt then
    self.widgets.sliderAlphaTxt:setText(self.data.attrs.alpha)
  end
  if self.widgets.sliderAlpha then
    self.widgets.sliderAlpha:setValue(self.data.attrs.alpha)
  end
end

function PropertyPictureStyle:UpdateCompCropOverState()
  if type(self.data) ~= "table" then
    return
  end
  if type(self.data.attrs) ~= "table" then
    return
  end
  if type(self.data.attrs.overflowType) ~= "number" then
    return
  end
  if not self.widgets.isCropOverBtn then
    return
  end
  local switch = true
  if self.data.attrs.overflowType == VISIBLE_OverflowType then
    switch = false
  end
  self.widgets.isCropOverBtn:setSelected(switch)
end

function PropertyPictureStyle:UpdateLoaderTexture()
  if not self.widgets.exhibitionLoader then
    return
  end
  if type(self.data) ~= "table" then
    return
  end
  if type(self.data.attrs) ~= "table" then
    return
  end
  GetInst("UIEditorPicSelectorMgr"):setCellIconById(self.data.attrs.resId, self.widgets.exhibitionLoader)
end

function PropertyPictureStyle:Show(param)
  if not self.rootNode then
    return
  end
  if type(param.data) == "table" then
    self.data = param.data
  end
  self.rootNode:setVisible(true)
  self:UpdateCompName()
  self:UpdateCompVisible()
  self:UpdateCompColor()
  self:UpdateCompAlpha()
  self:UpdateCompCropOverState()
  self:UpdateLoaderTexture()
end

function PropertyPictureStyle:Hide()
  if not self.rootNode then
    return
  end
  self.rootNode:setVisible(false)
end

function PropertyPictureStyle:Remove()
  if self.gameBaseMsgHandle then
    self.gameBaseMsgHandle:unregByEventTab()
    self.gameBaseMsgHandle = nil
  end
end

function PropertyPictureStyle:DoMsgHandler()
  local switch = {
    [UIEditorMsg.UIEDITOR_MSG.quick_btn_hide_and_show_clicked] = function(eventName, param)
      if type(param) ~= "table" then
        return
      end
      if type(param.attrs) ~= "table" then
        return
      end
      if type(param.attrs.visible) ~= "boolean" then
        return
      end
      if not self.widgets.visibleBtn then
        return
      end
      self.widgets.visibleBtn:setSelected(param.attrs.visible)
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_color] = function(eventName, param)
      if type(param) ~= "table" then
        return
      end
      if type(param.color) ~= "table" then
        return
      end
      if type(param.color.r) ~= "number" or type(param.color.g) ~= "number" or type(param.color.b) ~= "number" then
        return
      end
      if not self.widgets.colorIndicator then
        return
      end
      if param.componentId and self.data and param.componentId == self.data.id then
        self.widgets.colorIndicator:setColor(param.color)
        if self.data.pComponentNode then
          self.data.pComponentNode:setColor(param.color)
        end
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_input_number_result] = function(eventName, param)
      if not param or not self.data then
        return
      end
      local node = param.uiNode
      if tolua.type(node) ~= "miniui.GBasicTextField" then
        return
      end
      local result = param.result
      local customData = node:getCustomData()
      if type(customData) == "string" and customData == "alpha" then
        self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_alpha_ctl, math.floor(result))
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_alpha] = function(eventName, param)
      if not self.widgets.sliderAlpha then
        return
      end
      if type(param) ~= "number" then
        return
      end
      if type(self.data) ~= "table" then
        return
      end
      if type(self.data.attrs) ~= "table" then
        return
      end
      if type(self.data.attrs.alpha) ~= "number" then
        return
      end
      self.widgets.sliderAlpha:setValue(param)
      self.data.attrs.alpha = param
      self:UpdateCompAlpha()
    end
  }
  return switch
end

function PropertyPictureStyle:ShowNumberInputPanel(param)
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

function PropertyPictureStyle:UpdateScale9Grid(resId)
  local curNode = self.data
  if not curNode then
    return
  end
  if (curNode.uiType == UICOMPONENT_TEXTURE or curNode.uiType == UICOMPONENT_BUTTON) and curNode.attrs.scale9GridSwitch == DEVUI_SCALE9_OPEN then
    local x = curNode.attrs.scale9GridX
    local y = curNode.attrs.scale9GridY
    local w = curNode.attrs.scale9GridWidth
    local h = curNode.attrs.scale9GridHeight
    local size = {width = 0, height = 0}
    if curNode and curNode.pComponentNode and curNode.pComponentNode.content then
      if curNode.uiType == UICOMPONENT_TEXTURE then
        size = curNode.pComponentNode.content:getSourceSize()
      elseif curNode.uiType == UICOMPONENT_BUTTON then
        size = curNode.pComponentNode.content:getChild("icon"):getSourceSize()
      end
    end
    if size then
      x = math.floor(size.width / 3)
      y = math.floor(size.height / 3)
      w = math.floor(size.width / 3 * 2)
      h = math.floor(size.height / 3 * 2)
      curNode:SetScale9Grid(x, y, w, h)
      if curNode and curNode.pComponentNode and curNode.pComponentNode.content then
        curNode.pComponentNode:SetScale9Grid(x, y, w, h)
      end
    end
  end
end
