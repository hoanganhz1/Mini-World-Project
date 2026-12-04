local SceneObject = ClassEx("SceneObject", ClassList.SceneDataBase)

function SceneObject:Init(param)
  self.__id__ = 0
  self.uuid = param.uuid
  self.name = "SceneObject"
  self.active = true
end

local function CopyMember(src, desc, serializetype)
  desc.name = src.name and src.name or desc.name
  desc.active = src.active
end

function SceneObject:SerializeTo(desc, serializetype)
  ClassList.SceneDataBase.SerializeTo(self, desc, serializetype)
  CopyMember(self, desc, serializetype)
end

function SceneObject:UnSerialize(cfg)
  ClassList.SceneDataBase.UnSerialize(self, cfg)
  CopyMember(cfg, self, SceneTreeDefine.SerializeType.UnSerialize)
  if not self.uuid then
    self.uuid = GetInst("SceneTreeUUIDMgr"):GenUUIDBase()
  end
end

function SceneObject:OnUnSerialized()
end

function SceneObject:IsObjectIn(list)
  if not list then
    return false
  end
  for i = 1, #list do
    if list[i] == self then
      return true
    end
  end
  return false
end

function SceneObject:SetUUID(uuid)
  self.uuid = uuid
end

function SceneObject:GetUUID()
  return self.uuid
end

function SceneObject:SetId(id)
  self.__id__ = id
end

function SceneObject:GetId()
  return self.__id__
end

function SceneObject:GetName()
  return self.name
end

function SceneObject:SetName(name)
  self.name = name
  self:ReportDirty()
end

function SceneObject:IsObject()
  return true
end

function SceneObject:ReportDirty()
end
