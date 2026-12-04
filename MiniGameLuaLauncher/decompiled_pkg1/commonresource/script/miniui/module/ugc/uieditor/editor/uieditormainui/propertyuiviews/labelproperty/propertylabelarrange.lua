local PropertyLabelArrange = ClassEx("PropertyLabelArrange", ClassList.UIEditorBaseNode)
local bit = require("bit")
local PRESS_INTERVAL = 0.5
local PRESS_TIMES = 10
local PRESS_POWER = 1.05
local PRESS_RATE = 0.25
local PRESS_MAX = 30

function PropertyLabelArrange:Init(param)
  if param.rootNode then
    self.rootNode = param.rootNode
  end
  self:InitData()
  self:InitUI()
  self:registerMsg()
end

function PropertyLabelArrange:Show(param)
  self.componentType = param.componentType
  self.data = param.data
  self.rootNode:setVisible(true)
  self:RefreshUI()
end

function PropertyLabelArrange:Hide()
  self.rootNode:setVisible(false)
end

function PropertyLabelArrange:Remove()
  if self.gameBaseMsgHandle then
    self.gameBaseMsgHandle:unregByEventTab()
    self.gameBaseMsgHandle = nil
  end
end

function PropertyLabelArrange:InitData()
  self.pivotData = {
    [0] = {
      [0] = GetS(305028),
      [1] = GetS(305031),
      [2] = GetS(305034)
    },
    [1] = {
      [0] = GetS(305029),
      [1] = GetS(305032),
      [2] = GetS(305035)
    },
    [2] = {
      [0] = GetS(305030),
      [1] = GetS(305033),
      [2] = GetS(305036)
    }
  }
  self._model = GetInst("UIEditorModelManager"):getCurOpenModel()
  self.gameBaseMsgHandle = GetInst("UgcMsgHandler"):GetGameSetting()
  local msgTab = {
    [GameBaseSettingUIDef.common.NUMBER_INPUT_RES] = function(eventName, param)
      local uiNode = param.uiNode
      uiNode:setText(tostring(param.result))
    end
  }
  self.gameBaseMsgHandle:regByEventTab(msgTab)
end

function PropertyLabelArrange:ShowNumberInputPanel(param)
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

function PropertyLabelArrange:InitUI()
  if not self.rootNode then
    return
  end
  GetInst("UGCCommon"):SetScrollPaneAndroidParam(self.rootNode)
  self:InitSize()
  self:InitPos()
  self.pivot = self.rootNode:getChild("pivot")
  local title = self.pivot:getChild("title")
  if title then
    title:setText(GetS(305027))
  end
  self.pivotAdjust = self.pivot:getChild("outline")
  local btn = self.pivotAdjust:getChild("btn")
  self:AddEventListener(btn, UIEventType_Click, function(context)
    local index = 0
    if self.data.attrs.pivotX and self.data.attrs.pivotY then
      index = self.data.attrs.pivotY * 2 * 3 + self.data.attrs.pivotX * 2
    end
    local gpos = self:GetOffsetPos(self.pivotAdjust)
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.quick_btn_show_set_pivot, {
      pos = gpos,
      selectIdx = index,
      isRightAlign = true
    })
  end)
  self.level = self.rootNode:getChild("level")
  local btn = self.level:getChild("front")
  self:AddEventListener(btn, UIEventType_Click, function(context)
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.multi_select_attr_level_front)
  end)
  self.frontBtn = btn
  local btn = self.level:getChild("back")
  self:AddEventListener(btn, UIEventType_Click, function(context)
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.multi_select_attr_level_back)
  end)
  self.backBtn = btn
  local btn = self.level:getChild("move_front")
  self:AddEventListener(btn, UIEventType_Click, function(context)
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.multi_select_attr_level_move_front)
  end)
  self.moveFrontBtn = btn
  local btn = self.level:getChild("move_back")
  self:AddEventListener(btn, UIEventType_Click, function(context)
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.multi_select_attr_level_move_back)
  end)
  self.moveBackBtn = btn
  self.levelFrontTxt = self.level:getChildByPath("n5")
  self.levelBackTxt = self.level:getChildByPath("n6")
  self.levelMoveFrontTxt = self.level:getChildByPath("n7")
  self.levelMoveBackTxt = self.level:getChildByPath("n8")
  self.align = self.rootNode:getChild("align")
  local btn = self.align:getChild("align_left_btn")
  self:AddEventListener(btn, UIEventType_Click, function(context)
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.multi_select_attr_align_left)
  end)
  local btn = self.align:getChild("align_center_h_btn")
  self:AddEventListener(btn, UIEventType_Click, function(context)
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.multi_select_attr_align_h_center)
  end)
  local btn = self.align:getChild("align_right_btn")
  self:AddEventListener(btn, UIEventType_Click, function(context)
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.multi_select_attr_align_right)
  end)
  local btn = self.align:getChild("align_top_btn")
  self:AddEventListener(btn, UIEventType_Click, function(context)
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.multi_select_attr_align_top)
  end)
  local btn = self.align:getChild("align_center_v_btn")
  self:AddEventListener(btn, UIEventType_Click, function(context)
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.multi_select_attr_align_v_center)
  end)
  local btn = self.align:getChild("align_bottom_btn")
  self:AddEventListener(btn, UIEventType_Click, function(context)
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.multi_select_attr_align_bottom)
  end)
  local btn = self.align:getChild("align_spaced_h_btn")
  self:AddEventListener(btn, UIEventType_Click, function(context)
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.multi_select_attr_spaced_h)
  end)
  local btn = self.align:getChild("align_spaced_v_btn")
  self:AddEventListener(btn, UIEventType_Click, function(context)
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.multi_select_attr_spaced_v)
  end)
  self.rotate = self.rootNode:getChild("rotate")
  self.rotateSlider = self.rotate:getChild("slider")
  GetInst("UGCCommon"):SetSliderOperateOffset(self.rotateSlider)
  self.rotateValue = self.rotateSlider:getChild("value")
  local btn = self.rotate:getChild("shrink_btn")
  self:AddEventListener(btn, UIEventType_Click, function(context)
    if not btn:isSelected() then
      local controller = self.rotate:getController("shrink")
      if self.componentType == UICOMPONENT_LABEL or self.componentType == UICOMPONENT_INPUT then
        controller:setSelectedIndex(2)
      else
        controller:setSelectedIndex(0)
      end
    end
  end)
  local btn = self.rotate:getChild("flipHorizontal")
  self:AddEventListener(btn, UIEventType_Click, function(context)
    local flip = bit.bxor(self.data.attrs.flip, DEVUI_HORIZONTAL_FLIPTYPE)
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_flip_ctl, flip)
  end)
  local btn = self.rotate:getChild("flipVertical")
  self:AddEventListener(btn, UIEventType_Click, function(context)
    local flip = bit.bxor(self.data.attrs.flip, DEVUI_VERTICAL_FLIPTYPE)
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_flip_ctl, flip)
  end)
  self:AddSliderEvent({
    slider = self.rotateSlider,
    changeCB = function(context)
      local curValue = self.rotateSlider:getValue()
      if type(curValue) ~= "number" then
        return
      end
      if curValue < self.rotateSlider:getMin() or curValue > self.rotateSlider:getMax() then
        return
      end
      self.rotateValue:setText(tostring(math.floor(curValue)))
      if self.data and self.data.pComponentNode then
        self.data.pComponentNode:setRotation(math.floor(curValue))
        self.data.pComponentNode:changeSelPos()
      end
    end,
    touchEndCB = function(context)
      local curValue = self.rotateSlider:getValue()
      if type(curValue) ~= "number" then
        return
      end
      if curValue < self.rotateSlider:getMin() or curValue > self.rotateSlider:getMax() then
        return
      end
      self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_angle_ctl, math.floor(curValue))
    end,
    inputCB = function(context)
      self:ShowNumberInputPanel({
        node = self.rotateValue,
        minValue = 0,
        maxValue = 360,
        defaultValue = self.data.attrs.angle,
        customData = "rotate"
      })
    end
  })
  self.scaleMode = self.rootNode:getChild("scale_mode")
  local btn = self.scaleMode:getChild("shrink_btn")
  self:AddEventListener(btn, UIEventType_Click, function(context)
    self:RefreshScale9GridStatus()
  end)
  local btn = self.scaleMode:getChild("scaleType"):getChild("btn")
  self:AddEventListener(btn, UIEventType_Click, function(context)
    local gpos = self:GetOffsetPos(btn)
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.quick_btn_show_set_scale9Grid_type, {pos = gpos, isRightAlign = true})
  end)
  local btn = self.scaleMode:getChild("scale9Grid"):getChild("btn")
  self:AddEventListener(btn, UIEventType_Click, function(context)
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.quick_btn_show_set_scale9Grid_size)
  end)
end

function PropertyLabelArrange:RefreshScale9GridStatus()
  local btn = self.scaleMode:getChild("shrink_btn")
  local controller = self.scaleMode:getController("shrink")
  if self.componentType == UICOMPONENT_TEXTURE or self.componentType == UICOMPONENT_BUTTON then
    if btn:isSelected() then
      controller:setSelectedIndex(1)
    elseif self.data.attrs.scale9GridSwitch == DEVUI_SCALE9_OPEN then
      controller:setSelectedIndex(0)
    else
      controller:setSelectedIndex(2)
    end
  else
    controller:setSelectedIndex(3)
  end
end

function PropertyLabelArrange:InitSize()
  local sizeRoot = self.rootNode:getChild("size")
  self.widthInput = sizeRoot:getChildByPath("width_input_txt")
  self.heightInput = sizeRoot:getChildByPath("height_input_txt")
  local widthMaskBtn = sizeRoot:getChildByPath("width_input_mask")
  self:AddEventListener(widthMaskBtn, UIEventType_Click, function(context)
    self:ShowNumberInputPanel({
      node = self.widthInput,
      minValue = 0,
      maxValue = 4096,
      defaultValue = self.data.attrs.width,
      customData = "width"
    })
  end)
  local heightMaskBtn = sizeRoot:getChildByPath("height_input_mask")
  self:AddEventListener(heightMaskBtn, UIEventType_Click, function(context)
    self:ShowNumberInputPanel({
      node = self.heightInput,
      minValue = 0,
      maxValue = 4096,
      defaultValue = self.data.attrs.height,
      customData = "height"
    })
  end)
  local widthSubBtn = sizeRoot:getChildByPath("width_sub_btn")
  self:SetTouchEvent(widthSubBtn, function(times, event)
    self:AdjustSize({
      width = -times,
      height = 0
    }, event)
  end)
  local widthAddBtn = sizeRoot:getChildByPath("width_add_btn")
  self:SetTouchEvent(widthAddBtn, function(times, event)
    self:AdjustSize({width = times, height = 0}, event)
  end)
  local heightSubBtn = sizeRoot:getChildByPath("height_sub_btn")
  self:SetTouchEvent(heightSubBtn, function(times, event)
    self:AdjustSize({
      width = 0,
      height = -times
    }, event)
  end)
  local heightAddBtn = sizeRoot:getChildByPath("height_add_btn")
  self:SetTouchEvent(heightAddBtn, function(times, event)
    self:AdjustSize({width = 0, height = times}, event)
  end)
  local sizeType = sizeRoot:getChild("n28")
  local relaType = sizeRoot:getChild("n53")
  local valueWidth = sizeRoot:getChild("valueWidth")
  local valueHeight = sizeRoot:getChild("valueHeight")
  sizeType:getChild("title"):setText(GetS(6107))
  relaType:getChild("title"):setText(GetS(100951))
  valueWidth:getChild("title"):setText(GetS(679))
  valueHeight:getChild("title"):setText(GetS(4538))
  local sizeTypeBtn = sizeType:getChild("btn")
  self:AddEventListener(sizeTypeBtn, UIEventType_Click, function(context)
    local gpos = sizeType:localToGlobal({
      x = sizeType:getWidth() + 25,
      y = relaType:getHeight()
    })
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.quick_btn_show_size_type, {pos = gpos})
  end)
  local relaTypebtn = relaType:getChild("btn")
  self:AddEventListener(relaTypebtn, UIEventType_Click, function(context)
    local gpos = relaType:localToGlobal({
      x = relaType:getWidth() + 25,
      y = relaType:getHeight()
    })
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.quick_btn_show_size_relation, {pos = gpos})
  end)
  self.sizeTypeText = sizeType:getChild("value")
  self.sizeRelaTypeText = relaType:getChild("value")
  local widthValueInputbtn = valueWidth:getChild("input_mask")
  self:AddEventListener(widthValueInputbtn, UIEventType_Click, function(context)
    self:ShowNumberInputPanel({
      node = widthValueInputbtn,
      minValue = 0,
      maxValue = 4096,
      defaultValue = self.data:GetSizeToParentWidth(),
      customData = "widthToParent"
    })
  end)
  local btn = valueWidth:getChild("btn")
  self:AddEventListener(btn, UIEventType_Click, function(context)
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_relation_value_is_per_ctl, {index = 1})
  end)
  local heightValueInputbtn = valueHeight:getChild("input_mask")
  self:AddEventListener(heightValueInputbtn, UIEventType_Click, function(context)
    self:ShowNumberInputPanel({
      node = heightValueInputbtn,
      minValue = 0,
      maxValue = 4096,
      defaultValue = self.data:GetSizeToParentHeight(),
      customData = "heightToParent"
    })
  end)
  btn = valueHeight:getChild("btn")
  self:AddEventListener(btn, UIEventType_Click, function(context)
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_relation_value_is_per_ctl, {index = 2})
  end)
  self.sizeRelaWidthUnit = valueWidth:getChild("typeValueText")
  self.sizeRelaHegihtUnit = valueHeight:getChild("typeValueText")
  self.sizeRelaWidth = valueWidth:getChild("value")
  self.sizeRelaHegiht = valueHeight:getChild("value")
  self.size = sizeRoot
end

function PropertyLabelArrange:InitPos()
  local posroot = self.rootNode:getChild("pos")
  self.xInput = posroot:getChild("x_input_txt")
  self.yInput = posroot:getChild("y_input_txt")
  local xInputMask = posroot:getChild("x_input_mask")
  local yInputMask = posroot:getChild("y_input_mask")
  self:AddEventListener(xInputMask, UIEventType_Click, function(context)
    self:ShowNumberInputPanel({
      node = self.xInput,
      minValue = -4096,
      maxValue = 4096,
      defaultValue = math.floor(self.data.attrs.x),
      customData = "x"
    })
  end)
  self:AddEventListener(yInputMask, UIEventType_Click, function(context)
    self:ShowNumberInputPanel({
      node = self.yInput,
      minValue = -4096,
      maxValue = 4096,
      defaultValue = math.floor(self.data.attrs.y),
      customData = "y"
    })
  end)
  local xSubBtn = posroot:getChild("x_sub_btn")
  self:SetTouchEvent(xSubBtn, function(times, event)
    self:AdjustPos({
      x = -times,
      y = 0
    }, event)
  end)
  local xAddBtn = posroot:getChild("x_add_btn")
  self:SetTouchEvent(xAddBtn, function(times, event)
    self:AdjustPos({x = times, y = 0}, event)
  end)
  local ySubBtn = posroot:getChild("y_sub_btn")
  self:SetTouchEvent(ySubBtn, function(times, event)
    self:AdjustPos({
      x = 0,
      y = -times
    }, event)
  end)
  local yAddBtn = posroot:getChild("y_add_btn")
  self:SetTouchEvent(yAddBtn, function(times, event)
    self:AdjustPos({x = 0, y = times}, event)
  end)
  local posType = posroot:getChild("choose")
  local horDir = posroot:getChild("horizontal")
  local verDir = posroot:getChild("vertical")
  local valueX = posroot:getChild("n22")
  local valueY = posroot:getChild("n23")
  posType:getChild("title"):setText(GetS(6107))
  horDir:getChild("title"):setText(GetS(305064))
  verDir:getChild("title"):setText(GetS(305065))
  valueX:getChild("title"):setText("X")
  valueY:getChild("title"):setText("Y")
  local posTypeBtn = posType:getChild("btn")
  self:AddEventListener(posTypeBtn, UIEventType_Click, function(context)
    local gpos = posType:localToGlobal({
      x = posType:getWidth() + 25,
      y = posType:getHeight()
    })
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.quick_btn_show_pos_type, {pos = gpos})
  end)
  local horDirBtn = horDir:getChild("btn")
  self:AddEventListener(horDirBtn, UIEventType_Click, function(context)
    local gpos = horDir:localToGlobal({
      x = horDir:getWidth() + 25,
      y = horDir:getHeight()
    })
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.quick_btn_show_horizontal_relation, {pos = gpos})
  end)
  local verDirBtn = verDir:getChild("btn")
  self:AddEventListener(verDirBtn, UIEventType_Click, function(context)
    local gpos = verDir:localToGlobal({
      x = verDir:getWidth() + 25,
      y = verDir:getHeight()
    })
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.quick_btn_show_vertical_relation, {pos = gpos})
  end)
  self.posTypeText = posType:getChild("value")
  self.horDirText = horDir:getChild("value")
  self.verDirText = verDir:getChild("value")
  local xRelaInputBtn = valueX:getChild("input_mask")
  self:AddEventListener(xRelaInputBtn, UIEventType_Click, function(context)
    self:ShowNumberInputPanel({
      node = xRelaInputBtn,
      minValue = -4096,
      maxValue = 4096,
      defaultValue = self.data:GetPosToParentX(),
      customData = "relationX"
    })
  end)
  local btn = valueX:getChild("btn")
  self:AddEventListener(btn, UIEventType_Click, function(context)
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_relation_value_is_per_ctl, {index = 3})
  end)
  local yRelaInputBtn = valueY:getChild("input_mask")
  self:AddEventListener(yRelaInputBtn, UIEventType_Click, function(context)
    self:ShowNumberInputPanel({
      node = yRelaInputBtn,
      minValue = -4096,
      maxValue = 4096,
      defaultValue = self.data:GetPosToParentY(),
      customData = "relationY"
    })
  end)
  btn = valueY:getChild("btn")
  self:AddEventListener(btn, UIEventType_Click, function(context)
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_relation_value_is_per_ctl, {index = 4})
  end)
  self.posRelaXUnit = valueX:getChild("typeValueText")
  self.posRelaYUnit = valueY:getChild("typeValueText")
  self.posRelaX = valueX:getChild("value")
  self.posRelaY = valueY:getChild("value")
  self.pos = posroot
end

function PropertyLabelArrange:RefreshUI()
  self.data:SyncToRelativeSize()
  self.data:SyncToRelativePos()
  self:RefreshSize()
  self:RefreshPos()
  if self.xInput and self.yInput then
    self.xInput:setText(tostring(math.floor(self.data.attrs.x)))
    self.yInput:setText(tostring(math.floor(self.data.attrs.y)))
  end
  self:RefreshColorItem({
    panel = self.pivotAdjust,
    title = GetS(305027),
    isColor = false,
    color = nil,
    text = self:GetPivotName(self.data.attrs.pivotX, self.data.attrs.pivotY)
  })
  self:RefreshSliderItem(self.rotateSlider, self.data.attrs.angle, tostring(math.floor(self.data.attrs.angle)), GetS(305046))
  local controller = self.rotate:getController("shrink")
  if self.componentType == UICOMPONENT_LABEL or self.componentType == UICOMPONENT_INPUT then
    controller:setSelectedIndex(2)
  else
    controller:setSelectedIndex(0)
  end
  self:RefreshScale9GridStatus()
  if self.componentType == UICOMPONENT_TEXTURE or self.componentType == UICOMPONENT_BUTTON then
    self:RefreshScale9GridItem()
    self:RefreshScale9Content()
  end
end

function PropertyLabelArrange:RefreshScale9Content()
  local x = clamp(self.data.attrs.scale9GridX, 0, self.data.attrs.scale9GridWidth)
  local y = clamp(self.data.attrs.scale9GridY, 0, self.data.attrs.scale9GridHeight)
  local w = clamp(self.data.attrs.scale9GridWidth, x, self.data.attrs.width)
  local h = clamp(self.data.attrs.scale9GridHeight, y, self.data.attrs.height)
  local text = string.format("%d,%d,%d,%d", y, h, x, w)
  local uiText = self.scaleMode:getChildByPath("scale9Grid.text")
  if uiText then
    uiText:setText(text)
  end
end

function PropertyLabelArrange:RefreshScale9GridItem()
  local text = ""
  if self.data.attrs.scale9GridSwitch == DEVUI_SCALE9_OPEN then
    text = GetS(305073)
  else
    text = GetS(120015)
  end
  self:RefreshColorItem({
    panel = self.scaleMode:getChild("scaleType"),
    title = GetS(305072),
    isColor = false,
    color = nil,
    text = text
  })
end

function PropertyLabelArrange:RefreshSize()
  local text = GetS(305075)
  local text2 = ""
  local controller = self.size:getController("shrink")
  if self.data.attrs.sizeRelation ~= NODE_SIZE_RELATION_ABSOLUTE then
    local cfg = {
      "",
      GetS(305076),
      GetS(305077),
      GetS(305078)
    }
    text = GetS(305076)
    text2 = cfg[self.data.attrs.sizeRelation]
    controller:setSelectedIndex(1)
  else
    controller:setSelectedIndex(0)
  end
  self.sizeTypeText:setText(text)
  if text2 then
    self.sizeRelaTypeText:setText(text2)
  end
  local text3
  if self.data.attrs.widthIsPer then
    text3 = "%"
  else
    text3 = GetS(300436)
  end
  self.sizeRelaWidthUnit:setText(text3)
  local text4
  if self.data.attrs.heightIsPer then
    text4 = "%"
  else
    text4 = GetS(300436)
  end
  self.sizeRelaHegihtUnit:setText(text4)
  self:RefreshSizeToParent()
  if self.widthInput and self.heightInput then
    self.widthInput:setText(tostring(math.floor(self.data.attrs.width)))
    self.heightInput:setText(tostring(math.floor(self.data.attrs.height)))
  end
end

function PropertyLabelArrange:RefreshSizeToParent()
  local widthValue = self.data:GetSizeToParentWidth()
  self.sizeRelaWidth:setText(tostring(math.floor(widthValue)))
  local heightValue = self.data:GetSizeToParentHeight()
  self.sizeRelaHegiht:setText(tostring(math.floor(heightValue)))
end

function PropertyLabelArrange:RefreshPos()
  local text = GetS(305079)
  local text2 = ""
  local text3 = ""
  local controller = self.pos:getController("shrink")
  local relation1 = self.data.attrs.relation[1]
  local relation2 = self.data.attrs.relation[2]
  if relation1 ~= 0 or relation2 ~= 0 then
    local cfg2 = {
      GetS(305081),
      GetS(305082),
      GetS(305083)
    }
    local cfg3 = {
      GetS(305081),
      GetS(305084),
      GetS(305085)
    }
    relation1 = relation1 == 0 and 1 or relation1
    relation2 = relation2 == 0 and 1 or relation2
    text = GetS(305080)
    text2 = cfg2[relation1]
    text3 = cfg3[relation2]
    controller:setSelectedIndex(1)
  else
    controller:setSelectedIndex(0)
  end
  self.posTypeText:setText(text)
  if text2 and text3 then
    self.horDirText:setText(text2)
    self.verDirText:setText(text3)
  end
  local text3 = self.data.attrs.posXIsPer and "%" or GetS(300436)
  self.posRelaXUnit:setText(text3)
  local text4 = self.data.attrs.posYIsPer and "%" or GetS(300436)
  self.posRelaYUnit:setText(text4)
  self:RefreshPosToParent()
  if self.xInput and self.yInput then
    self.xInput:setText(tostring(math.floor(self.data.attrs.x)))
    self.yInput:setText(tostring(math.floor(self.data.attrs.y)))
  end
end

function PropertyLabelArrange:RefreshPosToParent()
  local xValue = self.data:GetPosToParentX()
  self.posRelaX:setText(tostring(math.floor(xValue)))
  local yValue = self.data:GetPosToParentY()
  self.posRelaY:setText(tostring(math.floor(yValue)))
end

function PropertyLabelArrange:AddSliderEvent(param)
  local slider = param.slider
  local changeCB = param.changeCB
  local inputCB = param.inputCB
  local touchEndCB = param.touchEndCB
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

function PropertyLabelArrange:GetPivotName(pivotX, pivotY)
  local function getIdx(value)
    if value < 0 or 1 < value then
      return 0
    end
    local idx = 0
    if UIEditorIsEqual(value, 0.5) then
      idx = 1
    elseif UIEditorIsEqual(value, 1) then
      idx = 2
    end
    return idx
  end
  
  local y = getIdx(pivotY)
  local x = getIdx(pivotX)
  return self.pivotData[y][x]
end

function PropertyLabelArrange:RefreshSliderItem(slider, value, str, name)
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

function PropertyLabelArrange:RefreshColorItem(param)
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

function PropertyLabelArrange:DoMsgHandler()
  local switch = {
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_size] = function(eventName, param)
      if self.widthInput and self.heightInput then
        self.widthInput:setText(tostring(math.floor(param.width)))
        self.heightInput:setText(tostring(math.floor(param.height)))
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_pos] = function(eventName, param)
      if not self.rootNode:isVisible() or not self.data then
        return
      end
      if self.xInput and self.yInput then
        self.xInput:setText(tostring(math.floor(param.x)))
        self.yInput:setText(tostring(math.floor(param.y)))
      end
      self:RefreshPosToParent()
    end,
    [UIEditorMsg.UIEDITOR_MSG.ui_op_drag_node_end] = function(eventName, param)
      if not self.rootNode:isVisible() or not self.data then
        return
      end
      if self.widthInput and self.heightInput then
        self.widthInput:setText(tostring(math.floor(param.width)))
        self.heightInput:setText(tostring(math.floor(param.height)))
      end
      if self.xInput and self.yInput then
        self.xInput:setText(tostring(math.floor(param.x)))
        self.yInput:setText(tostring(math.floor(param.y)))
      end
      self.data:SyncToRelativeSize()
      self.data:SyncToRelativePos()
      self:RefreshPosToParent()
      self:RefreshSizeToParent()
    end,
    [UIEditorMsg.UIEDITOR_MSG.choose_ui_drag_end] = function(eventName, param)
      if not self.rootNode:isVisible() or not self.data then
        return
      end
      if self.xInput and self.yInput then
        self.xInput:setText(tostring(math.floor(param.x)))
        self.yInput:setText(tostring(math.floor(param.y)))
      end
      self.data:SyncToRelativePos()
      self:RefreshPosToParent()
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_input_number_result] = function(eventName, param)
      if not param then
        return
      end
      local node = param.uiNode
      local result = tonumber(param.result)
      if not result then
        return
      end
      local customData = node:getCustomData()
      if customData == "width" then
        self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_size_ctl, {width = result})
      elseif customData == "height" then
        self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_size_ctl, {height = result})
      elseif customData == "x" then
        self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_pos_ctl, {x = result})
      elseif customData == "y" then
        self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_pos_ctl, {y = result})
      elseif customData == "rotate" then
        self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_angle_ctl, math.floor(result))
      elseif customData == "widthToParent" then
        self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_size_relation_value_ctl, {width = result})
      elseif customData == "heightToParent" then
        self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_size_relation_value_ctl, {height = result})
      elseif customData == "relationX" then
        self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_pos_relation_value_ctl, {x = result})
      elseif customData == "relationY" then
        self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_pos_relation_value_ctl, {y = result})
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_node_pivot] = function(eventName, param)
      if not self.data then
        return
      end
      self:RefreshColorItem({
        panel = self.pivotAdjust,
        title = GetS(305027),
        isColor = false,
        color = nil,
        text = self:GetPivotName(param.pivotX, param.pivotY)
      })
      self.data:SyncToRelativePos()
      self:RefreshPos()
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_angle] = function(eventName, param)
      self:RefreshSliderItem(self.rotateSlider, param, tostring(math.floor(param)), GetS(305046))
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_flip] = function(eventName, param)
    end,
    [UIEditorMsg.UIEDITOR_MSG.quick_btn_set_pivot_result] = function(eventName, index)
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
      if self.data and index then
        local newPivotX = pivotDatas[index].x
        local newPivotY = pivotDatas[index].y
        if self.data.pComponentNode and self.data.pComponentNode.rootNode then
          local rootNode = self.data.pComponentNode.rootNode
          local oldPivotX = self.data.attrs.pivotX
          local oldPivotY = self.data.attrs.pivotY
          local size = rootNode:getSize()
          local pos = rootNode:localToGlobal({
            x = (newPivotX - oldPivotX) * size.width,
            y = (newPivotY - oldPivotY) * size.height
          })
          local localPos = self.data.parent:GetPosByPivotGlobalToLocal(rootNode:getParent():globalToLocal(pos))
          self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_node_pivot_ctl, {
            pivotX = newPivotX,
            pivotY = newPivotY,
            x = localPos.x,
            y = localPos.y,
            selectIdx = index
          })
        end
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.multi_select_attr_level_state_update] = function(eventName, param)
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
      if self.frontBtn then
        self.frontBtn:setTouchable(param.front)
        self.frontBtn:setAlpha(param.front and 1 or 0.7)
      end
      if self.levelFrontTxt then
        self.levelFrontTxt:setColor(param.front and normalColor or unEnableColor)
      end
      if self.backBtn then
        self.backBtn:setTouchable(param.back)
        self.backBtn:setAlpha(param.back and 1 or 0.7)
      end
      if self.levelBackTxt then
        self.levelBackTxt:setColor(param.back and normalColor or unEnableColor)
      end
      if self.moveFrontBtn then
        self.moveFrontBtn:setTouchable(param.frontStep)
        self.moveFrontBtn:setAlpha(param.frontStep and 1 or 0.7)
      end
      if self.levelMoveFrontTxt then
        self.levelMoveFrontTxt:setColor(param.frontStep and normalColor or unEnableColor)
      end
      if self.moveBackBtn then
        self.moveBackBtn:setTouchable(param.backStep)
        self.moveBackBtn:setAlpha(param.backStep and 1 or 0.7)
      end
      if self.levelMoveBackTxt then
        self.levelMoveBackTxt:setColor(param.backStep and normalColor or unEnableColor)
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_size_type] = function(eventName, param)
      if param > NODE_SIZE_RELATION_ABSOLUTE then
        local curNode = self._model:getCurrentNodeData()
        if curNode then
          curNode:SyncToRelativeSize()
        end
      end
      self:RefreshSize()
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_relation_value_is_per] = function(eventName, param)
      if param and param.idx and param.idx > 2 then
        self:RefreshPos()
      else
        self:RefreshSize()
      end
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_size_relation_value] = function(eventName, param)
      self:RefreshSizeToParent()
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_pos_type] = function(eventName, param)
      if not self.data then
        return
      end
      self.data:SyncToRelativePos()
      self:RefreshPos()
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_pos_relation_value] = function(eventName, param)
      if not self.rootNode:isVisible() or not self.data then
        return
      end
      self:RefreshPosToParent()
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_align_horizontal] = function(eventName, param)
      if not self.data then
        return
      end
      self.data:SyncToRelativePos()
      self:RefreshPos()
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_align_vertical] = function(eventName, param)
      if not self.data then
        return
      end
      self.data:SyncToRelativePos()
      self:RefreshPos()
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_select_scale9Grid_result] = function(eventName, param)
      if not self.data or not param then
        return
      end
      if type(param) ~= "number" then
        return
      end
      local x = self.data.attrs.scale9GridX
      local y = self.data.attrs.scale9GridY
      local w = self.data.attrs.scale9GridWidth
      local h = self.data.attrs.scale9GridHeight
      if self.data.attrs.scale9GridSwitch == DEVUI_SCALE9_NONE then
        local size = {width = 0, height = 0}
        local curNode = self._model:getCurrentNodeData()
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
        end
      end
      self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_scale9Grid_ctl, {
        scale9GridSwitch = param,
        scale9GridX = x,
        scale9GridY = y,
        scale9GridWidth = w,
        scale9GridHeight = h
      })
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_attr_scale9Grid] = function(eventName, param)
      if not self.data then
        return
      end
      self:RefreshScale9GridStatus()
      self:RefreshScale9GridItem()
      self:RefreshScale9Content()
    end
  }
  return switch
end

function PropertyLabelArrange:AdjustPos(offset, msg)
  local x = offset.x + self.data.attrs.x
  local y = offset.y + self.data.attrs.y
  self.data:SetPositionX(x)
  self.data:SetPositionY(y)
  self.data.pComponentNode:setPosition(x, y)
  self.data.pComponentNode:changeSelPos()
  self.data.pComponentNode:CalGlobalRect()
  if msg == UIEventType_TouchBegin or msg == UIEventType_TouchEnd then
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_pos_ctl, {x = x, y = y})
  else
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_pos, {x = x, y = y})
  end
end

function PropertyLabelArrange:AdjustSize(offset, msg)
  local width = offset.width + self.data.attrs.width
  local height = offset.height + self.data.attrs.height
  self.data:SetWidth(width)
  self.data:SetHeight(height)
  self.data.pComponentNode:setSize(width, height)
  self.data.pComponentNode:changeSelPos()
  self.data.pComponentNode:CalGlobalRect()
  if msg == UIEventType_TouchBegin or msg == UIEventType_TouchEnd then
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_size_ctl, {width = width, height = height})
  else
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_size, {width = width, height = height})
  end
end

function PropertyLabelArrange:SetTouchEvent(btn, adjustCB)
  self:AddEventListener(btn, UIEventType_TouchBegin, function(context)
    context:captureTouch()
    if btn.handle then
      return
    end
    if adjustCB then
      adjustCB(1, UIEventType_TouchBegin)
    end
    local times = 1
    btn.handle = GetInst("MiniUIScheduler"):regPrivate(btn, function(dt)
      times = math.pow(times + PRESS_RATE, PRESS_POWER)
      if times > PRESS_MAX then
        times = PRESS_MAX
      end
      if adjustCB then
        adjustCB(times, UIEventType_TouchMove)
      end
    end, 1 / PRESS_TIMES, 100, PRESS_INTERVAL, false)
  end)
  self:AddEventListener(btn, UIEventType_TouchEnd, function(context)
    if btn.handle then
      GetInst("MiniUIScheduler"):unreg(btn.handle)
      btn.handle = nil
    end
    if adjustCB then
      adjustCB(0, UIEventType_TouchEnd)
    end
  end)
end

function PropertyLabelArrange:GetOffsetPos(item)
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
