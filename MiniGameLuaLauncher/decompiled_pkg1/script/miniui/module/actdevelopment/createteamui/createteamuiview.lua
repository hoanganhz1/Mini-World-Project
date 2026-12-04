local CreateTeamUiView = Class("CreateTeamUiView", ClassList.UIBaseView)

function CreateTeamUiView:Create(param)
  return ClassList.CreateTeamUiView.new(param)
end

function CreateTeamUiView:Init(param)
  self.super:Init(param)
  self.root = param.root
  if self.root then
    self.root:SetFrameStrata(FS_MEDIUM)
    self.root:SetFrameLevel(2210)
    self.root:makeFullScreen()
    self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  end
end

function CreateTeamUiView:InitView()
  if self.widgets.cUi_tabctr then
    self.widgets.cUi_tabctr:setSelectedIndex(4)
  end
  if self.widgets.cUi_publicBtn then
    self.widgets.cUi_publicBtn:setSelected(true)
  end
  local teamName = DefMgr:filterString(AccountManager:getNickName()) .. GetS(26114)
  self.widgets.cUi_teamName:setText(teamName)
end

function CreateTeamUiView:UpdateView(teamName, playerIdx, isPublic)
  self.widgets.cUi_teamName:setText(DefMgr:filterString(teamName or ""))
  self.widgets.cUi_tabctr:setSelectedIndex(playerIdx)
  self.widgets.cUi_publicBtn:setSelected(isPublic)
end

function CreateTeamUiView:SetFrameType(frameType)
  local control = self.root:getController("frameType")
  if not control then
    return
  end
  if frameType == self.define.fromFrame.teamplay_setting then
    control:setSelectedIndex(1)
  else
    control:setSelectedIndex(0)
  end
end
