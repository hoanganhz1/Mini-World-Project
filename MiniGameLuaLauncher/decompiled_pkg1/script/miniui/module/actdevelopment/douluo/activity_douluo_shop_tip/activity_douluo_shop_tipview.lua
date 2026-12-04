local activity_douluo_shop_tipView = Class("activity_douluo_shop_tipView", ClassList.UIBaseView)

function activity_douluo_shop_tipView:Create(param)
  return ClassList.activity_douluo_shop_tipView.new(param)
end

function activity_douluo_shop_tipView:Init(param)
  self.super:Init(param)
end

function activity_douluo_shop_tipView:InitView()
  self.root:SetFrameLevel(8)
end
