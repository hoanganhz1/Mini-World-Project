local activity_base_loadingView = Class("activity_base_loadingView", ClassList.UIBaseView)

function activity_base_loadingView:Create(param)
  return ClassList.activity_base_loadingView.new(param)
end

function activity_base_loadingView:Init(param)
  self.super:Init(param)
end

function activity_base_loadingView:InitView()
end
