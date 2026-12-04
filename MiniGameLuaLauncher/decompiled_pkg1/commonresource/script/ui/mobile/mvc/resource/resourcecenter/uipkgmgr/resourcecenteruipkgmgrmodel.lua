local ResourceCenterUIPkgMgrModel = Class("ResourceCenterUIPkgMgrModel", ClassList.UIBaseModel)

function ResourceCenterUIPkgMgrModel:Create(param)
  return ClassList.ResourceCenterUIPkgMgrModel.new(param)
end

function ResourceCenterUIPkgMgrModel:Init(param)
  self.Select = {}
  self.SelectNum = 0
  self.ItemData = {}
  self.IdToData = {}
  self.CurSelectType = 1
  self.CurOrderType = 1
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
    0
  }
  self.InPage = {}
  self.SearchData = {}
end

function ResourceCenterUIPkgMgrModel:SelectAddId(id)
  if id == nil then
    return
  end
  if self.Select[id] == true then
    return
  end
  self.Select[id] = true
  self.SelectNum = self.SelectNum + 1
end

function ResourceCenterUIPkgMgrModel:CancelSelect(id)
  if id == nil then
    return
  end
  if self.Select[id] == false then
    return
  end
  self.Select[id] = false
  self.SelectNum = self.SelectNum - 1
  if self.SelectNum < 0 then
    self.SelectNum = 0
  end
end

function ResourceCenterUIPkgMgrModel:ClearSelect()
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
    0
  }
  self.SelectNum = 0
end

function ResourceCenterUIPkgMgrModel:IsSelect(id)
  return self.Select[id] or false
end

function ResourceCenterUIPkgMgrModel:SelectData()
  return self.Select
end

function ResourceCenterUIPkgMgrModel:GetSelectNum()
  return self.SelectNum
end

function ResourceCenterUIPkgMgrModel:GetData()
  self.Itemdata = {}
  self:InitData()
end

function ResourceCenterUIPkgMgrModel:IsMixChoose()
end

function ResourceCenterUIPkgMgrModel:FilterData(updateSelect)
  local type = self:GetCurSelectType() or 1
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

function ResourceCenterUIPkgMgrModel:FilterName(name)
  local datas = self:FilterData() or {}
  local ret = {}
  for index, value in ipairs(datas) do
    if value.name and string.find(value.name, name) then
      table.insert(ret, value)
    end
  end
  self.SearchData = ret
  return ret
end

function ResourceCenterUIPkgMgrModel:AddBtCheckNum(value)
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

function ResourceCenterUIPkgMgrModel:_AddBtCheckNum(index1, index2, download, to)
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
    elseif value == 4 and index1 ~= UIPackageFlag.UPLOADED and index1 ~= UIPackageFlag.PUBLISHED and index2 == UIPackageFlag.BAN then
    else
      if self.CheckBtState[value] == 0 then
        needUpdate = true
      end
      self.CheckBtState[value] = self.CheckBtState[value] + 1
    end
  end
  return needUpdate
end

function ResourceCenterUIPkgMgrModel:ReduceBtCheckNum(value)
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

function ResourceCenterUIPkgMgrModel:_ReduceBtCheckNum(index1, index2, download, to)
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
    elseif value == 4 and index1 ~= UIPackageFlag.UPLOADED and index1 ~= UIPackageFlag.PUBLISHED and index2 == UIPackageFlag.BAN then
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

function ResourceCenterUIPkgMgrModel:GetCurOrderType()
  return self.CurOrderType
end

function ResourceCenterUIPkgMgrModel:SetCurOrderType(type)
  self.CurOrderType = type
end

function ResourceCenterUIPkgMgrModel:GetCurSelectType()
  return self.CurSelectType
end

function ResourceCenterUIPkgMgrModel:SetCurSelectType(type)
  self.CurSelectType = type
end

function ResourceCenterUIPkgMgrModel:SetPage(page)
  self.CurPage = page
end

function ResourceCenterUIPkgMgrModel:GetPage()
  return self.CurPage
end

function ResourceCenterUIPkgMgrModel:GetCurTypeItemNum()
  local datas = self:FilterData() or {}
  return #datas
end

function ResourceCenterUIPkgMgrModel:GetItemDataToIndex(index, search)
  local datas = {}
  if search == true then
    datas = self.SearchData
  else
    datas = self:FilterData()
  end
  return datas[index] or {}
end

function ResourceCenterUIPkgMgrModel:IsTotal()
  if self.data.incomingParam == nil or self.data.incomingParam.IsTotal == nil then
    return true
  end
  return self.data.incomingParam.IsTotal
end

function ResourceCenterUIPkgMgrModel:HandleBtState()
  return self.CheckBtState
end

function ResourceCenterUIPkgMgrModel:GetItemDataToId(id)
  return self.IdToData[id] or {}
end

function ResourceCenterUIPkgMgrModel:IsExport(id)
  if id == nil then
    return false
  end
  return ResourceCenterUIPkgIsImport(id)
end

function ResourceCenterUIPkgMgrModel:IsSyn(id)
  if id == nil then
    return false
  end
  local data = GetInst("UIEditorModelManager"):findModelFromTotalByMapUUid(id)
  if data == nil then
    return false
  else
    return true
  end
end

function ResourceCenterUIPkgMgrModel:IsInPage(id)
  if self.CurSelectType == UIPackageType.ALL then
    return true
  end
  return self.InPage[id] or false
end

function ResourceCenterUIPkgMgrModel:ChangeModEnable(id, enable)
  local data = self.IdToData[id]
  if data ~= nil then
    data.enable = enable
  end
end

function ResourceCenterUIPkgMgrModel:RefreshOneData(id, type, state)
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
        if IsUIPackageInBanResList(data.uuid) then
          data.state2 = UIPackageFlag.BAN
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
      data.state = UIPackageFlag.UPLOADED
      data.type = UIPackageType.LOCAL
    end
    if orginState ~= state then
      return true
    else
      return false
    end
  elseif type == self.define.ReType.cancelUpload then
    data.state = UIPackageFlag.LOCAL
    return true
  end
end

function ResourceCenterUIPkgMgrModel:GetSearchData()
  return self.SearchData
end

function ResourceCenterUIPkgMgrModel:InitOneData(id)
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
  if IsUIPackageInBanResList(data.uuid) then
    data.state2 = UIPackageFlag.BAN
  end
  return data
end

function ResourceCenterUIPkgMgrModel:InitOneRedDotState(uuid, data)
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

function ResourceCenterUIPkgMgrModel:RefreshCurPageData(editId)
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

function ResourceCenterUIPkgMgrModel:CheckModPkgRed(uuid)
  local mapmod = ModMgr:getMapModByUUID(uuid)
  if not mapmod then
    return false
  end
  return mapmod:getShowMainAcceSign(AcceSignType_RedPoint)
end

function ResourceCenterUIPkgMgrModel:InitData()
  local datas = {}
  if self:IsTotal() then
    GetInst("UIEditorModelManager"):LoadResUIProject()
    GetInst("UIEditorModelManager"):initTotalLibrary()
    datas = GetInst("UIEditorModelManager"):getTotalModel()
  else
    GetInst("UIEditorModelManager"):initMapLibrary()
    datas = GetInst("UIEditorModelManager"):getMapModel()
  end
  local i = 1
  self.ItemData = {}
  self.IdToData = {}
  self.FilterDatas = {}
  for key, value in pairs(datas) do
    local data = {}
    data.name = value:getName()
    data.uuid = value:getUiid()
    data.img = value:getPicPath()
    data.fromid = value:getFromId()
    data.author = value:getAuthorName()
    data.size = value:getDirSize()
    data.createTime = value:getCreateTime()
    data.modifyTime = value:getModifyTime()
    if self:IsTotal() then
      data.state = UIPackageFlag.LOCAL
    else
      data.state = UIPackageFlag.RECREATION
    end
    data.uitype = value:getIstemplete() and 1 or 2
    if self:IsTotal() then
      data.export = GetInst("UIEditorModelManager"):findModelFromMapByTotalUUid(value:getUiid()) ~= nil
    else
      data.export = false
    end
    self.ItemData[i] = data
    self.IdToData[data.uuid] = data
    i = i + 1
    self.InPage[data.uuid] = true
  end
  self:SortItemData(self.ItemData)
  self.FilterDatas = {}
end

function ResourceCenterUIPkgMgrModel:SortItemData(data)
  local key = ""
  if self:GetCurOrderType() == 1 then
    key = "createTime"
  else
    key = "modifyTime"
  end
  local sortRule = {
    {key = key, revert = true}
  }
  CommonSort(data, sortRule)
end

function ResourceCenterUIPkgMgrModel:SortAllDatas()
  self:SortItemData(self.ItemData)
  self.FilterDatas = {}
end
