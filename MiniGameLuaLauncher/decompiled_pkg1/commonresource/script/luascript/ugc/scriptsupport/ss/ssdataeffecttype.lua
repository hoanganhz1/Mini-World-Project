if not SSDataClassNumber then
  assert(false)
  return
end
_G.SSDataClassEffectType = SSDataClassNumber:Class()
SSDataClassEffectType.__index = SSDataClassEffectType

function SSDataClassEffectType:GetValueDesc(val)
  val = val or self.value
  val = tonumber(val)
  if val then
    local desc = tostring(val)
    local definfo = DefMgr:getParticleDef(val)
    if definfo then
      desc = desc .. "#ce96415(" .. definfo.Name .. ")#n"
    end
    return desc
  end
end
