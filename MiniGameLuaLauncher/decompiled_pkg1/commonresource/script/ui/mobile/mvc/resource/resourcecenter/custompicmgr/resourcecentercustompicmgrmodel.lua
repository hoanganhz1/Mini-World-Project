local ResourceCenterCustomPicMgrModel = Class("ResourceCenterCustomPicMgrModel", ClassList.UIBaseModel)

function ResourceCenterCustomPicMgrModel:Create(param)
  return ClassList.ResourceCenterCustomPicMgrModel.new(param)
end

function ResourceCenterCustomPicMgrModel:Init(param)
  self.data.hasParseNetInfo = false
  self.data.netUploadedResIdList = {}
  self.data.usertotalSize = 0
  self.data.banResList = {}
  self.data.folderInfos = {}
  self.data.folderInfos[MAP_LIB] = {}
  self.data.folderInfos[PUBLIC_LIB] = {}
  self.data.folderDatas = {}
  self.data.folderDatas[MAP_LIB] = {}
  self.data.folderDatas[PUBLIC_LIB] = {}
  self.data.curUploadedResCount = 0
  self.data.totalUploadedResCount = 0
  self.define = {}
  self.define.resType = CUSTOM_PIC_TYPE
  self.define.resClass = PUBLIC_LIB
  self.MODE = {NORMAL = 1, SELECT = 2}
  self:Reset()
end

function ResourceCenterCustomPicMgrModel:Reset()
  self.data.selectdId = {}
  self.data.mode = self.MODE.NORMAL
  self.data.folderIndex = 0
  self.data.mulSelectIndex = {}
end

function ResourceCenterCustomPicMgrModel:GetPicList()
  self.data.picList = {}
  if not self.data.folderInfos[self.define.resClass] then
    return self.data.picList
  end
  if 0 ~= self.data.folderIndex and self.data.folderInfos[self.define.resClass][self.data.folderIndex] and self.data.folderInfos[self.define.resClass][self.data.folderIndex].fileList then
    self.data.picList = self.data.folderInfos[self.define.resClass][self.data.folderIndex].fileList
  end
  return self.data.picList
end

function ResourceCenterCustomPicMgrModel:HasPicture()
  local has = false
  if self.data.folderInfos[self.define.resClass] then
    for key, value in pairs(self.data.folderInfos[self.define.resClass]) do
      if value and value.fileList and #value.fileList > 0 then
        has = true
      end
    end
  end
  return has
end

function ResourceCenterCustomPicMgrModel:AddUploadedRes(info)
  local num = #self.data.netUploadedResIdList
  for i = 1, num do
    if self.data.netUploadedResIdList[i].id == info.id then
      return
    end
  end
  table.insert(self.data.netUploadedResIdList, info)
end

function ResourceCenterCustomPicMgrModel:DelUploadedRes(id)
  for index, value in ipairs(self.data.netUploadedResIdList) do
    if value.id == id then
      table.remove(self.data.netUploadedResIdList, index)
      return true
    end
  end
end

function ResourceCenterCustomPicMgrModel:GetUploadedResInfo(id)
  for _, value in ipairs(self.data.netUploadedResIdList) do
    if value.id == id then
      return value
    end
  end
  return nil
end

function ResourceCenterCustomPicMgrModel:AddUploadedResToList(info)
  self:AddUploadedRes(info)
  self:AddUploadedResCount()
  self:AddToStorageSpace(info.size)
end

function ResourceCenterCustomPicMgrModel:DelUploadedResToList(info)
  self:DelUploadedRes(info.id)
  self:RemoveUploadedResCount()
  self:SubtractFromStorageSpace(info.size)
end

function ResourceCenterCustomPicMgrModel:AddToStorageSpace(size)
  self.data.usertotalSize = self.data.usertotalSize + (size or 0)
end

function ResourceCenterCustomPicMgrModel:GetStorageSpace()
  return self.data.usertotalSize
end

function ResourceCenterCustomPicMgrModel:SubtractFromStorageSpace(size)
  if size and size > self.data.usertotalSize then
    self.data.usertotalSize = 0
  else
    self.data.usertotalSize = self.data.usertotalSize - (size or 0)
  end
end

function ResourceCenterCustomPicMgrModel:AddUploadedResCount()
  if self.data.curUploadedResCount < self.data.totalUploadedResCount then
    self.data.curUploadedResCount = self.data.curUploadedResCount + 1
  end
end

function ResourceCenterCustomPicMgrModel:RemoveUploadedResCount()
  if self.data.curUploadedResCount > 0 then
    self.data.curUploadedResCount = self.data.curUploadedResCount - 1
  end
end

function ResourceCenterCustomPicMgrModel:GetUploadedResCount()
  return self.data.curUploadedResCount
end

function ResourceCenterCustomPicMgrModel:ParseNetUploadedResListData(listData, totalSize)
  if self.data.hasParseNetInfo then
    self:ReloadReourcesTable(false, MAP_LIB)
    return
  end
  self.data.netUploadedResIdList = {}
  self.data.usertotalSize = 0
  self.data.banResList = {}
  self.data.curUploadedResCount = 0
  self.data.totalUploadedResCount = totalSize or 0
  if not listData then
    self.data.hasParseNetInfo = false
    self:ReloadReourcesTable()
    return
  end
  local resIds = {}
  local num = #listData
  for i = 1, num do
    local item = listData[i]
    local menuType = PUBLIC_LIB
    local resId = item.id
    local resType = item.type
    local fileName = ResourceCenter:getResNameByResId(menuType, resId)
    if fileName == "" then
      ResourceCenter:addServerRecordResToLocal(menuType, 0, resId, item.filename, resType)
    end
    if item.use then
      GetInst("ResourceDataManager"):SetResourceStatusEx(resId, PUBLISHED_STATUS)
    else
      GetInst("ResourceDataManager"):SetResourceStatusEx(resId, UPLOADED_STATUS)
    end
    if item.ban then
      table.insert(self.data.banResList, item.id)
    end
    resIds[item.id] = 1
    self:AddUploadedResToList(item)
  end
  self.data.hasParseNetInfo = true
  GetInst("ResourceDataManager"):clearCustomPicNoFileName(resIds)
  self:ReloadReourcesTable(true)
end

function ResourceCenterCustomPicMgrModel:ReloadReourcesTable(loadAll, targetType)
  local resClassList = {MAP_LIB, PUBLIC_LIB}
  if not loadAll then
    if targetType then
      resClassList = {targetType}
      self.data.folderInfos[targetType] = {}
      self.data.folderDatas[targetType] = {}
    else
      resClassList = {
        self.define.resClass
      }
      self.data.folderInfos[self.define.resClass] = {}
      self.data.folderDatas[self.define.resClass] = {}
    end
  else
    self.data.folderInfos[MAP_LIB] = {}
    self.data.folderInfos[PUBLIC_LIB] = {}
    self.data.folderDatas[MAP_LIB] = {}
    self.data.folderDatas[PUBLIC_LIB] = {}
  end
  for index = 1, #resClassList do
    local curClass = resClassList[index]
    local foldersNum = ResourceCenter:getResClassNum(curClass, self.define.resType)
    for idx = 0, foldersNum - 1 do
      local folderInfo = ResourceCenter:getClassInfo(curClass, idx, self.define.resType)
      if folderInfo then
        local folderInfoTab = {
          name = folderInfo.classname,
          fileList = {}
        }
        if self.data.hasParseNetInfo then
          local resNum = folderInfo:getModelNum()
          for fileIdx = 0, resNum - 1 do
            local fileName = folderInfo:getModelName(fileIdx)
            if fileName then
              local item = ResourceCenter:getItemInfoByFileName(curClass, fileName, self.define.resType)
              if item then
                local id = item.itemId
                local info = self:GetUploadedResInfo(id)
                if info then
                  table.insert(folderInfoTab.fileList, {
                    id = id,
                    name = info.name or "",
                    open_svr = info.open_svr or 0,
                    open_svr_msg = info.open_svr_msg or "",
                    filename = fileName,
                    resType = info.resType
                  })
                end
              end
            end
          end
        end
        table.insert(self.data.folderInfos[curClass], folderInfoTab)
        self.data.folderDatas[curClass][idx + 1] = folderInfo
      end
    end
  end
  return self.data.folderInfos[self.define.resClass]
end

function ResourceCenterCustomPicMgrModel:AddUploadedResToFolder(info, folderIndex, resClass)
  if not self.data.folderInfos[resClass] or not self.data.folderInfos[resClass][folderIndex + 1] then
    return
  end
  table.insert(self.data.folderInfos[resClass][folderIndex + 1].fileList, {
    id = info.id,
    name = info.name,
    open_svr = 0,
    open_svr_msg = "",
    filename = info.filename
  })
  if resClass == MAP_LIB then
    table.insert(self.data.folderInfos[PUBLIC_LIB][1].fileList, {
      id = info.id,
      name = info.name,
      open_svr = 0,
      open_svr_msg = "",
      filename = info.filename
    })
  end
end

function ResourceCenterCustomPicMgrModel:DelUploadedResToFolder(info, folderIndex, resClass)
  if not self.data.folderInfos[resClass] or not self.data.folderInfos[resClass][folderIndex + 1] then
    return
  end
  local listTab = self.data.folderInfos[resClass][folderIndex + 1].fileList
  for index, value in ipairs(listTab) do
    if value.id == info.id then
      table.remove(listTab, index)
      break
    end
  end
  if resClass == PUBLIC_LIB then
    for folderID = 1, #self.data.folderInfos[MAP_LIB] do
      local listTab = self.data.folderInfos[MAP_LIB][folderID].fileList
      for index, value in ipairs(listTab) do
        if value.id == info.id then
          ResourceCenter:removeResource(MAP_LIB, folderID - 1, value.filename, CUSTOM_PIC_TYPE)
          table.remove(listTab, index)
          break
        end
      end
    end
  end
end

function ResourceCenterCustomPicMgrModel:GetReourcesTable()
  return self.data.folderInfos[self.define.resClass]
end

function ResourceCenterCustomPicMgrModel:GetAllResourcesTable()
  return self.data.folderInfos
end

function ResourceCenterCustomPicMgrModel:GetFolderData()
  if not self.data.folderDatas[self.define.resClass] then
    return nil
  end
  return self.data.folderDatas[self.define.resClass][self.data.folderIndex]
end

function ResourceCenterCustomPicMgrModel:GetFolderDataByIndex(idx)
  if not self.data.folderDatas[self.define.resClass] then
    return nil
  end
  return self.data.folderDatas[self.define.resClass][idx]
end

function ResourceCenterCustomPicMgrModel:SelectPic(id)
  if 0 ~= self.data.folderIndex then
    self.data.selectdId[self.data.folderIndex] = id
  end
end

function ResourceCenterCustomPicMgrModel:GetSelectPicInfo()
  local selectId = 0
  if self.data.selectdId[self.data.folderIndex] then
    selectId = self.data.selectdId[self.data.folderIndex]
  end
  return self:GetPicInfo(selectId)
end

function ResourceCenterCustomPicMgrModel:MulSelectPic(id, idx)
  if self.data.mulSelectIndex[id] then
    self.data.mulSelectIndex[id] = nil
  else
    self.data.mulSelectIndex[id] = idx
  end
end

function ResourceCenterCustomPicMgrModel:MulSelectAllPic()
  local list = self:GetPicList()
  for index, value in ipairs(list) do
    if value.id then
      self.data.mulSelectIndex[value.id] = index
    end
  end
end

function ResourceCenterCustomPicMgrModel:ClearMulSelectPic()
  self.data.mulSelectIndex = {}
end

function ResourceCenterCustomPicMgrModel:GetMulSelectPic()
  return self.data.mulSelectIndex
end

function ResourceCenterCustomPicMgrModel:GetPicInfo(id)
  local info
  for index, value in ipairs(self.data.picList) do
    if value.id == id then
      info = value
    end
  end
  return info
end

function ResourceCenterCustomPicMgrModel:GetPicInfoByName(name)
  if not self.data.folderInfos[self.define.resClass] then
    return nil
  end
  for index, folderInfo in ipairs(self.data.folderInfos[self.define.resClass]) do
    for _, value in ipairs(folderInfo.fileList) do
      if value.filename == name then
        return value
      end
    end
  end
  if self.define.resClass == MAP_LIB then
    local num = #self.data.netUploadedResIdList
    for i = 1, num do
      if self.data.netUploadedResIdList[i].filename == name then
        return self.data.netUploadedResIdList[i]
      end
    end
  end
  return nil
end

function ResourceCenterCustomPicMgrModel:SetMode(mode)
  self.data.mode = mode
end

function ResourceCenterCustomPicMgrModel:GetMode()
  return self.data.mode
end

function ResourceCenterCustomPicMgrModel:SetFolderIndex(index)
  self.data.folderIndex = index
end

function ResourceCenterCustomPicMgrModel:GetFolderIndex()
  return self.data.folderIndex
end

function ResourceCenterCustomPicMgrModel:SetDefaultSelect()
  if self.data.folderInfos[self.define.resClass] and not self.data.selectdId[self.data.folderIndex] then
    if self.data.folderInfos[self.define.resClass][self.data.folderIndex] and self.data.folderInfos[self.define.resClass][self.data.folderIndex].fileList then
      local list = self.data.folderInfos[self.define.resClass][self.data.folderIndex].fileList
      local first = next(self.data.folderInfos[self.define.resClass][self.data.folderIndex].fileList)
      if first and list[first] and list[first].id then
        self:SelectPic(list[first].id)
      end
    end
  else
    local list = self:GetPicList()
    if 0 == #list then
      self.data.selectdId[self.data.folderIndex] = nil
    end
  end
end

function ResourceCenterCustomPicMgrModel:GetFileNumByFolderIndex(folderIndex)
  local num = 0
  if self.data.folderInfos[self.define.resClass] and self.data.folderInfos[self.define.resClass][folderIndex] and self.data.folderInfos[self.define.resClass][folderIndex].fileList then
    num = #self.data.folderInfos[self.define.resClass][folderIndex].fileList
  end
  return num
end

function ResourceCenterCustomPicMgrModel:setHasParseNetInfo(flg)
  self.data.hasParseNetInfo = flg
end

function ResourceCenterCustomPicMgrModel:GetDefaultName()
  local i = 1
  local name = GetS(16105) .. tostring(i)
  if #self.data.netUploadedResIdList > 0 then
    local exist = true
    while exist do
      name = GetS(16105) .. tostring(i)
      exist = false
      for _, value in ipairs(self.data.netUploadedResIdList) do
        if value.name and string.find(value.name, name) then
          exist = true
        end
      end
      i = i + 1
    end
  end
  return name
end
