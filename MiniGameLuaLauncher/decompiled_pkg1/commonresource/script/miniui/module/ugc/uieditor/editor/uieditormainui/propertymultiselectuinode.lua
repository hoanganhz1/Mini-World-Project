local PropertyMultiSelectUINode = ClassEx("PropertyMultiSelectUINode", ClassList.UIEditorBaseNode)

function PropertyMultiSelectUINode:Init(param)
  local ret = self:initData(param)
  if not ret then
    return
  end
  self.model = param.model
  ret = self:initUI()
  if not ret then
    return
  end
  self:RegisterUIEvents()
end

function PropertyMultiSelectUINode:initData(param)
  if not param then
    return false
  end
  if not param.parent then
    return false
  end
  local parentComp = tolua.cast(param.parent, "miniui.GComponent")
  if not parentComp then
    return false
  end
  if type(parentComp.getParent) ~= "function" or not parentComp:getParent() then
    return false
  end
  self.parentComp = parentComp
  self:Hotfix()
  self.multNode = GetInst("UIEditorInfo"):GetMultNode()
  return true
end

function PropertyMultiSelectUINode:initUI()
  if not self.parentComp then
    return false
  end
  self.rootNode = UIPackage:createObject("UIEditor", "PropertyMultiSelectUINode")
  self.rootNode:setName("PropertyMultiSelectUINode")
  if not self.rootNode then
    return false
  end
  local normalTxtColor = {
    r = 44,
    g = 44,
    b = 44
  }
  if type(self.rootNode.getParent) == "function" and not self.rootNode:getParent() then
    self.parentComp:addChild(self.rootNode)
    self.rootNode:makeFullScreen()
  end
  self.widgets = {}
  self.widgets.closeBtn = self.rootNode:getChildByPath("title.close_btn")
  self.widgets.alignLeftBtn = self.rootNode:getChildByPath("attr_frame.align.align_left_btn")
  self.widgets.alignCenterHBtn = self.rootNode:getChildByPath("attr_frame.align.align_center_h_btn")
  self.widgets.alignRightBtn = self.rootNode:getChildByPath("attr_frame.align.align_right_btn")
  self.widgets.alignTopBtn = self.rootNode:getChildByPath("attr_frame.align.align_top_btn")
  self.widgets.alignCenterVBtn = self.rootNode:getChildByPath("attr_frame.align.align_center_v_btn")
  self.widgets.alignBottomBtn = self.rootNode:getChildByPath("attr_frame.align.align_bottom_btn")
  self.widgets.alignSpacedHBtn = self.rootNode:getChildByPath("attr_frame.align.align_spaced_h_btn")
  self.widgets.alignSpacedHTxt = self.rootNode:getChildByPath("attr_frame.align.n9")
  self.widgets.alignSpacedHTxt:setColor(normalTxtColor)
  self.widgets.alignSpacedVBtn = self.rootNode:getChildByPath("attr_frame.align.align_spaced_v_btn")
  self.widgets.alignSpacedVTxt = self.rootNode:getChildByPath("attr_frame.align.n10")
  self.widgets.alignSpacedVTxt:setColor(normalTxtColor)
  self.widgets.levelFront = self.rootNode:getChildByPath("attr_frame.level.front")
  self.widgets.levelFrontTxt = self.rootNode:getChildByPath("attr_frame.level.n5")
  self.widgets.levelBack = self.rootNode:getChildByPath("attr_frame.level.back")
  self.widgets.levelBackTxt = self.rootNode:getChildByPath("attr_frame.level.n6")
  self.widgets.levelMoveFront = self.rootNode:getChildByPath("attr_frame.level.move_front")
  self.widgets.levelMoveFrontTxt = self.rootNode:getChildByPath("attr_frame.level.n7")
  self.widgets.levelMoveBack = self.rootNode:getChildByPath("attr_frame.level.move_back")
  self.widgets.levelMoveBackTxt = self.rootNode:getChildByPath("attr_frame.level.n8")
  self.widgets.widthInputTxt = self.rootNode:getChildByPath("attr_frame.size.width_input_txt")
  self.widgets.heightInputTxt = self.rootNode:getChildByPath("attr_frame.size.height_input_txt")
  self.widgets.sizeWidthSubBtn = self.rootNode:getChildByPath("attr_frame.size.width_sub_btn")
  self.widgets.sizeWidthAddBtn = self.rootNode:getChildByPath("attr_frame.size.width_add_btn")
  self.widgets.sizeHeightSubBtn = self.rootNode:getChildByPath("attr_frame.size.height_sub_btn")
  self.widgets.sizeHeightAddBtn = self.rootNode:getChildByPath("attr_frame.size.height_add_btn")
  self.widgets.posXSubBtn = self.rootNode:getChildByPath("attr_frame.pos.x_sub_btn")
  self.widgets.posXAddBtn = self.rootNode:getChildByPath("attr_frame.pos.x_add_btn")
  self.widgets.posYSubBtn = self.rootNode:getChildByPath("attr_frame.pos.y_sub_btn")
  self.widgets.posYAddBtn = self.rootNode:getChildByPath("attr_frame.pos.y_add_btn")
  self.widgets.xInputTxt = self.rootNode:getChildByPath("attr_frame.pos.x_input_txt")
  self.widgets.yInputTxt = self.rootNode:getChildByPath("attr_frame.pos.y_input_txt")
  GetInst("MiniUIScheduler"):regPrivate(self.rootNode, function(dt)
    self:onUpdate(dt)
  end, 0.1)
  self:registerMsg()
  return true
end

function PropertyMultiSelectUINode:DoMsgHandler()
  local switch = {
    [UIEditorMsg.UIEDITOR_MSG.multi_select_attr_update_size] = function(eventName, param)
      if not self.visible then
        return
      end
      if type(param.width) ~= "number" or type(param.height) ~= "number" then
        return
      end
      if not self.widgets.widthInputTxt or not self.widgets.heightInputTxt then
        return
      end
      local widthComponentType = tolua.type(self.widgets.widthInputTxt)
      local heightComponentType = tolua.type(self.widgets.heightInputTxt)
      if widthComponentType ~= "miniui.GTextInput" or widthComponentType ~= "miniui.GTextInput" then
        return
      end
      self.widgets.widthInputTxt:setText(param.width)
      self.widgets.heightInputTxt:setText(param.height)
    end,
    [UIEditorMsg.UIEDITOR_MSG.multi_select_attr_update_pos] = function(eventName, param)
      if not self.visible then
        return
      end
      if type(param.x) ~= "number" or type(param.y) ~= "number" then
        return
      end
      if not self.widgets.xInputTxt or not self.widgets.yInputTxt then
        return
      end
      local xComponentType = tolua.type(self.widgets.xInputTxt)
      local yComponentType = tolua.type(self.widgets.yInputTxt)
      if xComponentType ~= "miniui.GTextInput" or yComponentType ~= "miniui.GTextInput" then
        return
      end
      self.widgets.xInputTxt:setText(param.x)
      self.widgets.yInputTxt:setText(param.y)
    end,
    [UIEditorMsg.UIEDITOR_MSG.select_ui_attr_change] = function(eventName, param)
      if not self.visible then
        return
      end
      if self.widgets.xInputTxt and param.x then
        self.widgets.xInputTxt:setText(string.format("%.1f", param.x))
      end
      if self.widgets.yInputTxt and param.y then
        self.widgets.yInputTxt:setText(string.format("%.1f", param.y))
      end
      if self.widgets.widthInputTxt and param.width then
        self.widgets.widthInputTxt:setText(string.format("%.1f", param.width))
      end
      if self.widgets.heightInputTxt and param.height then
        self.widgets.heightInputTxt:setText(string.format("%.1f", param.height))
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.select_ui_change_ok] = function(eventName, param)
      if not self.visible then
        return
      end
      if #self.multNode:GetSelectIds() < 2 then
        self:setVisible(false)
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.multi_select_attr_level_state_update] = function(eventName, param)
      if not self.visible then
        return
      end
      local normalColor = {
        r = 44,
        g = 44,
        b = 44
      }
      local unEnableColor = {
        r = 179,
        g = 179,
        b = 179
      }
      if self.widgets.levelFront then
        self.widgets.levelFront:setTouchable(param.front)
        self.widgets.levelFront:setAlpha(param.front and 1 or 0.7)
      end
      if self.widgets.levelFrontTxt then
        self.widgets.levelFrontTxt:setColor(param.front and normalColor or unEnableColor)
      end
      if self.widgets.levelBack then
        self.widgets.levelBack:setTouchable(param.back)
        self.widgets.levelBack:setAlpha(param.back and 1 or 0.7)
      end
      if self.widgets.levelBackTxt then
        self.widgets.levelBackTxt:setColor(param.back and normalColor or unEnableColor)
      end
      if self.widgets.levelMoveFront then
        self.widgets.levelMoveFront:setTouchable(param.frontStep)
        self.widgets.levelMoveFront:setAlpha(param.frontStep and 1 or 0.7)
      end
      if self.widgets.levelMoveFrontTxt then
        self.widgets.levelMoveFrontTxt:setColor(param.frontStep and normalColor or unEnableColor)
      end
      if self.widgets.levelMoveBack then
        self.widgets.levelMoveBack:setTouchable(param.backStep)
        self.widgets.levelMoveBack:setAlpha(param.backStep and 1 or 0.7)
      end
      if self.widgets.levelMoveBackTxt then
        self.widgets.levelMoveBackTxt:setColor(param.backStep and normalColor or unEnableColor)
      end
    end
  }
  return switch
end

function PropertyMultiSelectUINode:setVisible(visible)
  self.visible = visible
  if self.rootNode then
    self.rootNode:setVisible(visible)
  end
  if self.visible then
    self:OnShow()
  else
    self:OnHide()
  end
end

function PropertyMultiSelectUINode:isVisible()
  local bShow = self.visible
  return bShow
end

function PropertyMultiSelectUINode:AdjustCanvas()
  if not self.model then
    return
  end
  local multNode = self.model:GetMultNode()
  if not multNode then
    return
  end
  local megerNode = multNode:GetMegerZoneNode()
  if not megerNode or not megerNode.rootNode then
    return
  end
  local size = megerNode.rootNode:getSize()
  local pos1 = megerNode.rootNode:localToGlobal({
    y = 0,
    x = size.width
  })
  local pos2 = megerNode.rootNode:localToGlobal({y = 0, x = 0})
  local pos3 = megerNode.rootNode:localToGlobal({y = 0, x = 0})
  local pos4 = megerNode.rootNode:localToGlobal({
    y = size.height,
    x = size.width
  })
  local nodeX = math.max(pos1.x, pos2.x, pos3.x, pos4.x)
  local relationNode = self.rootNode:getChildByPath("bg")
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

function PropertyMultiSelectUINode:OnShow()
  self:AdjustCanvas()
  self:updateWidthByDelta(0)
  self:updateHeightByDelta(0)
  self:updateXByDelta(0)
  self:updateYByDelta(0)
  self.isSubWidthInUpdate = nil
  self.isAddWidthInUpdate = nil
  self.isSubHeightInUpdate = nil
  self.isAddHeightInUpdate = nil
  self.isSubXInUpdate = nil
  self.isAddXInUpdate = nil
  self.isSubYInUpdate = nil
  self.isAddYInUpdate = nil
  self.multNode:UpdateZoneRect()
  self.multNode:RefreshLayerCtrlState()
end

function PropertyMultiSelectUINode:OnHide()
  self.widthSubTouchTimeStamp = nil
  self.widthAddTouchTimeStamp = nil
  self.heightSubTouchTimeStamp = nil
  self.heightAddTouchTimeStamp = nil
  self.xSubTouchTimeStamp = nil
  self.xAddTouchTimeStamp = nil
  self.ySubTouchTimeStamp = nil
  self.yAddTouchTimeStamp = nil
end

function PropertyMultiSelectUINode:OnExit()
  self.parentComp = nil
  self.rootNode = nil
  self.widgets = nil
end

function PropertyMultiSelectUINode:RegisterUIEvents()
  self:AddEventListener(self.widgets.closeBtn, UIEventType_Click, function(obj, context)
    if self.closeBtnClick then
      self:closeBtnClick(obj, context)
    end
  end)
  self:AddEventListener(self.widgets.alignLeftBtn, UIEventType_Click, function(obj, context)
    if self.alignLeftBtnClick then
      self:alignLeftBtnClick(obj, context)
    end
  end)
  self:AddEventListener(self.widgets.alignCenterHBtn, UIEventType_Click, function(obj, context)
    if self.alignCenterHBtnClick then
      self:alignCenterHBtnClick(obj, context)
    end
  end)
  self:AddEventListener(self.widgets.alignRightBtn, UIEventType_Click, function(obj, context)
    if self.alignRightBtnClick then
      self:alignRightBtnClick(obj, context)
    end
  end)
  self:AddEventListener(self.widgets.alignTopBtn, UIEventType_Click, function(obj, context)
    if self.alignTopBtnClick then
      self:alignTopBtnClick(obj, context)
    end
  end)
  self:AddEventListener(self.widgets.alignCenterVBtn, UIEventType_Click, function(obj, context)
    if self.alignCenterVBtnClick then
      self:alignCenterVBtnClick(obj, context)
    end
  end)
  self:AddEventListener(self.widgets.alignBottomBtn, UIEventType_Click, function(obj, context)
    if self.alignBottomBtnClick then
      self:alignBottomBtnClick(obj, context)
    end
  end)
  self:AddEventListener(self.widgets.alignSpacedHBtn, UIEventType_Click, function(obj, context)
    if self.alignSpacedHBtnClick then
      self:alignSpacedHBtnClick(obj, context)
    end
  end)
  self:AddEventListener(self.widgets.alignSpacedVBtn, UIEventType_Click, function(obj, context)
    if self.alignSpacedVBtnClick then
      self:alignSpacedVBtnClick(obj, context)
    end
  end)
  self:AddEventListener(self.widgets.levelFront, UIEventType_Click, function(obj, context)
    if self.levelFrontClick then
      self:levelFrontClick(obj, context)
    end
  end)
  self:AddEventListener(self.widgets.levelBack, UIEventType_Click, function(obj, context)
    if self.levelBackClick then
      self:levelBackClick(obj, context)
    end
  end)
  self:AddEventListener(self.widgets.levelMoveFront, UIEventType_Click, function(obj, context)
    if self.levelMoveFrontClick then
      self:levelMoveFrontClick(obj, context)
    end
  end)
  self:AddEventListener(self.widgets.levelMoveBack, UIEventType_Click, function(obj, context)
    if self.levelMoveBackClick then
      self:levelMoveBackClick(obj, context)
    end
  end)
  self:AddEventListener(self.widgets.sizeWidthSubBtn, UIEventType_TouchBegin, function(obj, context)
    if self.sizeWidthSubBtnTouchBegin then
      self:sizeWidthSubBtnTouchBegin(obj, context)
    end
  end)
  self:AddEventListener(self.widgets.sizeWidthSubBtn, UIEventType_TouchEnd, function(obj, context)
    if self.sizeWidthSubBtnTouchEnd then
      self:sizeWidthSubBtnTouchEnd(obj, context)
    end
  end)
  self:AddEventListener(self.widgets.sizeWidthAddBtn, UIEventType_TouchBegin, function(obj, context)
    if self.sizeWidthAddBtnTouchBegin then
      self:sizeWidthAddBtnTouchBegin(obj, context)
    end
  end)
  self:AddEventListener(self.widgets.sizeWidthAddBtn, UIEventType_TouchEnd, function(obj, context)
    if self.sizeWidthAddBtnTouchEnd then
      self:sizeWidthAddBtnTouchEnd(obj, context)
    end
  end)
  self:AddEventListener(self.widgets.sizeHeightSubBtn, UIEventType_TouchBegin, function(obj, context)
    if self.sizeHeightSubBtnTouchBegin then
      self:sizeHeightSubBtnTouchBegin(obj, context)
    end
  end)
  self:AddEventListener(self.widgets.sizeHeightSubBtn, UIEventType_TouchEnd, function(obj, context)
    if self.sizeHeightSubBtnTouchEnd then
      self:sizeHeightSubBtnTouchEnd(obj, context)
    end
  end)
  self:AddEventListener(self.widgets.sizeHeightAddBtn, UIEventType_TouchBegin, function(obj, context)
    if self.sizeHeightAddBtnTouchBegin then
      self:sizeHeightAddBtnTouchBegin(obj, context)
    end
  end)
  self:AddEventListener(self.widgets.sizeHeightAddBtn, UIEventType_TouchEnd, function(obj, context)
    if self.sizeHeightAddBtnTouchEnd then
      self:sizeHeightAddBtnTouchEnd(obj, context)
    end
  end)
  self:AddEventListener(self.widgets.posXSubBtn, UIEventType_TouchBegin, function(obj, context)
    if self.posXSubBtnTouchBegin then
      self:posXSubBtnTouchBegin(obj, context)
    end
  end)
  self:AddEventListener(self.widgets.posXSubBtn, UIEventType_TouchEnd, function(obj, context)
    if self.posXSubBtnTouchEnd then
      self:posXSubBtnTouchEnd(obj, context)
    end
  end)
  self:AddEventListener(self.widgets.posXAddBtn, UIEventType_TouchBegin, function(obj, context)
    if self.posXAddBtnTouchBegin then
      self:posXAddBtnTouchBegin(obj, context)
    end
  end)
  self:AddEventListener(self.widgets.posXAddBtn, UIEventType_TouchEnd, function(obj, context)
    if self.posXAddBtnTouchEnd then
      self:posXAddBtnTouchEnd(obj, context)
    end
  end)
  self:AddEventListener(self.widgets.posYSubBtn, UIEventType_TouchBegin, function(obj, context)
    if self.posYSubBtnTouchBegin then
      self:posYSubBtnTouchBegin(obj, context)
    end
  end)
  self:AddEventListener(self.widgets.posYSubBtn, UIEventType_TouchEnd, function(obj, context)
    if self.posYSubBtnTouchEnd then
      self:posYSubBtnTouchEnd(obj, context)
    end
  end)
  self:AddEventListener(self.widgets.posYAddBtn, UIEventType_TouchBegin, function(context)
    if self.posYAddBtnTouchBegin then
      self:posYAddBtnTouchBegin(context)
    end
  end)
  self:AddEventListener(self.widgets.posYAddBtn, UIEventType_TouchEnd, function(context)
    if self.posYAddBtnTouchEnd then
      self:posYAddBtnTouchEnd(context)
    end
  end)
  self:AddEventListener(self.widgets.widthInputTxt, UIEventType_LostFocus, function(context)
    self:OnEditLostFocus(self.widgets.widthInputTxt, 1)
  end)
  self:AddEventListener(self.widgets.heightInputTxt, UIEventType_LostFocus, function(context)
    self:OnEditLostFocus(self.widgets.heightInputTxt, 2)
  end)
  self:AddEventListener(self.widgets.xInputTxt, UIEventType_LostFocus, function(context)
    self:OnEditLostFocus(self.widgets.xInputTxt, 3)
  end)
  self:AddEventListener(self.widgets.yInputTxt, UIEventType_LostFocus, function(context)
    self:OnEditLostFocus(self.widgets.yInputTxt, 4)
  end)
end

function PropertyMultiSelectUINode:OnEditLostFocus(editObj, attrIdx)
  local text = editObj:getText()
  local number = tonumber(text)
  if number then
    local value = math.floor(number + 0.5)
    local param = {}
    if attrIdx == 1 then
      param.width = value
    elseif attrIdx == 2 then
      param.height = value
    elseif attrIdx == 3 then
      param.x = value
    elseif attrIdx == 4 then
      param.y = value
    end
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.multi_select_attr_change_begin)
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.multi_select_attr_changing, param)
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.multi_select_attr_change_end)
  else
    self.multNode:UpdateZoneRect()
  end
end

function PropertyMultiSelectUINode:onUpdate(dt)
  local longPressTime = 0.5
  local deltyMaxValue = 30
  if type(self.widthSubTouchTimeStamp) == "number" then
    self.widthSubTouchTimeStamp = self.widthSubTouchTimeStamp + dt
  end
  if type(self.widthSubTouchTimeStamp) == "number" and longPressTime < self.widthSubTouchTimeStamp then
    self.isSubWidthInUpdate = true
    if self.widthSubAccum == nil then
      self.widthSubAccum = 0
    end
    self.widthSubAccum = self.widthSubAccum + 0.2
    self.widthSubAccum = math.pow(self.widthSubAccum, 1.01)
    if deltyMaxValue < self.widthSubAccum then
      self.widthSubAccum = deltyMaxValue
    end
    self:updateWidthByDelta(-self.widthSubAccum)
  end
  if type(self.widthAddTouchTimeStamp) == "number" then
    self.widthAddTouchTimeStamp = self.widthAddTouchTimeStamp + dt
  end
  if type(self.widthAddTouchTimeStamp) == "number" and longPressTime < self.widthAddTouchTimeStamp then
    self.isAddWidthInUpdate = true
    if self.widthAddAccum == nil then
      self.widthAddAccum = 0
    end
    self.widthAddAccum = self.widthAddAccum + 0.2
    self.widthAddAccum = math.pow(self.widthAddAccum, 1.05)
    self:updateWidthByDelta(self.widthAddAccum)
  end
  if type(self.heightSubTouchTimeStamp) == "number" then
    self.heightSubTouchTimeStamp = self.heightSubTouchTimeStamp + dt
  end
  if type(self.heightSubTouchTimeStamp) == "number" and longPressTime < self.heightSubTouchTimeStamp then
    self.isSubHeightInUpdate = true
    if self.heightSubAccum == nil then
      self.heightSubAccum = 0
    end
    self.heightSubAccum = self.heightSubAccum + 0.2
    self.heightSubAccum = math.pow(self.heightSubAccum, 1.05)
    self:updateHeightByDelta(-self.heightSubAccum)
  end
  if type(self.heightAddTouchTimeStamp) == "number" then
    self.heightAddTouchTimeStamp = self.heightAddTouchTimeStamp + dt
  end
  if type(self.heightAddTouchTimeStamp) == "number" and longPressTime < self.heightAddTouchTimeStamp then
    self.isAddHeightInUpdate = true
    if self.heightAddAccum == nil then
      self.heightAddAccum = 0
    end
    self.heightAddAccum = self.heightAddAccum + 0.2
    self.heightAddAccum = math.pow(self.heightAddAccum, 1.05)
    self:updateHeightByDelta(self.heightAddAccum)
  end
  if type(self.xSubTouchTimeStamp) == "number" then
    self.xSubTouchTimeStamp = self.xSubTouchTimeStamp + dt
  end
  if type(self.xSubTouchTimeStamp) == "number" and longPressTime < self.xSubTouchTimeStamp then
    self.isSubXInUpdate = true
    if self.xSubAccum == nil then
      self.xSubAccum = 0
    end
    self.xSubAccum = self.xSubAccum + 0.2
    self.xSubAccum = math.pow(self.xSubAccum, 1.05)
    self:updateXByDelta(-self.xSubAccum)
  end
  if type(self.xAddTouchTimeStamp) == "number" then
    self.xAddTouchTimeStamp = self.xAddTouchTimeStamp + dt
  end
  if type(self.xAddTouchTimeStamp) == "number" and longPressTime < self.xAddTouchTimeStamp then
    self.isAddXInUpdate = true
    if self.xAddAccum == nil then
      self.xAddAccum = 0
    end
    self.xAddAccum = self.xAddAccum + 0.2
    self.xAddAccum = math.pow(self.xAddAccum, 1.05)
    self:updateXByDelta(self.xAddAccum)
  end
  if type(self.ySubTouchTimeStamp) == "number" then
    self.ySubTouchTimeStamp = self.ySubTouchTimeStamp + dt
  end
  if type(self.ySubTouchTimeStamp) == "number" and longPressTime < self.ySubTouchTimeStamp then
    self.isSubYInUpdate = true
    if self.ySubAccum == nil then
      self.ySubAccum = 0
    end
    self.ySubAccum = self.ySubAccum + 0.2
    self.ySubAccum = math.pow(self.ySubAccum, 1.05)
    self:updateYByDelta(-self.ySubAccum)
  end
  if type(self.yAddTouchTimeStamp) == "number" then
    self.yAddTouchTimeStamp = self.yAddTouchTimeStamp + dt
  end
  if type(self.yAddTouchTimeStamp) == "number" and longPressTime < self.yAddTouchTimeStamp then
    self.isAddYInUpdate = true
    if self.yAddAccum == nil then
      self.yAddAccum = 0
    end
    self.yAddAccum = self.yAddAccum + 0.2
    self.yAddAccum = math.pow(self.yAddAccum, 1.05)
    self:updateYByDelta(self.yAddAccum)
  end
end

function PropertyMultiSelectUINode:updateWidthByDelta(delta)
  if type(delta) ~= "number" then
    return
  end
  if not self.widgets.widthInputTxt then
    return
  end
  local curValue = self.widgets.widthInputTxt:getText()
  local targetValue = delta
  if curValue and string.len(curValue) > 0 then
    targetValue = tonumber(curValue) + delta
  end
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.multi_select_attr_changing, {width = targetValue})
  targetValue = string.format("%.1f", targetValue)
  self.widgets.widthInputTxt:setText(targetValue)
end

function PropertyMultiSelectUINode:updateHeightByDelta(delta)
  if type(delta) ~= "number" then
    return
  end
  if not self.widgets.heightInputTxt then
    return
  end
  local curValue = self.widgets.heightInputTxt:getText()
  local targetValue = delta
  if curValue and string.len(curValue) > 0 then
    targetValue = tonumber(curValue) + delta
  end
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.multi_select_attr_changing, {height = targetValue})
  targetValue = string.format("%.1f", targetValue)
  self.widgets.heightInputTxt:setText(targetValue)
end

function PropertyMultiSelectUINode:updateXByDelta(delta)
  if type(delta) ~= "number" then
    return
  end
  if not self.widgets.xInputTxt then
    return
  end
  local curValue = self.widgets.xInputTxt:getText()
  local targetValue = delta
  if curValue and string.len(curValue) > 0 then
    targetValue = tonumber(curValue) + delta
  end
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.multi_select_attr_changing, {x = targetValue})
  targetValue = string.format("%.1f", targetValue)
  self.widgets.xInputTxt:setText(targetValue)
end

function PropertyMultiSelectUINode:updateYByDelta(delta)
  if type(delta) ~= "number" then
    return
  end
  if not self.widgets.yInputTxt then
    return
  end
  local curValue = self.widgets.yInputTxt:getText()
  local targetValue = delta
  if curValue and string.len(curValue) > 0 then
    targetValue = tonumber(curValue) + delta
  end
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.multi_select_attr_changing, {y = targetValue})
  targetValue = string.format("%.1f", targetValue)
  self.widgets.yInputTxt:setText(targetValue)
end

function PropertyMultiSelectUINode:sizeWidthSubBtnTouchBegin(context)
  self.widthSubTouchTimeStamp = 0
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.multi_select_attr_change_begin)
end

function PropertyMultiSelectUINode:sizeWidthSubBtnTouchEnd(context)
  self.widthSubTouchTimeStamp = nil
  if not self.isSubWidthInUpdate then
    self:updateWidthByDelta(-1)
  end
  if self.isSubWidthInUpdate then
    self.widthSubAccum = nil
  end
  self.isSubWidthInUpdate = nil
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.multi_select_attr_change_end)
end

function PropertyMultiSelectUINode:sizeWidthAddBtnTouchBegin(context)
  self.widthAddTouchTimeStamp = 0
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.multi_select_attr_change_begin)
end

function PropertyMultiSelectUINode:sizeWidthAddBtnTouchEnd(context)
  self.widthAddTouchTimeStamp = nil
  if not self.isAddWidthInUpdate then
    self:updateWidthByDelta(1)
  end
  if self.isAddWidthInUpdate then
    self.widthAddAccum = nil
  end
  self.isAddWidthInUpdate = nil
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.multi_select_attr_change_end)
end

function PropertyMultiSelectUINode:sizeHeightSubBtnTouchBegin(context)
  self.heightSubTouchTimeStamp = 0
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.multi_select_attr_change_begin)
end

function PropertyMultiSelectUINode:sizeHeightSubBtnTouchEnd(context)
  self.heightSubTouchTimeStamp = nil
  if not self.isSubHeightInUpdate then
    self:updateHeightByDelta(-1)
  end
  if self.isSubHeightInUpdate then
    self.heightSubAccum = nil
  end
  self.isSubHeightInUpdate = nil
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.multi_select_attr_change_end)
end

function PropertyMultiSelectUINode:sizeHeightAddBtnTouchBegin(context)
  self.heightAddTouchTimeStamp = 0
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.multi_select_attr_change_begin)
end

function PropertyMultiSelectUINode:sizeHeightAddBtnTouchEnd(context)
  self.heightAddTouchTimeStamp = nil
  if not self.isAddHeightInUpdate then
    self:updateHeightByDelta(1)
  end
  if self.isAddHeightInUpdate then
    self.heightAddAccum = nil
  end
  self.isAddHeightInUpdate = nil
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.multi_select_attr_change_end)
end

function PropertyMultiSelectUINode:posXSubBtnTouchBegin(context)
  self.xSubTouchTimeStamp = 0
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.multi_select_attr_change_begin)
end

function PropertyMultiSelectUINode:posXSubBtnTouchEnd(context)
  self.xSubTouchTimeStamp = nil
  if not self.isSubXInUpdate then
    self:updateXByDelta(-1)
  end
  if self.isSubXInUpdate then
    self.xSubAccum = nil
  end
  self.isSubXInUpdate = nil
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.multi_select_attr_change_end)
end

function PropertyMultiSelectUINode:posXAddBtnTouchBegin(context)
  self.xAddTouchTimeStamp = 0
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.multi_select_attr_change_begin)
end

function PropertyMultiSelectUINode:posXAddBtnTouchEnd(context)
  self.xAddTouchTimeStamp = nil
  if not self.isAddXInUpdate then
    self:updateXByDelta(1)
  end
  if self.isAddXInUpdate then
    self.xAddAccum = nil
  end
  self.isAddXInUpdate = nil
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.multi_select_attr_change_end)
end

function PropertyMultiSelectUINode:posYSubBtnTouchBegin(context)
  self.ySubTouchTimeStamp = 0
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.multi_select_attr_change_begin)
end

function PropertyMultiSelectUINode:posYSubBtnTouchEnd(context)
  self.ySubTouchTimeStamp = nil
  if not self.isSubYInUpdate then
    self:updateYByDelta(-1)
  end
  if self.isSubYInUpdate then
    self.ySubAccum = nil
  end
  self.isSubYInUpdate = nil
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.multi_select_attr_change_end)
end

function PropertyMultiSelectUINode:posYAddBtnTouchBegin(context)
  self.yAddTouchTimeStamp = 0
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.multi_select_attr_change_begin)
end

function PropertyMultiSelectUINode:posYAddBtnTouchEnd(context)
  self.yAddTouchTimeStamp = nil
  if not self.isAddYInUpdate then
    self:updateYByDelta(1)
  end
  if self.isAddYInUpdate then
    self.yAddAccum = nil
  end
  self.isAddYInUpdate = nil
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.multi_select_attr_change_end)
end

function PropertyMultiSelectUINode:closeBtnClick(eventName)
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.multi_select_attr_frame_hide)
end

function PropertyMultiSelectUINode:alignLeftBtnClick(eventName)
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.multi_select_attr_align_left)
end

function PropertyMultiSelectUINode:alignCenterHBtnClick(eventName)
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.multi_select_attr_align_h_center)
end

function PropertyMultiSelectUINode:alignRightBtnClick(eventName)
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.multi_select_attr_align_right)
end

function PropertyMultiSelectUINode:alignTopBtnClick(eventName)
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.multi_select_attr_align_top)
end

function PropertyMultiSelectUINode:alignCenterVBtnClick(eventName)
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.multi_select_attr_align_v_center)
end

function PropertyMultiSelectUINode:alignBottomBtnClick(eventName)
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.multi_select_attr_align_bottom)
end

function PropertyMultiSelectUINode:alignSpacedHBtnClick(eventName)
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.multi_select_attr_spaced_h)
end

function PropertyMultiSelectUINode:alignSpacedVBtnClick(eventName)
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.multi_select_attr_spaced_v)
end

function PropertyMultiSelectUINode:levelFrontClick(eventName)
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.multi_select_attr_level_front)
end

function PropertyMultiSelectUINode:levelBackClick(eventName)
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.multi_select_attr_level_back)
end

function PropertyMultiSelectUINode:levelMoveFrontClick(eventName)
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.multi_select_attr_level_move_front)
end

function PropertyMultiSelectUINode:levelMoveBackClick(eventName)
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.multi_select_attr_level_move_back)
end
