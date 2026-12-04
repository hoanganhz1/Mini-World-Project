if not class then
  return
end
class.define("VCMathLogic", {
  constructor = function(self)
  end,
  mathExtractOpt = function(self, v1, v2)
    if type(v1) ~= "number" or type(v2) ~= "number" then
      return
    end
    if v2 % 2 == 0 and v1 <= 0 then
      return
    end
    return v1 ^ (1 / v2)
  end,
  mathUnFixedBaseLog = function(self, v1, v2)
    if type(v1) ~= "number" or type(v2) ~= "number" then
      return
    end
    if v1 <= 0 or v1 == 1 then
      return
    end
    return math.log10(v2) / math.log10(v1)
  end,
  mathXor = function(self, v1, v2)
    local xor1 = not v1 and v2
    local xor2 = not v2 and v1
    return xor1 or xor2
  end,
  logicCompareTable = function(self, v1, v2)
    if type(v1) ~= "table" or type(v2) ~= "table" then
      return false
    end
    if v1.val == nil or v1.stype == nil or v2.val == nil or v2.stype == nil then
      return false
    end
    if table.equal(v1, v2) then
      return true
    end
    return false
  end,
  mathArithmetic = function(self, fn, ...)
    local params = {
      ...
    }
    local paramsNum = select("#", ...)
    if paramsNum < 3 or paramsNum % 2 == 0 then
      return nil
    end
    for i = 1, paramsNum do
      if params[i] == nil then
        return nil
      elseif params[i] == "/" and params[i + 1] == 0 then
        return nil
      end
    end
    if fn then
      return fn()
    end
    return nil
  end,
  mathAdd = function(self, v1, v2)
    if v1 == nil or v2 == nil then
      return nil
    end
    return v1 + v2
  end,
  mathSub = function(self, v1, v2)
    if v1 == nil or v2 == nil then
      return nil
    end
    return v1 - v2
  end,
  mathMultiply = function(self, v1, v2)
    if v1 == nil or v2 == nil then
      return nil
    end
    return v1 * v2
  end,
  mathDivide = function(self, v1, v2)
    if v1 == nil or v2 == nil or v2 == 0 then
      return nil
    end
    return v1 / v2
  end,
  round = function(self, v1)
    if v1 == nil then
      return nil
    end
    return math.floor(v1 + 0.5)
  end,
  floor = function(self, v1)
    if v1 == nil then
      return nil
    end
    return math.floor(v1)
  end,
  ceil = function(self, v1)
    if v1 == nil then
      return nil
    end
    return math.ceil(v1)
  end,
  deg = function(self, v1)
    if v1 == nil then
      return nil
    end
    return math.deg(v1)
  end,
  rad = function(self, v1)
    if v1 == nil then
      return nil
    end
    return math.rad(v1)
  end,
  abs = function(self, v1)
    if v1 == nil then
      return nil
    end
    return math.abs(v1)
  end,
  sqrt = function(self, v1)
    if v1 == nil or v1 < 0 then
      return nil
    end
    return math.sqrt(v1)
  end,
  tostring = function(self, v1)
    if v1 == nil then
      return nil
    end
    if type(v1) == "number" then
      local v = math.floor(math.abs(v1) * 100000 + 0.1) / 100000
      if v1 < 0 then
        v1 = -v
      else
        v1 = v
      end
      return "" .. v1
    end
    return tostring(v1)
  end,
  max = function(self, v1, v2)
    if v1 == nil or v2 == nil then
      return nil
    end
    return math.max(v1, v2)
  end,
  min = function(self, v1, v2)
    if v1 == nil or v2 == nil then
      return nil
    end
    return math.min(v1, v2)
  end,
  pow = function(self, v1, v2)
    if v1 == nil or v2 == nil then
      return nil
    end
    return math.pow(v1, v2)
  end,
  ldexp = function(self, v1, v2)
    if v1 == nil or v2 == nil then
      return nil
    end
    return math.ldexp(v1, v2)
  end,
  mod = function(self, v1, v2)
    if v1 == nil or v2 == nil or v2 == 0 then
      return nil
    end
    return math.mod(v1, v2)
  end,
  random = function(self, v1, v2)
    if v1 == nil or v2 == nil then
      return nil
    end
    if v2 < v1 then
      return math.random(v2, v1)
    else
      return math.random(v1, v2)
    end
  end,
  divAndFloor = function(self, v1, v2)
    if v1 == nil or v2 == nil or v2 == 0 then
      return nil
    end
    return math.floor(v1 / v2)
  end,
  concat = function(self, ...)
    local params = {
      ...
    }
    local tb = {}
    local insert = table.insert
    local paramsNum = select("#", ...)
    for i = 1, paramsNum do
      if params[i] ~= nil then
        insert(tb, params[i])
      end
    end
    if 0 < #tb then
      return table.concat(tb)
    else
      return nil
    end
  end,
  compareGreater = function(self, v1, v2)
    if v1 == nil or v2 == nil then
      return false
    end
    return v2 < v1
  end,
  compareGreaterEqual = function(self, v1, v2)
    if v1 == nil or v2 == nil then
      return false
    end
    return v2 <= v1
  end,
  compareLess = function(self, v1, v2)
    if v1 == nil or v2 == nil then
      return false
    end
    return v1 < v2
  end,
  compareLessEqual = function(self, v1, v2)
    if v1 == nil or v2 == nil then
      return false
    end
    return v1 <= v2
  end,
  equal = function(self, v1, v2)
    if v1 == nil or v2 == nil then
      return false
    end
    return v1 == v2
  end,
  notEqual = function(self, v1, v2)
    if v1 == nil or v2 == nil then
      return false
    end
    return v1 ~= v2
  end,
  sin = function(self, v1)
    if v1 == nil then
      return nil
    end
    return math.sin(v1)
  end,
  cos = function(self, v1)
    if v1 == nil then
      return nil
    end
    return math.cos(v1)
  end,
  tan = function(self, v1)
    if v1 == nil then
      return nil
    end
    return math.tan(v1)
  end,
  tanAngle2Rad = function(self, v1)
    if v1 == nil then
      return nil
    end
    v1 = v1 % 180
    if v1 == 90 then
      return nil
    end
    return math.rad(v1)
  end,
  log10 = function(self, v1)
    if v1 == nil or v1 <= 0 then
      return nil
    end
    return math.log10(v1)
  end,
  log = function(self, v1)
    if v1 == nil or v1 <= 0 then
      return nil
    end
    return math.log(v1)
  end
}, class.Base)
