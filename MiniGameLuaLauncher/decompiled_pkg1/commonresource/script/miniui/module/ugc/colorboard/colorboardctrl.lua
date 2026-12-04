local ColorBoardCtrl = Class("ColorBoardCtrl", ClassList.UIBaseCtrl)

function ColorBoardCtrl:Create(param)
  return ClassList.ColorBoardCtrl.new(param)
end

function ColorBoardCtrl:Init(param)
  self.define.defaultColor = {
    "FFFFFF",
    "DCDCDC",
    "8F9190",
    "4E5251",
    "010504",
    "DD8791",
    "F1CA1F",
    "C9F786",
    "93D3F3",
    "B787F8",
    "BD3728",
    "E39F43",
    "A2EE4F",
    "4698E1",
    "782DF4",
    "651517",
    "745124",
    "557B22",
    "235878",
    "3E147D"
  }
  self.define.colorTextureSize = 336
  self.define.pointPosX = 0
  self.define.pointPosY = 0
  self.define.curR = 255
  self.define.curG = 255
  self.define.curB = 255
  self.define.curH = 0
  self.define.curS = 1
  self.define.curV = 1
  self.define.collectMax = 12
  self.define.collectColors = {}
  self.define.sliderLock = false
  self.define.IsSliding = false
  self.define.boardEnum = {GRID = 0, HSV = 1}
  self.define.colorTypeEnum = {RGB = 0, HEX = 1}
  self.define.curBoardType = self.define.boardEnum.HSV
  self.define.selectedState = 0
end

function ColorBoardCtrl:Start()
end

function ColorBoardCtrl:Refresh()
  local param = self.model:GetIncomingParam()
  local paramChangeBoardType = false
  if not param then
    self.define.curR = 255
    self.define.curG = 255
    self.define.curB = 255
  else
    self.define.curR = param.r or 255
    self.define.curG = param.g or 255
    self.define.curB = param.b or 255
    self.define.pos = param.pos
    self.define.changeCallBack = param.changeCallBack
    self.define.changeData = param.changeData
    self.define.endCallBack = param.endCallBack
    self.define.endData = param.endData
    self.define.title = param.title
    if param.BoardType then
      self.define.curBoardType = param.BoardType
      paramChangeBoardType = true
    end
    if param.ColorType then
      self.define.colorType = param.ColorType
    end
  end
  local boardData = GetUGCColorBoardData and GetUGCColorBoardData() or nil
  if not paramChangeBoardType and boardData then
    self.define.curBoardType = boardData.curBoardType
  end
  self.define.collectColors = getkv("collectColors") or {}
  self.view:RefreshUI()
  local frameStrata = param.FrameStrata or FS_MEDIUM
  local frameLevel = param.FrameLevel or 2610
  self.view:SetFrameStrataAndLevel(frameStrata, frameLevel)
  if self.define.curBoardType then
    self.view:UpdateContentState(self.define.curBoardType)
  end
  if self.define.colorType then
    self.view.rbgNodeController:setSelectedIndex(self.define.colorType)
  end
end

function ColorBoardCtrl:Reset()
  local boardData = GetUGCColorBoardData and GetUGCColorBoardData() or nil
  if boardData then
    boardData.curBoardType = self.define.curBoardType
  end
  if self.define.endCallBack then
    local data = self.define.endData or {}
    data.color = {
      r = self.define.curR,
      g = self.define.curG,
      b = self.define.curB
    }
    self.define.endCallBack(data)
  end
end

function ColorBoardCtrl:registerScheduler()
  self.schedulerHandler = GetInst("MiniUIScheduler"):regPrivate(self.view.rootNode, function()
    self:OnUpdate()
  end, 0.05, -1, nil, false)
end

function ColorBoardCtrl:unRegisterScheduler()
  if not self.schedulerHandler then
    return
  end
  GetInst("MiniUIScheduler"):unreg(self.schedulerHandler)
  self.schedulerHandler = nil
end

function ColorBoardCtrl:OnUpdate()
end

function ColorBoardCtrl:ClearSelectedState()
  if self.define.selectedState > 0 then
    if self.define.selectedState == 1 then
      self.view:SetColorSelected(-1)
    else
      self.view:SetCollectSelected(-1)
    end
    self.define.selectedState = 0
  end
end

function ColorBoardCtrl:CloseBtnClicked()
  GetInst("MiniUIManager"):CloseUI("ColorBoardAutoGen")
end

function ColorBoardCtrl:ColorBtnClicked()
  local selectedIndex = self.view.contentController:getSelectedIndex()
  local index = selectedIndex == 1 and 0 or 1
  self.define.curBoardType = index
  self:UpdatePaletteView()
  self.view.contentController:setSelectedIndex(index)
end

function ColorBoardCtrl:ColorListClickItem(context)
  self.define.selectedState = 1
  self.view:SetCollectSelected(-1)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local index = self.view.widgets.colorList:getChildIndex(item) + 1
  if self.define.defaultColor[index] then
    self.view:UpdateRBGViewByHex(self.define.defaultColor[index])
    self:UpdatePaletteView()
  end
  self:OnColorChangeCallBack()
end

function ColorBoardCtrl:MoveColorPoint(context)
  local lPos = self.view.widgets.colorTouchBtn:globalToLocal({
    x = context:getInput():getX(),
    y = context:getInput():getY()
  })
  self.view:UpdateColorByPos(lPos)
end

function ColorBoardCtrl:ColorTouchBtnClicked(context)
  self:ClearSelectedState()
  self:MoveColorPoint(context)
end

function ColorBoardCtrl:ColorTouchBtnTouchBegin(context)
  self:ClearSelectedState()
  self:MoveColorPoint(context)
  context:captureTouch()
  context:stopPropagation()
end

function ColorBoardCtrl:ColorTouchBtnTouchMove(context)
  local inputEvent = context:getInput()
  local touch = inputEvent:getTouch()
  if touch then
    self:MoveColorPoint(context)
  end
  self:OnColorChangeCallBack()
end

function ColorBoardCtrl:ColorTouchBtnTouchEnd(context)
  context:stopPropagation()
  self:OnColorChangeCallBack()
end

function ColorBoardCtrl:OnSliderChanged(context)
  self:ClearSelectedState()
  if not self.define.sliderLock then
    local per = self.view.widgets.slider:getValue() / 100
    self.view:UpdateColorTextureLoader(per)
  end
  self:OnColorChangeCallBack()
end

function ColorBoardCtrl:AddBtnClicked()
  self.define.selectedState = 2
  self.view:SetColorSelected(-1)
  self.view:SetCollectSelected(0)
  local count = #self.define.collectColors
  if count >= self.define.collectMax then
    table.remove(self.define.collectColors, self.define.collectMax)
  end
  table.insert(self.define.collectColors, 1, {
    r = self.define.curR,
    g = self.define.curG,
    b = self.define.curB
  })
  setkv("collectColors", self.define.collectColors)
  self.view:RefreshCollectView()
end

function ColorBoardCtrl:CollectListClickItem(context)
  self.define.selectedState = 2
  self.view:SetColorSelected(-1)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local index = self.view.widgets.collectList:getChildIndex(item) + 1
  local colorRBG = self.define.collectColors[index]
  if colorRBG then
    self.view:UpdateRBGView(colorRBG.r, colorRBG.g, colorRBG.b)
    self:UpdatePaletteView()
  end
  self:OnColorChangeCallBack()
end

function ColorBoardCtrl:RGBUpBtnClicked()
  local index = self.view.rbgNodeController:getSelectedIndex()
  index = index == 1 and 0 or 1
  self.view.rbgNodeController:setSelectedIndex(index)
  if index == 0 then
    self:RefreshRGBInputText()
  end
end

function ColorBoardCtrl:RGBDownBtnClicked()
  local index = self.view.rbgNodeController:getSelectedIndex()
  index = index == 1 and 0 or 1
  self.view.rbgNodeController:setSelectedIndex(index)
  if index == 0 then
    self:RefreshRGBInputText()
  end
end

function ColorBoardCtrl:OnRGBInputEdited(type)
  self:ClearSelectedState()
  local color = self:RefreshRGBInputText()
  if self.define.curR ~= color.r or self.define.curG ~= color.g or self.define.curB ~= color.b then
    self.view:UpdateHEXView(color.r, color.g, color.b)
    self.view:UpdateColorViewByRGB(color.r, color.g, color.b)
  end
  self:OnColorChangeCallBack()
end

function ColorBoardCtrl:RefreshRGBInputText()
  local r = clamp(tonumber(self.view.widgets.rInput:getText()) or 0, 0, 255)
  local g = clamp(tonumber(self.view.widgets.gInput:getText()) or 0, 0, 255)
  local b = clamp(tonumber(self.view.widgets.bInput:getText()) or 0, 0, 255)
  self.view.widgets.rInput:setText(tostring(r))
  self.view.widgets.gInput:setText(tostring(g))
  self.view.widgets.bInput:setText(tostring(b))
  return {
    r = r,
    g = g,
    b = b
  }
end

function ColorBoardCtrl:OnHEXInputEdited()
  self:ClearSelectedState()
  local hex = self.view.widgets.hexInput:getText()
  if string.find(hex, "#") then
    hex = string.sub(hex, 2)
  end
  local r, g, b = Color_Hex2RBG(hex)
  if self.define.curR ~= r or self.define.curG ~= g or self.define.curR ~= b then
    self.view:UpdateRBGView(r, g, b)
    self.view:UpdateColorViewByRGB(r, g, b)
  else
    self.view:UpdateHEXView(r, g, b)
  end
  self:OnColorChangeCallBack()
end

function ColorBoardCtrl:OnColorChangeCallBack()
  if self.define.changeCallBack then
    local data = self.define.changeData or {}
    data.color = {
      r = self.define.curR,
      g = self.define.curG,
      b = self.define.curB
    }
    self.define.changeCallBack(data)
  end
end

function ColorBoardCtrl:UpdatePaletteView()
  if self.define.curBoardType == self.define.boardEnum.HSV then
    self.view:UpdatePaletteView()
  end
end
