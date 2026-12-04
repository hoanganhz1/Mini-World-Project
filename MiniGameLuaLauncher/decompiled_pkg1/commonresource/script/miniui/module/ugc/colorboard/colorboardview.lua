local ColorBoardView = Class("ColorBoardView", ClassList.UIBaseView)

function ColorBoardView:Create(param)
  return ClassList.ColorBoardView.new(param)
end

function ColorBoardView:Init()
  if self.root then
    self.root:makeFullScreen()
    self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  end
end

function ColorBoardView:RefreshUI()
  self.colorPointW = self.widgets.colorPoint:getWidth()
  self.colorPointH = self.widgets.colorPoint:getHeight()
  if self.define.pos then
    self.widgets.board:setPosition(self.define.pos.x, self.define.pos.y)
  end
  if self.define.title then
    self.widgets.titleText:setText(self.define.title)
  end
  local count = #self.define.defaultColor
  self.widgets.colorList:setNumItems(count)
  local r, g, b = self.define.curR, self.define.curG, self.define.curB
  self:UpdateRBGView(r, g, b)
  self:UpdateColorViewByRGB(r, g, b)
  self:UpdateColorListSelectedState(r, g, b)
  self:RefreshCollectView()
end

function ColorBoardView:ColorListItemRenderer(comp, idx, obj)
  local index = idx + 1
  if not self.define.defaultColor[index] then
    return
  end
  local btn = tolua.cast(obj, "miniui.GButton")
  if btn then
    local icon = btn:getChild("icon")
    local r, g, b = Color_Hex2RBG(self.define.defaultColor[index])
    icon:setColor({
      r = r,
      g = g,
      b = b
    })
    if self.define.defaultColor[index] ~= "FFFFFF" then
      btn:getController("cBorderState"):setSelectedIndex(0)
    else
      btn:getController("cBorderState"):setSelectedIndex(1)
    end
  end
end

function ColorBoardView:CollectListItemRenderer(comp, idx, obj)
  local index = idx + 1
  if not self.define.collectColors[index] then
    return
  end
  local btn = tolua.cast(obj, "miniui.GButton")
  if btn then
    local icon = btn:getChild("icon")
    icon:setColor(self.define.collectColors[index])
  end
end

function ColorBoardView:SetColorSelected(index)
  self.widgets.colorList:setSelectedIndex(index)
end

function ColorBoardView:SetCollectSelected(index)
  self.widgets.collectList:setSelectedIndex(index)
end

function ColorBoardView:UpdateRBGView(r, g, b)
  self.define.curR = r
  self.define.curG = g
  self.define.curB = b
  self.widgets.rInput:setText(r)
  self.widgets.gInput:setText(g)
  self.widgets.bInput:setText(b)
  self:UpdateHEXView(r, g, b)
end

function ColorBoardView:UpdateHEXView(r, g, b)
  local hex = "#" .. ColorBoard_converRGB2Hex({
    r = r,
    g = g,
    b = b
  })
  self.widgets.hexInput:setText(hex or "")
end

function ColorBoardView:UpdateRBGViewByHex(hex)
  local r, g, b = Color_Hex2RBG(hex)
  self:UpdateRBGView(r, g, b)
end

function ColorBoardView:UpdateRBGViewByHSV(h, s, v)
  local r, g, b = Color_HSV2RGB(h, s, v)
  self:UpdateRBGView(r, g, b)
end

function ColorBoardView:SetSliderBarValue(value)
  self.define.sliderLock = true
  self.widgets.slider:setValue(value)
  self.define.sliderLock = false
end

function ColorBoardView:RefreshCollectView()
  local count = #self.define.collectColors
  self.widgets.collectList:setNumItems(count)
end

function ColorBoardView:UpdateColorTextureLoader(hue)
  hue = math.floor(hue * 360) / 360
  self.define.curH = hue
  local r, g, b = Color_HSV2RGB(hue, 1, 1)
  self.widgets.colorTextureLoader:setTextureTargetColor(cc.c4f(r / 255, g / 255, b / 255, 1))
  self:UpdateColorByCurPos()
end

function ColorBoardView:SetColorPointPosition(pos)
  if not (pos and pos.x) or not pos.y then
    return
  end
  local x = pos.x
  local y = pos.y
  if x < 0 then
    x = 0
  end
  if x > self.define.colorTextureSize then
    x = self.define.colorTextureSize
  end
  if y < 0 then
    y = 0
  end
  if y > self.define.colorTextureSize then
    y = self.define.colorTextureSize
  end
  self.define.pointPosX = x - self.colorPointW / 2
  self.define.pointPosY = y - self.colorPointH / 2
  self.widgets.colorPoint:setPosition(self.define.pointPosX, self.define.pointPosY)
end

function ColorBoardView:UpdatePaletteView()
  self.define.curH, self.define.curS, self.define.curV = Color_RGB2HSV(self.define.curR, self.define.curG, self.define.curB)
  self:SetSliderBarValue(self.define.curH * 100)
  local texR, texG, texB = Color_HSV2RGB(self.define.curH, 1, 1)
  self.widgets.colorTextureLoader:setTextureTargetColor(cc.c4f(texR / 255, texG / 255, texB / 255, 1))
  self:SetColorPointPosition({
    x = self.define.curS * self.define.colorTextureSize,
    y = (1 - self.define.curV) * self.define.colorTextureSize
  })
end

function ColorBoardView:UpdateColorViewByRGB(r, g, b)
  self.define.curR = r
  self.define.curG = g
  self.define.curB = b
  self:UpdatePaletteView()
end

function ColorBoardView:UpdateColorByCurPos()
  local h = self.define.curH
  local s = (self.define.pointPosX + self.colorPointW / 2) / self.define.colorTextureSize
  local v = 1 - (self.define.pointPosY + self.colorPointH / 2) / self.define.colorTextureSize
  h = math.floor(h * 360) / 360
  s = math.floor(s * 100) / 100
  v = math.floor(v * 100) / 100
  self:UpdateRBGViewByHSV(h, s, v)
end

function ColorBoardView:UpdateColorByPos(pos)
  self:SetColorPointPosition(pos)
  self:UpdateColorByCurPos()
end

function ColorBoardView:UpdateContentState(curType)
  self.contentController:setSelectedIndex(curType)
  self.widgets.colorBtn:setSelected(curType == self.define.boardEnum.HSV)
end

function ColorBoardView:SetFrameStrataAndLevel(frameStrata, frameLevel)
  if self.root then
    self.root:SetFrameStrata(frameStrata)
    self.root:SetFrameLevel(frameLevel)
  end
end

function ColorBoardView:UpdateColorListSelectedState(r, g, b)
  local hex = ColorBoard_converRGB2Hex({
    r = r,
    g = g,
    b = b
  })
  hex = string.upper(hex)
  for index = 1, #self.define.defaultColor do
    if self.define.defaultColor[index] == hex then
      if index <= self.widgets.colorList:getNumItems() then
        self.widgets.colorList:setSelectedIndex(index - 1)
        self.define.selectedState = 1
      end
      return
    end
  end
end
