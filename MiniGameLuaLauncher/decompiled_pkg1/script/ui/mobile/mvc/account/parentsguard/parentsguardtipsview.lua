local ParentsGuardTipsView = Class("ParentsGuardTipsView", ClassList.UIBaseView)

function ParentsGuardTipsView:Create(param)
  return ClassList.ParentsGuardTipsView.new(param)
end

function ParentsGuardTipsView:getName(subfix)
  local prefix = "ParentsGuardTips"
  return prefix .. subfix
end

function ParentsGuardTipsView:Init(param)
  self.tips = getglobal("ParentsGuardTips")
  self.tip1 = getglobal("ParentsGuardTipsTip1")
  self.tip1Des = getglobal("ParentsGuardTipsTip1Des")
  self.tip1CloseBtn = getglobal("ParentsGuardTipsTip1CloseBtn")
end

function ParentsGuardTipsView:AutoAdaptSize()
  local lineSize = self.tip1Des:GetTextLines()
  local maxWidth = 0
  for i = 0, lineSize - 1 do
    local curWidth = self.tip1Des:getLineRealWidth(i)
    if maxWidth < curWidth then
      maxWidth = curWidth
    end
  end
  self.tip1Des:SetSize(maxWidth, 24 * lineSize - 4)
  self.tip1Des:SetText(str, 255, 255, 255)
  self.tip1:SetSize(maxWidth + 250, 75)
end

function ParentsGuardTipsView:UpdateUI(msgText, isShowCloseBtn)
  self.tip1Des:SetText(msgText, 255, 255, 255)
  if isShowCloseBtn then
    self.tip1CloseBtn:Show()
  else
    self.tip1CloseBtn:Hide()
  end
  self:AutoAdaptSize()
end

function ParentsGuardTipsView:tick(msgText)
  self.tip1Des:SetText(msgText, 255, 255, 255)
end
