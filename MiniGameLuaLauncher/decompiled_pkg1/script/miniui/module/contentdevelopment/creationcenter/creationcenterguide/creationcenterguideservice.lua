local CreationCenterGuideService = Class("CreationCenterGuideService")
local instance

function CreationCenterGuideService:GetInst()
  if instance == nil then
    instance = ClassList.CreationCenterGuideService.instance()
  end
  return instance
end

function CreationCenterGuideService:Init()
end

function CreationCenterGuideService:ReqToCondition(showType, callback)
  local act = "get_apply_info"
  local gid = gen_gid()
  local loopTag = "file:CreationCenterGuideService - func:ReqToCondition " .. gid
  print(loopTag)
  ShowLoadLoopFrame(true, loopTag)
  
  local function reqResultCallback(retstr)
    local ret = JSON:decode(retstr)
    print("file:CreationCenterGuideService - func:ReqToCondition - reqResultCallback--", ret)
    if ret and ret.code == ErrorCode.OK and ret.data and not GetInst("CreationCenterInterface"):GetMainUIIsClose() then
      if showType == 1 then
        if ret.data.player_cur >= ret.data.player_max and ret.data.map_cur >= ret.data.map_max then
          self:OpenGuideUI(showType)
          if callback then
            callback()
          end
        end
      elseif (showType == 2 or showType == 3) and 1 > ret.data.map_cur then
        self:OpenGuideUI(showType)
        if callback then
          callback()
        end
      end
    end
    HideLoadLoopFrameByTag(loopTag)
  end
  
  ns_http.func.rpc_string_raw_ex(self:getRequireUrl(act), reqResultCallback, nil, nil, false)
end

function CreationCenterGuideService:ReqUserInfoList(uins, callback)
  if uins == nil or type(uins) ~= "table" or #uins == 0 then
    return
  end
  local uinlist = table.concat(uins, ",")
  local myuin = AccountManager:getUin()
  local url = g_http_root_map .. "miniw/profile/?act=getProfileBatch&op_uin_list=" .. uinlist .. "&" .. http_getS1Map(myuin)
  ns_http.func.rpc(url, callback)
end

function CreationCenterGuideService:getRequireUrl(act, param)
  local server = ClientUrl:GetUrlString("HttpDeveloperCenter", "/")
  local web = server .. "/center/creator/"
  local url = string.format("%s?act=%s", web, act or "")
  local s2, s2t, s2tpure = get_login_sign()
  local uin_ = AccountManager:getUin() or get_default_uin()
  local now_ = os.time()
  local lang_ = get_game_lang() or "nil"
  local auth_ = gFunc_getmd5(now_ .. s2 .. uin_)
  local param_pub = string.format("&uin=%s&st=%s&auth=%s&from=%s&language=%s&ct=%s", uin_, s2tpure, auth_, 2, lang_, now_)
  url = url .. param_pub
  if param then
    for key, value in pairs(param) do
      url = url .. "&" .. key .. "=" .. value
    end
  end
  print("[CreationCenterGuideService:getRequireUrl] url:", url)
  return url
end

function CreationCenterGuideService:OpenGuideUI(showType)
  if GetInst("CreationCenterInterface"):GetMainUIIsClose() or not GetInst("MiniUIManager"):IsShown("CreationCenterMain") then
    return
  end
  if GetInst("MiniUIManager"):IsShown("CreationCenterGuide") then
    local guideCtrl = GetInst("MiniUIManager"):GetCtrl("CreationCenterGuide")
    if guideCtrl then
      guideCtrl:ShowGuideUI(showType)
    end
  else
    GetInst("MiniUIManager"):OpenUI("CreationCenterGuide", "miniui/miniworld/CreationCenter", "CreationCenterGuideAutoGen", {showType = showType})
  end
end

function CreationCenterGuideService:CloseGuideUI()
  GetInst("MiniUIManager"):CloseUI("CreationCenterGuideAutoGen")
end

function CreationCenterGuideService:CheckIsToCondition(showType)
  local cfg = GetInst("CreationCenterDataMgr"):GetCreationGuideConfig()
  if not cfg or not cfg.toCondition then
    return
  end
  local isShow = cfg.toCondition.isShow == 1
  local allCount = cfg.toCondition.allCount
  if isShow then
    local uin = AccountManager:getUin() or get_default_uin()
    local havePopCountStr = "havePopCount_ToCondition_" .. uin
    local havePopCount = getkv(havePopCountStr) or 0
    local lastPop0DianTimeStr = "lastPop0DianTime_ToCondition_" .. uin
    local lastPop0DianTime = getkv(lastPop0DianTimeStr) or 0
    local isCanPop = false
    local now = getServerTime()
    local t = os.date("*t", now)
    local taday0dian = os.time({
      year = t.year,
      month = t.month,
      day = t.day,
      hour = 0,
      min = 0,
      sec = 0
    })
    if lastPop0DianTime == 0 then
      isCanPop = true
      havePopCount = 1
    else
      local lastT = os.date("*t", lastPop0DianTime)
      local lastPopNextWeek0dian = lastPop0DianTime + (lastT.wday == 0 and 86400 or (7 - (lastT.wday - 1) + 1) * 86400)
      if allCount > havePopCount then
        if lastPop0DianTime < taday0dian then
          isCanPop = true
          if now > lastPopNextWeek0dian then
            havePopCount = 1
          else
            havePopCount = havePopCount + 1
          end
        end
      elseif allCount <= havePopCount and now > lastPopNextWeek0dian then
        isCanPop = true
        havePopCount = 1
      end
    end
    if isCanPop then
      lastPop0DianTime = taday0dian
      
      local function callback()
        setkv(havePopCountStr, havePopCount)
        setkv(lastPop0DianTimeStr, lastPop0DianTime)
      end
      
      self:ReqToCondition(showType, callback)
    end
  end
end

function CreationCenterGuideService:CheckIsNoUpdateWorks(showType)
  local cfg = GetInst("CreationCenterDataMgr"):GetCreationGuideConfig()
  if not cfg or not cfg.bubble then
    return
  end
  local isShow = cfg.bubble.isShow == 1
  if isShow then
    local uin = AccountManager:getUin() or get_default_uin()
    local havePopStr = "havePopBubble_" .. showType .. "_" .. uin
    local havePop = getkv(havePopStr) or false
    if not havePop then
      local function callback()
        setkv(havePopStr, true)
      end
      
      self:ReqToCondition(showType, callback)
    end
  end
end

function CreationCenterGuideService:resetData()
  local uin = AccountManager:getUin() or get_default_uin()
  local havePopCountStr = "havePopCount_ToCondition_" .. uin
  local havePopCount = 0
  local lastPop0DianTimeStr = "lastPop0DianTime_ToCondition_" .. uin
  local lastPop0DianTime = 0
  local havePopStr = "havePopBubble_2_" .. uin
  local havePopStr2 = "havePopBubble_3_" .. uin
  local havePop = false
  setkv(havePopCountStr, havePopCount)
  setkv(lastPop0DianTimeStr, lastPop0DianTime)
  setkv(havePopStr, havePop)
  setkv(havePopStr2, havePop)
end
