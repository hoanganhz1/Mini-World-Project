local ShopAdLocateView = Class("ShopAdLocateView", ClassList.UIBaseView)

function ShopAdLocateView:Create(param)
  return ClassList.ShopAdLocateView.new(param)
end

function ShopAdLocateView:Init()
  self.OnceBtnTick = getglobal("ShopAdLocateOnceBtnTick")
end

function ShopAdLocateView:GetOnceBtnTick()
  return self.OnceBtnTick
end
