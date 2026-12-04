local SimpleCreateTeamBoxView = Class("SimpleCreateTeamBoxView", ClassList.UIBaseView)

function SimpleCreateTeamBoxView:Create(param)
  return ClassList.SimpleCreateTeamBoxView.new(param)
end

function SimpleCreateTeamBoxView:Init(param)
  self.super:Init(param)
  if self.root then
    self.root:makeFullScreen()
    self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  end
  self.comboBoxItemTxt = {}
  for index, value in ipairs(GetInst("MapKindMgr"):GetMapKinds(2, 1)) do
    table.insert(self.comboBoxItemTxt, GetS(value.nameId))
  end
end

function SimpleCreateTeamBoxView:InitView()
  self.widgets.comboGameType:setItems(self.comboBoxItemTxt)
  self.widgets.comboGameType:refresh()
  self.widgets.comboGameType:setSelectedIndex(0)
end

function SimpleCreateTeamBoxView:GetGameTypeStr()
  local str = self.comboBoxItemTxt[self.widgets.comboGameType:getSelectedIndex() + 1] or self.comboBoxItemTxt[1]
  return str or ""
end
