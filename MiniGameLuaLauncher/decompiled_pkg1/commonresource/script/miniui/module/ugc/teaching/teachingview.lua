local TeachingView = Class("TeachingView", ClassList.UIBaseView)

function TeachingView:Create(param)
  return ClassList.TeachingView.new(param)
end

function TeachingView:Init(param)
  self.super:Init(param)
  if self.root then
    self.root:makeFullScreen()
    self.root:SetFrameStrata(FrameLevelDef.TOOLTIP.Strata)
    self.widgets = {}
    self.widgets.teachingDlg = self.root:getChild("teachingDlg")
    self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  end
end

function TeachingView:ShowTeachingDlg()
  if self.widgets.teachingDlg then
    self.widgets.teachingDlg:setVisible(true)
  end
end

function TeachingView:HideTeachingDlg()
  if self.widgets.teachingDlg then
    self.widgets.teachingDlg:setVisible(false)
  end
end
