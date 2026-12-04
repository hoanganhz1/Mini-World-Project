local SceneDataColor = ClassEx("SceneDataColor", ClassList.SceneDataType)

function SceneDataColor:Init(param)
  self.__type__ = SceneTreeDefine.DataType.Color.type
  self.value = Mini.Color():ToTable()
end

function SceneDataColor:ToSPType()
  return Mini.Color(self.value.r, self.value.g, self.value.b, self.value.a)
end
