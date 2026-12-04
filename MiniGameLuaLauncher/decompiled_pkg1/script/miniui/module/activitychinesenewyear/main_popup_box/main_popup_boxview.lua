local main_popup_boxView = Class("main_popup_boxView", ClassList.UIBaseView)

function main_popup_boxView:Create(param)
  return ClassList.main_popup_boxView.new(param)
end

function main_popup_boxView:Init(param)
  self.super:Init(param)
end

function main_popup_boxView:showTips(isShow)
  self.root:getController("c1"):setSelectedIndex(isShow)
end
