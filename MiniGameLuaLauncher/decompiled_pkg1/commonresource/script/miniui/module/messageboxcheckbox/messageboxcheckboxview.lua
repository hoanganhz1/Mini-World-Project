local MessageBoxCheckBoxView = Class("MessageBoxCheckBoxView", ClassList.UIBaseView)

function MessageBoxCheckBoxView:Create(param)
  return ClassList.MessageBoxCheckBoxView.new(param)
end

function MessageBoxCheckBoxView:Init(param)
  self.super:Init(param)
  if isAbroadEvn() then
    self.root:makeFullScreen()
    self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  end
end

function MessageBoxCheckBoxView:InitView()
  self.widgets.ctrl_checkBox:setSelectedIndex(0)
end
