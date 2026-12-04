local SceneDataEnum = ClassEx("SceneDataEnum", ClassList.SceneDataType)

function SceneDataEnum:Init(param)
  self.__type__ = SceneTreeDefine.DataType.Enum.type
  self.value = ""
end

local function CopyMember(src, desc, serializetype)
  if serializetype ~= SceneTreeDefine.SerializeType.NormalSerialize then
    desc.enumDef = src.enumDef and UgcDeepCopy(src.enumDef) or desc.enumDef
    desc.optionDesc = src.optionDesc and UgcDeepCopy(src.optionDesc) or desc.optionDesc
    desc.style = src.style
  end
  desc.showTitle = src.showTitle
end

function SceneDataEnum:SerializeTo(desc, serializetype)
  CopyMember(self, desc, serializetype)
  ClassList.SceneDataType.SerializeTo(self, desc, serializetype)
end

function SceneDataEnum:UnSerialize(cfg)
  CopyMember(cfg, self, SceneTreeDefine.SerializeType.UnSerialize)
  ClassList.SceneDataType.UnSerialize(self, cfg)
end
