local LuckSquarePlayDescCtrl = Class("LuckSquarePlayDescCtrl", ClassList.UIBaseCtrl)

function LuckSquarePlayDescCtrl:Create(param)
  return ClassList.LuckSquarePlayDescCtrl.new(param)
end

function LuckSquarePlayDescCtrl:Init(param)
end

function LuckSquarePlayDescCtrl:Start()
end

function LuckSquarePlayDescCtrl:Refresh()
  self.view:UpdateView(self.model:GetIncomingParam())
end

function LuckSquarePlayDescCtrl:CloseBtn_OnClick()
  GetInst("UIManager"):Close(self.define.uiName)
end

return LuckSquarePlayDescCtrl
