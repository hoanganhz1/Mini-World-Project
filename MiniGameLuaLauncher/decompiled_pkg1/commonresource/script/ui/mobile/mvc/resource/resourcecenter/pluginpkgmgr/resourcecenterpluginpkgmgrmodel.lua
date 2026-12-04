local ResourceCenterPluginPkgMgrModel = Class("ResourceCenterPluginPkgMgrModel", ClassList.UIBaseModel)

function ResourceCenterPluginPkgMgrModel:Create(param)
  return ClassList.ResourceCenterPluginPkgMgrModel.new(param)
end

function ResourceCenterPluginPkgMgrModel:Init(param)
  self.Select = {}
  self.SelectNum = 0
  self.ItemData = {}
  self.IdToData = {}
  self.CurSelectType = 1
  self.CurPage = 1
  self.FilterDatas = {}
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
  self.InPage = {}
  self.SearchData = {}
end

function ResourceCenterPluginPkgMgrModel:SelectAddId(id)
  if id == nil then
    return
  end
  self.Select[id] = true
  self.SelectNum = self.SelectNum + 1
end

function ResourceCenterPluginPkgMgrModel:CancelSelect(id)
  if id == nil then
    return
  end
  self.Select[id] = false
  self.SelectNum = self.SelectNum - 1
  if self.SelectNum < 0 then
    self.SelectNum = 0
  end
end

function ResourceCenterPluginPkgMgrModel:ClearSelect()
  self.Select = {}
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
  self.SelectNum = 0
end

function ResourceCenterPluginPkgMgrModel:IsSelect(id)
  return self.Select[id] or false
end

function ResourceCenterPluginPkgMgrModel:SelectData()
  return self.Select
end

function ResourceCenterPluginPkgMgrModel:GetSelectNum()
  return self.SelectNum
end

function ResourceCenterPluginPkgMgrModel:GetData()
  self.Itemdata = {}
  self:InitData()
end

function ResourceCenterPluginPkgMgrModel:IsMixChoose()
end

function ResourceCenterPluginPkgMgrModel:FilterData(type, updateSelect)
  if self.FilterDatas[type] and not updateSelect then
    return self.FilterDatas[type]
  end
  local ret = {}
  if updateSelect then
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
      0
    }
    self.InPage = {}
  end
  for index, value in ipairs(self.ItemData) do
    if value.type == type or type == 1 then
      table.insert(ret, value)
      self.InPage[value.uuid] = true
      if updateSelect and value.uuid and self.Select and self.Select[value.uuid] == true then
        self:AddBtCheckNum(value)
        if self.CheckState[value.state] == nil then
          self.CheckState[value.state] = 1
        else
          self.CheckState[value.state] = self.CheckState[value.state] + 1
        end
      end
    end
  end
  self:SortItemData(ret)
  self.FilterDatas[type] = ret
  return ret
end

function ResourceCenterPluginPkgMgrModel:FilterName(name)
  local datas = self:FilterData(self.CurSelectType) or {}
  local ret = {}
  for index, value in ipairs(datas) do
    if value.name and string.find(value.name, name) then
      table.insert(ret, value)
    end
  end
  self.SearchData = ret
  return ret
end

function ResourceCenterPluginPkgMgrModel:AddBtCheckNum(value)
  if value == nil then
    return
  end
  local needUpdate1 = false
  local needUpdate2 = false
  if value.state2 ~= nil then
    needUpdate1 = self:_AddBtCheckNum(value.state, value.state2, value.download or 1, 2)
  elseif value.state ~= nil then
    needUpdate2 = self:_AddBtCheckNum(value.state, value.state2, value.download or 1, 1)
  end
  return needUpdate1 or needUpdate2
end

function ResourceCenterPluginPkgMgrModel:_AddBtCheckNum(index1, index2, download, to)
  if index1 == 3 and download == 0 then
    index1 = 4
  end
  local bts = {}
  if to == 1 then
    bts = self.define.StateHandleBt[index1]
  else
    bts = self.define.StateHandleBt[index2]
  end
  if bts == nil then
    return
  end
  local needUpdate = false
  for key, value in ipairs(bts) do
    if value == 1 and download == 0 then
    elseif value == 3 and download ~= 0 then
    elseif value == 4 and index1 ~= PluginPackageFlag.UPLOADED and index1 ~= PluginPackageFlag.PUBLISHED and index2 == PluginPackageFlag.BAN then
    else
      if self.CheckBtState[value] == 0 then
        needUpdate = true
      end
      self.CheckBtState[value] = self.CheckBtState[value] + 1
    end
  end
  return needUpdate
end

function ResourceCenterPluginPkgMgrModel:ReduceBtCheckNum(value)
  if value == nil then
    return
  end
  local needUpdate1 = false
  local needUpdate2 = false
  if value.state2 ~= nil then
    needUpdate1 = self:_ReduceBtCheckNum(value.state, value.state2, value.download or 1, 2)
  elseif value.state ~= nil then
    needUpdate2 = self:_ReduceBtCheckNum(value.state, value.state2, value.download or 1, 1)
  end
  return needUpdate1 or needUpdate2
end

function ResourceCenterPluginPkgMgrModel:_ReduceBtCheckNum(index1, index2, download, to)
  if index1 == 3 and download == 0 then
    index1 = 4
  end
  local bts = {}
  if to == 1 then
    bts = self.define.StateHandleBt[index1]
  else
    bts = self.define.StateHandleBt[index2]
  end
  if bts == nil then
    return
  end
  local needUpdate = false
  for key, value in ipairs(bts) do
    if value == 1 and download == 0 then
    elseif value == 3 and download ~= 0 then
    elseif value == 4 and index1 ~= PluginPackageFlag.UPLOADED and index1 ~= PluginPackageFlag.PUBLISHED and index2 == PluginPackageFlag.BAN then
    else
      self.CheckBtState[value] = self.CheckBtState[value] - 1
    end
    if 0 >= self.CheckBtState[value] then
      self.CheckBtState[value] = 0
      needUpdate = true
    end
  end
  return needUpdate
end

function ResourceCenterPluginPkgMgrModel:GetCurSelectType()
  return self.CurSelectType
end

function ResourceCenterPluginPkgMgrModel:SetCurSelectType(type)
  self.CurSelectType = type
end

function ResourceCenterPluginPkgMgrModel:SetPage(page)
  self.CurPage = page
end

function ResourceCenterPluginPkgMgrModel:GetPage()
  return self.CurPage
end

function ResourceCenterPluginPkgMgrModel:GetCurTypeItemNum()
  local datas = self:FilterData(self.CurSelectType) or {}
  return #datas
end

function ResourceCenterPluginPkgMgrModel:GetItemDataToIndex(index, search)
  local datas = {}
  if search == true then
    datas = self.SearchData
  else
    datas = self:FilterData(self.CurSelectType)
  end
  return datas[index] or {}
end

function ResourceCenterPluginPkgMgrModel:IsTotal()
  if self.data.incomingParam == nil or self.data.incomingParam.IsTotal == nil then
    return true
  end
  return self.data.incomingParam.IsTotal
end

function ResourceCenterPluginPkgMgrModel:HandleBtState()
  return self.CheckBtState
end

function ResourceCenterPluginPkgMgrModel:GetItemDataToId(id)
  return self.IdToData[id] or {}
end

function ResourceCenterPluginPkgMgrModel:IsExport(id)
  if id == nil then
    return false
  end
  return ResourceCenterPluginPkgIsImport(id)
end

function ResourceCenterPluginPkgMgrModel:IsSyn(id)
  if id == nil then
    return false
  end
  local data = ModMgr:findModFromLibrary(id)
  if data == nil then
    return false
  else
    return true
  end
end

function ResourceCenterPluginPkgMgrModel:IsInPage(id)
  if self.CurSelectType == PluginPackageType.ALL then
    return true
  end
  return self.InPage[id] or false
end

function ResourceCenterPluginPkgMgrModel:ChangeModEnable(id, enable)
  local data = self.IdToData[id]
  if data ~= nil then
    data.enable = enable
  end
end

function ResourceCenterPluginPkgMgrModel:RefreshOneData(id, type, state)
  local data = self.IdToData[id]
  if data == nil then
    return
  end
  if type == self.define.ReType.download then
    local orginState = data.downloadState
    data.downloadState = state
    if state == self.define.NetState.sucess then
      local newData = ModMgr:getModDescByUUID(id)
      if newData then
        data.size = nil
        data.uuid = id
        local data2 = ModMgr:getMapModDescByUUID(id)
        if data2 then
          data.export = true
        end
        if IsPluginPackageInBanResList(data.uuid) then
          data.state2 = PluginPackageFlag.BAN
        end
      else
        data.downloadState = self.define.NetState.failed
        return true
      end
    end
    if orginState ~= state then
      return true
    else
      return false
    end
  elseif type == self.define.ReType.upload then
    local orginState = data.uploadState
    data.uploadState = state
    if state == self.define.NetState.sucess then
      data.state = PluginPackageFlag.UPLOADED
      data.type = PluginPackageType.LOCAL
    end
    if orginState ~= state then
      return true
    else
      return false
    end
  elseif type == self.define.ReType.cancelUpload then
    data.state = PluginPackageFlag.LOCAL
    return true
  end
end

function ResourceCenterPluginPkgMgrModel:GetSearchData()
  return self.SearchData
end

function ResourceCenterPluginPkgMgrModel:InitOneData(id)
  local data = self.IdToData[id]
  local data1 = ModMgr:getModDescByUUID(id)
  local data2 = ModMgr:getMapModDescByUUID(id)
  if self:IsTotal() then
    if data1 then
      data.uuid = id
      if data2 then
        data.export = true
      end
    end
  elseif data2 then
    data.uuid = id
  end
  if IsPluginPackageInBanResList(data.uuid) then
    data.state2 = PluginPackageFlag.BAN
  end
  return data
end

function ResourceCenterPluginPkgMgrModel:InitOneRedDotState(uuid, data)
  local moddesc, moddata
  if self:IsTotal() then
    moddesc = ModMgr:getModDescByUUID(uuid)
    moddata = ModMgr:findModFromLibrary(uuid)
  else
    moddesc = ModMgr:getMapModDescByUUID(uuid)
    moddata = ModMgr:getMapModByUUID(uuid)
  end
  if moddesc and moddata then
    ModEditorMgr:requestEditMod(moddesc, moddata)
    local list = GetInst("ModsLibPkgRedPoint"):FindAllBoughtModel()
    if list and 0 < #list then
      data.redExFlag = true
    else
      data.redExFlag = false
    end
    data.redFlag = self:CheckModPkgRed(data.uuid)
    ModEditorMgr:onleaveEditCurrentMod()
  end
end

function ResourceCenterPluginPkgMgrModel:RefreshCurPageData(editId)
  for index, value in pairs(self.InPage) do
    if value == true then
      self:InitOneData(index)
    end
  end
  if editId then
    local data = self.IdToData[editId]
    if data then
      self:InitOneRedDotState(editId, data)
    end
  end
end

function ResourceCenterPluginPkgMgrModel:CheckModPkgRed(uuid)
  local mapmod
  if ModMgr.getModPkgByID then
    mapmod = ModMgr:getModPkgByID(uuid)
  else
    mapmod = ModMgr:getMapModByUUID(uuid)
  end
  if not mapmod then
    return false
  end
  return mapmod:getShowMainAcceSign(AcceSignType_RedPoint)
end

function ResourceCenterPluginPkgMgrModel:InitData()
  local datas = {}
  if self:IsTotal() then
    datas = GetInst("ResourceDataManager"):GetPluginPackageListFromLibrary() or {}
  else
    datas = GetInst("ResourceDataManager"):GetPluginPackageListFromMap() or {}
  end
  local i = 1
  self.ItemData = {}
  self.IdToData = {}
  self.FilterDatas = {}
  for key, value in pairs(datas) do
    local data = {}
    if self:IsTotal() then
      local data1, data2
      data1 = ModMgr:getModDescByUUID(value.uuid)
      data2 = ModMgr:getMapModDescByUUID(value.uuid)
      local itemData = {
        download = 0,
        uuid = value.uuid,
        size = value.filesize,
        timeStamp = value.timestamp
      }
      if data1 and data2 then
        data.export = true
      end
      data.uuid = value.uuid
      setmetatable(data, {
        __index = function(index, key)
          local uuid = data.uuid
          local modData = ModMgr:getModDescByUUID(uuid)
          if modData then
            return modData[key]
          else
            return itemData[key]
          end
        end
      })
      local modData = ModMgr:findModFromLibrary(value.uuid)
      if modData and data1 then
        ModEditorMgr:requestEditMod(data1, modData)
        local list = GetInst("ModsLibPkgRedPoint"):FindAllBoughtModel()
        if list and 0 < #list then
          data.redExFlag = true
        end
        ModEditorMgr:onleaveEditCurrentMod()
      end
    else
      local modDesc = ModMgr:getMapModDescByUUID(value.uuid)
      data.uuid = value.uuid
      local itemData = {
        download = 0,
        uuid = value.uuid,
        size = value.filesize,
        timeStamp = value.timestamp
      }
      setmetatable(data, {
        __index = function(index, key)
          local uuid = data.uuid
          local modData = ModMgr:getMapModDescByUUID(uuid)
          if modData then
            return modData[key]
          else
            return itemData[key]
          end
        end
      })
      local modData = ModMgr:getMapModByUUID(value.uuid)
      if modData then
        data.enable = modData:getEnableFlag()
      else
        data.enable = false
      end
      if modData and modDesc then
        ModEditorMgr:requestEditMod(modDesc, modData)
        local list = GetInst("ModsLibPkgRedPoint"):FindAllBoughtModel()
        if list and 0 < #list then
          data.redExFlag = true
        end
        data.redFlag = self:CheckModPkgRed(value.uuid)
        ModEditorMgr:onleaveEditCurrentMod()
      end
    end
    data.state = value.flag
    local type = 0
    if data.state == PluginPackageFlag.OFFICIAL then
      type = PluginPackageType.OFFICAL
    elseif data.state == PluginPackageFlag.DOWNLOAD then
      type = PluginPackageType.PURCHASE
    else
      type = PluginPackageType.LOCAL
    end
    data.type = type
    if IsPluginPackageInBanResList(value.uuid) and data.download ~= 0 then
      data.state2 = PluginPackageFlag.BAN
    end
    self.ItemData[i] = data
    self.IdToData[value.uuid] = data
    i = i + 1
    self.InPage[value.uuid] = true
  end
  table.sort(self.ItemData, function(data1, data2)
    return data1.timeStamp > data2.timeStamp
  end)
  self.FilterDatas = {}
end

function ResourceCenterPluginPkgMgrModel:SortItemData(data)
  local sortRule = {
    {key = "timeStamp", revert = true}
  }
  CommonSort(data, sortRule)
end
