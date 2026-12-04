local ResourceShopItemTipsCtrl = Class("ResourceShopItemTipsCtrl", ClassList.UIBaseCtrl)

function ResourceShopItemTipsCtrl:Create(param)
  return ClassList.ResourceShopItemTipsCtrl.new(param)
end

function ResourceShopItemTipsCtrl:Init()
end

function ResourceShopItemTipsCtrl:Start()
end

function ResourceShopItemTipsCtrl:Refresh()
end

function ResourceShopItemTipsCtrl:Show()
end

function ResourceShopItemTipsCtrl:Reset()
end

function ResourceShopItemTipsCtrl:setTipsInfo(data, parent)
  self.view:UpdateUI(data, parent)
end

function ResourceShopItemTipsCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
end
