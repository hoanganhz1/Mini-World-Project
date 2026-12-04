PlayerControlLuaImpl = ClassNative("PlayerControlLuaImpl", PlayerControlLuaBase)

function PlayerControlLuaImpl:CreatePlayerControl()
  return PlayerControlLuaImpl.new()
end

function PlayerControlLuaImpl:setCurShortcutCallBack(pContent)
  local param = pContent:GetParamData()
  self:setCurShortcutBase(param)
end
