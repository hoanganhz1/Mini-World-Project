local LuckSquareConfirmOverCtrl = Class("LuckSquareConfirmOverCtrl", ClassList.UIBaseCtrl)

function LuckSquareConfirmOverCtrl:Create(param)
  return ClassList.LuckSquareConfirmOverCtrl.new(param)
end

function LuckSquareConfirmOverCtrl:Init(param)
end

function LuckSquareConfirmOverCtrl:Start()
end

function LuckSquareConfirmOverCtrl:Refresh()
  self.view:UpdateView(self.model:GetIncomingParam())
end

function LuckSquareConfirmOverCtrl:CloseBtn_OnClick()
  GetInst("UIManager"):Close(self.define.uiName)
end

function LuckSquareConfirmOverCtrl:ContinueBtn_OnClick()
  self:CloseBtn_OnClick()
end

function LuckSquareConfirmOverCtrl:Exit_OnClicked()
  GetInst("UIManager"):GetCtrl("LuckSquareGame"):RequestFinishGame(true)
  self:CloseBtn_OnClick()
end

return LuckSquareConfirmOverCtrl
