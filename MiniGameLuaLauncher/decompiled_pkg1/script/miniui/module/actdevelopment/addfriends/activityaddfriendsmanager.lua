local ActivityAddFriendsManager = Class("ActivityAddFriendsManager", ClassList.ActivityBaseManager)
local ret_code = {
  success = 0,
  param_error = 1,
  sign_error = 2,
  no_src_uin = 3,
  no_des_uin = 4,
  to_self = 5,
  is_friend = 6,
  has_apply = 7,
  friend_limit = 8,
  toapply_limit = 9,
  beapply_limit = 10,
  no_data = 11,
  no_apply = 12,
  msg_too_long = 13,
  proxy_error = 14,
  not_friend = 15,
  no_attention = 16,
  has_attention = 17,
  outof_limit = 18,
  page_error = 19,
  attention_limit = 20,
  no_relation = 21,
  token_error = 22,
  content_invalid = 23,
  apply_expired = 24,
  mmsum_error = 25,
  name_auth = 26,
  phone_auth = 27,
  apiid_auth = 28,
  env_not_supper = 29,
  forbidden_status = 30,
  expire_ftoken = 31,
  use_ftoken_too_mush = 32,
  ftoken_has_used = 33,
  invalid_ftoken = 34
}
local instance

function ActivityAddFriendsManager:GetInst()
  if instance == nil then
    instance = ClassList.ActivityAddFriendsManager.instance()
  end
  return instance
end

function ActivityAddFriendsManager:Init()
  self.conf = nil
  self.ftokenAttrs = nil
  self.ret_code = ret_code
end

function ActivityAddFriendsManager:InitUI()
end

function ActivityAddFriendsManager:handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function ActivityAddFriendsManager:SetConfig(config)
  print(" ActivityAddFriendsManager:SetConfig(config) ", config.outside_addfriend)
  if not config.outside_addfriend then
    return
  end
  self.conf = config.outside_addfriend
  if self:isEnd() then
    return
  end
  local nickName = AccountManager:getNickName()
  GetInst("ActivityAddFriendsService"):ReqQueryFtoken(nickName, function(ftoken_attrs)
    if ret and ret.ftoken_attrs then
      self:SetFtokenAttrs(ftoken_attrs)
    end
  end)
end

function ActivityAddFriendsManager:GetFtokenAttrs()
  return self.ftokenAttrs
end

function ActivityAddFriendsManager:SetFtokenAttrs(ret)
  self.ftokenAttrs = ret
end

function ActivityAddFriendsManager:GetShareCodePrefix()
  if self.conf then
    return self.conf.share_text_prefix
  end
  return GetS(104031)
end

function ActivityAddFriendsManager:GetApiidCloseCheck()
  if self.conf then
    local apiId = GetClientInfo():getApiId()
    local apiids = self.conf.apiids
    if apiids and apiids ~= "" then
      local apiidsArr = string.split(apiids, ",")
      for i, id in pairs(apiidsArr) do
        if tostring(id) == tostring(apiId) then
          return true
        end
      end
    end
  end
  return false
end

function ActivityAddFriendsManager:GetOnoff()
  if self.conf and self.conf.onoff == 1 and not self:GetApiidCloseCheck() then
    return true
  end
  return false
end

function ActivityAddFriendsManager:GetFriendbtnOnoff()
  if self.conf and self.conf.friendbtn_onoff == 1 and not self:GetApiidCloseCheck() then
    return true
  end
  return false
end

function ActivityAddFriendsManager:OpenAddFriendsView(param)
  param = param or {}
  print("ActivityAddFriendsManager:ReqConfig callback ", rec)
  GetInst("MiniUIManager"):OpenUI("main_addfriends", "miniui/miniworld/activity_outsideaddfriends", "main_addfriendsAutoGen", param)
  GetInst("MiniUIManager"):PopupUI("main_addfriendsAutoGen")
end

function ActivityAddFriendsManager:clearClipboard()
  if GetClientInfo():isAndroid() then
    threadpool:work(function()
      InvocationBuilder():setClassName("org/appplay/lib/ClientMethodCommonApi"):setMethodName("clearClipboard"):setSignature("()V"):build():invokeStatic()
    end)
  end
end

function ActivityAddFriendsManager:getClipboard()
  if GetClientInfo():isAndroid() then
    threadpool:work(function()
      InvocationBuilder():setClassName("org/appplay/lib/ClientMethodCommonApi"):setMethodName("getClipboard"):setSignature("()V"):build():invokeStatic()
    end)
  end
end

function ActivityAddFriendsManager:OnResume()
  if ClientCurGame and ClientCurGame:isInGame() then
    return
  end
  if self:isEnd() then
    return
  end
  if not AccountManager:isLogin() then
    return
  end
  local prefix_str = GetInst("ActivityAddFriendsManager"):GetShareCodePrefix()
  
  local function sendApplyAdd(clipInfo)
    local clipInfos = string.split(clipInfo, prefix_str)
    if clipInfos[2] and string.len(clipInfos[2]) > 0 then
      local ftoken_attrs = GetInst("ActivityAddFriendsManager"):GetFtokenAttrs()
      if ftoken_attrs and clipInfos[2] == ftoken_attrs.ftoken then
        ShowGameTipsWithoutFilter(GetS(104024))
        return
      end
      GetInst("ActivityAddFriendsService"):ReqApplyFriendByFtoken(clipInfos[2], function(ret)
        if ret.result == 0 then
          if ret.ftoken_attrs.auto_make_friend == 1 then
            GetInst("ActivityAddFriendsManager"):OpenAddFriendsView({
              c_index = 4,
              code = clipInfos[2],
              ret = ret
            })
          else
            ShowGameTipsWithoutFilter(GetS(104018))
            standReportEvent("9929", "FRIEND_AFL_BACKFLOW", "AFLVerification", "view")
          end
        elseif ret.result == ret_code.is_friend then
          GetInst("ActivityAddFriendsManager"):OpenAddFriendsView({
            c_index = 4,
            code = clipInfos[2],
            ret = ret
          })
        elseif ret.result == ret_code.use_ftoken_too_mush then
          ShowGameTipsWithoutFilter(GetS(104022))
          standReportEvent("9929", "FRIEND_AFL_BACKFLOW", "AFLUpperlimit", "view")
        elseif ret.result == ret_code.expire_ftoken then
          ShowGameTipsWithoutFilter(GetS(104021))
          standReportEvent("9929", "FRIEND_AFL_BACKFLOW", "AFLOverdue", "view")
        elseif ret.result == ret_code.has_apply then
          ShowGameTipsWithoutFilter(GetS(104025))
        elseif ret.result == ret_code.friend_limit then
          ShowGameTipsWithoutFilter(GetS(104026))
        elseif ret.result == ret_code.toapply_limit then
          ShowGameTipsWithoutFilter(GetS(104027))
        elseif ret.result == ret_code.beapply_limit then
          ShowGameTipsWithoutFilter(GetS(104028))
        elseif ret.result == ret_code.ftoken_has_used then
          ShowGameTipsWithoutFilter(GetS(104032))
        elseif ret.result == ret_code.invalid_ftoken then
          ShowGameTipsWithoutFilter(GetS(104033))
        elseif ret.result == ret_code.to_self then
          ShowGameTipsWithoutFilter(GetS(104024))
        else
          standReportEvent("9929", "FRIEND_AFL_BACKFLOW", "AFLError", "view")
          ShowGameTipsWithoutFilter(GetS(104020))
        end
      end)
    end
  end
  
  self:getClipboard()
  GetInst("MiniUIScheduler"):regGloabel(function()
    self:getClipboard()
    local clipInfo = GetClientInfo():getClipBoard()
    if prefix_str and clipInfo and clipInfo ~= "" then
      local s, q = string.find(clipInfo, prefix_str)
      if s and q then
        sendApplyAdd(clipInfo)
        self:clearClipboard()
        GetClientInfo():clickCopy(" ")
        self:getClipboard()
      end
    end
  end, 1, 0, nil, false)
end

function ActivityAddFriendsManager:isEnd()
  return not self:GetOnoff()
end
