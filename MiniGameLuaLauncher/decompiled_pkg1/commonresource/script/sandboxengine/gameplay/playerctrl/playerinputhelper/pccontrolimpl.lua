PCControlLuaImpl = ClassNative("PCControlLuaImpl", PCControlLuaBase)

function PCControlLuaImpl:CreatePCControl()
  return PCControlLuaImpl.new()
end
