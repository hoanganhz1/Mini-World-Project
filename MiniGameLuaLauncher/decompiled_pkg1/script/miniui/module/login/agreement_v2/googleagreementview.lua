local GoogleAgreementView = Class("GoogleAgreementView")

function GoogleAgreementView:onLoad()
  print("onLoadonLoadonLoadonLoad", self.rootNode)
  if not self.rootNode then
    return
  end
  self.btn_read = self.rootNode:getChild("title_2")
  self.listview = self.rootNode:getChild("n20")
  self.text_privacy_0 = self.listview:getChild("text_privacy_0")
  self.text_privacy = self.listview:getChild("text_privacy")
  self.btn_accept = self.rootNode:getChild("btn_o")
end

function GoogleAgreementView:init()
  local packageStr = GetS(50391)
  self.text_privacy_0:setText(packageStr)
  local packageStr_2 = GetS(50392) .. " <a href='event:Not_important'>" .. GetS(50389) .. "</a>" .. GetS(50393)
  self.text_privacy:setText(packageStr_2)
end
