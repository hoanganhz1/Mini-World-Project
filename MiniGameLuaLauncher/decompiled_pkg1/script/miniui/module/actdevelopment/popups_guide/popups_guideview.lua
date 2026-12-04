local popups_guideView = Class("popups_guideView", ClassList.UIBaseView)

function popups_guideView:Create(param)
  return ClassList.popups_guideView.new(param)
end

function popups_guideView:Init(param)
  if self.root then
    self.root:makeFullScreen()
    self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
    self.root:SetFrameLevel(5000)
  end
end
