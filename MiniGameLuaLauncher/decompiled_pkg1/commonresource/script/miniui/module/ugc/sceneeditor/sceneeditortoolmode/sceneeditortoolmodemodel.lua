local SceneEditorToolModeModel = Class("SceneEditorToolModeModel", ClassList.UIBaseModel)

function SceneEditorToolModeModel:Create(param)
  return ClassList.SceneEditorToolModeModel.new(param)
end

function SceneEditorToolModeModel:Init(param)
  self.data.editCallbackList = {}
  self.data.paramCallbackList = {}
end

function SceneEditorToolModeModel:RegisterEditCallback(_obj, _callback)
  for index, value in ipairs(self.data.editCallbackList) do
    if _callback == value.callback and _obj == value.obj then
      return
    end
  end
  table.insert(self.data.editCallbackList, {obj = _obj, callback = _callback})
end

function SceneEditorToolModeModel:GetEditCallbackList()
  return self.data.editCallbackList
end

function SceneEditorToolModeModel:RegisterParamCallback(_obj, _callback)
  for index, value in ipairs(self.data.paramCallbackList) do
    if _callback == value.callback and _obj == value.obj then
      return
    end
  end
  table.insert(self.data.paramCallbackList, {obj = _obj, callback = _callback})
end

function SceneEditorToolModeModel:GetParamCallbackList()
  return self.data.paramCallbackList
end
