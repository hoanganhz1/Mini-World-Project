local MiniUIAgreementView = Class("MiniUIAgreementView")

function MiniUIAgreementView:onLoad()
  print("onLoadonLoadonLoadonLoad", self.rootNode)
  if not self.rootNode then
    return
  end
  self.btn_read = self.rootNode:getChild("title_2")
  self.btn_agreement_1 = self.rootNode:getChild("n11")
  self.btn_agreement_2 = self.rootNode:getChild("n12")
  self.btn_accept = self.rootNode:getChild("btn_o")
  self.btn_reject = self.rootNode:getChild("btn_w")
end

function MiniUIAgreementView:init()
end
