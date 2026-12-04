if not SSDataClassBase then
  assert(false)
  return
end
_G.SSDataClassBuff = SSDataClassBase:Class()
SSDataClassBuff.__index = SSDataClassBuff

function SSDataClassBuff:Normalize(val)
  local buffid, bufflvl = self:GetBuffData(val)
  if buffid and 0 < buffid then
    return {id = buffid, lvl = bufflvl}
  end
end

function SSDataClassBuff:CheckValAvailable(val)
  local buffid, bufflvl = self:GetBuffData(val)
  if buffid and 0 < buffid then
    return true
  end
  return false
end

function SSDataClassBuff:GetValueDesc(val)
  val = val or self.value
  val = tonumber(val)
  if val then
    local desc = tostring(val)
    local buffid, bufflvl = self:GetBuffData(val)
    if buffid and bufflvl and DefMgr and DefMgr.isCustomStatus and DefMgr.getStatusDef then
      local definfo
      if DefMgr:isCustomStatus(buffid) then
        definfo = DefMgr:getStatusDef(buffid)
      else
        definfo = DefMgr:getStatusDef(buffid * 1000 + bufflvl)
      end
      if definfo then
        desc = desc .. "#ce96415(" .. definfo.Name .. ")#n"
      end
    end
    return desc
  end
end

function SSDataClassBuff:GetBuffData(val)
  val = val or self.value
  if val then
    local typebuff = type(val)
    if typebuff == "number" then
      local buffid = math.floor(val / 1000)
      local bufflvl = val % 1000
      return buffid, bufflvl
    elseif typebuff == "table" then
      local buffid = tonumber(val.id)
      local bufflvl = tonumber(val.lvl) or 0
      if buffid then
        return buffid, bufflvl
      end
    end
  end
end
