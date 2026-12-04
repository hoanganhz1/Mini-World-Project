local activity_douluo_getView = Class("activity_douluo_getView", ClassList.UIBaseView)

function activity_douluo_getView:Create(param)
  return ClassList.activity_douluo_getView.new(param)
end

function activity_douluo_getView:Init(param)
  self.super:Init(param)
end

function activity_douluo_getView:InitView()
  self.root:SetFrameLevel(8)
end
