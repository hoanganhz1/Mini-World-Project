local NewTriggerStoreView = Class("NewTriggerStoreView", ClassList.UIBaseView)

function NewTriggerStoreView:Create(param)
  return ClassList.NewTriggerStoreView.new(param)
end

function NewTriggerStoreView:Init(param)
  self.super:Init(param)
  if self.root then
    self.root:makeFullScreen()
    self.root:SetFrameStrata(FS_MEDIUM)
    self.root:SetFrameLevel(7000)
    self.widgets = {}
    self.widgets.content = self.root:getChild("content")
    self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  end
end
