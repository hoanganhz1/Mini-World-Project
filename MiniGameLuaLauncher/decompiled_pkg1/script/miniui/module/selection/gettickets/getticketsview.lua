local getTicketsView = Class("getTicketsView", ClassList.UIBaseView)

function getTicketsView:Create(param)
  return ClassList.getTicketsView.new(param)
end

function getTicketsView:Init(param)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function getTicketsView:InitGuideView(bolShow)
  self:setGuideGetTicket(bolShow)
  self:setGuideClose(bolShow)
end

function getTicketsView:setGuideGetTicket(bolShow)
  self.widgets.imgMask:setVisible(bolShow)
  self.widgets.btnGuideGetTicket:setVisible(bolShow)
  self.widgets.imgGuideBg1:setVisible(bolShow)
  self.widgets.mcClick:setVisible(bolShow)
  self.widgets.txtGuideDesc1:setVisible(bolShow)
end

function getTicketsView:setGuideClose(bolShow)
  self.widgets.imgMask:setVisible(bolShow)
  self.widgets.btnGuideClose:setVisible(bolShow)
  self.widgets.imgGuideBg2:setVisible(bolShow)
  self.widgets.mcClick2:setVisible(bolShow)
  self.widgets.txtGuideDesc2:setVisible(bolShow)
end
