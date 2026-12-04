local SceneDataArea = ClassEx("SceneDataArea", ClassList.SceneDataType)

function SceneDataArea:Init(param)
  self.__type__ = SceneTreeDefine.DataType.Area.type
  self.value = Mini.Area({
    {
      x = 0,
      y = 0,
      z = 0
    },
    {
      x = 1,
      y = 1,
      z = 1
    }
  })
end

function SceneDataArea:SerializeMembers(members)
  ClassList.SceneDataType.SerializeMembers(self, members)
end
