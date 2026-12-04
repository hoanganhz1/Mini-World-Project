local ScenePrefabRefer = ClassEx("ScenePrefabRefer", ClassList.SceneObject)

function ScenePrefabRefer:Init(param)
  self.__type__ = SceneTreeDefine.DataType.PrefabRefer.type
  self.name = "PrefabRefer"
  self.PrefabUUID = param.PrefabUUID
  self.PrefabNodeIndex = param.PrefabNodeIndex
  self.PrefabRootIndex = param.PrefabRootIndex
end

local function CopyMember(src, desc, serializetype)
  desc.PrefabUUID = src.PrefabUUID and src.PrefabUUID or desc.PrefabUUID
  desc.PrefabNodeIndex = src.PrefabNodeIndex and src.PrefabNodeIndex or desc.PrefabNodeIndex
  desc.PrefabRootIndex = src.PrefabRootIndex and src.PrefabRootIndex or desc.PrefabRootIndex
end

function ScenePrefabRefer:SerializeTo(desc, serializetype)
  ClassList.SceneObject.SerializeTo(self, desc, serializetype)
  CopyMember(self, desc, serializetype)
end

function ScenePrefabRefer:UnSerialize(cfg)
  ClassList.SceneObject.UnSerialize(self, cfg)
  CopyMember(cfg, self, SceneTreeDefine.SerializeType.UnSerialize)
end

function ScenePrefabRefer:AllObject(objects)
end

function ScenePrefabRefer:SetPrefabUUID(prefabuuid)
  self.PrefabUUID = prefabuuid
end

function ScenePrefabRefer:GetPrefabUUID()
  return self.PrefabUUID
end

function ScenePrefabRefer:IsReferPrefabRoot()
  return true
end

function ScenePrefabRefer:SetPrefabNodeIndex(index)
  self.PrefabNodeIndex = index
end

function ScenePrefabRefer:IsPrefabValid()
  local prefab = GetInst("SceneProjectMgr"):FindProject(self.PrefabUUID)
  if prefab then
    return true
  end
  return false
end

function ScenePrefabRefer:HasPropertyChanged()
  return false
end
