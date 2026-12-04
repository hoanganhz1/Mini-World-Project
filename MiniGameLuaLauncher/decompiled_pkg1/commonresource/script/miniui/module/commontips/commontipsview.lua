local CommonTipsView = Class("CommonTipsView", ClassList.UIBaseView)

function CommonTipsView:Create(param)
  return ClassList.CommonTipsView.new(param)
end

function CommonTipsView:Init(param)
  self.super:Init(param)
  self.root:SetFrameStrata(FS_HIGH)
  self.root:SetFrameLevel(1000)
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function CommonTipsView:InitView(titleText, btnText)
  self.widgets.title:setText(titleText)
  self.widgets.btn:getChild("m2_title"):setText(btnText)
end
