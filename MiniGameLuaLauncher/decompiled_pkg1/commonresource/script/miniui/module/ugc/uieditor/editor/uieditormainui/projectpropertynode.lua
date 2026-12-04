local ProjectPropertyNode = ClassEx("ProjectPropertyNode", ClassList.UIEditorBaseNode)

function ProjectPropertyNode:Init(param)
  self:initData(param)
  self:initUI()
end

function ProjectPropertyNode:initData(param)
  self.parent = param.parent
  self.model = GetInst("UIEditorModelManager"):getCurOpenModel()
  self.multNode = self.model:GetMultNode()
end

function ProjectPropertyNode:OnExit()
  self.data = {}
  self.model = nil
  self.parent = nil
  print("ProjectPropertyNode:OnExit")
end

function ProjectPropertyNode:initUI()
  local rootNode = UIPackage:createObject("UIEditor", "projectMain")
  rootNode:setName("ProjectPropertyNode")
  self.parent:addChild(rootNode)
  rootNode:makeFullScreen()
  rootNode:addRelation(self.parent, Width_RelationType)
  rootNode:addRelation(self.parent, Height_RelationType)
  self.rootNode = rootNode
  self:registerMsg()
  self:Hotfix()
  self.mainView = self.rootNode:getChild("n0")
  self.content = self.rootNode:getChildByPath("n0.n7")
  self.close_button = self.rootNode:getChildByPath("n0.closeButton")
  self.edit_name = self.content:getChildByPath("name.input_name")
  self.btn_mouse = self.content:getChildByPath("mouse.btn_mouse")
  self.btn_when_open = self.content:getChildByPath("switch.btn_when_open")
  self.btn_sub_layer = self.content:getChildByPath("level.btn_sub_layer")
  self.btn_add_layer = self.content:getChildByPath("level.btn_add_layer")
  self.layer_number = self.content:getChildByPath("level.layer_number")
  self.bg_color_text = self.content:getChildByPath("bgColor.n6")
  self.btn_bg_color = self.content:getChildByPath("bgColor.n8")
  self.btn_mask_open = self.content:getChildByPath("mask.btn_when_open")
  self.btn_touch_open = self.content:getChildByPath("maskSwitch.btn_when_open")
  self:AddEventListener(self.close_button, UIEventType_Click, function(context)
    self:setVisible(false)
  end)
  self:AddEventListener(self.btn_mouse, UIEventType_Click, function(context)
    local selected = not self.model:getOpenShowMouse()
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_page_open_show_mouse, selected)
  end)
  self:AddEventListener(self.btn_when_open, UIEventType_Click, function(context)
    local selected = not self.model:getOpenOtherCloseMe()
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_page_open_other_close_me, selected)
  end)
  self:AddEventListener(self.edit_name, UIEventType_GainFocus, function(context)
  end)
  self:AddEventListener(self.edit_name, UIEventType_LostFocus, function(context)
    local text = self.edit_name:getText()
    local clampedText = GetInst("UGCCommon"):ClampString(text, 30, 10)
    if clampedText ~= text then
      self.edit_name:setText(clampedText)
    end
    local strText = ReplaceFilterString(text)
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_page_name, strText)
  end)
  self:AddEventListener(self.btn_sub_layer, UIEventType_TouchBegin, function(context)
    self:LongTouchTimer(-1)
  end)
  self:AddEventListener(self.btn_sub_layer, UIEventType_TouchEnd, function(context)
    if not self.longTouchBegin then
      local layerNum = tonumber(self.layer_number:getText())
      self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_page_layer, layerNum - 1)
    end
    self:LongTouchTimerEnd()
  end)
  self:AddEventListener(self.btn_add_layer, UIEventType_TouchBegin, function(context)
    self:LongTouchTimer(1)
  end)
  self:AddEventListener(self.btn_add_layer, UIEventType_TouchEnd, function(context)
    if not self.longTouchBegin then
      local layerNum = tonumber(self.layer_number:getText())
      self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_page_layer, layerNum + 1)
    end
    self:LongTouchTimerEnd()
  end)
  self:AddEventListener(self.layer_number, UIEventType_GainFocus, function(context)
    self:LongTouchTimerEnd()
  end)
  self:AddEventListener(self.layer_number, UIEventType_LostFocus, function(context)
    local layerNum = tonumber(self.layer_number:getText())
    if layerNum then
      layerNum = math.floor(layerNum)
      self.layer_number:setText(tostring(layerNum))
      self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_page_layer, layerNum)
    else
      self.layer_number:setText(tostring(self.model:getLayerLevel()))
    end
    self:LongTouchTimerEnd()
  end)
  local bgColorSetNode = self.content:getChildByPath("bgColor.n4")
  self:AddEventListener(self.btn_bg_color, UIEventType_Click, function(context)
    local gpos = bgColorSetNode:localToGlobal({
      x = bgColorSetNode:getWidth() + 25,
      y = bgColorSetNode:getHeight()
    })
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.quick_btn_show_bg_color, {pos = gpos})
  end)
  self:AddEventListener(self.btn_mask_open, UIEventType_Click, function(context)
    local switch = self.model:getMaskSwitch()
    self.model:setMaskSwitch(not switch)
    self:SyncMask()
  end)
  self:AddEventListener(self.btn_touch_open, UIEventType_Click, function(context)
    local switch = self.model:getMaskTouchSwitch()
    self.model:setMaskTouchSwitch(not switch)
    self:SyncMaskTouch()
  end)
  self:refreshUI()
  self:setVisible(false)
end

function ProjectPropertyNode:LongTouchTimer(arrow)
  self:LongTouchTimerEnd()
  self.longTouchBegin = false
  local offsetVal = 1
  local baseNumber = self.model:getLayerLevel()
  self.longTimer = GetInst("MiniUIScheduler"):regGloabel(function()
    offsetVal = math.pow(offsetVal + 0.2, 1.05)
    if 30 < offsetVal then
      offsetVal = 30
    end
    self.longTouchBegin = true
    baseNumber = baseNumber + arrow * math.floor(offsetVal)
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_page_layer, baseNumber)
  end, 0.1, 100, 0.5, false)
end

function ProjectPropertyNode:LongTouchTimerEnd()
  if self.longTimer then
    GetInst("MiniUIScheduler"):unreg(self.longTimer)
    self.longTimer = nil
  end
end

function ProjectPropertyNode:refreshUI()
  self:SetName()
  self:SyncMouseSet()
  self:SyncWhenOpenNewViewSet()
  self:SyncLayerNumber()
  self:SyncBgColor()
  self:SyncMask()
  self:SyncMaskTouch()
end

function ProjectPropertyNode:SetName(name)
  if name == nil then
    name = self.model:getName()
  end
  if name then
    self.edit_name:setText(name)
  end
end

function ProjectPropertyNode:SyncMouseSet(flg)
  if flg == nil then
    flg = self.model:getOpenShowMouse()
  end
  if flg then
    self.btn_mouse:setIcon("ui://UIEditor/img_switch_sel")
  else
    self.btn_mouse:setIcon("ui://UIEditor/img_switch_normal")
  end
end

function ProjectPropertyNode:SyncWhenOpenNewViewSet(flg)
  if flg == nil then
    flg = self.model:getOpenOtherCloseMe()
  end
  if flg then
    self.btn_when_open:setIcon("ui://UIEditor/img_switch_sel")
  else
    self.btn_when_open:setIcon("ui://UIEditor/img_switch_normal")
  end
end

function ProjectPropertyNode:SyncLayerNumber(layerNumber)
  if layerNumber == nil then
    layerNumber = self.model:getLayerLevel()
  end
  if layerNumber then
    self.layer_number:setText("" .. layerNumber)
  end
end

function ProjectPropertyNode:SyncBgColor(idx)
  local cfg = {
    GetS(120002),
    GetS(120003),
    GetS(120004)
  }
  local setVal = idx or self.model:getSetVal(UIEditorDef.SET_VAL_KEY.project_bg_color)
  self.bg_color_text:setText(cfg[tonumber(setVal) or 1])
end

function ProjectPropertyNode:SyncMask()
  local maskSwitch = self.model:getMaskSwitch()
  self.btn_mask_open:setSelected(maskSwitch)
  local status = self.content:getController("status")
  if maskSwitch then
    status:setSelectedIndex(0)
  else
    status:setSelectedIndex(1)
  end
end

function ProjectPropertyNode:SyncMaskTouch()
  local maskTouch = self.model:getMaskTouchSwitch()
  self.btn_touch_open:setSelected(maskTouch)
end

function ProjectPropertyNode:setVisible(flg)
  self.rootNode:setVisible(flg)
  self.visible = flg
  if flg then
    self:refreshUI()
  end
end

function ProjectPropertyNode:escKeyboardTouch()
  self:setVisible(false)
  return true
end

function ProjectPropertyNode:isVisible()
  local bShow = self.visible
  return bShow
end

function ProjectPropertyNode:OnMoveStart()
  if self.mainView then
    self.mainView:setAlpha(0.2)
  end
end

function ProjectPropertyNode:OnMoveEnd()
  if self.mainView then
    self.mainView:setAlpha(1)
  end
end

function ProjectPropertyNode:DoMsgHandler()
  local switch = {
    [UIEditorMsg.UIEDITOR_MSG.set_page_open_show_mouse] = function(eventName, param)
      if not self.visible then
        return
      end
      self:SyncMouseSet(param)
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_page_open_other_close_me] = function(eventName, param)
      if not self.visible then
        return
      end
      self:SyncWhenOpenNewViewSet(param)
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_page_name] = function(eventName, param)
      if not self.visible then
        return
      end
      self:SetName(param)
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_page_layer] = function(eventName, param)
      if not self.visible then
        return
      end
      self:SyncLayerNumber(param)
    end,
    [UIEditorMsg.UIEDITOR_MSG.choose_ui_drag_start] = function(eventName, param)
      if not self.visible then
        return
      end
      self:OnMoveStart()
    end,
    [UIEditorMsg.UIEDITOR_MSG.choose_ui_drag_end] = function(eventName, param)
      if not self.visible then
        return
      end
      self:OnMoveEnd()
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_angle_ctl_drag_start] = function(eventName, param)
      if not self.visible then
        return
      end
      self:OnMoveStart()
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_angle_ctl_drag_end] = function(eventName, param)
      if not self.visible then
        return
      end
      self:OnMoveEnd()
    end,
    [UIEditorMsg.UIEDITOR_MSG.ui_op_drag_node_begin] = function(eventName, param)
      if not self.visible then
        return
      end
      self:OnMoveStart()
    end,
    [UIEditorMsg.UIEDITOR_MSG.ui_op_drag_node_end] = function(eventName, param)
      if not self.visible then
        return
      end
      self:OnMoveEnd()
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_page_layer_color] = function(eventName, param)
      self:SyncBgColor(param)
    end
  }
  return switch
end
