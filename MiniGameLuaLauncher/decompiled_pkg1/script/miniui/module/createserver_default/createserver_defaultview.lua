local CreateServer_DefaultView = Class("CreateServer_DefaultView", ClassList.UIBaseView)

function CreateServer_DefaultView:Create(param)
  return ClassList.CreateServer_DefaultView.new(param)
end

function CreateServer_DefaultView:Init(param)
  self.super:Init(param)
end

function CreateServer_DefaultView:InitView()
  self.widgets.tip = self.root:getChild("tips2")
  self:SetTips()
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function CreateServer_DefaultView:SetTips()
  if GetInst("CreateServerManager"):CheckConditions() then
    self.widgets.tip:setText(GetS(55316))
  else
    self.widgets.tip:setText(GetS(55444))
  end
end
