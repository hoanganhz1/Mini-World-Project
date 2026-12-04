local SceneEditorToolModeView = Class("SceneEditorToolModeView", ClassList.UIBaseView)

function SceneEditorToolModeView:Create(param)
  return ClassList.SceneEditorToolModeView.new(param)
end

function SceneEditorToolModeView:Init(param)
end

function SceneEditorToolModeView:InitUI()
  self.root:makeFullScreen()
  self.root:SetFrameStrata(FS_BACKGROUND)
  self.root:SetFrameLevel(3)
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.widgets = {}
  self.key = {}
  self.controller = {}
  self.saveData = GetInst("UGCToolInterface"):GetBrushData()
end

function SceneEditorToolModeView:Reset()
  self:removeEventListener(self.widgets.buttonExit, self.key.buttonExit)
end

function SceneEditorToolModeView:GetRootNode()
  return self.root
end

function SceneEditorToolModeView:removeEventListener(obj, key)
  if key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(obj, key)
    key = nil
  end
end
