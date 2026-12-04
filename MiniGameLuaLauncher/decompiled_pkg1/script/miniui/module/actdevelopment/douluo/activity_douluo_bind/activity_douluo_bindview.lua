local activity_douluo_bindView = Class("activity_douluo_bindView", ClassList.UIBaseView)

function activity_douluo_bindView:Create(param)
  return ClassList.activity_douluo_bindView.new(param)
end

function activity_douluo_bindView:Init(param)
  self.super:Init(param)
end

function activity_douluo_bindView:InitView()
  self.root:SetFrameLevel(5)
end
