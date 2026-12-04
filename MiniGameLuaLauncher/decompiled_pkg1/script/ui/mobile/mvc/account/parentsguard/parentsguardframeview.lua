local ParentsGuardFrameView = Class("ParentsGuardFrameView", ClassList.UIBaseView)

function ParentsGuardFrameView:Create(param)
  return ClassList.ParentsGuardFrameView.new(param)
end

function ParentsGuardFrameView:Init(param)
  self.ChenDi = getglobal("ParentsGuardFrameChenDi")
  self.Desc = getglobal("ParentsGuardFrameDesc")
  self.Desc:SetText("", 61, 69, 70)
  self.CloseBtn = getglobal("ParentsGuardFrameCloseBtn")
end

function ParentsGuardFrameView:Reset()
end

function ParentsGuardFrameView:UpdateUI(msgText)
  self.Desc:SetText(msgText, 61, 69, 70)
  self:UpdateHeight()
end

function ParentsGuardFrameView:UpdateHeight()
  local totalHeight = self.Desc:GetTotalHeight()
  self.Desc:SetHeight(totalHeight)
  self.ChenDi:SetHeight(totalHeight + 130)
end
