local GuideChooseView = Class("GuideChooseView", ClassList.UIBaseView)

function GuideChooseView:Create(param)
  return ClassList.GuideChooseView.new(param)
end

function GuideChooseView:Init(param)
  self.super:Init(param)
  self.root:makeFullScreen()
  self.root:SetFrameStrata(FS_HIGH)
  self.root:SetFrameLevel(32760)
  self.btnOld = self.root:getChild("btn_old")
  self.btnNew = self.root:getChild("btn_new")
end
