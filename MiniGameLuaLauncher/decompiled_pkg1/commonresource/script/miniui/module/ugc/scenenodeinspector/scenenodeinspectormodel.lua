local SceneNodeInspectorModel = ClassEx("SceneNodeInspectorModel")

function SceneNodeInspectorModel:Create(param)
  return ClassList.SceneNodeInspectorModel.new(param)
end

function SceneNodeInspectorModel:Init(param)
  print("SceneNodeInspectorModel:init")
  self.incomingParam = param.incomingParam or {}
end

function SceneNodeInspectorModel:UpdateData(param)
  self.objId = tonumber(param.objId)
end

function SceneNodeInspectorModel:GetObjId()
  return self.objId or 0
end
