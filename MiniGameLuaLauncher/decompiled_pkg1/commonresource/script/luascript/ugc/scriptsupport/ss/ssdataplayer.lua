if not SSDataClassBase then
  assert(false)
  return
end
_G.SSDataClassPlayer = SSDataClassBase:Class()
SSDataClassPlayer.__index = SSDataClassPlayer

function SSDataClassPlayer:GetValueDesc(val)
  val = val or self.value
  val = tonumber(val)
  if val then
    local desc = tostring(val)
    local playername = SSMgrPlayer and SSMgrPlayer:GetPlayerName(val)
    if playername then
      desc = desc .. "#ce96415[" .. playername .. "]#n"
    end
    return desc
  end
end
