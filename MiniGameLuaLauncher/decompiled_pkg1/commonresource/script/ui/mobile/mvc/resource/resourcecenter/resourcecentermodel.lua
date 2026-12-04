local ResourceCenterModel = Class("ResourceCenterModel", ClassList.UIBaseModel)

function ResourceCenterModel:Create(param)
  return ClassList.ResourceCenterModel.new(param)
end

function ResourceCenterModel:Init()
  self.data.NeededPackResFileNames = {}
  self.data.tmpFolderNames = {}
  self.data.selectFilenName = ""
  self.data.netUploadedResIdList = {}
  self.data.curUseStorageSpace = 0
  self.data.totalStorageSpace = 0
  self.data.curUploadedResCount = 0
  self.data.totalUploadedResCount = 0
  self.data.banResList = {}
  self.data.modelViewData = {
    yawAngle = 0,
    pitchAngle = 0,
    cameraX = 0,
    cameraY = 0,
    cameraZ = 0,
    rotateDir = "",
    modelScale = 1,
    viewAngle = 0
  }
  self.loadBanResList = {}
end

function ResourceCenterModel:ReloadFoldersTable()
  self.define.foldersTable = {}
  local resClass = self.define.menuTypes[self.define.current_menu]
  local resType = self.define.ResourceTypes[self.define.current_labels[self.define.current_menu]]
  local foldersNum = ResourceCenter:getResClassNum(resClass, resType)
  for i = 1, foldersNum do
    table.insert(self.define.foldersTable, ResourceCenter:getClassInfo(resClass, i - 1, resType))
  end
end

function ResourceCenterModel:ReloadCurrentReourcesTable()
  local data = self.define.foldersTable[self.define.current_folder]
  self.define.current_show_resources = {}
  local menuType = self.define.menuTypes[self.define.current_menu]
  local resourceType = self.define.ResourceTypes[self.define.current_labels[self.define.current_menu]]
  local tabIndex = self.define.current_tab
  if data then
    local resNum = data:getModelNum()
    if resourceType == CUSTOM_MODEL_TYPE then
      local j = 1
      for i = 1, resNum do
        if tabIndex == 1 then
          self.define.current_show_resources[i] = i - 1
        else
          local fileName = data:getModelName(i - 1)
          local ftype = ResourceCenterGetModelType(menuType, fileName)
          if tabIndex == 2 and ftype == BLOCK_MODEL or tabIndex == 3 and ftype >= WEAPON_MODEL and ftype <= BOW_MODEL or tabIndex == 4 and ftype == ACTOR_MODEL or tabIndex == 5 and (ftype >= FULLY_BLOCK_MODEL and ftype < FULLY_PACKING_CUSTOM_MODEL or ftype >= IMPORT_BLOCK_MODEL and ftype <= IMPORT_MODEL_MAX) or tabIndex == 6 and ftype == FULLY_PACKING_CUSTOM_MODEL then
            self.define.current_show_resources[j] = i - 1
            j = j + 1
          end
        end
      end
    elseif resourceType == ANIMATION_TYPE then
      local j = 1
      for i = 1, resNum do
        if tabIndex == 1 then
          self.define.current_show_resources[i] = i - 1
        else
          local filename = data:getModelName(i - 1)
          local motionData = ARMotionCapture:GetSingleMotionData(filename)
          if tabIndex == 2 and motionData and motionData.DataType == MotionDataType.SINGLE or tabIndex == 3 and motionData and motionData.DataType == MotionDataType.GROUP then
            self.define.current_show_resources[j] = i - 1
            j = j + 1
          end
        end
      end
    else
      for i = 1, resNum do
        self.define.current_show_resources[i] = i - 1
      end
    end
  end
end

function ResourceCenterModel:GetModelViewData()
  return self.data.modelViewData
end

function ResourceCenterModel:SetModelViewData(viewData)
  self.data.modelViewData = viewData
end

function ResourceCenterModel:GetFullyBoneModels(boneUserData)
  if boneUserData then
    print("=====boneUserData.model=====", boneUserData.model)
    local childbone_num = boneUserData:getChildBoneDataNum()
    for k = 1, childbone_num do
      local subboneUserData = boneUserData:getChildBoneDat(k - 1)
      if subboneUserData then
        self:GetFullyBoneModels(subboneUserData)
      end
    end
    if type(boneUserData.model) == "string" and boneUserData.model ~= "" then
      local iteminfo = {
        name = boneUserData.model,
        type = 0
      }
      table.insert(self.data.neededPackResFileNames, iteminfo)
    end
  end
end

function ResourceCenterModel:GetNeededPackResNames(filename)
  print("ResourceCenterModel:GetNeededPackResNames(filename) --- ")
  self.data.neededPackResFileNames = {}
  local customModel = CustomModelMgr:getCustomModel(RES_MODEL_CLASS, filename)
  if not customModel then
    local actorModelData = CustomModelMgr:findCustomActorModelData(RES_MODEL_CLASS, filename)
    if actorModelData then
      local num = CustomModelMgr:getCustomActorSubModelNum(actorModelData)
      if 0 < num then
        for i = 1, num do
          local models_num = CustomModelMgr:getCustomActorSubModelCostomModelNum(actorModelData, i - 1)
          for k = 1, models_num do
            local subModelFileName = CustomModelMgr:getCustomActorSubModelCostomModelNameByIndex(actorModelData, i - 1, k - 1)
            if type(subModelFileName) == "string" and subModelFileName ~= "" then
              local iteminfo = {name = subModelFileName, type = 0}
              table.insert(self.data.neededPackResFileNames, iteminfo)
            end
          end
        end
      end
      local iteminfo = {name = filename, type = 1}
      table.insert(self.data.neededPackResFileNames, iteminfo)
    else
      local fullyCustomModel = FullyCustomModelMgr:findFullyCustomModel(RES_MODEL_CLASS, filename, true)
      if fullyCustomModel then
        local fullyType = fullyCustomModel:getModelType()
        local cmFileNum = fullyCustomModel:getBoneDataNum()
        if 0 < cmFileNum then
          for i = 1, cmFileNum do
            local boneUserData = fullyCustomModel:getBoneDataByIndex(i - 1)
            self:GetFullyBoneModels(boneUserData)
          end
        end
        if fullyType == FULLY_PACKING_CUSTOM_MODEL then
          local iteminfo = {name = filename, type = 3}
          table.insert(self.data.neededPackResFileNames, iteminfo)
        else
          local iteminfo = {name = filename, type = 2}
          table.insert(self.data.neededPackResFileNames, iteminfo)
        end
      else
        local importCustomModel = ImportCustomModelMgr:findImportCustomModel(RES_MODEL_CLASS, filename)
        if importCustomModel then
          local importType = importCustomModel:getModelType()
          local iteminfo = {name = filename, type = 4}
          table.insert(self.data.neededPackResFileNames, iteminfo)
        end
      end
    end
  else
    local iteminfo = {name = filename, type = 0}
    table.insert(self.data.neededPackResFileNames, iteminfo)
  end
  self.data.selectFilenName = filename
  return self.data.neededPackResFileNames
end

function ResourceCenterModel:CopyNeededUploadFilesToTmpFolder(path, filename)
  print("ResourceCenterModel:CopyNeededUploadFilesToTmpFolder(path,filename)", path, filename)
  local num = #self.data.neededPackResFileNames
  if num == 0 then
    print("not have select customModels!!!")
    return
  end
  local tmpFolderName = path .. "/" .. filename .. "/"
  local retDir = path .. "/" .. filename
  if not gFunc_isStdioDirExist(tmpFolderName) then
    gFunc_makeStdioDir(tmpFolderName)
    local info = {select_file_name = filename, tmpDir = tmpFolderName}
    table.insert(self.data.tmpFolderNames, info)
  end
  for i = 1, num do
    local neededUploadFileInfo = self.data.neededPackResFileNames[i]
    local suffixFolder, suffix = self:GetSrcSubFolderBySuffix(neededUploadFileInfo)
    local src_copy_path = path .. "/" .. neededUploadFileInfo.name .. suffix
    if suffixFolder ~= "" then
      src_copy_path = path .. "/" .. suffixFolder .. "/" .. neededUploadFileInfo.name .. suffix
    end
    local dest_copy_path = tmpFolderName .. neededUploadFileInfo.name .. suffix
    local ret = ResourceCenter:copyNeededUploadFileToTempFolder(src_copy_path, dest_copy_path)
    if not ret then
      Log("copy occurs error,file src_copy_path:" .. src_copy_path)
      Log("copy occurs error,dest_copy_path:" .. dest_copy_path)
    end
    if suffixFolder == "import" then
      local src_copy_pathsub = path .. "/" .. suffixFolder .. "/" .. neededUploadFileInfo.name .. ".zip"
      local dest_copy_pathsub = tmpFolderName .. neededUploadFileInfo.name .. ".zip"
      ret = ResourceCenter:copyNeededUploadFileToTempFolder(src_copy_pathsub, dest_copy_pathsub)
      if not ret then
        Log("copy occurs error,file src_copy_pathsub:" .. src_copy_pathsub)
        Log("copy occurs error,dest_copy_pathsub:" .. dest_copy_pathsub)
      end
    end
  end
  return retDir
end

function ResourceCenterModel:GetSrcSubFolderBySuffix(neededUploadFileInfo)
  if 3 == neededUploadFileInfo.type then
    return "fully/packing", ".pfcm"
  elseif 2 == neededUploadFileInfo.type then
    return "fully", ".fcm"
  elseif 1 == neededUploadFileInfo.type then
    return "actormodelmf", ".mf"
  elseif 0 == neededUploadFileInfo.type then
    return "", ".cm"
  elseif 4 == neededUploadFileInfo.type then
    return "import", ".icm"
  end
end

function ResourceCenterModel:RemoveTmpFolderByFileName(filename)
  local num = #self.data.tmpFolderNames
  for i = 1, num do
    local tdir = self.data.tmpFolderNames[i]
    if tdir.select_file_name == filename and gFunc_isStdioDirExist(tdir.tmpDir) then
      gFunc_deleteStdioDir(tdir.tmpDir)
      return
    end
  end
end

function ResourceCenterModel:GetResFileType(fileName)
  local suffixs = {
    ".fcm",
    ".mf",
    ".cm",
    ".pfcm",
    ".icm"
  }
  local dotPos = string.find(fileName, "%.[^%.]*$")
  local suffix = string.sub(fileName, dotPos)
  for key, value in pairs(suffixs) do
    if suffix == value then
      return key
    end
  end
end

function ResourceCenterModel:GetNoPathFileName(filename)
  local suffixs = {
    ".fcm",
    ".mf",
    ".cm",
    ".pfcm",
    ".icm"
  }
  local dotPos = string.find(filename, "%.[^%.]*$")
  local suffix = string.sub(filename, dotPos)
  for key, value in pairs(suffixs) do
    if suffix == value then
      filename = string.reverse(filename)
      local ssPos = string.find(filename, "/", 1)
      local newfilename = string.sub(filename, 1, ssPos - 1)
      newfilename = string.reverse(newfilename)
      local pathnosuffixfilename = string.sub(newfilename, 1, string.find(newfilename, value, 1) - 1)
      return newfilename, pathnosuffixfilename
    end
  end
  return ""
end

function ResourceCenterModel:GetNetUploadDataByResID(resId)
  print("ResourceCenterModel:GetNetUploadDataByResID( resId ) -- ", resId, self.data.netUploadedResIdList)
  for i, v in ipairs(self.data.netUploadedResIdList) do
    if tostring(resId) == tostring(v.id) then
      return v
    end
  end
  return nil
end

function ResourceCenterModel:ParseNetUploadedResListData(netResListData)
  self.data.netUploadedResIdList = {}
  self.data.curUseStorageSpace = 0
  self.data.totalStorageSpace = 0
  self.data.totalUploadedResCount = 0
  self.data.curUploadedResCount = 0
  if not netResListData then
    return
  end
  GetInst("ResourceDataManager"):ClearAllUploadedStatusToCanStatus()
  local num = #netResListData
  for i = 1, num do
    local item = netResListData[i]
    if item.size then
      self:AddToStorageSpace(item.size)
    end
    item.id = tostring(AccountManager:getUin()) .. "_" .. item.id
    table.insert(self.data.netUploadedResIdList, item)
    local menuType = PUBLIC_LIB
    local resId = item.id
    local resType = item.type
    local fileName = ResourceCenter:getResNameByResId(menuType, resId)
    if fileName == "" or not ResourceCenter:checkUploadedResLocalStatus(menuType, fileName, resType) then
      ResourceCenter:addServerRecordResToLocal(menuType, 0, resId, fileName, resType)
    end
    if item.use then
      GetInst("ResourceDataManager"):SetResourceStatusEx(resId, PUBLISHED_STATUS)
    else
      GetInst("ResourceDataManager"):SetResourceStatusEx(resId, UPLOADED_STATUS)
    end
    if item.ban and not self.loadBanResList[item.id] then
      self.loadBanResList[item.id] = true
      table.insert(self.data.banResList, item.id)
    end
  end
  self.data.curUploadedResCount = #self.data.netUploadedResIdList
end

function ResourceCenterModel:AddUploadedResToList(uploadedItem)
  local num = #self.data.netUploadedResIdList
  for i = 1, num do
    if self.data.netUploadedResIdList[i].id == uploadedItem.id then
      return
    end
  end
  table.insert(self.data.netUploadedResIdList, uploadedItem)
end

function ResourceCenterModel:RemoveUploadedResToList(resId)
  local remove_index = 0
  local num = #self.data.netUploadedResIdList
  for i = 1, num do
    if self.data.netUploadedResIdList[i].id == resId then
      remove_index = i
      break
    end
  end
  if remove_index ~= 0 then
    table.remove(self.data.netUploadedResIdList, remove_index)
  end
end

function ResourceCenterModel:GetAUploadedRes(resId)
  local num = #self.data.netUploadedResIdList
  for i = 1, num do
    if self.data.netUploadedResIdList[i].id == resId then
      return self.data.netUploadedResIdList[i]
    end
  end
end

function ResourceCenterModel:GetUploadedResSize(resId)
  local num = #self.data.netUploadedResIdList
  for i = 1, num do
    if self.data.netUploadedResIdList[i].id == resId then
      return self.data.netUploadedResIdList[i].size
    end
  end
  return 0
end

function ResourceCenterModel:IsAUploadedRes(resId)
  local num = #self.data.netUploadedResIdList
  for i = 1, num do
    if self.data.netUploadedResIdList[i].id == resId then
      return true
    end
  end
  return false
end

function ResourceCenterModel:AddToStorageSpace(size)
  self.data.curUseStorageSpace = self.data.curUseStorageSpace + size
end

function ResourceCenterModel:SubtractFromStorageSpace(size)
  if size > self.data.curUseStorageSpace then
    self.data.curUseStorageSpace = 0
  else
    self.data.curUseStorageSpace = self.data.curUseStorageSpace - size
  end
end

function ResourceCenterModel:GetCurUserStorageSpace()
  return self.data.curUseStorageSpace
end

function ResourceCenterModel:SetTotalStorageSpace(total)
  self.data.totalStorageSpace = total
end

function ResourceCenterModel:GetTotalStorageSpace()
  return self.data.totalStorageSpace or 0
end

function ResourceCenterModel:SetTotalUploadedResCount(total)
  total = total or 0
  self.data.totalUploadedResCount = total
end

function ResourceCenterModel:GetTotalUploadedResCount(total)
  return self.data.totalUploadedResCount or 0
end

function ResourceCenterModel:AddUploadedResCount()
  if GetInst("ResourceDataManager"):EnableUploadMaxLimit() then
    if self.data.curUploadedResCount < self.data.totalUploadedResCount then
      self.data.curUploadedResCount = self.data.curUploadedResCount + 1
    end
  else
    self.data.curUploadedResCount = self.data.curUploadedResCount + 1
  end
end

function ResourceCenterModel:RemoveUploadedResCount()
  if self.data.curUploadedResCount > 0 then
    self.data.curUploadedResCount = self.data.curUploadedResCount - 1
  end
end

function ResourceCenterModel:GetUploadedResCount()
  return self.data.curUploadedResCount
end

function ResourceCenterModel:SetDownloadGoodsBanResList(list)
  if self.data.banResList and next(self.data.banResList) == nil then
    self.data.banResList = list
  elseif self.data.banResList and next(self.data.banResList) then
    for _, v in ipairs(list) do
      if v and not self.loadBanResList[v] then
        table.insert(self.data.banResList, v)
      end
    end
  end
end

function ResourceCenterModel:IsInBanResList(resId)
  for i = 1, #self.data.banResList do
    if self.data.banResList[i] == resId then
      return true
    end
  end
  return false
end

function ResourceCenterModel:AddToBanResList(resId)
  if #self.data.banResList > 0 and not self:IsInBanResList(resId) then
    table.insert(self.data.banResList, resId)
  end
end
