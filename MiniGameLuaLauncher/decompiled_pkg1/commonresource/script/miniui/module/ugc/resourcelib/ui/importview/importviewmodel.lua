local importViewModel = Class("importViewModel", ClassList.UIBaseModel)

function importViewModel:Create(param)
  return ClassList.importViewModel.new(param)
end

function importViewModel:Init(param)
  self.super:Init(param)
end

function importViewModel:SetIncomingParam(param)
  param = param or {}
  self.data.folderIndex = param.folderIndex
  self.data.firstClassType = param.firstClassType or SceneEditorResourceDef.firstClassType.pic
  self.data.fromPicSelector = param.fromPicSelector
  self.data.fromVisualCodePicSelector = param.fromVisualCodePicSelector
end
