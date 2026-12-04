VillagerAttribLuaImpl = ClassNative("VillagerAttribLuaImpl", VillagerAttribLuaBase)

function VillagerAttribLuaImpl:CreateVillagerAttrib(owner, isremote)
  return VillagerAttribLuaImpl.new(owner, isremote)
end
