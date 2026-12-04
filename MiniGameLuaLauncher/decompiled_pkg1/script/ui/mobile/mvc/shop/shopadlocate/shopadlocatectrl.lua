local ShopAdLocateCtrl = Class("ShopAdLocateCtrl", ClassList.UIBaseCtrl)

function ShopAdLocateCtrl:Create(param)
  return ClassList.ShopAdLocateCtrl.new(param)
end

function ShopAdLocateCtrl:Init(param)
end

function ShopAdLocateCtrl:Start()
end

function ShopAdLocateCtrl:ShopAdLocate_CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
end

function ShopAdLocateCtrl:ShopAdLocate_GotoBtnClicked()
  MINIW__OpenAdTrackingSetting()
end

function ShopAdLocateCtrl:ShopAdLocate_OnceBtnClicked()
  local OnceBtnTick = self.view:GetOnceBtnTick()
  if OnceBtnTick:IsShown() then
    OnceBtnTick:Hide()
    setkv("shop_ad_track_tipagain", 1)
  else
    OnceBtnTick:Show()
    setkv("shop_ad_track_tipagain", 0)
  end
end
