local main_cartoonView = Class("main_cartoonView", ClassList.UIBaseView)

function main_cartoonView:Create(param)
  return ClassList.main_cartoonView.new(param)
end

function main_cartoonView:Init(param)
  self.super:Init(param)
end

function main_cartoonView:InitView()
  self.widgets.cartoon_img = self.root:getChild("cartoon_img")
end
