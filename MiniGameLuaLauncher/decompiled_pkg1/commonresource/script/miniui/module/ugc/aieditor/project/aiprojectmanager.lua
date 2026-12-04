local AIProjectManager = ClassEx("AIProjectManager")
local instance

function AIProjectManager:GetInst()
  if instance == nil then
    instance = ClassList.AIProjectManager.instance()
  end
  return instance
end

function AIProjectManager:Init(param)
  self.uin = nil
  self.curLibdir = nil
  self.curProject = nil
  self.isOfficialDeveloper = false
  self.LibDB = {}
  self.State = {
    Inited = "inited",
    Logoned = "logoned",
    OpenedProj = "openedproj",
    ClosedProj = "ClosedProj",
    Logoffed = "logoffed"
  }
  self.curState = self.State.Inited
end

function AIProjectManager:LogOn(uin)
  if self.curState == self.State.Inited or self.curState == self.State.Logoffed then
    self.curState = self.State.Logoned
    self.uin = uin
    GetInst("AIUUIDManager"):LogOn(uin)
    return true
  end
  return false
end

function AIProjectManager:LogOff()
  self.curState = self.State.Logoffed
  self.uin = nil
  GetInst("AIUUIDManager"):LogOff()
end

function AIProjectManager:SetOfficialDeveloper(isOfficial)
  self.isOfficialDeveloper = isOfficial
end

function AIProjectManager:IsOfficialDeveloper()
  return self.isOfficialDeveloper
end

function AIProjectManager:PlugLib(libdir)
  MiniLog("AIProjectManager:PlugLib:", libdir)
  GetInst("AILibDBManager"):OpenLib(self.uin, libdir)
  local projectlib = self.LibDB[libdir]
  if not projectlib or #projectlib == 0 then
    if string.find(libdir, "customai_offical") then
      libdir = self:LoadOfficialProjectLib()
    end
    if libdir and libdir ~= "" then
      projectlib = self:LoadProjectLib(libdir)
    end
  end
  if 0 < #projectlib then
    self.LibDB[libdir] = projectlib
    self:SortLibProject(libdir, AIDefine.SortType.ModifyTime)
    return self.LibDB[libdir]
  end
  return nil
end

function AIProjectManager:UnPlugLib(libdir)
  MiniLog("AIProjectManager:UnPlugLib:", libdir)
  GetInst("AILibDBManager"):CloseLib()
  self.LibDB[libdir] = nil
end

function AIProjectManager:GetLib(libdir)
  return self.LibDB[libdir]
end

function AIProjectManager:SortLibProject(libdir, sorttype)
  if not self.LibDB[libdir] then
    return
  end
  
  local function comp(a, b)
    if sorttype == AIDefine.SortType.ModifyTime then
      return a.ModifyTime > b.ModifyTime
    elseif sorttype == AIDefine.SortType.CreateTime then
      return a.CreateIndex > b.CreateIndex
    end
    return false
  end
  
  table.sort(self.LibDB[libdir], comp)
end

function AIProjectManager:ChangeToOfficial(libdir)
  if not self.LibDB[libdir] then
    return false
  end
  for i = 1, #self.LibDB[libdir] do
    local project = self.LibDB[libdir][i]
    if project then
      project:SetClass(AIDefine.ProjectClass.Official)
      self:SaveProject(project)
    end
  end
  return true
end

function AIProjectManager:GetProjectCount(libdir)
  if not self.LibDB[libdir] then
    return 0
  end
  return #self.LibDB[libdir]
end

function AIProjectManager:GetProjectByIndex(libdir, index)
  if not self.LibDB[libdir] then
    return nil
  end
  return self.LibDB[libdir][index]
end

function AIProjectManager:GetProjectByUUID(libdir, uuid)
  if not self.LibDB[libdir] then
    return nil
  end
  local projectList = self.LibDB[libdir]
  if not projectList then
    return nil
  end
  for i = 1, #projectList do
    if projectList[i].uuid == uuid then
      return projectList[i]
    end
  end
  return nil
end

function AIProjectManager:OpenProject(libdir, uuid)
  local project = self:GetProjectByUUID(libdir, uuid)
  if not project then
    return nil
  end
  MiniLog("AIProjectManager:OpenProject", libdir, uuid)
  self.curState = self.State.OpenedProj
  self.curProject = project
  self.curProject:SetModifyTime(os.time())
  return project
end

function AIProjectManager:CloseProject()
  if self.curProject then
    self:SaveCurProject()
  end
  self.curState = self.State.ClosedProj
  self.curProject = nil
end

function AIProjectManager:GetCurProject()
  return self.curProject
end

function AIProjectManager:SaveCurProject()
  self:SaveProject(self.curProject)
end

function AIProjectManager:SaveProject(project)
  if not project then
    return false
  end
  local projectdir = project:GetProjectDir()
  local filename = self:GenProjectFileName(projectdir)
  if not GetInst("UgcFileSystem"):IsDirExisted(projectdir) then
    GetInst("UgcFileSystem"):MakeDir(projectdir)
  end
  local json = project:ToJson()
  if not json or json == "" then
    print("SaveProject:Failed!")
    return false
  end
  MiniLog("AIDebug projectPath", filename)
  GetInst("AIFileManager"):SaveFile(filename, json)
  project:OnSave()
  self:GenAndSaveCode(project)
  return true
end

function AIProjectManager:GenAndSaveCode(project)
  if not project then
    return false
  end
  local projectdir = project:GetProjectDir()
  local btcode = GetInst("AIGenCodeManager"):ProjectToCode(project)
  local bbcode = GetInst("AIGenCodeManager"):BlackBoardToCode(project.blackboard)
  if btcode then
    local path1 = self:GenBTCodeFileName(projectdir)
    MiniLog("AIDebug saveBTCode:", path1)
    GetInst("AIFileManager"):SaveFile(self:GenBTCodeFileName(projectdir), btcode)
  end
  if bbcode then
    local path2 = self:GenBBCodeFileName(projectdir)
    MiniLog("AIDebug saveBBCode:", path2)
    GetInst("AIFileManager"):SaveFile(self:GenBBCodeFileName(projectdir), bbcode)
  end
  return true
end

function AIProjectManager:CreateProject(libdir, needsave)
  if nil == needsave then
    needsave = true
  end
  if not GetInst("UgcFileSystem"):IsDirExisted(libdir) then
    GetInst("UgcFileSystem"):MakeDir(libdir)
  end
  local projectIndex = GetInst("AILibDBManager"):GetProjectIndex()
  local project = self:NewProject(projectIndex)
  local curtime = os.time()
  project:SetCreateTime(curtime)
  project:SetModifyTime(curtime)
  project:SetCreateIndex(projectIndex)
  project:SetName(GetS(9400001) .. "_" .. projectIndex)
  self:AddProject(libdir, project)
  if needsave then
    self:SaveProject(project)
  end
  return project
end

function AIProjectManager:CreateProjectFromTable(libdir, tableCfg)
  local project = self:CreateProject(libdir, false)
  local oldUuid = project:GetUUID()
  project:InitFromTable(tableCfg)
  project.uuid = oldUuid
  project.uin = self.uin
  project:SetLibDir(libdir)
  self:SaveProject(project)
  return project
end

function AIProjectManager:DeleteProject(libdir, uuid)
  local projectdir = libdir .. "/" .. uuid
  GetInst("UgcFileSystem"):DeleteDir(projectdir)
  if not self.LibDB[libdir] then
    return false
  end
  if not self.LibDB[libdir] then
    return false
  end
  for i = 1, #self.LibDB[libdir] do
    local project = self.LibDB[libdir][i]
    if project.uuid == uuid then
      project:OnDeleted()
      table.remove(self.LibDB[libdir], i)
      return true
    end
  end
  return false
end

function AIProjectManager:CopyProject(fromlibdir, projectuuid, tolibdir)
  tolibdir = tolibdir or fromlibdir
  local srcproj = self:GetProjectByUUID(fromlibdir, projectuuid)
  if not srcproj then
    return nil
  end
  local project = self:CreateProject(tolibdir, false)
  local ret = project:InitFromTable(srcproj, AIDefine.ProjectCopyMode.Copy)
  if ret then
    local luaTab = GetInst("AIFileManager"):SerializeToTable(srcproj.blackboard)
    project.blackboard:LoadFromTable(luaTab)
    project.blackboard.uuid = GetInst("AIUUIDManager"):GenBlackBoardUUID()
    self:SaveProject(project)
    project:Reload()
  end
  return project
end

function AIProjectManager:SetProjectName(libdir, uuid, name)
  if not name or name == "" then
    return false
  end
  return self:SetProjectAttribute(libdir, uuid, "Name", name)
end

function AIProjectManager:SetProjectAttribute(libdir, uuid, Attr, value, needsave)
  local project = self:GetProjectByUUID(libdir, uuid)
  if not project then
    return false
  end
  if needsave == nil then
    needsave = true
  end
  project[Attr] = value
  if needsave then
    self:SaveProject(project)
  end
  return true
end

function AIProjectManager:LoadProjectLib(libdir)
  local projectlib = {}
  local ProjectPathList = GetInst("AIEditorFunction"):ScanDirFindSubDir(libdir)
  self.LibDB[libdir] = {}
  for i = 1, #ProjectPathList do
    if ProjectPathList[i] and ProjectPathList[i].bIsDir then
      local projectdir = libdir .. "/" .. ProjectPathList[i].name
      local project = self:LoadProject(projectdir)
      local uin = GetInst("AIUUIDManager"):GetUinFromUUID(ProjectPathList[i].name)
      if project then
        project:SetLibDir(libdir, projectdir)
        table.insert(projectlib, project)
        project:OnLoaded()
      else
        print("LoadProjectLib:Load Failed!")
      end
    end
  end
  return projectlib
end

function AIProjectManager:LoadProject(projectdir)
  local luaTable = self:LoadProjectInfo(projectdir)
  local project = self:NewProject(0)
  if not luaTable or not luaTable.uuid then
    return nil
  end
  if luaTable.Class and luaTable.Class == AIDefine.ProjectClass.Official then
  else
    local uin = GetInst("AIUUIDManager"):GetUinFromUUID(luaTable.uuid)
    if not uin or uin ~= self.uin then
      return nil
    end
  end
  project:InitFromTable(luaTable)
  return project
end

function AIProjectManager:LoadProjectInfo(projectdir)
  local filename = self:GenProjectFileName(projectdir)
  local luaTable = GetInst("AIFileManager"):UnSerializeFileToTable(filename)
  return luaTable
end

function AIProjectManager:NewProject(index)
  local param = {
    uin = self.uin
  }
  local project = ClassList.AIProject.new(param)
  local uuid = self:GenProjectUUID(index)
  project.uuid = uuid
  return project
end

function AIProjectManager:GenProjectUUID(index)
  local uuid = GenUUIDByUinAndTimestamp(self.uin, os.time())
  uuid = uuid .. "_" .. index
  return uuid
end

function AIProjectManager:AddProject(libdir, project)
  local temp = self:GetProjectByUUID(libdir, project.uuid)
  if temp then
    return false
  end
  self:AddProjectDirect(libdir, project)
  return true
end

function AIProjectManager:AddProjectDirect(libdir, project)
  if not self.LibDB[libdir] then
    self.LibDB[libdir] = {}
  end
  local projectdir = self:GenProjectDirName(libdir, project.uuid)
  project:SetLibDir(libdir, projectdir)
  table.insert(self.LibDB[libdir], 1, project)
  project:OnCreated()
  return true
end

function AIProjectManager:GenProjectDirName(libdir, uuid)
  if not libdir or not uuid then
    return nil
  end
  return libdir .. "/" .. uuid
end

function AIProjectManager:GenProjectFileName(projectdir)
  if not projectdir then
    return nil
  end
  return projectdir .. "/" .. "btree.db"
end

function AIProjectManager:GenBTCodeFileName(projectdir)
  if not projectdir then
    return nil
  end
  return projectdir .. "/code/" .. "btree.lua"
end

function AIProjectManager:GenBBCodeFileName(projectdir)
  if not projectdir then
    return nil
  end
  return projectdir .. "/code/" .. "blackboard.lua"
end

function AIProjectManager:LoadOfficialProjectLib()
  local cfg = UGCGetInst("UGCRemoteConfig"):GetConfigByKey("UGCOfficialAIInfo")
  if not cfg or not next(cfg) then
    cfg = {
      aiversion = 1,
      info = {}
    }
  end
  local curdirname = "CustomAI" .. tostring(cfg.aiversion or 1)
  local officalpath = "data/customai_offical/"
  local needunzip = true
  if not gFunc_isStdioDirExist(officalpath) then
    gFunc_makeStdioDir(officalpath)
  end
  if GetClientInfo():isPC() and GetClientInfo():getApiId() == 999 and get_game_env() == 1 then
    needunzip = true
  else
    local outlist = ScriptSupportCtrl:findFromDir(officalpath)
    if outlist then
      for i = #outlist, 1, -1 do
        if outlist[i].isdir then
          if string.find(outlist[i].name, curdirname) then
            needunzip = false
          else
            GetInst("UgcFileSystem"):DeleteDir(officalpath .. outlist[i].name)
          end
        end
      end
    end
  end
  officalpath = officalpath .. curdirname
  if needunzip then
    if gFunc_copyPkgFileToWritePath then
      gFunc_copyPkgFileToWritePath("customai/customai.zip", "data/customai.zip")
    end
    g_DevEncrypt:unzipFile2StdioDir("data/customai.zip", officalpath)
    GetInst("UgcFileSystem"):DeleteFile("data/customai.zip")
  end
  return officalpath
end

function AIProjectManager:GenerateOfficialAI()
  if GetClientInfo():isPC() and GetClientInfo():getApiId() == 999 and get_game_env() == 1 then
    local fromid = UGCGetInst("UGCMgr"):GetCurOwid() or ""
    if fromid ~= "" then
      local path = "data/w" .. fromid .. "/CustomAI"
      local succ = self:ChangeToOfficial(path)
      if succ then
        local destPath = "data/CustomAI"
        
        local function copyproject(tpath)
          local libs = self:GetLib(tpath)
          if 0 < #libs then
            for k, project in pairs(libs) do
              local uuid = project:GetUUID()
              if gFunc_isStdioDirExist(destPath .. "/" .. uuid) then
                gFunc_deleteStdioDir(destPath .. "/" .. uuid)
              end
              if gFunc_copyWritePathFileOrDir then
                gFunc_copyWritePathFileOrDir(project:GetProjectDir(), destPath .. "/" .. uuid)
              end
            end
          end
        end
        
        local offpath = GetInst("AIEditorUIHelper"):GetOfficalAIPath()
        copyproject(offpath)
        copyproject(path)
        local pubicFile = destPath .. "/libcommon.db"
        if gFunc_isStdioFileExist(pubicFile) then
          gFunc_deleteStdioFile(pubicFile)
        end
        ShowGameTips("\229\183\178\230\136\144\229\138\159\231\148\159\230\136\144\229\174\152\230\150\185ai\230\150\135\228\187\182\239\188\140\231\155\174\229\189\149\228\184\186:" .. destPath, 3)
      else
        ShowGameTips("\232\189\172\230\141\162\229\174\152\230\150\185ai\230\150\135\228\187\182\229\164\177\232\180\165 \239\188\129", 3)
      end
    end
  else
    ShowGameTips("\231\148\159\230\136\144\229\174\152\230\150\185ai\230\150\135\228\187\182\229\164\177\232\180\165\239\188\154\231\142\175\229\162\131\228\184\141\229\175\185\239\188\140\233\161\187\229\134\133\231\189\145\228\184\148Api\228\184\186999\231\154\132PC\231\171\175 \239\188\129", 3)
  end
end

function AIProjectManager:CopyProjectOffical2Map(fromlibdir, tolibdir, uuid, force)
  if not (fromlibdir and tolibdir and uuid) or uuid == "" then
    return
  end
  local mapproject = self:GetProjectByUUID(tolibdir, uuid)
  local officalproj = self:GetProjectByUUID(fromlibdir, uuid)
  if officalproj and (not mapproject or force) then
    gFunc_copyWritePathFileOrDir(officalproj:GetProjectDir(), tolibdir .. "/" .. uuid)
    if not mapproject then
      local project = self:LoadProject(tolibdir .. "/" .. uuid)
      if project then
        if not self.LibDB[tolibdir] then
          self.LibDB[tolibdir] = {}
        end
        project:SetLibDir(tolibdir, tolibdir .. "/" .. uuid)
        table.insert(self.LibDB[tolibdir], project)
        project:OnLoaded()
      end
    else
      mapproject:Reload()
    end
    return true
  end
  return false
end
