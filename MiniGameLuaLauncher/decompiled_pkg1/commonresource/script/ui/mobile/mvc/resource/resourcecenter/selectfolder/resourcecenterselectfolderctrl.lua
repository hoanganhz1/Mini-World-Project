local ResourceCenterSelectFolderCtrl = Class("ResourceCenterSelectFolderCtrl", ClassList.UIBaseCtrl)

function ResourceCenterSelectFolderCtrl:Create(param)
  return ClassList.ResourceCenterSelectFolderCtrl.new(param)
end

function ResourceCenterSelectFolderCtrl:Init(param)
  self.define.menuTypes = {MAP_MODEL_CLASS, RES_MODEL_CLASS}
  self.define.menuTitles = {
    GetS(16100),
    GetS(16101)
  }
  self.define.current_menu = 1
  self.define.resourceType = CUSTOM_MODEL_TYPE
  self.define.current_label = 1
  self.define.current_folder = 1
  self.define.foldersTable = {}
  self.define.current_show_resources = {}
  self.define.filter_show_resources = {}
  self.define.selected_resources = {}
  self.define.selected_resources_filenames = {}
  self.define.resource_select_limit = 10
  self.define.isInModelMap = false
  self.define.loadingLock = false
end

function ResourceCenterSelectFolderCtrl:Start()
end

function ResourceCenterSelectFolderCtrl:Refresh(isNeed)
  self.define.current_menu = 1
  self.define.filter_show_resources = {}
  self.define.loadingLock = false
  self.define.incomingParam = self.model:GetIncomingParam()
  self.model:InitMenuData()
  if not isNeed then
    self.model:InitSelectData()
  end
  if self.define.incomingParam.targetType then
    for i, v in ipairs(self.define.menuTypes) do
      if v == self.define.incomingParam.targetType then
        self:SelectMenu(i)
        break
      end
    end
  else
    self:SelectMenu(1)
  end
  self.view:InitMenuList()
  self.view:InitTitle()
  self.view:InitTips()
end

function ResourceCenterSelectFolderCtrl:Reset()
end

function ResourceCenterSelectFolderCtrl:HandleEvent()
  local eventData = GameEventQue:getCurEvent()
  local eventName = arg1
end

function ResourceCenterSelectFolderCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
end

function ResourceCenterSelectFolderCtrl:MenuClicked()
  local id = this:GetClientID()
  if id == self.define.current_menu then
    return
  end
  if id == 2 and self.define.incomingParam.targetType == MAP_MODEL_CLASS and self:IsTemplateMap() then
    ShowGameTips(GetS(301320), 3)
    return
  end
  self:SelectMenu(id)
end

function ResourceCenterSelectFolderCtrl:IsTemplateMap()
  local owid
  if WorldMgr and WorldMgr.getFromWorldID then
    owid = WorldMgr:getFromWorldID()
  end
  if owid then
    local wdesc = AccountManager:findWorldDesc(owid)
    if wdesc and (wdesc.gwid > 0 or 0 < wdesc.pwid) and wdesc.TempType == 1 then
      return true
    end
  end
  return false
end

function ResourceCenterSelectFolderCtrl:FolderClicked()
  local idx = this:GetClientID()
  if idx + 1 ~= self.define.current_folder then
    self:SelectFolder(idx + 1)
  end
end

function ResourceCenterSelectFolderCtrl:FolderSelectClicked()
  local idx = this:GetClientID()
  if idx + 1 ~= self.define.current_folder then
    self:SelectFolder(idx + 1)
  end
  if self.define.incomingParam.uitype == ResourceCenterSelectFolderUIType.SelectResource then
    self:SelectFolderAllResource()
  end
end

function ResourceCenterSelectFolderCtrl:SelectFolderAllResource()
  local menuType = self.define.menuTypes[self.define.current_menu]
  local leftCount = self.define.resource_select_limit - self.view:GetSelectedResourceCount()
  local data = self.define.foldersTable[self.define.current_folder]
  if self.define.current_show_resources and #self.define.current_show_resources > 0 then
    local hasSelect = self.view:IsFolderResourceSelected(self.define.current_folder)
    if hasSelect then
      for i, v in ipairs(self.define.current_show_resources) do
        local filename = data:getModelName(v)
        if filename ~= "" then
          self.define.selected_resources_filenames[filename] = nil
        end
      end
    elseif 0 < leftCount then
      for i, v in ipairs(self.define.current_show_resources) do
        local status = data:getResourceLocalStatus(v)
        local filename = data:getModelName(v)
        local resId = data:getNetIdentifier(v)
        if status == UPLOADED_STATUS and not IsResourceInBanResList(resId) and filename ~= "" and not self.define.selected_resources_filenames[filename] and ResourceCenter:checkUploadedResLocalStatus(menuType, filename, self.define.resourceType) then
          self.define.selected_resources_filenames[filename] = 1
          leftCount = leftCount - 1
          if leftCount <= 0 then
            ShowGameTips(GetS(16253), 3)
            break
          end
        end
      end
    else
      ShowGameTips(GetS(16253), 3)
    end
    self.view:UpdateResourcesSelectedState()
  end
end

function ResourceCenterSelectFolderCtrl:UploadComplete(ret, transData, info)
  self.define.loadingLock = false
  HideNoTransparentLoadLoop()
  if not ret or type(ret) ~= "table" or ret.ret ~= 0 then
    ShowGameTips(GetS(16123), 3)
  else
    local resId = tostring(AccountManager:getUin()) .. "_" .. ret.id
    local res_size = ret.size
    info.size = res_size or 0
    local folderData = ResourceCenter:getClassInfo(transData.menuType, transData.folderIndex, transData.resType)
    if folderData then
      folderData:setResourceLocalStatus(transData.fileIndex, UPLOADED_STATUS)
      GetInst("ResourceDataManager"):SetResourceStatus(transData.folderIndex, transData.fileName, UPLOADED_STATUS, transData.resType)
      GetInst("ResourceDataManager"):SetResourceID(transData.folderIndex, transData.fileName, resId, transData.resType)
      self.model:RemoveTmpFolderByFileName(transData.fileName)
    end
    if self.define.resource_select_limit > self.view:GetSelectedResourceCount() then
      self.define.selected_resources_filenames[transData.fileName] = 1
    else
      ShowGameTips(GetS(16253), 3)
    end
    self:Refresh(true)
  end
end

function ResourceCenterSelectFolderCtrl:MoveOneModelResToTotal(data)
  local resourceData = data.resourceData
  local targetType = data.targetType
  local targetIndex = data.targetIndex
  local resType = data.resType
  if targetType == RES_MODEL_CLASS and resourceData and resourceData.menuType == MAP_MODEL_CLASS then
    if resType == CUSTOM_MODEL_TYPE and not GetInst("ResourceDataManager"):CanAddResIntoPublicRes(1) then
      ShowGameTips(GetS(16153), 3)
      return
    elseif resType == ANIMATION_TYPE then
      local currentCount, totalCount = ARMotionCapture:GetMotionFileCount(), GetInst("ResourceDataManager"):GetAnimationLocalFileLimit()
      if totalCount < currentCount + 1 then
        ShowGameTips(GetS(16153), 3)
        return
      end
    end
  end
  local result = false
  if not self.define.isInModelMap or targetType ~= RES_MODEL_CLASS or not IsResourceInOriginal(resourceData.menuType, resourceData.resType, resourceData.fileName, 0) then
    result = ResourceCenter:moveResToClass(resourceData.menuType, targetType, resourceData.folderIndex, targetIndex, resourceData.fileName, resType)
  else
  end
  local curCustomItemNum = CustomModelMgr:getCustomItemNum()
  local curCostomActorNum = CustomModelMgr:getCustomActorModelNum(MAP_MODEL_CLASS)
  if IsRoomOwner() then
    CustomModelMgr:checkSyncCustomModelData(curCustomItemNum, curCostomActorNum)
    ResourceCenter:syncClassInfoToClient(0)
  end
  if result then
    data.resourceData.menuType = RES_MODEL_CLASS
    local tempFolderIndex, tempFileIndex = self:FindFolderIndexByType(data.resourceData.menuType, CUSTOM_MODEL_TYPE, resourceData.fileName)
    data.resourceData.folderIndex = tempFolderIndex
    data.resourceData.fileIndex = tempFileIndex
    self:UploadOneModelRes(data)
  end
end

function ResourceCenterSelectFolderCtrl:UploadOneModelRes(data)
  local resourceData = data.resourceData
  local fileName = resourceData.fileName
  local status = resourceData.resStatus
  local transData = {}
  if status == CAN_UPLOAD_STATUS and fileName ~= "" and not IsResourceInUploadQueue(fileName) and ResourceCenter:checkUploadedResLocalStatus(resourceData.menuType, fileName, resourceData.resType) then
    if ResourceCenter:hasCustFlag(PUBLIC_LIB, fileName) then
      table.insert(transData, {
        menuType = resourceData.menuType,
        folderIndex = resourceData.folderIndex,
        fileIndex = resourceData.fileIndex,
        fileName = fileName,
        resType = resourceData.resType,
        resStatus = status
      })
    else
    end
  elseif status == CANNOT_UPLOAD_STATUS then
    ShowGameTips(GetS(16134), 3)
  end
  local centerCtr = GetInst("UIManager"):GetCtrl("ResourceCenter")
  if centerCtr and centerCtr.GetCurUploadResourceCount and centerCtr.GetUploadResourceLimitCount and GetInst("ResourceDataManager"):EnableUploadMaxLimit() and centerCtr:GetCurUploadResourceCount(CUSTOM_MODEL_TYPE) >= centerCtr:GetUploadResourceLimitCount(CUSTOM_MODEL_TYPE) then
    return
  end
  local taskData = transData[1]
  threadpool:work(function(...)
    local needUpLoadFileName = taskData.fileName
    if CanNotBePublishedImportModel(needUpLoadFileName) then
      return
    end
    self.model:GetNeededPackResNames(needUpLoadFileName)
    local needUploadFilesDir = self.model:CopyNeededUploadFilesToTmpFolder("data/custommodel", needUpLoadFileName)
    GetInst("ResourceService"):ReqPreUploadCdnUrl(needUploadFilesDir, taskData)
  end)
end

function ResourceCenterSelectFolderCtrl:FindFolderIndexByType(resClass, resType, fileName)
  local index = -1
  local foldersNum = ResourceCenter:getResClassNum(resClass, resType)
  for i = 1, foldersNum do
    local folderData = ResourceCenter:getClassInfo(resClass, i - 1, resType)
    for j = 1, folderData:getModelNum() do
      if fileName == folderData:getModelName(j - 1) then
        return i - 1, j - 1
      end
    end
  end
  return index
end

function ResourceCenterSelectFolderCtrl:MoveOneModelResAndUpload(data)
  local targetType = self.define.menuTypes[self.define.current_menu]
  if targetType == MAP_MODEL_CLASS then
    MessageBox(5, GetS(20141), function(btn)
      if btn == "left" then
        local ctrl = GetInst("UIManager"):GetCtrl("ResourceCenterSelectFolder")
        if ctrl and ctrl.MoveOneModelResToTotal then
          ShowNoTransparentLoadLoop()
          self.define.loadingLock = true
          ctrl:MoveOneModelResToTotal(data)
          threadpool:work(function()
            threadpool:wait(5)
            if self.define.loadingLock then
              HideNoTransparentLoadLoop()
              self.define.loadingLock = false
            end
          end)
        end
      end
    end, nil, nil, nil, true)
  else
    MessageBox(5, GetS(20140), function(btn)
      if btn == "left" then
        local ctrl = GetInst("UIManager"):GetCtrl("ResourceCenterSelectFolder")
        if ctrl and ctrl.UploadOneModelRes then
          ShowNoTransparentLoadLoop()
          self.define.loadingLock = true
          ctrl:UploadOneModelRes(data)
          threadpool:work(function()
            threadpool:wait(5)
            if self.define.loadingLock then
              HideNoTransparentLoadLoop()
              self.define.loadingLock = false
            end
          end)
        end
      end
    end, nil, nil, nil, true)
  end
end

function ResourceCenterSelectFolderCtrl:GridSelectClicked()
  if self.define.incomingParam.uitype == ResourceCenterSelectFolderUIType.SelectResource then
    local idx = this:GetClientID()
    local index = self.define.current_show_resources[idx + 1]
    local data = self.define.foldersTable[self.define.current_folder]
    local status = data:getResourceLocalStatus(index)
    if status ~= UPLOADED_STATUS then
      return
    end
    local resId = data:getNetIdentifier(index)
    if IsResourceInBanResList(resId) then
      ShowGameTips(GetS(16359), 3)
      return
    end
    local fileName = data:getModelName(index)
    if CanNotBePublishedImportModel(fileName) then
      return
    end
    self:SelectGrid(index)
  end
end

function ResourceCenterSelectFolderCtrl:GridClicked()
  if self.define.incomingParam.uitype == ResourceCenterSelectFolderUIType.SelectResource then
    local idx = this:GetClientID()
    local index = self.define.current_show_resources[idx + 1]
    local data = self.define.foldersTable[self.define.current_folder]
    local status = data:getResourceLocalStatus(index)
    local filename = data:getModelName(index)
    local resId = data:getNetIdentifier(index)
    local downuin = data:getDownloadUin(index)
    local menuType = self.define.menuTypes[self.define.current_menu]
    print("ResourceCenterSelectFolderCtrl:GridClicked():--", idx, status, filename)
    if status == UPLOADED_STATUS then
      if IsResourceInBanResList(resId) then
        ShowGameTips(GetS(16359), 3)
      elseif CanNotBePublishedImportModel(filename) then
        return
      elseif filename ~= "" and ResourceCenter:checkUploadedResLocalStatus(menuType, filename, self.define.resourceType) then
        self:SelectGrid(index)
      else
        ShowGameTips(GetS(16136), 3)
      end
    elseif status == PUBLISHED_STATUS then
      if filename ~= "" and ResourceCenter:checkUploadedResLocalStatus(menuType, filename, self.define.resourceType) then
        ShowGameTips(GetS(16133), 3)
      else
        ShowGameTips(GetS(16136), 3)
      end
    elseif status == CAN_UPLOAD_STATUS then
      local restype = CUSTOM_MODEL_TYPE
      local tempFolderIndex, tempFileIndex = self:FindFolderIndexByType(menuType, restype, filename)
      local transData = {
        menuType = menuType,
        folderIndex = tempFolderIndex,
        fileIndex = tempFileIndex,
        fileName = filename,
        resType = restype,
        resStatus = status,
        resId = resId,
        resdownuin = downuin
      }
      self:MoveOneModelResAndUpload({
        resType = restype,
        resourceData = transData,
        targetType = RES_MODEL_CLASS,
        targetIndex = 0
      })
    elseif status == CANNOT_UPLOAD_STATUS then
      ShowGameTips(GetS(16134), 3)
    elseif status == DOWNLOAD_STATUS then
      ShowGameTips(GetS(16135), 3)
    end
  end
end

function ResourceCenterSelectFolderCtrl:SelectGrid(index)
  print("ResourceCenterSelectFolderCtrl:SelectGrid(index)---", index)
  print(self.define.selected_resources_filenames)
  local data = self.define.foldersTable[self.define.current_folder]
  local filename = data:getModelName(index)
  if self.define.selected_resources_filenames[filename] then
    self.define.selected_resources_filenames[filename] = nil
  else
    if self.define.resource_select_limit <= self.view:GetSelectedResourceCount() then
      ShowGameTips(GetS(16253), 3)
      return
    end
    self.define.selected_resources_filenames[filename] = 1
  end
  self.view:UpdateResourcesSelectedState()
end

function ResourceCenterSelectFolderCtrl:ConfirmBtnClicked()
  if self.define.incomingParam.uitype == ResourceCenterSelectFolderUIType.SelectFolder then
    if self.define.incomingParam.callback then
      self.define.incomingParam.callback({
        targetType = self.define.menuTypes[self.define.current_menu],
        targetIndex = self.define.current_folder - 1
      })
    end
  elseif self.define.incomingParam.uitype == ResourceCenterSelectFolderUIType.SelectResource then
    local resTable = {}
    local menuType = self.define.menuTypes[self.define.current_menu]
    for i, v in ipairs(self.define.foldersTable) do
      for j = 1, v:getModelNum() do
        local status = v:getResourceLocalStatus(j - 1)
        local resId = v:getNetIdentifier(j - 1)
        local fileName = v:getModelName(j - 1)
        if status == UPLOADED_STATUS and fileName ~= "" and self.define.selected_resources_filenames[fileName] and not CanNotBePublishedImportModel(fileName) then
          table.insert(resTable, resId)
        end
      end
    end
    if self.define.incomingParam.callback then
      self.define.incomingParam.callback(resTable)
    end
  end
  self:CloseBtnClicked()
end

function ResourceCenterSelectFolderCtrl:SelectMenu(index)
  self.define.current_menu = index or 1
  self.view:ShowMenu(self.define.current_menu)
  self.model:ReloadFoldersTable()
  self.view:ReloadFolderList()
  self:SelectFolder(1)
end

function ResourceCenterSelectFolderCtrl:SelectFolder(index)
  self.define.current_folder = index or 1
  if self.define.current_folder > #self.define.foldersTable then
    self.define.current_folder = 1
  end
  self.view:UpdateFolderBtnChecked()
  self.model:ReloadCurrentReourcesTable()
  self.view:ReloadResourceList()
end

function ResourceCenterSelectFolderCtrl:FolderListUpdateCellInfo(tableView, index)
  local cell, uiidx = tableView:dequeueCell(0)
  if not cell then
    cell = UIFrameMgr:CreateFrameByTemplate("Frame", "ResourceCenterSelectFolderFolder" .. uiidx, "ResourceCenterSelectFolderFolderBtnTemplate", "ResourceCenterSelectFolderFolderBox")
    cell:Show()
  else
    cell:Show()
  end
  self.view:UpdateFolderBtn(cell, index + 1)
  return cell
end

function ResourceCenterSelectFolderCtrl:FolderListGetCellCount(tableView)
  local foldersNum = #self.define.foldersTable
  print("ResourceCenterSelectFolderCtrl:FolderListGetCellCount(tableView) -- ", foldersNum)
  return foldersNum
end

function ResourceCenterSelectFolderCtrl:FolderListGetCellSize(tableView, index)
  return 0, 10, 320, 96
end

function ResourceCenterSelectFolderCtrl:FolderListRecycleCell(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function ResourceCenterSelectFolderCtrl:ResourceListUpdateCellInfo(tableView, index)
  local cell, uiidx = tableView:dequeueCell(0)
  if not cell then
    cell = UIFrameMgr:CreateFrameByTemplate("Frame", "ResourceCenterSelectFolderResource" .. uiidx, "ResourceCenterSelectFolderGridTemplate", "ResourceCenterSelectFolderResourceBox")
    cell:Show()
  else
    cell:Show()
  end
  self.view:UpdateGrid(cell, index + 1)
  return cell
end

function ResourceCenterSelectFolderCtrl:ResourceListGetCellCount(tableView)
  local gridNum = #self.define.current_show_resources
  return gridNum
end

function ResourceCenterSelectFolderCtrl:ResourceListGetCellSize(tableView, index)
  local colidx = index % 5
  return 9 + colidx * 85, 7, 78, 78
end

function ResourceCenterSelectFolderCtrl:ResourceListRecycleCell(tableView, cell)
  if cell then
    cell:Hide()
  end
end
