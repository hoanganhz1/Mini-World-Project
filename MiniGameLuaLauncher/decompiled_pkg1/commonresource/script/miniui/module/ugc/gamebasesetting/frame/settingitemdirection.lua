local SettingItemDirection = ClassEx("SettingItemDirection", ClassList.SettingItemBase)

function SettingItemDirection:Init(param)
  if not self._inited then
    self._inited = true
    self:InitView()
  end
  self:Refresh()
end

function SettingItemDirection:InitView()
  if self.root then
    self.widgets = {}
    self.widgets.title = self.root:getChild("title")
  end
end

function SettingItemDirection:Refresh()
  if self.config then
    self.widgets.xInput = self.root:getChild("xInput")
    self.widgets.yInput = self.root:getChild("yInput")
    self.widgets.roundBtn = self.root:getChild("btn_round")
    self.widgets.dot = self.widgets.roundBtn:getChild("dot")
    self.roundSize = self.widgets.roundBtn:getWidth()
    self.dotSize = self.widgets.dot:getWidth()
    self.centerPosX = self.widgets.dot:getX()
    self.centerPosY = self.widgets.dot:getY()
    self.widgets.roundBtn:addEventListener(UIEventType_Click, function(context)
      self:OnRoundBtnClicked(context)
    end)
    self.widgets.roundBtn:addEventListener(UIEventType_TouchBegin, function(context)
      self:OnRoundBtnTouchBegin(context)
    end)
    self.widgets.roundBtn:addEventListener(UIEventType_TouchMove, function(context)
      self:OnRoundBtnTouchMove(context)
    end)
    self.widgets.roundBtn:addEventListener(UIEventType_TouchEnd, function(context)
      self:OnRoundBtnTouchEnd(context)
    end)
    self.widgets.xInput:addEventListener(UIEventType_LostFocus, function(context)
      self:OnInputEdited()
    end)
    self.widgets.yInput:addEventListener(UIEventType_LostFocus, function(context)
      self:OnInputEdited()
    end)
  end
end

function SettingItemDirection:OnRemove()
end

function SettingItemDirection:UpdateXYView(x, y)
  self.widgets.xInput:setText(x or 0)
  self.widgets.yInput:setText(y or 0)
end

function SettingItemDirection:SetXYValue(x, y)
  if not x or not y then
    return
  end
  local posX = self.centerPosX + x
  local posY = self.centerPosY - y
  self:UpdateXYView(x, y)
  self.widgets.dot:setPosition(posX, posY)
end

function SettingItemDirection:GetTwoPointDistance(x1, y1, x2, y2)
  return math.sqrt(math.pow(y2 - y1, 2) + math.pow(x2 - x1, 2))
end

function SettingItemDirection:moveDot(context)
  local pos = self.widgets.roundBtn:globalToLocal({
    x = context:getInput():getX(),
    y = context:getInput():getY()
  })
  if not (pos and pos.x) or not pos.y then
    return
  end
  local x = pos.x
  local y = pos.y
  local dotPosX = x - self.dotSize / 2
  local dotPosY = y - self.dotSize / 2
  local d = self:GetTwoPointDistance(self.centerPosX, self.centerPosY, dotPosX, dotPosY)
  if d > self.roundSize / 2 then
  else
    self.widgets.dot:setPosition(dotPosX, dotPosY)
    self:UpdateXYView(x - 100, 100 - y)
  end
end

function SettingItemDirection:OnRoundBtnClicked(context)
  self:moveDot(context)
end

function SettingItemDirection:OnRoundBtnTouchBegin(context)
  self:moveDot(context)
  context:captureTouch()
  context:stopPropagation()
end

function SettingItemDirection:OnRoundBtnTouchMove(context)
  local inputEvent = context:getInput()
  local touch = inputEvent:getTouch()
  if touch then
    self:moveDot(context)
  end
end

function SettingItemDirection:OnRoundBtnTouchEnd(context)
  context:stopPropagation()
end
