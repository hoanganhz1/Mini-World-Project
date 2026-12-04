local MiniUITipsView = Class("MiniUITipsView")

function MiniUITipsView:onLoad()
  print("onLoadonLoadonLoadonLoad", self.rootNode)
  if not self.rootNode then
    return
  end
  self.closeBtn = self.rootNode:getChildByPath("frame.closeButton")
  self.btn_return = self.rootNode:getChildByPath("frame.btn_return")
  self.title = self.rootNode:getChild("title")
  self.context = self.rootNode:getChild("context")
  self.btn_o = self.rootNode:getChild("btn_o")
  self.btn_w = self.rootNode:getChild("btn_w")
end

function MiniUITipsView:init(param)
  if self.closeBtn then
    if param and param.closeCan == true then
      self.closeBtn:setVisible(true)
    else
      self.closeBtn:setVisible(false)
    end
  end
end

function MiniUITipsView:setTipsTitle(title)
  if self.title ~= nil then
    self.title:setText(title)
  end
end

function MiniUITipsView:setTipsContext(context)
  if self.context ~= nil then
    self.context:setText(context)
  end
end

function MiniUITipsView:setBtnOText(text)
  if self.btn_o ~= nil then
    self.btn_o:setText(text)
  end
end

function MiniUITipsView:setBtnWText(text)
  if self.btn_w ~= nil then
    self.btn_w:setText(text)
  end
end
