local SceneDataType = ClassEx("SceneDataType", ClassList.SceneDataBase)

function SceneDataType:Init(param)
  self.__type__ = SceneTreeDefine.DataType.Number.type
  self.cfg = nil
  self.ownercomp = nil
  self.value = nil
  self.name = "empty"
end

local function CopyMember(src, desc, serializetype)
  desc.name = src.name and src.name or desc.name
  if src.value ~= nil then
    desc.value = UgcDeepCopy(src.value)
  end
  if serializetype ~= SceneTreeDefine.SerializeType.NormalSerialize then
    desc.displayName = src.displayName and src.displayName or desc.displayName
    desc.sort = src.sort and src.sort or desc.sort
    desc.children = src.children and UgcDeepCopy(src.children) or desc.children
    desc.tips = src.tips and src.tips or desc.tips
    desc.hide = src.hide ~= nil and src.hide or desc.hide
  end
end

function SceneDataType:SerializeTo(desc, serializetype)
  CopyMember(self, desc, serializetype)
  ClassList.SceneDataBase.SerializeTo(self, desc, serializetype)
end

function SceneDataType:UnSerialize(cfg)
  CopyMember(cfg, self, SceneTreeDefine.SerializeType.UnSerialize)
  ClassList.SceneDataBase.UnSerialize(self, cfg)
end

function SceneDataType:InitData(name, cfg)
  self.name = name
  self.value = UgcDeepCopy(cfg.default)
  self:UnSerialize(cfg)
end

function SceneDataType:MergeCfg(cfg)
  self:InitData(self.name, cfg)
end

function SceneDataType:ToCfg(cfg)
  cfg.value = UgcDeepCopy(self.value)
end

function SceneDataType:InitOwnerComponent(component)
  self.ownercomp = component
end

function SceneDataType:GetOwnerComponent()
  return self.ownercomp
end

function SceneDataType:GetOwnerComponentNode()
  if not self.ownercomp then
    return nil
  end
  return self.ownercomp:GetNode()
end

function SceneDataType:GetInstanceComponent()
  local node = self:GetOwnerComponentNode()
  if not node then
    return nil
  end
  local instance = node:GetInstanceObj()
  if not instance then
    return nil
  end
  local compname = self.ownercomp:GetName()
  local comp = instance:GetComponent(compname)
  return comp
end

function SceneDataType:IsArrayItem()
  if self.name and (self.name == SceneTreeDefine.ArrayItemName or self.name == SceneTreeDefine.ArrayPathPoint) then
    return true
  end
  return false
end

function SceneDataType:SetValue(value)
  self.value = value
  self:OnValueChanged()
end

function SceneDataType:SetMemberValue(key, value)
  if not key then
    return
  end
  self.value[key] = value
  if not self:IsArrayItem() then
    local comp = self:GetInstanceComponent()
    if comp then
      comp[self.name][key] = value
    end
  end
  self:ReportDirty()
end

function SceneDataType:OnValueChanged()
  if self:IsArrayItem() then
    return
  end
  local comp = self:GetInstanceComponent()
  if comp then
    comp[self.name] = self:ToSPType()
  end
  self:ReportDirty()
end

function SceneDataType:ReportDirty()
  if self.ownercomp then
    self.ownercomp:ReportDirty()
  end
end

function SceneDataType:GetValue()
  return self.value
end

function SceneDataType:SetName(name)
  self.name = name
end

function SceneDataType:GetName()
  return self.name
end

function SceneDataType:ToSPType()
  return self.value
end
