local LuckSquareGameOverCtrl = Class("LuckSquareGameOverCtrl", ClassList.UIBaseCtrl)

function LuckSquareGameOverCtrl:Create(param)
  return ClassList.LuckSquareGameOverCtrl.new(param)
end

function LuckSquareGameOverCtrl:Init(param)
end

function LuckSquareGameOverCtrl:Start()
end

function LuckSquareGameOverCtrl:Refresh()
  self.view:UpdateView(self.model:GetIncomingParam())
end

function LuckSquareGameOverCtrl:CloseBtn_OnClick()
  GetInst("UIManager"):GetCtrl("LuckSquareGame"):GiveUpGame_OnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
  LuckSquare_ReportEvent("LUCK_BOX_DEATH", "-", "view")
end

function LuckSquareGameOverCtrl:AgainBtn_OnClick()
  GetInst("UIManager"):GetCtrl("LuckSquareGame"):GiveUpGame_OnClicked(true)
  LuckSquare_ReportEvent("LUCK_BOX_DEATH", "again_button", "click")
end

return LuckSquareGameOverCtrl
