local SceneDataArray = ClassEx("SceneDataArray", ClassList.SceneDataType)

function SceneDataArray:Init(param)
  self.__type__ = SceneTreeDefine.DataType.Array.type
  self.cfg = nil
  self.ownercomp = nil
  self.value = {}
  self.name = "action"
end

local function CopyMember(src, desc, serializetype)
  desc.itemtype = src.itemtype
  desc.maxNum = src.maxNum
  desc.canEdit = src.canEdit
  desc.style = src.style
  desc.itemConfigKey = src.itemConfigKey
end

function SceneDataArray:SerializeTo(desc, serializetype)
  CopyMember(self, desc, serializetype)
  ClassList.SceneDataType.SerializeTo(self, desc, serializetype)
  if self.value then
    desc.value = {}
    for i = 1, #self.value do
      local itemcfg = {}
      self.value[i]:SerializeTo(itemcfg, serializetype)
      table.insert(desc.value, itemcfg)
    end
  end
end

function SceneDataArray:UnSerialize(cfg)
  CopyMember(cfg, self, SceneTreeDefine.SerializeType.UnSerialize)
  ClassList.SceneDataType.UnSerialize(self, cfg)
  self.value = {}
  if cfg.value then
    for i = 1, #cfg.value do
      local itemcfg = cfg.value[i]
      local item = self:NewItemFromCfg(itemcfg)
      self:AddItemUI(item)
    end
  end
end

function SceneDataArray:InitData(name, cfg)
  self.name = name
  self.displayName = cfg.displayName
  self.sort = cfg.sort
  self.tips = cfg.tips
  self.itemtype = cfg.itemType
  self.style = cfg.style
  self.canEdit = cfg.canEdit
  self.maxNum = cfg.maxNum
  self.itemConfigKey = cfg.itemConfigKey
  if cfg.default then
    for i = 1, #cfg.default.list do
      local itemcfg = cfg.default.list[i]
      local item = self:NewItemFromCfg(itemcfg)
      self:AddItemUI(item)
    end
  end
end

function SceneDataArray:MergeCfg(cfg)
  self.displayName = cfg.displayName
  self.sort = cfg.sort
  self.tips = cfg.tips
  self.itemtype = cfg.itemType
  self.style = cfg.style
  self.canEdit = cfg.canEdit
  self.maxNum = cfg.maxNum
  self.itemConfigKey = cfg.itemConfigKey
end

function SceneDataArray:SetValue(value)
end

function SceneDataArray:SetMemberValue(key, value)
end

function SceneDataArray:SetItemValue(index, value)
  local item = self:GetItemByIndex(index)
  if not item then
    return false
  end
  item:SetValue(value)
  local array = self:GetInstanceComponentArray()
  if not array then
    return false
  end
  array[index] = value
  return true
end

function SceneDataArray:SetItemMemberValue(index, key, value, extraData)
  local item = self:GetItemByIndex(index)
  if not item then
    return false
  end
  item:SetMemberValue(key, value)
  local array = self:GetInstanceComponentArray()
  if not array then
    return false
  end
  if array[index] == nil then
    return false
  end
  local comp = self:GetInstanceComponent()
  if comp and comp[self.name] and type(comp[self.name][index]) == "table" and comp[self.name][index].SetProperty then
    comp[self.name][index]:SetProperty(key, value, extraData)
  else
    array[index][key] = value
  end
  self:ReportDirty()
  return true
end

function SceneDataArray:CreateItem(index, replaceWhenIndexEqualSize)
  local item = self:NewItem()
  self:AddItem(item, index, replaceWhenIndexEqualSize)
  if self.itemtype then
    local datatype = SceneTreeDefine:SPTypeToDataType(self.itemtype)
    if datatype == SceneTreeDefine.DataType.Action.type then
      item:CreatePath(index, 1, true)
    end
  end
  self:ReportDirty()
  return item
end

function SceneDataArray:DeleteItem(item)
  for i = 1, #self.value do
    if item == self.value[i] then
      self:RemoveItem(i)
      return true
    end
  end
  return false
end

function SceneDataArray:DeleteItemByIndex(index)
  for i = 1, #self.value do
    if i == index then
      self:RemoveItem(i)
      return true
    end
  end
  return false
end

function SceneDataArray:GetItemByIndex(index)
  for i = 1, #self.value do
    if index == i then
      return self.value[i]
    end
  end
  return nil
end

function SceneDataArray:GetItems()
  return self.value or {}
end

function SceneDataArray:NewItemFromCfg(itemcfg)
  local property = self:NewItem()
  if property then
    property:InitData(SceneTreeDefine.ArrayItemName, itemcfg)
  end
  return property
end

function SceneDataArray:NewItem()
  if self.itemtype then
    local datatype = SceneTreeDefine:SPTypeToDataType(self.itemtype)
    local property = GetInst("SceneProjectMgr"):NewDataType(datatype)
    return property
  end
  return nil
end

function SceneDataArray:AddItemUI(item, index)
  if index then
    table.insert(self.value, index, item)
  else
    table.insert(self.value, item)
  end
end

function SceneDataArray:AddItem(item, index, replaceWhenIndexEqualSize)
  local array = self:GetInstanceComponentArray()
  if not array then
    if self.itemtype then
      array = Mini.Array(ParamHelper.ParamEnumToType(self.itemtype))
      local comp = self:GetInstanceComponent()
      if not comp then
        return nil
      end
      comp[self.name] = array
    else
      return false
    end
  end
  self:AddItemUI(item, index)
  local arrSize = array:Size()
  if replaceWhenIndexEqualSize and index and index <= arrSize then
    array:Replace(index, item:ToSPType())
  else
    array:Insert(item:ToSPType(), index)
  end
  return true
end

function SceneDataArray:RemoveItem(index)
  if not index then
    return false
  end
  local array = self:GetInstanceComponentArray()
  if not array then
    return false
  end
  table.remove(self.value, index)
  array:Remove(index)
  self:ReportDirty()
  return true
end

function SceneDataArray:GetInstanceComponentArray()
  local comp = self:GetInstanceComponent()
  if not comp then
    return nil
  end
  return comp[self.name]
end

function SceneDataArray:ToSPType()
  local param = {}
  local datatype = ParamHelper.ParamEnumToType(self.itemtype)
  local array = Mini.Array(datatype)
  for i = 1, #self.value do
    array:Insert(self.value[i]:ToSPType())
  end
  return array
end
