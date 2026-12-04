local HomelandPetModule_native = HomelandPetModule
local HomelandPetModule_lua = ClassNative("HomelandPetModule", function()
  return HomelandPetModule_native
end)
HomelandPetModule_lua = HomelandPetModule_lua:create()

function HomelandPetModule_lua:callNewLuaFunction(petdata, flag1, flag2)
end
