local SafeCallFuncHelper = Class("SafeCallFuncHelper")
local instance

function SafeCallFuncHelper:GetInst()
  if instance == nil then
    instance = ClassList.SafeCallFuncHelper.instance()
  end
  return instance
end

function SafeCallFuncHelper:Init()
end

function SafeCallFuncHelper:CallFunc(funcName, param)
  if funcName and self[funcName] then
    local func = self[funcName]
    if func then
      return func(self, param)
    else
      MiniLog("Safe Call func error,Func" .. ": " .. funcName .. " not exist")
    end
  end
end

function SafeCallFuncHelper:TestFunc(param)
  MiniLog("Test ok")
  MiniLog(param)
end
