local CreditScoreService = Class("CreditScoreService")
local instance

function CreditScoreService:GetInst()
  if instance == nil then
    instance = ClassList.CreditScoreService.instance()
  end
  return instance
end

local appid = 1000

function CreditScoreService:Init()
end

function CreditScoreService:InitReq()
  self:ReqPersonalCenter(function(data)
    if data then
      local creditScoreUrl = data.index
      GetInst("CreditScoreModel"):SetCreditScoreUrl(creditScoreUrl)
    end
  end)
  
  local function ReqLimitAndUrl()
    if not GetInst("CreditScoreModel"):GetActionLimitData() then
      GetInst("CreditScoreService"):ReqActionLimit(function(data)
        if data then
          GetInst("CreditScoreModel"):SetActionLimitData(data)
        end
      end)
    end
    if not GetInst("CreditScoreModel"):GetCreditScore() then
      GetInst("CreditScoreService"):ReqGetCreditScore(function(data)
        if data then
          GetInst("CreditScoreModel"):SetCreditScore(data.score)
        end
      end)
    end
  end
  
  ReqLimitAndUrl()
  GetInst("MiniUIScheduler"):regGloabel(function()
    ReqLimitAndUrl()
  end, 5, 0, nil, false)
end

function CreditScoreService:GetReqUrl(callback)
  local baseUrl = ClientUrl:GetUrlString("HttpCreditScore", "")
  return baseUrl
end

function CreditScoreService:ReqServiceByAct(act, callback, uin_p)
  print("CreditScoreService:ReqServiceByAct")
  local baseUrl = self:GetReqUrl()
  local secretkey
  local env = get_game_env()
  if env == 1 then
    secretkey = "mbW5Wh7@CILChaW^6RqvRJtkntsie3"
  else
    secretkey = "7vbrtqudwf#z6pb&c6m4%j#zujz7g72q"
  end
  local str1 = "appid=%s&channel=%s&country=%s&language=%s&s2t=%s&ts=%s&uin=%s"
  local s2_, s2t_, pure_s2t_ = get_login_sign()
  local apiId = GetClientInfo():getApiId()
  local uin_ = AccountManager:getUin() or get_default_uin()
  local uin = uin_p or uin_
  local createTime_ = CSMgr:getAccountCreateTime()
  local ver_ = GetClientInfo():clientVersionToStr(GetClientInfo():clientVersion()) or "nil"
  local apiid_ = GetClientInfo():getApiId() or "nil"
  local lang_ = get_game_lang() or "nil"
  local cnty_ = get_game_country() or "nil"
  local ts = getServerTime()
  local key = gFunc_getmd5(uin .. secretkey .. pure_s2t_)
  str1 = string.format(str1, appid, apiid_, cnty_, lang_, pure_s2t_, ts, uin)
  local sign = gFunc_getmd5(str1 .. "&" .. key)
  str1 = str1 .. "&sign=" .. sign
  local url = baseUrl .. act .. "?" .. str1
  ShowLoadLoopFrame(true, "CreditScoreService:ReqServiceByAct")
  ns_http.func.rpc_string_raw_ex(url, function(retstr)
    ShowLoadLoopFrame(false)
    local jret, dataTable = pcall(JSON.decode, JSON, retstr)
    if jret == true and dataTable then
      if dataTable then
        if dataTable.code == 0 then
          if callback then
            callback(dataTable.data)
          end
          return
        else
          print(dataTable.message)
        end
      else
        print("ReqServiceByAct dataTable is nil")
      end
    end
    if callback then
      callback(nil)
    end
  end, nil, nil, false)
end

function CreditScoreService:ReqGetCreditScore(callback, uin)
  local sub = "api/v1/score/get"
  self:ReqServiceByAct(sub, callback, uin)
end

function CreditScoreService:ReqPersonalCenter(callback)
  local sub = "api/v1/personal_center/url"
  self:ReqServiceByAct(sub, callback)
end

function CreditScoreService:ReqActionLimit(callback)
  local sub = "api/v1/action_limit/get"
  self:ReqServiceByAct(sub, callback)
end

function CreditScoreService:GetReqWebUrl(url)
  local s2_, s2t_, pure_s2t_ = get_login_sign()
  local secretkey
  local env = get_game_env()
  if env == 1 then
    secretkey = "mbW5Wh7@CILChaW^6RqvRJtkntsie3"
  else
    secretkey = "7vbrtqudwf#z6pb&c6m4%j#zujz7g72q"
  end
  local apiId = GetClientInfo():getApiId()
  local uin_ = AccountManager:getUin() or get_default_uin()
  local createTime_ = CSMgr:getAccountCreateTime()
  local ver_ = GetClientInfo():clientVersionToStr(GetClientInfo():clientVersion()) or "nil"
  local apiid_ = GetClientInfo():getApiId() or "nil"
  local lang_ = get_game_lang() or "nil"
  local cnty_ = get_game_country() or "nil"
  local ts = getServerTime()
  local key = gFunc_getmd5(uin_ .. secretkey .. pure_s2t_)
  local param = string.format("?ts=%s&uin=%s&platform=%s&channel=%s&version=%s&country=%s&lang=%s&ip=%s&session_id=%s&env=%s&secretkey=%s&s2t=%s&portrait=%s", ts, uin_, GetClientInfo():getPlatform(), apiid_, ver_, cnty_, lang_, AccountManager:get_outer_ip_and_delay(), get_session_id(), get_game_env(), key, pure_s2t_, "2")
  url = url .. param
  return url
end

function CreditScoreService:GetTypeTbl()
  self.typeTbl = self.typeTbl or {
    voice = 1,
    chat = 2,
    comment = 3,
    dynamic = 4,
    dynamic_comment = 5,
    mood = 6,
    pet_nickname = 7,
    room_name = 8,
    teamup_name = 9,
    team_voice = 10
  }
  return self.typeTbl
end

function CreditScoreService:GetSubTypeTbl()
  self.subTypeTbl = self.subTypeTbl or {
    player_dynamic = "player_dynamic",
    photo_dynamic = "photo_dynamic",
    share_dynamic = "share_dynamic",
    connect_room_name = "connect_room_name",
    player_center_room_name = "player_center_room_name"
  }
  return self.subTypeTbl
end

function CreditScoreService:CheckLimitAction(action_id)
  if IsOverseasVer() then
    return false
  end
  local score = GetInst("CreditScoreModel"):GetCreditScore()
  local datas = GetInst("CreditScoreModel"):GetActionLimitData()
  local config
  if score and datas then
    for i, v in pairs(datas) do
      if v.action_id == action_id and score >= v.min_score and score <= v.max_score then
        config = v
        break
      end
    end
  end
  if config then
    if action_id == 2 then
      print("CreditScoreService:CheckLimitAction \228\191\161\231\148\168\229\136\134\232\191\135\228\189\142\239\188\140\233\153\144\229\136\182\232\129\138\229\164\169")
      standReportEvent("9930", "DIALOG_LIMIT_POP_UP", "-", "view")
      standReportEvent("9930", "DIALOG_LIMIT_POP_UP", "QueryCreditScore", "view")
      local show_content = config.show_content
      MessageBoxFrame2:Open(8, GetS(111401), show_content, function(btn)
        if btn == "left" then
          standReportEvent("9930", "DIALOG_LIMIT_POP_UP", "QueryCreditScore", "click")
          if GetInst("CreditScoreModel"):GetCreditScoreUrl() then
            local creditScoreUrl = GetInst("CreditScoreModel"):GetCreditScoreUrl()
            local url = GetInst("CreditScoreService"):GetReqWebUrl(creditScoreUrl)
            global_jump_ui(99, url)
          end
        end
      end)
    else
      print("CreditScoreService:CheckLimitAction \228\191\161\231\148\168\229\136\134\232\191\135\228\189\142\239\188\140\233\153\144\229\136\182\232\175\173\233\159\179")
      local sid = "1003"
      standReportEvent(sid, "GAME_VOICE_POP_UP", "-", "view")
      standReportEvent(sid, "GAME_VOICE_POP_UP", "QueryCreditScore", "view")
      local show_content = config.show_content
      MessageBoxFrame2:Open(8, GetS(111401), show_content, function(btn)
        if btn == "left" then
          standReportEvent(sid, "GAME_VOICE_POP_UP", "QueryCreditScore", "click")
          if GetInst("CreditScoreModel"):GetCreditScoreUrl() then
            local creditScoreUrl = GetInst("CreditScoreModel"):GetCreditScoreUrl()
            local url = GetInst("CreditScoreService"):GetReqWebUrl(creditScoreUrl)
            global_jump_ui(99, url)
          end
        end
      end)
    end
    return true
  end
end
