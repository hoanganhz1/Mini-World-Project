local ScrollTextControl = Class("ScrollTextControl")

function ScrollTextControl:Create(param)
  return ClassList.ScrollTextControl.new(param)
end

function ScrollTextControl:Init(param)
  self.maxLength = 100
  self.maxWordNum = 999
  self.scrollEnable = true
  self.DEFAULT_POS = {
    LEFT = 1,
    CENTER = 2,
    RIGHT = 3
  }
  self.defaultPosType = self.DEFAULT_POS.CENTER
  self.string = ""
  self.autoSizeDisplayArea = false
end

function ScrollTextControl:SetName(name)
  self.nodeName = name
end

function ScrollTextControl:SetListViewNode(node)
  self.viewNode = node
end

function ScrollTextControl:SetCellNode(node)
  self.cellNode = node
end

function ScrollTextControl:SetTextNode(node)
  self.textNode = node
end

function ScrollTextControl:SetString(str)
  self.string = str
  if not self.textNode or tolua.isnull(self.textNode) then
    MiniLogError("error!!! ScrollTextControl:SetString textNode is nil")
    return
  end
  self.textNode:setText(self.string)
  local newWidth = self.textNode:getWidth()
  MiniLog("ScrollTextControl:SetString", str, "newWidth =", newWidth)
  MiniLog("ScrollTextControl:SetString self.maxLength =", self.maxLength)
  self:ResizeCutString()
  self:ResizeDisplayArea()
end

function ScrollTextControl:ResizeCutString()
  local newWidth = self.textNode:getWidth()
  if newWidth > self.maxLength then
    MiniLog("ScrollTextControl:SetString self.scrollEnable =", self.scrollEnable)
    if not self.scrollEnable then
      local displayStr = GetInst("GameHallToolInterface"):CutStringByWord(self.string, self.maxWordNum)
      self.textNode:setText(displayStr)
      newWidth = self.textNode:getWidth()
      MiniLog("ScrollTextControl:SetString resize newWidth =", newWidth)
    end
  end
end

function ScrollTextControl:ResizeDisplayArea()
  local newWidth = self.textNode:getWidth()
  if newWidth > self.maxLength then
    if self.scrollEnable then
      newWidth = self.maxLength
    else
    end
  elseif self.defaultPosType == self.DEFAULT_POS.CENTER then
    newWidth = self.maxLength
  end
  if self.autoSizeDisplayArea then
    if self.cellNode then
      self.cellNode:setWidth(newWidth)
    end
    if self.viewNode then
      self.viewNode:setWidth(newWidth)
    end
  end
end

function ScrollTextControl:SetAutoSizeDisplayArea(isAutoSize)
  self.autoSizeDisplayArea = isAutoSize
end

function ScrollTextControl:SetMaxLength(length)
  self.maxLength = length
end

function ScrollTextControl:SetMaxWordNum(max)
  self.maxWordNum = max
end

function ScrollTextControl:SetScrollSpeed(speed)
  self.scrollSpeed = speed
end

function ScrollTextControl:SetDefaultPos(posType)
  self.defaultPosType = posType
end

function ScrollTextControl:OnUpdate(dt)
  if self.textNode and not tolua.isnull(self.textNode) then
    local textWidth = self.textNode:getWidth()
    if self.scrollEnable and textWidth > self.maxLength then
      self:ScrollText()
    else
      self:MoveTextToDefaultPos()
    end
  end
end

function ScrollTextControl:ScrollText()
  if self.textNode and not tolua.isnull(self.textNode) then
    local textWidth = self.textNode:getWidth()
    local x = self.textNode:getX()
    x = x - self.scrollSpeed
    if x < -textWidth then
      x = 0
    end
    self.textNode:setX(x)
  end
end

function ScrollTextControl:MoveTextToDefaultPos()
  if self.defaultPosType == self.DEFAULT_POS.LEFT then
    self:MoveTextToLeft()
  elseif self.defaultPosType == self.DEFAULT_POS.CENTER then
    self:MoveTextToCenter()
  elseif self.defaultPosType == self.DEFAULT_POS.RIGHT then
    self:MoveTextToRight()
  end
end

function ScrollTextControl:MoveTextToCenter()
  if self.textNode and not tolua.isnull(self.textNode) then
    local textWidth = self.textNode:getWidth()
    local x = 0
    if textWidth < self.maxLength then
      x = (self.maxLength - textWidth) / 2
    else
      x = -(textWidth - self.maxLength) / 2
    end
    self.textNode:setX(x)
  end
end

function ScrollTextControl:MoveTextToLeft()
  if self.textNode and not tolua.isnull(self.textNode) then
    local x = 0
    self.textNode:setX(x)
  end
end

function ScrollTextControl:MoveTextToRight()
  if self.textNode and not tolua.isnull(self.textNode) then
    local textWidth = self.textNode:getWidth()
    local x = self.maxLength - textWidth
    self.textNode:setX(x)
  end
end

function ScrollTextControl:SetScrollEnable(isEnable)
  self.scrollEnable = isEnable
  if self.textNode and not tolua.isnull(self.textNode) then
    self:SetString(self.string)
    local textWidth = self.textNode:getWidth()
    if isEnable and textWidth > self.maxLength then
    else
      self:MoveTextToDefaultPos()
    end
  end
end
