local SceneEditorResourceMainFrameModel = Class("SceneEditorResourceMainFrameModel", ClassList.UIBaseModel)

function SceneEditorResourceMainFrameModel:Create(param)
  return ClassList.SceneEditorResourceMainFrameModel.new(param)
end

function SceneEditorResourceMainFrameModel:Init(param)
  self.super:Init(param)
  self.curLibrary = SceneEditorResourceDef.showlib.map
  self.data.curUseStorageSpace = 0
  self.data.isSearching = false
end

function SceneEditorResourceMainFrameModel:SetCurLib(lib)
  self.curLibrary = lib
end

function SceneEditorResourceMainFrameModel:GetCurLib()
  return self.curLibrary
end

function SceneEditorResourceMainFrameModel:SetIsSearching(bSearching)
  self.data.isSearching = bSearching
end

function SceneEditorResourceMainFrameModel:GetIsSearching()
  return self.data.isSearching
end
