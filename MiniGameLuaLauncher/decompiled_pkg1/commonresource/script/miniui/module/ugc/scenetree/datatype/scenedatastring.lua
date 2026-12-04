local SceneDataString = ClassEx("SceneDataString", ClassList.SceneDataType)

function SceneDataString:Init(param)
  self.__type__ = SceneTreeDefine.DataType.String.type
  self.value = ""
end

local function CopyMember(src, desc, serializetype)
  if serializetype ~= SceneTreeDefine.SerializeType.NormalSerialize then
    desc.maxLength = src.maxLength
    desc.multiLine = src.multiLine
    desc.value = Utf8StringSub(desc.value, desc.maxLength)
  end
end

function SceneDataString:SerializeTo(desc, serializetype)
  CopyMember(self, desc, serializetype)
  ClassList.SceneDataType.SerializeTo(self, desc, serializetype)
end

function SceneDataString:UnSerialize(cfg)
  CopyMember(cfg, self, SceneTreeDefine.SerializeType.UnSerialize)
  ClassList.SceneDataType.UnSerialize(self, cfg)
end
