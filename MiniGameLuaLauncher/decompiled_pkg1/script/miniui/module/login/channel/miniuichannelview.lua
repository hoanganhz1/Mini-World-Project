local MiniUIChannelView = Class("MiniUIChannelView")

function MiniUIChannelView:onLoad()
  print("onLoadonLoadonLoadonLoad", self.rootNode)
  if not self.rootNode then
    return
  end
  self.btn_close = self.rootNode:getChildByPath("n24.n5")
  self.btn_login_mobile = self.rootNode:getChild("n11")
  self.btn_login_mini = self.rootNode:getChild("n12")
  self.btn_login_visitor = self.rootNode:getChild("n15")
  self.btn_login_fb = self.rootNode:getChild("n19")
  self.btn_register = self.rootNode:getChild("n16")
end

function MiniUIChannelView:init()
  if self.closeBtn then
    if param and param.closeCan == false then
      self.closeBtn:setVisible(false)
    else
      self.closeBtn:setVisible(true)
    end
  end
end

function MiniUIChannelView:showBtnIos(show)
  do return end
  self.btn_login_ios:setVisible(show)
end

function MiniUIChannelView:showBtnWeChat(show)
  do return end
  self.btn_login_weixin:setVisible(show)
end

function MiniUIChannelView:showBtnQQ(show)
  do return end
  self.btn_login_qq:setVisible(show)
end

function MiniUIChannelView:showFindNewAccount(show)
  do return end
  self.btn_login_find:setVisible(show)
end

function MiniUIChannelView:refreshLoginBtsPos()
  local bts = {
    self.btn_login_weixin,
    self.btn_login_qq,
    self.btn_login_ios
  }
  local posIndex = 1
  for index = 1, #bts do
    if bts[index] and bts[index]:isVisible() and self.login_bts_pos[posIndex] then
      bts[index]:setPosition(self.login_bts_pos[posIndex].x, self.login_bts_pos[posIndex].y)
      posIndex = posIndex + 1
    end
  end
end
