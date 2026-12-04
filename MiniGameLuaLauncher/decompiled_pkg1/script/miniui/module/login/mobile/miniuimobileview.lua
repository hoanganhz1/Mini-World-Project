local MiniUIMobileView = Class("MiniUIMobileView")

function MiniUIMobileView:onLoad()
  print("onLoadonLoadonLoadonLoad", self.rootNode)
  if not self.rootNode then
    return
  end
  self.closeBtn = self.rootNode:getChildByPath("frame.closeButton")
  self.btn_return = self.rootNode:getChildByPath("frame.btn_return")
  self.input_mobile = self.rootNode:getChild("input_1")
  self.input_code = self.rootNode:getChild("input_2")
  self.btn_get_code = self.rootNode:getChild("n11")
  self.btn_agree = self.rootNode:getChild("btn_o")
end

function MiniUIMobileView:init(param)
  if self.closeBtn then
    if param and param.closeCan == false then
      self.closeBtn:setVisible(false)
    else
      self.closeBtn:setVisible(true)
    end
  end
  self.btn_get_code:setTitle(GetS(3417))
end

function MiniUIMobileView:setBtnCoolDown(isCool)
  if isCool then
    self.btn_get_code:setTouchable(false)
    self.btn_get_code:getChild("n0"):setGrayed(true)
    self.btn_get_code:getChild("title"):setColor({
      r = 180,
      g = 180,
      b = 180
    })
  else
    self.btn_get_code:setTouchable(true)
    self.btn_get_code:getChild("n0"):setGrayed(false)
    self.btn_get_code:getChild("title"):setColor({
      r = 246,
      g = 148,
      b = 32
    })
    self.btn_get_code:setTitle(GetS(3417))
  end
end

function MiniUIMobileView:setCoolDownTime(time)
  self.btn_get_code:setTitle(GetS(3418) .. "(" .. time .. ")")
end
