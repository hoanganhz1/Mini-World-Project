local VCActor = ClassEx("VCActor")

function VCActor:Init(param)
  if not param or not param.root then
    print("VCActor:Init:Invalid param")
  end
  self.id = 0
  self.name = "name"
  self.createTime = 0
  self.modifyTime = 0
  self.owid = 0
  self.uin = 0
  self.workspaceIndex = 0
  self.customfuncIndex = 0
  self.root = param.root
  self.workspaceBriefList = {}
  self.curWorkspaceId = nil
  self.lastWorkSpaceId = nil
  self.deletedWorkspaceIds = {}
end

function VCActor:Load()
  if not GetInst("UgcFileSystem"):IsFileExisted(self:GetFilePath()) then
    return false
  end
  local json = GetInst("VCBlockMgr"):ReadFile(self:GetFilePath())
  local info = GetInst("UgcFileSystem"):Json2Table(json)
  self:InitFromTable(info)
  return true
end

function VCActor:Save()
  local json = GetInst("UgcFileSystem"):Table2Json(self:ToTable())
  if json and json ~= "" then
    GetInst("VCBlockMgr"):SaveFile(self:GetFilePath(), json)
  end
  GetInst("VCFunctionMgr"):Save()
  GetInst("VCTriggerMgr"):Save()
  if self.curWorkspaceId then
    GetInst("VCWorkSpaceMgr"):SaveMainWorkspace()
    GetInst("VCWorkSpaceMgr"):MainWorkspaceGenCode()
  end
end

function VCActor:InitFromTable(actorcfg)
  self.workspaceBriefList = {}
  self:CopyMember(actorcfg, self)
  if not self.deletedWorkspaceIds then
    self.deletedWorkspaceIds = {}
  end
  if self.workspaceBriefList then
    for i = #self.workspaceBriefList, 1, -1 do
      local brief = self.workspaceBriefList[i]
      if brief and brief.id and self:CheckWorkspacePathValid(brief.id) then
        if self:IsInDeletedWorkspaceIds(brief.id) then
          self:DeleteWorkspace(brief.id, true)
        end
      else
        table.remove(self.workspaceBriefList, i)
      end
    end
  end
end

function VCActor:CopyMember(src, desc)
  desc.id = src.id
  desc.name = src.name
  desc.createTime = src.createTime
  desc.modifyTime = src.modifyTime
  desc.owid = src.owid
  desc.uin = src.uin
  desc.workspaceIndex = src.workspaceIndex or 0
  desc.customfuncIndex = src.customfuncIndex or 0
  desc.lastWorkSpaceId = src.lastWorkSpaceId
  desc.visible = src.visible
  desc.workspaceBriefList = UgcDeepCopy(src.workspaceBriefList)
  desc.deletedWorkspaceIds = UgcDeepCopy(src.deletedWorkspaceIds)
end

function VCActor:ToTable()
  local actorcfg = {}
  self:CopyMember(self, actorcfg)
  return actorcfg
end

function VCActor:ToJson()
  return GetInst("UgcFileSystem"):Table2Json(self:ToTable())
end

function VCActor:Release()
end

function VCActor:OnCreated(owid, uin)
  self.owid = owid
  self.uin = uin
end

function VCActor:OnSelected()
  GetInst("VCFunctionMgr"):Open(self.owid, self.uin, self.id)
  GetInst("VCTriggerMgr"):Open(self.owid, self.uin, self.id)
end

function VCActor:OnExitSelected()
  GetInst("VCFunctionMgr"):Close()
  GetInst("VCTriggerMgr"):Close()
  if self.curWorkspaceId then
    self.curWorkspaceId = nil
    GetInst("VCWorkSpaceMgr"):OnDetachedWorkspace(true)
  end
end

function VCActor:GetBrief()
  local brief = {}
  brief.id = self.id
  brief.name = self.name
  brief.createTime = self.createTime
  brief.modifyTime = self.modifyTime
  brief.owid = self.owid
  brief.uin = self.uin
  return brief
end

function VCActor:GetId()
  return self.id
end

function VCActor:SetName(name)
  self.name = name
end

function VCActor:GetName()
  return self.name
end

function VCActor:GetCustomFuncIndex()
  self.customfuncIndex = self.customfuncIndex + 1
  return self.customfuncIndex
end

function VCActor:GetWorkspaceIndex()
  return self.workspaceIndex
end

function VCActor:CreateWorkspace(bchange)
  local brief = self:NewWrokspaceBriefCfg()
  table.insert(self.workspaceBriefList, brief)
  self:OnCreateWorkspace(brief, bchange)
  self.workspaceIndex = self.workspaceIndex + 1
  return brief
end

function VCActor:CopyWorkspace(srcId)
  local brief = self:CreateWorkspace()
  local srcBrief = self:GetWorkspaceById(srcId)
  if not brief or not srcBrief then
    return nil
  end
  local srcCfg = self:LoadWorkspaceById(srcBrief.id)
  if not srcCfg then
    return nil
  end
  local desCfg = GetInst("VCWorkSpaceMgr"):CopyWorkspaceCfg(srcCfg, brief.id)
  if not desCfg then
    return nil
  end
  desCfg.id = brief.id
  brief.name = srcBrief.name + "copy"
  self:SaveWorkspace(desCfg)
  GetInst("BlockRefsMgr"):OnCopyWorkspace(desCfg)
  return brief
end

function VCActor:DeleteWorkspace(id, immediate)
  GetInst("BlockRefsMgr"):OnDeleteWorkspace(id, immediate)
  if immediate then
    for i = 1, #self.workspaceBriefList do
      if self.workspaceBriefList[i].id == id then
        self:OnDeleteWorkspace(id)
        table.remove(self.workspaceBriefList, i)
        GetInst("VCWorkSpaceMgr"):ClearWorkSpaceString(id)
        self:ClearDeletedWorkspaceId(id)
        return true
      end
    end
  elseif not self:IsInDeletedWorkspaceIds(id) then
    table.insert(self.deletedWorkspaceIds, id)
    return true
  end
  return false
end

function VCActor:RevertDeleteWorkspace(id)
  GetInst("BlockRefsMgr"):RevertDeleteWorkspace(id)
  for i = 1, #self.deletedWorkspaceIds do
    if self.deletedWorkspaceIds[i] == id then
      table.remove(self.deletedWorkspaceIds, i)
      return true
    end
  end
  return false
end

function VCActor:IsInDeletedWorkspaceIds(id)
  for i = 1, #self.deletedWorkspaceIds do
    if self.deletedWorkspaceIds[i] == id then
      return true
    end
  end
  return false
end

function VCActor:ClearDeletedWorkspaceId(id)
  for i = 1, #self.deletedWorkspaceIds do
    if self.deletedWorkspaceIds[i] == id then
      table.remove(self.deletedWorkspaceIds, i)
      return true
    end
  end
end

function VCActor:OnCreateWorkspace(brief, bchangetrigger)
  local dir = self:GetWorkspaceDir(brief.id)
  if not GetInst("UgcFileSystem"):IsDirExisted(dir) then
    GetInst("UgcFileSystem"):MakeDir(dir)
  end
  self:SaveWorkspace(brief)
  if not bchangetrigger then
    if GetInst("CodeActorMgr"):GetWorkSpaceCount() > 0 then
      GetInst("CodeActorMgr"):Save()
    end
    GetInst("CodeActorMgr"):OpenVisualCode(brief.owid)
    local VCEnterEnv = GetInst("VisualCodeUIHelper"):GetEnterParam()
    GetInst("CodeActorMgr"):CreateWorkSpace(VCEnterEnv, self:GetWorkspaceDir(brief.id), brief)
  end
end

function VCActor:SaveWorkspace(workspacecfg)
  GetInst("VCWorkSpaceMgr"):SaveWorkspace(self:GetWorkspacePath(workspacecfg.id), workspacecfg)
end

function VCActor:OnDeleteWorkspace(workspaceId)
  GetInst("VCFunctionMgr"):OnDeleteWorkspace(workspaceId)
  GetInst("VCTriggerMgr"):OnDeleteWorkspace(workspaceId)
  GetInst("VCCustomMsgMgr"):OnDeleteWorkspace(workspaceId)
  GetInst("VCVariableMgr"):OnDeleteWorkspace(workspaceId)
  local dir = self:GetWorkspaceDir(workspaceId)
  if GetInst("UgcFileSystem"):IsDirExisted(dir) then
    GetInst("UgcFileSystem"):DeleteDir(dir)
  end
  GetInst("CodeActorMgr"):DeleteWorkSpace(workspaceId)
end

function VCActor:NewWrokspaceBriefCfg()
  local brief = {}
  brief.uin = self.uin
  brief.owid = self.owid
  brief.actorid = self.id
  brief.id = VCGenUUIDWorkspace()
  brief.name = "new"
  brief.createTime = os.time()
  brief.modifyTime = brief.createTime
  brief.codeline = 0
  brief.activate = true
  brief.visible = true
  brief.index = self.workspaceIndex
  return brief
end

function VCActor:GetWorkspaceCount()
  return #self.workspaceBriefList
end

function VCActor:GetWorkspaceByIndex(index)
  return self.workspaceBriefList[index]
end

function VCActor:GetWorkspaceById(id)
  for i = 1, #self.workspaceBriefList do
    if self.workspaceBriefList[i].id == id then
      return self.workspaceBriefList[i]
    end
  end
  return nil
end

function VCActor:SetWorkspaceName(workspaceId, name)
  local workspaceBrief = self:GetWorkspaceById(workspaceId)
  if not workspaceBrief then
    return false
  end
  workspaceBrief.name = name
  if self.curWorkspaceId and self.curWorkspaceId == workspaceId then
    local main = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
    if main then
      main:SetName(name)
    end
  end
  return true
end

function VCActor:GetWorkspaceName(workspaceId)
  local workspaceBrief = self:GetWorkspaceById(workspaceId)
  if not workspaceBrief then
    return nil
  end
  return workspaceBrief.name
end

function VCActor:SetWorkspaceActivate(workspaceId, bActivate)
  local workspaceBrief = self:GetWorkspaceById(workspaceId)
  if not workspaceBrief then
    return false
  end
  workspaceBrief.activate = bActivate
  if self.curWorkspaceId and self.curWorkspaceId == workspaceId then
    local main = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
    if main then
      main:SetActivate(bActivate)
    end
  end
end

function VCActor:GetWorkspaceActivate(workspaceId)
  local workspaceBrief = self:GetWorkspaceById(workspaceId)
  if not workspaceBrief then
    return nil
  end
  return workspaceBrief.activate
end

function VCActor:IsWorkspaceValid(workspacecfg)
  if not workspacecfg or not workspacecfg.id then
    return false
  end
  local fromid = UGCGetInst("UGCMgr"):GetCurOwid()
  if not workspacecfg.owid or workspacecfg.owid ~= self.owid and workspacecfg.owid ~= fromid then
    return false
  end
  if not workspacecfg.actorid or workspacecfg.actorid ~= self.id then
    return false
  end
  if not workspacecfg.uin or workspacecfg.uin ~= self.uin then
    if UGCLuaMgr and UGCLuaMgr:IsInternalUgcTest() then
      return true
    end
    return false
  end
  return true
end

function VCActor:SelectWorkspace(id)
  local brief = self:GetWorkspaceById(id)
  if not brief then
    local dir = self:GetWorkspaceDir(id)
    if GetInst("UgcFileSystem"):IsDirExisted(dir) then
      GetInst("UgcFileSystem"):DeleteDir(dir)
    end
    return false
  end
  local workspacecfg = self:LoadWorkspaceById(id)
  if not self:IsWorkspaceValid(workspacecfg) or brief.id ~= workspacecfg.id then
    self:DeleteWorkspace(id)
    return false
  end
  workspacecfg.name = brief.name
  workspacecfg.activate = brief.activate
  workspacecfg.visible = brief.visible
  self:ExitSelectWorkspace()
  self.curWorkspaceId = id
  self.lastWorkSpaceId = self.curWorkspaceId
  local param = {}
  param.id = workspacecfg.id
  param.actorId = self.id
  param.sstype = self.sstype
  param.workspacecfg = workspacecfg
  param.wsPath = self:GetWorkspacePath(id)
  param.wsCodePath = self:GetWorkspaceCodePath(id)
  param.wsTranslatePath = self:GetWorkspaceTranslatePath(id)
  GetInst("VCWorkSpaceMgr"):OnAttachWorkspace(param)
  return true
end

function VCActor:ExitSelectWorkspace()
  if self.curWorkspaceId then
    self.curWorkspaceId = nil
    GetInst("VCFunctionMgr"):Save()
    GetInst("VCTriggerMgr"):Save()
    GetInst("VCWorkSpaceMgr"):OnDetachedWorkspace()
  end
end

function VCActor:LoadWorkspaceById(id)
  local wsPath = self:GetWorkspacePath(id)
  if not GetInst("UgcFileSystem"):IsFileExisted(wsPath) then
    return nil
  end
  local contant = GetInst("VCBlockMgr"):ReadFile(wsPath)
  if contant and string.len(contant) > 1 then
    return GetInst("UgcFileSystem"):Json2Table(contant)
  end
  return nil
end

function VCActor:GetRootDir()
  return self.root
end

function VCActor:GetFilePath()
  local filepath = self.root .. "actor.db"
  return filepath
end

function VCActor:GetWorkspaceDir(workspaceId)
  return self.root .. "workspace/" .. workspaceId .. "/"
end

function VCActor:GetWorkspacePath(workspaceId)
  return self:GetWorkspaceDir(workspaceId) .. "workspace.db"
end

function VCActor:GetWorkspaceCodePath(workspaceId)
  return self:GetWorkspaceDir(workspaceId) .. "script.lua"
end

function VCActor:GetWorkspaceTranslatePath(workspaceId)
  return self:GetWorkspaceDir(workspaceId) .. "translate.db"
end

function VCActor:CheckWorkspacePathValid(workspaceId)
  local dir = self:GetWorkspaceDir(workspaceId)
  if not GetInst("UgcFileSystem"):IsDirExisted(dir) then
    print("CheckWorkspacePathValid:Warning id = ", workspaceId)
    return false
  end
  return true
end

function VCActor:GetChooseWorksapceId()
  return self.lastWorkSpaceId
end

function VCActor:SetWorkspaceVisible(workspaceId, bVisible)
  local workspaceBrief = self:GetWorkspaceById(workspaceId)
  if not workspaceBrief then
    return false
  end
  workspaceBrief.visible = bVisible
  GetInst("BlockRefsMgr"):SetWorkspaceVisible(workspaceBrief)
end

function VCActor:GetWorkspaceVisible(workspaceId)
  local workspaceBrief = self:GetWorkspaceById(workspaceId)
  if not workspaceBrief then
    return true
  end
  return workspaceBrief.visible
end

function VCActor:SetWorkspaceModifyTime(workspaceId, value)
  local workspaceBrief = self:GetWorkspaceById(workspaceId)
  if not workspaceBrief then
    return false
  end
  workspaceBrief.modifyTime = value
  if self.curWorkspaceId and self.curWorkspaceId == workspaceId then
    local main = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
    if main then
      main:SetModifyTime(value)
    end
  end
  return true
end

function VCActor:GetWorkspaceModifyTime(workspaceId)
  local workspaceBrief = self:GetWorkspaceById(workspaceId)
  if not workspaceBrief then
    return nil
  end
  return workspaceBrief.modifyTime
end

function VCActor:GetCurWorkspaceId()
  return self.curWorkspaceId
end
