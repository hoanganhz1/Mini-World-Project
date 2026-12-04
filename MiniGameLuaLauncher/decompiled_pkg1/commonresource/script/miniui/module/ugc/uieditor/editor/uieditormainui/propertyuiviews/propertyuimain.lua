local PropertyUIMain = ClassEx("PropertyUIMain", ClassList.UIEditorBaseNode)

function PropertyUIMain:Init(param)
  self:InitData(param)
end

function PropertyUIMain:InitData(param)
  if param then
    self.model = param.model
  end
  self.controller = nil
  self.PageBtns = {}
  self.PageTypes = {
    style = 1,
    arrange = 2,
    logic = 3
  }
  self.curPage = nil
  self.curConfig = nil
  self.panelTypes = {
    colorPanel = 1,
    inputNumber = 2,
    comboboxPanel = 3,
    pivotPanel = 4
  }
  self.firstNames = {
    [UICOMPONENT_TEXTURE] = GetS(111914),
    [UICOMPONENT_BUTTON] = GetS(101025),
    [UICOMPONENT_LABEL] = GetS(101024),
    [UICOMPONENT_INPUT] = GetS(100970)
  }
  self.secondNames = {
    [self.PageTypes.style] = GetS(305014),
    [self.PageTypes.arrange] = GetS(305015),
    [self.PageTypes.logic] = GetS(305016)
  }
  self.panelType = nil
  self.changeColorId = nil
  self.changeColor = nil
  self.changeColorMsg = nil
end

function PropertyUIMain:InitUI(rootNode)
  self.rootNode = rootNode
  if self.rootNode then
    self.rootNode:makeFullScreen()
    self.rootNode:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
    self.scale9Grid = ClassList.UIEditorScale9GridTips.new({
      rootNode = self.rootNode:getChildByPath("scale9Grid"),
      model = self.model
    })
    self.scale9Grid:Hide()
    self.numberInputMask = self.rootNode:getChildByPath("numberInputMask")
    self.numberInputMask:setVisible(false)
    UIPackage:addPackage("miniui/miniworld/ugc_resourcesidebar")
    self.numberInput = ClassList.SettingNumberInput.new({
      parent = self.rootNode,
      mask = self.numberInputMask
    })
    self:AddEventListener(self.numberInputMask, UIEventType_Click, function(context)
      self:OnMaskPanelClick()
    end)
    local btnStyle = self.rootNode:getChildByPath("node.style")
    table.insert(self.PageBtns, {
      btn = btnStyle,
      type = self.PageTypes.style
    })
    local btnArrange = self.rootNode:getChildByPath("node.arrange")
    table.insert(self.PageBtns, {
      btn = btnArrange,
      type = self.PageTypes.arrange
    })
    local btnLogic = self.rootNode:getChildByPath("node.logic")
    table.insert(self.PageBtns, {
      btn = btnLogic,
      type = self.PageTypes.logic
    })
    self.title = self.rootNode:getChildByPath("node.title")
    self.closeBtn = self.rootNode:getChildByPath("node.close_btn")
    self:AddEventListener(self.closeBtn, UIEventType_Click, function(context)
      self:dispatcher(UIEditorMsg.UIEDITOR_MSG.ui_close_property_view)
    end)
    self:AddEventListener(btnStyle, UIEventType_Click, function(context)
      self:SwitchPage(self.componentType, self.PageTypes.style)
    end)
    self:AddEventListener(btnArrange, UIEventType_Click, function(context)
      self:SwitchPage(self.componentType, self.PageTypes.arrange)
    end)
    self:AddEventListener(btnLogic, UIEventType_Click, function(context)
      self:SwitchPage(self.componentType, self.PageTypes.logic)
    end)
    self:registerMsg()
    self.PageConfigs = {
      {
        type = self.PageTypes.style,
        componentTypes = {UICOMPONENT_LABEL, UICOMPONENT_INPUT},
        title = GetS(305010),
        className = "PropertyLabelStyle",
        rootNode = self.rootNode:getChildByPath("node.LabelStyle"),
        instance = nil
      },
      {
        type = self.PageTypes.style,
        componentTypes = {UICOMPONENT_BUTTON, UICOMPONENT_TEXTURE},
        title = "",
        className = "PropertyPictureStyle",
        rootNode = self.rootNode:getChildByPath("node.PictureStyle"),
        instance = nil
      },
      {
        type = self.PageTypes.arrange,
        componentTypes = {
          UICOMPONENT_LABEL,
          UICOMPONENT_INPUT,
          UICOMPONENT_BUTTON,
          UICOMPONENT_TEXTURE
        },
        title = GetS(305015),
        className = "PropertyLabelArrange",
        rootNode = self.rootNode:getChildByPath("node.LabelArrange"),
        instance = nil
      },
      {
        type = self.PageTypes.logic,
        componentTypes = {
          UICOMPONENT_LABEL,
          UICOMPONENT_INPUT,
          UICOMPONENT_BUTTON,
          UICOMPONENT_TEXTURE
        },
        title = GetS(305016),
        className = "PropertyLogic",
        rootNode = self.rootNode:getChildByPath("node.LogicProperty"),
        instance = nil
      }
    }
    for _, config in ipairs(self.PageConfigs) do
      if not config.instance and config.className then
        config.instance = ClassList[config.className].new({
          model = self.model,
          rootNode = config.rootNode
        })
      end
    end
    self.rootNode:setTouchable(true)
    self:AddEventListener(self.rootNode, UIEventType_TouchBegin, function(context)
    end)
  end
end

function PropertyUIMain:DoMsgHandler()
  local switch = {
    [UIEditorMsg.UIEDITOR_MSG.ui_close_property_view] = function(eventName, param)
      self:SetVisible(false)
    end,
    [UIEditorMsg.UIEDITOR_MSG.quick_btn_set_pivot_result] = function(eventName, param)
      self:OnTipsBoxHide()
    end,
    [UIEditorMsg.UIEDITOR_MSG.show_colorpanel_popup] = function(eventName, param)
      self:OnShowColorPanel(param)
    end,
    [UIEditorMsg.UIEDITOR_MSG.quick_btn_show_platform_set] = function(eventName, param)
      self:OnShowMaskPanel(self.panelTypes.comboboxPanel)
    end,
    [UIEditorMsg.UIEDITOR_MSG.quick_btn_show_inputlimite_set] = function(eventName, param)
      self:OnShowMaskPanel(self.panelTypes.comboboxPanel)
    end,
    [UIEditorMsg.UIEDITOR_MSG.quick_btn_show_outline_set] = function(eventName, param)
      self:OnShowMaskPanel(self.panelTypes.comboboxPanel)
    end,
    [UIEditorMsg.UIEDITOR_MSG.quick_btn_show_shadow_set] = function(eventName, param)
      self:OnShowMaskPanel(self.panelTypes.comboboxPanel)
    end,
    [UIEditorMsg.UIEDITOR_MSG.quick_btn_show_size_type] = function(eventName, param)
      self:OnShowMaskPanel(self.panelTypes.comboboxPanel)
    end,
    [UIEditorMsg.UIEDITOR_MSG.quick_btn_show_pos_type] = function(eventName, param)
      self:OnShowMaskPanel(self.panelTypes.comboboxPanel)
    end,
    [UIEditorMsg.UIEDITOR_MSG.quick_btn_show_size_relation] = function(eventName, param)
      self:OnShowMaskPanel(self.panelTypes.comboboxPanel)
    end,
    [UIEditorMsg.UIEDITOR_MSG.quick_btn_show_horizontal_relation] = function(eventName, param)
      self:OnShowMaskPanel(self.panelTypes.comboboxPanel)
    end,
    [UIEditorMsg.UIEDITOR_MSG.quick_btn_show_vertical_relation] = function(eventName, param)
      self:OnShowMaskPanel(self.panelTypes.comboboxPanel)
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_relation_value_is_per_ctl] = function(eventName, param)
    end,
    [UIEditorMsg.UIEDITOR_MSG.quick_btn_show_set_scale9Grid_type] = function(eventName, param)
      self:OnShowMaskPanel(self.panelTypes.comboboxPanel)
    end,
    [UIEditorMsg.UIEDITOR_MSG.quick_btn_show_set_pivot] = function(eventName, param)
      self:OnShowMaskPanel(self.panelTypes.pivotPanel)
    end,
    [UIEditorMsg.UIEDITOR_MSG.quick_btn_show_inputNumber] = function(eventName, param)
      self:OnShowMaskPanel(self.panelTypes.inputNumber)
    end,
    [UIEditorMsg.UIEDITOR_MSG.ui_op_drag_node_begin] = function(eventName, param)
      self.rootNode:setAlpha(0.2)
    end,
    [UIEditorMsg.UIEDITOR_MSG.ui_op_drag_node_end] = function(eventName, param)
      self.rootNode:setAlpha(1)
    end,
    [UIEditorMsg.UIEDITOR_MSG.choose_ui_drag_start] = function(eventName, param)
      self.rootNode:setAlpha(0.2)
    end,
    [UIEditorMsg.UIEDITOR_MSG.choose_ui_drag_end] = function(eventName, param)
      self.rootNode:setAlpha(1)
    end,
    [UIEditorMsg.UIEDITOR_MSG.hide_treeproperty_popup] = function(eventName, param)
      self:OnTipsBoxHide()
    end,
    [UIEditorMsg.UIEDITOR_MSG.quick_btn_show_set_scale9Grid_size] = function(evnetName, param)
      if self.scale9Grid and self.scale9Grid.Show then
        self.scale9Grid:Show()
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.select_ui_change_ok] = function(eventName, param)
      if not self.rootNode:isVisible() or not self.data then
        return
      end
      local curEditorModel = GetInst("UIEditorInfo"):curEditorModel()
      local isEditorMod = UIEditorDef.UIEDITOR_STATUS.choose ~= curEditorModel and UIEditorDef.UIEDITOR_STATUS.stateChoose ~= curEditorModel
      local editorInfo = GetInst("UIEditorInfo")
      if isEditorMod and editorInfo then
        if #editorInfo:GetMultNode():GetSelectIds() ~= 1 then
          self:SetVisible(false)
        elseif not editorInfo:GetMultNode():CheckUIIsSelect(self.data:GetId()) then
          local curNode = self.model:getCurrentNodeData()
          if curNode then
            if self.data then
              self:RefreshUI(curNode)
            end
          else
            self:SetVisible(false)
          end
        end
      else
        self:SetVisible(false)
      end
    end
  }
  return switch
end

function PropertyUIMain:SetController(controller)
  self.controller = controller
end

function PropertyUIMain:SetVisible(visible)
  self.rootNode:setVisible(visible)
  for _, config in ipairs(self.PageConfigs) do
    if config.instance and config.instance.Hide then
      config.instance:Hide()
    end
  end
  for _, config in ipairs(self.PageBtns) do
    if config.btn then
      config.btn:setSelected(false)
    end
  end
  if GetInst("MiniUIManager"):IsShown("ColorBoardAutoGen") then
    self:SwitchSelectColorStatus(true)
    GetInst("MiniUIManager"):CloseUI("ColorBoardAutoGen")
    if self.changeColor and self.changeColorMsg and self.changeColorId then
      local curNode = self.model:getNodeById(self.changeColorId)
      if curNode then
        self.msgHandler:dispatcher(self.changeColorMsg, {
          color = self.changeColor,
          componentId = self.changeColorId
        })
      end
    end
    self.changeColor = nil
    self.changeColorId = nil
    self.changeColorMsg = nil
  end
  self.curPage = nil
  self.curConfig = nil
end

function PropertyUIMain:AdjustCanvas(data)
  if not (data and data.pComponentNode) or not data.pComponentNode.content then
    return
  end
  local content = data.pComponentNode.content
  local size = content:getSize()
  local pos1 = content:localToGlobal({
    y = 0,
    x = size.width
  })
  local pos2 = content:localToGlobal({y = 0, x = 0})
  local pos3 = content:localToGlobal({y = 0, x = 0})
  local pos4 = content:localToGlobal({
    y = size.height,
    x = size.width
  })
  local nodeX = math.max(pos1.x, pos2.x, pos3.x, pos4.x)
  local relationNode = self.rootNode:getChildByPath("node.n1")
  local relationX = relationNode:localToGlobal({x = 0, y = 0}).x
  if nodeX > relationX then
    local globalX = relationX - 100
    local offsetX = nodeX - globalX
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.brawing_board_adjust_canvas_pos, {
      offsetX = -offsetX,
      offsetY = 0
    })
  end
end

function PropertyUIMain:RefreshUI(data)
  if not data then
    return
  end
  self:AdjustCanvas(data)
  local newPage = self.PageTypes.style
  if self.data then
    newPage = self.curPage or newPage
    self.curPage = nil
  end
  self.data = data
  self.componentType = data.uiType
  self:SwitchPage(self.componentType, newPage)
end

function PropertyUIMain:SwitchPage(componentType, pageType)
  if not componentType or type(componentType) ~= "number" then
    return
  end
  if not pageType or type(pageType) ~= "number" then
    return
  end
  if self.curPage == pageType then
    return
  end
  for _, config in ipairs(self.PageConfigs) do
    if config.instance and config.instance.Hide then
      config.instance:Hide()
    end
  end
  for _, config in ipairs(self.PageConfigs) do
    if config.type == pageType then
      for _, typ in ipairs(config.componentTypes) do
        if typ == componentType and config.instance and config.instance.Show then
          config.instance:Show({
            type = pageType,
            componentType = componentType,
            data = self.data
          })
          if self.title and self.firstNames[componentType] and self.secondNames[pageType] then
            self.title:setText(self.firstNames[componentType] .. self.secondNames[pageType])
          end
          self.curConfig = config
        end
      end
    end
  end
  for _, config in ipairs(self.PageBtns) do
    if config.btn then
      if config.type == pageType then
        config.btn:setSelected(true)
      else
        config.btn:setSelected(false)
      end
    end
  end
  if GetInst("MiniUIManager"):IsShown("ColorBoardAutoGen") then
    self:SwitchSelectColorStatus(true)
    GetInst("MiniUIManager"):CloseUI("ColorBoardAutoGen")
    if self.changeColor and self.changeColorMsg and self.changeColorId then
      local curNode = self.model:getNodeById(self.changeColorId)
      if curNode then
        self.msgHandler:dispatcher(self.changeColorMsg, {
          color = self.changeColor,
          componentId = self.changeColorId
        })
      end
    end
    self.changeColor = nil
    self.changeColorId = nil
    self.changeColorMsg = nil
  end
  self:SwitchSelectColorStatus(true)
  self.curPage = pageType
end

function PropertyUIMain:OnExit()
  for _, config in ipairs(self.PageConfigs) do
    if config.instance and config.instance.Remove then
      config.instance:Remove()
    end
  end
  if self.numberInput then
    self.numberInput:OnRemove()
  end
  if GetInst("MiniUIManager"):IsShown("ColorBoardAutoGen") then
    GetInst("MiniUIManager"):CloseUI("ColorBoardAutoGen")
  end
end

function PropertyUIMain:OnShowMaskPanel(type)
  if self.numberInputMask then
    self.numberInputMask:setVisible(true)
    self.panelType = type
  end
end

function PropertyUIMain:OnMaskPanelClick()
  if self.panelType == self.panelTypes.inputNumber then
    local msgHandle = GetInst("UgcMsgHandler"):GetGameSetting()
    local result = self.numberInput.result
    local uiNode = self.numberInput.callUINode
    msgHandle:dispatcher(GameBaseSettingUIDef.common.CLOSE_NUMBER_INPUT)
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_input_number_result, {result = result, uiNode = uiNode})
  elseif self.panelType == self.panelTypes.colorPanel then
  elseif self.panelType == self.panelTypes.comboboxPanel then
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.quick_btn_hide_combobox)
  elseif self.panelType == self.panelTypes.pivotPanel then
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.quick_btn_hide_set_pivot)
  end
  self.numberInputMask:setVisible(false)
  self.panelType = nil
end

function PropertyUIMain:OnTipsBoxHide()
  self.numberInputMask:setVisible(false)
  self.panelType = nil
end

function PropertyUIMain:SwitchSelectColorStatus(visible)
  if self.curPage and self.curConfig and self.curConfig.rootNode then
    self.curConfig.rootNode:setVisible(visible)
  end
  self.title:setVisible(visible)
  self.closeBtn:setVisible(visible)
end

function PropertyUIMain:OnShowColorPanel(param)
  if not param then
    return
  end
  if not GetInst("MiniUIManager"):IsShown("ColorBoardAutoGen") then
    local relationNode = self.rootNode:getChildByPath("node.n0")
    local pos = relationNode:localToGlobal({x = 0, y = 0})
    local color = {
      r = 255,
      g = 255,
      b = 255
    }
    if param.color then
      color = param.color
    end
    local curNode = self.model:getCurrentNodeData()
    if curNode then
      self.changeColorId = curNode.id
    end
    GetInst("MiniUIManager"):OpenUI("ColorBoardMain", "miniui/miniworld/ugc_colorboard", "ColorBoardAutoGen", {
      r = color.r,
      g = color.g,
      b = color.b,
      pos = pos,
      title = GetS(111911),
      FrameStrata = FS_HIGH,
      FrameLevel = 50,
      BoardType = 0,
      ColorType = 1,
      changeCallBack = function(data)
        self.changeColor = data.color
        self.changeColorMsg = param.touchEndEvent
        self:dispatcher(param.changeEvent, {
          color = data.color,
          componentId = param.componentId,
          id = param.componentId
        })
      end,
      endCallBack = function(data)
        self.changeColor = nil
        self.changeColorMsg = nil
        self.changeColorId = nil
        self:SwitchSelectColorStatus(true)
        self:dispatcher(param.touchEndEvent, {
          color = data.color,
          componentId = param.componentId,
          id = param.componentId
        })
      end
    })
    self:SwitchSelectColorStatus(false)
  else
    GetInst("MiniUIManager"):CloseUI("ColorBoardAutoGen")
    self:SwitchSelectColorStatus(true)
  end
end
