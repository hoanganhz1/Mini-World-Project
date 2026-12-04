_G.ABTestConst = {
  E_ABState = {
    INIT_ATTR = "INIT_ATTR",
    INIT_DATA = "INIT_DATA",
    WAIT = "WAIT",
    NORMAL = "NORMAL"
  },
  E_ABTestSource = {Account = "Account", Device = "Device"},
  E_ABparamType = {Header = "t1", Body = "t2"},
  E_ABProject = {
    MiniCn = "minicn",
    MiniOvs = "miniovs",
    StarCn = "starcn",
    StarOvs = "StarOvs"
  },
  E_ABTarget = {Device = "device", Account = "account"},
  E_ABSignVer = {
    V0 = "sign_ver=0",
    V1 = "sign_ver=1",
    V2 = "sign_ver=2",
    UnKnow = ""
  },
  E_ABTestCode = {
    OK = 0,
    Data_Code_Empty = 10,
    Data_Empty = 11,
    Data_Err = 12,
    Data_Code_Err = 51,
    Bad_RequestUin = 54,
    ABData_Old = 1000,
    ABProj_NotExist = 101,
    ABData_NotExist = 102
  },
  E_ABExp = {Exp = "exp", Compare = "compare"}
}
local ABTestUtils = {
  bit = nil,
  Init = function(data, attr)
    bit = {
      band = function(...)
        return LuaInterface:band(...)
      end,
      bor = function(...)
        return LuaInterface:bor(...)
      end,
      lshift = function(...)
        return LuaInterface:lshift(...)
      end,
      rshift = function(...)
        return LuaInterface:rshift(...)
      end
    }
  end,
  Bit = function(flag)
    if 0 <= flag and flag < 32 then
      return bit.lshift(1, flag)
    end
    return 0
  end,
  CheckBit = function(val, flag)
    if val == 0 then
      return false
    end
    local ret = bit.band(val, flag)
    return 0 < ret
  end,
  RecordABTestReq = nil,
  RecordABTestResp = nil,
  CheckResultCommon = nil,
  GetABTestDevice = nil,
  DebugPrint = nil
}

function ABTestUtils.RecordABTestReq(_params, _userData)
  if not TechRecordUtils then
    return
  end
  TechRecordUtils.RecordReq("10000", "ABTest", _params, _userData)
end

function ABTestUtils.RecordABTestResp(_code, _params, _networkData, _userData)
  if not TechRecordUtils then
    return
  end
  TechRecordUtils.RecordResp("10000", "ABTest", _code, _params, _networkData, _userData)
end

function ABTestUtils.CheckResultCommon(_retStr, source)
  local E_ABTestCode = ABTestConst.E_ABTestCode
  if not _retStr then
    return E_ABTestCode.Data_Empty, "ret_str is nil"
  end
  if not type(_retStr) == "string" then
    return E_ABTestCode.Data_Err, "ret_str is not string"
  end
  if type(_retStr) == "" then
    return E_ABTestCode.Data_Err, "ret_str is empty"
  end
  local ret = JSON:decode(_retStr)
  if not ret then
    DebugABTest("\230\149\176\230\141\174\230\160\188\229\188\143\228\184\141\229\175\185")
    return E_ABTestCode.Data_Err, "ret_str is not json string"
  end
  if not ret.code then
    DebugABTest("\232\191\148\229\155\158code\228\184\186\231\169\186", ret.code)
    return E_ABTestCode.Data_Code_Empty, "invalid code"
  end
  if ret.code ~= E_ABTestCode.OK then
    DebugABTest("\232\191\148\229\155\158code\228\184\141\230\173\163\229\184\184 =", ret.code)
    return ret.code ~= "" and ret.code or E_ABTestCode.Data_Code_Err, "Data_Code_Err"
  end
  if not ret.data or type(ret.data) ~= "table" then
    return E_ABTestCode.Data_Err, "ret.data is not table"
  end
  if _UseABTestV2 and (not ret.data.targets or type(ret.data.targets) ~= "table") then
    return E_ABTestCode.Data_Err, "ret.data is not table"
  end
  return E_ABTestCode.OK, "OK", ret.data
end

function ABTestUtils.GetABTestDevice()
  local str_data
  if GetClientInfo():isAndroid() then
    str_data = InvocationBuilder():setClassName("org/appplay/lib/ClientMethodCommonApi"):setMethodName("getAllABTestData"):setSignature("()Ljava/lang/String;"):build():invokeStatic():getString()
  elseif GetClientInfo():isApple() then
    local isOK, data = luaoc.callStaticMethod("AppCenterManager", "getABTestDeviceAllResult")
    if isOK then
      str_data = data
    end
  end
  return str_data
end

function ABTestUtils.DebugPrint(...)
  MiniLog(...)
end

_G.ABTestUtils = ABTestUtils
