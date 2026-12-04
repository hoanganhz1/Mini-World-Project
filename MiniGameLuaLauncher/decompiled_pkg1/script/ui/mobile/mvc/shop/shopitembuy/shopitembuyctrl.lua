local ShopItemBuyCtrl = Class("ShopItemBuyCtrl", ClassList.UIBaseCtrl)

function ShopItemBuyCtrl:Create(param)
  return ClassList.ShopItemBuyCtrl.new(param)
end

function ShopItemBuyCtrl:Init(param)
end

function ShopItemBuyCtrl:Start()
end

function ShopItemBuyCtrl:Refresh()
  self:Reset()
end

function ShopItemBuyCtrl:Reset()
  self.param = nil
end

function ShopItemBuyCtrl:UpdateCtrl(param)
  self.param = param
  if self.param and self.param.propDef then
    self.view:UpdateBuyItemFrame(self.param.propDef)
    self.view:UpdateBtnState(self.param.propDef, self.param.btnInfo)
  end
end

function ShopItemBuyCtrl:FuncBtnClicked()
  local idx = this:GetClientID()
  if self.param and self.param.btnInfo and self.param.btnInfo[idx] and self.param.btnInfo[idx].callback then
    self.param.btnInfo[idx].callback()
  end
  GetInst("UIManager"):Close(self.define.uiName)
end
