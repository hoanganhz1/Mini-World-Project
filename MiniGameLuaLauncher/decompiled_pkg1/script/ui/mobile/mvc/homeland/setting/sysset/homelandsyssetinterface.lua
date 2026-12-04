local HomeLandSysSetInterface = {}
local mnw = _G.mnw_my_global

function HomeLandSysSetInterface:sayHello()
  self:my_print("HomeLandSysSetInterface:sayHello..")
end

function HomeLandSysSetInterface:__isHadCtrl()
  local ctrl = GetInst("UIManager"):GetCtrl("HomeLandSysSet")
  self.__ctrl = ctrl
  return ctrl
end

function HomeLandSysSetInterface:ResqSetHomeLandManorOperation(ret, userdata)
  if not self:__isHadCtrl() then
    return
  end
  self.__ctrl:ResqSetHomeLandManorOperation(ret, userdata)
end

local __obj = mnw.interface:inherit({HomeLandSysSetInterface})

function HomeLandSysSetCall(funName, ...)
  if not IsEnableHomeLand or not IsEnableHomeLand() then
    return
  end
  if not __obj or not type(__obj.funName) == "function" then
    print("HomeLandSysSetCall error ", tostring(__obj), "-", tostring(funName), "-", ...)
    return
  end
  __obj:my_print("HomeLandSysSetCall-->", funName, ...)
  return __obj[funName](__obj, ...)
end
