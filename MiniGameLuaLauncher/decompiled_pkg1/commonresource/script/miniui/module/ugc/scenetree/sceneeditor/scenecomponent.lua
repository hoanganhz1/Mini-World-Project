local SceneComponent = ClassEx("SceneComponent", ClassList.SceneObject)

function SceneComponent:Init(param)
  self.__type__ = SceneTreeDefine.DataType.Component.type
  self.name = "NewComponent"
  self.node = nil
  self.properties = {}
  self.displayName = ""
end

local function CopyMember(src, desc, serializetype)
  if serializetype ~= SceneTreeDefine.SerializeType.NormalSerialize then
    desc.displayName = src.displayName and src.displayName or desc.displayName
  end
end

function SceneComponent:SerializeTo(desc, serializetype)
  ClassList.SceneObject.SerializeTo(self, desc, serializetype)
  CopyMember(self, desc, serializetype)
  if self.properties then
    desc.properties = {}
    for i = 1, #self.properties do
      local pro = self.properties[i]
      local temp = {}
      if GetInst("SceneTreeInterface"):IsSceneDataBaseType(pro) then
        temp[pro.name] = pro.value
      else
        self.properties[i]:SerializeTo(temp, serializetype)
      end
      table.insert(desc.properties, temp)
    end
  end
end

function SceneComponent:UnSerialize(cfg)
  ClassList.SceneObject.UnSerialize(self, cfg)
  CopyMember(cfg, self, SceneTreeDefine.SerializeType.UnSerialize)
  if cfg.properties then
    self.properties = {}
    for i = 1, #cfg.properties do
      local procfg = cfg.properties[i]
      local pro
      if procfg.__type__ then
        pro = GetInst("SceneProjectMgr"):NewObjectByType(procfg.__type__)
        pro:InitOwnerComponent(self)
        pro:UnSerialize(cfg.properties[i])
      else
        for name, value in pairs(procfg) do
          pro = self:BaseDataToProperty(name, value)
          if pro then
            pro:InitOwnerComponent(self)
          end
          break
        end
      end
      if pro then
        table.insert(self.properties, pro)
      end
    end
  end
end

function SceneComponent:OnUnSerialized()
  for i = 1, #self.properties do
    local item = self.properties[i]
    if not item.GetType then
      for name, value in pairs(item) do
        if "table" ~= type(value) then
          local property = self:BaseDataToProperty(name, value)
          if property then
            self.properties[i] = property
          end
        end
        break
      end
    end
  end
  for name, property in pairs(self.properties) do
    property:InitOwnerComponent(self)
  end
end

function SceneComponent:BaseDataToProperty(name, value)
  local t
  if "number" == type(value) then
    t = SceneTreeDefine.DataType.Number.type
  elseif "string" == type(value) then
    t = SceneTreeDefine.DataType.String.type
  elseif "boolean" == type(value) then
    t = SceneTreeDefine.DataType.Boolean.type
  end
  if t then
    local property = GetInst("SceneProjectMgr"):NewDataType(t)
    if property then
      property:SetName(name)
      property:SetValue(value)
      return property
    end
  end
  return nil
end

function SceneComponent:AllObject(objects)
  table.insert(objects, self)
end

function SceneComponent:OnAddedToNode(node)
  self.node = node
end

function SceneComponent:OnDeleted()
  self.node = nil
end

function SceneComponent:GetNode()
  return self.node
end

function SceneComponent:InitParam(compname, param)
  self.name = compname
  if not param.propertys then
    self.properties = {}
  end
  if param and param.displayName then
    self.displayName = param.displayName
  end
  for k, info in pairs(param.propertys) do
    local datatype = SceneTreeDefine:SPTypeToDataType(info.type)
    local property = GetInst("SceneProjectMgr"):NewDataType(datatype)
    if property then
      property:InitOwnerComponent(self)
      property:InitData(k, info)
      table.insert(self.properties, property)
    end
  end
end

function SceneComponent:ReportDirty()
  if self.node then
    return self.node:ReportDirty()
  end
end

function SceneComponent:MergeParam(param)
  if not param or not param.propertys then
    return
  end
  if param and param.displayName then
    self.displayName = param.displayName
  end
  for name, info in pairs(param.propertys) do
    local property, index = self:GetProperty(name)
    local datatype = SceneTreeDefine:SPTypeToDataType(info.type)
    if property and index then
      if datatype == property:GetType() then
        local oldvalue = property:GetValue()
        property:MergeCfg(info)
        property.value = oldvalue
      else
        local pro = self:NewProperty(datatype, name, info)
        self.properties[index] = pro
      end
    else
      local pro = self:NewProperty(datatype, name, info)
      table.insert(self.properties, pro)
    end
  end
  for i = #self.properties, 1, -1 do
    if not param.propertys[self.properties[i]:GetName()] then
      table.remove(self.properties, i)
    end
  end
end

function SceneComponent:NewProperty(datatype, name, info)
  local property = GetInst("SceneProjectMgr"):NewDataType(datatype)
  if not property then
    return nil
  end
  property:InitOwnerComponent(self)
  property:InitData(name, info)
  return property
end

function SceneComponent:PropertiesToScriptParam()
  if not self.properties then
    return nil
  end
  local default = {}
  for j = 1, #self.properties do
    local attr = self.properties[j]:ToSPType()
    if attr ~= nil then
      default[self.properties[j]:GetName()] = attr
    end
  end
  return default
end

function SceneComponent:GetProperties()
  return self.properties
end

function SceneComponent:GetProperty(propertyname)
  if not self.properties then
    return nil
  end
  for i = 1, #self.properties do
    if self.properties[i].name == propertyname then
      return self.properties[i], i
    end
  end
  return nil
end

function SceneComponent:SetPropertyByName(propertyname, value)
  local property = self:GetProperty(propertyname)
  if not property then
    return false
  end
  property:SetValue(value)
end
