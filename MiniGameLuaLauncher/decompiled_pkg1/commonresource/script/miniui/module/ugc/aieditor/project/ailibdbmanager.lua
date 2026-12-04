local AILibDBManager = ClassEx("AILibDBManager")
local instance

function AILibDBManager:GetInst()
  if instance == nil then
    instance = ClassList.AILibDBManager.instance()
  end
  return instance
end

function AILibDBManager:Init(param)
  self.SerializeMembers = {
    "uin",
    "bindrelation",
    "projectIndex"
  }
  self.uin = nil
  self.opened = false
  self.projectIndex = 1
  self.bindrelation = {}
end

function AILibDBManager:ResetIndex()
  self.projectIndex = 1
end

function AILibDBManager:OpenLib(uin, libdir)
  if self.opened then
    return false
  end
  self.opened = true
  self.uin = uin
  self.libdir = libdir
  self.bindrelation = {}
  self:Load()
  return true
end

function AILibDBManager:CloseLib()
  MiniLog("AIProjectManager:AILibDBManager:CloseLib", self.libdir)
  Log("AIProjectManager:AILibDBManager:CloseLib" .. (self.libdir or ""))
  self.opened = false
  self.uin = nil
  self.bindrelation = {}
end

function AILibDBManager:Load()
  local cfg = GetInst("AIFileManager"):UnSerializeFileToTable(self:GenLibDBFileName())
  if not cfg or not cfg.uin then
    return false
  end
  if cfg.uin ~= self.uin then
    local wdesc = AccountManager:getCurWorldDesc()
    if wdesc then
      local uin = wdesc.realowneruin
      if uin ~= cfg.uin then
        return false
      end
    end
  end
  MiniLog("AIProjectManager:AILibDBManager:Load:", self.libdir)
  Log("AIProjectManager:AILibDBManager:Load" .. (self.libdir or ""))
  self:InitFromTable(cfg)
  return true
end

function AILibDBManager:Save()
  local json = GetInst("AIFileManager"):SerializeToJson(self)
  if not json or json == "" then
    print("AILibDBManager:Failed!")
    return false
  end
  GetInst("AIFileManager"):SaveFile(self:GenLibDBFileName(), json)
  return true
end

function AILibDBManager:InitFromTable(cfg)
  self:CopyMember(cfg, self)
end

function AILibDBManager:CopyMember(src, desc)
  desc.uin = src.uin or desc.uin
  desc.projectIndex = src.projectIndex or desc.projectIndex
  if src.bindrelation then
    desc.bindrelation = UgcDeepCopy(src.bindrelation)
  end
end

function AILibDBManager:GetProjectIndex()
  local index = self.projectIndex
  self.projectIndex = self.projectIndex + 1
  self:Save()
  return index
end

function AILibDBManager:BindActor(projectuuid, actorid, actorfile)
  if not projectuuid or not actorid then
    return false
  end
  if self:IsActorBindedProject(projectuuid, actorid) then
    return false
  end
  self:OnActorModDeleted(actorid)
  if not self.bindrelation[projectuuid] then
    self.bindrelation[projectuuid] = {}
  end
  local item = {}
  item.actorid = actorid
  item.actorfile = actorfile
  table.insert(self.bindrelation[projectuuid], item)
  self:Save()
  return true
end

function AILibDBManager:UnBindActor(projectuuid, actorid, needsave)
  if nil == needsave then
    needsave = true
  end
  if not projectuuid or not actorid then
    return false
  end
  if not self.bindrelation[projectuuid] then
    return false
  end
  for i = 1, #self.bindrelation[projectuuid] do
    if self.bindrelation[projectuuid][i].actorid == actorid then
      table.remove(self.bindrelation[projectuuid], i)
      if needsave then
        self:Save()
      end
      return true
    end
  end
  return false
end

function AILibDBManager:GetActorBindedProjectUUID(actorid)
  if not actorid then
    return nil
  end
  for projectuuid, relationlist in pairs(self.bindrelation) do
    if projectuuid and relationlist then
      for i = 1, #relationlist do
        if relationlist[i].actorid == actorid then
          return projectuuid
        end
      end
    end
  end
  return nil
end

function AILibDBManager:GetProjectBindedActor(projectuuid)
  if not projectuuid then
    return {}
  end
  return self.bindrelation[projectuuid] or {}
end

function AILibDBManager:IsActorBindedProject(projectuuid, actorid)
  if not projectuuid or not not actorid then
    return false
  end
  if not self.bindrelation[projectuuid] then
    return false
  end
  local relation = self.bindrelation[projectuuid]
  for i = 1, #relation do
    if relation[i].actorid == actorid then
      return true
    end
  end
  return false
end

function AILibDBManager:CanDeleteProjectDirect(projectuuid, actorid)
  if not self.bindrelation or not self.bindrelation[projectuuid] then
    return true
  end
  for i = 1, #self.bindrelation[projectuuid] do
    if self.bindrelation[projectuuid][i].actorid ~= actorid then
      return false
    end
  end
  return true
end

function AILibDBManager:OnProjectDeleted(projectuuid)
  if self.bindrelation[projectuuid] then
    self.bindrelation[projectuuid] = nil
    self:Save()
  end
end

function AILibDBManager:OnActorModDeleted(actorid)
  if not actorid then
    return false
  end
  for projectuuid, relationlist in pairs(self.bindrelation) do
    if projectuuid and relationlist then
      for i = #relationlist, 1, -1 do
        if relationlist[i].actorid == actorid then
          table.remove(relationlist, i)
        end
      end
    end
  end
  return true
end

function AILibDBManager:GenLibDBFileName()
  return self.libdir .. "/" .. "libcommon.db"
end
