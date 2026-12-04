if not SSDataClassPos then
  assert(false)
  return
end
if not SSDataClassArea then
  assert(false)
  return
end
if not SSDataClassAreaIns then
  assert(false)
  return
end
if not SSMgrClassBase then
  assert(false)
  return
end
_G.SSMgrClassArea = SSMgrClassBase:Class()
SSMgrClassArea.__index = SSMgrClassArea
SSMgrClassArea.datapool = nil
SSMgrClassArea.syncpool = nil

function SSMgrClassArea:Instance()
  local mgr = SSMgrClassBase.Instance(self)
  local ins = {}
  ins._mgr = mgr
  setmetatable(ins, {
    __index = function(t, k)
      if t._mgr[k] then
        return t._mgr[k]
      end
      local areaMgr = CurWorld and CurWorld.getSceneAreaMgr and CurWorld:getSceneAreaMgr()
      local f = areaMgr and areaMgr[k]
      if type(f) == "function" then
        return function(self, ...)
          return f(areaMgr, ...)
        end
      end
    end,
    __newindex = function(t, k, v)
      t._mgr[k] = v
    end
  })
  ins.syncpool = {}
  return ins
end

function SSMgrClassArea:InitData()
  self.datapool = {}
  SSMgrClassBase.InitData(self)
end

function SSMgrClassArea:CalcNewAreaid()
  local newareaid = os.time() % 90000000 * 10
  repeat
    newareaid = newareaid + 1
  until not self.datapool[newareaid]
  return newareaid
end

function SSMgrClassArea:New(areadata, syncFlag)
  if syncFlag == nil then
    syncFlag = true or syncFlag
  end
  local newareaid = self:CalcNewAreaid()
  if self:NewByAreaid(newareaid, areadata, syncFlag) then
    return newareaid
  end
end

function SSMgrClassArea:Del(areaid)
  local areainfo = self.datapool[areaid]
  if not areainfo then
    return
  end
  local syncFlag = areainfo.syncFlag
  self.datapool[areaid] = nil
  if syncFlag then
    self:SetSync(areaid)
  end
end

function SSMgrClassArea:NewByAreaid(areaid, areadata, syncFlag)
  if syncFlag == nil then
    syncFlag = true or syncFlag
  end
  if not areaid or self.datapool[areaid] then
    print("SS ERROR! mgr area, new area, areaid is exist!", areaid)
    return false
  end
  areadata = SSDataClassArea:Normalize(areadata)
  if not areadata then
    return false
  end
  local areainfo = {
    id = areaid,
    data = copy_table(areadata),
    syncFlag = syncFlag
  }
  self.datapool[areaid] = areainfo
  if syncFlag then
    self:SetSync(areaid)
  end
  return true
end

function SSMgrClassArea:GetAreaData(areaid)
  local areainfo = self.datapool[areaid]
  if areainfo then
    return areainfo.data
  end
end

function SSMgrClassArea:SetAreaData(areaid, areadata)
  local areainfo = self.datapool[areaid]
  if not areainfo then
    print("SS ERROR! mgr area, set area, areaid is not found!", areaid)
    return false
  end
  local olddata = areainfo.data
  local syncFlag = areainfo.syncFlag
  areadata = SSDataClassArea:Normalize(areadata)
  if not areadata then
    return false
  end
  if SSDataClassArea:CheckAreaSame(olddata, areadata) then
    return true
  end
  areainfo.data = copy_table(areadata)
  if syncFlag then
    self:SetSync(areaid)
  end
  return true
end

function SSMgrClassArea:GetAreaDataByVal(val)
  if SSDataClassAreaIns:CheckValAvailable(val) then
    return self:GetAreaData(val)
  elseif SSDataClassArea:CheckValAvailable(val) then
    return val
  end
end

function SSMgrClassArea:ReloadAreaRect(areaid, areadata)
  if not areaid then
    print("SS ERROR! mgr area, reload area, areaid is nil")
    return false
  end
  if self.datapool[areaid] then
    return self:SetAreaData(areaid, areadata)
  end
  return self:NewByAreaid(areaid, areadata)
end

function SSMgrClassArea:CheckPosInside(areaid, pos)
  local areadata = self:GetAreaData(areaid)
  if not areadata then
    return false
  end
  pos = SSDataClassPos:Normalize(pos)
  if not pos then
    return false
  end
  return SSDataClassArea:CheckPosInAreadata(areadata, pos)
end

function SSMgrClassArea:FindAreaByPos(pos)
  pos = SSDataClassPos:Normalize(pos)
  if not pos then
    return nil
  end
  for areaid, areainfo in pairs(self.datapool) do
    local areadata = areainfo.data
    if SSDataClassArea:CheckPosInAreadata(areadata, pos) then
      return areaid
    end
  end
end

function SSMgrClassArea:CalcAreaCenterPos(areaid)
  local areadata = self:GetAreaData(areaid)
  if not areadata then
    return nil
  end
  return SSDataClassArea:CalcCenterAreadata(areadata)
end

function SSMgrClassArea:AreaMove(areaid, x, y, z)
  local areadata = self:GetAreaData(areaid)
  if not areadata then
    return nil
  end
  return SSDataClassArea:MoveAreadata(areadata, x, y, z)
end

function SSMgrClassArea:AreaScale(areaid, x, y, z)
  local areadata = self:GetAreaData(areaid)
  if not areadata then
    return nil
  end
  return SSDataClassArea:ScaleAreadata(areadata, x, y, z)
end

function SSMgrClassArea:TickRunning()
  if not self._cptr then
    self._cptr = CurWorld and CurWorld.getSceneAreaMgr and CurWorld:getSceneAreaMgr()
  end
  self:Sync(self._cptr)
end

function SSMgrClassArea:SetSync(areaid)
  self.syncpool[areaid] = true
  local areaMgr = CurWorld and CurWorld:getSceneAreaMgr()
  if areaMgr then
    self:Sync(areaMgr)
  end
end

local function syncResize(areaMgr, areaid, areadata)
  local posbeg, posend = areadata.posbeg, areadata.posend
  return areaMgr:ResizeSceneAreaRect(areaid, posbeg.x, posbeg.y, posbeg.z, posend.x, posend.y, posend.z)
end

local function syncNew(areaMgr, areaid, areadata)
  local posbeg, posend = areadata.posbeg, areadata.posend
  return areaMgr:ReloadAreaRect(areaid, posbeg.x, posbeg.y, posbeg.z, posend.x, posend.y, posend.z)
end

local function syncDel(areaMgr, areaid)
  return areaMgr:DestroySceneArea(areaid)
end

function SSMgrClassArea:Sync(areaMgr)
  local areaid = next(self.syncpool)
  while areaid and areaMgr do
    local areadata = self:GetAreaData(areaid)
    local isexist = areaMgr:CheckAreaExist(areaid)
    local ret = true
    if areadata then
      if isexist then
        ret = syncResize(areaMgr, areaid, areadata)
      else
        ret = syncNew(areaMgr, areaid, areadata)
      end
    elseif isexist then
      ret = syncDel(areaMgr, areaid)
    end
    if not ret then
      print("SS ERROR! mgr area, sync failed! areaid=" .. tostring(areaid) .. ", areadata=" .. data_to_string(areadata))
    end
    local nextareaid = next(self.syncpool, areaid)
    self.syncpool[areaid] = nil
    areaid = nextareaid
  end
end

function SSMgrClassArea:ToRunMode()
  for k, v in pairs(self.datapool) do
    self:SetSync(k)
  end
end

function SSMgrClassArea:ToEditMode()
  local SSLibBufferArea = SSMgrResource and SSMgrResource:GetBufferAreaIns()
  if SSLibBufferArea then
    for areaid, _ in pairs(SSLibBufferArea.datapool) do
      if self.datapool[areaid] then
        self:Del(areaid)
      end
    end
    SSLibBufferArea:Clean()
  end
end

function SSMgrClassArea:LeaveWorld(owid, reset)
  self.syncpool = {}
  self.datapool = {}
  self._cptr = nil
  SSMgrClassBase.LeaveWorld(self, owid, reset)
end

function g_SSMgrClassArea_NewArea(startX, startY, startZ, endX, endY, endZ)
  if SSMgrArea then
    local areadata = {
      posbeg = {
        x = startX,
        y = startY,
        z = startZ
      },
      posend = {
        x = endX,
        y = endY,
        z = endZ
      }
    }
    return SSMgrArea:New(areadata, true)
  end
  return 0
end
