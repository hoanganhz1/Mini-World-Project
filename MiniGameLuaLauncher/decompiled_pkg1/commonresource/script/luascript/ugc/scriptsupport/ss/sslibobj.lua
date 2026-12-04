if not SSClassVar then
  assert(false)
  return
end
if not SSClassResource then
  assert(false)
  return
end
if not ScriptSupportCtrl then
  assert(false)
  return
end
if not ScriptSupportVariable then
  assert(false)
  return
end
_G.SSLibClassObj = SSClassResource:Class()
SSLibClassObj.__index = SSLibClassObj
SSLibClassObj._version = "1.0"
SSLibClassObj.areapool = nil
SSLibClassObj.syncpool = nil
SSLibClassObj.SYNCMODE = {
  APPEND = 1,
  REMOVE = 2,
  TRANSFORM = 3
}

function SSLibClassObj:Instance(ssvarPool)
  if not ssvarPool then
    return nil
  end
  local ins = SSClassResource.Instance(self, "libobj.data")
  ins.ssvarPool = ssvarPool
  ins.syncpool = {}
  return ins
end

function SSLibClassObj:InitData()
  self.areapool = {}
end

function SSLibClassObj:Clean()
  for _, ssvar in pairs(self.areapool) do
    if ssvar then
      ssvar:Decrement()
    end
  end
  SSClassResource.Clean(self)
end

function SSLibClassObj:LeaveWorld(owid, reset)
  SSClassResource.LeaveWorld(self, owid, reset)
  self.syncpool = {}
end

function SSLibClassObj:Get(vartype, libobjid)
  if vartype == SSClassVar.VARTYPE.AREAINS then
    return self.areapool[libobjid]
  elseif vartype == SSClassVar.VARTYPE.POSITION or vartype == SSClassVar.VARTYPE.CREATURE then
    local val = self:GetValue(vartype, libobjid)
    if val then
      return self.ssvarPool:NewVar(vartype, val)
    end
  end
  return nil
end

function SSLibClassObj:Set(vartype, libobjid, ssvar)
  if vartype == SSClassVar.VARTYPE.AREAINS then
    local oldssvar = self.areapool[libobjid]
    if oldssvar then
      oldssvar:Decrement()
    end
    if ssvar then
      ssvar:Increment()
    end
    self.areapool[libobjid] = ssvar
    self:SetAutoSave()
    return true
  end
  print("SS ERROR! lib obj, set data failed!", vartype, libobjid, ssvar)
  return false
end

function SSLibClassObj:GetValue(vartype, libobjid)
  if vartype == SSClassVar.VARTYPE.AREAINS then
    local ssvar = self.areapool[libobjid]
    if ssvar then
      return ssvar:GetValue()
    end
  elseif vartype == SSClassVar.VARTYPE.POSITION then
    if TriggerObjLibMgr then
      local ret, x, y, z = TriggerObjLibMgr:getXYZByUUID(libobjid, 0, 0, 0)
      if ret then
        local pos = {
          x = x,
          y = y,
          z = z
        }
        return pos
      end
    end
  elseif vartype == SSClassVar.VARTYPE.CREATURE then
    if LivingToolMgr then
      local val = LivingToolMgr:getLivingTool(libobjid)
      local objid = val and val.objid
      if objid and 0 < objid then
        return objid
      end
    end
  elseif vartype == "itemdata" then
    if TriggerObjLibMgr then
      local val = TriggerObjLibMgr:getDropItemByUuid(libobjid)
      local objid = val and val.objid
      if objid and 0 < objid then
        return objid
      end
    end
  else
    print("SS ERROR! lib obj, get value failed!", vartype, libobjid)
  end
  return nil
end

function SSLibClassObj:SetValue(vartype, libobjid, val)
  print("SS ERROR! lib obj, can not setValue!", vartype, libobjid, val)
  return false
end

function SSLibClassObj:GetAreaDataByLibobjid(libobjid)
  if TriggerObjLibMgr then
    local ret, bx, by, bz, ex, ey, ez = TriggerObjLibMgr:getRangeByUUID(libobjid, 0, 0, 0, 0, 0, 0)
    if ret then
      local areadata = {
        posbeg = {
          x = math.min(bx, ex),
          y = math.min(by, ey),
          z = math.min(bz, ez)
        },
        posend = {
          x = math.max(bx, ex),
          y = math.max(by, ey),
          z = math.max(bz, ez)
        }
      }
      return areadata
    end
  end
  return nil
end

function SSLibClassObj:Save(owid)
  local ret = false
  local buffer = {
    version = SSLibClassObj._version,
    datas = {}
  }
  for libobjid, ssvar in pairs(self.areapool) do
    buffer.datas[libobjid] = ssvar:GetPoolIdx()
  end
  return self:SaveData(owid, buffer)
end

function SSLibClassObj:Load(owid, reset)
  local ret = false
  local buffer = self:LoadData(owid)
  if buffer then
    local version = buffer.version
    local datas = buffer.datas
    if version and datas and version == SSLibClassVar._version then
      if not reset then
        for libobjid, poolidx in pairs(datas) do
          local ssvar = self.ssvarPool:GetSSVar(poolidx)
          if not ssvar then
            print("SS ERROR! lib obj, load ssvar failed!", libobjid, ssvar)
          end
          self:Set(SSClassVar.VARTYPE.AREAINS, libobjid, ssvar)
        end
      end
      ret = true
    end
  else
    ret = true
  end
  self:SyncAreas()
  if ret and SSMainManager.isDevelopmentMode then
    print("SSLibObj Load OK")
    print("areapool = " .. data_to_string(self.areapool))
  end
  if not ret then
    print("SS ERROR! load data failed!", owid)
  end
  return ret
end

function SSLibClassObj:Tick()
  self:SyncAreas()
end

function SSLibClassObj:AppendSyncArea(libobjid, libobjid_link, areadata, syncmode)
  local syncinfo = {
    id = libobjid,
    id_link = libobjid_link,
    data = areadata,
    syncmode = syncmode
  }
  table.insert(self.syncpool, syncinfo)
end

function SSLibClassObj:SyncAreas()
  if not next(self.syncpool) then
    return
  end
  for _, syncinfo in pairs(self.syncpool) do
    self:SyncArea(syncinfo.id, syncinfo.id_link, syncinfo.data, syncinfo.syncmode)
  end
  self.syncpool = {}
end

function SSLibClassObj:SyncArea(libobjid, libobjid_link, areadata, syncmode)
  if libobjid <= 0 then
    return
  end
  if syncmode == SSLibClassObj.SYNCMODE.APPEND then
    local ssvar = self.areapool[libobjid]
    local areaid = ssvar and ssvar:GetValue()
    if not areaid and 0 < libobjid_link then
      ssvar = self.areapool[libobjid_link]
      areaid = ssvar and ssvar:GetValue()
      if areaid then
        self:SyncAreaSetAreaid(libobjid, areaid)
      end
    end
    if not areaid then
      ssvar = self:SyncAreaCreate(libobjid, areadata)
      areaid = ssvar and ssvar:GetValue()
      if areaid and 0 < libobjid_link then
        self:SyncAreaSetAreaid(libobjid_link, areaid)
      end
    else
      self:SyncAreaResize(libobjid, areadata)
    end
  elseif syncmode == SSLibClassObj.SYNCMODE.REMOVE then
    self:SyncAreaDestroy(libobjid)
    if 0 < libobjid_link then
      self:SyncAreaDestroy(libobjid_link)
    end
  elseif syncmode == SSLibClassObj.SYNCMODE.TRANSFORM then
    self:SyncAreaResize(libobjid, areadata)
  end
  self:SetAutoSave()
end

function SSLibClassObj:SyncAreaCreate(libobjid, areadata)
  local ssvar = self.ssvarPool:NewVar(SSClassVar.VARTYPE.AREAINS, areadata)
  if not ssvar then
    print("SS ERROR! lib obj, sync area create failed!", libobjid, areadata)
  end
  self:Set(SSClassVar.VARTYPE.AREAINS, libobjid, ssvar)
  return ssvar
end

function SSLibClassObj:SyncAreaDestroy(libobjid)
  local ssvar = self.areapool[libobjid]
  if ssvar then
    ssvar:Decrement()
    self.areapool[libobjid] = nil
  end
end

function SSLibClassObj:SyncAreaSetAreaid(libobjid, areaid)
  local ssvar = self.ssvarPool:NewVar(SSClassVar.VARTYPE.AREAINS, areaid)
  if not ssvar then
    print("SS ERROR! lib obj, sync area setAreaid failed!", libobjid, areaid)
  end
  self:Set(SSClassVar.VARTYPE.AREAINS, libobjid, ssvar)
end

function SSLibClassObj:SyncAreaResize(libobjid, areadata)
  local ssvar = self.areapool[libobjid]
  if ssvar then
    ssvar:SyncData(areadata)
  end
end

function TriggerAreaTool_SyncArea(libobjid, libobjid_link, areadata, syncmode)
  local SSLibObj = SSMgrResource and SSMgrResource:GetObjLibIns()
  if SSLibObj then
    SSLibObj:AppendSyncArea(libobjid, libobjid_link, areadata, syncmode)
  end
end
