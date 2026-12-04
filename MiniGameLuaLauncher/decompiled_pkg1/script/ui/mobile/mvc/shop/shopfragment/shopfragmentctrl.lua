local ShopFragMentCtrl = Class("ShopFragMentCtrl", ClassList.UIBaseCtrl)

function ShopFragMentCtrl:Create(param)
  return ClassList.ShopFragMentCtrl.new(param)
end

function ShopFragMentCtrl:Init(param)
end

function ShopFragMentCtrl:Start()
  local config = self.model:GetByKey("prizeDrawConfig")
  self.view:InitCapsuleToysBt(config)
end

function ShopFragMentCtrl:Refresh()
  self.view:UpdateView()
end

function ShopFragMentCtrl:Reset()
end

function ShopFragMentCtrl:UpdatePartCell(tableView, index)
  return self.view:UpdatePartCell(tableView, index)
end

function ShopFragMentCtrl:GetPartCellCount()
  return self.view:GetPartCellCount()
end

function ShopFragMentCtrl:GetPartCellSize(index)
  return self.view:GetPartCellSize(index)
end

function ShopFragMentCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
end

function ShopFragMentCtrl:ExchangeBtnClicked()
  local cell = this:GetParentFrame()
  local partIndex = cell:GetClientID() + 1
  self.view:OpenExchangeConfirmationView(partIndex)
  self.model:SetCellIndex(partIndex)
end

function ShopFragMentCtrl:ExchangeFinishBtnClicked()
  local partIndex = self.model:GetCellIndex()
  GetInst("UIManager"):GetCtrl("ShopPrizeDraw"):SetUpdateClipCountChange(true)
  self.view:ExchangeFinishBtnClicked(partIndex)
end

function ShopFragMentCtrl:ExchangeCloseBtn()
  self.view:ExchangeCloseBtn()
end

function ShopFragMentCtrl:CloseMessageBtnClicked()
  self.view:CloseMessageBtnClicked()
end

function ShopFragMentCtrl:UpdateCell(count)
  self.view:UpdateCell(count)
end

function ShopFragMentCtrl:CapsuleToysBtClicked()
  local id = this:GetClientID()
  self.view:HideAllUI()
  GetInst("UIManager"):GetCtrl("ShopPrizeDraw"):CapsuleToysBtClicked(id)
end
