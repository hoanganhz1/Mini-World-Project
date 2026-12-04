local MiniUIConfirmView = Class("MiniUIConfirmView")

function MiniUIConfirmView:onLoad()
  print("onLoadonLoadonLoadonLoad", self.rootNode)
  if not self.rootNode then
    return
  end
  self.title_text = self.rootNode:getChild("title_1")
  self.btn_o = self.rootNode:getChild("btn_o")
  self.btn_w = self.rootNode:getChild("btn_w")
  self.text_mobile = self.rootNode:getChild("title_4")
  self.c1Controller = self.rootNode:getController("c1")
  self.text_mobile_desc = self.text_mobile:getText()
end

function MiniUIConfirmView:init()
end

function MiniUIConfirmView:updateSelectdIndex(index)
  self.c1Controller:setSelectedIndex(index or 0)
end

function MiniUIConfirmView:getSelectdIndex()
  return self.c1Controller:getSelectedIndex()
end

function MiniUIConfirmView:updateMobileDesc(mobile)
  local text = string.format(self.text_mobile_desc, GenerateUBBStr("#c1ec832" .. mobile))
  self.text_mobile:setText(text)
end
