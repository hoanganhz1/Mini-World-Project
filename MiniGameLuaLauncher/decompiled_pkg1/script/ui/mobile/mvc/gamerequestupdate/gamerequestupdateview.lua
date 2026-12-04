local GameRequestUpdateView = Class("GameRequestUpdateFrameView", ClassList.UIBaseView)

function GameRequestUpdateView:Create(param)
  return ClassList.GameRequestUpdateFrameView.new(param)
end

function GameRequestUpdateView:Hide()
  getglobal("GameRequestUpdateFrameUpdate"):Hide()
  getglobal("GameRequestUpdateFrame"):Hide()
end

function GameRequestUpdateView:UpdateHide()
  getglobal("GameRequestUpdateFrameUpdate"):Hide()
end

function GameRequestUpdateView:UpdateShow()
  getglobal("GameRequestUpdateFrameUpdate"):Show()
  getglobal("GameRequestUpdateFrame"):setUpdateTime(0.05)
end

function GameRequestUpdateView:UpdatePos(progress)
  getglobal("GameRequestUpdateFrameUpdateBottomText"):SetText(GetS(32103, progress))
  getglobal("GameRequestUpdateFrameUpdateBarMask"):SetSize(4.98 * progress, 14)
end

function GameRequestUpdateView:ResetBar()
  getglobal("GameRequestUpdateFrameUpdateBarMask"):SetSize(0, 0)
end

function GameRequestUpdateView:SetRequestSize(size)
  getglobal("GameRequestUpdateFrameRequestTitle"):SetText(GetS(32101, size), 55, 54, 47)
end

function GameRequestUpdateView:Show()
  self.root:Show()
  getglobal("GameRequestUpdateFrame"):Show()
  getglobal("GameRequestUpdateFrameMask"):SetBlendAlpha(0)
end

function GameRequestUpdateView:IsUpdateShow()
  local frame = getglobal("GameRequestUpdateFrameUpdate")
  return frame:IsShown()
end

function GameRequestUpdateView:FailedShow(text)
  getglobal("GameRequestUpdateFrameFailedTitle"):SetText(text, 55, 54, 51)
  getglobal("GameRequestUpdateFrameFailed"):Show()
end

function GameRequestUpdateView:FailedHide()
  getglobal("GameRequestUpdateFrameFailed"):Hide()
end

function GameRequestUpdateView:Init()
  self.root = getglobal("GameRequestUpdateFrame")
end
