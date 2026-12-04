local ActivityAddFriendsService = Class("ActivityAddFriendsService", ClassList.ActivityBaseService)
local instance

function ActivityAddFriendsService:GetInst()
  if instance == nil then
    instance = ClassList.ActivityAddFriendsService.instance()
  end
  return instance
end

function ActivityAddFriendsService:ReqApplyFriendByFtoken(ftoken, callback)
  local src_uin = AccountManager:getUin()
  local cur_time = getServerTime()
  local s2_, s2t_, pure_s2t_ = get_login_sign()
  local token = gFunc_getmd5("" .. cur_time .. s2_ .. src_uin)
  local lang = get_game_lang() or "nil"
  local apiid = GetClientInfo():getApiId() or "nil"
  local country = get_game_country() or "nil"
  local ver = GetClientInfo():clientVersionToStr(GetClientInfo():GetClientVersion()) or "nil"
  local url = CreateFriendRequest("/server/friend"):addparam("apiid", apiid):addparam("cmd", "apply_friend_by_ftoken"):addparam("country", country):addparam("ftoken", ftoken):addparam("lang", lang):addparam("pushchannel", get_push_chat_push_channel()):addparam("s2t", pure_s2t_):addparam("time", cur_time):addparam("token", token):addparam("uin", src_uin):addparam("ver", ver):finish()
  ns_http.func.rpc_string_raw(url, function(retstr)
    local ret = JSON:decode(retstr)
    print("ReqApplyFriendByFtoken ", ret)
    if ret then
      if callback then
        callback(ret)
      end
    else
      ShowGameTips(GetS(4729), 3)
    end
  end)
end

function ActivityAddFriendsService:ReqSetFtokenAttrs(auto_make_friend, callback)
  local src_uin = AccountManager:getUin()
  local cur_time = getServerTime()
  local s2_, s2t_, pure_s2t_ = get_login_sign()
  local token = gFunc_getmd5("" .. cur_time .. s2_ .. src_uin)
  local lang = get_game_lang() or "nil"
  local apiid = GetClientInfo():getApiId() or "nil"
  local country = get_game_country() or "nil"
  local ver = GetClientInfo():clientVersionToStr(GetClientInfo():GetClientVersion()) or "nil"
  local url = CreateFriendRequest("/server/friend"):addparam("auto_make_friend", auto_make_friend):addparam("cmd", "set_ftoken_attrs"):addparam("pushchannel", get_push_chat_push_channel()):addparam("s2t", pure_s2t_):addparam("time", cur_time):addparam("token", token):addparam("uin", src_uin):finish()
  ns_http.func.rpc_string_raw(url, function(retstr)
    local ret = JSON:decode(retstr)
    print("ReqSetFtokenAttrs ", ret)
    if ret then
      if callback then
        callback(ret)
      end
    else
      ShowGameTips(GetS(4729), 3)
    end
  end)
end

function ActivityAddFriendsService:ReqQueryFtoken(nickName, callback)
  local curDate = os.date("%Y%m%d", getServerTime())
  if GetInst("ActivityAddFriendsManager"):GetFtokenAttrs() ~= nil and tostring(GetInst("ActivityAddFriendsManager"):GetFtokenAttrs().cur_date) == tostring(curDate) then
    callback(GetInst("ActivityAddFriendsManager"):GetFtokenAttrs())
    return
  end
  local src_uin = AccountManager:getUin()
  local cur_time = getServerTime()
  local s2_, s2t_, pure_s2t_ = get_login_sign()
  local token = gFunc_getmd5("" .. cur_time .. s2_ .. src_uin)
  local lang = get_game_lang() or "nil"
  local apiid = GetClientInfo():getApiId() or "nil"
  local country = get_game_country() or "nil"
  local ver = GetClientInfo():clientVersionToStr(GetClientInfo():GetClientVersion()) or "nil"
  local url = CreateFriendRequest("/server/friend"):addparam("cmd", "query_ftoken"):addparam("pushchannel", get_push_chat_push_channel()):addparam("s2t", pure_s2t_):addparam("src_name", nickName):addparam("time", cur_time):addparam("token", token):addparam("uin", src_uin):finish()
  ns_http.func.rpc_string_raw(url, function(retstr)
    local ret = JSON:decode(retstr)
    print("ReqQueryFtoken ", ret)
    if ret then
      if ret.result == 0 then
        if callback then
          callback(ret.ftoken_attrs)
        end
        GetInst("ActivityAddFriendsManager"):SetFtokenAttrs(ret.ftoken_attrs)
      else
      end
    else
      ShowGameTips(GetS(4729), 3)
    end
  end)
end

function ActivityAddFriendsService:ReqGetAttrsByFtoken(ftoken, callback)
  local src_uin = AccountManager:getUin()
  local cur_time = getServerTime()
  local s2_, s2t_, pure_s2t_ = get_login_sign()
  local token = gFunc_getmd5("" .. cur_time .. s2_ .. src_uin)
  local lang = get_game_lang() or "nil"
  local apiid = GetClientInfo():getApiId() or "nil"
  local country = get_game_country() or "nil"
  local ver = GetClientInfo():clientVersionToStr(GetClientInfo():GetClientVersion()) or "nil"
  local url = CreateFriendRequest("/server/friend"):addparam("cmd", "get_attrs_by_ftoken"):addparam("ftoken", ftoken):addparam("pushchannel", get_push_chat_push_channel()):addparam("s2t", pure_s2t_):addparam("time", cur_time):addparam("token", token):addparam("uin", src_uin):finish()
  ns_http.func.rpc_string_raw(url, function(retstr)
    local ret = JSON:decode(retstr)
    print("ReqGetAttrsByFtoken ", ret)
    if callback then
      callback(ret)
    end
  end)
end

function ActivityAddFriendsService:ReqPlayerRoomInfo(uin, callback)
  threadpool:work(function()
    local timeout = 10
    local roomDesc = GetInst("RoomService"):ReqQuickUpPlayerRoomInfo(uin, {
      outtime = timeout,
      showLoadLoop = true,
      forceQuickUpCSRoom = true
    })
    if callback then
      callback(roomDesc)
    end
  end)
end
