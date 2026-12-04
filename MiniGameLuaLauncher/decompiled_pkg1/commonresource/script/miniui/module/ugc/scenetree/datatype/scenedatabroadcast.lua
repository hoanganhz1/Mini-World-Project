local SceneDataBroadcast = ClassEx("SceneDataBroadcast", ClassList.SceneDataType)

function SceneDataBroadcast:Init(param)
  self.__type__ = SceneTreeDefine.DataType.Broadcast.type
  self.value = Mini.CustomMsg("broadcast")
end
