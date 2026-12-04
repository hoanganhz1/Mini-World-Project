local LuckSquareReviveRewardCtrl = Class("LuckSquareReviveRewardCtrl", ClassList.UIBaseCtrl)

function LuckSquareReviveRewardCtrl:Create(param)
  return ClassList.LuckSquareReviveRewardCtrl.new(param)
end

function LuckSquareReviveRewardCtrl:Init(param)
end

function LuckSquareReviveRewardCtrl:Start()
end

function LuckSquareReviveRewardCtrl:Refresh()
  self.view:UpdateView(self.model:GetIncomingParam())
end

function LuckSquareReviveRewardCtrl:CloseBtn_OnClick()
  GetInst("UIManager"):Close(self.define.uiName)
end

return LuckSquareReviveRewardCtrl
