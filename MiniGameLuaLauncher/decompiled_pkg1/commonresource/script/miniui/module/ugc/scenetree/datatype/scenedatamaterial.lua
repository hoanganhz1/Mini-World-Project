local SceneDataMaterial = ClassEx("SceneDataMaterial", ClassList.SceneDataType)

function SceneDataMaterial:Init(param)
  self.__type__ = SceneTreeDefine.DataType.Material.type
  self.value = ""
end
