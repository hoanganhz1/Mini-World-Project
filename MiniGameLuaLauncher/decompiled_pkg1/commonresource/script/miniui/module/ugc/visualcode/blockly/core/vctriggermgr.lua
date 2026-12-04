local VCTriggerMgr = ClassEx("VCTriggerMgr")
local instance

function VCTriggerMgr:GetInst()
  if instance == nil then
    instance = ClassList.VCTriggerMgr.instance()
  end
  return instance
end

function VCTriggerMgr:Init(param)
  self.owid = 0
  self.uin = 0
  self.actorid = 0
  self.bValid = false
  self.createTime = 0
  self.modifyTime = 0
  self.triggerBlockDB = {}
  self.triggerReferMap = {}
end

function VCTriggerMgr:Open(owid, uin, actorid)
  self.owid = owid
  self.uin = uin
  self.actorid = actorid
  self.bValid = false
  self.bDirty = false
  self.triggerBlockDB = {}
  self.triggerReferMap = {}
  if self:Load() then
    self.bValid = true
    return true
  end
  self.owid = 0
  self.uin = 0
  return false
end

function VCTriggerMgr:SaveAndClose()
  self:Save()
  self:Close()
end

function VCTriggerMgr:Close()
  self.owid = 0
  self.uin = 0
  self.actorid = 0
  self.bValid = false
  self.bDirty = false
  self.triggerBlockDB = {}
  self.triggerReferMap = {}
end

function VCTriggerMgr:Load()
  local function FirstCreate()
    self.createTime = os.time()
    
    self.modifyTime = self.createTime
    self.bValid = true
    self.bDirty = true
    self:Save()
  end
  
  local filename = self:GetPath()
  if not GetInst("UgcFileSystem"):IsFileExisted(filename) then
    FirstCreate()
    return true
  end
  local json = GetInst("VCBlockMgr"):ReadFile(filename)
  local tablecfg = GetInst("UgcFileSystem"):Json2Table(json)
  if not self:InitFromTable(tablecfg) then
    GetInst("VCBlockMgr"):SaveFile(filename .. "." .. os.time(), json)
    FirstCreate()
    return true
  end
  return true
end

function VCTriggerMgr:Save()
  if not self.bValid or not self.bDirty then
    return false
  end
  local json = GetInst("UgcFileSystem"):Table2Json(self:ToTable())
  GetInst("VCBlockMgr"):SaveFile(self:GetPath(), json)
  self.bDirty = false
  return true
end

function VCTriggerMgr:GetPath()
  return GetInst("VCActorMgr"):GetActorTriggerPath(self.actorid)
end

function VCTriggerMgr:CopyMember(src, desc)
  desc.owid = src.owid
  desc.uin = src.uin
  desc.actorid = src.actorid
  desc.createTime = src.createTime
  desc.modifyTime = src.modifyTime
  desc.triggerBlockDB = UgcDeepCopy(src.triggerBlockDB) or {}
  desc.triggerReferMap = UgcDeepCopy(src.triggerReferMap) or {}
end

function VCTriggerMgr:InitFromTable(tablecfg)
  local fromid = UGCGetInst("UGCMgr"):GetCurOwid()
  if not tablecfg.owid or tablecfg.owid ~= self.owid and tablecfg.owid ~= fromid then
    return false
  end
  if not tablecfg.uin or tablecfg.uin ~= self.uin then
    if UGCLuaMgr and UGCLuaMgr:IsInternalUgcTest() then
      return true
    end
    return false
  end
  if not tablecfg.actorid or tablecfg.actorid ~= self.actorid then
    return false
  end
  self:CopyMember(tablecfg, self)
  return true
end

function VCTriggerMgr:ToTable()
  local cfg = {}
  self:CopyMember(self, cfg)
  return cfg
end

function VCTriggerMgr:ConstructTriggerReferCfg(triggerblock)
  local triggerRefer = {}
  triggerRefer.id = VCGenUUIDString()
  triggerRefer.referId = triggerblock.id
  triggerRefer.type = triggerblock.type
  triggerRefer.name = nil
  triggerRefer.blockType = triggerblock.blockType
  triggerRefer.paramid = nil
  triggerRefer.output = 1038
  triggerRefer.leftorright = 1
  triggerRefer.preStatement = VSStatementType.Null
  triggerRefer.nextStatement = VSStatementType.Null
  triggerRefer.parentTriggerId = triggerblock.parentId
  local _msg = triggerblock.extraParam and triggerblock.extraParam[VisualCodeDef.ExtraParamKey.Name]
  triggerRefer.messages = {}
  triggerRefer.messages[1] = {msg = _msg}
  return triggerRefer
end

function VCTriggerMgr:OnCreateTriggerBlock(workspaceId, block)
  local triggerRefer = self:ConstructTriggerReferCfg(block)
  if not self.triggerBlockDB then
    self.triggerBlockDB = {}
  end
  if not self.triggerBlockDB[workspaceId] then
    self.triggerBlockDB[workspaceId] = {}
  end
  table.insert(self.triggerBlockDB[workspaceId], triggerRefer)
  self.bDirty = true
end

function VCTriggerMgr:OnDeleteTriggerBlock(workspaceId, block)
  local id = block.id
  local ret = false
  if self.triggerBlockDB[workspaceId] then
    for i = 1, #self.triggerBlockDB[workspaceId] do
      if self.triggerBlockDB[workspaceId][i].referId == id then
        table.remove(self.triggerBlockDB[workspaceId], i)
        if #self.triggerBlockDB[workspaceId] == 0 then
          self.triggerBlockDB[workspaceId] = nil
        end
        ret = true
        self.bDirty = true
        break
      end
    end
  end
  return ret
end

function VCTriggerMgr:OnDeleteWorkspace(workspaceId)
  if self.triggerBlockDB[workspaceId] then
    self.triggerBlockDB[workspaceId] = nil
    self.triggerReferMap[workspaceId] = nil
    self.bDirty = true
    return true
  end
  return false
end

function VCTriggerMgr:OnModifiedName(workspaceId, blockid, name)
  if self.triggerBlockDB[workspaceId] then
    for i = 1, #self.triggerBlockDB[workspaceId] do
      if self.triggerBlockDB[workspaceId][i].referId == blockid then
        self.triggerBlockDB[workspaceId][i].messages[1] = {msg = name}
        self.bDirty = true
        return true
      end
    end
  end
  return false
end

function VCTriggerMgr:OnDeleteTriggerReferBlock(workspaceId, blockcfg)
  local blockid = blockcfg.id
  if not self.triggerReferMap[workspaceId] then
    return false
  end
  if not self.triggerReferMap[workspaceId][blockid] then
    return false
  end
  self.triggerReferMap[workspaceId][blockid] = nil
  self.bDirty = true
  return true
end

function VCTriggerMgr:OnArgSetValue(workspaceId, blockid, argid, argvalue)
  if not self.triggerReferMap[workspaceId] then
    self.triggerReferMap[workspaceId] = {}
  end
  if not self.triggerReferMap[workspaceId][blockid] then
    self.triggerReferMap[workspaceId][blockid] = {}
  end
  if not self.triggerReferMap[workspaceId][blockid][argid] then
    self.triggerReferMap[workspaceId][blockid][argid] = {}
  end
  self.triggerReferMap[workspaceId][blockid][argid].value = argvalue
  self.bDirty = true
end

function VCTriggerMgr:OnEventPlugToTrigger(workspaceId, eventBlockId, triggerBlockId, isPlug)
  if self.triggerBlockDB[workspaceId] then
    for i = 1, #self.triggerBlockDB[workspaceId] do
      if self.triggerBlockDB[workspaceId][i].referId == eventBlockId then
        if isPlug then
          self.triggerBlockDB[workspaceId][i].parentTriggerId = triggerBlockId
          break
        end
        self.triggerBlockDB[workspaceId][i].parentTriggerId = nil
        break
      end
    end
  end
end

function VCTriggerMgr:GetTriggerBlockDB(indel)
  local curActor = GetInst("VCActorMgr"):GetCurActor()
  if not curActor then
    return nil
  end
  local List = {}
  for workspaceId, info in pairs(self.triggerBlockDB) do
    if workspaceId and info and (not indel or indel and not curActor:IsInDeletedWorkspaceIds(workspaceId)) then
      local triggers = {}
      for i = 1, #info do
        if info[i].parentTriggerId then
        else
          table.insert(triggers, info[i])
        end
      end
      if 0 < #triggers then
        local item = {}
        item.id = workspaceId
        item.name = curActor:GetWorkspaceName(workspaceId)
        item.triggers = triggers
        table.insert(List, item)
      end
    end
  end
  return List
end

function VCTriggerMgr:GetWorkspaceTriggerReferList(workspaceId, triggerId)
  if not triggerId then
    return nil
  end
  if not self.triggerReferMap[workspaceId] then
    return nil
  end
  local List = {}
  for blockid, args in pairs(self.triggerReferMap[workspaceId]) do
    if blockid and args then
      local item = {}
      item.blockid = blockid
      item.args = {}
      for argid, info in pairs(args) do
        if argid and info and info.value and info.value == triggerId then
          table.insert(item.args, argid)
        end
      end
      if #item.args > 0 then
        table.insert(List, item)
      end
    end
  end
  return List
end

function VCTriggerMgr:IsTriggerBlockExisted(triggerBlockId)
  for workspaceId, info in pairs(self.triggerBlockDB) do
    if workspaceId and info and self:IsWorkspaceTriggerBlockExisted(workspaceId, triggerBlockId) then
      return true
    end
  end
  return false
end

function VCTriggerMgr:IsWorkspaceTriggerBlockExisted(workspaceId, triggerBlockId)
  if not workspaceId or not self.triggerBlockDB[workspaceId] then
    return false
  end
  for i = 1, #self.triggerBlockDB[workspaceId] do
    if self.triggerBlockDB[workspaceId][i].referId == triggerBlockId then
      return true
    end
  end
  return false
end

function VCTriggerMgr:IsTriggerReferBlockExisted(workspaceId, blockid)
  if not self.triggerReferMap[workspaceId] then
    return false
  end
  if not self.triggerReferMap[workspaceId][blockid] then
    return false
  end
  return true
end

function VCTriggerMgr:IsTriggerArgValid(workspaceId, blockid, argid)
  if not self.triggerReferMap[workspaceId] then
    return false
  end
  if not self.triggerReferMap[workspaceId][blockid] then
    return false
  end
  if not self.triggerReferMap[workspaceId][blockid][argid] then
    return false
  end
  if not self.triggerReferMap[workspaceId][blockid][argid].value then
    return false
  end
  local triggerId = self.triggerReferMap[workspaceId][blockid][argid].value
  local bValid = self:IsTriggerBlockExisted(triggerId)
  return bValid
end

function VCTriggerMgr:ClearTriggerArgValue(workspaceId, blockid, argid)
  if not self.triggerReferMap[workspaceId] then
    return false
  end
  if not self.triggerReferMap[workspaceId][blockid] then
    return false
  end
  if not self.triggerReferMap[workspaceId][blockid][argid] then
    return false
  end
  self.triggerReferMap[workspaceId][blockid][argid].value = nil
  self.bDirty = true
  return true
end
