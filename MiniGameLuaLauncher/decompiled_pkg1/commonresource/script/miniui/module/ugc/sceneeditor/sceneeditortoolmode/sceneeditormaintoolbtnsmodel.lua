local SceneEditorMainToolBtnsModel = Class("SceneEditorMainToolBtnsModel", ClassList.UIBaseModel)

function SceneEditorMainToolBtnsModel:Create(param)
  return ClassList.SceneEditorMainToolBtnsModel.new(param)
end

function SceneEditorMainToolBtnsModel:Init(param)
  self.super:Init(param)
  self.define.build = 0
  self.define.build = 1
  self.define.brush = 2
  self.define.area = 3
  self.define._isOpenStatus = false
  self.define._chooseMode = self.define.build
  self.define._lastMode = self.define.build
end

function SceneEditorMainToolBtnsModel:SetOpenStatus(Status)
  self.define._isOpenStatus = Status
end

function SceneEditorMainToolBtnsModel:GetOpenStatus()
  return self.define._isOpenStatus
end

function SceneEditorMainToolBtnsModel:SetToolMode(mode)
  self.define._chooseMode = mode
end

function SceneEditorMainToolBtnsModel:GetToolMode()
  return self.define._chooseMode
end

function SceneEditorMainToolBtnsModel:SetLastMode(mode)
  self.define._lastMode = mode
end

function SceneEditorMainToolBtnsModel:GetLastMode()
  return self.define._lastMode
end
