local function isOwner(uin)
  if ROOM_SERVER_RENT ~= GetGameInfo():GetRoomHostType() and not CurWorld:isRemoteMode() and AccountManager:getUin() == uin then
    return true
  end
  return false
end

function standReportFishingStart(toolId)
  local param = {}
  local ret, s1, s2, s3 = userTaskReportGetWorldParam2(nil, param)
  local tb = {}
  tb.game_session_id = get_game_session_id() or "nil"
  tb.cid = param.tureWorldId
  tb.ctype = param.ctype
  tb.extra_type = toolId
  tb.standby1 = s1
  tb.standby2 = s2
  tb.standby3 = s3
  standReportEvent("1003", "USE_FISHING_ROD", "StartFishing", "success", tb)
end

function standReportFishingEnd(fishId, toolId)
  local param = {}
  local ret, s1, s2, s3 = userTaskReportGetWorldParam2(nil, param)
  local tb = {}
  tb.game_session_id = get_game_session_id() or "nil"
  tb.cid = param.tureWorldId
  tb.ctype = param.ctype
  tb.extra_id = fishId
  tb.extra_type = toolId
  tb.standby1 = s1
  tb.standby2 = s2
  tb.standby3 = s3
  standReportEvent("1003", "USE_FISHING_ROD", "FinishFishing", "success", tb)
end

function PoseidonStatueUseReport()
  local param = {}
  local ret, standby1, standby2, standby3 = userTaskReportGetWorldParam2(nil, param)
  local tb = {}
  tb.standby1 = standby1
  tb.standby2 = standby2
  tb.standby3 = standby3
  tb.game_session_id = get_game_session_id()
  tb.cid = param.tureWorldId
  tb.ctype = param.ctype
  standReportEvent("1003", "POSEIDON", "PoseidonInteract", "success", tb)
end

function SurviveReport_TreasureGetReport(dataStr, uin, type)
  if not dataStr then
    return
  end
  local getType = 0
  _, _, getType, _, _ = string.find(dataStr, "^(%d?)x(-?%d*)z(-?%d*)")
  getType = getType and getType or 0
  if isOwner(uin) then
    SurviveReport_TreasureReport(getType, type)
  else
    local content = {
      key = "TreasureReport",
      getType = getType,
      type = type
    }
    SandboxLuaMsg.sendToClient(uin, SANDBOX_LUAMSG_NAME.Survive.SURVIVE_REPORT, content)
  end
end

function SurviveReport_TreasureReport(get, type)
  local tb = {}
  local param = {}
  local _, standby1, standby2, standby3 = userTaskReportGetWorldParam2(nil, param)
  tb.standby1 = standby1
  tb.standby2 = standby2
  tb.standby3 = standby3
  tb.cid = param.tureWorldId
  tb.game_session_id = get_game_session_id()
  tb.ctype = param.ctype
  tb.standby4 = get
  if type == 1 then
    standReportEvent(1003, "TREASURE_MAP", "Get", "success", tb)
  elseif type == 2 then
    standReportEvent(1003, "TREASURE_MAP", "Use", "success", tb)
  end
end

function SharkSpawnReport(source)
  local param = {}
  local ret, standby1, standby2, standby3 = userTaskReportGetWorldParam2(nil, param)
  local tb = {}
  tb.standby1 = standby1
  tb.standby2 = standby2
  tb.standby3 = standby3
  tb.standby4 = source
  tb.game_session_id = get_game_session_id()
  tb.cid = param.tureWorldId
  tb.ctype = param.ctype
  standReportEvent("1003", "SHARK", "Born", "success", tb)
end

function SharkDieReport(source)
  local param = {}
  local ret, standby1, standby2, standby3 = userTaskReportGetWorldParam2(nil, param)
  local tb = {}
  tb.standby1 = standby1
  tb.standby2 = standby2
  tb.standby3 = standby3
  tb.standby4 = source
  tb.game_session_id = get_game_session_id()
  tb.cid = param.tureWorldId
  tb.ctype = param.ctype
  standReportEvent("1003", "SHARK", "Die", "success", tb)
end

function DriftBottleGetUrl()
  local env_ = get_game_env()
  if env_ == 11 then
    return "http://shequ.miniworldplus.com:6055/miniw/bottle"
  elseif env_ == 10 then
    return ""
  elseif env_ == 1 then
    return "http://120.24.64.132:6055/miniw/bottle/"
  elseif env_ == 0 then
    return "http://shequ.mini1.cn:8080/miniw/bottle/"
  elseif env_ == 2 then
  end
  return ""
end

function DriftBottleUpdateLetters(str)
  local url = DriftBottleGetUrl()
  local uin_ = AccountManager:getUin() or 0
  if uin_ < 1000 then
    uin_ = get_default_uin()
  end
  local t = JSON:decode(str)
  local letterTxt
  if t then
    letterTxt = string.format("%s,%s", t.title or "", t.context or "")
  end
  if not (t and t.uin and t.authorname and t.context and t.title) or t.fromDriftBottle == 1 then
    local cuin = 0
    if t then
      cuin = t.uin or 0
    end
    DriftBottleReportClient(uin_, 0, cuin, letterTxt, 3)
    return
  end
  local author = t.uin
  local lang_ = get_game_lang() or "nil"
  local cnty_ = get_game_country() or "nil"
  local base64_encode_jsonStr = ns_http.func.base64_encode(str)
  local key = "cb86b2a814cd477703073fb440386562"
  local cur_time = getServerNow()
  local s2_, s2t_, pure_s2t_ = get_login_sign()
  local auth1 = gFunc_getmd5("" .. cur_time .. s2_ .. uin_)
  local md5 = "" .. auth1 .. "push" .. base64_encode_jsonStr .. key
  local auth = gFunc_getmd5(md5)
  local uploadData = ""
  uploadData = uploadData .. "uin=" .. uin_
  uploadData = uploadData .. "&auth=" .. auth
  uploadData = uploadData .. "&st=" .. pure_s2t_
  uploadData = uploadData .. "&cmd=push"
  uploadData = uploadData .. "&time=" .. cur_time
  uploadData = uploadData .. "&lang=" .. lang_
  uploadData = uploadData .. "&country=" .. cnty_
  uploadData = uploadData .. "&info=" .. base64_encode_jsonStr
  
  local function call_back(ret)
    local ret_t = safe_string2table(ret)
    if ret_t and ret_t.data and ret_t.data.ID then
      DriftBottleReportClient(uin_, ret_t.data.ID, author, letterTxt, 3)
    end
  end
  
  local header = "Content-Type:application/x-www-form-urlencoded"
  ns_http.func.rpc_do_http_post(url, call_back, nil, uploadData, header)
end

function DriftBottleUpdateLettersRemote(uin, str)
  if isOwner(uin) then
    DriftBottleUpdateLetters(str)
  else
    local content = {
      key = "DriftBottleReport",
      str = str
    }
    SandboxLuaMsg.sendToClient(uin, SANDBOX_LUAMSG_NAME.Survive.SURVIVE_REPORT, content)
  end
end

function DriftBottleGetContent(grid, uin)
  local datas
  local num = 0
  local data = {}
  local jsonData = {}
  local _title_jsonstr
  local extra_id = 0
  datas = getkv("driftLetter", "driftLetterContent")
  datas = datas or {}
  num = #datas
  if num <= 0 then
  else
    data = table.remove(datas, num)
    data = data or {}
    setkv("driftLetter", datas, "driftLetterContent")
  end
  if not data.uin then
    local num = DefMgr:getDriftBottleOfficalTextNum()
    if num <= 0 then
      return false
    else
      local index = math.random(1, num)
      local driftDef = DefMgr:getDriftBottleOfficialTextByIndex(index - 1)
      if driftDef then
        jsonData.title = driftDef.title
        jsonData.context = driftDef.context
        jsonData.authorname = driftDef.author
        jsonData.fromDriftBottle = 1
        jsonData.shouldAnonymity = driftDef.shouldAnonymity and 1 or 0
        jsonData.uin = 1000
        jsonData.serviceID = "" .. driftDef.id
        extra_id = jsonData.serviceID
        _title_jsonstr = JSON:encode(jsonData)
        data = jsonData
      end
    end
  else
    data.fromDriftBottle = 1
    extra_id = data.ID
    data.serviceID = extra_id
    data.ID = nil
    _title_jsonstr = JSON:encode(data)
  end
  num = num - 1
  if num <= 0 then
    DriftBottlePullContent(true)
  end
  DriftBottleReportClient(uin, extra_id, data.uin, data.context, 2)
  if _title_jsonstr and grid then
    grid:setUserdataStr(_title_jsonstr)
    return true, _title_jsonstr
  end
  return false, _title_jsonstr
end

function DriftBottlePullContent(force)
  local function call_back(ret)
    local ret_t = safe_string2table(ret)
    
    if not ret_t or ret_t.code ~= 0 then
      return
    end
    local result = ret_t.result
    setkv("driftLetter", result, "driftLetterContent")
  end
  
  if not force then
    local data = getkv("driftLetter", "driftLetterContent")
    if data and 0 < #data then
      return
    end
  end
  local url = DriftBottleGetUrl()
  local uin_ = AccountManager:getUin() or 0
  if uin_ < 1000 then
    uin_ = get_default_uin()
  end
  local lang_ = get_game_lang() or "nil"
  local cnty_ = get_game_country() or "nil"
  local num = 5
  local key = "cb86b2a814cd477703073fb440386562"
  local cur_time = getServerNow()
  local s2_, s2t_, pure_s2t_ = get_login_sign()
  local auth1 = gFunc_getmd5("" .. cur_time .. s2_ .. uin_)
  local md5 = "" .. auth1 .. "pull" .. num .. key
  local auth = gFunc_getmd5(md5)
  local uploadData = ""
  uploadData = uploadData .. "uin=" .. uin_
  uploadData = uploadData .. "&auth=" .. auth
  uploadData = uploadData .. "&st=" .. pure_s2t_
  uploadData = uploadData .. "&cmd=pull"
  uploadData = uploadData .. "&time=" .. cur_time
  uploadData = uploadData .. "&lang=" .. lang_
  uploadData = uploadData .. "&country=" .. cnty_
  uploadData = uploadData .. "&num=" .. num
  local header = "Content-Type:application/x-www-form-urlencoded"
  ns_http.func.rpc_do_http_post(url, call_back, nil, uploadData, header)
end

function DriftBottleReport(uin, extra_id, author_uin, str, type, getType)
  if ROOM_SERVER_RENT ~= GetGameInfo():GetRoomHostType() and not CurWorld:isRemoteMode() and AccountManager:getUin() == uin then
    DriftBottleReportClient(uin, extra_id, author_uin, str, type, getType)
  else
    local content = {
      key = "DriftBottleReportUse",
      type = type,
      extra_id = extra_id,
      author_uin = author_uin,
      get_type = getType,
      str = str
    }
    SandboxLuaMsg.sendToClient(uin, SANDBOX_LUAMSG_NAME.Survive.SURVIVE_REPORT, content)
  end
end

function DriftBottleReportClient(uin, extra_id, author_uin, str, type, getType)
  local tb = {}
  local param = {}
  local _, standby1, standby2, standby3 = userTaskReportGetWorldParam2(nil, param)
  tb.standby1 = standby1
  tb.standby2 = standby2
  tb.standby3 = standby3
  tb.standby4 = str
  tb.cid = param.tureWorldId
  tb.game_session_id = get_game_session_id()
  tb.ctype = param.ctype
  tb.extra_id = extra_id
  tb.extra_id_type = "bottle"
  if author_uin and uin then
    if uin == author_uin then
      tb.standby5 = 0
    else
      tb.standby5 = author_uin
    end
  end
  if type == 1 then
    tb.standby4 = getType
    standReportEvent(1003, "DRIFT_BOTTLE", "Get", "success", tb)
  elseif type == 2 then
    standReportEvent(1003, "DRIFT_BOTTLE", "Open", "success", tb)
  elseif type == 3 then
    standReportEvent(1003, "DRIFT_BOTTLE", "Use", "success", tb)
  end
end

function DriftBottleUseReport(uin, content, type, getType)
  local t = JSON:decode(content)
  if t then
    DriftBottleReport(uin, t.serviceID, t.uin, string.format("%s,%s", t.title or "", t.context or ""), type, getType)
  else
    DriftBottleReport(uin, nil, nil, nil, type, getType)
  end
end

function TransformStoneUseReport()
  local tb = {}
  local param = {}
  local _, standby1, standby2, standby3 = userTaskReportGetWorldParam2(nil, param)
  tb.standby1 = standby1
  tb.standby2 = standby2
  tb.standby3 = standby3
  tb.cid = param.tureWorldId
  tb.game_session_id = get_game_session_id()
  tb.ctype = param.ctype
  standReportEvent("1003", "TRANSFORM_STONE", "Use", "success", tb)
end

function PlayerAndActorVillagerInteractReport(mobId, itemId, status)
  local id = mobId
  local npc_status = 0
  if mobId == 3239 then
    id = 3234
  elseif 3235 <= mobId and mobId <= 3238 then
    id = 3233
  end
  if 2 == status then
    npc_status = 1
  end
  local tb = {}
  local param = {}
  local _, standby1, standby2, standby3 = userTaskReportGetWorldParam2(nil, param)
  tb.standby1 = standby1
  tb.standby2 = standby2
  tb.standby3 = standby3
  tb.standby4 = itemId
  tb.standby5 = 1
  tb.standby6 = 0
  tb.standby7 = 0
  tb.standby8 = npc_status
  tb.cid = param.tureWorldId
  tb.game_session_id = get_game_session_id()
  tb.extra_id = id
  tb.extra_id_type = "NPC"
  standReportEvent("1003", "NPC_INFO", "Npc", "active", tb)
  if 3234 ~= id and 3233 ~= id or 12534 == itemId then
  end
end

function IceRewardPlaceReport(targetID)
  NewBattlePassEventOnTrigger("savevillage")
end

function checkUGCGameNewStarConsumMode(isMode)
  isMode = false
  if not UGCModeMgr or not UGCModeMgr:IsUGCMode() then
    return isMode
  end
  local owid = G_GetFromMapid()
  if CSOWorldMgr and owid then
    if not CSOWorldMgr:findWDescExt(owid) then
      CSOWorldMgr:loadDescExt(owid)
    end
    if CSOWorldMgr:GetWDescExtValue(owid, "GameReviewCostMode") == 1 then
      isMode = true
    end
  end
  return isMode
end
