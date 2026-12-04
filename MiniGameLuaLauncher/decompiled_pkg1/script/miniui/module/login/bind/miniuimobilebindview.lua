local MiniUIMobileBindView = Class("MiniUIMobileBindView")

function MiniUIMobileBindView:onLoad()
  print("onLoadonLoadonLoadonLoad", self.rootNode)
  if not self.rootNode then
    return
  end
  self.closeBtn = self.rootNode:getChildByPath("frame.closeButton")
  self.btn_return = self.rootNode:getChildByPath("frame.btn_return")
  self.input_mobile = self.rootNode:getChild("input_1")
  self.btn_next = self.rootNode:getChild("btn_next")
  self.text_mobile = self.rootNode:getChild("n23")
  self.input_code = self.rootNode:getChild("input_2")
  self.btn_get_code = self.rootNode:getChild("n21")
  self.btn_bind = self.rootNode:getChild("btn_bind")
  self.pageController = self.rootNode:getController("page")
  self.bindController = self.rootNode:getController("bind")
end

function MiniUIMobileBindView:init(param)
  self.btn_get_code:setTitle(GetS(3417))
  if self.closeBtn then
    if param and param.closeCan == false then
      self.closeBtn:setVisible(false)
    else
      self.closeBtn:setVisible(true)
    end
  end
end

function MiniUIMobileBindView:setBtnCoolDown(isCool)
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

function MiniUIMobileBindView:setCoolDownTime(time)
  self.btn_get_code:setTitle(GetS(3418) .. "(" .. time .. ")")
end

function MiniUIMobileBindView:setMobileText(mobile)
  self.text_mobile:setText(mobile)
end

function MiniUIMobileBindView:updateSelectdIndex(index)
  self.pageController:setSelectedIndex(index or 0)
end

function MiniUIMobileBindView:getSelectdIndex()
  return self.pageController:getSelectedIndex()
end

function MiniUIMobileBindView:setBindTypeView(index)
  self.bindController:setSelectedIndex(index or 0)
end

function MiniUIMobileBindView:getBindTypeView()
  return self.bindController:getSelectedIndex()
end
