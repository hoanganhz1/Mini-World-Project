local FullyCustomModelLoadingView = Class("FullyCustomModelLoadingView", ClassList.UIBaseView)

function FullyCustomModelLoadingView:Create(param)
  return ClassList.FullyCustomModelLoadingView.new(param)
end

function FullyCustomModelLoadingView:Init()
  self.frame = getglobal("FullyCustomModelLoading")
  self.bar = getglobal("FullyCustomModelLoadingBar")
  self.pro = getglobal("FullyCustomModelLoadingBarPro")
  self.val = getglobal("FullyCustomModelLoadingBarVal")
  self.name = getglobal("FullyCustomModelLoadingTitleName")
  self.desc = getglobal("FullyCustomModelLoadingDesc")
end

function FullyCustomModelLoadingView:OpenLoadingFrame(type)
  if type == 1 then
    self.name:SetText(GetS(12602))
    self.desc:SetText(GetS(12603))
  elseif type == 2 then
    self.name:SetText(GetS(12607))
    self.desc:SetText(GetS(12608))
  end
  if not self.frame:IsShown() then
    self.frame:Show()
  end
end

function FullyCustomModelLoadingView:CloseLoadingFrame()
  if self.frame:IsShown() then
    self.frame:Hide()
  end
end

function FullyCustomModelLoadingView:SetBarValue(value)
  self.bar:SetValue(value)
end

function FullyCustomModelLoadingView:UpdateBar(width, value)
  self.pro:ChangeTexUVWidth(width)
  self.pro:SetWidth(width)
  self.val:SetText(value .. "%")
end
