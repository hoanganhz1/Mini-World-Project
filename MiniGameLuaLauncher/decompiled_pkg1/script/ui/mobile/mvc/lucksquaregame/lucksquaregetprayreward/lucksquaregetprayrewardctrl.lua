local LuckSquareGetPrayRewardCtrl = Class("LuckSquareGetPrayRewardCtrl", ClassList.UIBaseCtrl)

function LuckSquareGetPrayRewardCtrl:Create(param)
  return ClassList.LuckSquareGetPrayRewardCtrl.new(param)
end

function LuckSquareGetPrayRewardCtrl:Init(param)
end

function LuckSquareGetPrayRewardCtrl:Start()
end

function LuckSquareGetPrayRewardCtrl:Refresh()
  self.view:UpdateView(self.model:GetIncomingParam())
end

function LuckSquareGetPrayRewardCtrl:CloseBtn_OnClick()
  GetInst("UIManager"):Close(self.define.uiName)
end

return LuckSquareGetPrayRewardCtrl
