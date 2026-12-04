local ResourceCenterCustomPicMgrCtrl = Class("ResourceCenterCustomPicMgrCtrl", ClassList.UIBaseCtrl)

function ResourceCenterCustomPicMgrCtrl:Create(param)
  return ClassList.ResourceCenterCustomPicMgrCtrl.new(param)
end

function ResourceCenterCustomPicMgrCtrl:Init(param)
  self.parent_define = param.define
end

function ResourceCenterCustomPicMgrCtrl:Refresh()
  GetInst("ResourceService"):reqPullUploadedResList()
  local rcCtrl = GetInst("UIManager"):GetCtrl("ResourceCenter")
  if rcCtrl and self.model then
    local menuType = rcCtrl:GetMenuType()
    self.model.define.resClass = menuType
  end
  self:ParseNetUploadedResListData()
end

function ResourceCenterCustomPicMgrCtrl:Reset()
  self.model:Reset()
end

function ResourceCenterCustomPicMgrCtrl:RefreshUI()
  local list = self.model:GetPicList()
  local mode = self.model:GetMode()
  local mulSelect = self.model:GetMulSelectPic()
  self.model:SetDefaultSelect()
  local selectedInfo = self.model:GetSelectPicInfo()
  self.view:RefreshUI(list, selectedInfo)
  local foldersTable = self.model:GetReourcesTable()
  local folderIndex = self.model:GetFolderIndex()
  self.view:RefreshFolderTitle(foldersTable, folderIndex)
  self.view:RefreshManageState(mode, list)
  self.view:RefreshOperateFrame(mode, mulSelect)
end

function ResourceCenterCustomPicMgrCtrl:OnUploadPic()
  local transData = {
    folderIndex = self.model:GetFolderIndex() - 1,
    resClass = self.model.define.resClass
  }
  GetInst("ResourceDataManager"):SelectUploadPicFile(function(...)
    self:OnPickPicture(...)
  end, transData)
end

function ResourceCenterCustomPicMgrCtrl:OnUploadPicForPicSelector(resClass, folderIndex)
  local transData = {
    folderIndex = folderIndex,
    resClass = resClass,
    fromPicSelector = true,
    firstClassType = SceneEditorResourceDef.firstClassType.pic
  }
  UGCGetInst("UGCMapResourceImport"):ImportNewResource(transData)
end

function ResourceCenterCustomPicMgrCtrl:OnUploadPicForVisualCodePicSelector(resClass, folderIndex)
  local transData = {
    folderIndex = folderIndex,
    resClass = resClass,
    fromVisualCodePicSelector = true,
    firstClassType = SceneEditorResourceDef.firstClassType.pic
  }
  UGCGetInst("UGCMapResourceImport"):ImportNewResource(transData)
end

function ResourceCenterCustomPicMgrCtrl:OnPickPicture(ret, userData, callBack)
  if 0 == ret then
    ShowGameTips(GetS(16172))
    GetInst("ResourceCenterCustomPicMgrInterface"):StandReportEventWithParam("Import", "click")
    local libraryId = RES_MODEL_CLASS + 1
    local isMapLib = false
    if userData and userData.transData and userData.transData.resClass then
      libraryId = userData.transData.resClass + 1
      if userData.transData.resClass == MAP_LIB then
        isMapLib = true
      end
    end
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.reload_resource_data, {
      libraryId = libraryId,
      page = 3,
      firstClassify = 13
    })
    if isMapLib then
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.reload_resource_data, {
        libraryId = RES_MODEL_CLASS + 1,
        page = 3,
        firstClassify = 13
      })
    end
    self:RefreshUI()
  elseif 1 == ret or 5 == ret or 7 == ret or 8 == ret then
    GetInst("UIManager"):Open("ResourceCenterUploadFailed", {})
  elseif 3 == ret then
  elseif 4 == ret then
  elseif 6 == ret then
    local fromPicSelector = false
    local fromVisualCodePicSelector = false
    if userData.transData then
      fromPicSelector = userData.transData.fromPicSelector
      fromVisualCodePicSelector = userData.transData.fromVisualCodePicSelector
    end
    GetInst("UIManager"):Open("ResourceCenterAddPic", {
      opType = "add",
      fromPicSelector = fromPicSelector,
      fromVisualCodePicSelector = fromVisualCodePicSelector,
      callback = function(name)
        callBack(name, userData)
      end,
      name = self.model:GetDefaultName()
    })
  end
end

function ResourceCenterCustomPicMgrCtrl:OnGridSelect()
  local idx = this:GetParentFrame():GetClientID()
  local mode = self.model:GetMode()
  local list = self.model:GetPicList()
  if mode == 1 then
  else
    idx = idx + 1
    if list[idx] then
      self.model:MulSelectPic(list[idx].id, idx)
      local mulSelect = self.model:GetMulSelectPic()
      self.view:RefreshOperateFrame(mode, mulSelect)
      self:RefreshUI()
    end
  end
end

function ResourceCenterCustomPicMgrCtrl:OnGridClick()
  local idx = this:GetClientID()
  local mode = self.model:GetMode()
  local list = self.model:GetPicList()
  if mode == 1 then
    if 0 < idx then
      if list[idx] then
        self.model:SelectPic(list[idx].id)
        self:RefreshUI()
      end
    else
      self:OnUploadPic()
    end
  else
    idx = idx + 1
    if list[idx] then
      self.model:MulSelectPic(list[idx].id, idx)
      local mulSelect = self.model:GetMulSelectPic()
      self.view:RefreshOperateFrame(mode, mulSelect)
      self:RefreshUI()
    end
  end
end

function ResourceCenterCustomPicMgrCtrl:SelectFolder(idxFolder)
  self.model:SetFolderIndex(idxFolder)
  self:RefreshUI()
end

function ResourceCenterCustomPicMgrCtrl:ManageBtnClicked()
  GetInst("ResourceCenterCustomPicMgrInterface"):StandReportEventWithParam("Manage", "click")
  self.model:SetMode(2)
  self:RefreshUI()
end

function ResourceCenterCustomPicMgrCtrl:AllBtnClicked()
  GetInst("ResourceCenterCustomPicMgrInterface"):StandReportEventWithParam("SelectAll", "click")
  self.model:MulSelectAllPic()
  self:RefreshUI()
end

function ResourceCenterCustomPicMgrCtrl:CancelBtnClicked()
  GetInst("ResourceCenterCustomPicMgrInterface"):StandReportEventWithParam("Cancel", "click")
  self:CancelSelect()
end

function ResourceCenterCustomPicMgrCtrl:CancelSelect()
  self.model:SetMode(1)
  self.model:ClearMulSelectPic()
  self:RefreshUI()
end

function ResourceCenterCustomPicMgrCtrl:MoveBtnClicked()
  GetInst("UIManager"):Open("ResourceCenterSelectFolder", {
    textTitle = GetS(3799),
    restype = CUSTOM_PIC_TYPE,
    uitype = ResourceCenterSelectFolderUIType.SelectFolder,
    targetType = self.model.define.resClass,
    callback = function(data)
      self:OnResourceCenterSelectFolderCallBack(data)
    end,
    isCustomPic = true
  })
end

function ResourceCenterCustomPicMgrCtrl:OnResourceCenterSelectFolderCallBack(data, isDeleted)
  local transData = {}
  local filterData = {}
  local restype = CUSTOM_PIC_TYPE
  local fromType = self.model.define.resClass
  local fromIndex = self.model:GetFolderIndex() - 1
  local folderData = self.model:GetFolderData()
  if fromType == data.targetType and fromIndex == data.targetIndex then
    self:CancelSelect()
    return
  end
  local selected_resources = self.model:GetMulSelectPic()
  for key, value in pairs(selected_resources) do
    local fileIndex = value - 1
    local status = folderData:getResourceLocalStatus(fileIndex)
    local filename = folderData:getModelName(fileIndex)
    local resid = folderData:getNetIdentifier(fileIndex)
    local downuin = folderData:getDownloadUin(fileIndex)
    local tempFolderIndex, tempFileIndex = self:FindFolderIndexByType(data.targetType, restype, filename)
    if 0 <= tempFolderIndex and tempFolderIndex ~= data.targetIndex then
      local t_data = {
        menuType = data.targetType,
        folderIndex = tempFolderIndex,
        fileIndex = tempFileIndex,
        fileName = filename,
        resType = restype,
        resStatus = status,
        resId = resid,
        resdownuin = downuin
      }
      table.insert(transData, t_data)
      table.insert(filterData, t_data)
    else
      table.insert(transData, {
        menuType = fromType,
        folderIndex = fromIndex,
        fileIndex = fileIndex,
        fileName = filename,
        resType = restype,
        resStatus = status,
        resdownuin = downuin,
        resId = resid
      })
    end
  end
  if #transData < 1 then
    self:CancelSelect()
    return
  end
  
  local function move_attention_callback()
    self:OnResourceCenterMoveFileCallBack({
      resType = restype,
      resourceData = transData,
      targetType = data.targetType,
      targetIndex = data.targetIndex,
      isDeleted = isDeleted
    })
  end
  
  if 0 < #filterData then
    local targetFolderData = ResourceCenter:getClassInfo(data.targetType, data.targetIndex, restype)
    GetInst("UIManager"):Open("ResourceCenterMoveFile", {
      uitype = ResourceCenterMoveFileUIType.MoveFile,
      resType = restype,
      resourceData = filterData,
      targetType = data.targetType,
      targetIndex = data.targetIndex,
      targetName = targetFolderData.classname,
      callback = function()
        move_attention_callback()
      end
    })
    self:CancelSelect()
  else
    move_attention_callback()
  end
end

function ResourceCenterCustomPicMgrCtrl:FindFolderIndexByType(resClass, resType, fileName)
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

function ResourceCenterCustomPicMgrCtrl:OnResourceCenterMoveFileCallBack(data)
  local resourceData = data.resourceData
  local targetType = data.targetType
  local targetIndex = data.targetIndex
  local resType = data.resType
  if targetType == RES_MODEL_CLASS and 0 < #resourceData and resourceData[1].menuType == MAP_MODEL_CLASS and resType == CUSTOM_MODEL_TYPE and not GetInst("ResourceDataManager"):CanAddResIntoPublicRes(#resourceData) then
    ShowGameTips(GetS(16153), 3)
    return
  end
  local tabtmp = {}
  for i, v in ipairs(resourceData) do
    print("ResourceCenterCtrl:OnResourceCenterMoveFileCallBack( data ) -- ", v)
    local result = ResourceCenter:moveResToClass(v.menuType, targetType, v.folderIndex, targetIndex, v.fileName, resType)
  end
  GetInst("ResourceCenterCustomPicMgrInterface"):StandReportEventWithParam("Move", "click")
  self:CancelSelect()
  self.model:ReloadReourcesTable(false, targetType)
  self:RefreshResList()
  if data.isDeleted then
    self:OnSureDeleteFolder()
  end
end

function ResourceCenterCustomPicMgrCtrl:DelPicBtnClicked()
  local transData = {}
  local restype = CUSTOM_PIC_TYPE
  local fromType = self.model.define.resClass
  local fromIndex = self.model:GetFolderIndex() - 1
  local folderData = self.model:GetFolderData()
  local selected_resources = self.model:GetMulSelectPic()
  for key, value in pairs(selected_resources) do
    local fileIndex = value - 1
    local status = folderData:getResourceLocalStatus(fileIndex)
    local resid = folderData:getNetIdentifier(fileIndex)
    local fileName = folderData:getModelName(fileIndex)
    table.insert(transData, {
      menuType = fromType,
      folderIndex = fromIndex,
      fileIndex = fileIndex,
      fileName = fileName,
      resType = restype,
      resStatus = status,
      resId = resid
    })
  end
  
  local function delete_callback()
    local list = self.model:GetMulSelectPic()
    local idlist = {}
    for key, value in pairs(list) do
      table.insert(idlist, key)
    end
    local folderIndex = self.model:GetFolderIndex()
    if next(idlist) and folderIndex then
      if self.define then
      end
      GetInst("ResourceDataManager"):DeleteCustomPicList(self.model.define.resClass, idlist, folderIndex, self.OnDeletePicEnd)
    end
  end
  
  if 0 < #transData then
    GetInst("UIManager"):Open("ResourceCenterMoveFile", {
      uitype = ResourceCenterMoveFileUIType.DeleteFile,
      resourceData = transData,
      callback = function()
        delete_callback()
      end
    })
  end
end

function ResourceCenterCustomPicMgrCtrl:OnDeletePicEnd()
  GetInst("ResourceCenterCustomPicMgrInterface"):StandReportEventWithParam("Delete", "click")
  local ctrl = GetInst("UIManager"):GetCtrl("ResourceCenterCustomPicMgr")
  ctrl:CancelSelect()
  ctrl.model:ReloadReourcesTable()
  ctrl:RefreshResList()
end

function ResourceCenterCustomPicMgrCtrl:DelFolderBtnClicked()
  self:DelBtnClicked()
end

function ResourceCenterCustomPicMgrCtrl:DelBtnClicked()
  local ntype = RES_MODEL_CLASS
  local nlabel = CUSTOM_PIC_TYPE
  local data = self.model:GetFolderData()
  if not data then
    return
  end
  if AccountManager:getMultiPlayer() > 0 then
    ShowGameTips(GetS(3945), 3)
    return
  end
  if 1 == self.model:GetFolderIndex() then
    ShowGameTips(GetS(3913), 3)
    return
  end
  local stringId = 3916
  if 0 < data:getModelNum() then
    stringId = 3943
  end
  MessageBox(5, GetS(stringId), function(btn)
    if btn == "left" then
      if data:getModelNum() > 0 then
        self:AutoMove()
      else
        self:OnSureDeleteFolder()
      end
      GetInst("ResourceCenterCustomPicMgrInterface"):StandReportEventWithParam("DeleteFloder", "click")
    end
  end)
end

function ResourceCenterCustomPicMgrCtrl:AutoMove()
  self.model:MulSelectAllPic()
  local data = {}
  data.targetType = RES_MODEL_CLASS
  data.targetIndex = 0
  self:OnResourceCenterSelectFolderCallBack(data, true)
end

function ResourceCenterCustomPicMgrCtrl:OnSureDeleteFolder()
  local ntype = self.model.define.resClass
  local nlabel = CUSTOM_PIC_TYPE
  local data = self.model:GetFolderData()
  if not data then
    return
  end
  if ResourceCenter:delClass(ntype, data.classindex, nlabel) then
    GetInst("UIManager"):GetCtrl("ResourceCenter").model:ReloadFoldersTable()
    GetInst("UIManager"):GetCtrl("ResourceCenter").view:ReloadFolderList()
    GetInst("UIManager"):GetCtrl("ResourceCenter"):SelectFolder(1)
  end
end

function ResourceCenterCustomPicMgrCtrl:ResourceListUpdateCellInfo(tableView, index)
  local info = {}
  info.list = self.model:GetPicList()
  info.select = self.model:GetSelectPicInfo()
  info.mode = self.model:GetMode()
  info.mulSelect = self.model:GetMulSelectPic()
  return self.view:UpdateCellInfo(tableView, index, info)
end

function ResourceCenterCustomPicMgrCtrl:ResourceListGetCellCount(tableView)
  local list = self.model:GetPicList()
  local mode = self.model:GetMode()
  local gridNum = 0
  if 0 < #list then
    if mode == 1 then
      gridNum = #list + 1
    else
      gridNum = #list
    end
  end
  return gridNum
end

function ResourceCenterCustomPicMgrCtrl:ResourceListGetCellSize(tableView, index)
  local colidx = index % 8
  return 12 + colidx * 90, 12, 78, 78
end

function ResourceCenterCustomPicMgrCtrl:ResourceListRecycleCell(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function ResourceCenterCustomPicMgrCtrl:ParseNetUploadedResListData()
  local state = GetInst("ResourceService"):getPullState()
  local listData = GetInst("ResourceService"):getCustomPicUploadedList()
  local totalSize = GetInst("ResourceService"):getCustomPicUploadSizeLimit()
  print("[ResourceCenterCustomPicMgrCtrl:ParseNetUploadedResListData]", state)
  self.model:ParseNetUploadedResListData(state == 1 and listData or nil, state == 1 and totalSize or 0)
end

function ResourceCenterCustomPicMgrCtrl:RefreshResList()
  self:RefreshUI()
  local foldersNum = ResourceCenter:getResClassNum(self.model.define.resClass, self.model.define.resType)
  for idx = 1, foldersNum do
    local folderIndex = idx
    local num = self:PublicGetFileNumByFolderIndex(folderIndex)
    local ui_filesTip = getglobal("ResourceCenterLabMenuListFoldersFrameFolder" .. tostring(folderIndex) .. "ResourceNum")
    if ui_filesTip then
      local str = GetS(16131, num)
      ui_filesTip:SetText(str)
    end
    local ui_icon = getglobal("ResourceCenterLabMenuListFoldersFrameFolder" .. tostring(folderIndex) .. "Icon")
    if ui_icon then
      if 0 < num then
        ui_icon:SetBlendAlpha(1)
        local folderData = self.model:GetFolderDataByIndex(folderIndex)
        if folderData and folderData.getModelName then
          local filename = folderData:getModelName(0)
          ResourceCenterSetResIcon(self.model.define.resClass, ui_icon, filename, CUSTOM_PIC_TYPE)
        end
      else
        ui_icon:SetBlendAlpha(0.5)
        ui_icon:SetTextureHuiresXml("ui/mobile/texture2/common_icon.xml")
        ui_icon:SetTexUV("icon_folder")
      end
    end
  end
  GetInst("UIManager"):GetCtrl("ResourceCenter"):RefreshUploadResourceTips()
end

function ResourceCenterCustomPicMgrCtrl:RefreshForPicSelectorAdd()
  self:CancelSelect()
  self.model:ReloadReourcesTable(false, MAP_LIB)
  self:RefreshResList()
end

function ResourceCenterCustomPicMgrCtrl:RefreshForUGCResourceLibMove(targetType)
  self.model:ReloadReourcesTable(false, targetType)
  self:RefreshResList()
end

function ResourceCenterCustomPicMgrCtrl:PublicGetFileNumByFolderIndex(folderIndex)
  return self.model:GetFileNumByFolderIndex(folderIndex)
end

function ResourceCenterCustomPicMgrCtrl:PublicGetUploadTipsData()
  local totalSize = 0
  local totalNum = 0
  local uploadSize = 0
  local uploadNum = 0
  if GetInst("ResourceService") then
    if GetInst("ResourceService").getCustomPicUploadSizeLimit then
      totalSize = GetInst("ResourceService"):getCustomPicUploadSizeLimit()
    end
    if GetInst("ResourceService").getCustomPicUploadMaxLimit then
      totalNum = GetInst("ResourceService"):getCustomPicUploadMaxLimit()
    end
  end
  uploadSize = self.model:GetStorageSpace()
  uploadNum = self.model:GetUploadedResCount()
  return uploadSize, totalSize, uploadNum, totalNum, uploadNum, totalNum
end

function ResourceCenterCustomPicMgrCtrl:ReloadReourcesTable(loadAll, targetType)
  self.model:ReloadReourcesTable(loadlAll, targetType)
end
