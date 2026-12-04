local MapDetailInfoDataCtrl = Class("MapDetailInfoDataCtrl", ClassList.UIBaseCtrl)

function MapDetailInfoDataCtrl:Create(param)
  return ClassList.MapDetailInfoDataCtrl.new(param)
end

function MapDetailInfoDataCtrl:Init(param)
end

function MapDetailInfoDataCtrl:Start()
end

function MapDetailInfoDataCtrl:Refresh()
  self.view:Refresh(self.model:GetData())
end

function MapDetailInfoDataCtrl:Reset()
end

function MapDetailInfoDataCtrl:CloseBtn_OnClick()
  GetInst("UIManager"):Close(self.define.uiName)
end
