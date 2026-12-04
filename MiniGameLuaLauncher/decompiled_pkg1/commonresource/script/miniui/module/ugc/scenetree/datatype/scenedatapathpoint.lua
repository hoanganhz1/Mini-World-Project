local SceneDataPathPoint = ClassEx("SceneDataPathPoint", ClassList.SceneDataType)

function SceneDataPathPoint:Init(param)
  self.__type__ = SceneTreeDefine.DataType.PathPoint.type
  self.cfg = nil
  self.ownercomp = nil
  self.value = nil
  self.name = "PathPoint"
  local item = Mini.PathPoint()
  self.value = item:ToTable()
end

local function CopyMember(src, desc, serializetype)
  if serializetype ~= SceneTreeDefine.SerializeType.NormalSerialize then
  end
  desc.time = src.time
  desc.pos = UgcDeepCopy(src.pos)
  desc.displayName = src.displayName or ""
end

function SceneDataPathPoint:SerializeTo(desc, serializetype)
  CopyMember(self, desc, serializetype)
  ClassList.SceneDataType.SerializeTo(self, desc, serializetype)
end

function SceneDataPathPoint:UnSerialize(cfg)
  CopyMember(cfg, self, SceneTreeDefine.SerializeType.UnSerialize)
  ClassList.SceneDataType.UnSerialize(self, cfg)
end

function SceneDataPathPoint:ToSPType()
  local param = {}
  local members = {}
  CopyMember(self.value, param, SceneTreeDefine.SerializeType.NodeCopy)
  return Mini.PathPoint(param)
end
