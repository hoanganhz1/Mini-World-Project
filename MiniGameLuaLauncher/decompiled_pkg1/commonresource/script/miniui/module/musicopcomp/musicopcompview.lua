local MusicOpCompView = Class("MusicOpCompView", ClassList.UIBaseView)

function MusicOpCompView:Create(param)
  return ClassList.MusicOpCompView.new(param)
end

function MusicOpCompView:Init(param)
  self.super:Init(param)
  self.root:SetFrameStrata(FS_BACKGROUND)
  self.root:SetFrameLevel(2)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Width_RelationType)
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Height_RelationType)
end

function MusicOpCompView:InitView()
  self.widgets.musicPlayModeBtn:setVisible(false)
  self.widgets.musicPreinstallBtn:setVisible(false)
end

return MusicOpCompView
