local BeInvitePanelView = Class("BeInvitePanelView", ClassList.UIBaseView)

function BeInvitePanelView:Create(param)
  return ClassList.BeInvitePanelView.new(param)
end

function BeInvitePanelView:Init(param)
  self.super:Init(param)
  self.title_label = self.root:getChild("m_tipTxt")
end

function BeInvitePanelView:InitView()
  self:resetPosition()
end

function BeInvitePanelView:InitMessage(content)
  if not content then
    return
  end
  local worldName = content.worldName or ""
  local inviterName = content.inviterName or ""
  self.title_label:setText(GetS(111719, inviterName, worldName))
end

function BeInvitePanelView:resetPosition()
  local scene = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
  local sceneWidth = scene:getWidth()
  local layerWidth = self.root:getWidth()
  self.root:setPosition((sceneWidth - layerWidth) * 0.5, 1)
end

function BeInvitePanelView:OnUpdate(deltaTime)
  local title = string.format("(%d)", deltaTime)
  self.widgets.m_refuse:setTitle(GetS(4994) .. title)
end
