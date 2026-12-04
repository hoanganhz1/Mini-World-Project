local UIEditorScale9GridTips = ClassEx("UIEditorScale9GridTips", ClassList.UIEditorBaseNode)

function UIEditorScale9GridTips:Init(param)
  self:initData(param)
  self:initUI(param)
  self:registerMsg()
end

function UIEditorScale9GridTips:initData(param)
  self.rootNode = param.rootNode
  self.model = param.model
  self.Scale9TypeEnum = {
    left = 1,
    right = 2,
    top = 3,
    buttom = 4
  }
  self.scale9Grid = {}
  self.gameBaseMsgHandle = GetInst("UgcMsgHandler"):GetGameSetting()
  local msgTab = {
    [GameBaseSettingUIDef.common.NUMBER_INPUT_RES] = function(eventName, param)
      self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_input_number_scale9Grid_result, param)
    end
  }
  self.gameBaseMsgHandle:regByEventTab(msgTab)
end

function UIEditorScale9GridTips:initUI(param)
  self.rootNode:setVisible(false)
  self.widthPanel = self.rootNode:getChildByPath("node.clipNode.n0"):getWidth()
  self.heightPanel = self.rootNode:getChildByPath("node.clipNode.n0"):getHeight()
  local mask = self.rootNode:getChild("mask")
  self:AddEventListener(mask, UIEventType_Click, function(context)
    self:Hide()
  end)
  local btnCancle = self.rootNode:getChildByPath("node.btnCancle")
  self:AddEventListener(btnCancle, UIEventType_Click, function(context)
    self:Hide()
  end)
  local btnSure = self.rootNode:getChildByPath("node.btnSure")
  self:AddEventListener(btnSure, UIEventType_Click, function(context)
    if self.scale9Grid then
      self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_scale9Grid_ctl, self.scale9Grid)
    end
    self:Hide()
  end)
  local textTop = self.rootNode:getChildByPath("node.top.txt")
  local textButtom = self.rootNode:getChildByPath("node.buttom.txt")
  local textLeft = self.rootNode:getChildByPath("node.left.txt")
  local textRight = self.rootNode:getChildByPath("node.right.txt")
  textTop:setText(GetS(305068))
  textButtom:setText(GetS(305069))
  textLeft:setText(GetS(305070))
  textRight:setText(GetS(305071))
  self.top = self.rootNode:getChildByPath("node.top.height_input_txt")
  self.buttom = self.rootNode:getChildByPath("node.buttom.height_input_txt")
  self.left = self.rootNode:getChildByPath("node.left.height_input_txt")
  self.right = self.rootNode:getChildByPath("node.right.height_input_txt")
  local btnTop = self.rootNode:getChildByPath("node.top.height_input_mask")
  self:AddEventListener(btnTop, UIEventType_Click, function(context)
    self:ShowNumberInputPanel({
      node = self.top,
      minValue = 0,
      maxValue = self.scale9Grid.scale9GridHeight,
      defaultValue = self.scale9Grid.scale9GridY,
      customData = self.Scale9TypeEnum.top
    })
  end)
  local btnbuttom = self.rootNode:getChildByPath("node.buttom.height_input_mask")
  self:AddEventListener(btnbuttom, UIEventType_Click, function(context)
    local curNode = self.model:getCurrentNodeData()
    if curNode then
      self:ShowNumberInputPanel({
        node = self.buttom,
        minValue = self.scale9Grid.scale9GridY,
        maxValue = self:GetResourceSize().height,
        defaultValue = self.scale9Grid.scale9GridHeight,
        customData = self.Scale9TypeEnum.buttom
      })
    end
  end)
  local btnLeft = self.rootNode:getChildByPath("node.left.height_input_mask")
  self:AddEventListener(btnLeft, UIEventType_Click, function(context)
    self:ShowNumberInputPanel({
      node = self.left,
      minValue = 0,
      maxValue = self.scale9Grid.scale9GridWidth,
      defaultValue = self.scale9Grid.scale9GridX,
      customData = self.Scale9TypeEnum.left
    })
  end)
  local btnRight = self.rootNode:getChildByPath("node.right.height_input_mask")
  self:AddEventListener(btnRight, UIEventType_Click, function(context)
    local curNode = self.model:getCurrentNodeData()
    if curNode then
      self:ShowNumberInputPanel({
        node = btnRight,
        minValue = self.scale9Grid.scale9GridX,
        maxValue = self:GetResourceSize().width,
        defaultValue = self.scale9Grid.scale9GridWidth,
        customData = self.Scale9TypeEnum.right
      })
    end
  end)
  local btn = self.rootNode:getChildByPath("node.clipNode.n0.lineLeft")
  self:RegisterTouchEvent(btn, self.Scale9TypeEnum.left)
  local btn = self.rootNode:getChildByPath("node.clipNode.n0.lineRight")
  self:RegisterTouchEvent(btn, self.Scale9TypeEnum.right)
  local btn = self.rootNode:getChildByPath("node.clipNode.n0.lineTop")
  self:RegisterTouchEvent(btn, self.Scale9TypeEnum.top)
  local btn = self.rootNode:getChildByPath("node.clipNode.n0.lineButtom")
  self:RegisterTouchEvent(btn, self.Scale9TypeEnum.buttom)
  local gloader = self.rootNode:getChildByPath("node.clipNode.n0.picture")
  GetInst("MiniUIEventDispatcher"):addEventListener(self.rootNode, UIEventType_MouseWheel, function(obj, context)
    if gloader and not tolua.isnull(gloader) then
      local scale = gloader:getScale()
      local delta = context:getInput():getMouseWheelDelta()
      if delta == 1 then
        gloader:setScale(scale.x + 0.05, scale.y + 0.05)
      else
        gloader:setScale(scale.x - 0.05, scale.y - 0.05)
      end
    end
  end)
end

function UIEditorScale9GridTips:SetIcon()
  local curNode = self.model:getCurrentNodeData()
  if curNode then
    local gloader = self.rootNode:getChildByPath("node.clipNode.n0.picture")
    GetInst("UIEditorPicSelectorMgr"):setCellIconById(curNode.attrs.resId, gloader)
  end
end

function UIEditorScale9GridTips:GetResourceSize()
  local size = {width = 0, height = 0}
  local curNode = self.model:getCurrentNodeData()
  if curNode and curNode.pComponentNode and curNode.pComponentNode.content then
    if curNode.uiType == UICOMPONENT_TEXTURE then
      size = curNode.pComponentNode.content:getSourceSize()
    elseif curNode.uiType == UICOMPONENT_BUTTON then
      size = curNode.pComponentNode.content:getChild("icon"):getSourceSize()
    end
  end
  return size
end

function UIEditorScale9GridTips:Show(param)
  self.rootNode:setVisible(true)
  local curNode = self.model:getCurrentNodeData()
  if curNode then
    self:RefreshPos({
      scale9GridX = curNode.attrs.scale9GridX,
      scale9GridY = curNode.attrs.scale9GridY,
      scale9GridWidth = curNode.attrs.scale9GridWidth,
      scale9GridHeight = curNode.attrs.scale9GridHeight
    })
    self:RefreshScale9Grid({
      scale9GridX = curNode.attrs.scale9GridX,
      scale9GridY = curNode.attrs.scale9GridY,
      scale9GridWidth = curNode.attrs.scale9GridWidth,
      scale9GridHeight = curNode.attrs.scale9GridHeight
    })
    self.scale9Grid = {
      scale9GridSwitch = DEVUI_SCALE9_OPEN,
      scale9GridX = curNode.attrs.scale9GridX,
      scale9GridY = curNode.attrs.scale9GridY,
      scale9GridWidth = curNode.attrs.scale9GridWidth,
      scale9GridHeight = curNode.attrs.scale9GridHeight
    }
  end
  self:SetIcon()
end

function UIEditorScale9GridTips:RefreshPos(scale9)
  if not scale9 then
    return
  end
  local curNode = self.model:getCurrentNodeData()
  if curNode and curNode.pComponentNode and curNode.pComponentNode.content then
    local size = self:GetResourceSize()
    local width = size.width
    local height = size.height
    local scale9GridX = scale9.scale9GridX
    local scale9GridY = scale9.scale9GridY
    local scale9GridWidth = scale9.scale9GridWidth
    local scale9GridHeight = scale9.scale9GridHeight
    local x = clamp(scale9GridX, 0, scale9GridWidth)
    local y = clamp(scale9GridY, 0, scale9GridHeight)
    local w = clamp(scale9GridWidth, x, width)
    local h = clamp(scale9GridHeight, y, height)
    self.top:setText(math.floor(y))
    self.buttom:setText(math.floor(h))
    self.left:setText(math.floor(x))
    self.right:setText(math.floor(w))
  end
end

function UIEditorScale9GridTips:RefreshScale9Grid(scale9)
  local curNode = self.model:getCurrentNodeData()
  if curNode then
    local size = self:GetResourceSize()
    local width = size.width
    local height = size.height
    local scale9GridX = scale9.scale9GridX
    local scale9GridY = scale9.scale9GridY
    local scale9GridWidth = scale9.scale9GridWidth
    local scale9GridHeight = scale9.scale9GridHeight
    local x = clamp(scale9GridX, 0, scale9GridWidth)
    local y = clamp(scale9GridY, 0, scale9GridHeight)
    local w = clamp(scale9GridWidth, x, width)
    local h = clamp(scale9GridHeight, y, height)
    local posX1 = self:Scale9DataToUIData(x, width, true)
    local posX2 = self:Scale9DataToUIData(w, width, true)
    local posY1 = self:Scale9DataToUIData(y, height, false)
    local posY2 = self:Scale9DataToUIData(h, height, false)
    self.rootNode:getChildByPath("node.clipNode.n0.lineLeft"):setX(posX1)
    self.rootNode:getChildByPath("node.clipNode.n0.lineRight"):setX(posX2)
    self.rootNode:getChildByPath("node.clipNode.n0.lineTop"):setY(posY1)
    self.rootNode:getChildByPath("node.clipNode.n0.lineButtom"):setY(posY2)
  end
end

function UIEditorScale9GridTips:Hide()
  self.rootNode:setVisible(false)
end

function UIEditorScale9GridTips:updateScale9GridText(param)
  if not param then
    return
  end
  local uiNode = param.uiNode
  uiNode:setText(tostring(param.result or ""))
  local curNode = self.model:getCurrentNodeData()
  if curNode then
    local customData = uiNode:getCustomData()
    local result = param.result
    if type(param.result) == "string" then
      result = tonumber(param.result)
    end
    if customData == self.Scale9TypeEnum.top then
      self.scale9Grid.scale9GridY = result
    elseif customData == self.Scale9TypeEnum.buttom then
      self.scale9Grid.scale9GridHeight = result
    elseif customData == self.Scale9TypeEnum.left then
      self.scale9Grid.scale9GridX = result
    elseif customData == self.Scale9TypeEnum.right then
      self.scale9Grid.scale9GridWidth = result
    end
    if type(customData) == "number" and 0 <= customData and customData <= 4 then
      self:RefreshScale9Grid(self.scale9Grid)
    end
  end
end

function UIEditorScale9GridTips:DoMsgHandler()
  local switch = {
    [UIEditorMsg.UIEDITOR_MSG.set_ui_input_number_scale9Grid_result] = function(eventName, param)
      self:updateScale9GridText(param)
    end,
    [UIEditorMsg.UIEDITOR_MSG.set_ui_input_number_result] = function(eventName, param)
      self:updateScale9GridText(param)
    end
  }
  return switch
end

function UIEditorScale9GridTips:UIDataToScale9Data(value, maxValue, isWidth)
  local curNode = self.model:getCurrentNodeData()
  if curNode then
    local size = self:GetResourceSize()
    local width = size.width
    local height = size.height
    if isWidth then
      return value / maxValue * width
    else
      return value / maxValue * height
    end
  else
    return 0
  end
end

function UIEditorScale9GridTips:Scale9DataToUIData(value, maxValue, isWidth)
  if isWidth then
    return value / maxValue * self.widthPanel
  else
    return value / maxValue * self.heightPanel
  end
end

function UIEditorScale9GridTips:RegisterTouchEvent(itemNode, typ)
  if not itemNode then
    return
  end
  if itemNode.touchBeginKey then
    GetInst("UIEditorFunction"):UnRegisterUIEvent(itemNode, UIEventType_TouchBegin, itemNode.touchBeginKey)
  end
  if itemNode.touchMoveKey then
    GetInst("UIEditorFunction"):UnRegisterUIEvent(itemNode, UIEventType_TouchMove, itemNode.touchMoveKey)
  end
  if itemNode.touchEndKey then
    GetInst("UIEditorFunction"):UnRegisterUIEvent(itemNode, UIEventType_TouchEnd, itemNode.touchBeginKey)
  end
  itemNode.touchBeginKey = GetInst("UIEditorFunction"):FuiRegisterEvent(itemNode, UIEventType_TouchBegin, function(context)
    context:captureTouch()
    if self.touchId then
      return
    end
    self.touchPos = context:getInput():getPosition()
    self.touchId = context:getInput():getTouchId()
    self.offsetPos = itemNode:globalToLocal(self.touchPos)
  end)
  itemNode.touchMoveKey = GetInst("UIEditorFunction"):FuiRegisterEvent(itemNode, UIEventType_TouchMove, function(context)
    if self.touchId ~= context:getInput():getTouchId() then
      return
    end
    local curNode = self.model:getCurrentNodeData()
    if not curNode then
      return
    end
    local offset = 0
    local itemNode = tolua.cast(context:getSender(), "miniui.GButton")
    local gPos = context:getInput():getPosition()
    local pos = itemNode:getPosition()
    local locPos = itemNode:getParent():globalToLocal(gPos)
    local x = self.rootNode:getChildByPath("node.clipNode.n0.lineLeft"):getX()
    local w = self.rootNode:getChildByPath("node.clipNode.n0.lineRight"):getX()
    local y = self.rootNode:getChildByPath("node.clipNode.n0.lineTop"):getY()
    local h = self.rootNode:getChildByPath("node.clipNode.n0.lineButtom"):getY()
    local deltaX = gPos.x - self.touchPos.x - self.offsetPos.x
    local deltaY = gPos.y - self.touchPos.y - self.offsetPos.y
    if typ == self.Scale9TypeEnum.left then
      local result = clamp(locPos.x + deltaX, 0, w - offset)
      itemNode:setPosition(result, pos.y)
      self.scale9Grid.scale9GridX = self:UIDataToScale9Data(result, self.widthPanel, true)
      self.left:setText(tostring(math.floor(self.scale9Grid.scale9GridX)) or "")
    elseif typ == self.Scale9TypeEnum.right then
      local result = clamp(locPos.x + deltaX, x + offset, self.widthPanel)
      itemNode:setPosition(result, pos.y)
      self.scale9Grid.scale9GridWidth = self:UIDataToScale9Data(result, self.widthPanel, true)
      self.right:setText(tostring(math.floor(self.scale9Grid.scale9GridWidth)) or "")
    elseif typ == self.Scale9TypeEnum.top then
      local result = clamp(locPos.y + deltaY, 0, h - offset)
      itemNode:setPosition(pos.x, result)
      self.scale9Grid.scale9GridY = self:UIDataToScale9Data(result, self.heightPanel, false)
      self.top:setText(tostring(math.floor(self.scale9Grid.scale9GridY)) or "")
    elseif typ == self.Scale9TypeEnum.buttom then
      local result = clamp(locPos.y + deltaY, y + offset, self.heightPanel)
      itemNode:setPosition(pos.x, result)
      self.scale9Grid.scale9GridHeight = self:UIDataToScale9Data(result, self.heightPanel, false)
      self.buttom:setText(tostring(math.floor(self.scale9Grid.scale9GridHeight)) or "")
    end
    self.touchPos = gPos
  end)
  itemNode.touchEndKey = GetInst("UIEditorFunction"):FuiRegisterEvent(itemNode, UIEventType_TouchEnd, function(context)
    if self.touchId == context:getInput():getTouchId() then
      self.offsetpos = nil
      self.touchId = nil
    end
  end)
end

function UIEditorScale9GridTips:ShowNumberInputPanel(param)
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

function UIEditorScale9GridTips:OnExit()
  if self.gameBaseMsgHandle then
    self.gameBaseMsgHandle:unregByEventTab()
    self.gameBaseMsgHandle = nil
  end
end
