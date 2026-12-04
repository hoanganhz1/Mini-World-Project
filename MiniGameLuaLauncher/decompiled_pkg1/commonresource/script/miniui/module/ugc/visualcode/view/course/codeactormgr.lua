local CodeActorMgr = ClassEx("CodeActorMgr")
local instance

function CodeActorMgr:GetInst()
  if instance == nil then
    instance = ClassList.CodeActorMgr.instance()
  end
  return instance
end

function CodeActorMgr:Init(param)
  self.workspaceDB = {}
  self.owid = 0
  self.workspace = nil
  self.curWorkSpaceId = nil
end

function CodeActorMgr:GetOwid()
  return self.owid
end

function CodeActorMgr:CreateWorkSpace(VCEnterEnv, workspacePath, workspaceBrief)
  if not workspaceBrief then
    return
  end
  local path = string.gsub(workspacePath or "", "data/w" .. self:GetOwid(), "", 1)
  local brief = UgcDeepCopy(workspaceBrief)
  brief.actorName = GetInst("VisualCodeUIHelper"):GetActorName()
  brief.name = GetInst("VisualCodeUIHelper"):GetNewWorkSpaceName()
  brief.VCEnterEnv = UgcDeepCopy(VCEnterEnv)
  brief.workspacePath = path
  self.workspaceDB[workspaceBrief.id] = brief
end

function CodeActorMgr:DeleteWorkSpace(workspaceId)
  if not workspaceId then
    return
  end
  self.workspaceDB[workspaceId] = nil
end

function CodeActorMgr:ModifyWorkSpaceName(workspaceId, name)
  if not workspaceId or not self.workspaceDB[workspaceId] then
    return
  end
  self.workspaceDB[workspaceId].name = name
end

function CodeActorMgr:OpenVisualCode(owid)
  self.owid = owid or self.owid
  self:Load()
end

function CodeActorMgr:CloseVisualCode()
  self:Save()
  self.owid = 0
  self.workspaceDB = {}
  self:ReleaseVCWorkSpace()
end

function CodeActorMgr:ExitVisualCode()
end

function CodeActorMgr:ToTable()
  local workspaces = {}
  self:CopyMember(self.workspaceDB, workspaces)
  return workspaces
end

function CodeActorMgr:ToJson()
  return GetInst("UgcFileSystem"):Table2Json(self:ToTable())
end

function CodeActorMgr:CopyMember(src, desc)
  for id, brief in pairs(src) do
    desc[id] = {
      uin = brief.uin,
      owid = brief.owid,
      actorid = brief.actorid,
      id = brief.id,
      name = brief.name,
      actorName = brief.actorName,
      createTime = brief.createTime,
      modifyTime = brief.modifyTime,
      codeline = brief.codeline,
      activate = brief.activate,
      visible = brief.visible,
      workspacePath = brief.workspacePath,
      VCEnterEnv = UgcDeepCopy(brief.VCEnterEnv)
    }
  end
end

function CodeActorMgr:InitFromTable(workspaceDB)
  self.workspaceDB = {}
  self:CopyMember(workspaceDB, self.workspaceDB)
  local invalidWorkSpace = {}
  for id, brief in pairs(self.workspaceDB) do
    local path = self:GetWorkSpacePath(brief.workspacePath)
    if not GetInst("UgcFileSystem"):IsDirExisted(path) then
      print(">>>> @todo CodeActorMgr:InitFromTable Warning id = ", id, path)
      table.insert(invalidWorkSpace, id)
    end
  end
  for i = #invalidWorkSpace, 1, -1 do
    self:DeleteWorkSpace(invalidWorkSpace[i])
    GetInst("CodeAnswerMgr"):DeleteCodeAnswer()
  end
end

function CodeActorMgr:Load()
  if not GetInst("UgcFileSystem"):IsFileExisted(self:GetFilePath()) then
    return false
  end
  local json = GetInst("VCBlockMgr"):ReadFile(self:GetFilePath())
  local info = GetInst("UgcFileSystem"):Json2Table(json)
  self:InitFromTable(info)
  return true
end

function CodeActorMgr:Save()
  local dir = "data/w" .. self.owid .. "/visualcode/"
  if not GetInst("UgcFileSystem"):IsDirExisted(dir) then
    GetInst("UgcFileSystem"):MakeDir(dir)
  end
  local json = GetInst("UgcFileSystem"):Table2Json(self:ToTable())
  if json and json ~= "" then
    GetInst("VCBlockMgr"):SaveFile(self:GetFilePath(), json)
  end
end

function CodeActorMgr:GetFilePath()
  if not self.owid then
    return ""
  end
  return "data/w" .. self.owid .. "/visualcode/courseWorkSpace.db"
end

function CodeActorMgr:GetWorkSpacePath(path)
  if not self.owid then
    return ""
  end
  return string.format("data/w%s%s", self.owid, path)
end

function CodeActorMgr:GetWorkSpaceList()
  return self.workspaceDB
end

function CodeActorMgr:GetWorkSpaceCount()
  local count = 0
  for _, value in pairs(self.workspaceDB) do
    count = count + 1
  end
  return count
end

function CodeActorMgr:GetOneWorkSpace(workspaceId)
  if not workspaceId or not self.workspaceDB[workspaceId] then
    return
  end
  return self.workspaceDB[workspaceId]
end

function CodeActorMgr:LoadVCWorkSpace(workspaceId)
  if not workspaceId or not self.workspaceDB[workspaceId] then
    return
  end
  local brief = self.workspaceDB[workspaceId]
  local json = GetInst("VCBlockMgr"):ReadFile(self:GetWorkSpacePath(brief.workspacePath) .. "workspace.db") or ""
  self.workspace:LoadFromJson(json)
end

function CodeActorMgr:ReleaseVCWorkSpace()
  if not self.workspace then
    return
  end
  self.workspace:ReleaseBlockDB()
  self.workspace = nil
  self.curWorkSpaceId = nil
end

function CodeActorMgr:NewVCWorkSpace()
  local workspace = ClassList.VCWorkSpace.new({})
  workspace.id = VCGenUUIDString()
  return workspace
end

function CodeActorMgr:GetVCWorkSpace(workspaceId)
  if not self.curWorkSpaceId then
    self.workspace = self:NewVCWorkSpace()
    self:LoadVCWorkSpace(workspaceId)
    self.curWorkSpaceId = workspaceId
    return self.workspace
  end
  if self.curWorkSpaceId ~= workspaceId then
    self:ReleaseVCWorkSpace()
    self.workspace = self:NewVCWorkSpace()
    self:LoadVCWorkSpace(workspaceId)
    self.curWorkSpaceId = workspaceId
    return self.workspace
  end
  return self.workspace
end

function CodeActorMgr:GetWorkSpaceDB(actorType, actorId)
  local workspaceList = {}
  for workspaceId, brief in pairs(self.workspaceDB or {}) do
    if actorType == VisualCodeDef.ActorType.UI then
      if actorId == brief.VCEnterEnv.uiid then
        table.insert(workspaceList, brief)
      end
    elseif brief.VCEnterEnv.actorType == actorType and brief.VCEnterEnv.actorId == actorId then
      table.insert(workspaceList, brief)
    end
  end
  return workspaceList
end

function CodeActorMgr:GetTriggerBlockDB(actorType, actorId)
  local triggerDB = {}
  local workspaceList = self:GetWorkSpaceDB(actorType, actorId)
  for idx, brief in ipairs(workspaceList or {}) do
    local count = 1
    local triggers = {}
    local VCWorkSpace
    local mainWorkSpace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
    if mainWorkSpace.id == brief.id then
      VCWorkSpace = mainWorkSpace
    else
      VCWorkSpace = self:GetVCWorkSpace(brief.id)
    end
    local topBlockDB = VCWorkSpace:GetTopBlockDB()
    for id, block in pairs(topBlockDB or {}) do
      if block.Type == VSBlockType.Event then
        local def = GetInst("VisualCodeDataManager"):GetBlockDef(block.ID, block.Type)
        if def then
          table.insert(triggers, GetS(13012) .. count)
          count = count + 1
        end
      end
    end
    table.insert(triggerDB, {
      id = brief.id,
      name = VCWorkSpace.name,
      triggers = triggers
    })
  end
  return triggerDB
end
