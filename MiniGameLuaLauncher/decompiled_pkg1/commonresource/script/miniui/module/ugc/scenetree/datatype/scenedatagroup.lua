local SceneDataGroup = ClassEx("SceneDataGroup", ClassList.SceneDataType)

function SceneDataGroup:Init(param)
  self.__type__ = SceneTreeDefine.DataType.Group.type
  self.value = ""
end

local function CopyMember(src, desc, serializetype)
  if serializetype ~= SceneTreeDefine.SerializeType.NormalSerialize then
    desc.style = src.style
    desc.output = src.output
    desc.itemStyle = src.itemStyle
    desc.canEdit = src.canEdit
  end
end

function SceneDataGroup:SerializeTo(desc, serializetype)
  CopyMember(self, desc, serializetype)
  ClassList.SceneDataType.SerializeTo(self, desc, serializetype)
end

function SceneDataGroup:UnSerialize(cfg)
  CopyMember(cfg, self, SceneTreeDefine.SerializeType.UnSerialize)
  ClassList.SceneDataType.UnSerialize(self, cfg)
end
