local TriggerAdInMapView = Class("TriggerAdInMapView", ClassList.UIBaseView)

function TriggerAdInMapView:Create(param)
  return ClassList.TriggerAdInMapView.new(param)
end

function TriggerAdInMapView:Init(param)
  self.super:Init(param)
  if self.root then
    self.root:makeFullScreen()
    self.root:SetFrameStrata(FS_HIGH)
    self.root:SetFrameLevel(1001)
    self.widgets = {}
    self.widgets.dlg = self.root:getChild("dlg")
    self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  end
end
