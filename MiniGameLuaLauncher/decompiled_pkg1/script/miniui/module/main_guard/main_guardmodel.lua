local main_guardModel = Class("main_guardModel", ClassList.UIBaseModel)
local needRefreshView

function main_guardModel:Create(param)
  return ClassList.main_guardModel.new(param)
end

function main_guardModel:Init(param)
  self:ReqGuardStatus(nil, self:handler(self, self.onGuardStatusBack))
end

function main_guardModel:LoadMissionLuaConfig()
  local call_back = self:handler(self, self.MissionLuaConfigCallBack)
  local file_name_, download_ = getLuaConfigFileInfo("mission")
  ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s.mission, call_back, "cdn")
end

function main_guardModel:MissionLuaConfigCallBack(ret)
  local config_parse = {}
  if ret and type(ret) == "table" then
    for k, v in pairs(ret) do
      if type(k) == "number" and type(v) == "table" then
        config_parse[k] = v
      end
    end
    if config_parse[6] then
      GetInst("MainGuardManager").guardRewardList = config_parse[6].mission
    end
    if needRefreshView then
      needRefreshView = false
      main_guardModel:refreshView()
    end
  else
    ShowGameTips("no mission config!")
  end
end

function main_guardModel:handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function main_guardModel:ReqGuardStatus(param, call_back)
  local s1 = http_getS1()
  local url = string.format("%sminiw/mission?act=growthguard_status&%s", g_http_root, s1)
  ns_http.func.rpc(url, call_back, nil, nil, true)
end

function main_guardModel:ReqOpenGuard(param, call_back)
  local s1 = http_getS1()
  local url = string.format("%sminiw/mission?act=growthguard_join&%s", g_http_root, s1)
  ns_http.func.rpc(url, call_back, nil, nil, true)
end

function main_guardModel:ReqSignUp(param, call_back)
  local s1 = http_getS1()
  local url = string.format("%sminiw/mission?act=growthguard_signup&%s", g_http_root, s1)
  ns_http.func.rpc(url, call_back, nil, nil, true)
end

function main_guardModel:ReqGetReward(param, call_back)
  local s1 = http_getS1()
  local url = string.format("%sminiw/mission?act=growthguard_getaward&%s", g_http_root, s1)
  ns_http.func.rpc(url, call_back, nil, nil, true)
end

function main_guardModel:refreshView(val)
  local main_guardAutoGen = GetInst("MiniUIManager"):GetUI("main_guardAutoGen")
  if main_guardAutoGen and main_guardAutoGen.ctrl and main_guardAutoGen.ctrl.view then
    main_guardAutoGen.ctrl.view:refreshView(GetInst("MainGuardManager").status)
  end
end

function main_guardModel:onGuardOpenBack(rec)
  main_guardModel:callBackDataHandler(rec)
  GetInst("MainGuardManager"):checkRedFlag()
end

function main_guardModel:onGuardStatusBack(rec)
  main_guardModel:callBackDataHandler(rec)
  GetInst("MainGuardManager"):checkRedFlag()
end

function main_guardModel:onGetRewardBack(rec)
  main_guardModel:callBackDataHandler(rec)
  if rec and rec.msg and rec.msg.status then
    SetGameRewardFrameInfo(GetS(101308), rec.msg.items, "", nil)
  end
  GetInst("MainGuardManager"):checkRedFlag()
end

function main_guardModel:onSignUpBack(rec)
  main_guardModel:callBackDataHandler(rec)
  GetInst("MainGuardManager"):checkRedFlag()
end

function main_guardModel:callBackDataHandler(rec)
  if rec and rec.ret and rec.ret == 0 then
    local msg = rec and rec.msg and rec.msg.status or rec and rec.msg or {}
    GetInst("MainGuardManager").status.join_status = msg.join_status or 0
    GetInst("MainGuardManager").status.sign_status = msg.sign_status or 0
    GetInst("MainGuardManager").status.sign_count = msg.sign_count or 0
    GetInst("MainGuardManager").status.finish_time = msg.finish_time or 1632369799
    if not GetInst("MainGuardManager").guardRewardList then
      needRefreshView = true
    else
      main_guardModel:refreshView()
    end
  elseif rec and type(rec.msg) == "string" then
    ShowGameTips(rec.msg)
  end
end
