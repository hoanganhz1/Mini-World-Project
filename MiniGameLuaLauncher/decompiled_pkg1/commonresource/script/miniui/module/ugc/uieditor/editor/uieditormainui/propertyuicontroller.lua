local PropertyUIController = ClassEx("PropertyUIController", ClassList.UIEditorBaseNode)
local PRESS_INTERVAL = 0.5
local PRESS_TIMES = 10
local PRESS_POWER = 1.05
local PRESS_RATE = 0.25
local PRESS_MAX = 30

function PropertyUIController:Init(param)
  self._model = ClassList.PropertyUIModel.new(param)
  self._model:SetContrller(self)
  self._NewView = ClassList.PropertyUIMain.new(param)
  self._NewView:SetController(self)
  self:InitData(param)
  self:InitUI()
end

function PropertyUIController:InitData(param)
  if not param then
    return
  end
  self.parent = param.parent
  self.model = param.model
  self.visible = true
  self.offset = {x = 0, y = 0}
end

function PropertyUIController:InitUI()
  self.rootNode = UIPackage:createObject("UIEditor", "PropertyUINode")
  if not self.rootNode then
    return
  end
  self.rootNode:setName("PropertyUIController")
  self:registerMsg()
  self.parent:addChild(self.rootNode)
  self.rootNode:makeFullScreen()
  self.NewRootNode = UIPackage:createObject("UIEditor", "PropertyUIMain")
  self.NewRootNode:setName("PropertyUIMain")
  self.parent:addChild(self.NewRootNode)
  self._NewView:InitUI(self.NewRootNode)
end

function PropertyUIController:RefreshUI()
  local data = self._model:GetData()
  local length = self._model:GetStateListLenght()
  self.offset = self:GetParentsPosOffset(data)
  self._NewView:RefreshUI(data)
  local location = GetInst("UIEditorInfo"):getSideStatus()
  self:SetLocation(location)
end

function PropertyUIController:OnExit()
  self.helpPanel = nil
  self.alignPanel = nil
  self.relationPanel = nil
  print("PropertyUIController:OnExit")
end

function PropertyUIController:ButtonAddListener(button, callback, param)
  if button then
    self:AddEventListener(button, UIEventType_Click, function(context)
      callback(button, context, self, param)
    end)
  else
  end
end

function PropertyUIController:ButtonAddListener2(button, callback1, callback2, callback3, param)
  if button then
    self:AddEventListener(button, UIEventType_TouchBegin, function(context)
      callback2(button, context, self, param)
    end)
    self:AddEventListener(button, UIEventType_TouchEnd, function(context)
      callback3(button, context, self, param)
    end)
  else
  end
end

function PropertyUIController:ComboboxAddListener(combobox, callback, param)
  if combobox then
    self:AddEventListener(combobox, UIEventType_Changed, function(context)
      callback(combobox, context, self, param)
    end)
  else
  end
end

function PropertyUIController:SwitchAddListener(switchBtn, callback, param)
  if switchBtn then
    self:AddEventListener(switchBtn, UIEventType_Changed, function(context)
      callback(switchBtn, context, self, param)
    end)
  end
end

function PropertyUIController:TextFieldAddListener(textfield, callbackFocus, callbackLostFocus)
  self:AddEventListener(textfield, UIEventType_GainFocus, function(context)
    callbackFocus(textfield, context, self)
  end)
  self:AddEventListener(textfield, UIEventType_LostFocus, function(context)
    callbackLostFocus(textfield, context, self)
  end)
end

function PropertyUIController:reset()
  self.scene = nil
  self.list:release()
  self.list = nil
end

function PropertyUIController:setVisible(visible)
  self.visible = visible
  if self.rootNode then
    self.rootNode:setVisible(false)
    self._NewView:SetVisible(visible)
  end
  if visible then
    if self._model and self._model.GetData then
      local data = self._model:GetData()
      if data then
        local param = {
          standby1 = data.uiType
        }
        g_developerUI:StandReportEvent("UIEDIT_SETTINGSPANEL", "-", "view", param)
      end
    end
    self:RefreshUI()
  end
end

function PropertyUIController:isVisible()
  local bShow = self.visible
  return bShow
end

function PropertyUIController:DoMsgHandler()
  local switch = {
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_scale_x] = function(eventName, param)
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_scale_y] = function(eventName, param)
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_color] = function(eventName, param)
    end,
    [UIEditorMsg.UIEDITOR_MSG.show_helppanel_popup] = function(eventName, param)
      if self.helpPanel then
        self.helpPanel:Show(param)
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.hide_helppanel_popup] = function(eventName, param)
      if self.helpPanel then
        self.helpPanel:Hide()
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.show_alignpanel_popup] = function(eventName, param)
      if self.alignPanel then
        self.alignPanel:Show(param)
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.hide_alignpanel_popup] = function(eventName, param)
      if self.alignPanel then
        self.alignPanel:Hide()
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.show_relationpanel_popup] = function(eventName, param)
      if self.relationPanel then
        self.relationPanel:Show(param)
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.hide_relationpanel_popup] = function(eventName, param)
      if self.relationPanel then
        self.relationPanel:Hide()
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.toggle_main_ui_side_step2] = function(eventName, param)
      self:SetLocation(param)
    end,
    [UIEditorMsg.UIEDITOR_MSG.choose_ui_drag_start] = function(eventName, param)
      self:OnMoveStart()
    end,
    [UIEditorMsg.UIEDITOR_MSG.choose_ui_drag_end] = function(eventName, param)
      self:OnMoveEnd()
    end,
    [UIEditorMsg.UIEDITOR_MSG.ui_op_drag_node_begin] = function(eventName, param)
      self:OnMoveStart()
    end,
    [UIEditorMsg.UIEDITOR_MSG.ui_op_drag_node_end] = function(eventName, param)
      self:OnMoveEnd()
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_angle_ctl_drag_start] = function(eventName, param)
      self:OnMoveStart()
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_angle_ctl_drag_end] = function(eventName, param)
      self:OnMoveEnd()
    end
  }
  return switch
end

function PropertyUIController:ShowAlignPanel(button_align)
  if self.alignPanel then
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.show_alignpanel_popup, {item = button_align})
  end
end

function PropertyUIController:ShowRelationPanel(button_relation)
  if self.relationPanel then
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.show_relationpanel_popup, {item = button_relation})
  end
end

function PropertyUIController:OnButtonClose(context, node)
  node:setVisible(false)
  if self._model and self._model.GetData then
    local data = self._model:GetData()
    if data then
      local param = {
        standby1 = data.uiType
      }
      g_developerUI:StandReportEvent("UIEDIT_SETTINGSPANEL", "Close", "click", param)
    end
  end
end

function PropertyUIController:OnButtonTrans(context, node)
  node:dispatcher(UIEditorMsg.UIEDITOR_MSG.toggle_main_ui_side_step1)
  if self._model and self._model.GetData then
    local data = self._model:GetData()
    if data then
      local param = {
        standby1 = data.uiType
      }
      g_developerUI:StandReportEvent("UIEDIT_SETTINGSPANEL", "SwitchLocation", "click", param)
    end
  end
end

function PropertyUIController:SetLocation(location)
end

function PropertyUIController:OnButtonColorDown(context, node)
  node:ShowColorPanel()
end

function PropertyUIController:GetParentsPosOffset(nodeData)
  local offset = {x = 0, y = 0}
  local recursion
  
  function recursion(nodeData, self_offset)
    if nodeData.parent then
      local parent_offset = {
        x = nodeData.parent.attrs.x,
        y = nodeData.parent.attrs.y
      }
      self_offset.x = self_offset.x + parent_offset.x
      self_offset.y = self_offset.y + parent_offset.y
      recursion(nodeData.parent, self_offset)
    else
      return
    end
  end
  
  if nodeData then
    recursion(nodeData, offset)
  end
  return offset
end

function PropertyUIController:OnAddX(context, node, value)
  local data = node._model:GetData()
  if data and data.attrs then
    local x = data.attrs.x + value
    node:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_pos_ctl, {x = x})
  else
  end
end

function PropertyUIController:OnAddXTouchBegin(context, node, value)
  node:OnAddX(nil, node, 1)
  if not node.addx_touch_key then
    local times = 1
    node.addx_touch_key = GetInst("MiniUIScheduler"):regGloabel(function()
      times = math.pow(times + PRESS_RATE, PRESS_POWER)
      if times > PRESS_MAX then
        times = PRESS_MAX
      end
      node.OnAddX(nil, nil, node, math.floor(times))
    end, 1 / PRESS_TIMES, 100, PRESS_INTERVAL, false)
  end
end

function PropertyUIController:OnAddXTouchEnd(context, node, value)
  if node.addx_touch_key then
    GetInst("MiniUIScheduler"):unreg(node.addx_touch_key)
    node.addx_touch_key = nil
  end
end

function PropertyUIController:OnSubX(context, node, value)
  local data = node._model:GetData()
  if data and data.attrs then
    local x = data.attrs.x - value
    node:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_pos_ctl, {x = x})
  else
  end
end

function PropertyUIController:OnSubXTouchBegin(context, node, value)
  node:OnSubX(nil, node, 1)
  if not node.subx_touch_key then
    local times = 1
    node.subx_touch_key = GetInst("MiniUIScheduler"):regGloabel(function()
      times = math.pow(times + PRESS_RATE, PRESS_POWER)
      if times > PRESS_MAX then
        times = PRESS_MAX
      end
      node.OnSubX(nil, nil, node, math.floor(times))
    end, 1 / PRESS_TIMES, 100, PRESS_INTERVAL, false)
  end
end

function PropertyUIController:OnSubXTouchEnd(context, node, value)
  if node.subx_touch_key then
    GetInst("MiniUIScheduler"):unreg(node.subx_touch_key)
    node.subx_touch_key = nil
  end
end

function PropertyUIController:OnEditXFocus(context, node)
end

function PropertyUIController:OnEditXLostFocus(context, node)
  local text = self:getText()
  local number = tonumber(text)
  if number then
    if node.offset then
      local winwidth = node._view:GetRootSize().width - 10
      if winwidth < number + node.offset.x then
        number = winwidth - node.offset.x
      end
      if number + node.offset.x < 0 then
        number = 0 - node.offset.x
      end
    end
    node:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_pos_ctl, {
      x = math.floor(number + 0.5)
    })
  else
    local data = node._model:GetData()
    node._view:UISetPosX(data.attrs.x)
  end
end

function PropertyUIController:OnAddY(context, node, value)
  local data = node._model:GetData()
  if data and data.attrs then
    local y = data.attrs.y + value
    node:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_pos_ctl, {y = y})
  else
  end
end

function PropertyUIController:OnAddYTouchBegin(context, node, value)
  node:OnAddY(nil, node, 1)
  if not node.addy_touch_key then
    local times = 1
    node.addy_touch_key = GetInst("MiniUIScheduler"):regGloabel(function()
      times = math.pow(times + PRESS_RATE, PRESS_POWER)
      if times > PRESS_MAX then
        times = PRESS_MAX
      end
      node.OnAddY(nil, nil, node, math.floor(times))
    end, 1 / PRESS_TIMES, 100, PRESS_INTERVAL, false)
  end
end

function PropertyUIController:OnAddYTouchEnd(context, node, value)
  if node.addy_touch_key then
    GetInst("MiniUIScheduler"):unreg(node.addy_touch_key)
    node.addy_touch_key = nil
  end
end

function PropertyUIController:OnSubY(context, node, value)
  local data = node._model:GetData()
  if data and data.attrs then
    local y = data.attrs.y - value
    node:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_pos_ctl, {y = y})
  else
  end
end

function PropertyUIController:OnSubYTouchBegin(context, node, value)
  node:OnSubY(nil, node, 1)
  if not node.suby_touch_key then
    local times = 1
    node.suby_touch_key = GetInst("MiniUIScheduler"):regGloabel(function()
      times = math.pow(times + PRESS_RATE, PRESS_POWER)
      if times > PRESS_MAX then
        times = PRESS_MAX
      end
      node.OnSubY(nil, nil, node, math.floor(times))
    end, 1 / PRESS_TIMES, 100, PRESS_INTERVAL, false)
  end
end

function PropertyUIController:OnSubYTouchEnd(context, node, value)
  if node.suby_touch_key then
    GetInst("MiniUIScheduler"):unreg(node.suby_touch_key)
    node.suby_touch_key = nil
  end
end

function PropertyUIController:OnEditYFocus(context, node)
end

function PropertyUIController:OnEditYLostFocus(context, node)
  local text = self:getText()
  local number = tonumber(text)
  if number then
    if node.offset then
      local winheight = node._view:GetRootSize().height - 10
      if winheight < number + node.offset.y then
        number = winheight - node.offset.y
      end
      if number + node.offset.y < 0 then
        number = 0 - node.offset.y
      end
    end
    node:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_pos_ctl, {
      y = math.floor(number + 0.5)
    })
  else
    local data = node._model:GetData()
    node._view:UISetPosY(data.attrs.y)
  end
end

function PropertyUIController:OnAddWidth(context, node, value)
  local data = node._model:GetData()
  if data and data.attrs then
    local width = data.attrs.width + value
    node:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_size_ctl, {width = width})
  else
  end
end

function PropertyUIController:OnAddWidthTouchBegin(context, node, value)
  node:OnAddWidth(nil, node, 1)
  if not node.addwidth_touch_key then
    local times = 1
    node.addwidth_touch_key = GetInst("MiniUIScheduler"):regGloabel(function()
      times = math.pow(times + PRESS_RATE, PRESS_POWER)
      if times > PRESS_MAX then
        times = PRESS_MAX
      end
      node.OnAddWidth(nil, nil, node, math.floor(times))
    end, 1 / PRESS_TIMES, 100, PRESS_INTERVAL, false)
  end
end

function PropertyUIController:OnAddWidthTouchEnd(context, node, value)
  if node.addwidth_touch_key then
    GetInst("MiniUIScheduler"):unreg(node.addwidth_touch_key)
    node.addwidth_touch_key = nil
  end
end

function PropertyUIController:OnSubWidth(context, node, value)
  local data = node._model:GetData()
  if data and data.attrs then
    local width = data.attrs.width - value
    if width < 0 then
      width = 0
    end
    node:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_size_ctl, {width = width})
  else
  end
end

function PropertyUIController:OnSubWidthTouchBegin(context, node, value)
  node:OnSubWidth(nil, node, 1)
  if not node.subwidth_touch_key then
    local times = 1
    node.subwidth_touch_key = GetInst("MiniUIScheduler"):regGloabel(function()
      times = math.pow(times + PRESS_RATE, PRESS_POWER)
      if times > PRESS_MAX then
        times = PRESS_MAX
      end
      node.OnSubWidth(nil, nil, node, math.floor(times))
    end, 1 / PRESS_TIMES, 100, PRESS_INTERVAL, false)
  end
end

function PropertyUIController:OnSubWidthTouchEnd(context, node, value)
  if node.subwidth_touch_key then
    GetInst("MiniUIScheduler"):unreg(node.subwidth_touch_key)
    node.subwidth_touch_key = nil
  end
end

function PropertyUIController:OnEditWidthFocus(context, node)
end

function PropertyUIController:OnEditWidthLostFocus(context, node)
  local text = self:getText()
  local number = tonumber(text)
  if number then
    node:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_size_ctl, {width = number})
  else
    local data = node._model:GetData()
    node._view:UISetWidth(data.attrs.width)
  end
end

function PropertyUIController:OnAddHeight(context, node, value)
  local data = node._model:GetData()
  if data and data.attrs then
    local height = data.attrs.height + value
    node:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_size_ctl, {height = height})
  else
  end
end

function PropertyUIController:OnAddHeightTouchBegin(context, node, value)
  node:OnAddHeight(nil, node, 1)
  if not node.addheight_touch_key then
    local times = 1
    node.addheight_touch_key = GetInst("MiniUIScheduler"):regGloabel(function()
      times = math.pow(times + PRESS_RATE, PRESS_POWER)
      if times > PRESS_MAX then
        times = PRESS_MAX
      end
      node.OnAddHeight(nil, nil, node, math.floor(times))
    end, 1 / PRESS_TIMES, 100, PRESS_INTERVAL, false)
  end
end

function PropertyUIController:OnAddHeightTouchEnd(context, node, value)
  if node.addheight_touch_key then
    GetInst("MiniUIScheduler"):unreg(node.addheight_touch_key)
    node.addheight_touch_key = nil
  end
end

function PropertyUIController:OnSubHeight(context, node, value)
  local data = node._model:GetData()
  if data and data.attrs then
    local height = data.attrs.height - value
    if height < 0 then
      height = 0
    end
    node:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_size_ctl, {height = height})
  else
  end
end

function PropertyUIController:OnSubHeightTouchBegin(context, node, value)
  node:OnSubHeight(nil, node, value)
  if not node.subheight_touch_key then
    local times = 1
    node.subheight_touch_key = GetInst("MiniUIScheduler"):regGloabel(function()
      times = math.pow(times + PRESS_RATE, PRESS_POWER)
      if times > PRESS_MAX then
        times = PRESS_MAX
      end
      node.OnSubHeight(nil, nil, node, math.floor(times))
    end, 1 / PRESS_TIMES, 100, PRESS_INTERVAL, false)
  end
end

function PropertyUIController:OnSubHeightTouchEnd(context, node, value)
  if node.subheight_touch_key then
    GetInst("MiniUIScheduler"):unreg(node.subheight_touch_key)
    node.subheight_touch_key = nil
  end
end

function PropertyUIController:OnEditHeightFocus(context, node)
end

function PropertyUIController:OnEditHeightLostFocus(context, node)
  local text = self:getText()
  local number = tonumber(text)
  if number then
    node:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_size_ctl, {height = number})
  else
    local data = node._model:GetData()
    node._view:UISetHeight(data.attrs.height)
  end
end

function PropertyUIController:OnCopyStrid(context, node, strid)
  GetClientInfo():clickCopy(tostring(strid))
  ShowGameTipsWithoutFilter(GetS(13061))
end

function PropertyUIController:OnChangePic(context, node, value)
  local param = {}
  param.openType = 3
  param.model = node.model
  
  function param.callbackSelectItem(_type, _url, b_add, resid)
    if nil ~= resid then
      node:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_texture, {url = _url, id = resid})
    end
  end
  
  node:dispatcher(UIEditorMsg.UIEDITOR_MSG.open_pic_selector, param)
end

function PropertyUIController:OnScaleTypeChanged(context, node, param)
  if self and self.getSelectedIndex then
    local index = self:getSelectedIndex()
    node:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_scale_type, index)
  end
end

function PropertyUIController:OnHorizontalChanged(context, node, param)
  if self and self.getSelectedIndex then
    local index = self:getSelectedIndex()
    node:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_align_horizontal_ctl, index)
  end
end

function PropertyUIController:OnVerticalChanged(context, node, param)
  if self and self.getSelectedIndex then
    local index = self:getSelectedIndex()
    node:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_align_vertical_ctl, index)
  end
end

function PropertyUIController:OnShowChanged(context, node, param)
  if self and self.getSelectedIndex then
    local index = self:getSelectedIndex()
    node:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_platform_show, index)
  end
end

function PropertyUIController:SwitchLocal2KeyboardType(keyboardType)
  local kbt = UGCENUM.KEYBOARDTYPE.KT_ANY
  if 0 == keyboardType then
    kbt = UGCENUM.KEYBOARDTYPE.KT_ANY
  elseif 1 == keyboardType then
    kbt = UGCENUM.KEYBOARDTYPE.KT_NUMERIC
  elseif 2 == keyboardType then
    kbt = UGCENUM.KEYBOARDTYPE.KT_LETTER
  end
  return kbt
end

function PropertyUIController:SwitchKeyboardType2Local(keyboardType)
  local kbt = 0
  if UGCENUM.KEYBOARDTYPE.KT_ANY == keyboardType then
    kbt = 0
  elseif UGCENUM.KEYBOARDTYPE.KT_LETTER == keyboardType then
    kbt = 2
  elseif UGCENUM.KEYBOARDTYPE.KT_NUMERIC == keyboardType then
    kbt = 1
  end
  return kbt
end

function PropertyUIController:OnKeyboardTypeChanged(context, node, param)
  if self and self.getSelectedIndex then
    local index = self:getSelectedIndex()
    local keyboardType = node:SwitchLocal2KeyboardType(index)
    node:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_keyboardtype_ctl, keyboardType)
  end
end

function PropertyUIController:OnAddTextSize(context, node, value)
  local data = node._model:GetData()
  if data and data.attrs then
    local textsize = data.attrs.fontSize + 1
    if 400 < textsize then
      textsize = 400
    end
    node:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_text_size_ctl, textsize)
  else
  end
end

function PropertyUIController:OnAddTextSizeTouchBegin(context, node, value)
  node:OnAddTextSize(nil, node, value)
  if not node.addtextsize_touch_key then
    local times = 1
    node.addtextsize_touch_key = GetInst("MiniUIScheduler"):regGloabel(function()
      times = math.pow(times + PRESS_RATE, PRESS_POWER)
      if times > PRESS_MAX then
        times = PRESS_MAX
      end
      node.OnAddTextSize(nil, nil, node, math.floor(times))
    end, 1 / PRESS_TIMES, 100, PRESS_INTERVAL, false)
  end
end

function PropertyUIController:OnAddTextSizeTouchEnd(context, node, value)
  if node.addtextsize_touch_key then
    GetInst("MiniUIScheduler"):unreg(node.addtextsize_touch_key)
    node.addtextsize_touch_key = nil
  end
end

function PropertyUIController:OnSubTextSize(context, node, value)
  local data = node._model:GetData()
  if data and data.attrs then
    local textsize = data.attrs.fontSize - 1
    if textsize < 0 then
      textsize = 0
    end
    node:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_text_size_ctl, textsize)
  else
  end
end

function PropertyUIController:OnSubTextSizeTouchBegin(context, node, value)
  node:OnSubTextSize(nil, node, value)
  if not node.subtextsize_touch_key then
    local times = 1
    node.subtextsize_touch_key = GetInst("MiniUIScheduler"):regGloabel(function()
      times = math.pow(times + PRESS_RATE, PRESS_POWER)
      if times > PRESS_MAX then
        times = PRESS_MAX
      end
      node.OnSubTextSize(nil, nil, node, math.floor(times))
    end, 1 / PRESS_TIMES, 100, PRESS_INTERVAL, false)
  end
end

function PropertyUIController:OnSubTextSizeTouchEnd(context, node, value)
  if node.subtextsize_touch_key then
    GetInst("MiniUIScheduler"):unreg(node.subtextsize_touch_key)
    node.subtextsize_touch_key = nil
  end
end

function PropertyUIController:OnEditTextSizeFocus(context, node)
end

function PropertyUIController:OnEditTextSizeLostFocus(context, node)
  local text = self:getText()
  local number = tonumber(text)
  if number then
    if 400 < number then
      number = 400
    end
    node:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_text_size_ctl, number)
  end
end

local rowspace = 0

function PropertyUIController:OnAddTextRow(context, node, value)
  rowspace = rowspace + 1
  node:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_row_space, rowspace)
end

function PropertyUIController:OnSubTextRow(context, node, value)
  rowspace = rowspace - 1
  if rowspace < 0 then
    rowspace = 0
  end
  node:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_row_space, rowspace)
end

function PropertyUIController:OnEditRowFocus(context, node)
end

function PropertyUIController:OnEditRowLostFocus(context, node)
  local text = self:getText()
  local number = tonumber(text)
  if number then
    node:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_row_space, number)
  end
end

local columnspace = 0

function PropertyUIController:OnAddTextColumn(context, node, value)
  columnspace = columnspace + 1
  node:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_column_space, columnspace)
end

function PropertyUIController:OnSubTextColumn(context, node, value)
  columnspace = columnspace - 1
  if columnspace < 0 then
    columnspace = 0
  end
  node:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_column_space, columnspace)
end

function PropertyUIController:OnEditColumnFocus(context, node)
end

function PropertyUIController:OnEditColumnLostFocus(context, node)
  local text = self:getText()
  local number = tonumber(text)
  if number then
    node:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_column_space, number)
  end
end

function PropertyUIController:OnAddAlpha(context, node, value)
  local data = node._model:GetData()
  if data and data.attrs then
    local alpha = data.attrs.alpha + value
    if 100 < alpha then
      alpha = 100
    end
    node:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_alpha_ctl, alpha)
  else
  end
end

function PropertyUIController:OnAddAlphaTouchBegin(context, node, value)
  node:OnAddAlpha(nil, node, 1)
  if not node.addalpha_touch_key then
    local times = 1
    node.addalpha_touch_key = GetInst("MiniUIScheduler"):regGloabel(function()
      times = math.pow(times + PRESS_RATE, PRESS_POWER)
      if times > PRESS_MAX / 5 then
        times = PRESS_MAX / 5
      end
      node.OnAddAlpha(nil, nil, node, math.floor(times))
    end, 1 / PRESS_TIMES, 100, PRESS_INTERVAL, false)
  end
end

function PropertyUIController:OnAddAlphaTouchEnd(context, node, value)
  if node.addalpha_touch_key then
    GetInst("MiniUIScheduler"):unreg(node.addalpha_touch_key)
    node.addalpha_touch_key = nil
  end
end

function PropertyUIController:OnSubAlpha(context, node, value)
  local data = node._model:GetData()
  if data and data.attrs then
    local alpha = data.attrs.alpha - value
    if alpha < 0 then
      alpha = 0
    end
    node:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_alpha_ctl, alpha)
  else
  end
end

function PropertyUIController:OnSubAlphaTouchBegin(context, node, value)
  node:OnSubAlpha(nil, node, 1)
  if not node.subalpha_touch_key then
    local times = 1
    node.subalpha_touch_key = GetInst("MiniUIScheduler"):regGloabel(function()
      times = math.pow(times + PRESS_RATE, PRESS_POWER)
      if times > PRESS_MAX / 5 then
        times = PRESS_MAX / 5
      end
      node.OnSubAlpha(nil, nil, node, math.floor(times))
    end, 1 / PRESS_TIMES, 100, PRESS_INTERVAL, false)
  end
end

function PropertyUIController:OnSubAlphaTouchEnd(context, node, value)
  if node.subalpha_touch_key then
    GetInst("MiniUIScheduler"):unreg(node.subalpha_touch_key)
    node.subalpha_touch_key = nil
  end
end

function PropertyUIController:OnEditAlphaFocus(context, node)
end

function PropertyUIController:OnEditAlphaLostFocus(context, node)
  local text = self:getText()
  local number = tonumber(text)
  if number and 0 <= number and number <= 100 then
    node:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_alpha_ctl, number)
  else
    local data = node._model:GetData()
    node._view:UISetAlpha(data.attrs.alpha)
  end
end

function PropertyUIController:OnAddAngle(context, node, value)
  local data = node._model:GetData()
  if data and data.attrs then
    local angle = data.attrs.angle + value
    if 360 < angle then
      angle = 1
    end
    node:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_angle_ctl, angle)
  else
  end
end

function PropertyUIController:OnAddAngleTouchBegin(context, node, value)
  node:OnAddAngle(nil, node, 1)
  if not node.addangle_touch_key then
    local times = 1
    node.addangle_touch_key = GetInst("MiniUIScheduler"):regGloabel(function()
      times = math.pow(times + PRESS_RATE, PRESS_POWER)
      if times > PRESS_MAX then
        times = PRESS_MAX
      end
      node.OnAddAngle(nil, nil, node, math.floor(times))
    end, 1 / PRESS_TIMES, -1, PRESS_INTERVAL, false)
  end
end

function PropertyUIController:OnAddAngleTouchEnd(context, node, value)
  if node.addangle_touch_key then
    GetInst("MiniUIScheduler"):unreg(node.addangle_touch_key)
    node.addangle_touch_key = nil
  end
end

function PropertyUIController:OnSubAngle(context, node, value)
  local data = node._model:GetData()
  if data and data.attrs then
    local angle = data.attrs.angle - value
    if angle < 0 then
      angle = 359
    end
    node:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_angle_ctl, angle)
  else
  end
end

function PropertyUIController:OnSubAngleTouchBegin(context, node, value)
  node:OnSubAngle(nil, node, 1)
  if not node.subangle_touch_key then
    local times = 1
    node.subangle_touch_key = GetInst("MiniUIScheduler"):regGloabel(function()
      times = math.pow(times + PRESS_RATE, PRESS_POWER)
      if times > PRESS_MAX then
        times = PRESS_MAX
      end
      node.OnSubAngle(nil, nil, node, math.floor(times))
    end, 1 / PRESS_TIMES, -1, PRESS_INTERVAL, false)
  end
end

function PropertyUIController:OnSubAngleTouchEnd(context, node, value)
  if node.subangle_touch_key then
    GetInst("MiniUIScheduler"):unreg(node.subangle_touch_key)
    node.subangle_touch_key = nil
  end
end

function PropertyUIController:OnEditAngleFocus(context, node)
end

function PropertyUIController:OnEditAngleLostFocus(context, node)
  local text = self:getText()
  local number = tonumber(text)
  if number then
    node:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_angle_ctl, number)
  else
    local data = node._model:GetData()
    node._view:UISetAngle(data.attrs.angle)
  end
end

function PropertyUIController:OnEditNameFocus(context)
end

function PropertyUIController:OnEditNameLostFocus(context, node)
  local text = self:getText()
  text = DefMgr:filterString(text, false)
  node._view:UISetName(text)
  node:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_name_ctl, text)
end

function PropertyUIController:OnEditContentFocus(context, node)
  if ResourceCenterInputDisabled("") and node and node._view and node._view.UIContent_SetLostFocus then
    node._view:UIContent_SetLostFocus()
  end
end

function PropertyUIController:OnEditContentLostFocus(context, node)
  local text = self:getText()
  text = DefMgr:filterString(text, false)
  node._view:UISetContent(text)
  node:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_txt_ctl, text)
end

function PropertyUIController:OnMoveStart()
end

function PropertyUIController:OnMoveEnd()
end

function PropertyUIController:OnButtonHelpDown(context, node, param)
  node:dispatcher(UIEditorMsg.UIEDITOR_MSG.show_helppanel_popup, param)
end

function PropertyUIController:OnButtonAlignDown(context, node, param)
  node:ShowAlignPanel(param)
end

function PropertyUIController:OnButtonRelationDown(context, node, param)
  node:ShowRelationPanel(param)
end

function PropertyUIController:OnButtonSync(context, node, param)
  if node and node._model then
    local data = node._model:GetData()
    if data then
      node:dispatcher(UIEditorMsg.UIEDITOR_MSG.ui_pgtate_node_syn, {
        id = data.id
      })
    end
  end
end

function PropertyUIController:OnButtonVisible(context, node, param)
  if node and node._model then
    local data = node._model:GetData()
    if data then
      local visible = not data.attrs.visible
      node:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_visible_ctl, {visible = visible})
    end
  end
end

function PropertyUIController:OnTextAlignChanged(context, node, param)
  if self and self.getSelectedIndex then
    local index = self:getSelectedIndex()
    local pivotDatas = {
      [0] = {x = 0, y = 0},
      [1] = {x = 0.5, y = 0},
      [2] = {x = 1, y = 0},
      [3] = {x = 0, y = 0.5},
      [4] = {x = 0.5, y = 0.5},
      [5] = {x = 1, y = 0.5},
      [6] = {x = 0, y = 1},
      [7] = {x = 0.5, y = 1},
      [8] = {x = 1, y = 1}
    }
    local data = node._model:GetData()
    if data then
      local newPivotX = pivotDatas[index].x
      local newPivotY = pivotDatas[index].y
      if data.pComponentNode and data.pComponentNode.rootNode then
        local rootNode = data.pComponentNode.rootNode
        local oldPivotX = data.attrs.pivotX
        local oldPivotY = data.attrs.pivotY
        data.pComponentNode:setPivot(oldPivotX, oldPivotY, true)
        local size = rootNode:getSize()
        local pos = rootNode:localToGlobal({
          x = (newPivotX - oldPivotX) * size.width,
          y = (newPivotY - oldPivotY) * size.height
        })
        local localPos = rootNode:getParent():globalToLocal(pos)
        node:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_node_pivot_ctl, {
          pivotX = newPivotX,
          pivotY = newPivotY,
          x = localPos.x,
          y = localPos.y
        })
      end
    end
  end
end

function PropertyUIController:OnOverflowSwitch(context, node, param)
  if self and self.isSelected then
    local isSelected = self:isSelected()
    local switch = HIDDEN_OverflowType
    if isSelected then
      switch = VISIBLE_OverflowType
    end
    node:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_iscrop_ctl, switch)
  end
end

function PropertyUIController:OnButtonStrechDown(context, node, param)
  if param == 1 then
    node:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_stretch_height)
  elseif param == 2 then
    node:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_stretch_all)
  elseif param == 3 then
    node:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_stretch_width)
  end
end

function PropertyUIController:OnShortcutFocus(context, node)
end

function PropertyUIController:OnShortcutLostFocus(context, node)
  local text = self:getText()
  local number_str = string.byte(text)
  local number = tonumber(number_str)
  if number and 97 <= number and number <= 122 then
    local str = string.char(number - 32)
    self:setText(str)
  elseif number and 65 <= number and number <= 90 then
    number = number + 32
  end
  if number and number >= InputKeyCode.SDLK_a and number <= InputKeyCode.SDLK_z then
    node:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_btn_key_bind_ctl, number)
  end
  if "" == text then
    node:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_btn_key_bind_ctl, 0)
  end
end

function PropertyUIController:escKeyboardTouch()
  if self.helpPanel then
    self.helpPanel:Hide()
  end
  if self.alignPanel then
    self.alignPanel:Hide()
  end
  if self.relationPanel then
    self.relationPanel:Hide()
  end
  self:setVisible(false)
  return true
end
