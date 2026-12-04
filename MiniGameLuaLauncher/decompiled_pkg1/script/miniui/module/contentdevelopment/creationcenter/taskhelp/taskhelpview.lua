local TaskHelpView = Class("TaskHelpView", ClassList.UIBaseView)

function TaskHelpView:Create(param)
  return ClassList.TaskHelpView.new(param)
end

function TaskHelpView:Init(param)
  self.super:Init(param)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function TaskHelpView:InitView(info, modeType)
  if not info.isCreator then
    self.widgets.modController:setSelectedIndex(0)
    local str = GenerateUBBStr(GetS(6660244))
    self.root:getChild("text1"):setText(str)
  else
    self.widgets.modController:setSelectedIndex(1)
  end
end
