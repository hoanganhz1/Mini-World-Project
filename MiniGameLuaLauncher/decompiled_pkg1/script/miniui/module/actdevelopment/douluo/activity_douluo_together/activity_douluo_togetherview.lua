local activity_douluo_togetherView = Class("activity_douluo_togetherView", ClassList.UIBaseView)

function activity_douluo_togetherView:Create(param)
  return ClassList.activity_douluo_togetherView.new(param)
end

function activity_douluo_togetherView:Init(param)
  self.super:Init(param)
end

function activity_douluo_togetherView:InitView()
  self.root:SetFrameLevel(5)
end
