local ResourceCenterImportModelView = Class("ResourceCenterImportModelView", ClassList.UIBaseView)

function ResourceCenterImportModelView:Create(param)
  return ClassList.ResourceCenterImportModelView.new(param)
end

function ResourceCenterImportModelView:Init(param)
end

function ResourceCenterImportModelView:InitView()
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.TabBtns = {
    self.widgets.resourceCenterImportModelTypeBtn1,
    self.widgets.resourceCenterImportModelTypeBtn2,
    self.widgets.resourceCenterImportModelTypeBtn3
  }
  self.widgets.modelTypeSelectTxt = self.widgets.resourceCenterImportModelEditField:getChild("ResourceCenterImportModelEditFieldSelectionTxt")
end

function ResourceCenterImportModelView:GetFUIModelSprite()
  return self.widgets.resourceCenterImportModelView:getOrInitModelView()
end

function ResourceCenterImportModelView:HideModelType(isUgcModel)
  for index, value in ipairs(self.TabBtns) do
    value:setVisible(not isUgcModel)
  end
  self.widgets.modelTypeSelectTxt:setVisible(not isUgcModel)
end

function ResourceCenterImportModelView:SetUGCFrameLevel()
  self.root:SetFrameStrata(FrameLevelDef.HIGH.Strata)
  self.root:SetFrameLevel(FrameLevelDef.HIGH.ugcConfirmTip)
end
