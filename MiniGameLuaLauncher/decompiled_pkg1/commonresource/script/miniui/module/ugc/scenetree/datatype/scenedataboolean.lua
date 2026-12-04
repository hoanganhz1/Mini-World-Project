local SceneDataBoolean = ClassEx("SceneDataBoolean", ClassList.SceneDataType)

function SceneDataBoolean:Init(param)
  self.__type__ = SceneTreeDefine.DataType.Boolean.type
  self.value = true
end

function SceneDataBoolean:SerializeMembers(members)
  ClassList.SceneDataType.SerializeMembers(self, members)
  members.style = {tofile = false, compopentmerge = true}
  members.switchCloseShowChildren = {tofile = false, compopentmerge = true}
end

local function CopyMember(src, desc, serializetype)
  if serializetype ~= SceneTreeDefine.SerializeType.NormalSerialize then
    desc.style = src.style
    desc.switchCloseShowChildren = src.switchCloseShowChildren
  end
end

function SceneDataBoolean:SerializeTo(desc, serializetype)
  CopyMember(self, desc, serializetype)
  ClassList.SceneDataType.SerializeTo(self, desc, serializetype)
end

function SceneDataBoolean:UnSerialize(cfg)
  CopyMember(cfg, self, SceneTreeDefine.SerializeType.UnSerialize)
  ClassList.SceneDataType.UnSerialize(self, cfg)
end
