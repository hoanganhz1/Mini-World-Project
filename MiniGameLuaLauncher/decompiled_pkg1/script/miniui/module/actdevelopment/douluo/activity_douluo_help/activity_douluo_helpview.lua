local activity_douluo_helpView = Class("activity_douluo_helpView", ClassList.UIBaseView)

function activity_douluo_helpView:Create(param)
  return ClassList.activity_douluo_helpView.new(param)
end

function activity_douluo_helpView:Init(param)
  self.super:Init(param)
end

function activity_douluo_helpView:InitView()
  self.root:SetFrameLevel(6)
end
