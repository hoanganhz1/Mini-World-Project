local VCActorMgr = ClassEx("VCActorMgr")
local instance

function VCActorMgr:GetInst()
  if instance == nil then
    instance = ClassList.VCActorMgr.instance()
  end
  return instance
end

function VCActorMgr:Init(param)
  self.owid = 0
  self.uin = 0
  self.createTime = 0
  self.bValid = false
  self.mainActorId = 1000
  self.mainActorName = "MainActor"
  self.actorDB = {}
  self.actorBriefList = {}
  self.curActor = nil
  self.curRootDir = ""
end

function VCActorMgr:GetRootDir()
  local dir = self:ConstructRootDir(self.owid, self.curRootDir)
  return dir
end

function VCActorMgr:ConstructRootDir(owid, rootdir)
  rootdir = rootdir or ""
  if owid == 0 then
    print("VCActorMgr:ConstructRootDir:Error owid == 0")
  end
  local dir = "data/w" .. owid .. "/" .. rootdir
  if rootdir and rootdir ~= "" then
    dir = dir .. "/"
  end
  dir = dir .. "visualcode/"
  return dir
end

function VCActorMgr:ConstructActorDir(root, actorid)
  local actorDir = root .. "actor/" .. actorid .. "/"
  return actorDir
end

function VCActorMgr:GetGlobalFileName()
  return self:GetRootDir() .. "global.db"
end

function VCActorMgr:EnterWorld(owid, uin)
  self.owid = owid or self.owid
  self.uin = uin or self.uin
  self.curActor = nil
  self.curRootDir = ""
  self.actorBriefList = {}
  self.actorDB = {}
  if self:Load() then
    self.bValid = true
    GetInst("VCCustomMsgMgr"):EnterWorld(self.owid, self.uin)
    GetInst("VCVariableMgr"):EnterWorld(self.owid, self.uin)
    return true
  end
  self.owid = 0
  self.uin = 0
  return false
end

function VCActorMgr:LeaveWorld()
  GetInst("VCCustomMsgMgr"):LeaveWorld()
  GetInst("VCVariableMgr"):LeaveWorld()
  self:ExitSelect()
  self:ReleaseActorDB()
  self.actorBriefList = {}
  self.owid = 0
  self.uin = 0
  self.curActor = nil
  self.curRootDir = ""
end

function VCActorMgr:Load()
  if self:LoadGlobalDB() then
    self:LoadVariableDB()
    return true
  end
  return false
end

function VCActorMgr:Save()
  if self.bValid then
    self:SaveCurActor()
    self:SaveGlobalDB()
    GetInst("VCVariableMgr"):Save()
    GetInst("VCCustomMsgMgr"):Save()
  end
end

function VCActorMgr:LoadGlobalDB()
  return true
end

function VCActorMgr:SaveGlobalDB()
end

function VCActorMgr:SaveCurActor()
  if self.curActor then
    self.curActor:Save()
  end
end

function VCActorMgr:LoadVariableDB()
end

function VCActorMgr:CopyGlobalDB(src, desc)
  desc.owid = src.owid
  desc.uin = src.uin
  desc.createTime = src.createTime
  if src.actorBriefList then
    desc.actorBriefList = UgcDeepCopy(src.actorBriefList)
  end
end

function VCActorMgr:GlobalDB2Table()
  local cfg = {}
  self:CopyGlobalDB(self, cfg)
  return cfg
end

function VCActorMgr:ReleaseActorDB()
  if self.actorDB then
    for id, actor in pairs(self.actorDB) do
      if id and actor then
        actor:Release()
      end
    end
  end
  self.actorDB = {}
end

function VCActorMgr:GetActorBriefCount()
  return #self.actorBriefList
end

function VCActorMgr:GetActorBriefByIndex(index)
  if 0 < index and index <= #self.actorBriefList then
    return self.actorBriefList[index]
  end
  return nil
end

function VCActorMgr:GetActorBriefById(id)
  for i = 1, #self.actorBriefList do
    if self.actorBriefList[i].id == id then
      return self.actorBriefList[i]
    end
  end
  return nil
end

function VCActorMgr:IsActorValid(actor)
  if not actor or not actor.id then
    return false, "noActorId"
  end
  local fromid = UGCGetInst("UGCMgr"):GetCurOwid()
  if not actor.owid or actor.owid ~= self.owid and actor.owid ~= fromid then
    return false, "owidError:" .. (self.owid or "nil")
  end
  if not actor.uin or actor.uin ~= self.uin then
    if UGCLuaMgr and UGCLuaMgr:IsInternalUgcTest() then
      return true, "true"
    end
    local worldUin = UGCGetInst("UGCMgr"):GetWorldUin()
    if worldUin == actor.uin then
      self.uin = actor.uin
      return true, "true"
    end
    return false, "uinError:" .. (self.uin or "nil")
  end
  return true, "true"
end

function VCActorMgr:LoadActor(id, actorDir)
  local actor = self:NewActor(id, actorDir)
  if not (actor:Load() and self:IsActorValid(actor)) or id ~= actor.id then
    if actor:Load() then
      local _, errorMsg = self:IsActorValid(actor)
      errorMsg = errorMsg or "1"
      local path = actor:GetFilePath() .. "." .. os.time() .. "." .. errorMsg
      GetInst("UgcFileSystem"):SaveFile(path, "errorLog")
    end
    return nil
  end
  return actor
end

function VCActorMgr:GetActorById(rootdir, id)
  if self.actorDB[id] then
    return self.actorDB[id]
  end
  local actorDir = self:GetActorRootDir(id, rootdir)
  local actor = self:LoadActor(id, actorDir)
  if not actor then
    local path = self:GetActorFilePath(id, rootdir)
    if GetInst("UgcFileSystem"):IsFileExisted(path) then
      local path2 = path .. "." .. os.time()
      GetInst("UgcFileSystem"):RenameFile(path, path2)
      self:DeleteActor(rootdir, id)
    end
    return nil
  end
  self.actorDB[id] = actor
  return actor
end

function VCActorMgr:CreateActor(rootdir, objid)
  if not objid then
    print("VCActorMgr:CreateActor:Warning objid")
  end
  local id = objid or VCGenUUIDActor()
  local actorDir = self:GetActorRootDir(id, rootdir)
  local actor = self:NewActor(id, actorDir)
  self.curRootDir = rootdir
  self:OnCreateActor(actor)
  return actor
end

function VCActorMgr:OnCreateActor(actor)
  if not actor then
    return
  end
  actor:OnCreated(self.owid, self.uin)
  local brief = actor:GetBrief()
  self.actorDB[actor.id] = actor
  table.insert(self.actorBriefList, brief)
  local dir = actor:GetRootDir()
  local dir_ws = dir .. "workspace/"
  if not GetInst("UgcFileSystem"):IsDirExisted(dir) then
    GetInst("UgcFileSystem"):MakeDir(dir)
  end
  if not GetInst("UgcFileSystem"):IsDirExisted(dir_ws) then
    GetInst("UgcFileSystem"):MakeDir(dir_ws)
  end
  actor:Save()
end

function VCActorMgr:DeleteActorAndDir(owid, rootdir, id)
  local root = self:ConstructRootDir(owid, rootdir)
  local actorDir = self:ConstructActorDir(root, id)
  self:DeleteActorDir(actorDir)
end

function VCActorMgr:DeleteActor(actorroot, id)
  self:OnDeleteActor(actorroot, id)
  return true
end

function VCActorMgr:OnDeleteActor(actorroot, id)
  if self.actorDB[id] then
    self.actorDB[id]:Release()
    self.actorDB[id] = nil
    local path = self:GetActorFilePath(id, actorroot)
    GetInst("UgcFileSystem"):DeleteFile(path)
  end
end

function VCActorMgr:DeleteActorDir(dir)
  if GetInst("UgcFileSystem"):IsDirExisted(dir) then
    GetInst("UgcFileSystem"):DeleteDir(dir)
  end
end

function VCActorMgr:GetActorRootDir(id, rootdir)
  if not rootdir then
    if self.actorDB[id] then
      local actorDir = self.actorDB[id]:GetRootDir()
      return actorDir
    elseif id ~= "game_type_2" then
      print("GetActorRootDir Error!")
      rootdir = "visualcode/temp"
    end
  end
  local root = self:ConstructRootDir(self.owid, rootdir)
  local actorDir = self:ConstructActorDir(root, id)
  return actorDir
end

function VCActorMgr:GetActorFilePath(id, actorroot)
  return self:GetActorRootDir(id, actorroot) .. "actor.db"
end

function VCActorMgr:GetActorFunctionPath(id, actorroot)
  return self:GetActorRootDir(id, actorroot) .. "function.db"
end

function VCActorMgr:GetActorTriggerPath(id, actorroot)
  return self:GetActorRootDir(id, actorroot) .. "trigger.db"
end

function VCActorMgr:CheckActorPathValid(id)
  local path = self:GetActorFilePath(id)
  if not GetInst("UgcFileSystem"):IsFileExisted(path) then
    return false
  end
  return true
end

function VCActorMgr:NewActor(id, actorDir)
  local param = {root = actorDir}
  local actor = ClassList.VCActor.new(param)
  actor.id = id or VCGenUUIDActor()
  actor.createTime = os.time()
  actor.modifyTime = actor.createTime
  return actor
end

function VCActorMgr:CreateMainActor()
  if self:GetActorBriefById(self.mainActorId) then
    return true
  end
  local mainactor = self:CreateActor(self.mainActorId)
  if not mainactor then
    return false
  end
  mainactor:SetName(self.mainActorName)
end

function VCActorMgr:SelectMainActor()
  local actor = self:GetActorById("", self.mainActorId)
  if not actor then
    return nil
  end
  self:OnSelectedActor(actor)
  return actor
end

function VCActorMgr:SelectActor(rootdir, id, sstype)
  if self.curActor and self.curActor.id == id then
    return self.curActor
  end
  self.curRootDir = rootdir
  local actor = self:GetActorById(rootdir, id)
  if not actor then
    return nil
  end
  if self.curActor then
    self:ExitSelect()
  end
  actor.sstype = sstype
  self:OnSelectedActor(actor)
  return actor
end

function VCActorMgr:ExitSelect()
  self:Save()
  if self.curActor then
    self.curActor:OnExitSelected()
    self.curActor = nil
    self.curRootDir = ""
  end
end

function VCActorMgr:OnSelectedActor(actor)
  self.curActor = actor
  self.curActor:OnSelected()
end

function VCActorMgr:GetCurActor()
  return self.curActor
end

function VCActorMgr:GetCurActorId()
  return self.curActor and self.curActor.id or 0
end

function VCActorMgr:ForceGenActorsCode(owid, uin, actorList)
  if not actorList then
    return false
  end
  if not self:EnterWorld(owid, uin) then
    return false
  end
  for i = 1, #actorList do
    local info = actorList[i]
    if info.workspaces then
      local actor = self:SelectActor(info.rootdir, info.actorid, info.sstype)
      if actor then
        for j = 1, #info.workspaces do
          actor:SelectWorkspace(info.workspaces[j])
          GetInst("VCWorkSpaceMgr"):MainWorkspaceGenCode()
        end
      end
    end
  end
  self:ExitSelect()
  self:LeaveWorld()
  return true
end

function VCActorMgr:GetActorsWorkspaceCfg(owid, uin, actorList)
  if not actorList then
    return nil
  end
  if not self:EnterWorld(owid, uin) then
    return false
  end
  for i = 1, #actorList do
    local info = actorList[i]
    local actor = self:SelectActor(info.rootdir, info.actorid)
    if actor then
      local count = actor:GetWorkspaceCount()
      if 0 < count then
        actorList[i].workspaces = {}
        for j = 1, count do
          local workspaceBrief = actor:GetWorkspaceByIndex(j)
          local workspacecfg = actor:LoadWorkspaceById(workspaceBrief.id)
          if workspacecfg then
            table.insert(actorList[i].workspaces, workspacecfg)
          end
        end
      end
    end
  end
  self:ExitSelect()
  self:LeaveWorld()
end

function VCActorMgr:InitSsType(param)
  local plugintype = param.actorClass
  local orginId
  local packageUUID = param.packageUUID
  local localflag = false
  if param.actorClass then
    localflag = true
  end
  if param.actorDefId then
    orginId = param.actorDefId
  end
  if packageUUID == ModMgr:getMapDefaultModUUID() then
    packageUUID = nil
  end
  if param.actorType == VisualCodeDef.ActorType.Global then
    plugintype = "game"
    packageUUID = nil
  elseif param.actorType == VisualCodeDef.ActorType.UI then
    plugintype = "coustomui"
    packageUUID = nil
    orginId = param.uiid
  end
  return ScriptSupportCtrl:makeSSType(plugintype, orginId, 2, packageUUID, localflag)
end

function VCActorMgr:GetActorPath(param)
  local packageUUID = param.packageUUID ~= "" and param.packageUUID or nil
  if param.packageUUID == ModMgr:getMapDefaultModUUID() then
    packageUUID = nil
  end
  if param.actorType == VisualCodeDef.ActorType.UI then
    return "customui/userdefault/" .. (param.uiid or "0")
  elseif param.actorType ~= VisualCodeDef.ActorType.Global and packageUUID then
    return "modpkg/user_1_" .. (packageUUID or "0")
  end
  return ""
end

function VCActorMgr:CopyActorToDir(srcdir, dstdir, newactorid, sstype, BoardCastIDS)
  if not GetInst("UgcFileSystem"):IsDirExisted(srcdir) then
    return
  end
  GetInst("UgcFileSystem"):MakeDir(dstdir)
  local ActorReplaceID = {}
  if string.find(srcdir, "customui") then
    local oldkey = ""
    local _, ix1 = string.find(srcdir, "userdefault")
    if ix1 then
      local ix2, __ = string.find(srcdir, "/", ix1 + 2)
      if ix2 then
        oldkey = string.sub(srcdir, ix1 + 2, ix2 - 1)
      end
    end
    local newkey = ""
    local _, ix3 = string.find(dstdir, "userdefault")
    if ix3 then
      local ix4, __ = string.find(dstdir, "/", ix3 + 2)
      if ix4 then
        newkey = string.sub(dstdir, ix3 + 2, ix4 - 1)
      end
    end
    if oldkey ~= "" and newkey ~= "" then
      ActorReplaceID[oldkey] = newkey
    end
  end
  
  local function copyFile(srcfilepath, dstfilepath, filename)
    local content
    srcfilepath = LuaInterface:getStdioRoot() .. srcfilepath .. filename
    content = GetInst("VCBlockMgr"):ReadFile(srcfilepath)
    if not content or content == "" then
      return false
    end
    local tab
    if "workspace.db" == filename or "function.db" == filename or "trigger.db" == filename then
      tab = json2table(content)
      if tab and tab.actorid then
        ActorReplaceID[tab.actorid] = newactorid
        if "function.db" == filename then
          if tab.actorFunctionDeclareDB then
            for s = 1, #tab.actorFunctionDeclareDB do
              if tab.actorFunctionDeclareDB[s].referId then
                ActorReplaceID[tab.actorFunctionDeclareDB[s].referId] = VCGenUUIDString()
              end
            end
          end
        elseif "workspace.db" == filename and BoardCastIDS then
          local boardcast = GetInst("Triggers2BlocksMgr"):WalkString(tab, 1090, 3)
          if boardcast and next(boardcast) then
            for k, v in pairs(boardcast) do
              if not BoardCastIDS[v] then
                BoardCastIDS[v] = GetInst("VCCustomMsgMgr"):GenUUID()
              end
            end
          end
        end
      end
    elseif "actor.db" == filename then
      tab = json2table(content)
      if tab then
        ActorReplaceID[tab.id] = newactorid
        for i = 1, #tab.workspaceBriefList do
          tab.workspaceBriefList[i].actorid = newactorid
          if tab.workspaceBriefList[i].id then
            ActorReplaceID[tab.workspaceBriefList[i].id] = VCGenUUIDWorkspace()
          end
        end
      end
    end
    local bupdata = false
    if next(ActorReplaceID) then
      for oid, newid in pairs(ActorReplaceID) do
        content = string.gsub(content, string.gsub(oid, "%-", "%%%-"), newid)
        bupdata = true
      end
      if "workspace.db" == filename and BoardCastIDS then
        for oid2, newid2 in pairs(BoardCastIDS) do
          content = string.gsub(content, oid2, newid2)
          bupdata = true
        end
      end
    end
    if tab then
      if filename == "workspace.db" or filename == "translate.db" then
        dstfilepath = dstfilepath .. (ActorReplaceID[tab.id] or tab.id) .. "/"
      end
      dstfilepath = LuaInterface:getStdioRoot() .. dstfilepath
      GetInst("VCBlockMgr"):SaveFile(dstfilepath .. filename, content)
      if filename == "workspace.db" then
        if bupdata then
          tab = json2table(content)
        end
        GetInst("VCGenerateCode"):SetDebug(false)
        local code = GetInst("VCGenerateCode"):WorkspaceCfgToCode(tab, nil, sstype, tab.name)
        if code and code ~= "" then
          if ScriptSupportCtrl:getEncryptionFlag() then
            code = ScriptSupportCtrl:encrypt(code)
          end
          GetInst("UgcFileSystem"):SaveFile(dstfilepath .. "/script.lua", code)
        end
        GetInst("VCGenerateCode"):SetDebug(true)
        code = GetInst("VCGenerateCode"):WorkspaceCfgToCode(tab, nil, sstype, tab.name)
        if code and code ~= "" then
          if ScriptSupportCtrl:getEncryptionFlag() then
            code = ScriptSupportCtrl:encrypt(code)
          end
          GetInst("UgcFileSystem"):SaveFile(dstfilepath .. "/script_debug.lua", code)
        end
      end
    end
    return true
  end
  
  local filepath = {
    "actor.db",
    "function.db",
    "trigger.db"
  }
  for i = 1, #filepath do
    local srcfilepath = srcdir .. "/"
    local dstfilepath = dstdir .. "/"
    copyFile(srcfilepath, dstfilepath, filepath[i])
  end
  filepath = {
    "workspace.db",
    "translate.db"
  }
  srcdir = srcdir .. "/workspace/"
  dstdir = dstdir .. "/workspace/"
  local outlist = ScriptSupportCtrl:findFromDir(srcdir)
  for i = #outlist, 1, -1 do
    local outinfo = outlist[i]
    if outinfo.isdir then
      for s = 1, #filepath do
        local srcfilepath = srcdir .. outinfo.name .. "/"
        copyFile(srcfilepath, dstdir, filepath[s])
      end
    end
  end
end

function VCActorMgr:packScripts(modpacketid, mods)
  if not modpacketid or not mods then
    return 0
  end
  local dirpath = "data/modpkg/user_1_" .. modpacketid .. "/visualcode"
  if not dirpath then
    return 0
  end
  GetInst("VCGenerateCode"):LoadLuaMethod()
  local modtype_idx = {
    block = {"blocklocal", "blockid"},
    actor = {"actorlocal", "actorid"},
    item = {"itemlocal", "itemid"},
    craft = {"craftlocal", "craftid"},
    furnace = {
      "furnacelocal",
      "furnaceid"
    },
    plot = {"plotlocal", "plotid"},
    status = {
      "statuslocal",
      "statusid"
    },
    ui = {
      "coustomui",
      "coustomuiid"
    }
  }
  local BoardCastIDS = {}
  for modtype, modids in pairs(mods) do
    if not modtype_idx[modtype] then
      return 0
    end
    local modtypelocal, modtypekey = modtype_idx[modtype][1], modtype_idx[modtype][2]
    if modtypelocal then
      local sstypeSrc = {
        name = modtypelocal,
        require = {
          [modtypekey] = 0
        },
        scripttype = 2
      }
      for _, modid in ipairs(modids) do
        sstypeSrc.require = {
          [modtypekey] = modid
        }
        local sstypeDst = copy_table(sstypeSrc)
        sstypeDst.modpacketid = modpacketid
        local newactorid = ScriptSupportSetting:typeToName(sstypeDst)
        if modpacketid and modpacketid ~= "" then
          newactorid = "p_" .. newactorid
        end
        local dirpath = "data/w" .. self.owid .. "/visualcode/actor/" .. ScriptSupportSetting:typeToName(sstypeSrc)
        if GetInst("UgcFileSystem"):IsDirExisted(dirpath) then
          local dstdir = "data/modpkg/user_1_" .. modpacketid .. "/visualcode/actor/" .. newactorid
          self:CopyActorToDir(dirpath, dstdir, newactorid, sstypeDst, BoardCastIDS)
        end
      end
    end
  end
  if next(BoardCastIDS) then
    local messageDB = {}
    for oid, newid in pairs(BoardCastIDS) do
      local msg = UgcDeepCopy(GetInst("VCCustomMsgMgr"):GetMsgById(oid))
      if msg then
        msg.id = newid
        table.insert(messageDB, msg)
      end
    end
    local pkg = {
      createTime = os.time(),
      messageDB = messageDB,
      uin = AccountManager:getUin(),
      owid = WorldMgr:getFromWorldID()
    }
    local content = table2json(pkg)
    if content and content ~= "" then
      local dstfilepath = "data/modpkg/user_1_" .. modpacketid .. "/visualcode/custommsg.db"
      dstfilepath = LuaInterface:getStdioRoot() .. dstfilepath
      GetInst("VCBlockMgr"):SaveFile(dstfilepath, content)
    end
  end
  GetInst("VCGenerateCode"):UnRegisterGenMethod()
end
