local SkinIllusionHelpTipsView = Class("SkinIllusionHelpTipsView", ClassList.UIBaseView)

function SkinIllusionHelpTipsView:Create(param)
  return ClassList.SkinIllusionHelpTipsView.new(param)
end

function SkinIllusionHelpTipsView:Init(param)
  self.super:Init(param)
end

function SkinIllusionHelpTipsView:InitView()
  self.root:SetFrameStrata(FS_HIGH)
end
