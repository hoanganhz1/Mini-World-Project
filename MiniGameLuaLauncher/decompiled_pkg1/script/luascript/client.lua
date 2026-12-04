_G.client_M = {}
local class = _G.class
if not class then
  return
end
local container = _G.container
client_M.msgpack = loadwwwcache("MessagePack")
loadwwwcache("accountcs")
loadwwwcache("errorcodetostring")
local ItemUseSkinDef = loadwwwcache("res.ItemUseSkinDef")
_G.ItemUseSkinDef = ItemUseSkinDef
local ItemSpecial = loadwwwcache("res.ItemSpecial")
client_M.minicoindef = loadwwwcache("res.minicoin")
client_M.minicoindef_ios = loadwwwcache("res.minicoin_ios")
client_M.minicoindef_google = loadwwwcache("res.minicoin_google")
client_M.minicoindef_google_vn = loadwwwcache("res.minicoin_google_vn")
client_M.minicoindef_ios_en = loadwwwcache("res.minicoin_ios_en")
client_M.minicoindef_wo = loadwwwcache("res.minicoin_wo")
client_M.DevConfig = loadwwwcache("res.Developer")
client_M.policyAgeControlConfig = loadwwwcache("res.policyAgeControl")
client_M.DefCache = {}
client_M.http_authkey = "2ddb7619717147439c83ab022e9d4d38"
client_M.account_def = loadwwwcache("account_def")
client_M.online_def = loadwwwcache("online_def")
client_M.__INT32__ = 2147483648
client_M.__UINT32__ = 4294967296

function client_M.qqinfo2vipinfo(qqinfo)
  qqinfo = qqinfo or {}
  local gender = qqinfo.gender or 0
  local nickname = qqinfo.nickname or ""
  local is_blue_vip = qqinfo.is_blue_vip or 0
  local is_blue_year_vip = qqinfo.is_blue_year_vip or 0
  local blue_vip_level = qqinfo.blue_vip_level or 0
  local is_super_blue_vip = qqinfo.is_super_blue_vip or 0
  local is_yellow_vip = qqinfo.is_yellow_vip or 0
  local is_yellow_year_vip = qqinfo.is_yellow_year_vip or 0
  local yellow_vip_level = qqinfo.yellow_vip_level or 0
  local is_super_yellow_vip = qqinfo.is_super_yellow_vip or 0
  local info = {}
  info.vipType = VIP_NONE
  info.vipLevel = 0
  local apiId = GetClientInfo():GetAppId()
  if isQQGame() then
    if is_super_blue_vip ~= 0 then
      if is_blue_year_vip ~= 0 then
        info.vipType = VIP_QQ_BLUEDELUXE_YEARLY
      else
        info.vipType = VIP_QQ_BLUEDELUXE
      end
    elseif is_blue_vip ~= 0 then
      if is_blue_year_vip ~= 0 then
        info.vipType = VIP_QQ_BLUE_YEARLY
      else
        info.vipType = VIP_QQ_BLUE
      end
    end
    info.vipLevel = blue_vip_level
  elseif apiId == 109 then
    if is_super_yellow_vip ~= 0 then
      if is_yellow_year_vip ~= 0 then
        info.vipType = VIP_QQ_YELLOWDELUXE_YEARLY
      else
        info.vipType = VIP_QQ_YELLOWDELUXE
      end
    elseif is_yellow_vip ~= 0 then
      if is_yellow_year_vip ~= 0 then
        info.vipType = VIP_QQ_YELLOW_YEARLY
      else
        info.vipType = VIP_QQ_YELLOW
      end
    end
    info.vipLevel = yellow_vip_level
  end
  info.vipExp = 0
  if info.vipLevel and info.vipLevel > 7 then
    info.vipLevel = 7
  end
  return info
end

client_M.ad_init_flag = false
client_M.already_init_ad_platform_map = {}
client_M.ad_platform_id = nil
client_M.recharge_event_id = "recharge.event"
client_M.StdioRoot = LuaInterface:getStdioRoot()
client_M.clientcfg = {}
cpp_const.ITEM_ID_MINI_COIN = cpp_const.ITEM_ID_MINI_COIN or 10002
require("luascript.clientEx.Account")
client_M.eventcache = {}
client_M.do_not_showloadloop = {
  "share_info",
  "chat_query",
  "not_ok",
  "friend_list",
  "friend_check_newchat",
  "ad_info",
  "ad_show",
  "other_baseinfo_check",
  "ad_platform_id",
  "other_baseinfo",
  "steam_order_new",
  "steam_order_finish",
  "order_check",
  "order_notify",
  "avatar_seat_init",
  "online_report",
  "get_online_report",
  "ad_info_update"
}
for i, v in ipairs(client_M.do_not_showloadloop) do
  client_M.do_not_showloadloop[v] = true
end
client_M.do_not_show_errrocode = {}
for i, v in ipairs({
  ErrorCode.DEV_MAPSTORE_NEED_REFRESH,
  ErrorCode.DEV_MAPBAG_NEED_REFRESH,
  ErrorCode.QUESTION_NOT_SET,
  ErrorCode.DEV_MAPSTORE_CHEST_LEVEL_NOT_ENOUGH,
  ErrorCode.IDCARD_NOT_VALID,
  ErrorCode.IDCARD_AUTH_FAILED,
  ErrorCode.PRECHECK_ACCOUNT_BIND_ALREADY,
  ErrorCode.PRECHECK_SMS_PHONENUM_UIN_NOTRIGHT,
  ErrorCode.PRECHECK_SMS_PHONENUM_TYPE_ERROR,
  ErrorCode.PRECHECK_SMS_EMAIL_TYPE_ERROR,
  ErrorCode.PRECHECK_SMS_EMAIL_UIN_NOTRIGHT,
  ErrorCode.PRECHECK_SMS_PHONENUM_BINDED_DIFF,
  ErrorCode.PRECHECK_SMS_EMAIL_BINDED_DIFF,
  ErrorCode.PRECHECK_SLOWDOWN_PLEASE,
  ErrorCode.PRECHECK_SMS_CLOSE_WINDOWS,
  ErrorCode.PRECHECK_SMS_VERSION_TOO_LOW,
  ErrorCode.CDKEY_REACH_LIMIT_PERDAY_PERUIN,
  ErrorCode.CDKEY_USE_REACH_LIMIT,
  ErrorCode.CDKEY_REACH_LIMIT_GROUP,
  ErrorCode.CDKEY_REACH_LIMIT_TOTAL_PERUIN,
  ErrorCode.CDKEY_REACH_LIMIT_TOTAL,
  ErrorCode.CDKEY_REACH_LIMIT_PERDAY,
  ErrorCode.PRECHECK_IDCARD_AUTHED_OK
}) do
  client_M.do_not_show_errrocode[v] = true
end
client_M.check_iteminfo_full = {
  "homesvr.chest_lot_one",
  "homesvr.chest_lot_ten",
  "homesvr.chest_bonus",
  "homesvr.chest_lingqu_baoxiang",
  "homesvr.chest_trader_buy",
  "shopsvr.item_buy",
  "shopsvr.item_use",
  "shopsvr.item_reclaim_onestep",
  "shopsvr.group_unlock_award",
  "shopsvr.cdkey",
  "shopsvr.ad_finish"
}
for i, v in ipairs(client_M.check_iteminfo_full) do
  client_M.check_iteminfo_full[v] = true
end
require("luascript.clientEx.AccountManager")
require("luascript.clientEx.HomeChestMgr")
require("luascript.clientEx.BuddyInfo")
require("luascript.clientEx.BuddyDetail")
require("luascript.clientEx.FansData")
require("luascript.clientEx.BuddyManager")
require("luascript.clientEx.ClientMgr")
require("luascript.clientEx.SdkManager")
require("luascript.clientEx.CSMgr")
require("luascript.clientEx.UIActorBodyManager")
require("luascript.clientEx.GM")
return require("luascript.clientEx.ServiceAtClientSide")
