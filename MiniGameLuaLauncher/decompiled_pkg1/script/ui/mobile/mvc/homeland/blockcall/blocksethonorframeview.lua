local BlockSetHonorFrameView = Class("BlockSetHonorFrameView", ClassList.UIBaseView)

function BlockSetHonorFrameView:Create(param)
  return ClassList.BlockSetHonorFrameView.new(param)
end

function BlockSetHonorFrameView:Init()
  self:GetChild("TitleName"):SetText(GetS(41242))
  self.AchieveSuccessFrame = getglobal("ExhibitionAchieveSuccessFrame")
end

function BlockSetHonorFrameView:OptionTickShow()
end

function BlockSetHonorFrameView:Close()
  if self.AchieveSuccessFrame:IsShown() then
    self.AchieveSuccessFrame:Hide()
  end
end
