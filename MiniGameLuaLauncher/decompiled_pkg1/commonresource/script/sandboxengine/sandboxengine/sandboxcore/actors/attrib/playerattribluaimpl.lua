PlayerLevelModeLuaImpl = ClassNative("PlayerLevelModeLuaImpl", PlayerLevelModeLuaBase)

function PlayerLevelModeLuaImpl:CreatePlayerLevelMode(pOwnerAttr)
  return PlayerLevelModeLuaImpl.new(pOwnerAttr)
end

PlayerAttribLuaImpl = ClassNative("PlayerAttribLuaImpl", PlayerAttribLuaBase)

function PlayerAttribLuaImpl:CreatePlayerAttrib(owner, isremote)
  return PlayerAttribLuaImpl.new(owner, isremote)
end
