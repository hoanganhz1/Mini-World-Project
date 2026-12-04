local PcAdvertisementView = Class("PcAdvertisementView", ClassList.UIBaseView)

function PcAdvertisementView:Create(param)
  return ClassList.PcAdvertisementView.new(param)
end

function PcAdvertisementView:Init()
  self.webFrame = self:GetChild("AdContentPanel")
end

function PcAdvertisementView:Refresh(from)
  if from == "activity" then
    if getglobal("LoginRewardBtn"):IsShown() then
      self.webFrame:SetUrl(ClientUrl:GetUrlString("HttpsMiniPCLogin", ""))
      self.webFrame:Show()
      self.webFrame:SetPoint("topleft", "LoginRewardBtn", "topright", 5, 5)
    end
  elseif from == "trigger" then
    self.webFrame:SetUrl(ClientUrl:GetUrlString("HttpsMiniPCLogin", ""))
    self.webFrame:Show()
    self.webFrame:SetPoint("center", "PcAdvertisement", "center", 0, 0)
  end
end
