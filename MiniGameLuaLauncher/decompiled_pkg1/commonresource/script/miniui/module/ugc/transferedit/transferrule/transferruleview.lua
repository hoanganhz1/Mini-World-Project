local TransferRuleView = Class("TransferRuleView", ClassList.UIBaseView)

function TransferRuleView:Create(param)
  return ClassList.TransferRuleView.new(param)
end

function TransferRuleView:Init(param)
  self:GetHandleNodes()
  self.root:SetFrameStrata(FS_MEDIUM)
  self.root:SetFrameLevel(21)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.widgets.list:setVirtual()
  self:SetRuleBtn()
end

function TransferRuleView:SetNumItems(num)
  if 0 <= num then
    self.widgets.list:setNumItems(num)
  end
end

function TransferRuleView:SetRuleTitle(fromName, toName)
  self.widgets.lblFromName:setText(fromName)
  self.widgets.lblToName:setText(toName)
end

function TransferRuleView:SetRuleBtn()
  local lblTitle = self.widgets.btnDelete:getChild("title")
  lblTitle:setText(GetS(23027))
end
