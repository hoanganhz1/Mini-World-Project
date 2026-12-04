local SceneDataModel = ClassEx("SceneDataModel", ClassList.SceneDataType)

function SceneDataModel:Init(param)
  self.__type__ = SceneTreeDefine.DataType.Model.type
  self.value = ""
end

function SceneDataModel:GetSubmeshNum()
  local comp = self:GetInstanceComponent()
  if comp and comp.GetSubmeshNum then
    return comp:GetSubmeshNum()
  end
  return -1
end
