TouchControlLuaImpl = ClassNative("TouchControlLuaImpl", TouchControlLuaBase)

function TouchControlLuaImpl:CreateTouchControl()
  return TouchControlLuaImpl.new()
end
