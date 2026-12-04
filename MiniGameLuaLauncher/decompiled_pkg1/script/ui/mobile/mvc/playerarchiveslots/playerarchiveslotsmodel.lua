local PlayerArchiveSlotsModel = Class("PlayerArchiveSlotsModel", ClassList.UIBaseModel)

function PlayerArchiveSlotsModel:Create(param)
  return ClassList.PlayerArchiveSlotsModel.new(param)
end

function PlayerArchiveSlotsModel:Init()
  self.ItemData = {}
  self.CheckData = {}
  self.selectType = {1, 1}
  self.CheckState = {}
  self.CheckBtState = {
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0,
    0
  }
  self.typeData = {}
  self.IdtoPos = {}
  self.IdToData = {}
  self:InitData()
end

function PlayerArchiveSlotsModel:GetCurSelectType(index)
  return self.selectType[index] or 1
end

function PlayerArchiveSlotsModel:SetCurSelectType(index, type)
  self.selectType[index] = type
end

function PlayerArchiveSlotsModel:GetData()
  return self.ItemData
end

function PlayerArchiveSlotsModel:GetCheckData()
  return self.CheckData
end

function PlayerArchiveSlotsModel:_getTypeData(type, update)
  local ret = {}
  
  function fn(data, type)
    if type == 1 then
      return true
    end
    if type == 2 then
      return data.uploadFlag == true
    end
  end
  
  for index, data in ipairs(self.ItemData) do
    if data and fn(data, type) then
      table.insert(ret, data)
    end
  end
  self.typeData[type] = ret
  return ret
end

function PlayerArchiveSlotsModel:GetTypeData(type, update)
  local ret = self:_getTypeData(type, update)
  self:SortData(ret, self.selectType[2])
  self.listData = ret
  return ret
end

function PlayerArchiveSlotsModel:SortData(data, type)
  local fn
  if data == nil or #data <= 1 then
    return
  end
  if type == 2 then
    function fn(data1, data2)
      return data1.playTime > data2.playTime
    end
  elseif type == 1 then
    function fn(data1, data2)
      return data1.lastTime > data2.lastTime
    end
  end
  table.sort(data, fn)
end

function PlayerArchiveSlotsModel:DeleteData(pos, owid)
  self.IdToData[tostring(owid)] = nil
  table.remove(self.ItemData, pos)
  for index = pos, #self.ItemData do
    local data = self.ItemData[index]
    data.index = data.index - 1
  end
end

function PlayerArchiveSlotsModel:AddSelect(name)
  self.CheckData[name] = true
end

function PlayerArchiveSlotsModel:CancelSelect(name)
  self.CheckData[name] = false
end

function PlayerArchiveSlotsModel:ClearSelect()
  self.CheckData = {}
end

function PlayerArchiveSlotsModel:GetDataById(owid)
  if type(owid) ~= "string" then
    owid = tostring(owid)
  end
  if owid == nil then
    return
  end
  return self.IdToData[owid]
end

function PlayerArchiveSlotsModel:RefreshDataState(name, upload)
  for index, value in ipairs(self.ItemData) do
    if value.owid and tostring(value.owid) == name then
      value.type = upload
      return
    end
  end
end

function PlayerArchiveSlotsModel:GetCurListData(datas)
  return self.listData
end

function PlayerArchiveSlotsModel:InitData()
  self.ItemData = {}
  self.IdToData = {}
  if ArchiveMgr then
    local size = ArchiveMgr:getArchDataInfosSize()
    for index = 1, size do
      local data = {}
      data.index = index
      setmetatable(data, {
        __index = function(i, key)
          local index = data.index
          if key == "name" then
            key = "owname"
          end
          local archiveData = ArchiveMgr:getArchDataInfo(index - 1)
          if archiveData then
            return archiveData[key]
          else
            return
          end
        end
      })
      table.insert(self.ItemData, data)
      local owid = tostring(data.owid)
      self.IdToData[owid] = data
    end
  end
end
