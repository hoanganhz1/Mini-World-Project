local ResourceCenterSoundLibModel = Class("ResourceCenterSoundLibModel", ClassList.UIBaseModel)

function ResourceCenterSoundLibModel:Create(param)
  return ClassList.ResourceCenterSoundLibModel.new(param)
end

function ResourceCenterSoundLibModel:Init(param)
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

function ResourceCenterSoundLibModel:SelectAddId(id)
  if id == nil then
    return
  end
  self.Select[id] = true
  self.SelectNum = self.SelectNum + 1
end

function ResourceCenterSoundLibModel:CancelSelect(id)
  if id == nil then
    return
  end
  self.Select[id] = false
  self.SelectNum = self.SelectNum - 1
  if self.SelectNum < 0 then
    self.SelectNum = 0
  end
end

function ResourceCenterSoundLibModel:IsCurrMidiType()
  return self.CurSelectType == 2
end

function ResourceCenterSoundLibModel:ClearSelect()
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

function ResourceCenterSoundLibModel:IsSelect(id)
  return self.Select[id] or false
end

function ResourceCenterSoundLibModel:SelectData()
  return self.Select
end

function ResourceCenterSoundLibModel:GetSelectNum()
  return self.SelectNum
end

function ResourceCenterSoundLibModel:GetData()
end

function ResourceCenterSoundLibModel:InitData()
  local datas = {}
end

function ResourceCenterSoundLibModel:IsMixChoose()
end

function ResourceCenterSoundLibModel:FilterData(type, updateSelect)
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
  local item_data
  if self:IsCurrMidiType() then
    item_data = GetInst("ResourceDataManager"):GetMidiList()
  else
    item_data = GetInst("ResourceDataManager"):GetCustomAudioList()
  end
  for i = #item_data, 1, -1 do
    table.insert(ret, item_data[i])
  end
  self.FilterDatas[type] = ret
  return ret
end

function ResourceCenterSoundLibModel:FilterName(name)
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

function ResourceCenterSoundLibModel:GetCurSelectType()
  return self.CurSelectType
end

function ResourceCenterSoundLibModel:SetCurSelectType(type)
  self.CurSelectType = type
end

function ResourceCenterSoundLibModel:SetPage(page)
  self.CurPage = page
end

function ResourceCenterSoundLibModel:GetPage()
  return self.CurPage
end

function ResourceCenterSoundLibModel:GetCurTypeItemNum()
  local datas = self:FilterData(self.CurSelectType) or {}
  return #datas
end

function ResourceCenterSoundLibModel:GetItemDataToIndex(index, search)
  local datas = {}
  if search == true then
    datas = self.SearchData
  else
    datas = self:FilterData(self.CurSelectType)
  end
  return datas[index] or {}
end

function ResourceCenterSoundLibModel:IsTotal()
  if self.data.incomingParam == nil or self.data.incomingParam.IsTotal == nil then
    return true
  end
  return self.data.incomingParam.IsTotal
end

function ResourceCenterSoundLibModel:HandleBtState()
  return self.CheckBtState
end

function ResourceCenterSoundLibModel:GetItemDataToId(id)
  return self.IdToData[id] or {}
end

function ResourceCenterSoundLibModel:IsExport(id)
  if id == nil then
    return false
  end
  return ResourceCenterPluginPkgIsImport(id)
end

function ResourceCenterSoundLibModel:IsSyn(id)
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

function ResourceCenterSoundLibModel:IsInPage(id)
  if self.CurSelectType == PluginPackageType.ALL then
    return true
  end
  return self.InPage[id] or false
end

function ResourceCenterSoundLibModel:ChangeModEnable(id, enable)
  local data = self.IdToData[id]
  if data ~= nil then
    data.enable = enable
  end
end

function ResourceCenterSoundLibModel:RefreshOneData(id, type, state)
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

function ResourceCenterSoundLibModel:GetSearchData()
  return self.SearchData
end

function ResourceCenterSoundLibModel:InitOneData(id)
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

function ResourceCenterSoundLibModel:InitOneRedDotState(uuid, data)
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

function ResourceCenterSoundLibModel:RefreshCurPageData(editId)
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

function ResourceCenterSoundLibModel:CheckModPkgRed(uuid)
  local mapmod = ModMgr.getModPkgByID and ModMgr:getModPkgByID(uuid) or ModMgr:getMapModByUUID(uuid)
  if not mapmod then
    return false
  end
  return mapmod:getShowMainAcceSign(AcceSignType_RedPoint)
end

function ResourceCenterSoundLibModel:SortItemData(data)
  local sortRule = {
    {key = "uploadTime", revert = true}
  }
  CommonSort(data, sortRule)
end
