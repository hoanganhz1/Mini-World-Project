local main_popup_csjlView = Class("main_popup_csjlView", ClassList.UIBaseView)

function main_popup_csjlView:Create(param)
  return ClassList.main_popup_csjlView.new(param)
end

function main_popup_csjlView:Init(param)
  self.super:Init(param)
end

function main_popup_csjlView:InitView()
  self.widgets.count1Txt = self.root:getChild("count1Txt")
  self.widgets.count2Txt = self.root:getChild("count2Txt")
  self.widgets.count3Txt = self.root:getChild("count3Txt")
  self.widgets.count4Txt = self.root:getChild("count4Txt")
  self.widgets.count5Txt = self.root:getChild("count5Txt")
  self.widgets.count6Txt = self.root:getChild("count6Txt")
  self.widgets.count7Txt = self.root:getChild("count7Txt")
  self.widgets.count8Txt = self.root:getChild("count8Txt")
end
