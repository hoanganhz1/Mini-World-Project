local activity_douluo_loadingView = Class("activity_douluo_loadingView", ClassList.UIBaseView)

function activity_douluo_loadingView:Create(param)
  return ClassList.activity_douluo_loadingView.new(param)
end

function activity_douluo_loadingView:Init(param)
  self.super:Init(param)
end

function activity_douluo_loadingView:InitView()
  self.root:SetFrameLevel(32766)
  self.widgets.img_loading02 = self.root:getChild("img_loading02")
end
