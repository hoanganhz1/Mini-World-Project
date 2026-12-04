local MaterialLibItemTipsCtrl = Class("MaterialLibItemTipsCtrl", ClassList.UIBaseCtrl)

function MaterialLibItemTipsCtrl:Create(param)
  return ClassList.MaterialLibItemTipsCtrl.new(param)
end

function MaterialLibItemTipsCtrl:Init()
end

function MaterialLibItemTipsCtrl:Start()
end

function MaterialLibItemTipsCtrl:Refresh()
end

function MaterialLibItemTipsCtrl:Show()
end

function MaterialLibItemTipsCtrl:Reset()
end

function MaterialLibItemTipsCtrl:setTipsInfo(data, parent)
  self.view:UpdateUI(data, parent)
end

function MaterialLibItemTipsCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
end
