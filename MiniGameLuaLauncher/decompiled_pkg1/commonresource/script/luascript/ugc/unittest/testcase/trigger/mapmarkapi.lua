local MapmarkApi = ClassEx("MapmarkApi", ClassList.TestCaseBase)

function MapmarkApi:deleteShape()
  local ret = GameVM.MapMark:deleteShape(self.shapeid)
  if ret == ErrorCode.OK then
    self:Log("deleteShapeState: true")
  else
    self:Log("deleteShapeState: false")
    self:SetIsSuccessEx(false)
  end
end

function MapmarkApi:setShapeColor()
  local ret = GameVM.MapMark:setShapeColor(self.shapeid, 100, 200, 222)
  if ret == ErrorCode.OK then
    self:Log("setShapeColorState: true")
  else
    self:Log("setShapeColorState: false")
    self:SetIsSuccessEx(false)
  end
end

function MapmarkApi:showShape()
  local ret = GameVM.MapMark:showShape(self.shapeid, true)
  if ret == ErrorCode.OK then
    self:Log("showShapeState: true")
  else
    self:Log("showShapeState: false")
    self:SetIsSuccessEx(false)
  end
end

function MapmarkApi:updateLine()
  local ret = GameVM.MapMark:updateLine(self.shapeid2, 100, 100, 200, 200)
  if ret == ErrorCode.OK then
    self:Log("updateLineState: true")
  else
    self:Log("updateLineState: false")
    self:SetIsSuccessEx(false)
  end
end

function MapmarkApi:updateRectangle()
  local ret = GameVM.MapMark:updateRectangle(self.shapeid, 100, 100, 200, 200)
  if ret == ErrorCode.OK then
    self:Log("updateRectangleState: true")
  else
    self:Log("updateRectangleState: false")
    self:SetIsSuccessEx(false)
  end
end

function MapmarkApi:updateCircle()
  local ret = GameVM.MapMark:updateCircle(self.shapeid1, 100, 100, 200)
  if ret == ErrorCode.OK then
    self:Log("updateCircleState: true")
  else
    self:Log("updateCircleState: false")
    self:SetIsSuccessEx(false)
  end
end

function MapmarkApi:OnStart()
  self.ret, self.shapeid = GameVM.MapMark:newShape(1, true, 200, 100, 100, 255, 1)
  self.ret1, self.shapeid1 = GameVM.MapMark:newShape(2, true, 200, 100, 100, 255, 2)
  self.ret2, self.shapeid2 = GameVM.MapMark:newShape(0, true, 200, 100, 100, 255, 3)
  if self.shapeid1 then
    self:updateCircle()
  end
  if self.shapeid2 then
    self:updateLine()
  end
  if self.shapeid and self.ret == ErrorCode.OK then
    self:Log("newShapeState: true")
    self:setShapeColor()
    self:showShape()
    self:updateRectangle()
  else
    self:Log("newShapeState: false")
    self:SetIsSuccessEx(false)
  end
  self:deleteShape()
end
