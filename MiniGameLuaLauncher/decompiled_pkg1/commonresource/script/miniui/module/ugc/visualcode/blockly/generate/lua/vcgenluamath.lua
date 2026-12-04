local VCGenLuaMath = Class("VCGenLuaMath")
local instance

function VCGenLuaMath:GetInst()
  if instance == nil then
    instance = ClassList.VCGenLuaMath.instance()
  end
  return instance
end

function VCGenLuaMath:Init()
end

function VCGenLuaMath:Register()
  GetInst("VCGenerateCode"):RegisterGenMethod(self, "math_add")
  GetInst("VCGenerateCode"):RegisterGenMethod(self, "math_sub")
  GetInst("VCGenerateCode"):RegisterGenMethod(self, "math_equal")
  GetInst("VCGenerateCode"):RegisterGenMethod(self, "math_vector3add")
  GetInst("VCGenerateCode"):RegisterGenMethod(self, "math_arithmetic")
  GetInst("VCGenerateCode"):RegisterGenMethod(self, "math_arithmeticEx")
  GetInst("VCGenerateCode"):RegisterGenMethod(self, "math_arithmetic2")
  GetInst("VCGenerateCode"):RegisterGenMethod(self, "math_single")
  GetInst("VCGenerateCode"):RegisterGenMethod(self, "math_double")
  GetInst("VCGenerateCode"):RegisterGenMethod(self, "math_maxmin")
  GetInst("VCGenerateCode"):RegisterGenMethod(self, "math_singleparam")
  GetInst("VCGenerateCode"):RegisterGenMethod(self, "math_mutilparam")
  GetInst("VCGenerateCode"):RegisterGenMethod(self, "math_trianglefunc")
end

function VCGenLuaMath:math_add(cfg, tabCount)
  if not cfg then
    return ""
  end
  local code = ""
  local A = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[1], tabCount)
  local B = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[2], tabCount)
  code = code .. "(" .. A .. " + " .. B .. ")"
  return code
end

function VCGenLuaMath:math_sub(cfg, tabCount)
  if not cfg then
    return ""
  end
  local code = ""
  local A = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[1], tabCount)
  local B = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[2], tabCount)
  code = code .. "(" .. A .. " - " .. B .. ")"
  return code
end

function VCGenLuaMath:math_equal(cfg, tabCount)
  if not cfg then
    return ""
  end
  local code = ""
  local A = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[1], tabCount)
  local B = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[2], tabCount)
  code = "(" .. A .. " == " .. B .. ")"
  return code
end

function VCGenLuaMath:math_vector3add(cfg, tabCount)
  if not cfg then
    return ""
  end
  local code = {}
  local vector1 = GetInst("VCGenerateCode"):input_vec3(cfg.messages[1].args[1], tabCount)
  local vector2 = GetInst("VCGenerateCode"):input_vec3(cfg.messages[2].args[1], tabCount)
  local x = vector1[1] + vector2[1]
  local y = vector1[2] + vector2[2]
  local z = vector1[3] + vector2[3]
  code = {
    x,
    y,
    z
  }
  return code
end

function VCGenLuaMath:math_arithmetic(cfg, tabCount)
  if not cfg then
    return ""
  end
  local code = ""
  local A = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[1], tabCount)
  local operate = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[2], tabCount)
  local B = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[3], tabCount)
  local fnName
  if operate == "+" then
    fnName = "mathAdd"
  elseif operate == "-" then
    fnName = "mathSub"
  elseif operate == "*" then
    fnName = "mathMultiply"
  elseif operate == "/" then
    fnName = "mathDivide"
  end
  if fnName then
    code = "Trigger.VCMathLogic:" .. fnName .. "(" .. A .. "," .. B .. ")"
  else
    code = "(" .. A .. operate .. B .. ")"
  end
  return code
end

function VCGenLuaMath:math_arithmeticEx(cfg, tabCount)
  if not cfg then
    return ""
  end
  local code = ""
  if cfg.messages[1] and cfg.messages[1].args then
    local paramsStr = ""
    local formula = ""
    for i = 1, #cfg.messages[1].args do
      local value = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[i], tabCount)
      if i % 2 == 0 then
        paramsStr = paramsStr .. ",'" .. tostring(value) .. "'"
      else
        paramsStr = paramsStr .. "," .. tostring(value)
      end
      formula = formula .. value
    end
    code = "Trigger.VCMathLogic:mathArithmetic(function () return " .. formula .. "   end " .. paramsStr .. ")"
  end
  return code
end

function VCGenLuaMath:math_arithmetic2(cfg, tabCount)
  if not cfg then
    return ""
  end
  local operate = cfg.actionName
  if not operate or operate == "" then
    return "nil"
  end
  if operate == "/" then
    local A = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[1], tabCount)
    local B = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[2], tabCount)
    return "Trigger.VCMathLogic:divAndFloor(" .. A .. "," .. B .. ")"
  elseif operate == ".." and cfg.messages[1] and cfg.messages[1].args then
    local paramsStr = ""
    for i = 1, #cfg.messages[1].args do
      local value = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[i], tabCount)
      if 1 < i then
        paramsStr = paramsStr .. "," .. tostring(value)
      else
        paramsStr = tostring(value)
      end
    end
    return "Trigger.VCMathLogic:concat(" .. paramsStr .. ")"
  end
  local code = ""
  local A = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[1], tabCount)
  local B = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[2], tabCount)
  if A == "nil" and B == "nil" then
    code = "nil"
  elseif A == "nil" then
    code = code .. "(" .. B .. ")"
  elseif B == "nil" then
    code = code .. "(" .. A .. ")"
  else
    code = code .. "(" .. A .. operate .. B .. ")"
  end
  return code
end

function VCGenLuaMath:math_single(cfg, tabCount)
  if not cfg then
    return "nil"
  end
  local funcname = cfg.actionName
  if not funcname or funcname == "" then
    return "nil"
  end
  local code = ""
  local A = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[1], tabCount)
  code = funcname .. "(" .. A .. ")"
  if A == "nil" then
    return "nil"
  end
  if funcname == "tostring" then
    return "Trigger.VCMathLogic:tostring(" .. A .. ")"
  elseif funcname == "math.abs" then
    return "Trigger.VCMathLogic:abs(" .. A .. ")"
  end
  code = funcname .. "(" .. A .. ")"
  return code
end

function VCGenLuaMath:math_double(cfg, tabCount)
  if not cfg then
    return ""
  end
  local funcname = cfg.actionName
  if not funcname or funcname == "" then
    return "nil"
  end
  local code = ""
  local A = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[1], tabCount)
  local B = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[2], tabCount)
  if funcname == "math.pow" then
    return "Trigger.VCMathLogic:pow(" .. A .. ", " .. B .. ")"
  elseif funcname == "math.ldexp" then
    return "Trigger.VCMathLogic:ldexp(" .. A .. ", " .. B .. ")"
  elseif funcname == "math.mod" then
    return "Trigger.VCMathLogic:mod(" .. A .. ", " .. B .. ")"
  elseif funcname == "math.random" then
    return "Trigger.VCMathLogic:random(" .. A .. ", " .. B .. ")"
  elseif funcname == "math.log" then
    return "Trigger.VCMathLogic:mathUnFixedBaseLog(" .. A .. ", " .. B .. ")"
  end
  code = funcname .. "(" .. A .. ", " .. B .. ")"
  return code
end

function VCGenLuaMath:math_maxmin(cfg, tabCount)
  if not cfg then
    return ""
  end
  local A = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[1], tabCount)
  local B = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[2], tabCount)
  local mathfunc = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[3], tabCount)
  if not mathfunc or mathfunc == "" then
    return "nil"
  end
  if mathfunc == "math.max" then
    return "Trigger.VCMathLogic:max(" .. A .. ", " .. B .. ")"
  elseif mathfunc == "math.min" then
    return "Trigger.VCMathLogic:min(" .. A .. ", " .. B .. ")"
  end
  local code = mathfunc .. "(" .. A .. ", " .. B .. ")"
  return code
end

function VCGenLuaMath:math_singleparam(cfg, tabCount)
  if not cfg then
    return ""
  end
  local A = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[1], tabCount)
  local func = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[2], tabCount)
  if type(A) ~= "number" and type(func) ~= "string" then
    return
  end
  local code = ""
  if func == "Round" then
    code = "Trigger.VCMathLogic:round(" .. A .. ")"
  elseif func == "math.floor" then
    code = "Trigger.VCMathLogic:floor(" .. A .. ")"
  elseif func == "math.ceil" then
    code = "Trigger.VCMathLogic:ceil(" .. A .. ")"
  elseif func == "math.deg" then
    code = "Trigger.VCMathLogic:deg(" .. A .. ")"
  elseif func == "math.rad" then
    code = "Trigger.VCMathLogic:rad(" .. A .. ")"
  else
    code = func .. "(" .. A .. ")"
  end
  return code
end

function VCGenLuaMath:math_mutilparam(cfg, tabCount)
  if not cfg then
    return ""
  end
  local func = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[1], tabCount)
  local A = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[2], tabCount)
  local B = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[3], tabCount)
  if func == "math.log10" then
    return "Trigger.VCMathLogic:log10(" .. A .. ")"
  elseif func == "math.log" then
    return "Trigger.VCMathLogic:log(" .. A .. ")"
  end
  local code = ""
  if B and B ~= "" then
    code = func .. "(" .. A .. ", " .. B .. ")"
  else
    code = func .. "(" .. A .. ")"
  end
  return code
end

function VCGenLuaMath:math_trianglefunc(cfg, tabCount)
  if not cfg then
    return ""
  end
  local func = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[1], tabCount)
  local A = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[2], tabCount)
  local B = GetInst("VCGenerateCode"):input_value(cfg.messages[1].args[3], tabCount)
  local code = ""
  if B == "math.deg" then
    if func == "math.tan" then
      A = "Trigger.VCMathLogic:tanAngle2Rad(" .. A .. ")"
    else
      A = "Trigger.VCMathLogic:rad(" .. A .. ")"
    end
  end
  if func == "math.sin" then
    code = "Trigger.VCMathLogic:sin(" .. A .. ")"
  elseif func == "math.cos" then
    code = "Trigger.VCMathLogic:cos(" .. A .. ")"
  elseif func == "math.tan" then
    code = "Trigger.VCMathLogic:tan(" .. A .. ")"
  else
    code = func .. "(" .. A .. ")"
  end
  return code
end
