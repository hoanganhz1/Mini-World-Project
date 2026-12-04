local developerView = Class("developerView", ClassList.UIBaseView)

function developerView:Create(param)
  return ClassList.developerView.new(param)
end

function developerView:Init(param)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function developerView:InitGuideView(bolShow)
  self:setGuideGetTicket(bolShow)
  self:setGuideVote(bolShow)
end

function developerView:setGuideGetTicket(bolShow)
  self.widgets.imgMask:setVisible(bolShow)
  self.widgets.btnGuideGetTicket:setVisible(bolShow)
  self.widgets.imgGuideBg:setVisible(bolShow)
  self.widgets.mcClick:setVisible(bolShow)
  self.widgets.txtGuideDesc:setVisible(bolShow)
end

function developerView:setGuideVote(bolShow)
  self.widgets.imgMask:setVisible(bolShow)
  self.widgets.btnGuideVote:setVisible(bolShow)
  self.widgets.imgGuideBg2:setVisible(bolShow)
  self.widgets.mcVote:setVisible(bolShow)
  self.widgets.txtGuideVoteDesc:setVisible(bolShow)
end
