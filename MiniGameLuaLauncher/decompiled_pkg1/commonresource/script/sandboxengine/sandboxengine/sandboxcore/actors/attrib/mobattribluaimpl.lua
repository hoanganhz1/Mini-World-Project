MobAttribLuaImpl = ClassNative("MobAttribLuaImpl", MobAttribLuaBase)

function MobAttribLuaImpl:CreateMobAttrib(owner)
  return MobAttribLuaImpl.new(owner)
end
