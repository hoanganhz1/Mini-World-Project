local MiniUINewAccountTipsView = Class("MiniUINewAccountTipsView")

function MiniUINewAccountTipsView:onLoad()
  if not self.rootNode then
    return
  end
  self.closeBtn = self.rootNode:getChildByPath("frame.closeButton")
  self.txt_title = self.rootNode:getChildByPath("title")
  self.bt_sure = self.rootNode:getChildByPath("btn_o")
  self.bt_cancle = self.rootNode:getChildByPath("btn_w")
  self.txt_content = self.rootNode:getChildByPath("context")
  self.txt_warn = self.rootNode:getChildByPath("warn")
end

function MiniUINewAccountTipsView:init(param)
  if not param then
    return
  end
  if param.title and string.len(param.title) > 0 then
    self.txt_title:setVisible(true)
    self.txt_title:setText(tostring(param.title))
  else
    self.txt_title:setVisible(false)
  end
  if param.content.normal and 0 < string.len(param.content.normal) then
    self.txt_content:setVisible(true)
    self.txt_content:setText(tostring(param.content.normal))
  else
    self.txt_content:setVisible(false)
  end
  if param.content.warn and 0 < string.len(param.content.warn) then
    self.txt_warn:setVisible(true)
    self.txt_warn:setText(tostring(param.content.warn))
  else
    self.txt_warn:setVisible(false)
  end
  local visibleBt = {}
  if param.next then
    self.bt_sure:setVisible(true)
    self.bt_sure:setTitle(param.next.title or "")
    visibleBt[#visibleBt + 1] = self.bt_sure
  else
    self.bt_sure:setVisible(false)
  end
  if param.cancle then
    self.bt_cancle:setVisible(true)
    self.bt_cancle:setText(param.cancle.title or "")
    visibleBt[#visibleBt + 1] = self.bt_cancle
  else
    self.bt_cancle:setVisible(false)
  end
  if #visibleBt == 1 then
    visibleBt[1]:setPosition(self.bt_sure:getPositon().x, (self.bt_sure:getPosition().y + self.bt_cancle:getPosition().y) * 0.5)
  end
end
