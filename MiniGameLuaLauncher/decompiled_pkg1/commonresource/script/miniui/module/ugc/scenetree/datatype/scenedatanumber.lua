local SceneDataNumber = ClassEx("SceneDataNumber", ClassList.SceneDataType)

function SceneDataNumber:Init(param)
  self.__type__ = SceneTreeDefine.DataType.Number.type
  self.value = 0
end

local function CopyMember(src, desc, serializetype)
  if serializetype ~= SceneTreeDefine.SerializeType.NormalSerialize then
    desc.minValue = src.minValue
    desc.maxValue = src.maxValue
    desc.style = src.style
    desc.format = src.format
    desc.stride = src.stride
  end
end

function SceneDataNumber:SerializeTo(desc, serializetype)
  CopyMember(self, desc, serializetype)
  ClassList.SceneDataType.SerializeTo(self, desc, serializetype)
end

function SceneDataNumber:UnSerialize(cfg)
  CopyMember(cfg, self, SceneTreeDefine.SerializeType.UnSerialize)
  ClassList.SceneDataType.UnSerialize(self, cfg)
end
