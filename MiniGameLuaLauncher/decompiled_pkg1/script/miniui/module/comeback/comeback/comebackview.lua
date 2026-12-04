local ComeBackView = Class("ComeBackView", ClassList.UIBaseView)

function ComeBackView:Create(param)
  return ClassList.ComeBackView.new(param)
end

function ComeBackView:Init(param)
  self.super:Init(param)
end

function ComeBackView:InitView()
  self.widgets.loader_bg:setURL("ui/mobile/texture0/bigtex/bg_return_ceremony.png")
end
