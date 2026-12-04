local SceneDataCheckList = ClassEx("SceneDataCheckList", ClassList.SceneDataType)

function SceneDataCheckList:Init(param)
  self.__type__ = SceneTreeDefine.DataType.CheckList.type
  self.value = ""
end

local function CopyMember(src, desc, serializetype)
  desc.showTitle = src.showTitle
  if serializetype ~= SceneTreeDefine.SerializeType.NormalSerialize then
    desc.checkListDef = src.checkListDef and UgcDeepCopy(src.checkListDef) or desc.checkListDef
  end
end

function SceneDataCheckList:SerializeTo(desc, serializetype)
  CopyMember(self, desc, serializetype)
  ClassList.SceneDataType.SerializeTo(self, desc, serializetype)
end

function SceneDataCheckList:UnSerialize(cfg)
  CopyMember(cfg, self, SceneTreeDefine.SerializeType.UnSerialize)
  ClassList.SceneDataType.UnSerialize(self, cfg)
end
