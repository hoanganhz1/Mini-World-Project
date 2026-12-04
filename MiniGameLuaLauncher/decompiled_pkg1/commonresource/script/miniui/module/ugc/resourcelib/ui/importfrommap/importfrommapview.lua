local importFromMapView = Class("importFromMapView", ClassList.UIBaseView)

function importFromMapView:Create(param)
  return ClassList.importFromMapView.new(param)
end

function importFromMapView:Init(param)
  self.super:Init(param)
end

function importFromMapView:InitView()
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.root:SetFrameStrata(FrameLevelDef.HIGH.Strata)
  self.root:SetFrameLevel(FrameLevelDef.HIGH.ugcConfirmTip + 1)
end
