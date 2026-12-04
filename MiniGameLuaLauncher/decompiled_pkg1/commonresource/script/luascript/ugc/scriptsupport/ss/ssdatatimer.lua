if not SSDataClassBase then
  assert(false)
  return
end
_G.SSDataClassTimer = SSDataClassBase:Class()
SSDataClassTimer.__index = SSDataClassTimer

function SSDataClassTimer:Instance(val)
  local value
  if SSDataClassTimer:CheckValAvailable(val) then
    value = self:Normalize(val)
  elseif type(val) == "table" and SSMgrMiniTimer then
    value = SSMgrMiniTimer:NewTimer(val)
  end
  if not value then
    if val then
      print("SS ERROR! data timer, val -> value failed!", val)
    end
    return nil
  end
  local ins = {}
  setmetatable(ins, self)
  ins.value = value
  return ins
end

function SSDataClassTimer:Release()
  if self.value and SSMgrMiniTimer then
    SSMgrMiniTimer:DelTimer(self.value)
  end
end

function SSDataClassTimer:Normalize(val)
  if not self:CheckValAvailable(val) then
    return nil
  end
  return tonumber(val)
end

function SSDataClassTimer:CheckValAvailable(val)
  val = tonumber(val)
  return val and 0 < val or false
end

function SSDataClassTimer:GetValueDesc(val)
  val = val or self.value
  val = tonumber(val)
  if val then
    local desc = tostring(val)
    if SSMgrMiniTimer then
      local time = SSMgrMiniTimer:GetTimerTime(val)
      if time then
        local content = "[color=#ce96415](" .. tostring(time) .. "s)[/color]"
        desc = desc .. content
      end
    end
    return desc
  end
end
