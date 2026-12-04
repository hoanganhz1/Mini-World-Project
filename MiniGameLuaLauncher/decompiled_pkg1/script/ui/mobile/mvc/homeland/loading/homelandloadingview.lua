local HomeLandLoadingView = Class("HomeLandLoadingView", ClassList.UIBaseView)

function HomeLandLoadingView:Create(param)
  return ClassList.HomeLandLoadingView.new(param)
end

function HomeLandLoadingView:Init()
  self.Bkg = self:GetChild("Bkg", self.root)
  self.Tips = self:GetChild("Tips", self.root)
  self.ProgressBarBkg = self:GetChild("ProgressBarBkg", self.root)
  self.WarningTips = self:GetChild("WarningTips", self.root)
  self.ProgressBar = self:GetChild("ProgressBar", self.root)
  self.CursorTex = self:GetChild("CursorTex", self.ProgressBar)
  self.root:setUpdateTime(0.05)
end

function HomeLandLoadingView:Refresh()
  SetLoadingImg(self.Bkg)
end

function HomeLandLoadingView:Update()
end

function HomeLandLoadingView:ShowProgress(bShow)
  if bShow then
    self.ProgressBarBkg:Show()
    self.ProgressBar:Show()
    self.CursorTex:Show()
  else
    self.ProgressBarBkg:Hide()
    self.ProgressBarBkg:Hide()
    self.CursorTex:Hide()
  end
end

function HomeLandLoadingView:SetProgressValue(value)
  self.ProgressBar:SetValue(value)
  self.CursorTex:SetPoint("left", self.ProgressBar:GetName(), "left", 1280 * value - 2, 0)
end

function HomeLandLoadingView:SetTips(strTip)
  self.Tips:SetText(strTip)
end
