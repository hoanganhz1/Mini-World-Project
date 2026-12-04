local UIEditorModelManager = Class("UIEditorModelManager")
local instance

function UIEditorModelManager:GetInst()
  if instance == nil then
    instance = ClassList.UIEditorModelManager.instance()
  end
  return instance
end

function UIEditorModelManager:Init()
  self:Reset()
end

function UIEditorModelManager:Reset()
  self.data = {}
  self.data.owid = nil
  self.data.currentOpenUiid = nil
  self.data.record = {}
  self.data.num = {}
  self:clearUp()
  return self
end

function UIEditorModelManager:clearUp()
  self.data.record[UIEditorDef.UIEDITOR_LIB_TYPE.EDITOR] = {}
  self.data.record[UIEditorDef.UIEDITOR_LIB_TYPE.MAP] = {}
  self.data.record[UIEditorDef.UIEDITOR_LIB_TYPE.TOTAL] = {}
  self.data.record[UIEditorDef.UIEDITOR_LIB_TYPE.TEMPLATE] = {}
  self.data.record[UIEditorDef.UIEDITOR_LIB_TYPE.OFFICIAL] = {}
  self.data.LastSizeChangeMode = 1
end

function UIEditorModelManager:LoadResUIProject()
  if UIProjectLibMgr:EnterLibrary(AccountManager:getUin(), UILIB_ENTRYTYPE_RES, 0) then
    self:initTotalLibrary()
    self:initTemplateLibrary()
    self:initOfficialLibrary()
  end
end

function UIEditorModelManager:LoadMapProject(owid)
  self:clearLibrary(UIEditorDef.UIEDITOR_LIB_TYPE.MAP)
  self.data.record[UIEditorDef.UIEDITOR_LIB_TYPE.MAP] = {}
  self.data.owid = owid
  local uin = AccountManager:getUin()
  if uin == 0 then
    MiniLog("UIEditorModelManager:LoadMapProject no uin")
    return
  end
  MiniLog("[UIEditorModelManager:LoadMapProject] uin,owid=", uin, owid)
  if owid then
    if AccountManager:getMultiPlayer() == 2 then
      local room = AccountManager:getCurHostRoom()
      if room and room.owneruin and room.map_type then
        local fromowid = tonumber(room.map_type)
        UIProjectLibMgr:RemoteRoomEnterLibrary(uin, room.owneruin, owid, fromowid)
      else
        local fromowid = owid
        if CurrentCloudRoomFromowid then
          fromowid = CurrentCloudRoomFromowid
        end
        UIProjectLibMgr:RemoteRoomEnterLibrary(uin, 0, owid, fromowid)
      end
      self:initRoomLibrary()
    else
      UIProjectLibMgr:EnterLibrary(uin, UILIB_ENTRYTYPE_MAP, owid)
      self:initMapLibrary()
      GetInst("UIEditorPicSelectorMgr"):resetData()
    end
  end
end

function UIEditorModelManager:ReleaseMapProject()
  MiniLog("UIEditorModelManager:ReleaseMapProject")
  UIProjectLibMgr:ReleaseLib(UILIBTYPE_MAP)
  UIProjectLibMgr:ReleaseLib(UILIBTYPE_ROOM)
end

function UIEditorModelManager:initData(owid)
  self:clearUp()
  self.data.owid = owid
  local uin = AccountManager:getUin()
  if uin == 0 then
    print("UIEditorModelManager:initData no uin")
    return
  end
  MiniLog("[UIEditorModelManager:initData] uin,owid=", uin, owid)
  if owid then
    if AccountManager:getMultiPlayer() == 2 then
      local room = AccountManager:getCurHostRoom()
      if room and room.owneruin and room.map_type then
        local fromowid = tonumber(room.map_type)
        UIProjectLibMgr:RemoteRoomEnterLibrary(uin, room.owneruin, owid, fromowid)
      else
        local fromowid = owid
        if CurrentCloudRoomFromowid then
          fromowid = CurrentCloudRoomFromowid
        end
        UIProjectLibMgr:RemoteRoomEnterLibrary(uin, 0, owid, fromowid)
      end
      self:initRoomLibrary()
    else
      UIProjectLibMgr:EnterLibrary(uin, UILIB_ENTRYTYPE_MAP, owid)
      self:initMapLibrary()
      self:initTemplateLibrary()
      GetInst("UIEditorPicSelectorMgr"):resetData()
    end
  else
    UIProjectLibMgr:EnterLibrary(uin, UILIB_ENTRYTYPE_RES, 0)
  end
  self:initTotalLibrary()
  self:initOfficialLibrary()
  return self
end

function UIEditorModelManager:clearLibrary(recordType)
  for index, editorModel in ipairs(self.data.record[recordType] or {}) do
    editorModel:clearData()
  end
end

function UIEditorModelManager:initLibrary(recordType, CPlusType)
  self:clearLibrary(recordType)
  self.data.record[recordType] = {}
  self.data.num[recordType] = 1
  local map = UIProjectLibMgr:GetLibByType(CPlusType)
  local num = UIProjectLibMgr:GetProjectCount(CPlusType)
  for i = 1, num do
    local tempProject = UIProjectLibMgr:GetProjcetByIndex(CPlusType, i)
    if tempProject then
      local tmpModel = ClassList.UIEditorModel.new({noDepth = true, index = i})
      tmpModel:fillModelFromUIProject(tempProject, self.data.owid)
      table.insert(self.data.record[recordType], tmpModel)
      self:checkProjectName(recordType, tempProject:GetName())
    else
      print("get uiproject from map library!")
    end
  end
  local cfg = {
    [UILIBTYPE_RES] = "UILIBTYPE_RES",
    [UILIBTYPE_MAP] = "UILIBTYPE_MAP",
    [UILIBTYPE_ROOM] = "UILIBTYPE_ROOM",
    [UILIBTYPE_TEMP_OFFICIAL] = "UILIBTYPE_TEMP_OFFICIAL",
    [UILIBTYPE_TEMP_USER] = "UILIBTYPE_TEMP_USER"
  }
  MiniLog("UIEditorModelManager:initLibrary,count,nameIndex:", cfg[CPlusType] or "nil", #self.data.record[recordType], num, self.data.num[recordType])
end

function UIEditorModelManager:initMapLibrary()
  self:initLibrary(UIEditorDef.UIEDITOR_LIB_TYPE.MAP, UILIBTYPE_MAP)
end

function UIEditorModelManager:initRoomLibrary()
  self:initLibrary(UIEditorDef.UIEDITOR_LIB_TYPE.MAP, UILIBTYPE_ROOM)
end

function UIEditorModelManager:initTotalLibrary()
  self:initLibrary(UIEditorDef.UIEDITOR_LIB_TYPE.TOTAL, UILIBTYPE_RES)
end

function UIEditorModelManager:initTemplateLibrary()
  self:initLibrary(UIEditorDef.UIEDITOR_LIB_TYPE.TEMPLATE, UILIBTYPE_TEMP_USER)
end

function UIEditorModelManager:initOfficialLibrary()
  self:initLibrary(UIEditorDef.UIEDITOR_LIB_TYPE.OFFICIAL, UILIBTYPE_TEMP_OFFICIAL)
end

function UIEditorModelManager:getIndexFromName(recordType, name)
  if not name or name == "" then
    return 1
  end
  local ret = 1
  local checkStr = self:getNormalName(recordType)
  local pos = string.find(name, checkStr)
  if pos then
    ret = tonumber(string.sub(name, pos + string.len(checkStr))) or ret
    return ret
  end
  return ret
end

function UIEditorModelManager:getNormalName(recordType)
  local proName = UIEditorDef.newUIprojectName
  if recordType == UIEditorDef.UIEDITOR_LIB_TYPE.TEMPLATE then
    proName = "\230\168\161\231\137\136"
  end
  return proName
end

function UIEditorModelManager:getNewUIProjectName(recordType, isUsed)
  local proName = self:getNormalName(recordType)
  local ret = proName .. self.data.num[recordType]
  if isUsed then
    self.data.num[recordType] = self.data.num[recordType] + 1
  end
  return ret
end

function UIEditorModelManager:checkProjectName(recordType, name)
  if name then
    local index = self:getIndexFromName(recordType, name)
    if index >= self.data.num[recordType] then
      self.data.num[recordType] = index + 1
    end
  end
end

function UIEditorModelManager:getNewTemplateNormalName(isOfficial)
  return self:getNewUIProjectName(isOfficial and UIEditorDef.UIEDITOR_LIB_TYPE.OFFICIAL or UIEditorDef.UIEDITOR_LIB_TYPE.TEMPLATE)
end

function UIEditorModelManager:fillModelFromCPlusEditManager(isNew)
  local pUIProject = UIEditorMgr:GetEditingProject()
  if isNew then
    pUIProject:SetName(self:getNewUIProjectName(UIEditorDef.UIEDITOR_LIB_TYPE.MAP, true))
  end
  self.data.currentOpenUiid = pUIProject:GetId()
  local tmpModel = ClassList.UIEditorModel.new()
  tmpModel:fillModelFromUIProject(pUIProject, self.data.owid, isNew)
  table.insert(self.data.record[UIEditorDef.UIEDITOR_LIB_TYPE.EDITOR], tmpModel)
  return tmpModel:getUiid()
end

function UIEditorModelManager:addDataModel(libType)
  if AccountManager:getCurWorldDesc() and AccountManager:getCurWorldDesc().realowneruin ~= AccountManager:getUin() then
    return nil
  end
  local flg = UIEditorMgr:OpenProject(HANDLE_MODE_NEW, self:luaLibType2CPluse(libType), 111)
  if not flg then
    return nil
  end
  return self:fillModelFromCPlusEditManager(true)
end

function UIEditorModelManager:LoadOfficial(id)
  local newProject = UIEditorMgr:LoadProject(self:luaLibType2CPluse(UIEditorDef.UIEDITOR_LIB_TYPE.OFFICIAL), UIEditorDef.TEMPLATE_OFFICIAL_PATH .. id)
  local tmpModel = ClassList.UIEditorModel.new({
    noDepth = true,
    index = #self.data.record[UIEditorDef.UIEDITOR_LIB_TYPE.OFFICIAL]
  })
  tmpModel:fillModelFromUIProject(newProject, self.data.owid)
  table.insert(self.data.record[UIEditorDef.UIEDITOR_LIB_TYPE.OFFICIAL], tmpModel)
end

function UIEditorModelManager:addNewTemplateProject(name, pDevUINode, isOfficial)
  local recordType = UIEditorDef.UIEDITOR_LIB_TYPE.TEMPLATE
  if isOfficial then
    recordType = UIEditorDef.UIEDITOR_LIB_TYPE.OFFICIAL
  end
  if not self.data.num[recordType] then
    self.data.num[recordType] = 1
  end
  name = name or self:getNewTemplateNormalName()
  self:checkProjectName(recordType, name)
  local CPlusType = self:luaLibType2CPluse(recordType)
  local newProject = UIEditorMgr:CreateProjectByNode(CPlusType, pDevUINode, name)
  if newProject then
    print("Added new templatelibrary id:", newProject:GetId())
    local tmpModel = ClassList.UIEditorModel.new({
      noDepth = true,
      index = #self.data.record[recordType]
    })
    tmpModel:fillModelFromUIProject(newProject, self.data.owid)
    table.insert(self.data.record[recordType], tmpModel)
    if recordType == UIEditorDef.UIEDITOR_LIB_TYPE.OFFICIAL then
      GetInst("VisualCodeDataManager"):SaveUIAllBlockTmp(tmpModel.data.uiid, recordType)
      local srcPath = UIEditorDef.TEMPLATE_OFFICIAL_PATH .. tmpModel.data.uiid
      local desPath = UIEditorDef.TEMPLATE_OFFICIAL_PATH .. tmpModel.data.uiid .. ".zip"
      if CSOWorld.zipStdioDir2File and gFunc_isStdioFileExist(srcPath) then
        CSOWorld:zipStdioDir2File(srcPath, desPath)
      end
      gFunc_deleteStdioDir(srcPath)
    else
    end
    return tmpModel, recordType
  end
end

function UIEditorModelManager:saveEditorProject()
  if self.data.currentOpenUiid then
    UIEditorMgr:SaveProject()
  end
end

function UIEditorModelManager:AsyncSaveEditorProject()
  if self.data.currentOpenUiid then
    if UIEditorMgr.AsyncSaveProject then
      UIEditorMgr:AsyncSaveProject()
    else
      UIEditorMgr:SaveProject()
    end
  end
end

function UIEditorModelManager:closeEditorProject()
  threadpool:work(function()
    while true do
      threadpool:wait(0.02)
      if not UIEditorMgr.GetIsSaving or not UIEditorMgr:GetIsSaving() then
        UIEditorMgr:CloseProject()
        self.data.currentOpenUiid = nil
        self:clearLibrary(UIEditorDef.UIEDITOR_LIB_TYPE.EDITOR)
        self.data.record[UIEditorDef.UIEDITOR_LIB_TYPE.EDITOR] = {}
        break
      end
    end
  end)
end

function UIEditorModelManager:delDataModel(libType, uiid)
  local _, idx = self:getDataModel(libType, uiid)
  if -1 < idx then
    self.data.record[libType][idx]:clearData()
    table.remove(self.data.record[libType], idx)
  end
  UIProjectLibMgr:DeleteProject(self:luaLibType2CPluse(libType), uiid)
end

function UIEditorModelManager:getDataModel(libType, uiid)
  if not uiid then
    return self.data.record[libType]
  end
  for index, model in ipairs(self.data.record[libType]) do
    if model:getUiid() == uiid then
      return model, index
    end
  end
  return nil, -1
end

function UIEditorModelManager:openModel(libType, uiid)
  if libType ~= UIEditorDef.UIEDITOR_LIB_TYPE.MAP then
    assert(false, "\230\128\142\228\188\154\230\148\185\229\156\176\229\155\190\229\186\147\228\187\165\229\164\150\231\154\132\229\186\147\229\145\162" .. (libType or "nil"))
  end
  local flg = UIEditorMgr:OpenProject(HANDLE_MODE_OPEN, self:luaLibType2CPluse(libType), uiid)
  if not flg then
    return nil
  end
  return self:fillModelFromCPlusEditManager()
end

function UIEditorModelManager:addEditorModel()
  return self:addDataModel(UIEditorDef.UIEDITOR_LIB_TYPE.MAP)
end

function UIEditorModelManager:getMapModel(uiid)
  return self:getDataModel(UIEditorDef.UIEDITOR_LIB_TYPE.MAP, uiid)
end

function UIEditorModelManager:getTotalModel(uiid)
  return self:getDataModel(UIEditorDef.UIEDITOR_LIB_TYPE.TOTAL, uiid)
end

function UIEditorModelManager:getEditorModel(uiid)
  return self:getDataModel(UIEditorDef.UIEDITOR_LIB_TYPE.EDITOR, uiid)
end

function UIEditorModelManager:getTemplateModel(uiid)
  return self:getDataModel(UIEditorDef.UIEDITOR_LIB_TYPE.TEMPLATE, uiid)
end

function UIEditorModelManager:getOfficialModel(uiid)
  return self:getDataModel(UIEditorDef.UIEDITOR_LIB_TYPE.OFFICIAL, uiid)
end

function UIEditorModelManager:openMapModel(uiid)
  return self:openModel(UIEditorDef.UIEDITOR_LIB_TYPE.MAP, uiid)
end

function UIEditorModelManager:delMapModel(uiid)
  self:delDataModel(UIEditorDef.UIEDITOR_LIB_TYPE.MAP, uiid)
end

function UIEditorModelManager:delTotalModel(uiid)
  self:delDataModel(UIEditorDef.UIEDITOR_LIB_TYPE.TOTAL, uiid)
end

function UIEditorModelManager:delTemplateModel(uiid)
  self:delDataModel(UIEditorDef.UIEDITOR_LIB_TYPE.TEMPLATE, uiid)
end

function UIEditorModelManager:delOfficialModel(uiid)
  self:delDataModel(UIEditorDef.UIEDITOR_LIB_TYPE.OFFICIAL, uiid)
end

function UIEditorModelManager:changeProjectName(uiid, name, recordType)
  local lib = self.data.record[recordType]
  for _, tmpModel in ipairs(lib) do
    if tmpModel:getUiid() == uiid then
      tmpModel:setProjectName(name)
      tmpModel:saveProject()
      self:checkProjectName(recordType, name)
      return
    end
  end
end

function UIEditorModelManager:changeUIName(uiid, name, isTotal)
  local recordType = isTotal and UIEditorDef.UIEDITOR_LIB_TYPE.TOTAL or UIEditorDef.UIEDITOR_LIB_TYPE.MAP
  self:changeProjectName(uiid, name, recordType)
end

function UIEditorModelManager:changeTempName(uiid, name)
  self:changeProjectName(uiid, name, UIEditorDef.UIEDITOR_LIB_TYPE.TEMPLATE)
end

function UIEditorModelManager:getCurOpenUiid()
  return self.data.currentOpenUiid
end

function UIEditorModelManager:getCurOpenModel()
  return self:getEditorModel(self:getCurOpenUiid())
end

function UIEditorModelManager:luaLibType2CPluse(libType)
  local cfg = {
    [UIEditorDef.UIEDITOR_LIB_TYPE.MAP] = UILIBTYPE_MAP,
    [UIEditorDef.UIEDITOR_LIB_TYPE.TOTAL] = UILIBTYPE_RES,
    [UIEditorDef.UIEDITOR_LIB_TYPE.TEMPLATE] = UILIBTYPE_TEMP_USER,
    [UIEditorDef.UIEDITOR_LIB_TYPE.OFFICIAL] = UILIBTYPE_TEMP_OFFICIAL
  }
  return cfg[libType]
end

function UIEditorModelManager:copyMapToTotal(uiid)
  local ret = UIProjectLibMgr:CopyProjectBetweenLib(UILIBTYPE_RES, UILIBTYPE_MAP, uiid)
  if ret then
    local project = UIProjectLibMgr:GetProjcet(UILIBTYPE_RES, uiid)
    if project then
      local path = project:GetPath()
      local srcdir = path .. "/visualcode/actor/coustomui_coustomuiid_" .. uiid .. "_type_2"
      local files = self:SearchAllFile(srcdir)
      self:PackVarlibAndBordCast(srcdir, files)
    end
  end
  return ret
end

function UIEditorModelManager:copyTotalToMap(uiid)
  local ret = UIProjectLibMgr:CopyProjectBetweenLib(UILIBTYPE_MAP, UILIBTYPE_RES, uiid)
  if ret then
    local project = UIProjectLibMgr:GetProjcet(UILIBTYPE_MAP, uiid)
    if project then
      local path = project:GetPath()
      local srcdir = path .. "/visualcode/actor/coustomui_coustomuiid_" .. uiid .. "_type_2"
      local files = self:SearchAllFile(srcdir)
      self:UnPackVarlibAndBordCast(srcdir, files)
    end
  end
  return ret
end

function UIEditorModelManager:copyProject(libType, uiid)
  local model = self:getDataModel(libType, uiid)
  if not model then
    return nil
  end
  local newName = model:getName() .. "_copy"
  local ret = UIProjectLibMgr:CopyProject(self:luaLibType2CPluse(libType), uiid, newName)
  if ret then
    local vcdirname = "coustomui_coustomuiid_" .. ret:GetId() .. "_type_2"
    ObjCloneFlag = true
    CopyPluginDeveloperForPlugin(uiid, ret:GetId(), "coustomui")
    ObjCloneFlag = false
    GetInst("VisualCodeInfoManager"):AddActor(vcdirname)
  end
  return ret
end

function UIEditorModelManager:findModelFromTotalByMapUUid(uiid)
  if not uiid then
    return
  end
  local mapModel = self:getDataModel(UIEditorDef.UIEDITOR_LIB_TYPE.MAP, uiid)
  if not mapModel then
    return
  end
  for index, totalModel in ipairs(self.data.record[UIEditorDef.UIEDITOR_LIB_TYPE.TOTAL]) do
    if mapModel:getUiid() == totalModel:getUiid() then
      return totalModel, index
    end
  end
  return nil
end

function UIEditorModelManager:findModelFromMapByTotalUUid(uiid)
  if not uiid then
    return
  end
  local totalModel = self:getDataModel(UIEditorDef.UIEDITOR_LIB_TYPE.TOTAL, uiid)
  if not totalModel then
    return
  end
  for index, mapModel in ipairs(self.data.record[UIEditorDef.UIEDITOR_LIB_TYPE.MAP]) do
    if mapModel:getUiid() == totalModel:getUiid() then
      return mapModel, index
    end
  end
end

function UIEditorModelManager:modIsImportInMap(uiid, owid)
end

function UIEditorModelManager:RecordLastSizeChangeMode(index)
  self.data.LastSizeChangeMode = index
end

function UIEditorModelManager:GetLastSizeChangeMode()
  return self.data.LastSizeChangeMode
end

function UIEditorModelManager:FindNodeById(projectId, uiid)
  local project = UIProjectLibMgr:GetProjcet(UILIBTYPE_ROOM, projectId)
  project = project or UIProjectLibMgr:GetProjcet(UILIBTYPE_MAP, projectId)
  if project then
    return project:FindNodeById(uiid)
  end
end

function UIEditorModelManager:GetNodeType(projectId, uiid)
  local pDevNode = self:FindNodeById(projectId, uiid)
  if pDevNode then
    return pDevNode:GetControlType()
  end
  return UICOMPONENT_NULL
end

function UIEditorModelManager:SearchAllFile(rootpath)
  local allfileinfo = {}
  local outlist = ScriptSupportCtrl:findFromDir(rootpath)
  for i = #outlist, 1, -1 do
    local outinfo = outlist[i]
    if not outinfo.isdir then
      table.insert(allfileinfo, rootpath .. "/" .. outinfo.name)
    else
      local tpath = rootpath .. "/" .. outinfo.name
      local info = self:SearchAllFile(tpath)
      for s = 1, #info do
        table.insert(allfileinfo, info[s])
      end
    end
  end
  return allfileinfo
end

function UIEditorModelManager:OperateExtendParam(walkstrs, content, checkparam, replace)
  walkstrs = walkstrs or {}
  
  local function walkBlock(block)
    local nextBlock = block.nextBlock
    if nextBlock then
      walkBlock(nextBlock)
    end
    for i = 1, #checkparam do
      local vv = checkparam[i]
      local argk = block[vv.k]
      if argk and (argk == vv.v and i ~= 3 or i == 3 and vv.v[argk]) and block[vv.value] then
        if block[vv.value] then
          if not replace then
            walkstrs[block[vv.value]] = walkstrs[block[vv.value]] or {
              icount = 0,
              stype = i == 1 and vv.v or "varid"
            }
            walkstrs[block[vv.value]].icount = walkstrs[block[vv.value]].icount + 1
            break
          end
          if walkstrs[block[vv.value]] ~= nil then
            block[vv.value] = walkstrs[block[vv.value]]
          end
          break
        end
        if block.messages and block.messages[1] and block.messages[1].args and block.messages[1].args[2] and block.messages[1].args[2].innerBlock then
          if not replace then
            walkstrs[block.messages[1].args[2].innerBlock[vv.value]] = walkstrs[block.messages[1].args[2].innerBlock[vv.value]] or {
              icount = 0,
              stype = i == 1 and vv.v or "varid"
            }
            walkstrs[block.messages[1].args[2].innerBlock[vv.value]].icount = walkstrs[block.messages[1].args[2].innerBlock[vv.value]].icount + 1
            break
          end
          if walkstrs[block.messages[1].args[2].innerBlock[vv.value]] ~= nil then
            block.messages[1].args[2].innerBlock[vv.value] = walkstrs[block.messages[1].args[2].innerBlock[vv.value]]
          end
        end
        break
      end
    end
    local messages = block.messages
    if messages then
      for _, message in ipairs(messages) do
        local args = message.args
        if args then
          for _, arg in ipairs(args) do
            for i = 1, #checkparam do
              local vv = checkparam[i]
              local argk = arg[vv.k]
              if argk and (argk == vv.v and i ~= 3 or i == 3 and vv.v[argk]) and arg[vv.value] then
                if not replace then
                  walkstrs[arg[vv.value]] = walkstrs[arg[vv.value]] or {
                    icount = 0,
                    stype = i == 1 and vv.v or "varid"
                  }
                  walkstrs[arg[vv.value]].icount = walkstrs[arg[vv.value]].icount + 1
                  break
                end
                if walkstrs[arg[vv.value]] ~= nil then
                  arg[vv.value] = walkstrs[arg[vv.value]]
                end
                break
              end
            end
            if arg.innerBlock then
              walkBlock(arg.innerBlock)
            elseif arg.nextBlock then
              walkBlock(arg.nextBlock)
            end
          end
        end
      end
    end
  end
  
  local function parsetrigger(block, pos)
    if not block then
      return
    end
    for _, action in ipairs(block) do
      local block = action.block
      if block and block.messages then
        for _, message in ipairs(block.messages) do
          local args = message.args
          if args then
            for _, arg in ipairs(args) do
              for i = 1, #checkparam do
                local vv = checkparam[i]
                local argk = arg[vv.k]
                if argk and (argk == vv.v and i ~= 3 or i == 3 and vv.v[argk]) and arg[vv.value] then
                  if not replace then
                    walkstrs[arg[vv.value]] = walkstrs[arg[vv.value]] or {
                      icount = 0,
                      stype = i == 1 and vv.v or "varid"
                    }
                    walkstrs[arg[vv.value]].icount = walkstrs[arg[vv.value]].icount + 1
                    break
                  end
                  if walkstrs[arg[vv.value]] ~= nil then
                    arg[vv.value] = walkstrs[arg[vv.value]]
                  end
                  break
                end
              end
              if arg.innerBlock then
                walkBlock(arg.innerBlock)
              elseif arg.nextBlock then
                walkBlock(arg.nextBlock)
              end
            end
          end
        end
      end
    end
  end
  
  local topBlockDB = content.topBlockDB
  if topBlockDB then
    for k = 1, #topBlockDB do
      local blockDb = topBlockDB[k]
      if blockDb.type == "trigger_block" then
        if blockDb.children.action then
          parsetrigger(blockDb.children.action)
        end
        if blockDb.children.condition then
          parsetrigger(blockDb.children.condition)
        end
        if blockDb.children.event then
          parsetrigger(blockDb.children.event)
        end
      elseif blockDb.type == "EVENT" then
        walkBlock(blockDb)
      elseif blockDb.type == "function_def" then
        if blockDb.nextBlock then
          walkBlock(blockDb.nextBlock)
        end
      else
        walkBlock(blockDb)
      end
    end
  end
end

function UIEditorModelManager:PackVarlibAndBordCast(tpach, files)
  local customvar = {}
  local checkparam = {
    {
      k = "paramid",
      v = 1090,
      value = "value"
    },
    {
      k = "name",
      v = "CUSTOMMSGARG",
      value = "referId"
    },
    {
      k = "ID",
      v = {
        [50099] = 1,
        [50119] = 1,
        [50120] = 1,
        [50121] = 1,
        [50122] = 1,
        [50123] = 1,
        [50124] = 1,
        [50125] = 1,
        [50126] = 1,
        [50127] = 1,
        [50128] = 1,
        [50129] = 1,
        [50130] = 1,
        [50131] = 1,
        [50132] = 1,
        [50139] = 1,
        [50140] = 1,
        [50141] = 1,
        [50142] = 1,
        [50143] = 1,
        [50144] = 1,
        [50145] = 1,
        [50146] = 1,
        [50147] = 1,
        [50148] = 1,
        [50149] = 1,
        [50150] = 1,
        [50151] = 1
      },
      value = "value"
    }
  }
  for i = 1, #files do
    if not string.find(files[i], ".lua") then
      local json = GetInst("VCBlockMgr"):ReadFile(files[i])
      if not json or json == "" then
        return
      end
      local info = GetInst("UgcFileSystem"):Json2Table(json)
      self:OperateExtendParam(customvar, info, checkparam, false)
    end
  end
  local SSLibVar = SSMgrResource and SSMgrResource:GetVarLibIns()
  local pakets = {
    msginfo = {},
    varlib = {}
  }
  local bsave = false
  for k, v in pairs(customvar) do
    if type(v.stype) == "number" and v.stype == 1090 then
      local msginfo = GetInst("VCCustomMsgMgr"):GetMsgById(k)
      if msginfo then
        msginfo = copy_table(msginfo)
        bsave = true
        table.insert(pakets.msginfo, msginfo)
      end
    elseif v.stype == "varid" then
      local varData = SSLibVar and SSLibVar:GetConfigById(k)
      if varData then
        bsave = true
        table.insert(pakets.varlib, varData)
      end
    end
  end
  if bsave then
    local json = GetInst("UgcFileSystem"):Table2Json(pakets)
    if json and json ~= "" then
      GetInst("VCBlockMgr"):SaveFile(tpach .. "/extendparam.db", json)
    end
  end
end

function UIEditorModelManager:UnPackVarlibAndBordCast(tpach, files)
  local pakets
  local json = GetInst("VCBlockMgr"):ReadFile(tpach .. "/extendparam.db")
  if json and json ~= "" then
    pakets = GetInst("UgcFileSystem"):Json2Table(json)
  end
  local ReplaceInfo = {}
  if pakets then
    for i = 1, #pakets.msginfo do
      local olddef = copy_table(pakets.msginfo[i])
      if olddef.argList then
        for j = 1, #olddef.argList do
          olddef.argList[j].id = nil
        end
      end
      local newdef = GetInst("VCCustomMsgMgr"):CreateMsg(GetInst("VCCustomMsgMgr"):CreateMsgName(), olddef.argList, nil)
      if newdef then
        ReplaceInfo[olddef.id] = newdef.id
        if pakets.msginfo[i].argList then
          for j = 1, #pakets.msginfo[i].argList do
            if newdef.argList[j].id ~= pakets.msginfo[i].argList[j].id then
              ReplaceInfo[pakets.msginfo[i].argList[j].id] = newdef.argList[j].id
            end
          end
        end
      end
    end
    local SSLibVar = SSMgrResource and SSMgrResource:GetVarLibIns()
    if SSLibVar and pakets.varlib then
      for _, libvar in pairs(pakets.varlib) do
        local libvarid = SSLibVar:CalcNewLibvarid(libvar.scope, libvar.vartype)
        local name = libvar.name
        for n = 1, 10000 do
          if SSLibVar:CheckLibvarSameName(libvar.scope, libvar.vartype, name) then
            name = libvar.name .. tostring(n)
          else
            break
          end
        end
        local ret = SSLibVar:NewVar(libvar.scope, libvar.vartype, libvarid, name, libvar.def, libvar.iscloud)
        if ret then
          ReplaceInfo[libvar.id] = libvarid
        end
      end
    end
  end
  local wid = WorldMgr and WorldMgr:getFromWorldID() or 0
  local newuin = CurMainPlayer:getUin() or 0
  local checkparam = {
    {
      k = "paramid",
      v = 1090,
      value = "value"
    },
    {
      k = "name",
      v = "CUSTOMMSGARG",
      value = "referId"
    },
    {
      k = "ID",
      v = {
        [50099] = 1,
        [50119] = 1,
        [50120] = 1,
        [50121] = 1,
        [50122] = 1,
        [50123] = 1,
        [50124] = 1,
        [50125] = 1,
        [50126] = 1,
        [50127] = 1,
        [50128] = 1,
        [50129] = 1,
        [50130] = 1,
        [50131] = 1,
        [50132] = 1,
        [50139] = 1,
        [50140] = 1,
        [50141] = 1,
        [50142] = 1,
        [50143] = 1,
        [50144] = 1,
        [50145] = 1,
        [50146] = 1,
        [50147] = 1,
        [50148] = 1,
        [50149] = 1,
        [50150] = 1,
        [50151] = 1
      },
      value = "value"
    }
  }
  for i = 1, #files do
    if string.find(files[i], "extendparam.db") then
      GetInst("UgcFileSystem"):DeleteFile(files[i])
    elseif not string.find(files[i], ".lua") then
      local json = GetInst("VCBlockMgr"):ReadFile(files[i])
      if not json or json == "" then
        return
      end
      local info = GetInst("UgcFileSystem"):Json2Table(json)
      if next(ReplaceInfo) then
        self:OperateExtendParam(ReplaceInfo, info, checkparam, true)
      end
      if info.owid and (type(info.owid) == "string" or type(info.owid) == "number") then
        info.owid = wid
      end
      if info.uin and (type(info.uin) == "string" or type(info.uin) == "number") then
        info.uin = newuin
      end
      local json = GetInst("UgcFileSystem"):Table2Json(info)
      if json and json ~= "" then
        GetInst("VCBlockMgr"):SaveFile(files[i], json)
      end
    end
  end
end

function ReplaceUITextEleFilterString(uiproject)
  if uiproject then
    local jsonstr = uiproject:GetOriginstr()
    if jsonstr ~= "" then
      local tab = json2table(jsonstr)
      if tab and tab.rootnode and tab.rootnode.children then
        local replace = false
        for i = 1, #tab.rootnode.children do
          local node = tab.rootnode.children[i]
          if node.component_list then
            for a = 1, #node.component_list do
              local str
              if node.component_list[a].title ~= "" then
                str = ReplaceFilterString(node.component_list[a].title)
                node.component_list[a].title = str
                replace = true
              end
            end
          end
          if node.page_list then
            for s = 1, #node.page_list do
              if node.page_list[s] and node.page_list[s].gear6 and node.page_list[s].gear6.text and node.page_list[s].gear6.text ~= "" then
                replace = true
                node.page_list[s].gear6.text = ReplaceFilterString(node.page_list[s].gear6.text)
              end
            end
          end
        end
        if replace then
          local valuetab = jsonxxObject.toJsonxx(tab)
          return valuetab
        end
      end
    end
  end
  return nil
end
