local class = _G.class
if not class then
  return
end
local container = _G.container
require("luascript.clientEx.ManagerBase")

local function canUseNewCommonParam()
  return httpServer ~= nil and httpServer.g_generateCommonParamForServer ~= nil
end

E_AccountLoginStatus = {
  Init = "Init",
  Login = "Login",
  Logout = "Logout"
}
local advertPlatformId = 0

function InitAdvertisementsSDK(platform_id)
  local ret = GetClientInfo():InitAdvertisementsSDK(platform_id)
  print("[BPAdv]InitAdvertisementsSDK platform_id=", platform_id, ",ret=", ret)
  if ret then
    advertPlatformId = platform_id
  end
  return ret
end

function GetAdvertPlatfromId()
  return advertPlatformId
end

local function RunInThread(func, ...)
  local params = {
    ...
  }
  if threadpool.running ~= nil then
    func(...)
  else
    threadpool:work(function(...)
      func(...)
    end, ...)
  end
end

local refreshTime, refreshTimer
class.define("AccountManager", {
  origin = nil,
  service = nil,
  account = nil,
  accountdata = nil,
  constructor = function(self, service, origin)
    self.service = service
    self.origin = origin
    threadpool:work(function()
      self:loop()
    end)
    threadpool:work(function()
      self:ad_loop()
    end)
    threadpool:work(function()
      self:ad_loop2()
    end)
    threadpool:work(function()
      self:order_loop()
    end)
    threadpool:work(function()
      self:statics_loop()
    end)
    threadpool:work(function()
      self:wegame_loop()
    end)
    threadpool:work(function()
      self:steam_loop()
    end)
    threadpool:work(function()
      self:idcard_loop()
    end)
    threadpool:work(function()
      self:children_protect_loop()
    end)
    threadpool:work(function()
      self:chatpush_loop()
    end)
    threadpool:work(function()
      self:update_SkinCostDef()
    end)
    threadpool:work(function()
      self:device_multi_online_loop()
    end)
    threadpool:work(function()
      self:disconnect_check_login()
    end)
    threadpool:work(function()
      self:account_websocket_keep_connent()
    end)
    service:listento("data.update", function()
      local function refreshFunc(...)
        local code = self:data_update()
        
        if code == ErrorCode.OK then
          self:trigger("postMiniBeanChange")
          self:trigger("postMiniCoinChange")
          self:trigger("postPokedexChange")
        end
        refreshTime = nil
      end
      
      if not refreshTime then
        refreshTime = os.time()
      end
      if refreshTimer then
        GetInst("MiniUIScheduler"):unreg(refreshTimer)
        refreshTimer = nil
      end
      if os.time() - refreshTime <= 1 then
        local refreshTimer = GetInst("MiniUIScheduler"):regGloabel(function(dt)
          if refreshTime and os.time() - refreshTime >= 1 then
            RunInThread(refreshFunc)
          end
        end, 1, 1, 1, false)
      else
        RunInThread(refreshFunc)
      end
    end)
    service:listento("gm.kick", function(info)
      local function callback(data)
        if GoToMainMenu then
          pcall(function()
            GoToMainMenu()
          end)
        end
        MessageBox(14, GetS(10589, os.date("%Y-%m-%d %H:%M", data.FreezeEndTime or 999999999)))
        _G.IgnoreEsc = true
        GetInst("MiniUIScheduler"):regGloabel(function()
          GameDelayExit()
        end, 1, 1, 3, false)
      end
      
      if VoiceAccountFreeze then
        VoiceAccountFreeze(callback, info)
      else
        callback(info)
      end
    end)
    service:listento("device_limit_kick", function(info)
      local version_base_ = GetClientInfo():clientVersionFromStr("0.53.5")
      local version_now_ = GetClientInfo():GetClientVersion()
      if version_base_ <= version_now_ then
        _G.IgnoreEsc = true
        standReportEvent("9901", "POPUP_WINDOW_FORCED_OFFLINE", "-", "view")
        if not GetClientInfo():isApple() then
          standReportEvent("9901", "POPUP_WINDOW_FORCED_OFFLINE", "ConfirmButton", "view")
        end
        MessageBox(GetClientInfo():isApple() and 14 or 4, GetS(71013), function(btn)
          if btn == "center" then
            standReportEvent("9901", "POPUP_WINDOW_FORCED_OFFLINE", "ConfirmButton", "click")
            GetClientApp():GameExit(true)
          end
        end)
      end
    end)
    service:listento("data.capture", function(info)
      if GoToMainMenu then
        pcall(function(info)
          GoToMainMenu(info)
        end)
      end
      _G.IgnoreEsc = true
    end)
    service:listento("mapbag.update", function(Uin, MapID)
      self.cluster.developer.mapbag_info(MapID, true)
    end)
    service:listento("mapstore.update", function(Uin, MapID)
      self.cluster.developer.mapstore_info(Uin, MapID, true)
    end)
    service:listento("mail.update", function()
      pcall(function()
        if mailservice then
          for i = 1, 60 do
            if mailservice.pullingMails == false then
              break
            end
            threadpool:wait(1)
          end
          if mailservice.pullingMails ~= false then
            return
          end
          mailservice.mailsPulled = false
          if ReqGetMailList then
            mailservice.mails = {}
            ReqGetMailList(false)
          end
        end
      end)
    end)
    service:listento("mail.item.notify", function()
      if DefMgr:getStringDef(7304) then
        ShowGameTips(GetS(7304), 3)
      end
    end)
    service:listento("InviteJoinRoom", function(from_uin, ...)
      if BeInviteJoinRoom then
        print("InviteJoinRoom", from_uin, ...)
        BeInviteJoinRoom(from_uin, ...)
      end
    end)
    service:listento("recharge.pc", function(MiniCoin, ZengSong)
      print("\230\128\187\229\133\177\229\133\133\229\128\188:", MiniCoin, " \229\133\182\228\184\173\232\181\160\233\128\129 : ", ZengSong)
      if MessageBox ~= nil and ZengSong and 0 < ZengSong then
        MessageBox(4, "\230\128\187\229\133\177\229\133\133\229\128\188\232\191\183\228\189\160\229\184\129:" .. MiniCoin .. " \229\133\182\228\184\173\232\181\160\233\128\129\232\191\183\228\189\160\229\184\129:" .. ZengSong)
      end
      local code = self:data_update()
      if code == ErrorCode.OK then
        self:trigger("postMiniBeanChange")
        self:trigger("postMiniCoinChange")
        self:trigger("postPokedexChange")
      end
      print("leveldb", self.account and self.account.leveldb)
      if GetInst("UIManager"):GetCtrl("ShopRecharge") then
        GetInst("UIManager"):GetCtrl("ShopRecharge"):Refresh()
      end
    end)
    service:listento("punisher.warning", function(datas)
      if VoiceWarnningCallback then
        VoiceWarnningCallback(datas)
      end
    end)
    service:listento("punisher.mute", function(datas)
      if VoiceMuteCallback then
        VoiceMuteCallback(datas)
      end
    end)
    service:listento("countryauthpi.update", function(tb)
      if self.account then
        self.account:update_countryauthpi(tb.countryauthstatus, tb.countryauthpi)
        if tb.countryauthstatus == 0 then
          if HideIdentityNameAuthFrame then
            HideIdentityNameAuthFrame(true)
          end
          self:do_data_update(true)
          self:policy_limit_login_check_log()
        end
      end
    end)
    service:listento("team", function(tb)
      print("get team websock msg")
      local teamServer = GetInst("TeamupService")
      if teamServer and teamServer.MsgHandler then
        teamServer:MsgHandler(tb.type, tb)
      end
    end)
    service:listento("sys.resetnick.update", function(tb)
      print("get sys.resetnick.update")
      if tb.active180 then
        local contentText = ""
        if tonumber(tb.active180) == 1 then
          contentText = "\228\186\178\231\136\177\231\154\132\229\134\146\233\153\169\229\174\182\239\188\154\231\148\177\228\186\142\232\191\183\228\189\160\228\184\150\231\149\140\231\148\168\230\136\183\230\152\181\231\167\176\232\167\132\229\136\153\229\141\135\231\186\167\239\188\140\228\189\160\231\154\132\230\152\181\231\167\176\228\184\141\231\172\166\229\144\136\230\156\128\230\150\176\232\167\132\229\136\153\239\188\140\229\183\178\232\162\171\231\179\187\231\187\159\232\135\170\229\138\168\233\135\141\231\189\174\227\128\130\229\143\175\229\137\141\229\190\128\233\130\174\231\174\177\230\159\165\231\156\139\229\185\182\233\162\134\229\143\150\230\136\145\228\187\172\232\181\160\233\128\129\231\154\132\230\148\185\229\144\141\229\141\161\227\128\130"
        else
          contentText = "\228\186\178\231\136\177\231\154\132\229\134\146\233\153\169\229\174\182\239\188\154\231\148\177\228\186\142\232\191\183\228\189\160\228\184\150\231\149\140\231\148\168\230\136\183\230\152\181\231\167\176\232\167\132\229\136\153\229\141\135\231\186\167\239\188\140\228\189\160\231\154\132\230\152\181\231\167\176\228\184\141\231\172\166\229\144\136\230\156\128\230\150\176\232\167\132\229\136\153\239\188\140\229\183\178\232\162\171\231\179\187\231\187\159\232\135\170\229\138\168\233\135\141\231\189\174\227\128\130\229\143\175\229\137\141\229\190\128\233\130\174\231\174\177\230\159\165\231\156\139"
        end
        MessageBoxFrame2:Open(5, "\230\152\181\231\167\176\233\135\141\231\189\174\233\128\154\231\159\165", contentText)
      end
    end)
    service:listento("report.log", function(datas)
      datas.uin = AccountManager:getUin()
      LoginManager:NotifyUploadGameLog(datas)
    end)
  end,
  destroy = function(self)
    print("AccountManager:destroy", tostring(self))
    if self.account then
      self.account:destroy()
    end
    self.origin = nil
    self.account = nil
    self.service = nil
  end,
  accountDirty = function(self)
    if self.account then
      self.account:OnAccountDirty()
    end
  end,
  oplog = function(self, action, ...)
    if type(action) == "string" and (action == "ingame" or action == "outgame" or action == "inteam" or action == "outteam") then
      if not self.chatpushconn or not self.chatpushconn.isopen then
        self:chatpush_rpc("buddysvr", "report_status", {
          action,
          ...
        })
      else
        self.cluster.buddysvr.report_status(action, ...)
      end
    end
  end,
  hasBindedPhone = function(self)
    local account = self.account
    local Account = account.Account
    local Phone = Account and Account.Phone and Account.Phone
    if not Phone then
      return -1
    end
    if Phone == "" then
      return 0
    end
    return 1
  end,
  getBindedPhoneWithEncryption = function(self)
    local account = self.account
    local Account = account.Account
    local Phone = Account and Account.Phone and Account.Phone
    if not Phone then
      return "xxxx"
    end
    if Phone == "" then
      return "xxxx"
    end
    return string.sub(Phone, 1, 3) .. "xxxx" .. string.sub(Phone, 8, #Phone)
  end,
  hasBindedEmail = function(self)
    local account = self.account
    local Account = account and account.Account
    local Email = Account and Account.Email and Account.Email
    if not Email then
      return -1
    end
    if Email == "" then
      return 0
    end
    return 1
  end,
  hasBindedApple = function(self)
    local account = self.account
    return account:check_bind_apple() and 1 or 0
  end,
  hasBindedGoogle = function(self)
    local account = self.account
    return account:check_bind_google() and 1 or 0
  end,
  hasBindedFacebook = function(self)
    local account = self.account
    return account:check_bind_facebook() and 1 or 0
  end,
  getBindedFaceBookWithEncryption = function(self)
    local account = self.account
    local leveldb = account.leveldb
    local facebook = leveldb and leveldb.extra and leveldb.extra.facebook
    return facebook and facebook.id or "", facebook and facebook.nickname or ""
  end,
  getOldBindedReward = function(self, Uin)
    return self:remote_call("baseinfo", "bind_reward", tostring(Uin))
  end,
  getBindedEmailWithEncryption = function(self)
    local account = self.account
    local Account = account.Account
    local Email = Account and Account.Email and Account.Email
    if not Email then
      return "xxxx"
    end
    if Email == "" then
      return "xxxx"
    end
    return LuaInterface:getBindedEmailWithEncryption(Email)
  end,
  getNickModify = function(self)
    local account = self.account
    local Account = account.Account
    return Account and Account.BillDataSvr and Account.BillDataSvr.RenameTimes or 0
  end,
  getNickModifyCost = function(self)
    local account = self.account
    local Account = account.Account
    local account_def = account.account_def
    local MiniCoinCost = account_def.RenameCostDef[1].Cost
    local RenameTimes = Account and Account.BillDataSvr and Account.BillDataSvr.RenameTimes or 0
    if 0 < RenameTimes then
      return MiniCoinCost
    else
      return 0
    end
  end,
  getAccountData = function(self)
    local origin = self.origin
    if not self.accountdata then
      local origin_accountdata = origin:getAccountData()
      self.accountdata = setmetatable({origin = origin_accountdata}, {
        __index = function(t, k)
          local amfunc = self[k]
          if type(amfunc) == "function" then
            return function(tt, ...)
              local a = {
                pcall(amfunc, self, ...)
              }
              if not a[1] then
                print("ERROR:", a[2])
              else
                return unpack(a, 2)
              end
            end
          end
          local account = self.account
          local hook = account and account[k]
          if hook ~= nil then
            if type(hook) == "function" then
              return function(tt, ...)
                local a = {
                  pcall(hook, account, ...)
                }
                if not a[1] then
                  print("ERROR", a[2])
                else
                  return unpack(a, 2)
                end
              end
            else
              return hook
            end
          else
            local v = origin_accountdata[k]
            if type(v) == "function" then
              return function(tt, ...)
                local a = {
                  ...
                }
                local s = "Call C++ AccountManager:getAccountData():" .. k .. "("
                if #a == 0 then
                  s = s .. ")"
                end
                for ii, vv in ipairs(a) do
                  if type(vv) == "nil" then
                    vv = nil
                  end
                  if ii == #a then
                    s = s .. tostring(vv) .. ")"
                  else
                    s = s .. tostring(vv) .. ","
                  end
                end
                local ok, result = pcall(v, origin_accountdata, ...)
                s = s .. "=>" .. tostring(result)
                if not ok then
                  print(result)
                else
                  return result
                end
              end
            else
              return v
            end
          end
        end,
        __newindex = function(t, k, v)
          assert(false)
        end
      })
    end
    return self.accountdata or origin:getAccountData()
  end,
  getRoleModel = function(self)
    local account = self.account
    if not account then
      return 2
    end
    local Account = account.Account
    local RoleInfo = Account.RoleInfo
    local Model = RoleInfo.Model
    if Model == 0 then
      Model = 2
    end
    return Model
  end,
  getRoleSkinModel = function(self)
    local account = self.account
    local leveldb = account and account.leveldb
    local Account = account and account.Account
    local RoleInfo = Account and Account.RoleInfo
    local RoleSkinID = leveldb and leveldb.RoleSkinID or RoleInfo and RoleInfo.SkinID or 0
    return RoleSkinID or 0
  end,
  getUin = function(self)
    local account = self.account
    if account then
      local Account = account.Account
      return Account.Uin
    else
      return LuaInterface:getUin() or -1
    end
  end,
  setUin = function(self, uin)
    local account = self.account
    if account then
      account:setuin(uin)
      account:flush()
    end
  end,
  getLoginStatus = function(self)
    local account = self.account
    if account then
      local Account = account.Account
      return Account.LoginStatus or "Init"
    else
      return "Init"
    end
  end,
  setLoginStatus = function(self, status)
    local account = self.account
    if account then
      local Account = account.Account
      Account.LoginStatus = status
    end
  end,
  getDisplayUin = function(self)
    local realUin = self:getUin()
    local displayUin = getShortUin(realUin)
    return displayUin
  end,
  setStashUin = function(self, uin)
    if not self.stashData then
      self.stashData = {}
    end
    self.stashData.uin = uin
  end,
  getStashUin = function(self)
    return self.stashData.uin
  end,
  getmmsum = function(self)
    local account = self.account
    local svrinfo = account and account.svrinfo
    local mmsum = svrinfo and svrinfo.mmsum
    return mmsum or ""
  end,
  getNickName = function(self)
    local account = self.account
    if not account then
      return ""
    end
    local Account = account.Account
    local RoleInfo = Account.RoleInfo
    return RoleInfo.NickName
  end,
  getAccountName = function(self)
    local account = self.account
    if not account then
      return ""
    end
    local Account = account.Account
    return Account.AccountName
  end,
  getActive = function(self)
    local Account = self.account.Account
    return Account.Active
  end,
  getSvrTime = function(self)
    return self.conn.svrtime
  end,
  isLogin = function(self)
    local account = self.account
    return account and account.islogin or false
  end,
  getFansNum = function(self)
    local account = self.account
    local Buddy = account.Buddy
    return Buddy and Buddy.FansNum or 0
  end,
  getBuddyNum = function(self)
    local account = self.account
    local Buddy = account.Buddy
    return Buddy and Buddy.BuddyList and Buddy.BuddyList.BuddyNum or 0
  end,
  getBlueVipIconStr = function(self, Uin)
    local apiId = GetClientInfo():GetAppId()
    if isQQGame() == false then
      return ""
    end
    local account = self.account
    local vipInfo
    if Uin == AccountManager:getUin() then
      vipInfo = account:getVipInfo()
    elseif account:isBuddy(Uin) then
      local BuddyDetail = account:getBuddyDetailByUin(Uin)
      if BuddyDetail then
        vipInfo = BuddyDetail.vipinfo
      end
    else
      local fansInfo = self.getFansInfo()
      if fansInfo then
        vipInfo = fansInfo.vipinfo
      elseif ClientCurGame and ClientCurGame:isInGame() and AccountManager:getMultiPlayer() > 0 then
        local briefInfo = ClientCurGame and ClientCurGame.findPlayerInfoByUin and ClientCurGame:findPlayerInfoByUin(Uin)
        if briefInfo then
          vipInfo = briefInfo.vipinfo
        end
      end
    end
    if vipInfo and vipInfo.vipType ~= VIP_NONE then
      local str = ""
      if isQQGame() then
        if vipInfo.vipType == VIP_QQ_BLUE or vipInfo.vipType == VIP_QQ_BLUE_YEARLY then
          str = string.format("#A%03d", vipInfo.vipLevel)
        elseif vipInfo.vipType == VIP_QQ_BLUEDELUXE or vipInfo.vipType == VIP_QQ_BLUEDELUXE_YEARLY then
          str = string.format("#A%03d", vipInfo.vipLevel + 8)
        end
        if vipInfo.vipType == VIP_QQ_BLUE_YEARLY or vipInfo.vipType == VIP_QQ_BLUEDELUXE_YEARLY then
          str = str .. "#A017"
        end
      elseif apiId == 109 then
        if vipInfo.vipType == VIP_QQ_YELLOW or vipInfo.vipType == VIP_QQ_YELLOW_YEARLY then
          str = string.format("#A%03d", vipInfo.vipLevel + 17)
        elseif vipInfo.vipType == VIP_QQ_YELLOWDELUXE or vipInfo.vipType == VIP_QQ_YELLOWDELUXE_YEARLY then
          str = string.format("#A%03d", vipInfo.vipLevel + 25)
        end
        if vipInfo.vipType == VIP_QQ_YELLOW_YEARLY or vipInfo.vipType == VIP_QQ_YELLOWDELUXE_YEARLY then
          str = str .. "#A034"
        end
      end
      return str
    else
      return ""
    end
  end,
  getWater = function(self, Uin)
    local account = self.account
    if friendservice and friendservice.enabled and GetMyFriendHomeInfo then
      local homeinfo = GetMyFriendHomeInfo(Uin)
      if homeinfo then
        return homeinfo.water
      else
        return 0
      end
    else
      local BuddyDetail = account:getBuddyDetailByUin(Uin)
      if BuddyDetail then
        return BuddyDetail.chest.water or 0
      end
      return 0
    end
  end,
  getWorms = function(self, Uin)
    local account = self.account
    if friendservice and friendservice.enabled and GetMyFriendHomeInfo then
      local homeinfo = GetMyFriendHomeInfo(Uin)
      if homeinfo then
        return homeinfo.worms
      else
        return 0
      end
    else
      local BuddyDetail = account:getBuddyDetailByUin(Uin)
      if BuddyDetail then
        return BuddyDetail.chest.worms or 0
      end
      return 0
    end
  end,
  removeFans = function(self, Uin)
    return BuddyManager:removeFans(Uin)
  end,
  getFansInfo = function(self, idx, Uin)
    return BuddyManager:getFansInfo(idx, Uin)
  end,
  getFansMsgNum = function(self)
    return BuddyManager:getFansMsgNum()
  end,
  isSameWeek = function(self, t1, t2)
    return utils.IsSameWeek(t1, t2)
  end,
  isSameDay = function(self, t1, t2)
    return utils.IsSameDay(t1, t2)
  end,
  isBindAccount = function(self)
    local account = self.account
    if not account then
      return false
    end
    local const = account.const
    local Account = account.Account
    local bit = account.bit
    local UinFlag = Account.UinFlag
    return bit.band(UinFlag, const.UIN_FLAG_BIND) ~= 0
  end,
  getActivityGiftTime = function(self)
    local account = self.account
    local svrinfo = account and account.svrinfo
    local ActivityGift = svrinfo and svrinfo.ActivityGift
    return ActivityGift and ActivityGift.LastGetTime or 0
  end,
  getActivityGift = function(self)
    local account = self.account
    local svrinfo = account and account.svrinfo
    local ActivityGift = svrinfo and svrinfo.ActivityGift
    return ActivityGift and ActivityGift.GiftID or 0
  end,
  isItemSeriesAward = function(self, groupid)
    return self.account:awardflag_check(groupid)
  end,
  reset_account_data_for_cpp = function(self)
    local AccountData = AccountManager:getAccountData()
    if AccountData and type(AccountData.clearAccountData) == "function" then
      AccountData:clearAccountData()
      local account = self.account
      local Account = account and account.Account
      if Account then
        local BillDataSvr = Account.BillDataSvr
        local ItemInfo = account.ItemInfo
        if ItemInfo then
          for i, v in ipairs(ItemInfo) do
            AccountData:OperationAccountItem(v.ItemID, v.Num)
          end
        end
        local UnlockRoleInfo = BillDataSvr.UnlockRoleInfo
        local UnlockRoleInfoNum = BillDataSvr.UnlockRoleInfoNum
        for i = 1, UnlockRoleInfoNum do
          local info = UnlockRoleInfo[i]
          if info then
            AccountData:OperationUnlockRole(info.Model, info.GenuisLV)
          end
        end
        local UnlockRiderInfoNum = BillDataSvr.UnlockRiderInfoNum
        local UnlockRiderInfo = BillDataSvr.UnlockRiderInfo
        for i = 1, UnlockRiderInfoNum do
          local info = UnlockRiderInfo[i]
          if info then
            AccountData:OperationUnlockHorse(info.RiderID, info.RiderLevel)
          end
        end
        local ItemUnlock = BillDataSvr.ItemUnlock
        local FlagIntNum = ItemUnlock.FlagIntNum
        local FlagInt = ItemUnlock.FlagInt
        for i = 1, FlagIntNum do
          local flag = FlagInt[i]
          if flag then
            AccountData:OperationUnlockItemFlag(flag)
          end
        end
        local vipinfo = account:getVipInfo()
        if vipinfo then
          AccountData:OperationVipInfo(vipinfo.vipType, vipinfo.vipLevel, vipinfo.vipExp)
        end
      end
    end
  end,
  get_account_create_time = function(self)
    local account = self.account
    return account and account.Account and account.Account.AccountCreateTime or 0
  end,
  get_account_afk_time = function(self)
    local account = self.account
    return account and account.Account and account.Account.LastLoginTime or 0
  end,
  get_last_login_time = function(self, uin)
    if not uin then
      return ErrorCode.FAILED
    end
    local para = {Uin = uin}
    print("get_last_login_time", para)
    local ret = self:http_login("login", "sdkv2_get_last_login_time", para)
    print("get_last_login_time", ret)
    if not ret or not ret.code then
      return ErrorCode.FAILED, 0
    end
    return ret.code, ret.lastlogintime
  end,
  get_rename_review = function(self)
    if self.account and self.account.leveldb and self.account.leveldb.rename_review then
      return self.account.leveldb.rename_review
    end
    return 0
  end,
  get_time_since_create = function(self)
    local account = self.account
    local conn = self.conn
    local now = self:getSvrTime()
    local createtime = account and account.Account and account.Account.AccountCreateTime or 0
    local time = now - createtime
    print(" ============= time since create = ", time, " day = ", math.ceil(time / 86400), " ===========")
    return time
  end,
  get_share_timeleft = function(self)
    local now = self:getSvrTime()
    return (ts - utils.time_2017_01_01 - 14400) % 86400
  end,
  check_login_reward = function(self)
    local account = self.account
    return account and account:precheck("login_reward") == ErrorCode.OK
  end,
  my_developerflag = function(self)
    local leveldb = self.account.leveldb
    local isdeveloper = leveldb and leveldb.isdeveloper
    print("my_developerflag=", leveldb and leveldb.isdeveloper)
    if not isdeveloper then
      return false
    end
    return true
  end,
  is_ever_recharge = function(self)
    local account = self.account
    if not account then
      return false
    end
    local minicoin = account:recharge_minicoin_total()
    return minicoin and 0 < minicoin or false
  end,
  recharge_minicoin_total = function(self)
    local account = self.account
    if not account then
      return 0
    end
    return math.floor(account:recharge_minicoin_total() / 10)
  end,
  safeverify = function(self)
    print("self.issafeverify:", self.account.issafeverify)
    print("start safeverify:", self:getloginsafeverify(), self:time2string())
    if self:getloginsafeverify() then
      local currentTime = os.time()
      local CltVersion = LuaInterface:getCltVersion()
      print("isnewDeviceID:", self.isnewDeviceID)
      if LoginService:GetAuthTmp() then
        print("\229\174\137\229\133\168\232\174\164\232\175\129-\228\184\180\230\151\182\229\175\134\231\160\129\231\155\180\230\142\165\233\128\154\232\191\135")
        return ErrorCode.OK
      end
      if not self.isnewDeviceID then
        return ErrorCode.OK
      end
      if self.account.issafeverify == true then
        return ErrorCode.OK
      end
      if self.versionlow then
        return ErrorCode.PRECHECK_SMS_VERSION_TOO_LOW
      end
      if NewAccountHelper then
        NewAccountHelper:ClearDlgOrder()
      end
      if NewAccountSwitchCfg and NewAccountSwitchCfg:GetSwitch() and NewAccountManager and NewAccountHelper then
        local bBindPhone, bBindEmail = NewAccountHelper:IsBindPhoneAndEmail()
        local verifyType = NewAccountHelper.ACCOUNT_TAG_PHONE
        if not bBindPhone and bBindEmail then
          verifyType = NewAccountHelper.ACCOUNT_TAG_EMAIL
        end
        NewAccountManager:NotifyEvent(NewAccountManager.DLG_ACCOUNT_VERIFY, {
          type = verifyType,
          feature = NewAccountHelper.FEATURE_NORMAL,
          subFeature = NewAccountHelper.FEATURE_SUB_SAFELOGIN,
          bSwitch = bBindPhone and bBindEmail,
          next = {
            func = function()
              self.account.issafeverify = true
              local successCode = self:setDeviceID(GetClientInfo():getDeviceID())
              threadpool:notify("wait_safety_result", successCode)
            end
          },
          cancle = {
            func = function()
              threadpool:notify("wait_safety_result", ErrorCode.PRECHECK_SMS_CLOSE_WINDOWS)
            end
          }
        })
        return threadpool:wait("wait_safety_result", 600)
      else
        if _G.IsEnableNewAccountSystem and IsEnableNewAccountSystem() then
          if _G.IsUIFrameShown and IsUIFrameShown("AccountManage") then
            GetInst("UIManager"):Close("AccountManage")
          end
        elseif getglobal("AccountLoginFrame"):IsShown() then
          getglobal("AccountLoginFrame"):Hide()
        end
        if getglobal("LoadLoopFrame"):IsShown() then
          getglobal("LoadLoopFrame"):Hide()
        end
        if getglobal("LoadLoopFrame2"):IsShown() then
          getglobal("LoadLoopFrame2"):Hide()
        end
        if ShowLoginSafetyCheckFrame then
          ShowLoginSafetyCheckFrame(1)
        else
          getglobal("LoginSafetyCheckFrame"):Show()
        end
        while true do
          local state = AccountSafetyCheck:GetVCCheckState()
          if 0 == state then
            threadpool:wait(1)
          elseif 3 == state then
            return ErrorCode.PRECHECK_SMS_CLOSE_WINDOWS
          elseif 2 == state then
            threadpool:wait(0.2)
          elseif 1 == state then
            self.account.issafeverify = true
            return self:setDeviceID(GetClientInfo():getDeviceID())
          elseif os.time() - currentTime > 600 then
            if _G.IsEnableNewAccountSystem and IsEnableNewAccountSystem() then
              OpenAccountManagePanel("MinilobbyAccountManage")
            else
              getglobal("AccountLoginFrame"):Show()
            end
            return ErrorCode.TIMEOUT
          else
            threadpool:wait(1)
          end
        end
      end
    end
    return ErrorCode.OK
  end,
  get_account_info = function(self, Uin)
    local code, result = self:super("ManagerBase", "get_account_info", Uin)
    local account = self.account
    if account then
      BuddyManager:loadOfflineChat(Uin)
      local spy = {
        ["Account.MiniBean"] = function()
          self:trigger("postMiniBeanChange")
        end,
        ["leveldb.MiniBean"] = function()
          self:trigger("postMiniBeanChange")
        end,
        ["Account.MiniCoin"] = function()
          self:trigger("postMiniCoinChange")
        end,
        ["leveldb.MiniCoin"] = function()
          self:trigger("postMiniCoinChange")
        end,
        ["Account.BillDataSvr"] = function()
          self:trigger("postPokedexChange")
        end,
        ["leveldb.ItemInfo"] = function()
          self:trigger("postPokedexChange")
        end,
        ["Chest.ChestTreeInfo.Exp"] = function()
          local level = account.Chest.ChestTreeInfo.Level
          local exp = account.Chest.ChestTreeInfo.Exp
          local newlevel = account:exp2treelevel(exp)
          print("Chest Exp\229\143\145\231\148\159\229\143\152\229\140\150\228\186\134", exp, " level", level, " -> ", newlevel)
          if level < newlevel then
            print("Chest Exp, \229\186\148\232\175\165\229\141\135\231\186\167\228\186\134")
            self:trigger("chest_need_update")
          end
        end
      }
      account:plant_spy(function(path, old, new)
        local f = spy[path]
        if f then
          pcall(f, old, new)
        end
      end)
    end
    return code, result
  end,
  channel_login = function(self)
    print("channel_login 2222...")
    local channel_auth_info = GetChannelAuthorInfo and GetChannelAuthorInfo()
    local msg = ""
    if not channel_auth_info then
      msg = "\230\151\160\230\179\149\232\142\183\229\143\150\230\184\160\233\129\147\228\191\161\230\129\175"
      return ErrorCode.CHANNEL_AUTH_GET_NIL, msg
    end
    local json = JSON:decode(channel_auth_info)
    if not json then
      msg = "\232\142\183\229\143\150\230\184\160\233\129\147\228\191\161\230\129\175\230\156\137\232\175\175"
      return ErrorCode.CHANNEL_AUTH_GET_NIL, msg
    end
    print("channel_login channel_auth_info 111", json)
    local info = {}
    info.mac = json.mac
    info.imei = json.imei
    info.model = ns_http.func.url_encode(json.model)
    info.udid = json.udid
    info.unifiedToken = json.unifiedToken
    local ret = self:http_login("channel", "openid_login", info)
    print("channel_login ret 111", ret)
    if ret and ret.code == ErrorCode.PRECHECK_OPENID_NOT_BOUND then
      local current = self:load_from_file("current")
      print("channel_login load_from_file")
      if current then
        info.uin = current and current.Uin
        print("channel_login current channel_bind")
        local ret_bind = self:http_login("channel", "channel_bind", info)
        print("channel_login ret_bind", ret_bind)
        if ret_bind.code == ErrorCode.OPENID_BIND_UIN_REPEAT then
          local reg_info = {
            DeviceID = GetClientInfo():getDeviceID() or "cantget",
            ApiId = LuaInterface:getApiId(),
            AccountName = LuaInterface:getAccountName(),
            Longitude = LuaInterface:getLongtitude(),
            Latitude = LuaInterface:getLantitude(),
            CltVersion = LuaInterface:getCltVersion(),
            CltType = LuaInterface:getCltTye(),
            OpenString = LuaInterface:getOpenString(),
            Passwd = Passwd or LuaInterface:getPasswd(),
            Country = type(gFunc_getCountry) == "function" and gFunc_getCountry() or nil
          }
          if reg_info.Passwd == "0" then
            local now_ = getServerNow()
            local auth_ = gFunc_getmd5(now_)
            reg_info.Passwd = string.sub(auth_, 2, 9)
          end
          local reg_ret = self:http_login("login", "reg", reg_info)
          print("channel_login reg code", reg_ret)
          if reg_ret.code == "OK" then
            info.uin = reg_ret.authinfo.Uin
            local ret_bind = self:http_login("channel", "channel_bind", info)
            print("channel_login ret_bind", ret_bind)
            if ret_bind.code == ErrorCode.OK then
              ret.Uin = reg_ret.authinfo.Uin
              ret.authinfo = reg_ret.authinfo
              ret.code = ErrorCode.OK
            end
          else
            return code, reg_ret.msg
          end
        end
        if ret_bind.code == ErrorCode.OK then
          ret = self:http_login("channel", "openid_login", info)
        end
      else
        print("channel_login start reg")
        local reg_info = {
          DeviceID = GetClientInfo():getDeviceID() or "cantget",
          ApiId = LuaInterface:getApiId(),
          AccountName = LuaInterface:getAccountName(),
          Longitude = LuaInterface:getLongtitude(),
          Latitude = LuaInterface:getLantitude(),
          CltVersion = LuaInterface:getCltVersion(),
          CltType = LuaInterface:getCltTye(),
          OpenString = LuaInterface:getOpenString(),
          Passwd = Passwd or LuaInterface:getPasswd(),
          Country = type(gFunc_getCountry) == "function" and gFunc_getCountry() or nil
        }
        if reg_info.Passwd == "0" then
          local now_ = getServerNow()
          local auth_ = gFunc_getmd5(now_)
          reg_info.Passwd = string.sub(auth_, 2, 9)
        end
        local reg_ret = self:http_login("login", "reg", reg_info)
        print("channel_login reg code", reg_ret)
        if reg_ret.code == "OK" then
          info.uin = reg_ret.authinfo.Uin
          local ret_bind = self:http_login("channel", "channel_bind", info)
          print("channel_login ret_bind", ret_bind)
          if ret_bind.code == ErrorCode.OK then
            ret.code = ErrorCode.OK
            ret.Uin = reg_ret.authinfo.Uin
            ret.authinfo = reg_ret.authinfo
          end
        else
          return ErrorCode.FAILED, reg_ret.msg
        end
      end
    end
    if ret and ret.code == ErrorCode.OK then
      print("channel_login ok")
      local enter_ret = ErrorCode.FAILED
      enter_ret = self:requestEnterGameWithAuthInfo(ret.authinfo)
      if ErrorCode.OK == enter_ret then
        enter_ret = true
        self.account:flush()
        if ReportMgr and ReportMgr.setLoginType then
          ReportMgr:setLoginType(tostring(ret.authinfo and ret.authinfo.openid_type))
        end
        local history = self:load_from_file("history")
        if history then
          table.insert(history, {
            Uin = ret.authinfo.Uin,
            authinfo = ret.authinfo,
            openid_type = "channel"
          })
          self:save_to_file("history", history)
        else
          history = {}
          table.insert(history, {
            Uin = ret.authinfo.Uin,
            authinfo = ret.authinfo,
            openid_type = "channel"
          })
          self:save_to_file("history", history)
        end
        self:save_to_file("current", {
          Uin = ret.authinfo.Uin,
          authinfo = ret.authinfo,
          loginType = "channel"
        })
        self:channel_real_name()
        return self:policy_limit_login_check_log()
      else
        if ReportMgr and ReportMgr.setLoginType then
          ReportMgr:setLoginType("")
        end
        return ErrorCode.FAILED, "\232\191\155\229\133\165\230\184\184\230\136\143\229\164\177\232\180\165", enter_ret
      end
      return ErrorCode.OK
    end
    return ret.code, ret.msg
  end,
  token_auth_loginsdk = function(self, auth_info, path, method, callback)
    print("token_auth_loginsdk \231\153\187\229\189\149")
    local msg = ""
    if not auth_info then
      msg = "\230\151\160\230\179\149\232\142\183\229\143\150\231\153\187\229\189\149token"
      return ErrorCode.CHANNEL_AUTH_GET_NIL, msg
    end
    print("token_auth_loginsdk \231\153\187\229\189\149 auth_info:", auth_info)
    if not auth_info.passwd or auth_info.passwd == "" or auth_info.passwd == "0" then
      local now_ = getServerNow()
      local auth_ = gFunc_getmd5(now_)
      auth_info.passwd = string.sub(auth_, 2, 9)
    end
    if get_game_country and type(get_game_country) == "function" then
      auth_info.country = get_game_country()
    elseif gFunc_getCountryOs and type(gFunc_getCountryOs) == "function" then
      auth_info.country = gFunc_getCountryOs()
    end
    auth_info.cltversion = LuaInterface:getCltVersion()
    auth_info.clttype = LuaInterface:getCltTye()
    local ret = self:http_login(path, method, auth_info, callback)
    print("token_auth_loginsdk \231\153\187\229\189\149 ret:", ret)
    return ret
  end,
  token_auth_logingame = function(self, authinfo)
    print("token_auth_logingame start")
    local enter_ret = ErrorCode.FAILED
    local msg
    local code, result = self:get_account_info(authinfo.Uin)
    if ErrorCode.OK == code then
      enter_ret, msg = self:request_enter_game_with_authinfo(authinfo)
      if ErrorCode.OK == code then
        self.account.islogin = true
        self.account:setuin(authinfo.Uin)
        self.account:flush()
        if ReportMgr and ReportMgr.setLoginType then
          ReportMgr:setLoginType(1)
        end
        local Account = self.account.Account
        local RoleInfo = Account.RoleInfo
        print("token_auth_logingame success code=", code)
        print("token_auth_logingame success msg=", msg)
        return enter_ret, msg, authinfo
      end
    end
    if ReportMgr and ReportMgr.setLoginType then
      ReportMgr:setLoginType("")
    end
    local code = enter_ret or ErrorCode.FAILED
    local msg = msg or result or "unknow"
    print("token_auth_logingame failed code=", code)
    print("token_auth_logingame failed msg=", msg)
    return code, msg, authinfo
  end,
  get_account_ping = function(self)
    if self.container and self.conn then
      return self.conn.delay
    end
    return 0
  end,
  save_account_to_file = function(self, unifiedToken, auth_info)
    local saveAccount = {
      Uin = auth_info.Uin,
      authinfo = auth_info,
      Passwd = auth_info.password,
      MergeType = "Merge",
      UnifiedToken = unifiedToken,
      UserId = auth_info.userId
    }
    local history = self:load_from_file("history")
    history = history or {}
    if 0 < #history then
      for i = #history, 1, -1 do
        local v = history[i]
        if v.Uin == auth_info.Uin then
          v = saveAccount
          self:del_uin_history(v.Uin)
        end
      end
    end
    self:save_to_file("current", saveAccount)
    history = self:load_from_file("history")
  end,
  login = function(self, Uin, Passwd, User_Data)
    print("login start 1...", Uin, Passwd)
    if not self:version_check_login() then
      return ErrorCode.PRECHECK_SMS_VERSION_TOO_LOW
    end
    local standalone = self.container.cfg.standalone
    local conn = self.conn
    conn:start()
    local filename = AccountManager:getCurrentFileName()
    local current = self:load_from_file(filename)
    Uin = Uin or current and current.Uin or 1
    if type(Uin) == "number" and Uin <= 1 then
      Uin = 1
      print("do not has local data of account")
      if ReportMgr and ReportMgr.sendStatistics then
        ReportMgr:sendStatistics()
      end
      return self:reg(Passwd)
    end
    if standalone == true then
      if GetClientInfo().luaLoginCallback then
        print("GetClientInfo():luaLoginCallback(2" .. tostring(uin))
        GetClientInfo():luaLoginCallback(2, Uin)
      end
      return self:get_account_info(Uin)
    else
      if current and current.authinfo and type(current.authinfo) == "table" and (current.authinfo.appid or current.authinfo.openid_type) then
        local _islogin = true
        if current.authinfo.openid_type and current.authinfo.openid_type == "kuaishou" then
          _islogin = false
        end
        if _islogin then
          if ReportMgr and ReportMgr.setLoginType then
            ReportMgr:setLoginType(tostring(current.authinfo.openid_type))
          end
          local flag, msg, code = self:unionid_login(nil, false)
          if false == flag then
            self:msgbox("\229\190\174\228\191\161/QQ\231\153\187\229\189\149\230\142\136\230\157\131\229\183\178\232\191\135\230\156\159\239\188\140\232\175\183\233\135\141\230\150\176\230\142\136\230\157\131\231\153\187\229\189\149\230\184\184\230\136\143")
            self:get_account_info(Uin)
            self:data_update(true)
            local error_report = "Uin:" .. Uin .. " passwd:" .. (Passwd or "null") .. " unionid_login error"
            self:oplog_login_error(Uin, "login", error_report)
            return ErrorCode.ACCOUNT_AUTHINFO_NOT_OK
          end
          return self:policy_limit_login_check_log()
        end
      end
      
      local function do_login()
        local ok = false
        if ok == false and type(current) == "table" then
          local question = current.question
          if type(question) == "table" and type(question[1]) == "string" and type(question[2]) == "string" then
            conn:set_auth_func(function()
              local autoInfo = {
                Uin = Uin,
                key = question[1],
                value = question[2],
                apiid = LuaInterface:getApiId(),
                DeviceID = type(GetClientInfo().getDeviceID) == "function" and GetClientInfo():getDeviceID() or "cantget"
              }
              if not canUseNewCommonParam() and g_generateCommonParamForServer then
                local scene_info = {
                  scene_id = "10000",
                  card_id = "tech_login_page",
                  comp_id = "",
                  event_code = "login_active",
                  cid_type = "",
                  cid = ""
                }
                local common_param = g_generateCommonParamForServer(scene_info, "", "user")
                for key, value in pairs(common_param) do
                  autoInfo[key] = value
                end
              end
              local code, info, http_data = self:http_rpc_2("passwd", "question_verify", autoInfo, User_Data)
              if http_data and info and type(info) == "table" then
                code, info = unpack(info)
              end
              conn.errorcode = code
              conn.extra_data = http_data
              if code == ErrorCode.QUESTION_NOT_SET then
                local h = self:load_from_file("history")
                if type(h) == "table" and 0 < #h then
                  local history_num = #h
                  for i = history_num, 1, -1 do
                    local history_one = h[i]
                    if type(history_one) == "table" and history_one.Uin == Uin and not history_one.question then
                      self:save_to_file("current", history_one)
                      return code
                    end
                  end
                end
              else
                local authinfo = type(info) == "table" and info.authinfo
                if code == ErrorCode.OK and authinfo then
                  local account = self.account
                  conn.authed = false
                  conn.token = authinfo.token
                  conn:seterrorinfo(nil, nil)
                  local code = conn:heartbeat(true)
                  conn.errorcode = code
                  local baseinfo = info.baseinfo
                  if baseinfo.country and gFunc_setCountry then
                    gFunc_setCountry(baseinfo.country)
                  end
                  local common_param
                  if g_generateCommonParamForServer then
                    local scene_info = {
                      scene_id = "10000",
                      card_id = "tech_login_page",
                      comp_id = "",
                      event_code = "login_active",
                      cid_type = "",
                      cid = ""
                    }
                    common_param = g_generateCommonParamForServer(scene_info, "", "user")
                    common_param.is_login = 1
                    common_param.reconnect = 0
                  end
                  conn.login_common_param = common_param
                  if code == ErrorCode.OK then
                    conn.authed = true
                    conn.token = authinfo.token
                    conn.other = authinfo.other
                    if authinfo.country and gFunc_setCountry then
                      gFunc_setCountry(authinfo.country)
                    end
                    self.account.islogin = true
                    account:setuin(authinfo.Uin)
                    conn.isnewuser = authinfo.isnewuser
                    self:oplog_login_check_connect(authinfo.Uin, "login question")
                  else
                    conn.authed = false
                    conn.token = nil
                    conn.sign = nil
                    conn.other = nil
                    conn:seterrorinfo(code, info)
                    local error_report = "Uin:" .. Uin .. " passwd:" .. (Passwd or "null") .. " question login error"
                    self:oplog_login_error(Uin, "login", error_report)
                  end
                else
                  conn.authed = false
                  conn.token = nil
                  conn.sign = nil
                  conn.other = nil
                  local error_report = "Uin:" .. Uin .. " passwd:" .. (Passwd or "null") .. " question login 2 error"
                  self:oplog_login_error(Uin, "login", error_report)
                  if code == ErrorCode.PRECHECK_ACCOUNT_IS_FREEZED then
                    ShowGameTips(GetS(10589, os.date("%Y-%m-%d %H:%M", getServerNow() + authinfo.timeleft)))
                  elseif code == ErrorCode.PRECHECK_COUNTRY_OUT_OF_SERVICE then
                  else
                    ShowGameTips(GetS(t_ErrorCodeToString[code]), 3)
                  end
                end
              end
              return code
            end)
            ok = true
          end
        end
        if ok == false then
          local authinfo = current and current.authinfo
          if type(authinfo) == "table" and (authinfo.appid or authinfo.openid_type) then
            return self:unionid_login(nil, false)
          elseif type(authinfo) == "table" and authinfo.Uin == Uin and authinfo.token and authinfo.sign then
            conn:set_auth_func(function()
              local account = self.account
              conn.authed = false
              conn.token = authinfo.token
              conn:seterrorinfo(nil, nil)
              local common_param
              if g_generateCommonParamForServer then
                local scene_info = {
                  scene_id = "10000",
                  card_id = "tech_login_page",
                  comp_id = "",
                  event_code = "login_active",
                  cid_type = "",
                  cid = ""
                }
                common_param = g_generateCommonParamForServer(scene_info, "", "user")
              end
              conn.login_common_param = common_param
              local code = conn:heartbeat(true)
              conn.errorcode = code
              if code == ErrorCode.OK then
                conn.authed = true
                conn.token = authinfo.token
                conn.other = authinfo.other
                self.account.islogin = true
                account:setuin(authinfo.Uin)
                conn.isnewuser = authinfo.isnewuser
                if GetClientInfo().luaLoginCallback then
                  print("GetClientInfo():luaLoginCallback(2" .. tostring(authinfo.Uin))
                  GetClientInfo():luaLoginCallback(2, authinfo.Uin)
                end
                self:oplog_login_check_connect(authinfo.Uin, "login authinfo")
              else
                local error_report = "Uin:" .. Uin .. " passwd:" .. (Passwd or "null") .. " authinfo login error"
                self:oplog_login_error(Uin, "login", error_report)
                conn.authed = false
                conn.token = nil
                conn.sign = nil
                conn.other = nil
              end
            end)
            ok = true
          end
        end
        if ok == false then
          Passwd = Passwd or current and current.Passwd or LuaInterface:getPasswd()
          
          local function try_passwd(to_try)
            conn:seterrorinfo(nil, nil)
            local autoInfo = {
              Uin = Uin,
              Passwd = to_try,
              ApiId = LuaInterface:getApiId(),
              CltVersion = LuaInterface:getCltVersion(),
              DeviceID = GetClientInfo():getDeviceID() or "cantget",
              Country = type(gFunc_getCountry) == "function" and gFunc_getCountry() or nil,
              lang = get_game_lang()
            }
            if g_generateCommonParamForServer then
              local scene_info = {
                scene_id = "10000",
                card_id = "tech_login_page",
                comp_id = "",
                event_code = "login_active",
                cid_type = "",
                cid = ""
              }
              local common_param = g_generateCommonParamForServer(scene_info, "", "user")
              for key, value in pairs(common_param) do
                autoInfo[key] = value
              end
            end
            local code, authinfo, baseData = self.cluster.login.auth(autoInfo)
            conn:seterrorinfo(code, authinfo)
            if code == ErrorCode.OK then
              Passwd = to_try
              conn.authed = true
              conn.token = authinfo.token
              conn.sign = authinfo.sign
              conn.other = authinfo.other
              if baseData and baseData.country and gFunc_setCountry then
                gFunc_setCountry(baseData.country)
              end
              self.account.islogin = true
              self.account:setuin(authinfo.Uin)
              conn.isnewuser = authinfo.isnewuser
              local filename = AccountManager:getCurrentFileName()
              self:save_to_file(filename, {Uin = Uin, Passwd = Passwd})
              self.pwd_wrong = nil
              self:oplog_login_check_connect(authinfo.Uin, "login try_passwd")
            else
              local error_report = "Uin:" .. Uin .. " passwd:" .. (Passwd or "null") .. " Passwd login error"
              self:oplog_login_error(Uin, "login", error_report)
            end
            return code
          end
          
          conn:set_auth_func(function()
            if self.pwd_wrong and GetPEGuidanceHappened then
              if GetPEGuidanceHappened() then
                return ErrorCode.OK
              else
                PasswordErrorGuidance()
                return ErrorCode.OK
              end
            end
            conn:seterrorinfo(nil, nil)
            local autoInfo = {
              Uin = Uin,
              Passwd = Passwd,
              ApiId = LuaInterface:getApiId(),
              CltVersion = LuaInterface:getCltVersion(),
              DeviceID = GetClientInfo():getDeviceID() or "cantget",
              Country = type(gFunc_getCountry) == "function" and gFunc_getCountry() or nil,
              lang = get_game_lang()
            }
            if g_generateCommonParamForServer then
              local scene_info = {
                scene_id = "10000",
                card_id = "tech_login_page",
                comp_id = "",
                event_code = "login_active",
                cid_type = "",
                cid = ""
              }
              local common_param = g_generateCommonParamForServer(scene_info, "", "user")
              for key, value in pairs(common_param) do
                autoInfo[key] = value
              end
            end
            local code, authinfo, baseData = self.cluster.login.auth(autoInfo)
            conn:seterrorinfo(code, authinfo)
            print("login.auth return code", code)
            if code == ErrorCode.OK then
              self.pwd_wrong = nil
              conn.authed = true
              conn.token = authinfo.token
              conn.sign = authinfo.sign
              conn.other = authinfo.other
              if baseData and baseData.country and gFunc_setCountry then
                gFunc_setCountry(baseData.country)
              end
              self.account.islogin = true
              self.account:setuin(authinfo.Uin)
              conn.isnewuser = authinfo.isnewuser
              local filename = AccountManager:getCurrentFileName()
              self:save_to_file(filename, {Uin = Uin, Passwd = Passwd})
              if GetClientInfo().luaLoginCallback then
                print("GetClientInfo():luaLoginCallback(2" .. tostring(Uin))
                GetClientInfo():luaLoginCallback(2, Uin)
              end
              self:oplog_login_check_connect(authinfo.Uin, "login passwd auth")
            else
              if code == ErrorCode.ACCOUNT_PASSWD_NOT_OK then
                self.pwd_wrong = true
                local already_try = {
                  [Passwd] = true
                }
                local history = self:load_from_file("history")
                if type(history) == "table" and table.getn(history) then
                  local trylist = table.clone(history)
                  for i, v in ipairs(trylist) do
                    if type(v) == "table" then
                      if type(v.Passwd) == "string" and not already_try[v.Passwd] then
                        already_try[v.Passwd] = true
                        local try_code = try_passwd(v.Passwd)
                        if try_code == ErrorCode.OK then
                          return ErrorCode.OK
                        end
                      end
                      if type(v.OldPasswd) == "string" and not already_try[v.OldPasswd] then
                        already_try[v.OldPasswd] = true
                        local try_code = try_passwd(v.OldPasswd)
                        if try_code == ErrorCode.OK then
                          return ErrorCode.OK
                        end
                      end
                    end
                  end
                end
              end
              conn.authed = false
              conn.token = nil
              conn.sign = nil
              conn.other = nil
              local error_report = "Uin:" .. Uin .. " passwd:" .. (Passwd or "null") .. " Passwd login 2 error"
              self:oplog_login_error(Uin, "login", error_report)
              if code == ErrorCode.PRECHECK_ACCOUNT_IS_FREEZED then
                ShowGameTips(GetS(10589, os.date("%Y-%m-%d %H:%M", getServerNow() + authinfo.timeleft)))
              elseif CheckHistoryAccountIsOutOfDate and CheckHistoryAccountIsOutOfDate(code) then
              elseif code == ErrorCode.PRECHECK_COUNTRY_OUT_OF_SERVICE then
              else
                ShowGameTips(GetS(t_ErrorCodeToString[code]), 3)
              end
            end
          end)
          ok = true
        end
      end
      
      pcall(do_login)
      self:get_account_info(Uin)
      ShowNoTransparentLoadLoop()
      local code = self:data_update(true)
      local extra_data = conn.extra_data
      if code == ErrorCode.QUESTION_NOT_SET then
        current = AccountManager:getCurrentInfo()
        Uin = Uin or current and current.Uin or LuaInterface:getUin() or 1
        pcall(do_login)
        code = self:data_update(true)
        extra_data = conn.extra_data
        print("QUESTION_NOT_SET code = ", code)
        local error_report = "Uin:" .. Uin .. " passwd:" .. (Passwd or "null") .. " Passwd login data_update QUESTION_NOT_SET error"
        self:oplog_login_error(Uin, "login", error_report)
      end
      HideNoTransparentLoadLoop()
      if extra_data then
        conn.extra_data = nil
      end
      if ErrorCode.OK ~= code then
        local error_report = "Uin:" .. Uin .. " passwd:" .. (Passwd or "null") .. " Passwd login data_update error code" .. code
        self:oplog_login_error(Uin, "login", error_report)
        return code, nil, false, code, extra_data
      end
      print("data_update code = ", code)
      if code == ErrorCode.ACCOUNT_PASSWD_NOT_OK then
        self.pwd_wrong = true
      end
      print("game_env", GetIWorldConfig():getGameData("game_env"))
      if GetIWorldConfig():getGameData("game_env") == 2 or GetIWorldConfig():getGameData("game_env") == 12 then
        return code, nil, false, code, extra_data
      end
      if self:getloginsafeverify() then
        return self:policy_limit_login_check_log(), nil, false, code, extra_data
      end
      return self:policy_limit_login_check_log(), nil, false, code, extra_data
    end
  end,
  question_login = function(self, Uin, key, value, should_not_md5, user_data)
    if not self:version_check_login() then
      return ErrorCode.PRECHECK_SMS_VERSION_TOO_LOW
    end
    key = tostring(key)
    value = tostring(value)
    if should_not_md5 and should_not_md5 == true then
    else
      value = g_recharge_md5_related.md5sum(value, #value)
    end
    print("question_login ", Uin, key, value)
    local autoInfo = {
      Uin = Uin,
      key = key,
      value = value,
      apiid = LuaInterface:getApiId(),
      DeviceID = type(GetClientInfo().getDeviceID) == "function" and GetClientInfo():getDeviceID() or "cantget"
    }
    if not canUseNewCommonParam() and g_generateCommonParamForServer then
      local scene_info = {
        scene_id = "10000",
        card_id = "tech_login_page",
        comp_id = "",
        event_code = "login_active",
        cid_type = "",
        cid = ""
      }
      local common_param = g_generateCommonParamForServer(scene_info, "", "user")
      for key, value in pairs(common_param) do
        autoInfo[key] = value
      end
    end
    local code, info, http_data = self:http_rpc_2("passwd", "question_verify", autoInfo, user_data)
    if http_data and info and type(info) == "table" then
      code, info = unpack(info)
    end
    if code ~= ErrorCode.OK then
      if code == ErrorCode.PRECHECK_APIID_NOT_OK and info and info.ApiID and ShowTipsLoginFailByApiId then
        ShowTipsLoginFailByApiId(info.ApiID)
      end
      if CheckHistoryAccountIsOutOfDate and CheckHistoryAccountIsOutOfDate(code) then
      else
        if code == ErrorCode.PRECHECK_ACCOUNT_IS_WRONGPWD_LOCK then
          ShowGameTips(GetS(t_ErrorCodeToString[code]), 3)
        end
        if code == ErrorCode.QUESTION_NOT_MATCH then
          ShowGameTips(GetS(t_ErrorCodeToString[code]), 3)
        end
      end
      local error_report = "Uin:" .. Uin .. " key:" .. (key or "null") .. "value:" .. (value or "null") .. " question_login error code" .. code
      self:oplog_login_error(Uin, "question_login", error_report)
      return false, code, nil, http_data
    end
    if type(info) ~= "table" or not info.authinfo then
      local error_report = "Uin:" .. Uin .. " key:" .. (key or "null") .. "value:" .. (value or "null") .. " question_login no authinfo"
      self:oplog_login_error(Uin, "question_login", error_report)
      return false, ErrorCode.FAILED, info, http_data
    end
    if not info.authinfo then
      print("\232\174\164\232\175\129\232\191\148\229\155\158\230\160\188\229\188\143\230\156\137\232\175\175 ", info)
      return false, ErrorCode.FAILED, nil, http_data
    end
    if info.authinfo and info.authinfo.country and gFunc_setCountry then
      gFunc_setCountry(info.authinfo.country)
    end
    local ret, code, isFirsLogin = self:switchAccountByAuthInfo(info.authinfo)
    if ret then
      self:save_to_file("current", {
        Uin = Uin,
        question = {key, value}
      })
      self:policy_limit_login_check_log()
    end
    return ret, code, isFirsLogin, http_data
  end,
  question_set = function(self, idx, key, value)
    if idx < 1 or 2 < idx then
      return ErrorCode.PRECHECK_ERROR
    end
    key = tostring(key)
    value = tostring(value)
    value = g_recharge_md5_related.md5sum(value, #value)
    return self:remote_call("baseinfo", "question_set", idx, key, value)
  end,
  request_send_sms_verifycode = function(self, phonenum, type)
    return self:http_rpc("login", "send_sms_verifycode", {phonenum = phonenum, type = type})
  end,
  phone_one_key_login = function(self, info)
    print("phone_one_key_login:", info)
    if not info or type(info) ~= "table" then
      return false, ErrorCode.FAILED
    end
    info.bOneClick = nil
    local retInfo = self:http_login("login", "phone_one_key_login", info)
    if not retInfo then
      return false, ErrorCode.FAILED
    end
    print("\231\153\187\229\189\149\232\191\148\229\155\158\239\188\154", retInfo)
    if retInfo.code ~= ErrorCode.OK then
      if retInfo.code == ErrorCode.PRECHECK_APIID_NOT_OK and info and info.ApiID and ShowTipsLoginFailByApiId then
        ShowTipsLoginFailByApiId(info.ApiID)
      end
      if retInfo.code == ErrorCode.PRECHECK_ACCOUNT_IS_WRONGPWD_LOCK then
        ShowGameTips(GetS(t_ErrorCodeToString[retInfo.code]), 3)
      end
      if retInfo.code == ErrorCode.QUESTION_NOT_MATCH then
        ShowGameTips(GetS(t_ErrorCodeToString[retInfo.code]), 3)
      end
      if not retInfo.code then
        retInfo.code = ErrorCode.FAILED
      end
      return false, retInfo.code, retInfo
    end
    if not retInfo.authinfo or type(retInfo.authinfo) ~= "table" then
      return false, ErrorCode.FAILED, retInfo
    end
    self:get_account_info(retInfo.baseinfo.Uin)
    if self.account then
      self.account:flush()
      self.account:setuin(retInfo.baseinfo.Uin)
    end
    local enter_ret = self:requestEnterGameWithAuthInfo(retInfo.authinfo)
    if ErrorCode.OK ~= enter_ret then
      return false, ErrorCode.FAILED
    end
    self:save_to_file("current", {
      Uin = retInfo.baseinfo.Uin,
      phone = info.phone,
      authinfo = retInfo.authinfo
    })
    if retInfo.authinfo.isnewuser then
      return true, retInfo.code, "first_login"
    else
      return true, retInfo.code
    end
  end,
  phone_verifycode_login = function(self, info)
    if not info.phonenum or not info.verify_code then
      return false, ErrorCode.FAILED
    end
    local retInfo = self:http_rpc("login", "phone_verifycode_login", info)
    if not retInfo then
      return false, ErrorCode.FAILED
    end
    print("\231\153\187\229\189\149\232\191\148\229\155\158\239\188\154", retInfo)
    if retInfo.code ~= ErrorCode.OK then
      if retInfo.code == ErrorCode.PRECHECK_APIID_NOT_OK and info and info.ApiID and ShowTipsLoginFailByApiId then
        ShowTipsLoginFailByApiId(info.ApiID)
      end
      if retInfo.code == ErrorCode.PRECHECK_ACCOUNT_IS_WRONGPWD_LOCK then
        ShowGameTips(GetS(t_ErrorCodeToString[retInfo.code]), 3)
      end
      if retInfo.code == ErrorCode.QUESTION_NOT_MATCH then
        ShowGameTips(GetS(t_ErrorCodeToString[retInfo.code]), 3)
      end
      if not retInfo.code then
        retInfo.code = ErrorCode.FAILED
      end
      return false, retInfo.code, retInfo
    end
    if not retInfo.authinfo or type(retInfo.authinfo) ~= "table" then
      return false, ErrorCode.FAILED, retInfo
    end
    self:get_account_info(retInfo.baseinfo.Uin)
    if self.account then
      self.account:flush()
      self.account:setuin(retInfo.baseinfo.Uin)
    end
    local enter_ret = self:requestEnterGameWithAuthInfo(retInfo.authinfo)
    if ErrorCode.OK ~= enter_ret then
      return false, ErrorCode.FAILED
    end
    self:save_to_file("current", {
      Uin = retInfo.baseinfo.Uin,
      phone = info.phonenum,
      authinfo = retInfo.authinfo
    })
    if retInfo.authinfo.isnewuser then
      return true, retInfo.code, "first_login"
    else
      return true, retInfo.code
    end
  end,
  phone_verifycode_reg = function(self, info)
    if not (info and info.phonenum and info.verify_code) or type(info.phonenum) ~= "string" or type(info.verify_code) ~= "string" then
      print("phone_verifycode_reg\239\188\140\230\179\168\229\134\140\229\164\177\232\180\165\239\188\140\229\143\130\230\149\176\230\151\160\230\149\136\239\188\154 ", info)
      return ErrorCode.FAILED
    end
    info.DeviceID = GetClientInfo():getDeviceID() or "cantget"
    info.apiid = LuaInterface:getApiId() or ""
    info.cltversion = LuaInterface:getCltVersion()
    info.clttype = LuaInterface:getCltTye()
    local regInfo = self:http_rpc("login", "phone_verifycode_reg", info)
    if not regInfo then
      return ErrorCode.FAILED
    end
    print("\230\179\168\229\134\140\232\191\148\229\155\158 ", regInfo)
    if regInfo.code ~= ErrorCode.OK then
      if regInfo.code == ErrorCode.PRECHECK_APIID_NOT_OK and info and info.ApiID and ShowTipsLoginFailByApiId then
        ShowTipsLoginFailByApiId(info.ApiID)
      end
      if regInfo.code == ErrorCode.PRECHECK_ACCOUNT_IS_WRONGPWD_LOCK then
        ShowGameTips(GetS(t_ErrorCodeToString[regInfo.code]), 3)
      end
      if regInfo.code == ErrorCode.QUESTION_NOT_MATCH then
        ShowGameTips(GetS(t_ErrorCodeToString[regInfo.code]), 3)
      end
      return regInfo.code, regInfo
    end
    if type(regInfo.authinfo) ~= "table" or not regInfo.authinfo then
      return ErrorCode.FAILED, regInfo
    end
    regInfo.authinfo.isnewuser = nil
    self:save_to_file("current", {
      Uin = regInfo.baseinfo.Uin,
      phone = info.phonenum,
      authinfo = regInfo.authinfo
    })
    local code, result = self:get_account_info(regInfo.baseinfo.Uin)
    return code, result, "first_login", regInfo
  end,
  question_reg = function(self, info, user_data)
    if not (info and info.passwd and info.key1 and info.value1 and info.key2) or not info.value2 then
      print("question_reg,\230\179\168\229\134\140\229\164\177\232\180\165\239\188\140\229\143\130\230\149\176\228\184\141\229\174\140\230\149\180\239\188\154 ", info)
      return ErrorCode.FAILED, nil, nil, nil, 15
    end
    if type(info.key1) ~= "string" or type(info.key2) ~= "string" or type(info.value1) ~= "string" or type(info.value2) ~= "string" then
      print("question_reg,\230\179\168\229\134\140\229\164\177\232\180\165\239\188\140\230\151\160\230\149\136\231\177\187\229\158\139\228\184\141\230\173\163\231\161\174\239\188\154 ", info)
      return ErrorCode.FAILED, nil, nil, nil, 14
    end
    info.value1 = g_recharge_md5_related.md5sum(info.value1, #info.value1)
    info.value2 = g_recharge_md5_related.md5sum(info.value2, #info.value2)
    info.DeviceID = GetClientInfo():getDeviceID() or "cantget"
    info.apiid = LuaInterface:getApiId() or ""
    info.cltversion = LuaInterface:getCltVersion()
    info.clttype = LuaInterface:getCltTye()
    info.Country = type(gFunc_getCountry) == "function" and gFunc_getCountry() or nil
    local code, regInfo, http_data = self:http_rpc_2("login", "question_reg", info, user_data)
    if not http_data and type(code) == "table" then
      code, regInfo = regInfo, code
      if not code then
        code = regInfo.code or 11
      end
    elseif regInfo and type(regInfo) == "table" then
      regInfo = unpack(regInfo)
    end
    if code ~= ErrorCode.OK then
      return code, nil, nil, regInfo, code, http_data
    end
    local errorCode = 0
    print("MNW\233\151\174\233\162\152\229\175\134\231\160\129-\230\179\168\229\134\140\232\191\148\229\155\158 ", regInfo)
    if not regInfo.code then
      errorCode = 10
    end
    if regInfo.code and regInfo.code ~= ErrorCode.OK then
      errorCode = regInfo.code
      if regInfo.code == ErrorCode.PRECHECK_COUNTRY_OUT_OF_SERVICE then
        MessageBox(4, GetS(t_ErrorCodeToString[regInfo.code]), function(btn)
          if btn == "center" then
            _G.IgnoreEsc = false
            if GameExit then
              return GameExit()
            else
              return GetClientInfo():gameExit()
            end
          end
        end)
      end
      if regInfo.code == ErrorCode.PRECHECK_APIID_NOT_OK and info and info.ApiID and ShowTipsLoginFailByApiId then
        ShowTipsLoginFailByApiId(info.ApiID)
      end
      if regInfo.code == ErrorCode.PRECHECK_ACCOUNT_IS_WRONGPWD_LOCK then
        ShowGameTips(GetS(t_ErrorCodeToString[regInfo.code]), 3)
      end
      if regInfo.code == ErrorCode.QUESTION_NOT_MATCH then
        ShowGameTips(GetS(t_ErrorCodeToString[regInfo.code]), 3)
      end
      return regInfo.code, nil, nil, regInfo, errorCode, http_data
    end
    if type(regInfo.authinfo) ~= "table" or not regInfo.authinfo then
      return ErrorCode.FAILED, nil, nil, regInfo, 11, http_data
    end
    local authinfo = regInfo.authinfo
    if authinfo and authinfo.country and gFunc_setCountry then
      gFunc_setCountry(authinfo.country)
    end
    self:save_to_file("current", {
      Uin = regInfo.baseinfo.Uin,
      question = {
        info.key1,
        info.value1
      }
    })
    local code, result = self:get_account_info(regInfo.baseinfo.Uin)
    self.account:OnBuddyDirty()
    self.account:OnAccountDirty()
    BuddyManager:on_switch_account()
    return code, result, "first_login", regInfo, 0, http_data
  end,
  question_check = function(self, Uin)
    local code, info = self:http_rpc("login", "question_check", {Uin = Uin})
    return code, info
  end,
  phone_bind_check = function(self, Uin, phonenum)
    local code, info = self:http_rpc("login", "phone_bind_check", {Uin = Uin, phonenum = phonenum})
    return code, info
  end,
  phone_check = function(self, phonenum)
    local code, info = self:http_rpc("login", "phone_check", {phonenum = phonenum})
    return code, info
  end,
  openid_check = function(self, Uin)
    local code, info = self:http_rpc("login", "openid_check", {Uin = Uin})
    return code, info
  end,
  password_check = function(self, Uin)
    local code, info = self:http_rpc("login", "password_check", {Uin = Uin})
    return code, info
  end,
  uin_phone_check = function(self, Uin)
    local code, info = self:http_rpc("login", "uin_phone_check", {Uin = Uin})
    return code, info
  end,
  get_uin_bind_info = function(self, Uin)
    local code, info = self:http_rpc("login", "get_uin_bind_info", {Uin = Uin})
    return code, info
  end,
  phone_unbind = function(self, phonenum, verifycode)
    local code, info = self:http_rpc("login", "phone_unbind", {phonenum = phonenum, verifycode = verifycode})
    return code, info
  end,
  uin_history = function(self)
    local map = {}
    local history = AccountManager:mergeHistoryFile()
    if not history or table.equal(history, {}) and GetClientInfo().getAllAccountInfos then
      local all_accounts_json = GetClientInfo():getAllAccountInfos()
      if all_accounts_json then
        local json = JSON:decode(all_accounts_json)
        if json and type(json) == "table" then
          history = {}
          for i, v in ipairs(json) do
            if type(v) == "string" then
              local data = JSON:decode(v)
              table.insert(history, data.data)
            end
          end
          local historyName = AccountManager:getHistoryFileName()
          self:save_to_file(historyName, history)
        end
      end
    end
    local list = {}
    local list_history = {}
    local list_hostory_client = {}
    if type(history) == "table" then
      for i = #history, 1, -1 do
        local Uin = type(history[i]) == "table" and history[i].Uin
        if Uin then
          if history[i].Passwd then
            if not list_history[Uin] then
              list_history[Uin] = delegate(function()
                local t = {
                  Uin = Uin,
                  loginType = "Passwd",
                  Passwd = history[i].Passwd,
                  Uname = history[i].Uname,
                  saveMode = history[i].saveMode
                }
                local local_data = self:load_from_file("account_" .. Uin)
                local RoleInfo = local_data and local_data.mysql and local_data.mysql.Account and local_data.mysql.Account.RoleInfo
                t.NickName = RoleInfo and RoleInfo.NickName or ""
                return t
              end)
              table.insert(list_hostory_client, list_history[Uin])
            end
          elseif history[i].question then
            if not list_history[Uin] then
              list_history[Uin] = delegate(function()
                local t = {
                  Uin = Uin,
                  loginType = "question",
                  question = history[i].question,
                  saveMode = history[i].saveMode
                }
                local local_data = self:load_from_file("account_" .. Uin)
                local RoleInfo = local_data and local_data.mysql and local_data.mysql.Account and local_data.mysql.Account.RoleInfo
                t.NickName = RoleInfo and RoleInfo.NickName or ""
                return t
              end)
              table.insert(list_hostory_client, list_history[Uin])
            end
          elseif history[i].authinfo and type(history[i].authinfo) == "table" then
            if history[i].authinfo.openid_type == "wechat" then
              if not list_history[Uin] then
                list_history[Uin] = delegate(function()
                  local t = {
                    Uin = Uin,
                    loginType = "wechat",
                    authinfo = {}
                  }
                  local local_data = self:load_from_file("account_" .. Uin)
                  local RoleInfo = local_data and local_data.mysql and local_data.mysql.Account and local_data.mysql.Account.RoleInfo
                  t.NickName = RoleInfo and RoleInfo.NickName or ""
                  return t
                end)
                table.insert(list_hostory_client, list_history[Uin])
              end
            elseif history[i].authinfo.openid_type == "qq" then
              if not list_history[Uin] then
                list_history[Uin] = delegate(function()
                  local t = {
                    Uin = Uin,
                    loginType = "qq",
                    authinfo = {}
                  }
                  local local_data = self:load_from_file("account_" .. Uin)
                  local RoleInfo = local_data and local_data.mysql and local_data.mysql.Account and local_data.mysql.Account.RoleInfo
                  t.NickName = RoleInfo and RoleInfo.NickName or ""
                  return t
                end)
                table.insert(list_hostory_client, list_history[Uin])
              end
            elseif history[i].MergeType == "Merge" then
              if not list_history[Uin] then
                list_history[Uin] = delegate(function()
                  local t = {
                    Uin = Uin,
                    loginType = "Merge",
                    authinfo = history[i].authinfo
                  }
                  local local_data = self:load_from_file("account_" .. Uin)
                  local RoleInfo = local_data and local_data.mysql and local_data.mysql.Account and local_data.mysql.Account.RoleInfo
                  t.NickName = RoleInfo and RoleInfo.NickName or ""
                  return t
                end)
                table.insert(list_hostory_client, list_history[Uin])
              end
            elseif history[i].authinfo.openid_type == "kuaishou" then
              if not list_history[Uin] then
                list_history[Uin] = delegate(function()
                  local t = {
                    Uin = Uin,
                    loginType = "kuaishou",
                    authinfo = {}
                  }
                  local local_data = self:load_from_file("account_" .. Uin)
                  local RoleInfo = local_data and local_data.mysql and local_data.mysql.Account and local_data.mysql.Account.RoleInfo
                  t.NickName = RoleInfo and RoleInfo.NickName or ""
                  return t
                end)
                table.insert(list_hostory_client, list_history[Uin])
              end
            elseif history[i].openid_type == "channel" then
              if not list_history[Uin] then
                list_history[Uin] = delegate(function()
                  local t = {
                    Uin = Uin,
                    loginType = "channel",
                    authinfo = {}
                  }
                  local local_data = self:load_from_file("account_" .. Uin)
                  local RoleInfo = local_data and local_data.mysql and local_data.mysql.Account and local_data.mysql.Account.RoleInfo
                  t.NickName = RoleInfo and RoleInfo.NickName or ""
                  return t
                end)
                table.insert(list_hostory_client, list_history[Uin])
              end
            elseif history[i].phone and tonumber(history[i].phone) then
              if not list_history[Uin] then
                list_history[Uin] = delegate(function()
                  local t = {
                    Uin = Uin,
                    loginType = "phone",
                    phone = history[i].phone,
                    authinfo = history[i].authinfo
                  }
                  local local_data = self:load_from_file("account_" .. Uin)
                  local RoleInfo = local_data and local_data.mysql and local_data.mysql.Account and local_data.mysql.Account.RoleInfo
                  t.NickName = RoleInfo and RoleInfo.NickName or ""
                  return t
                end)
                table.insert(list_hostory_client, list_history[Uin])
              end
            elseif history[i].loginType == "facebook" then
              if not list_history[Uin] then
                list_history[Uin] = delegate(function()
                  local t = {
                    Uin = Uin,
                    loginType = "facebook",
                    authinfo = history[i].extra and history[i].extra.authinfo or history[i].authinfo
                  }
                  local local_data = self:load_from_file("account_" .. Uin)
                  local RoleInfo = local_data and local_data.mysql and local_data.mysql.Account and local_data.mysql.Account.RoleInfo
                  t.NickName = RoleInfo and RoleInfo.NickName or ""
                  if not t then
                    t.NickName = history[i].extra and history[i].extra.nickname
                  end
                  return t
                end)
                table.insert(list_hostory_client, list_history[Uin])
              end
            elseif history[i].v2LoginType == "token" and not list_history[Uin] then
              list_history[Uin] = delegate(function()
                local t = {
                  Uin = Uin,
                  loginType = history[i].saveMode,
                  authinfo = history[i].authinfo
                }
                local local_data = self:load_from_file("account_" .. Uin)
                local RoleInfo = local_data and local_data.mysql and local_data.mysql.Account and local_data.mysql.Account.RoleInfo
                t.NickName = RoleInfo and RoleInfo.NickName or ""
                if not t then
                  t.NickName = history[i].extra and history[i].extra.nickname
                end
                return t
              end)
              table.insert(list_hostory_client, list_history[Uin])
            end
          end
        end
      end
    end
    list.last_login = AccountManager:getCurrentInfo()
    if IS_NewWeGame_Client and IS_NewWeGame_Client() then
      local s = SdkManager:getTpLoginAccountParams()
      if s and s ~= "" then
        local logininfo = {}
        for k in s:gmatch("[^&]+") do
          local key, value = k:match("([^=]+)=([^=]+)")
          if key and value then
            logininfo[key] = tonumber(value) or value
          end
        end
        logininfo.Uin = getLongUin(logininfo.Uin)
        if not list_history[logininfo.Uin] and not IS_InWegame_DeleteAccountRecord(logininfo.Uin) then
          list_history[logininfo.Uin] = delegate(function()
            local t = {
              Uin = logininfo.Uin,
              authinfo = logininfo,
              wegamehistory = true
            }
            local local_data = self:load_from_file("account_" .. logininfo.Uin)
            local RoleInfo = local_data and local_data.mysql and local_data.mysql.Account and local_data.mysql.Account.RoleInfo
            t.NickName = RoleInfo and RoleInfo.NickName or ""
            return t
          end)
          table.insert(list_hostory_client, list_history[logininfo.Uin])
        end
      end
      local usernames = GetClientInfo():GetNewWeGameUsernames()
      if usernames and usernames ~= "" then
        local usernamelist = split(usernames, "$")
        for _, v in pairs(usernamelist) do
          local longUin = getLongUin(tonumber(v))
          if not list_history[longUin] and not IS_InWegame_DeleteAccountRecord(longUin) then
            list_history[longUin] = delegate(function()
              local t = {
                Uin = longUin,
                loginType = "Passwd",
                Passwd = "",
                wegamehistory = true
              }
              local local_data = self:load_from_file("account_" .. longUin)
              local RoleInfo = local_data and local_data.mysql and local_data.mysql.Account and local_data.mysql.Account.RoleInfo
              t.NickName = RoleInfo and RoleInfo.NickName or ""
              return t
            end)
            table.insert(list_hostory_client, list_history[longUin])
          end
        end
      end
    end
    list.history = list_hostory_client
    list.last_login = AccountManager:getCurrentInfo()
    return list
  end,
  del_uin_history = function(self, uin)
    print("del_uin_history uin", uin)
    print("del_uin_history debug", gDebugTraceback())
    AccountManager:del_uin_history_v2(uin)
    local history = self:load_from_file("history") or {}
    for i = #history, 1, -1 do
      if history[i].Uin and history[i].Uin == uin then
        table.remove(history, i)
      end
    end
    self:save_to_file("history", history)
    self:delete_file("account_" .. uin)
    self:delete_file("groupchat_member_" .. uin)
    self:delete_file("search_backpack_" .. uin)
    local current = self:load_from_file("current")
    if current and current.Uin == uin then
      self:delete_file("current")
      if GetClientInfo().WriteMemFile then
        local env = utils.env
        GetClientInfo():WriteMemFile("current", "current" .. env, "")
      end
      if SdkManager.DeleteAllHistoryAccount then
        SdkManager:DeleteAllHistoryAccount()
      end
    end
    if LuaInterface.removeAccAndHistoryArchiveByUin and string.find(uin, "@") then
      LuaInterface:removeAccAndHistoryArchiveByUin(uin)
    end
  end,
  get_local_account = function(self, uin)
    return self:load_from_file("account_" .. uin)
  end,
  get_recharge_curmoth = function(self)
    local account = self.account
    local leveldb = account and account.leveldb
    return leveldb and leveldb.recharge_curmoth or {}
  end,
  auth_set = function(self, list)
    if type(list) ~= "table" then
      return ErrorCode.PRECHECK_ERROR
    end
    if not list[1] then
      return ErrorCode.PRECHECK_ERROR
    end
    local passwd
    for i, v in ipairs(list) do
      if v[1] == 1 or v[1] == 2 then
        if v[2] and v[3] then
          v[2] = tostring(v[2])
          v[3] = tostring(v[3])
          v[3] = g_recharge_md5_related.md5sum(v[3], #v[3])
        else
          return ErrorCode.PRECHECK_ERROR
        end
      else
        if v[1] == 0 then
          if v[2] then
            v[2] = tostring(v[2])
            passwd = tostring(v[2])
          else
            return ErrorCode.PRECHECK_ERROR
          end
        else
        end
      end
    end
    local scene_info = {
      scene_id = "27",
      card_id = "PASSWORD_SETTING_POPUP_TOP",
      comp_id = "",
      event_code = "click",
      cid_type = "",
      cid = ""
    }
    local extraParams = {
      scene_info = scene_info,
      exp_ids = "",
      resson = "user"
    }
    local code = self:remote_call("baseinfo", "auth_set", list, extraParams)
    if code == ErrorCode.OK and passwd then
      do
        local conn = self.conn
        conn:close()
        local chatpushconn = self.chatpushconn
        chatpushconn:close()
      end
      local result, code
      if LoginService:UseLoginV2() then
        local reqParam = {}
        reqParam.attach = g_uNameLoginCommonParam()
        reqParam.mode = "uin"
        reqParam.data = {
          uin = AccountManager:getUin(),
          passwd = passwd
        }
        print("AccountManager auth_set loginV2 reqParam = ", reqParam)
        result, code = LoginService:loginV2(reqParam, nil, true)
      else
        code = self:login(Uin, passwd)
      end
      return code
    end
    return code
  end,
  set_noviceGuideFlag = function(self, val)
    return self:remote_call("baseinfo", "set_noviceGuideFlag", val)
  end,
  get_noviceGuideFlag = function(self)
    return self.account:get_noviceGuideFlag()
  end,
  role_lock = function(self)
    return self:remote_call("baseinfo", "role_lock")
  end,
  role_unlock = function(self)
    return self:remote_call("baseinfo", "role_unlock")
  end,
  check_role_unlock = function(self)
    local account = self.account
    local info = account:role_lock_info()
    return info and true or false
  end,
  role_lock_info = function(self)
    local account = self.account
    return account:role_lock_info()
  end,
  other_role_lock_info = function(self, Uin)
    return self:remote_call("baseinfo", "other_role_lock_info", Uin)
  end,
  sendCommonParam = function(self, params)
    if not self.conn then
      return
    end
    local seq = gen_gid()
    self.conn:sendnow({
      2,
      seq,
      params
    })
  end,
  reg = function(self, Passwd)
    if not self:version_check_login() then
      return ErrorCode.PRECHECK_SMS_VERSION_TOO_LOW
    end
    local standalone = self.container.cfg.standalone
    local conn = self.conn
    print("mnw\230\150\176\230\137\139\229\188\149\229\175\188 \230\184\184\229\174\162\230\179\168\229\134\140reg start ... ")
    local info = {
      DeviceID = type(GetClientInfo().getDeviceID) == "function" and GetClientInfo():getDeviceID() or "cantget",
      ApiId = LuaInterface:getApiId(),
      AccountName = LuaInterface:getAccountName(),
      Longitude = LuaInterface:getLongtitude(),
      Latitude = LuaInterface:getLantitude(),
      CltVersion = LuaInterface:getCltVersion(),
      CltType = LuaInterface:getCltTye(),
      OpenString = LuaInterface:getOpenString(),
      Passwd = Passwd or LuaInterface:getPasswd(),
      Country = type(gFunc_getCountry) == "function" and gFunc_getCountry() or nil,
      BindDeviceID = 1,
      lang = get_game_lang()
    }
    if canUseNewCommonParam() then
      if httpServer.g_generateCommonParamForServer then
        local scene_info = {
          scene_id = "10000",
          card_id = "tech_login_page",
          comp_id = "",
          event_code = "login_active",
          cid_type = "",
          cid = ""
        }
        local common_param = httpServer:g_generateCommonParamForServer(scene_info, "", "user")
        for key, value in pairs(common_param) do
          info[key] = value
        end
      end
    elseif g_generateCommonParamForServer then
      local scene_info = {
        scene_id = "10000",
        card_id = "tech_login_page",
        comp_id = "",
        event_code = "login_active",
        cid_type = "",
        cid = ""
      }
      local common_param = g_generateCommonParamForServer(scene_info, "", "user")
      for key, value in pairs(common_param) do
        info[key] = value
      end
    end
    if string.len(info.DeviceID) >= 8 then
      info.Passwd = info.DeviceID
    end
    if info.Passwd == "0" then
      local now_ = getServerNow()
      local auth_ = gFunc_getmd5(now_)
      info.Passwd = string.sub(auth_, 2, 9)
    end
    print("mnw\230\150\176\230\137\139\229\188\149\229\175\188 \230\184\184\229\174\162\230\179\168\229\134\140reg info =", info)
    if standalone == true then
      print("\229\141\149\230\156\186\230\168\161\229\188\143\230\179\168\229\134\140")
      local sample = loadwwwcache("sample")
      if gIsSingleGame then
        sample.mysql.Account.Uin = 666
        local roleinfo = self:load_from_file("tmp1")
        if roleinfo and roleinfo.NickName ~= nil and roleinfo.NickName ~= "" then
          local ret1, ret2 = self:get_account_info(sample.mysql.Account.Uin)
          AccountManager:loadSingleRoleInfo(roleinfo)
          if GetClientInfo().luaLoginCallback then
            print("GetClientInfo():luaLoginCallback(1" .. tostring(sample.mysql.Account.Uin))
            GetClientInfo():luaLoginCallback(1, sample.mysql.Account.Uin)
          end
          return ret1, ret2
        end
      end
      local Uin = sample.mysql.Account.Uin
      if type(Uin) == "number" and Uin <= 1 then
        Uin = 1
      end
      if GetClientInfo().luaLoginCallback then
        print("GetClientInfo():luaLoginCallback(1" .. tostring(Uin))
        GetClientInfo():luaLoginCallback(1, Uin)
      end
      return self:get_account_info(Uin), "first_login"
    end
    conn:set_auth_func(function()
      local account = self.account
      if account.Uin <= 1 then
        conn:seterrorinfo(nil, nil)
        local code, authinfo, baseinfo = self.cluster.login.reg(info, account.Account.RoleInfo)
        print("reg \230\179\168\229\134\140\232\191\148\229\155\158 ", code, authinfo)
        conn:seterrorinfo(code, authinfo)
        if PopLockScreenMessageBoxAsRegOverLoad and code == ErrorCode.PRECHECK_REG_OVERLOAD then
          PopLockScreenMessageBoxAsRegOverLoad()
        end
        if code == ErrorCode.OK then
          conn.authed = true
          conn.token = authinfo.token
          conn.sign = authinfo.sign
          conn.other = authinfo.other
          if baseinfo and baseinfo.country and gFunc_setCountry then
            gFunc_setCountry(baseinfo.country)
          end
          self.account.islogin = true
          self.account:setuin(authinfo.Uin)
          conn.isnewuser = authinfo.isnewuser
          self:save_to_file("current", {
            Uin = authinfo.Uin,
            Passwd = info.Passwd,
            IsGuest = true
          })
          account:setuin(authinfo.Uin)
          if GetClientInfo().luaLoginCallback then
            print("reg GetClientInfo():luaLoginCallback(1" .. tostring(authinfo.Uin))
            GetClientInfo():luaLoginCallback(1, authinfo.Uin)
          end
          self:trigger("postSetAccount", 999, "")
          self:oplog_login_check_connect(authinfo.Uin, "reg")
        else
          conn.authed = false
          conn.token = nil
          conn.sign = nil
          conn.other = nil
          local error_report = " reg error code" .. code
          self:oplog_login_error("", "reg", error_report)
          if code == ErrorCode.PRECHECK_COUNTRY_OUT_OF_SERVICE then
            MessageBox(4, GetS(t_ErrorCodeToString[code]), function(btn)
              if btn == "center" then
                _G.IgnoreEsc = false
                if GameExit then
                  return GameExit()
                else
                  return GetClientInfo():gameExit()
                end
              end
            end)
          end
        end
      else
        conn:seterrorinfo(nil, nil)
        local code, authinfo, baseData = self.cluster.login.auth({
          Uin = Uin,
          Passwd = Passwd,
          ApiId = LuaInterface:getApiId(),
          CltVersion = LuaInterface:getCltVersion(),
          DeviceID = type(GetClientInfo().getDeviceID) == "function" and GetClientInfo():getDeviceID() or "cantget",
          Country = type(gFunc_getCountry) == "function" and gFunc_getCountry() or nil,
          lang = get_game_lang()
        })
        conn:seterrorinfo(code, authinfo)
        print("reg \231\153\187\229\189\149\232\191\148\229\155\158", code, authinfo)
        if code == ErrorCode.OK then
          conn.authed = true
          conn.token = authinfo.token
          conn.sign = authinfo.sign
          conn.other = authinfo.other
          if baseData and baseData.country and gFunc_setCountry then
            gFunc_setCountry(baseData.country)
          end
          account.islogin = true
          self.account.islogin = true
          self.account:setuin(authinfo.Uin)
          conn.isnewuser = authinfo.isnewuser
          self:save_to_file("current", {
            Uin = authinfo.Uin,
            Passwd = info.Passwd
          })
          if GetClientInfo().luaLoginCallback then
            print("reg GetClientInfo():luaLoginCallback(2" .. tostring(authinfo.Uin))
            GetClientInfo():luaLoginCallback(2, authinfo.Uin)
          end
          self:oplog_login_check_connect(authinfo.Uin, "reg auth")
        else
          conn.authed = false
          conn.token = nil
          conn.sign = nil
          conn.other = nil
          local error_report = " reg login error code" .. code
          self:oplog_login_error("", "reg", error_report, {authinfo = authinfo})
        end
      end
    end)
    self:get_account_info(1)
    ShowNoTransparentLoadLoop()
    local code = self:data_update(true)
    HideNoTransparentLoadLoop()
    if conn.authed then
      return ErrorCode.OK, nil, false, code
    else
      return ErrorCode.FAILED, nil, false, code
    end
  end,
  on_room_enter = function(self)
    local conn = self.conn
    if not conn.authed then
      conn:auth()
    end
  end,
  clear_account_data = function(self)
    self:delete_file("account")
    if self.account then
      self.account:destroy()
    end
  end,
  requestEnterGame = function(self, user_data)
    if not self:version_check_login() then
      return ErrorCode.PRECHECK_SMS_VERSION_TOO_LOW
    end
    local ApiID = LuaInterface:getApiId()
    local ispc = LuaInterface:ispc()
    local filename = AccountManager:getCurrentFileName()
    print("Hook Method requestEnterGame", ApiID, ispc, ",filename=", filename)
    local current = self:load_from_file(filename)
    print("requestEnterGame current", current, gDebugTraceback())
    if current then
      local extra = current.extra
      local platform = extra and extra.platform
      if platform and platform == "facebook" then
        local standalone = self.container.cfg.standalone
        if standalone == true then
          local filename = AccountManager:getCurrentFileName()
          local current = self:load_from_file(filename)
          Uin = Uin or current and current.Uin or 1
          if GetClientInfo().luaLoginCallback then
            print("GetClientInfo():luaLoginCallback(2" .. tostring(uin))
            GetClientInfo():luaLoginCallback(2, Uin)
          end
          local code, ret = self:get_account_info(Uin)
          return code, ret
        else
          local authinfo = extra.authinfo
          if authinfo then
            return self:requestEnterGameWithAuthInfo(authinfo)
          end
        end
      end
    end
    if GetFacebookLoginInfo then
      local is_facebook_login, facebook_token, facebook_id, facebook_nickname = GetFacebookLoginInfo()
      if is_facebook_login and facebook_token and facebook_id then
        return self:requestEnterGameByOpenstring(facebook_id, facebook_token)
      end
    end
    if ApiID == 60 or ApiID == 56 or ApiID == 47 or ApiID == 121 or ApiID == 122 or ApiID == 123 or GetClientInfo():isQQGamePcApi(ApiID) or ApiID == 124 or ApiID == 125 or ApiID == 126 or ApiID == 127 or ApiID == 102 or ApiID == 128 or ApiID == 402 or ApiID == 129 then
      if ApiID == 102 and GetClientInfo():getEnterParam("rail_session_ticket") == "" then
        if GetClientInfo().update_rail_session_ticket then
          GetClientInfo():update_rail_session_ticket()
        end
        for i = 1, 300 do
          if GetClientInfo().update_rail_session_ticket then
            GetClientInfo():update_rail_session_ticket()
          end
          if GetClientInfo():getEnterParam("rail_session_ticket") ~= "" then
            break
          end
          threadpool:wait(0.1)
        end
      end
      if ApiID == 402 then
        if AccountManager:check_standalone() then
          local steam_current = current or self:load_from_file("current")
          print("steam\231\153\187\229\189\149 \230\156\172\229\156\176\230\156\137\232\180\166\229\143\183 steam_current=", steam_current)
          local _Uin
          if steam_current then
            _Uin = steam_current.Uin
            print("steam\231\153\187\229\189\149 \230\156\172\229\156\176\230\156\137\232\180\166\229\143\183uin=", _Uin)
          else
            _Uin = 1
            local sample = loadwwwcache("sample")
            print("steam\231\153\187\229\189\149 \228\189\191\231\148\168sample\232\180\166\229\143\183")
            if gIsSingleGame then
              print("\229\141\149\230\156\186\230\168\161\229\188\143 gIsSingleGame")
              _Uin = 666
              sample.mysql.Account.Uin = _Uin
              local roleinfo = self:load_from_file("tmp1")
              if roleinfo and roleinfo.NickName ~= nil and roleinfo.NickName ~= "" then
                local ret1, ret2 = self:get_account_info(_Uin)
                AccountManager:loadSingleRoleInfo(roleinfo)
                if GetClientInfo().luaLoginCallback then
                  print("GetClientInfo():luaLoginCallback(1" .. tostring(_Uin))
                  GetClientInfo():luaLoginCallback(1, _Uin)
                end
                return ret1, ret2
              end
            else
            end
            print("steam\231\153\187\229\189\149 \228\189\191\231\148\168sample\232\180\166\229\143\183 _Uin=", _Uin)
            if GetClientInfo().luaLoginCallback then
              GetClientInfo():luaLoginCallback(1, _Uin)
            end
          end
          local code, msg = self:get_account_info(_Uin)
          return code, msg, nil, ErrorCode.NETWORK_ERROR
        end
        if not ifNetworkStateOK(true) then
          return ErrorCode.FAILED, "openstring is invalid", false, ErrorCode.NETWORK_ERROR
        end
        local TAG = "[account]-"
        if GetClientInfo():getEnterParam("ticket") == "" then
          print(TAG, "AuthSessionTicketFromServer before \229\176\157\232\175\149\233\135\141\230\150\176\232\142\183\229\143\150ticket")
          if GetClientInfo() and GetClientInfo().RequiredAuthSessionTicket then
            GetClientInfo():RequiredAuthSessionTicket()
          end
          if GetClientInfo().AuthSessionTicketFromServer then
            GetClientInfo():AuthSessionTicketFromServer()
          end
          for i = 1, 300 do
            threadpool:wait(0.1)
            print(TAG, "AuthSessionTicketFromServer wait running=", threadpool.running and true or false)
            if GetClientInfo():getEnterParam("ticket") ~= "" then
              break
            end
          end
        end
        print(TAG, "steam ticket=", GetClientInfo():getEnterParam("ticket"))
      end
      local openstring = SdkManager:getTpLoginAccountParams()
      local accountname = SdkManager:getTpLoginAccount()
      if ApiID == 129 and GetClientInfo().GetFunnyCoreLoginAccountInfo then
        for i = 1, 300 do
          if not openstring or openstring == "" then
            GetClientInfo():GetFunnyCoreLoginAccountInfo()
          else
            break
          end
          threadpool:wait(0.1)
          openstring = SdkManager:getTpLoginAccountParams()
        end
      end
      if not openstring or openstring == "" then
        self:change_standalone(true)
        return ErrorCode.FAILED, "openstring is invalid", false, ErrorCode.NETWORK_ERROR
      end
      return self:requestEnterGameByOpenstring(accountname, openstring)
    elseif 110 <= ApiID and ApiID <= 120 or ApiID == 410 or ApiID == 411 or ApiID == 130 or ApiID == 131 or ApiID == 132 then
      local isWebPC = ApiID == 410
      local TpLoginAccountParams = SdkManager:getTpLoginAccountParams()
      if IS_NewWeGame_Client and IS_NewWeGame_Client() then
        if isWebPC then
          print("\230\150\176\229\190\174\231\171\175\231\153\187\229\189\149 requestEnterGame TpLoginAccountParams=", TpLoginAccountParams)
        end
        if not IsStandAloneMode() then
          local weg_current = self:load_from_file("current")
          local tmpuin = g_NewWeGameCurrentLoginUin
          local selectUin = tmpuin == 0 and 0 or getLongUin(tmpuin)
          if selectUin == 0 and weg_current and weg_current.Uin then
            selectUin = getLongUin(weg_current.Uin)
          end
          local weg_accountInfo = self:uin_history()
          
          local function isAccoutInHistory(uin)
            local currentLoginInfo, historyLoginInfo
            if weg_accountInfo and weg_accountInfo.last_login and uin == weg_accountInfo.last_login.Uin then
              currentLoginInfo = weg_accountInfo.last_login
            end
            if weg_accountInfo and weg_accountInfo.history then
              for k, historyItem in pairs(weg_accountInfo.history) do
                if uin == historyItem.Uin then
                  historyLoginInfo = historyItem
                  break
                end
              end
            end
            if currentLoginInfo and historyLoginInfo and currentLoginInfo.Uin == historyLoginInfo.Uin then
              if (not (not currentLoginInfo.authinfo and currentLoginInfo.Passwd) or currentLoginInfo.Passwd == "") and currentLoginInfo.wegamehistory then
                return currentLoginInfo
              end
              if historyLoginInfo.wegamehistory and (not (not historyLoginInfo.authinfo and historyLoginInfo.Passwd) or historyLoginInfo.Passwd == "") then
                return historyLoginInfo
              end
            else
              return currentLoginInfo or historyLoginInfo
            end
          end
          
          local selectAccoutInfo = isAccoutInHistory(selectUin)
          if selectAccoutInfo and selectAccoutInfo.wegamehistory then
            if selectAccoutInfo.authinfo then
              return self:requestEnterGameWithAuthInfo(selectAccoutInfo.authinfo)
            elseif not selectAccoutInfo.Passwd or selectAccoutInfo.Passwd == "" then
              if GetInst("MiniUIManager"):GetCtrl("MiniUIPwdLoginMain") then
                return
              end
              GetInst("MiniUIManager"):OpenUI("main_miniaccount", "miniui/miniworld/login", "MiniUIPwdLoginMain", {
                Uin = tostring(getShortUin(selectAccoutInfo.Uin)) or ""
              })
              ShowGameTips(GetS(3105))
              HideNoTransparentLoadLoop()
              return ErrorCode.FAILED
            else
              local code, msg, is_sdk_login, error_code, extra_data = self:login(selectAccoutInfo.Uin, selectAccoutInfo.Passwd, user_data)
              msg = msg or ""
              return code, msg, is_sdk_login, error_code, extra_data
            end
          else
            local code, msg, is_sdk_login, error_code, extra_data = self:login(nil, nil, user_data)
            msg = msg or ""
            return code, msg, is_sdk_login, error_code, extra_data
          end
        else
          local code, msg, is_sdk_login, error_code, extra_data = self:login(nil, nil, user_data)
          msg = msg or ""
          return code, msg, is_sdk_login, error_code, extra_data
        end
      else
        if isWebPC then
          print("\230\151\167\229\190\174\231\171\175\231\153\187\229\189\149 requestEnterGame TpLoginAccountParams=", TpLoginAccountParams)
          if AccountManager:check_standalone() then
            local _Uin
            local web_current = current or self:load_from_file("current")
            if web_current then
              _Uin = web_current.Uin
              print("\230\151\167\229\190\174\231\171\175\231\153\187\229\189\149 \230\156\172\229\156\176\230\156\137\232\180\166\229\143\183uin=", _Uin)
            else
              _Uin = 1
              local sample = loadwwwcache("sample")
              print("\230\151\167\229\190\174\231\171\175\231\153\187\229\189\149 \228\189\191\231\148\168sample\232\180\166\229\143\183 _Uin=", _Uin)
              if GetClientInfo().luaLoginCallback then
                GetClientInfo():luaLoginCallback(1, _Uin)
              end
            end
            local code, msg = self:get_account_info(_Uin)
            return code, msg, nil, ErrorCode.NETWORK_ERROR
          end
          if not ifNetworkStateOK(true) then
            print("\230\151\167\229\190\174\231\171\175\231\153\187\229\189\149 \230\178\161\230\156\137\231\189\145\231\187\156\231\155\180\230\142\165\232\191\148\229\155\158")
            return ErrorCode.FAILED, "network is invalid", false, ErrorCode.NETWORK_ERROR
          end
        end
        if TpLoginAccountParams then
          local logininfo = {}
          for k in TpLoginAccountParams:gmatch("[^&]+") do
            local key, value = k:match("([^=]+)=([^=]+)")
            if key and value then
              logininfo[key] = tonumber(value) or value
            end
          end
          return self:requestEnterGameWithAuthInfo(logininfo)
        end
      end
      return ErrorCode.FAILED
    else
      local code, msg, is_sdk_login, error_code, extra_data = self:login(nil, nil, user_data)
      msg = msg or ""
      print("\229\184\184\231\148\168\230\184\160\233\129\147\231\153\187\229\189\149 requestEnterGame code=", code, ",msg=", msg, ",is_sdk_login=", is_sdk_login, ",error_code=", error_code, ",extra_data=", extra_data)
      return code, msg, is_sdk_login, error_code, extra_data
    end
  end,
  requestEnterGameByOpenstring = function(self, accountname, openstring)
    local TAG = "[requestEnterGameByOpenstring]-"
    if not self:version_check_login() then
      return ErrorCode.PRECHECK_SMS_VERSION_TOO_LOW
    end
    print(TAG, "req", accountname, openstring)
    local conn = self.conn
    conn:start()
    local current = self:load_from_file("current")
    local Uin = current and current.Uin or LuaInterface:getUin()
    if type(Uin) == "number" and Uin <= 0 then
      Uin = 1
    end
    if current and current.AccountName ~= accountname then
      Uin = 1
    end
    local extra
    if GetFacebookLoginInfo then
      local is_facebook_login, facebook_token, facebook_id, facebook_nickname = GetFacebookLoginInfo()
      if is_facebook_login and facebook_token and facebook_id then
        extra = {
          platform = "facebook",
          id = facebook_id,
          nickname = facebook_nickname
        }
      end
    end
    conn:set_auth_func(function()
      local account = self.account
      local RoleInfo = self:load_from_file("tmp1")
      conn:seterrorinfo(nil, nil)
      print(TAG, "login.auth req")
      local code, authinfo, baseData = self.cluster.login.auth({
        AccountName = accountname,
        OpenString = openstring,
        ApiId = LuaInterface:getApiId(),
        CltVersion = LuaInterface:getCltVersion(),
        RoleInfo = account.Account.RoleInfo,
        DeviceID = GetClientInfo():getDeviceID() or "cantget",
        Longitude = LuaInterface:getLongtitude(),
        Latitude = LuaInterface:getLantitude(),
        CltType = LuaInterface:getCltTye(),
        Country = type(gFunc_getCountry) == "function" and gFunc_getCountry() or nil,
        extra = extra,
        lang = get_game_lang()
      })
      print(TAG, "login.auth resp code=", code, ",authinfo=", authinfo)
      conn.isnewuser = false
      conn:seterrorinfo(code, authinfo)
      if code == ErrorCode.OK then
        conn.authed = true
        conn.token = authinfo.token
        conn.sign = authinfo.sign
        conn.other = authinfo.other
        if baseData and baseData.country and gFunc_setCountry then
          gFunc_setCountry(baseData.country)
        end
        self.account.islogin = true
        self.account:setuin(authinfo.Uin)
        conn.isnewuser = authinfo.isnewuser
        if extra then
          extra.authinfo = authinfo
        end
        self:save_to_file("current", {
          Uin = authinfo.Uin,
          AccountName = accountname,
          extra = extra
        })
        self:oplog_login_check_connect(authinfo.Uin, "requestEnterGameByOpenstring")
      else
        conn.authed = false
        conn.token = nil
        conn.sign = nil
        conn.other = nil
        local error_report = " requestEnterGameByOpenstring no ok" .. code
        self:oplog_login_error(Uin, "requestEnterGameByOpenstring", error_report)
      end
    end)
    self:get_account_info(Uin)
    ShowNoTransparentLoadLoop()
    local code = self:data_update(true)
    HideNoTransparentLoadLoop()
    self:policy_limit_login_check_log()
    if code == ErrorCode.STEAM_AUTH_FAILED then
      return code, conn.isnewuser and "first_login" or "", true
    end
    return ErrorCode.OK, conn.isnewuser and "first_login" or "", true
  end,
  requestEnterGameByInputuin = function(self, uin, passwd)
    return self:login(uin, passwd)
  end,
  requestEnterGameWithAuthInfo = function(self, authinfo, bNotSaveCurrent)
    print("request enter game with authinfo=", authinfo, gDebugTraceback())
    if not self:version_check_login() then
      return ErrorCode.PRECHECK_SMS_VERSION_TOO_LOW
    end
    local Uin = authinfo.Uin
    if not Uin or Uin < 1000 then
      return ErrorCode.FAILED, "Uin is less thant 1000", false, 4037
    end
    if self:check_standalone() then
      if GetClientInfo().luaLoginCallback then
        GetClientInfo():luaLoginCallback(2, Uin)
      end
      local code, msg = self:get_account_info(Uin)
      print("\229\141\149\230\156\186\230\168\161\229\188\143 enter requestEnterGameWithAuthInfo \229\141\149\230\156\186\230\168\161\229\188\143\230\151\160\233\156\128\232\175\183\230\177\1302")
      return code, msg, false, ErrorCode.NETWORK_ERROR
    end
    local conn = self.conn
    conn:start()
    conn:set_auth_func(function()
      local account = self.account
      conn.authed = false
      conn.token = authinfo.token
      conn:seterrorinfo(nil, nil)
      local common_param
      if g_generateCommonParamForServer then
        local scene_info = {
          scene_id = "10000",
          card_id = "tech_login_page",
          comp_id = "",
          event_code = "login_active",
          cid_type = "",
          cid = ""
        }
        common_param = g_generateCommonParamForServer(scene_info, "", "user")
      end
      conn.login_common_param = common_param
      print("requestEnterGameWithAuthInfo ")
      local code = conn:heartbeat(true)
      conn.errorcode = code
      if code == ErrorCode.OK then
        self.pwd_wrong = false
        conn.authed = true
        conn.token = authinfo.token
        conn.sign = authinfo.sign
        if reset_login_sign then
          reset_login_sign()
        end
        conn.other = authinfo.other
        self.account.islogin = true
        account:setuin(authinfo.Uin)
        conn.isnewuser = authinfo.isnewuser
        self:oplog_login_check_connect(authinfo.Uin, "requestEnterGameWithAuthInfo")
        if GetClientInfo().luaLoginCallback then
          print("GetClientInfo():luaLoginCallback(1" .. tostring(authinfo.Uin))
          GetClientInfo():luaLoginCallback(1, authinfo.Uin)
        end
      else
        conn.authed = false
        conn.token = nil
        conn.sign = nil
        conn.other = nil
        local error_report = "Uin:" .. Uin .. " requestEnterGameWithAuthInfo no ok" .. code
        self:oplog_login_error(Uin, "requestEnterGameWithAuthInfo", error_report)
      end
    end)
    self:get_account_info(Uin)
    ShowNoTransparentLoadLoop()
    local code = self:data_update(true)
    HideNoTransparentLoadLoop()
    print("after update:", code)
    if code == ErrorCode.PRECHECK_ACCOUNT_IS_FREEZED or code == ErrorCode.PRECHECK_ACCOUNT_IS_WRITTEN_OFF then
      return code, nil, false, code
    end
    if code == ErrorCode.PARAM_FORMAT_ERR or code == ErrorCode.LOGIN_DEVICE_LIMIT or code == ErrorCode.REG_DEVICE_LIMIT or code == ErrorCode.LOGIN_IP_LIMIT or code == ErrorCode.REG_IP_LIMITT then
      return code, nil, false, code
    end
    if not bNotSaveCurrent then
      local filename = AccountManager:getCurrentFileName()
      self:save_to_file(filename, {Uin = Uin, authinfo = authinfo})
    end
    if self:getloginsafeverify() then
      self:policy_limit_login_check_log()
      return code, authinfo.isnewuser and "first_login" or nil, false, code
    end
    self:policy_limit_login_check_log()
    if code == ErrorCode.AUTH_TS_TIMEOUT or code == ErrorCode.PASSWD_TOKEN_TS_ERR or code == ErrorCode.ACCOUNT_AUTHINFO_NOT_OK or code == ErrorCode.AUTH_TOKEN_UNBIND then
      return code, nil, false, code
    end
    return ErrorCode.OK, authinfo.isnewuser and "first_login" or nil, false, code
  end,
  request_enter_game_with_authinfo = function(self, authinfo)
    print(" request enter game with authinfo", authinfo)
    if not self:version_check_login() then
      return ErrorCode.PRECHECK_SMS_VERSION_TOO_LOW
    end
    local conn = self.conn
    conn:start()
    local Uin = authinfo.Uin
    if not Uin or Uin < 1000 then
      return ErrorCode.FAILED, "Uin is less thant 1000"
    end
    conn:set_auth_func(function()
      local account = self.account
      conn.authed = false
      conn.token = authinfo.token
      conn:seterrorinfo(nil, nil)
      local code = conn:heartbeat()
      conn.errorcode = code
      if code == ErrorCode.OK then
        conn.authed = true
        conn.token = authinfo.token
        conn.sign = authinfo.sign
        conn.other = authinfo.other
        self.account.islogin = true
        account:setuin(authinfo.Uin)
        conn.isnewuser = authinfo.isnewuser
      else
        conn.authed = false
        conn.token = nil
        conn.sign = nil
        conn.other = nil
      end
    end)
    self:get_account_info(Uin)
    ShowNoTransparentLoadLoop()
    local code = self:data_update(true)
    HideNoTransparentLoadLoop()
    print("after update:", code)
    if code == ErrorCode.PRECHECK_ACCOUNT_IS_FREEZED or code == ErrorCode.PRECHECK_ACCOUNT_IS_WRITTEN_OFF or code == ErrorCode.NETWORK_ERROR then
      return code
    end
    if self:getloginsafeverify() then
      self:policy_limit_login_check_log()
      return code, authinfo.isnewuser and "first_login" or nil
    end
    self:policy_limit_login_check_log()
    return code, authinfo.isnewuser and "first_login" or nil
  end,
  bindAccount = function(self, Uin, passwd, code, question)
    print("bindAccount ", Uin, passwd, code)
    local nickname = AccountManager:getNickName()
    if code and code ~= 0 and code ~= "" then
      if type(question) == "table" then
        for i, v in ipairs(question) do
          if (v[1] == 1 or v[1] == 2) and v[2] and v[3] then
            v[2] = tostring(v[2])
            v[3] = tostring(v[3])
            v[3] = g_recharge_md5_related.md5sum(v[3], #v[3])
          end
        end
      end
      local code, name = self:http_rpc("passwd", "passwd_by_sms", {
        Uin = Uin,
        passwd = passwd,
        code = code,
        CltVersion = LuaInterface:getCltVersion(),
        lang = get_game_lang and get_game_lang() or 0,
        question = question
      })
      if code == ErrorCode.OK then
        if self.account and self.account.Uin == Uin then
          self:save_to_file("current", {Uin = Uin, Passwd = passwd})
          do
            local conn = self.conn
            conn:close()
            local chatpushconn = self.chatpushconn
            chatpushconn:close()
          end
          local code = self:login(Uin, passwd)
          return code, nickname
        else
          return code, name
        end
      end
      return code
    else
      if #passwd <= 3 then
        return ErrorCode.ACCOUNT_PASSWD_NOT_OK
      end
      local code = self:remote_call("baseinfo", "passwd", passwd)
      if code == ErrorCode.OK then
        self:save_to_file("current", {Uin = Uin, Passwd = passwd})
        do
          local conn = self.conn
          conn:close()
          local chatpushconn = self.chatpushconn
          chatpushconn:close()
        end
        local code = self:login(Uin, passwd)
        return code, nickname
      end
      return code
    end
  end,
  logout = function(self, isRemoveCallback)
    local conn = self.conn
    conn:close(isRemoveCallback)
    local chatpushconn = self.chatpushconn
    chatpushconn:close()
  end,
  setAccountPasswd = function(self, string_of_uin, Passwd, code, fromType)
    print("start setAccountPasswd")
    if not self:version_check_login() then
      return ErrorCode.PRECHECK_SMS_VERSION_TOO_LOW
    end
    string_of_uin = tostring(string_of_uin)
    self.pwd_wrong = false
    local findhistory = false
    local datadef = AccountManager:get_account_history_list()
    local mininum = #datadef
    for i = 1, mininum do
      if datadef[i].Uin ~= nil then
        local stringuin = tostring(datadef[i].Uin) or ""
        if string_of_uin == stringuin then
          print("setAccountPasswd history find true ")
          findhistory = true
          break
        end
      end
    end
    if not findhistory and (Passwd == "0" or Passwd == 0) then
      print("setAccountPasswd can not login ")
      local error_report = " setAccountPasswd Passwd:" .. Passwd
      self:oplog_login_error(string_of_uin, "setAccountPasswd", error_report)
      return false, ErrorCode.ACCOUNT_PASSWD_NOT_OK
    end
    if OWorldList and OWorldList:getInstance().beforeSwitchAccount then
      OWorldList:getInstance():beforeSwitchAccount()
    elseif CSMgr.beforeSwitchAccount then
      CSMgr:beforeSwitchAccount()
    end
    local origin_account = self.account
    if origin_account then
      origin_account:flush()
    end
    local Uin = type(string_of_uin) == "string" and string_of_uin:match("@") and string_of_uin or tonumber(string_of_uin)
    local conn = self.conn
    local origin_conninfo = {
      authed = conn.authed,
      token = conn.token,
      other = conn.other,
      sign = conn.sign
    }
    conn:close()
    local chatpushconn = self.chatpushconn
    chatpushconn:close()
    local origin_auth_func = conn:get_auth_func()
    conn:set_auth_func(function()
      conn:seterrorinfo(nil, nil)
      local autoInfo = {
        Uin = Uin,
        Passwd = Passwd,
        ApiId = LuaInterface:getApiId(),
        CltVersion = LuaInterface:getCltVersion(),
        isswitch = true,
        DeviceID = type(GetClientInfo().getDeviceID) == "function" and GetClientInfo():getDeviceID() or "cantget",
        Country = type(gFunc_getCountry) == "function" and gFunc_getCountry() or nil,
        lang = get_game_lang()
      }
      if canUseNewCommonParam() then
        if httpServer.g_generateCommonParamForServer then
          local scene_info = {
            scene_id = "10000",
            card_id = "tech_login_page",
            comp_id = "",
            event_code = "login_active",
            cid_type = "",
            cid = ""
          }
          local common_param = httpServer:g_generateCommonParamForServer(scene_info, "", "user")
          for key, value in pairs(common_param) do
            autoInfo[key] = value
          end
        end
      elseif g_generateCommonParamForServer then
        local scene_info = {
          scene_id = "10000",
          card_id = "tech_login_page",
          comp_id = "",
          event_code = "login_active",
          cid_type = "",
          cid = ""
        }
        local common_param = g_generateCommonParamForServer(scene_info, "", "user")
        for key, value in pairs(common_param) do
          autoInfo[key] = value
        end
      end
      local code, authinfo, baseData = self.cluster.login.auth(autoInfo)
      conn:seterrorinfo(code, authinfo)
      if code == ErrorCode.OK then
        Uin = authinfo.Uin
        conn.authed = true
        conn.token = authinfo.token
        conn.sign = authinfo.sign
        conn.other = authinfo.other
        if baseData and baseData.country and gFunc_setCountry then
          gFunc_setCountry(baseData.country)
        end
        self.account.islogin = true
        self.account:setuin(authinfo.Uin)
        conn.isnewuser = authinfo.isnewuser
        if GetClientInfo().luaLoginCallback then
          print("GetClientInfo():luaLoginCallback(2" .. tostring(Uin))
          GetClientInfo():luaLoginCallback(2, Uin)
        end
        self:oplog_login_check_connect(authinfo.Uin, "setAccountPasswd")
      else
        conn.authed = false
        conn.token = nil
        conn.sign = nil
        conn.other = nil
        local error_report = "uin:" .. string_of_uin .. "Passwd:" .. Passwd .. " setAccountPasswd code:" .. code
        self:oplog_login_error(string_of_uin, "setAccountPasswd", error_report)
        if code == ErrorCode.PRECHECK_APIID_NOT_OK then
          local ApiID_Svr = authinfo and authinfo.ApiID
          if ApiID_Svr and ShowTipsLoginFailByApiId then
            ShowTipsLoginFailByApiId(ApiID_Svr)
            return
          end
        end
      end
    end)
    eventcache = {}
    self:get_account_info(tonumber(Uin) ~= nil and tonumber(Uin) or 1)
    ShowNoTransparentLoadLoop()
    local code = self:data_update(true)
    HideNoTransparentLoadLoop()
    if code == ErrorCode.OK then
      self:save_to_file("current", {Uin = Uin, Passwd = Passwd})
      self.account:OnBuddyDirty()
      self.account:OnAccountDirty()
      BuddyManager:on_switch_account()
      self.cluster.avatar.rpc_cache_clear()
      local account = self.account
      local CltVersion = LuaInterface:getCltVersion()
      local isFirsLogin
      if account then
        local Account = account.Account
        local leveldb = account.leveldb
        local RoleInfo = Account.RoleInfo
        local RoleSkinID = leveldb.RoleSkinID or RoleInfo.SkinID or 0
        if LuaInterface.setRoleInfoWithAvatarSkin and account.avatar_seat_current then
          local seatid = account:avatar_seat_current()
          LuaInterface:setRoleInfoWithAvatarSkin(RoleInfo.Model, RoleInfo.NickName, RoleSkinID, Account.Uin, seatid and tostring(seatid) or "")
        else
          LuaInterface:setRoleInfo(RoleInfo.Model, RoleInfo.NickName, RoleSkinID, Account.Uin)
        end
        if conn.isnewuser or RoleInfo.NickName and "" == RoleInfo.NickName then
          isFirsLogin = "first_login"
        end
        if origin_account then
          self:trigger("postSetAccount", 0, "")
        end
      end
      if AccountGameModeClass and AccountGameModeClass.showTimerNum then
        AccountGameModeClass.showTimerNum = 0
      end
      self:policy_limit_login_check_log()
      return true, code, isFirsLogin, conn.errorcode
    elseif origin_account then
      print("\229\155\158\230\187\154 \229\136\176\229\142\159\230\157\165\229\184\144\229\143\183 ", code)
      self.account = origin_account
      conn:set_auth_func(origin_auth_func)
      for k, v in pairs(origin_conninfo) do
        conn[k] = v
      end
      return false, code, nil, conn.errorcode
    else
      return false, code, nil, conn.errorcode
    end
  end,
  setAccountAuth_MiniCode = function(self, string_of_uin, token)
    if not GetClientInfo():isEducationLiteGame() then
      return
    end
    if OWorldList and OWorldList:getInstance().beforeSwitchAccount then
      OWorldList:getInstance():beforeSwitchAccount()
    elseif CSMgr.beforeSwitchAccount then
      CSMgr:beforeSwitchAccount()
    end
    local Uin = type(string_of_uin) == "string" and string_of_uin:match("@") and string_of_uin or tonumber(string_of_uin)
    local conn = self.conn
    print("\230\150\173\229\188\128\232\128\129\233\147\190\230\142\165")
    conn:close()
    local chatpushconn = self.chatpushconn
    chatpushconn:close()
    conn.authed = false
    conn.connectting = false
    conn:set_auth_func(function()
      local account = self.account
      conn.authed = false
      conn.token = token
      conn:seterrorinfo(nil, nil)
      local code = conn:heartbeat()
      conn.errorcode = code
      if code == ErrorCode.OK then
      else
      end
    end)
    eventcache = {}
    self:get_account_info(type(Uin) == "number" and Uin or 1)
    local code = self:data_update()
    local codeDevInfo, _, cfg = AccountManager:dev_developer_info(Uin)
    local DeltaArchiveNum = 0
    local BoughtArchiveNum = 0
    if codeDevInfo == ErrorCode.OK and cfg then
      DeltaArchiveNum = cfg.DeltaArchiveNum or 0
    end
    if g_HttpMergeData.search_user_maps and g_HttpMergeData.search_user_maps[Uin] and g_HttpMergeData.search_user_maps[Uin].data then
      if type(g_HttpMergeData.search_user_maps[Uin].data) == "string" then
        g_HttpMergeData.search_user_maps[Uin].data = safe_string2table(g_HttpMergeData.search_user_maps[Uin].data)
      end
      local codeMapInfo = g_HttpMergeData.search_user_maps[Uin].data
      if codeMapInfo.unlock_cells then
        BoughtArchiveNum = codeMapInfo.unlock_cells
      end
    else
      local seq = gen_gid()
      local url = mapservice.getserver() .. "/miniw/map/?act=search_user_maps&op_uin=" .. Uin
      url = UrlAddAuth(url)
      ns_http.func.rpc(url, function(ret, uin)
        if not g_HttpMergeData.search_user_maps then
          g_HttpMergeData.search_user_maps = {}
        end
        if not g_HttpMergeData.search_user_maps[uin] then
          g_HttpMergeData.search_user_maps[uin] = {}
        end
        g_HttpMergeData.search_user_maps[uin].data = ret
        g_HttpMergeData.search_user_maps[uin].time = os.time()
        threadpool:notify(seq, ErrorCode.OK, ret)
      end, Uin, nil, true)
      local http_code, codeMapInfo = threadpool:wait(seq, 3, tick)
      if http_code == ErrorCode.OK and codeMapInfo and codeMapInfo.unlock_cells then
        BoughtArchiveNum = codeMapInfo.unlock_cells
      end
    end
    return code, DeltaArchiveNum + BoughtArchiveNum
  end,
  switchAccountByOpenString = function(self, accountname, openstring)
    print("switchAccountByOpenString ", accountname, openstring)
    if OWorldList and OWorldList:getInstance().beforeSwitchAccount then
      OWorldList:getInstance():beforeSwitchAccount()
    elseif CSMgr.beforeSwitchAccount then
      CSMgr:beforeSwitchAccount()
    end
    local origin_account = self.account
    if origin_account then
      origin_account:flush()
    end
    local conn = self.conn
    conn:close()
    local chatpushconn = self.chatpushconn
    chatpushconn:close()
    local origin_auth_func = conn:get_auth_func()
    local extra
    if GetFacebookLoginInfo then
      local is_facebook_login, facebook_token, facebook_id, facebook_nickname = GetFacebookLoginInfo()
      if is_facebook_login and facebook_token and facebook_id then
        extra = {
          platform = "facebook",
          id = facebook_id,
          nickname = facebook_nickname
        }
      end
    end
    conn:set_auth_func(function()
      local account = self.account
      local RoleInfo = self:load_from_file("tmp1")
      conn:seterrorinfo(nil, nil)
      local autoInfo = {
        AccountName = accountname,
        OpenString = openstring,
        ApiId = LuaInterface:getApiId(),
        CltVersion = LuaInterface:getCltVersion(),
        RoleInfo = account.Account.RoleInfo,
        DeviceID = type(GetClientInfo().getDeviceID) == "function" and GetClientInfo():getDeviceID() or "cantget",
        Longitude = LuaInterface:getLongtitude(),
        Latitude = LuaInterface:getLantitude(),
        CltType = LuaInterface:getCltTye(),
        Country = type(gFunc_getCountry) == "function" and gFunc_getCountry() or nil,
        extra = extra,
        lang = get_game_lang()
      }
      if g_generateCommonParamForServer then
        local scene_info = {
          scene_id = "10000",
          card_id = "tech_login_page",
          comp_id = "",
          event_code = "login_active",
          cid_type = "",
          cid = ""
        }
        local common_param = g_generateCommonParamForServer(scene_info, "", "user")
        for key, value in pairs(common_param) do
          autoInfo[key] = value
        end
      end
      local code, authinfo, baseData = self.cluster.login.auth(autoInfo)
      print("xxxxx \228\189\191\231\148\168openid\229\136\135\230\141\162\229\184\144\229\143\183", code, authinfo)
      conn:seterrorinfo(code, authinfo)
      if code == ErrorCode.OK then
        conn.authed = true
        conn.token = authinfo.token
        conn.sign = authinfo.sign
        conn.other = authinfo.other
        if baseData and baseData.country and gFunc_setCountry then
          gFunc_setCountry(baseData.country)
        end
        self.account.islogin = true
        account:setuin(authinfo.Uin)
        conn.isnewuser = authinfo.isnewuser
        if extra then
          extra.authinfo = authinfo
        end
        self:save_to_file("current", {
          Uin = authinfo.Uin,
          AccountName = accountname,
          extra = extra,
          loginType = "facebook",
          authinfo = extra and extra.authinfo,
          NickName = extra and extra.nickname
        })
        self:oplog_login_check_connect(authinfo.Uin, "switchAccountByOpenString")
      else
        conn.authed = false
        conn.token = nil
        conn.sign = nil
        conn.other = nil
        local error_report = " switchAccountByOpenString code:" .. code
        self:oplog_login_error("", "switchAccountByOpenString", error_report, {accountname = accountname, openstring = openstring})
      end
    end)
    eventcache = {}
    self:get_account_info(1)
    ShowNoTransparentLoadLoop()
    local code = self:data_update()
    HideNoTransparentLoadLoop()
    if code == ErrorCode.OK then
      self.account:OnBuddyDirty()
      self.account:OnAccountDirty()
      BuddyManager:on_switch_account()
      local account = self.account
      local CltVersion = LuaInterface:getCltVersion()
      local isFirsLogin
      if account then
        local Account = account.Account
        local leveldb = account.leveldb
        local RoleInfo = Account.RoleInfo
        local RoleSkinID = leveldb.RoleSkinID or RoleInfo.SkinID or 0
        if LuaInterface.setRoleInfoWithAvatarSkin and account.avatar_seat_current then
          local seatid = account:avatar_seat_current()
          LuaInterface:setRoleInfoWithAvatarSkin(RoleInfo.Model, RoleInfo.NickName, RoleSkinID, Account.Uin, seatid and tostring(seatid) or "")
        else
          LuaInterface:setRoleInfo(RoleInfo.Model, RoleInfo.NickName, RoleSkinID, Account.Uin)
        end
        print("facebook login success, RoleInfo.NickName = ", RoleInfo.NickName)
        if origin_account then
          self:trigger("postSetAccount", 0, "")
        elseif conn.isnewuser or RoleInfo.NickName and "" == RoleInfo.NickName then
          isFirsLogin = "first_login"
        else
          self:trigger("postSetAccount", 0, "")
        end
      end
      return true, code, isFirsLogin
    else
      print("\229\155\158\230\187\154 \229\136\176\229\142\159\230\157\165\229\184\144\229\143\183 code = ", code)
      self.account = origin_account
      conn:set_auth_func(origin_auth_func)
      return false, code
    end
  end,
  switchAccountByAuthInfo = function(self, authinfo)
    print("switchAccountByAuthInfo ")
    if OWorldList and OWorldList:getInstance().beforeSwitchAccount then
      OWorldList:getInstance():beforeSwitchAccount()
    elseif CSMgr.beforeSwitchAccount then
      CSMgr:beforeSwitchAccount()
    end
    local origin_account = self.account
    if origin_account then
      origin_account:flush()
    end
    local conn = self.conn
    conn:close()
    local chatpushconn = self.chatpushconn
    chatpushconn:close()
    local origin_auth_func = conn:get_auth_func()
    conn:set_auth_func(function()
      local account = self.account
      conn.authed = false
      conn.token = authinfo.token
      conn:seterrorinfo(nil, nil)
      local common_param
      if g_generateCommonParamForServer then
        local scene_info = {
          scene_id = "10000",
          card_id = "tech_login_page",
          comp_id = "",
          event_code = "login_active",
          cid_type = "",
          cid = ""
        }
        common_param = g_generateCommonParamForServer(scene_info, "", "user")
      end
      conn.login_common_param = common_param
      local code = conn:heartbeat(true)
      conn.errorcode = code
      if code == ErrorCode.OK then
        conn.authed = true
        conn.token = authinfo.token
        conn.sign = authinfo.sign
        conn.other = authinfo.other
        self.account.islogin = true
        account:setuin(authinfo.Uin)
        conn.isnewuser = authinfo.isnewuser
        self:oplog_login_check_connect(authinfo.Uin, "switchAccountByAuthInfo")
      else
        local error_report = " switchAccountByAuthInfo code:" .. code
        self:oplog_login_error("", "switchAccountByAuthInfo", error_report, {authinfo = authinfo})
        conn.authed = false
        conn.token = nil
        conn.sign = nil
        conn.other = nil
      end
    end)
    eventcache = {}
    self:get_account_info(1)
    ShowNoTransparentLoadLoop()
    print("switchAccountByAuthInfo   state = ", conn.state, ",conn.other = ", type(conn.other))
    local code = self:data_update()
    HideNoTransparentLoadLoop()
    if code == ErrorCode.OK and conn.authed == true then
      self.account:OnBuddyDirty()
      self.account:OnAccountDirty()
      BuddyManager:on_switch_account()
      local account = self.account
      local CltVersion = LuaInterface:getCltVersion()
      local isFirsLogin
      if account then
        local Account = account.Account
        local leveldb = account.leveldb
        local RoleInfo = Account.RoleInfo
        local RoleSkinID = leveldb.RoleSkinID or RoleInfo.SkinID or 0
        if LuaInterface.setRoleInfoWithAvatarSkin and account.avatar_seat_current then
          local seatid = account:avatar_seat_current()
          LuaInterface:setRoleInfoWithAvatarSkin(RoleInfo.Model, RoleInfo.NickName, RoleSkinID, Account.Uin, seatid and tostring(seatid) or "")
        else
          LuaInterface:setRoleInfo(RoleInfo.Model, RoleInfo.NickName, RoleSkinID, Account.Uin)
        end
        if conn.isnewuser or RoleInfo.NickName and "" == RoleInfo.NickName then
          isFirsLogin = "first_login"
        end
        if origin_account then
          self:trigger("postSetAccount", 0, "")
        end
      end
      return true, code, isFirsLogin
    else
      print("\229\155\158\230\187\154 \229\136\176\229\142\159\230\157\165\229\184\144\229\143\183 code = ", code)
      self.account = origin_account
      conn:set_auth_func(origin_auth_func)
      if origin_account then
        conn.authed = false
        ShowNoTransparentLoadLoop()
        self:data_update(true)
        HideNoTransparentLoadLoop()
      end
      return false, ErrorCode.ACCOUNT_AUTHINFO_NOT_OK
    end
  end,
  switchAccountByPhoneAndAuthInfo = function(self, phonenum, authinfo)
    if not phonenum or not authinfo then
      return false, ErrorCode.FAILED
    end
    local ret, code, isFirsLogin = self:switchAccountByAuthInfo(authinfo)
    if ret then
      self:save_to_file("current", {
        Uin = authinfo.Uin,
        phone = phonenum,
        authinfo = authinfo
      })
      return true, code, isFirsLogin
    end
    return false, code, isFirsLogin
  end,
  switchAccountByAuthInfo_reg = function(self, authinfo, reg)
    print("switchAccountByAuthInfo_reg ")
    if OWorldList and OWorldList:getInstance().beforeSwitchAccount then
      OWorldList:getInstance():beforeSwitchAccount()
    elseif CSMgr.beforeSwitchAccount then
      CSMgr:beforeSwitchAccount()
    end
    local origin_account = self.account
    if origin_account then
      origin_account:flush()
    end
    local conn = self.conn
    conn:close()
    local chatpushconn = self.chatpushconn
    chatpushconn:close()
    local origin_auth_func = conn:get_auth_func()
    conn:set_auth_func(function()
      local account = self.account
      conn.authed = false
      conn.token = authinfo.token
      conn:seterrorinfo(nil, nil)
      local code = conn:heartbeat()
      conn.errorcode = code
      if code == ErrorCode.OK then
        self.pwd_wrong = false
        conn.authed = true
        conn.token = authinfo.token
        conn.sign = authinfo.sign
        conn.other = authinfo.other
        self.account.islogin = true
        account:setuin(authinfo.Uin)
        conn.isnewuser = authinfo.isnewuser
        self:oplog_login_check_connect(authinfo.Uin, "switchAccountByAuthInfo_reg")
      else
        local error_report = " switchAccountByAuthInfo_reg no authinfo"
        self:oplog_login_error("", "switchAccountByAuthInfo_reg", error_report, {authinfo = authinfo})
        conn.authed = false
        conn.token = nil
        conn.sign = nil
        conn.other = nil
      end
    end)
    eventcache = {}
    self:get_account_info(1)
    ShowNoTransparentLoadLoop()
    print("switchAccountByAuthInfo   state = ", conn.state, ",conn.other = ", type(conn.other))
    local code = self:data_update(true)
    HideNoTransparentLoadLoop()
    if code == ErrorCode.OK and conn.authed == true then
      if not reg then
        self.account:OnBuddyDirty()
        self.account:OnAccountDirty()
        BuddyManager:on_switch_account()
        local account = self.account
        if account then
          local Account = account.Account
          local leveldb = account.leveldb
          local RoleInfo = Account.RoleInfo
          local RoleSkinID = leveldb.RoleSkinID or RoleInfo.SkinID or 0
          if LuaInterface.setRoleInfoWithAvatarSkin and account.avatar_seat_current then
            local seatid = account:avatar_seat_current()
            LuaInterface:setRoleInfoWithAvatarSkin(RoleInfo.Model, RoleInfo.NickName, RoleSkinID, Account.Uin, seatid and tostring(seatid) or "")
          else
            LuaInterface:setRoleInfo(RoleInfo.Model, RoleInfo.NickName, RoleSkinID, Account.Uin)
          end
          self:trigger("postSetAccount", 0, "")
        end
      end
      return code
    else
      print("\229\155\158\230\187\154 \229\136\176\229\142\159\230\157\165\229\184\144\229\143\183 code = ", code)
      self.account = origin_account
      conn:set_auth_func(origin_auth_func)
      if origin_account then
        conn.authed = false
        ShowNoTransparentLoadLoop()
        self:data_update(true)
        HideNoTransparentLoadLoop()
      end
      return ErrorCode.ACCOUNT_AUTHINFO_NOT_OK
    end
  end,
  requestMobileVerificationCode = function(self, phonenum, checktype)
    if nil == checktype then
      checktype = 1
    end
    print("AccountManager requestMobileVerificationCode", checktype)
    return self:remote_call("baseinfo", "smscode", phonenum, checktype)
  end,
  requestMobileVerifyCode = function(self, phonenum, verify_code, checktype)
    if nil == checktype then
      checktype = 1
    end
    local code = self:remote_call("baseinfo", "verify_phone_code", phonenum, verify_code, checktype, GetClientInfo():getDeviceID())
    print("AccountManager requestMobileVerifyCode", checktype, " code:", code)
    if code == ErrorCode.OK and 2 == checktype then
      local account = self.account
      local Account = account.Account
      print("AccountManager requestMobileVerifyCode Account", Account)
      print("AccountManager requestMobileVerifyCode Account.Email", Account.Email)
      if Account and nil == Account.Email then
        self:setloginsafeverify(false)
      end
      if Account and type(Account.Email) == "string" and Account.Email == "" then
        self:setloginsafeverify(false)
      end
    end
    if code == ErrorCode.OK and 4 == checktype then
      self:setloginsafeverify(not self:getloginsafeverify())
    end
    if code == ErrorCode.OK then
      self:setDeviceID(GetClientInfo():getDeviceID())
    end
    return code
  end,
  requestBindingMobile = function(self, phonenum, verify_code)
    local code = self:remote_call("baseinfo", "bindphone", phonenum, verify_code)
    if code == ErrorCode.OK then
      self:setDeviceID(GetClientInfo():getDeviceID())
    end
    return code
  end,
  requestUnBindingMobile = function(self, phonenum, verify_code)
    local code = self:remote_call("baseinfo", "unbindphone", phonenum, verify_code)
    if code == ErrorCode.OK then
      self:setDeviceID(GetClientInfo():getDeviceID())
    end
    return code
  end,
  requestVerifyPhone = function(self, phonenum, verify_code, type)
    local code = self:remote_call("baseinfo", "verify_phone_code", phonenum, verify_code, type)
    print("AccountManager requestVerifyPhone", type, " code ", code)
    if code == ErrorCode.OK and 2 == type then
      local account = self.account
      local Account = account.Account
      if Account and nil == Account.Email then
        self:setloginsafeverify(false)
      end
      if Account and type(Account.Email) == "string" and Account.Email == "" then
        self:setloginsafeverify(false)
      end
    end
    if code == ErrorCode.OK and 4 == type then
      self:setloginsafeverify(not self:getloginsafeverify())
    end
    if code == ErrorCode.OK then
      self:setDeviceID(GetClientInfo():getDeviceID())
    end
    return code
  end,
  requestEmailVerificationCode = function(self, email, checktype)
    local lang = get_game_lang and get_game_lang() or nil
    if nil == checktype then
      checktype = 1
    end
    print("lang = ", lang)
    return self:remote_call("baseinfo", "emailcode", email, lang, checktype)
  end,
  requestVerifyEmail = function(self, email, verify_code, checktype, isSetStatus)
    if nil == checktype then
      checktype = 1
    end
    local scene_info
    if checktype == 2 then
      scene_info = {
        scene_id = "27",
        card_id = "MAIL_BIND_POPUP_TOP",
        comp_id = "",
        event_code = "click",
        cid_type = "",
        cid = ""
      }
    end
    local extraParams = {
      scene_info = scene_info,
      exp_ids = "",
      resson = "user",
      lang = get_game_lang and get_game_lang() or nil
    }
    local code = self:remote_call("baseinfo", "verify_email_code", email, verify_code, checktype, extraParams)
    print("AccountManager requestVerifyEmail ", checktype, " code ", code, gDebugTraceback())
    if code == ErrorCode.OK and 2 == checktype then
      local account = self.account
      local Account = account.Account
      local Phone = Account and Account.Phone and Account.Phone
      if Account and nil == Account.Phone then
        self:setloginsafeverify(false)
      end
      if Account and type(Account.Phone) == "string" and Account.Phone == "" then
        self:setloginsafeverify(false)
      end
    end
    if code == ErrorCode.OK and 4 == checktype and isSetStatus then
      self:setloginsafeverify(not self:getloginsafeverify())
    end
    if code == ErrorCode.OK then
      self:setDeviceID(GetClientInfo():getDeviceID())
    end
    return code
  end,
  requestBindingEmail = function(self, email, verify_code)
    local code = self:remote_call("baseinfo", "bindemail", email, verify_code)
    if code == ErrorCode.OK then
      self:setDeviceID(GetClientInfo():getDeviceID())
    end
    return code
  end,
  requestUnBindingEmail = function(self, email, verify_code)
    local scene_info = {
      scene_id = "27",
      card_id = "MAIL_BIND_POPUP_TOP",
      comp_id = "",
      event_code = "click",
      cid_type = "",
      cid = ""
    }
    local common_param = g_generateCommonParamForServer(scene_info, "", "user")
    local code = self:remote_call("baseinfo", "unbindemail", email, verify_code, common_param)
    if code == ErrorCode.OK then
      self:setDeviceID(GetClientInfo():getDeviceID())
    end
    return code
  end,
  change_phone_send_verify_code_unbind_old = function(self)
    local code1, code2 = self:remote_call("baseinfo", "change_phone_send_verify_code_unbind_old")
    return code2
  end,
  change_phone_send_verify_code_bind_new = function(self, phonenum_new)
    local code1, code2 = self:remote_call("baseinfo", "change_phone_send_verify_code_bind_new", phonenum_new)
    return code2
  end,
  change_phone_verify_code = function(self, phonenum, verify_code)
    return self:remote_call("baseinfo", "change_phone_verify_code", phonenum, verify_code)
  end,
  bind_phone_new = function(self, phonenum, verifycode)
    return self:remote_call("baseinfo", "bind_phone_new", phonenum, verifycode)
  end,
  change_bind_phone = function(self, verify_code_old, phonenum_new, verify_code_new)
    return self:remote_call("baseinfo", "change_bind_phone", verify_code_old, phonenum_new, verify_code_new)
  end,
  email_bind_status_check = function(self, email)
    local code1, result1 = self:email_bind_uin_check(email)
    if ErrorCode.PRECHECK_EMAIL_HAS_ALREADY_BEAN_BOUND == result1 then
      local code2, result2 = self:email_bind_unique_check(email)
      if result2 == ErrorCode.FAILED then
        return ErrorCode.PRECHECK_EMAIL_NOT_BOUND
      end
      return result2
    else
      return result1
    end
  end,
  email_bind_uin_check = function(self, email)
    return self:remote_call("baseinfo", "email_bind_uin_check", email)
  end,
  email_bind_unique_check = function(self, email)
    return self:remote_call("baseinfo", "email_bind_unique_check", email)
  end,
  change_email_send_verify_code_unbind_old = function(self)
    local lang = get_game_lang and get_game_lang() or 0
    local code1, code2 = self:remote_call("baseinfo", "change_email_send_verify_code_unbind_old", lang)
    return code2
  end,
  change_email_send_verify_code_bind_new = function(self, email_new)
    local lang = get_game_lang and get_game_lang() or 0
    local code1, code2 = self:remote_call("baseinfo", "change_email_send_verify_code_bind_new", email_new, lang)
    return code2
  end,
  change_email_verify_code = function(self, email, verify_code)
    return self:remote_call("baseinfo", "change_email_verify_code", email, verify_code)
  end,
  bind_email_new = function(self, email, verifycode, extraParams)
    local code = self:remote_call("baseinfo", "bind_email_new", email, verifycode, extraParams)
    return code
  end,
  change_bind_email = function(self, verify_code_old, email_new, verify_code_new, extraParams)
    extraParams = extraParams or {}
    extraParams.lang = get_game_lang and get_game_lang() or 0
    return self:remote_call("baseinfo", "change_bind_email", verify_code_old, email_new, verify_code_new, extraParams)
  end,
  requestMobileCodeResetPassword = function(self, phonenum, uin)
    local code, binduin = self:http_rpc("passwd", "smsreset", {
      phonenum = phonenum,
      lang = get_game_lang and get_game_lang() or 0
    })
    return code, binduin
  end,
  checkResetPasswordCode = function(self, phonenum, verify_code, uin)
    local code = self:http_rpc("passwd", "smsverify", {
      phonenum = phonenum,
      code = verify_code,
      lang = get_game_lang and get_game_lang() or nil
    })
    if code == ErrorCode.OK then
      self:setDeviceID(GetClientInfo():getDeviceID())
    end
    if code == ErrorCode.OK then
      return true
    else
      return false
    end
  end,
  send_email_verify_code = function(self, email)
    local code, binduin = self:http_rpc("passwd", "emailreset", {
      email = email,
      lang = get_game_lang and get_game_lang() or nil
    })
    if code == ErrorCode.OK then
      self:setDeviceID(GetClientInfo():getDeviceID())
    end
    return code, binduin
  end,
  check_email_verify_code = function(self, email, verify_code)
    local code = self:http_rpc("passwd", "emailverify", {
      email = email,
      code = verify_code,
      lang = get_game_lang and get_game_lang() or nil
    })
    if code == ErrorCode.OK then
      self:setDeviceID(GetClientInfo():getDeviceID())
    end
    if code == ErrorCode.OK then
      return true
    else
      return false
    end
  end,
  reset_passwd_by_email = function(self, Uin, passwd, code, question)
    local nickname = AccountManager:getNickName()
    if type(question) == "table" then
      for i, v in ipairs(question) do
        if (v[1] == 1 or v[1] == 2) and v[2] and v[3] then
          v[2] = tostring(v[2])
          v[3] = tostring(v[3])
          v[3] = g_recharge_md5_related.md5sum(v[3], #v[3])
        end
      end
    end
    local autoInfo = {
      Uin = Uin,
      passwd = passwd,
      code = code,
      CltVersion = LuaInterface:getCltVersion(),
      lang = get_game_lang and get_game_lang() or 0,
      question = question
    }
    if g_generateCommonParamForServer then
      local scene_info = {
        scene_id = "27",
        card_id = "PASSWORD_SETTING_POPUP_TOP",
        comp_id = "",
        event_code = "click",
        cid_type = "",
        cid = ""
      }
      local common_param = g_generateCommonParamForServer(scene_info, "", "user")
      for key, value in pairs(common_param) do
        autoInfo[key] = value
      end
    end
    local code, name = self:http_rpc("passwd", "passwd_by_email", autoInfo)
    if code == ErrorCode.OK then
      if self.account and self.account.Uin == Uin then
        do
          local conn = self.conn
          conn:close()
          local chatpushconn = self.chatpushconn
          chatpushconn:close()
        end
        local result, code
        if LoginService:UseLoginV2() then
          local reqParam = {}
          reqParam.attach = g_uNameLoginCommonParam()
          reqParam.mode = "uin"
          reqParam.data = {uin = Uin, passwd = passwd}
          result, code = LoginService:loginV2(reqParam, nil, true)
        else
          local filename = AccountManager:getCurrentFileName()
          self:save_to_file(filename, {Uin = Uin, Passwd = passwd})
          code = self:login(Uin, passwd)
        end
        if code == ErrorCode.OK then
          self:setDeviceID(GetClientInfo():getDeviceID())
        end
        return code, nickname
      else
        getglobal("ActivateAccountFrame"):Hide()
        if code == ErrorCode.OK then
          self:setDeviceID(GetClientInfo():getDeviceID())
        end
        return code, name
      end
    end
    return code
  end,
  requestCheckNickname = function(self, newname)
    return true
  end,
  requestModifyRole = function(self, name, model, skinmodel, createNewOw, birthday, forfree, useChangeCard, dressUpData)
    local account = self.account
    local Account = account.Account
    local leveldb = account.leveldb
    local RoleInfo = Account.RoleInfo
    local RoleSkinID = leveldb.RoleSkinID or RoleInfo.SkinID or 0
    if createNewOw == false and skinmodel == RoleSkinID and model == RoleInfo.Model then
      print("\230\148\185\229\144\141")
      local code = self:remote_call("baseinfo", "rename", name, forfree, useChangeCard)
      if code ~= ErrorCode.OK and code == ErrorCode.IDCARD_AUTH_NOT_YET and ShowIdentityNameAuthFrame then
        local adsType = RealNameFunc and RealNameFunc.isShowIdentityNameAuth and RealNameFunc:isShowIdentityNameAuth(8)
        if adsType then
          ShowIdentityNameAuthFrame(nil, nil, nil, nil, nil, adsType, true)
        else
          ShowIdentityNameAuthFrame()
        end
      end
      return code == ErrorCode.OK
    else
      print("\229\136\155\229\187\186\232\167\146\232\137\178 birthday = ", birthday)
      account.birthday = birthday
      account.Account.RoleInfo = {
        NickName = name,
        Model = model,
        SkinID = skinmodel
      }
      account:OnAccountDirty()
      if account.Uin <= 1 or account.Uin == 666 then
        self:save_to_file("tmp1", account.Account.RoleInfo)
      end
      local errorStep = 0
      if dressUpData then
        local freecode = ErrorCode.OK
        if type(dressUpData) == "table" then
          freecode = self:remote_call("shopsvr", "avatar_skin_role_free", dressUpData, GetS(9255))
          errorStep = 1
        elseif type(dressUpData) == "number" then
          freecode = self:remote_call("shopsvr", "skin_role_free", dressUpData, 1)
          errorStep = 2
        end
        if freecode ~= ErrorCode.OK then
          return false, freecode, errorStep
        end
      end
      local update_code = 0
      if not gIsSingleGame then
        ShowNoTransparentLoadLoop()
        update_code = self:data_update(true)
        HideNoTransparentLoadLoop()
        errorStep = 3
        if update_code ~= ErrorCode.OK then
          return false, update_code, errorStep
        end
      end
      HideNoTransparentLoadLoop()
      self:oplog_login_check(1, 1)
      if IsInIosSpecialReview and IsInIosSpecialReview() then
      else
        local bFlag = false
        if GetClientInfo() and GetClientInfo().clientVersion and GetClientInfo().clientVersionFromStr then
          local version_base_ = GetClientInfo():clientVersionFromStr("1.0.5")
          local version_now_ = GetClientInfo():GetClientVersion()
          if version_base_ <= version_now_ then
            bFlag = true
          end
        end
      end
      return true, update_code, errorStep
    end
  end,
  notifyServerAddNickModify = function(self, minicoin)
    return 0
  end,
  notifyServerConsumeMiniCoin = function(self, star_num)
    local code = self:remote_call("shopsvr", "exchange_star", star_num)
    if code ~= ErrorCode.OK then
    end
    return code
  end,
  convertStarRemoteCallback = function(self, ret)
    MiniLog("lsj call convertStarCallback", ret)
    MiniLog(FormatPrint(content, "ret"))
    local uin = AccountManager:getUin()
    if ret and ret.ret == 0 and ret.data and ret.data.token then
      MiniLog("lsj call convertStarCallback2", ret.data.token)
      SandboxLuaMsg.sendToHost(_G.SANDBOX_LUAMSG_NAME.GLOBAL.COIN_CONVERT_STAR_TOHOST, {
        order_id = ret.data.token
      })
      return true
    end
    self:onConvertStartRet(false)
    MiniLog("[ERROR]convertStarCallback failed! ", ret)
    return false
  end,
  onConvertStartRet = function(self, success)
    MiniLog("lsj call onConvertStartRet", success)
    MiniLog("call onConvertStartRet", success)
    self.convertStaring = false
    if self.convertStar_UserCallback then
      local fun = self.convertStar_UserCallback
      self.convertStar_UserCallback = nil
      pcall(fun, success)
    end
  end,
  convertStaring = false,
  convertStar_UserCallback = nil,
  coinConvertStar = function(self, coin_num, callback)
    if convertStaring then
      return false
    end
    self.convertStaring = true
    self.convertStar_UserCallback = callback
    if AccountManager:getMultiPlayer() == 0 or IsRoomOwner() then
      local success = self:notifyServerConsumeMiniCoin(coin_num)
      if success == 0 then
        ClientCurGame:getMainPlayer():starConvert(coin_num * MiniCoin_Star_Ratio)
      end
      self:onConvertStartRet(success == 0)
      return success == 0
    else
      local url = g_http_root .. "miniw/mall?"
      local reqParams = {
        act = "coin_convert_star",
        item_id = 14001,
        item_num = coin_num,
        get_type = 2
      }
      local paramStr, md5 = http_getParamMD5(reqParams)
      url = table.concat({
        url,
        paramStr,
        "&md5=",
        md5
      })
      MiniLog("lsj coinConvertStar call remote", url)
      MiniLog("coinConvertStar call remote", url)
      ns_http.func.rpc(url, function(...)
        self:convertStarRemoteCallback(...)
      end, nil, nil, true, true)
      return true
    end
    self:onConvertStartRet(false)
    return false
  end,
  notifyServerActivationCodeReward = function(self, apiid, cdkey)
    local code, cdkeytype, list = self:remote_call("shopsvr", "cdkey", cdkey)
    if code == ErrorCode.OK then
      local ret = {}
      local result = self:ctxpop("cdkey.result")
      if result then
        local e = LuaInterface:postUseStashPrepare()
        for i, v in ipairs(result) do
          LuaInterface:postUseStashSetItem(e, v[1], v[2])
        end
        LuaInterface:postUseStashExec(e)
        ret.itemlist = result
      end
      do
        local skinlist = self:ctxpop("cdkey.skinlist")
        if skinlist then
          ret.skinlist = skinlist
        end
      end
      return code, ret
    else
      return code
    end
  end,
  notifyServerSignReward = function(self)
    local code = self:remote_call("shopsvr", "login_reward")
    if code == ErrorCode.OK then
      self:trigger("postSignInChange")
      return 0
    else
      return -1
    end
  end,
  requestShareGiftInfo = function(self)
    local code, info = self:remote_call("shopsvr", "share_info")
    if code == ErrorCode.OK then
      if LuaInterface:getApiId() == 2 then
        info.url = info.url .. "2/"
      end
      self.eventcache.postShareGiftInfo = info
      self:trigger("postShareGiftInfo", 0, info.DayShareTimes, info.DayGetTimes, info.WeekGetTimes, info.MiniBean, info.Multiple, info.DayGetMax)
      return true
    else
      getglobal("LoadLoopFrame"):Hide()
      return false
    end
  end,
  requestShareGift = function(self)
    local code = self:remote_call("shopsvr", "share_gift")
    if code ~= ErrorCode.OK then
    end
    return code
  end,
  notifyServerOpItemReclaim = function(self, itemid, itemnum)
    return self:remote_call("shopsvr", "item_reclaim", itemid, itemnum)
  end,
  notifyServerOpUnlockAward = function(self, groupid)
    self:msgbox(GetS(158))
    return ErrorCode.PRECHECK_SMS_VERSION_TOO_LOW
  end,
  notifyServerUnlockRole = function(self, model, lv)
    print("\230\191\128\230\180\187\229\164\169\232\181\139", model, lv)
    return self:remote_call("shopsvr", "role_upgrade", model, lv)
  end,
  notifyServerUnlockHorse = function(self, riderid, lv)
    return self:remote_call("shopsvr", "rider_upgrade", riderid, lv)
  end,
  notifyServerConvertHorse = function(self, itemids)
    return self:remote_call("shopsvr", "rider_convert", itemids)
  end,
  notifyServerBuySkin = function(self, skinid, buytype)
    return self:remote_call("shopsvr", "skin_buy", skinid, buytype + 1)
  end,
  notifyServerBuyItem = function(self, productid)
    local cfg = DefMgr:getStorePropByID(productid)
    return self:remote_call("shopsvr", "item_buy", cfg and cfg.ID or 0, cfg and cfg.Num or 0)
  end,
  notifyServerBuyItemID = function(self, itemid, itemnum)
    return self:remote_call("shopsvr", "item_buy", itemid or 0, itemnum or 0)
  end,
  useRoleModel = function(self, roleid)
    return self:remote_call("shopsvr", "role_use", roleid)
  end,
  useRoleSkinModel = function(self, skinid)
    if 0 < skinid then
      return self:remote_call("shopsvr", "skin_use", skinid, self.now) == ErrorCode.OK
    elseif skinid == 0 then
      return self:remote_call("shopsvr", "skin_takeoff") == ErrorCode.OK
    else
      return false
    end
  end,
  send_skin_present = function(self, target_Uin, itemidlist, greeting, send_type)
    if type(target_Uin) ~= "number" then
      return ErrorCode.PRECHECK_TYPE_ERROR
    end
    if type(itemidlist) ~= "table" then
      return ErrorCode.PRECHECK_TYPE_ERROR
    end
    if type(greeting) ~= "string" then
      return ErrorCode.PRECHECK_TYPE_ERROR
    end
    if send_type == nil then
      send_type = 0
    end
    if type(send_type) ~= "number" then
      return ErrorCode.PRECHECK_TYPE_ERROR
    end
    return self:remote_call("shopsvr", "send_skin_present", target_Uin, itemidlist, greeting, send_type)
  end,
  send_avatar_present = function(self, target_Uin, itemidlist, greeting)
    if type(target_Uin) ~= "number" then
      return ErrorCode.PRECHECK_TYPE_ERROR
    end
    if type(itemidlist) ~= "table" then
      return ErrorCode.PRECHECK_TYPE_ERROR
    end
    if type(greeting) ~= "string" then
      return ErrorCode.PRECHECK_TYPE_ERROR
    end
    return self:remote_call("shopsvr", "send_avatar_present", target_Uin, itemidlist, greeting)
  end,
  send_item_present = function(self, target_Uin, itemidlist, greeting)
    if type(target_Uin) ~= "number" then
      return ErrorCode.PRECHECK_TYPE_ERROR
    end
    if type(itemidlist) ~= "table" then
      return ErrorCode.PRECHECK_TYPE_ERROR
    end
    if type(greeting) ~= "string" then
      return ErrorCode.PRECHECK_TYPE_ERROR
    end
    return self:remote_call("shopsvr", "send_item_present", target_Uin, itemidlist, greeting)
  end,
  other_query_skin_all = function(self, target_Uin)
    if type(target_Uin) ~= "number" then
      return ErrorCode.PRECHECK_TYPE_ERROR
    end
    return self:remote_call("shopsvr", "other_query_skin_all", target_Uin)
  end,
  other_query_avatar_all = function(self, target_Uin)
    if type(target_Uin) ~= "number" then
      return ErrorCode.PRECHECK_TYPE_ERROR
    end
    return self:remote_call("shopsvr", "other_query_avatar_all", target_Uin)
  end,
  other_query_rider_all = function(self, target_Uin)
    if type(target_Uin) ~= "number" then
      return ErrorCode.PRECHECK_TYPE_ERROR
    end
    return self:remote_call("shopsvr", "other_query_rider_all", target_Uin)
  end,
  notifyServerUseAccountItem = function(self, itemid, itemnum)
    local code = self:remote_call("shopsvr", "item_use", itemid, itemnum or 1)
    if code == ErrorCode.OK then
      local list = self.account:ctxpop("item_use.list")
      print("item_use list = ", list)
      local info = {}
      if list then
        for i, v in ipairs(list) do
          table.insert(info, {
            id = v[1],
            num = v[2]
          })
        end
      end
      local ItemUseSkinDef = self.account.ItemUseSkinDef
      local cfg = ItemUseSkinDef[itemid]
      return code, info, cfg
    else
      return code
    end
  end,
  notifyServerUnlockItem = function(self, chipid, unlockid)
    self:msgbox(GetS(158))
    return ErrorCode.PRECHECK_SMS_VERSION_TOO_LOW
  end,
  notifyServerConsumeItem = function(self, itemid, num)
    return self:remote_call("shopsvr", "item_consume", itemid, num)
  end,
  notifyServerConsumeItem_manor = function(self, itemid, num)
    return self:remote_call("shopsvr", "item_consume_manor", itemid, num)
  end,
  notifyServerConvertMiniBean = function(self, minicoin)
    local code = self:remote_call("shopsvr", "exchange", minicoin)
    if code ~= ErrorCode.OK then
      ShowGameTips(GetS(t_ErrorCodeToString[code]), 3)
      return 1
    else
      return 0
    end
  end,
  notifyServerConvertMiniItem = function(self, minicoin, itemid)
    local code, ismail = self:remote_call("shopsvr", "exchange_item", minicoin, itemid)
    if code ~= ErrorCode.OK then
      ShowGameTips(GetS(t_ErrorCodeToString[code]), 3)
      return 1
    else
      return 0, ismail
    end
  end,
  notifyServerReceiveAward = function(self, taskid, randomidx)
    local code, itemmap, avatar_skin_to_minibean = self:remote_call("shopsvr", "task_reward", taskid, randomidx or -1)
    if code == ErrorCode.OK then
      return 0, avatar_skin_to_minibean, itemmap
    else
      return -1
    end
  end,
  recharge_retry = function(self)
    print("========== recharge_retry ========")
    local account = self.account
    local Uin = account and account.Uin
    if not Uin then
      return ErrorCode.FAILED, "\230\156\170\231\153\187\229\189\149\230\136\144\229\138\159\229\144\167"
    end
    local minicoin = account.MiniCoin
    print("========== recharge_retry ======== ", minicoin)
    local filename = "recharge_" .. Uin
    local orderhistroy = self:load_from_file(filename)
    print("======== recharge_retry \233\135\141\232\175\149\232\174\162\229\141\149 ========== ", orderhistroy)
    if orderhistroy and 0 < #orderhistroy then
      local l = {}
      for i, one in ipairs(orderhistroy) do
        if i <= 3 then
          local code = self:remote_call("shopsvr", "order_notify", unpack(one.args))
          if code == ErrorCode.OK or code == ErrorCode.PRECHECK_ORDER_CANCEL then
            self:data_update()
            print("\229\133\133\229\128\188\233\135\141\232\175\149\232\191\148\229\155\158 ", ErrorCode[code])
          elseif code == ErrorCode.PAY_VERIFY_FAILED then
            print("\230\160\161\233\170\140\229\164\177\232\180\165,\230\151\160\230\149\136\231\154\132\232\174\162\229\141\149")
          else
            one.count = (one.count or 0) + 1
            if one.count <= 10 then
              table.insert(l, one)
            end
          end
        else
          table.insert(l, one)
        end
      end
      self:save_to_file(filename, l)
    end
    return ErrorCode.OK, account.MiniCoin - minicoin
  end,
  loadOrderInfo = function(self, orderID, minicoins, productid, tradeid, apiid)
    local ts = self.now
    local tk = gFunc_getmd5(string.format("%s%d_%s", orderID, ts, "01c13e71f95db3bf60483a98a23d5327"))
    local url = string.format("https://notice.mini1.cn/query_order.php?orderID=%s&time=%d&token=%s", orderID, ts, tk)
    ns_http.func.rpc_string_raw(url, function(retstr, data)
      local self = data.self
      local ret = JSON:decode(retstr)
      self.account.order_info = ret
      self:notifyServerCharge(data.minicoins, data.productid, data.tradeid, data.apiid)
    end, {
      self = self,
      minicoins = minicoins,
      productid = productid,
      tradeid = tradeid,
      apiid = apiid
    })
  end,
  removeRechargeRecord = function(self, OrderID)
    local Uin = self.account.Uin
    local filename = "recharge_" .. Uin
    local orderhistroy = self:load_from_file(filename) or {}
    for i, v in ipairs(orderhistroy) do
      if v.args and v.args[1] == OrderID then
        table.remove(orderhistroy, i)
        return
      end
    end
    self:save_to_file(filename, orderhistroy)
  end,
  insertRechargeRecord = function(self, OrderID)
  end,
  notifyServerCharge = function(self, minicoins, productid, tradeid, apiid)
    local account = self.account
    local order_info = account.order_info
    local client_version = LuaInterface:getCltVersion()
    if apiid == 7 and 65538 <= client_version then
      local t_tradeid = tradeid
      local t_list = utils.split(tradeid, "_")
      if #t_list == 2 then
        local orderID = t_list[1]
        tradeid = t_list[2]
        if order_info == nil then
          self:loadOrderInfo(orderID, minicoins, productid, t_tradeid, apiid)
          return 0, "Supplement_Success"
        end
      end
    end
    if not order_info then
      return -1, "order_info is nil"
    end
    local order = order_info.order
    if not order then
      return -1, "order is nil"
    end
    print("XXXXXXXXXX", SdkManager.getApplePayTransactId)
    print("XXXXXXXXX notifyServerCharge XXXXXXX", minicoins, productid, tradeid, apiid, SdkManager.getApplePayTransactId and SdkManager:getApplePayTransactId() or "")
    local order_notify_params = {
      order.OrderID,
      SdkManager.getApplePayTransactId and SdkManager:getApplePayTransactId() or "",
      productid or "",
      tradeid or "",
      apiid or 0,
      client_version
    }
    order_info.notify_params = order_notify_params
    do
      local Uin = account.Uin
      local filename = "recharge_" .. Uin
      local orderhistroy = self:load_from_file(filename) or {}
      if table.getn(orderhistroy) >= 100 then
        table.remove(orderhistroy, 1)
      end
      local ok = false
      for i, v in ipairs(orderhistroy) do
        if v.args and v.args[1] == order.OrderID then
          ok = true
        end
      end
      if ok == false then
        table.insert(orderhistroy, {
          args = order_notify_params,
          code = ErrorCode.FAILED,
          ts = threadpool:now(),
          count = 0
        })
      end
      self:save_to_file(filename, orderhistroy)
    end
    local order_notify_count = 0
    ShowNoTransparentLoadLoop()
    local code = self:remote_call("shopsvr", "order_notify", unpack(order_notify_params))
    order_notify_count = order_notify_count + 1
    HideNoTransparentLoadLoop()
    if code == ErrorCode.PRECHECK_ORDER_CANCEL or code == ErrorCode.PAY_VERIFY_FAILED then
      self:removeRechargeRecord(order.OrderID)
      return code, "order_notify finish, attempt count " .. tostring(order_notify_count)
    end
    if code ~= ErrorCode.OK then
      threadpool:wait(3)
      ShowNoTransparentLoadLoop()
      code = self:remote_call("shopsvr", "order_notify", unpack(order_notify_params))
      order_notify_count = order_notify_count + 1
      HideNoTransparentLoadLoop()
    end
    if code == ErrorCode.OK then
      self:trigger("postMiniCoinChange")
      account.order_info = nil
      threadpool:notify(client_M.recharge_event_id, ErrorCode.OK)
      self:removeRechargeRecord(order.OrderID)
    end
    if code == ErrorCode.PRECHECK_GET_SHOP_ORDER_FROM_MYSQL_FAILED then
      code = 12
    elseif code == ErrorCode.PRECHECK_SHOP_ORDER_NOT_COMPLETE then
      code = 11
    end
    return code, "order_notify finish, attempt count " .. tostring(order_notify_count)
  end,
  notifyServerClearCharge = function(self)
    local account = self.account
    if account then
      account.order_info = nil
    end
  end,
  notifyServerOpChestTreeGift = function(self, type)
    return ErrorCode.OK
  end,
  buddyNotifyChat = function(self, msg, Uin)
    local now = self.now
    self.cluster.buddysvr.speekto(Uin, now, msg)
    BuddyManager:addOfflineChat(Uin, self.Uin, now, msg)
  end,
  addMyChat = function(self, Uin, msg)
    if Uin == 1000 then
      local now = self.now
      BuddyManager:addOfflineChat(Uin, Uin, now, msg)
    end
  end,
  requestFeedBackReq = function(self, msg, qq, phone)
    local code = self:remote_call("baseinfo", "bug", msg, qq, phone)
    if code ~= ErrorCode.OK then
    end
    return code == ErrorCode.OK
  end,
  requestMailItems = function(self, mailid)
    local code, list, reallist = self:remote_call("shopsvr", "mail_items", mailid)
    return code, reallist or list
  end,
  requestExchangeBattlePass = function(self, apiid, itemIndex, itemid, reason)
    local lang = get_game_lang and get_game_lang() or 0
    local code, result, others = self:remote_call("shopsvr", "exchange_bp", itemIndex, {
      apiid = apiid,
      reason = reason,
      itemid = itemid,
      lang = lang
    })
    return code, result, others
  end,
  bindcheck = function(self, AccountName)
    local code = self:http_rpc("bind", "check", {
      ApiID = LuaInterface:getApiId(),
      AccountName = AccountName
    })
    return code == ErrorCode.OK
  end,
  check_chest_bonus = function(self)
    local account = self.account
    return account and account:check_chest_bonus() or false
  end,
  chest_bonus = function(self)
    local code = self:remote_call("homesvr", "chest_bonus", cdkey)
    if code == ErrorCode.OK then
      local result = self:ctxpop("chest.bonus")
      if result then
        repeat
          do
            local const = self.const
            local m = {
              ItemList = {},
              Type = const.CHEST_TYPE_GOLDEN
            }
            for i, v in ipairs(result) do
              table.insert(m.ItemList, {
                ItemID = v[1],
                ItemNum = v[2]
              })
            end
            self.eventcache.postOpenChest = m
            self:trigger("postOpenChest", const.CHEST_OP_GIFT)
          end
          do break end -- pseudo-goto
          local e = LuaInterface:postUseStashPrepare()
          for i, v in ipairs(result) do
            LuaInterface:postUseStashSetItem(e, v[1], v[2])
          end
          LuaInterface:postUseStashExec(e)
        until true
      end
      return code
    else
      return code
    end
  end,
  get_chest_baoxianginfo = function(self)
    return self.account:get_chest_baoxianginfo()
  end,
  get_chest_baoxiang_statics_id = function(self)
    local account = self.account
    return account and account:ctxpop("chest.baoxiang") or nil
  end,
  chest_lingqu_baoxiang = function(self)
    local code = self:remote_call("homesvr", "chest_lingqu_baoxiang")
    if code == ErrorCode.OK then
      return code
    else
      return code
    end
  end,
  get_chest_trader_statics_id = function(self)
    local account = self.account
    return account and account:ctxpop("chest.trader") or nil
  end,
  get_chest_trader_info = function(self)
    local account = self.account
    return account and account:get_chest_trader_info() or {
      ShowTime = 0,
      list = {}
    }
  end,
  get_chest_traderdef = function(self)
    local account = self.account
    return account and account:get_chest_traderdef() or nil
  end,
  chest_trader_buy = function(self, itemid, itemnum)
    return self:remote_call("homesvr", "chest_trader_buy", itemid, itemnum)
  end,
  get_homeharvestupdef = function(self)
    local account = self.account
    return account and account:get_homeharvestupdef()
  end,
  ad_position_info = function(self, position_id)
    position_id = tostring(position_id)
    local const = self.const
    local account = self.account
    if not account then
      print("======= ad_position_info ===== account is nil !!! ", position_id)
      return nil
    end
    local info = account:ad_info_by_position_id(position_id)
    if not (info and info.valid) or info.valid ~= 1 then
      print("======= ad_position_info ===== valid ~= 1, info = ", position_id, info)
      return nil
    end
    local finish_count = info and info.finish and info.finish.count or 0
    if AccountManager:check_ad_version() then
      local platform_id = info and info.platform_id
      print("======= ad_position_info ===== client_M.already_init_ad_platform_map ", client_M.already_init_ad_platform_map)
      if not platform_id or not client_M.already_init_ad_platform_map[platform_id] then
        print("\232\191\152\230\178\161\230\156\137\229\136\157\229\167\139\229\140\150", position_id)
        return nil
      end
    elseif client_M.ad_init_flag == false then
      print("======= ad_position_info ===== client_M.ad_init_flag = false")
      return nil
    end
    return {
      position_id = position_id,
      platform_id = info and info.platform_id or nil,
      type = info and info.type or nil,
      finish = {
        count = finish_count,
        ts = info and info.finish and info.finish.ts or 0
      },
      show = {
        count = info and info.show and info.show.count or 0,
        ts = info and info.show and info.show.ts or 0
      },
      probability = info.probability or 0,
      num_total = info.num_total or 0,
      trigger_priority = info.trigger_priority,
      AD_URL = info.AD_URL,
      extra = delegate(function()
        local bonus = info.bonus
        if bonus and tonumber(bonus.reward_num_add) then
          local ApiID = account.Account.ApiID
          local channel_id = bonus.channel_id or 0
          local reward_num_add = 0
          if type(channel_id) == "number" then
            if channel_id == 0 or channel_id == ApiID then
              reward_num_add = (bonus and bonus.reward_num_add or 0) * finish_count
            end
          else
            if type(channel_id) == "string" then
              local utils = account.utils
              local list = utils.split(channel_id, ",")
              print("list ==== ", list, "bonus = ", bonus, " finish_count", finish_count)
              if list and 0 < #list then
                for i, v in ipairs(list) do
                  if v == tostring(ApiID) then
                    reward_num_add = (bonus and bonus.reward_num_add or 0) * finish_count
                    break
                  end
                end
              end
            else
            end
          end
          print("reward_num_add === ", reward_num_add)
          local reward_num = bonus.reward_num + reward_num_add
          local adsense_effect = bonus.adsense_effect
          if adsense_effect then
            if adsense_effect == 1 then
              return {
                type = 2,
                value = reward_num,
                condition = bonus.reward_try_times or 0,
                reward_id = bonus.reward_id or 0
              }
            elseif adsense_effect == 2 then
              if bonus.reward_name == "\230\152\159\230\152\159" then
                return {
                  type = 1,
                  value = reward_num,
                  condition = bonus.reward_try_times or 0,
                  reward_id = bonus.reward_id or 0
                }
              else
                if bonus.reward_id == const.ITEM_ID_MINI_BEAN then
                  return {
                    type = 3,
                    value = reward_num,
                    condition = bonus.reward_try_times or 0,
                    reward_id = bonus.reward_id or 0
                  }
                else
                end
              end
            end
          end
          local position2type = {
            ["7"] = 6,
            ["6"] = 3,
            ["5"] = 2,
            ["4"] = 1,
            ["3"] = 5,
            ["2"] = 4,
            ["105"] = 4
          }
          return {
            type = position2type[position_id] or 0,
            value = 0,
            condition = 0,
            reward_id = bonus and bonus.reward_id or 0
          }
        else
          return info and info.extra or {
            type = 0,
            value = 0,
            condition = 0,
            reward_id = bonus and bonus.reward_id or 0
          }
        end
      end),
      iscoding = account:ad_check_colding(position_id)
    }
  end,
  ad_position_info2 = function(self, position_id)
    position_id = tostring(position_id)
    local const = self.const
    local account = self.account
    if not account then
      print("======= ad_position_info ===== account is nil !!! ", position_id)
      return nil
    end
    local info = account:ad_info_by_position_id2(position_id)
    if not info then
      print("======= ad_position_info ===== valid ~= 1, info = ", info)
      return nil
    end
    local finish_count = info and info.finish and info.finish.count or 0
    if AccountManager:check_ad_version() then
      local platform_id = info and info.platform_id
      print("======= ad_position_info ===== client_M.already_init_ad_platform_map ", client_M.already_init_ad_platform_map)
      if not platform_id or not client_M.already_init_ad_platform_map[platform_id] then
        print("\232\191\152\230\178\161\230\156\137\229\136\157\229\167\139\229\140\150", position_id)
        return nil
      end
    elseif client_M.ad_init_flag == false then
      print("======= ad_position_info ===== client_M.ad_init_flag = false")
      return nil
    end
    return {
      position_id = position_id,
      platform_id = info and info.platform_id or nil,
      type = info and info.type or nil,
      finish = {
        count = finish_count,
        ts = info and info.finish and info.finish.ts or 0
      },
      show = {
        count = info and info.show and info.show.count or 0,
        ts = info and info.show and info.show.ts or 0
      },
      probability = info.probability or 0,
      num_total = info.num_total or 0,
      trigger_priority = info.trigger_priority,
      AD_URL = info.AD_URL,
      extra = delegate(function()
        local bonus = info.bonus
        if bonus and tonumber(bonus.reward_num_add) then
          local ApiID = account.Account.ApiID
          local channel_id = bonus.channel_id or 0
          local reward_num_add = 0
          if type(channel_id) == "number" then
            if channel_id == 0 or channel_id == ApiID then
              reward_num_add = (bonus and bonus.reward_num_add or 0) * finish_count
            end
          else
            if type(channel_id) == "string" then
              local utils = account.utils
              local list = utils.split(channel_id, ",")
              print("list ==== ", list, "bonus = ", bonus, " finish_count", finish_count)
              if list and 0 < #list then
                for i, v in ipairs(list) do
                  if v == tostring(ApiID) then
                    reward_num_add = (bonus and bonus.reward_num_add or 0) * finish_count
                    break
                  end
                end
              end
            else
            end
          end
          print("reward_num_add === ", reward_num_add)
          local reward_num = bonus.reward_num + reward_num_add
          local adsense_effect = bonus.adsense_effect
          if adsense_effect then
            if adsense_effect == 1 then
              return {
                type = 2,
                value = reward_num,
                condition = bonus.reward_try_times or 0,
                reward_id = bonus.reward_id or 0
              }
            elseif adsense_effect == 2 then
              if bonus.reward_name == "\230\152\159\230\152\159" then
                return {
                  type = 1,
                  value = reward_num,
                  condition = bonus.reward_try_times or 0,
                  reward_id = bonus.reward_id or 0
                }
              else
                if bonus.reward_id == const.ITEM_ID_MINI_BEAN then
                  return {
                    type = 3,
                    value = reward_num,
                    condition = bonus.reward_try_times or 0,
                    reward_id = bonus.reward_id or 0
                  }
                else
                end
              end
            end
          end
          local position2type = {
            ["7"] = 6,
            ["6"] = 3,
            ["5"] = 2,
            ["4"] = 1,
            ["3"] = 5,
            ["2"] = 4,
            ["105"] = 4
          }
          return {
            type = position2type[position_id] or 0,
            value = 0,
            condition = 0,
            reward_id = bonus and bonus.reward_id or 0
          }
        else
          return info and info.extra or {
            type = 0,
            value = 0,
            condition = 0,
            reward_id = bonus and bonus.reward_id or 0
          }
        end
      end),
      iscoding = account:ad_check_colding(position_id)
    }
  end,
  ad_show = function(self, position_id)
    position_id = tostring(position_id)
    print("\229\185\191\229\145\138\229\177\149\231\164\186, \228\189\141\231\189\174 ", position_id)
    self.cluster.shopsvr.ad_show(position_id)
  end,
  ad_finish = function(self, position_id, other)
    threadpool:wait(0.01)
    position_id = tostring(position_id)
    local result = {}
    local code = self:remote_call("shopsvr", "ad_finish", position_id, other or {}, {
      ApiID = LuaInterface:getApiId(),
      CltVersion = LuaInterface:getCltVersion(),
      platform_id = client_M.ad_platform_id
    })
    if code == ErrorCode.OK then
      result = self:ctxpop("ad.finish.itemlist")
      if result then
        local e = LuaInterface:postUseStashPrepare()
        for i, v in ipairs(result) do
          LuaInterface:postUseStashSetItem(e, v[1], v[2])
        end
        LuaInterface:postUseStashExec(e)
      end
    end
    if AccountManager:check_ad_version() then
      threadpool:notify("ad.info.update")
    elseif client_M.ad_platform_id and client_M.ad_platform_id > 0 then
      local first_req = self.account and self.account.is_ad_firstreq or false
      self:remote_call("shopsvr", "ad_info", {
        ApiID = LuaInterface:getApiId(),
        CltVersion = LuaInterface:getCltVersion(),
        platform_id = client_M.ad_platform_id,
        first_req = first_req
      })
      if self.account then
        self.account.is_ad_firstreq = false
      end
    end
    return code, result
  end,
  check_ad_version = function(self)
    local container = self.container
    local cfg = container and container.cfg
    local ad_version = cfg and cfg.ad_version or 0
    return ad_version == 1
  end,
  check_standalone = function(self)
    if self.container and self.container.cfg then
      return self.container.cfg.standalone or false
    end
    return false
  end,
  change_standalone = function(self, status)
    if self.container and self.container.cfg then
      self.container.cfg.standalone = status
    end
  end,
  ad_loop2 = function(self)
    local function nop()
    end
    
    local isTestEnv = utils.env == 1
    local log = (isTestEnv or _G.printflag) and function(...)
      print("ad_loop2", ...)
    end or nop
    local logfmt = (isTestEnv or _G.printflag) and function(...)
      print("ad_loop2", string.format(...))
    end or nop
    log("wait net ok")
    while not self.conn or not self.conn.authed do
      threadpool:wait(0.1)
    end
    local CltVersion = LuaInterface:getCltVersion()
    local ApiID = LuaInterface:getApiId()
    if not AccountManager:check_ad_version() then
      logfmt("\228\184\141\230\152\175\229\185\191\229\145\138\231\137\136\230\156\172: %s, %s", CltVersion, ApiID)
      return
    end
    if not (GetClientInfo().InitAdvertisementsSDK and GetClientInfo().AdvertisementsLoadStatus) or not GetClientInfo().AdvertisementsPreLoad then
      logfmt("\233\162\132\229\138\160\232\189\189\229\185\191\229\145\138\231\137\136\230\156\172\228\184\141\229\175\185: %s, %s", CltVersion, ApiID)
      return
    end
    log("wait account init")
    while not self.account do
      threadpool:wait(0.1)
    end
    
    local function ipairs_cond(array, pred)
      if not array or type(array) ~= "table" then
        return nop
      end
      if #array == 0 or type(pred) ~= "function" then
        return ipairs(array)
      end
      return coroutine.wrap(function()
        for i, elem in ipairs(array) do
          if pred(elem) then
            coroutine.yield(i, elem)
          end
        end
      end)
    end
    
    local function valid_ad(elem)
      if not elem then
        return false
      end
      local platform_id = tonumber(elem.platform_id)
      if not platform_id or not (0 < platform_id) then
        return false
      end
      local position_id = tonumber(elem.position_id)
      if not position_id or position_id == 0 or position_id == 9 then
        return false
      end
      local ad_type = tonumber(elem.type)
      if not ad_type or ad_type ~= 6 then
        return false
      end
      return true
    end
    
    local function ad_info_list(account)
      local list = {}
      local info = account and account.today and account.today:get("ad.position.info")
      if info then
        for k, v in pairs(info) do
          if type(v) == "table" and v.platform_id then
            table.insert(list, {
              position_id = k,
              platform_id = v.platform_id,
              type = v.type,
              cycling_range = v.cycling_range,
              cycling_range_count = v.cycling_range_count
            })
          end
        end
      end
      return list
    end
    
    local THREAD_EXIT_CODE
    local inited_platforms_shared = {}
    local update_count_shared = 0
    
    local function newTerminateChecker()
      local current_update_count = update_count_shared
      return function(...)
        if current_update_count ~= update_count_shared then
          if select("#", ...) > 0 then
            logfmt(...)
          end
          return true
        end
      end
    end
    
    log("ad load start")
    while true do
      for _, config in ipairs_cond(ad_info_list(self.account), valid_ad) do
        local platform_id = tonumber(config.platform_id)
        local position_id = tonumber(config.position_id)
        local ad_type = tonumber(config.type)
        local cycling_range = tonumber(config.cycling_range) or 120
        local cycling_range_count = tonumber(config.cycling_range_count) or 1
        cycling_range = cycling_range <= 0 and 0 or cycling_range
        cycling_range_count = cycling_range_count <= 0 and math.huge or cycling_range_count
        logfmt("<<== platform_id:%s, position_id:%s, ad_type:%s", platform_id, position_id, ad_type)
        logfmt("<<== cycling_range_count:%s, cycling_range:%s", cycling_range_count, cycling_range)
        threadpool:work(function()
          local shouldTerminate = newTerminateChecker()
          if not inited_platforms_shared[platform_id] then
            for max_try = 1, 10 do
              if inited_platforms_shared[platform_id] then
                break
              elseif InitAdvertisementsSDK(platform_id) then
                print("\229\136\157\229\167\139\229\140\150\229\185\191\229\145\1381 platform_id1=", platform_id)
                inited_platforms_shared[platform_id] = true
                break
              end
              if shouldTerminate("init ad TERMINATED, platform_id:%s", platform_id) then
                return THREAD_EXIT_CODE
              end
              threadpool:wait(1)
            end
          end
          if not inited_platforms_shared[platform_id] then
            logfmt("init ad FAILED, platform_id:%s", platform_id)
            return THREAD_EXIT_CODE
          else
            logfmt("init ad SUCCESS, platform_id:%s", platform_id)
          end
          if not GetClientInfo():AdvertisementsLoadStatus(platform_id, position_id) then
            for max_try = 1, cycling_range_count do
              logfmt("preload ad times:%s, platform_id:%s, position_id:%s", max_try, platform_id, position_id)
              GetClientInfo():AdvertisementsPreLoad(platform_id, position_id)
              statisticsGameEvent(1303, "%d", platform_id, "%d", position_id)
              if GetClientInfo():AdvertisementsLoadStatus(platform_id, position_id) then
                break
              end
              if shouldTerminate("preload ad TERMINATED 2, platform_id:%s, position_id:%s", platform_id, position_id) then
                return THREAD_EXIT_CODE
              end
              threadpool:wait("ad.info.loadresult", 40)
              if GetClientInfo():AdvertisementsLoadStatus(platform_id, position_id) then
                break
              end
              if shouldTerminate("preload ad TERMINATED 3, platform_id:%s, position_id:%s", platform_id, position_id) then
                return THREAD_EXIT_CODE
              end
              threadpool:wait(cycling_range)
              if GetClientInfo():AdvertisementsLoadStatus(platform_id, position_id) then
                break
              end
            end
          end
          if not GetClientInfo():AdvertisementsLoadStatus(platform_id, position_id) then
            logfmt("preload ad FAILED, platform_id:%s, position_id:%s", platform_id, position_id)
          else
            logfmt("preload ad SUCCESS, platform_id:%s, position_id:%s", platform_id, position_id)
          end
        end)
      end
      threadpool:wait("ad.info.update", 3600)
      logfmt("update_count_shared = %s", update_count_shared)
      update_count_shared = update_count_shared + 1
    end
  end,
  ad_loop = function(self)
    local printflag = _G.printflag or false
    if utils.env == 1 then
      printflag = true
    end
    while true do
      local conn = self.conn
      if conn and conn.authed then
        break
      end
      threadpool:wait(0.1)
    end
    local waitconfig = {
      [13] = {
        1,
        1,
        600
      }
    }
    local preload_statics = {}
    local CltVersion = LuaInterface:getCltVersion()
    local ApiID = LuaInterface:getApiId()
    
    local function log(...)
      if printflag then
        print("ad_loop ", ...)
      end
    end
    
    local update_fuli_count = 0
    
    local function preload(platform_id, position_id)
      log("\229\185\191\229\145\138\233\162\132\229\138\160\232\189\189 platform_id:", platform_id, " position_id:", position_id)
      local key = string.format("%s.%s.%s", tostring(ApiID), tostring(platform_id), tostring(position_id))
      if GetClientInfo().InitAdvertisementsSDK and GetClientInfo().AdvertisementsLoadStatus and GetClientInfo().AdvertisementsPreLoad then
        if GetClientInfo():AdvertisementsLoadStatus(platform_id, position_id) == false then
          log("\229\185\191\229\145\138\233\162\132\229\138\160\232\189\189 platform_id:", platform_id, " position_id:", position_id, " \229\176\154\230\156\170\233\162\132\229\138\160\232\189\189\230\136\144\229\138\159 ")
          if position_id == 0 and (ApiID == 303 or ApiID == 307 or ApiID == 310 or ApiID == 313 or ApiId == 336 or ApiID == 399) and CltVersion == 8707 then
            GetClientInfo():AdvertisementsPreLoad(platform_id, 2)
          else
            GetClientInfo():AdvertisementsPreLoad(platform_id, position_id)
          end
          statisticsGameEvent(1303, "%d", platform_id, "%d", position_id)
          preload_statics[key] = (preload_statics[key] or 0) + 1
          log("\229\185\191\229\145\138\233\162\132\229\138\160\232\189\189 platform_id:", platform_id, " position_id:", position_id, " \233\162\132\229\138\160\232\189\189\232\174\161\230\149\176:", preload_statics[key])
          local ok = false
          for i = 1, 10 do
            if GetClientInfo():AdvertisementsLoadStatus(platform_id, position_id) then
              ok = true
              log("\229\185\191\229\145\138\233\162\132\229\138\160\232\189\189 platform_id:", platform_id, " position_id:", position_id, " ", i, "\231\167\146\229\144\142\233\162\132\229\138\160\232\189\189\230\136\144\229\138\159\228\186\134.")
              break
            end
            threadpool:wait(1)
          end
          if not ok then
            local n = preload_statics[key] or 0
            local c = waitconfig[ApiID]
            local sec = c and c[(n - 1) % #c + 1] or 10
            log("\229\185\191\229\145\138\233\162\132\229\138\160\232\189\189 platform_id:", platform_id, " position_id:", position_id, " 10\231\167\146\229\144\142\231\167\146\229\136\164\230\150\173\233\162\132\229\138\160\232\189\189\229\164\177\232\180\165\228\186\134,  \233\162\132\229\138\160\232\189\189\230\172\161\230\149\176\231\187\159\232\174\161:", n, " wait:", sec)
            threadpool:wait(sec)
          else
            log("\229\185\191\229\145\138\233\162\132\229\138\160\232\189\189 platform_id:", platform_id, " position_id:", position_id, " \233\162\132\229\138\160\232\189\189\230\136\144\229\138\159\228\186\134, \231\173\1371\231\167\146\229\134\141\230\159\165\231\156\139")
            threadpool:wait(1)
            local platform = 0
            if 13569 < CltVersion then
              platform = GetClientInfo():getPlatform()
            end
            if platform ~= 3 then
              GetClientInfo():setBrowserAdCanShow(t_ad_data.canShow(20))
            end
          end
          return ok, ok and (tostring(position_id) == "9" or tostring(position_id) == "0") and "refresh_fuli" or "no_refresh_fuli"
        else
          log("\229\185\191\229\145\138\233\162\132\229\138\160\232\189\189 platform_id:", platform_id, " position_id:", position_id, " \233\162\132\229\138\160\232\189\189\230\156\172\230\157\165\229\176\177\229\183\178\231\187\143\230\136\144\229\138\159\228\186\134, \231\173\1371\231\167\146\229\134\141\230\159\165\231\156\139")
          threadpool:wait(1)
          local platform = 0
          if 13569 < CltVersion then
            platform = GetClientInfo():getPlatform()
          end
          if platform ~= 3 then
            GetClientInfo():setBrowserAdCanShow(t_ad_data.canShow(20))
          end
          if 3 < update_fuli_count then
            return true, "no_refresh_fuli"
          elseif tostring(position_id) == "9" or tostring(position_id) == "0" then
            return true, "refresh_fuli"
          else
            return true, "no_refresh_fuli"
          end
        end
      else
        log("\229\185\191\229\145\138\233\162\132\229\138\160\232\189\189 platform_id:", platform_id, " position_id:", position_id, " \231\137\136\230\156\172\232\130\175\229\174\154\228\184\141\229\175\185 ", CltVersion)
        threadpool:wait(1)
        return true, "no_refresh_fuli"
      end
    end
    
    if AccountManager:check_ad_version() then
      if GetClientInfo().InitAdvertisementsSDK and GetClientInfo().AdvertisementsLoadStatus then
        local update_count = 0
        local code = ErrorCode.OK
        while true do
          local account = self.account
          if not self.conn.authed then
            print("ad_loop \230\156\170\233\137\180\230\157\131\239\188\140\230\178\161\229\191\133\232\166\129\232\175\183\230\177\130")
          else
            print("ad_loop \233\128\154\232\191\135\233\137\180\230\157\131\239\188\140\229\143\175\228\187\165\232\175\183\230\177\130")
          end
          if account and self.conn.authed then
            local CltVersion = LuaInterface:getCltVersion()
            local ApiID = LuaInterface:getApiId()
            code = self:remote_call("shopsvr", "ad_info_update", {
              ApiID = ApiID,
              CltVersion = CltVersion,
              first_req = account.is_ad_firstreq
            })
            self.account.is_ad_firstreq = false
            print("ad_loop ad_info_update code =  ", ErrorCode[code or ErrorCode.FAILED])
            if code == ErrorCode.OK then
              local load_by_pos_apiids = {
                [36] = true,
                [13] = true
              }
              if 10752 <= CltVersion then
                load_by_pos_apiids = {
                  [13] = true,
                  [3] = true,
                  [11] = true,
                  [12] = true,
                  [21] = true,
                  [34] = true
                }
              end
              if 12800 <= CltVersion then
                load_by_pos_apiids[13] = false
              end
              if 13056 <= CltVersion then
                load_by_pos_apiids[3] = false
                load_by_pos_apiids[34] = false
                load_by_pos_apiids[21] = false
                load_by_pos_apiids[11] = false
                load_by_pos_apiids[12] = false
              end
              if load_by_pos_apiids[ApiID] then
                local ad_platform_id_and_position_id_list = account:ad_platform_id_and_position_id_list()
                print("ad_loop ad_platform_id_and_position_id_list ", ad_platform_id_and_position_id_list)
                if ad_platform_id_and_position_id_list and 0 < #ad_platform_id_and_position_id_list then
                  for i, v in ipairs(ad_platform_id_and_position_id_list) do
                    local platform_id = v.platform_id
                    local position_id = v.position_id and tonumber(v.position_id)
                    if type(platform_id) == "number" and 0 < platform_id and type(position_id) == "number" then
                      threadpool:work(function()
                        print("ad_loop platform_id : ", platform_id, " loop start update_count ", update_count)
                        local myupdate_count = update_count
                        while myupdate_count == update_count do
                          if client_M.already_init_ad_platform_map[platform_id] ~= true then
                            delegate(function()
                              for x = 1, 10 do
                                if myupdate_count ~= update_count then
                                  return
                                end
                                local init_ok = InitAdvertisementsSDK(platform_id)
                                print("\229\136\157\229\167\139\229\140\150\229\185\191\229\145\1381 platform_id2=", platform_id)
                                print("ad_loop \229\136\157\229\167\139\229\140\150\229\185\191\229\145\138\232\191\148\229\155\158 platform_id : ", platform_id, " ok? ", init_ok)
                                if init_ok then
                                  client_M.already_init_ad_platform_map[platform_id] = true
                                  return
                                end
                                threadpool:wait(1)
                              end
                              print("ad_loop \229\136\157\229\167\139\229\140\150\229\185\191\229\145\138\229\185\179\229\143\17610\230\172\161,\233\131\189\230\178\161\230\156\137\230\136\144\229\138\159")
                            end)
                          end
                          if myupdate_count ~= update_count then
                            print("ad_loop \232\191\153\230\172\161\230\137\167\232\161\140\229\186\148\232\175\165\230\152\175\232\162\171\228\184\173\230\150\173\228\186\134 platform_id : ", platform_id, myupdate_count, " -> ", update_count)
                            return
                          end
                          print("ad_loop XXXXXXXXX \229\185\191\229\145\138\229\136\157\229\167\139\229\140\150\229\174\140\230\136\144")
                          if client_M.already_init_ad_platform_map[platform_id] == true then
                            while myupdate_count == update_count do
                              local apiid = LuaInterface:getApiId()
                              if apiid == 3 then
                                print("ad_loop UC \229\146\140\229\174\152\230\150\185\229\185\179\229\143\176\232\166\129\230\177\130\229\143\170\233\162\132\229\138\160\232\189\189\229\185\191\229\145\138 3\230\172\161 platform_id : ", platform_id, myupdate_count, " -> ", update_count)
                                local cycling_range_count = 3
                                if v.cycling_range_count and v.cycling_range_count > 0 then
                                  cycling_range_count = v.cycling_range_count
                                end
                                for x = 1, cycling_range_count do
                                  if myupdate_count ~= update_count then
                                    return
                                  end
                                  preload(platform_id, position_id)
                                end
                                print("ad_loop UC \229\146\140\229\174\152\230\150\185\233\162\132\229\138\160\232\189\189\229\185\191\229\145\138\231\187\147\230\157\159\228\186\134platform_id : ", platform_id, myupdate_count, " -> ", update_count)
                              else
                                while myupdate_count == update_count do
                                  local load_ok, refresh_fuli_flag = preload(platform_id, position_id)
                                  if load_ok and refresh_fuli_flag and refresh_fuli_flag == "refresh_fuli" then
                                    print("ad_loop GetClientInfo():AdvertisementsLoadStatus platform_id", platform_id, " position_id", position_id, " true")
                                    local cycling_range_count = 3
                                    if v.cycling_range_count and v.cycling_range_count > 0 then
                                      cycling_range_count = v.cycling_range_count
                                    end
                                    if cycling_range_count >= update_fuli_count then
                                      if ActivityMainCtrl and ActivityMainCtrl.RequestWelfareRewardData then
                                        print("ad_loop \229\136\183\230\150\176\231\166\143\229\136\169\231\149\140\233\157\162 ", platform_id, " position_id ", position_id)
                                        ActivityMainCtrl:RequestWelfareRewardData("loop=1")
                                      elseif ns_ma and ns_ma.func and ns_ma.func.MarketActivityFrame_get_reward_list then
                                        print("ad_loop \229\136\183\230\150\176\231\166\143\229\136\169\231\149\140\233\157\162 ", platform_id, " position_id ", position_id)
                                        ns_ma.func.MarketActivityFrame_get_reward_list()
                                      end
                                      update_fuli_count = update_fuli_count + 1
                                    end
                                  end
                                end
                                print("ad_loop \232\191\153\230\172\161\230\137\167\232\161\140\229\186\148\232\175\165\230\152\175\232\162\171\228\184\173\230\150\173\228\186\134 platform_id : ", platform_id, myupdate_count, " -> ", update_count)
                              end
                            end
                            print("ad_loop \232\191\153\230\172\161\230\137\167\232\161\140\229\186\148\232\175\165\230\152\175\232\162\171\228\184\173\230\150\173\228\186\134 platform_id : ", platform_id, myupdate_count, " -> ", update_count)
                          else
                            print("ad_loop \229\136\157\229\167\139\229\140\150\229\185\191\229\145\138\229\185\179\229\143\176\229\164\177\232\180\165\228\186\134, 10\231\167\146\229\144\142\228\188\154\229\176\157\232\175\149\228\184\139\228\184\128\230\172\161\229\136\157\229\167\139\229\140\150")
                          end
                          local cycling_range = 60
                          if v.cycling_range and 0 < v.cycling_range then
                            cycling_range = v.cycling_range
                          end
                          threadpool:wait(cycling_range)
                          update_fuli_count = 0
                        end
                        print("ad_loop \232\191\153\230\172\161\230\137\167\232\161\140\229\186\148\232\175\165\230\152\175\232\162\171\228\184\173\230\150\173\228\186\134 platform_id : ", platform_id, myupdate_count, " -> ", update_count)
                        print("ad_loop platform_id : ", platform_id, " loop finish update_count ", update_count)
                      end)
                    end
                  end
                end
              else
                local ad_platform_id_list, platform_id_info = account:ad_platform_id_list()
                if ad_platform_id_list and 0 < #ad_platform_id_list then
                  for i, platform_id in ipairs(ad_platform_id_list) do
                    if type(platform_id) == "number" and 0 < platform_id then
                      local v = platform_id_info[platform_id] or {}
                      threadpool:work(function()
                        print("ad_loop platform_id : ", platform_id, " loop start update_count ", update_count)
                        local myupdate_count = update_count
                        while myupdate_count == update_count do
                          if client_M.already_init_ad_platform_map[platform_id] ~= true then
                            delegate(function()
                              for x = 1, 10 do
                                if myupdate_count ~= update_count then
                                  return
                                end
                                local init_ok = InitAdvertisementsSDK(platform_id)
                                print("\229\136\157\229\167\139\229\140\150\229\185\191\229\145\1381 platform_id3=", platform_id)
                                print("ad_loop \229\136\157\229\167\139\229\140\150\229\185\191\229\145\138\232\191\148\229\155\158 platform_id : ", platform_id, " ok? ", init_ok)
                                if init_ok then
                                  client_M.already_init_ad_platform_map[platform_id] = true
                                  return
                                end
                                threadpool:wait(1)
                              end
                              print("ad_loop \229\136\157\229\167\139\229\140\150\229\185\191\229\145\138\229\185\179\229\143\17610\230\172\161,\233\131\189\230\178\161\230\156\137\230\136\144\229\138\159")
                            end)
                          end
                          if myupdate_count ~= update_count then
                            print("ad_loop \232\191\153\230\172\161\230\137\167\232\161\140\229\186\148\232\175\165\230\152\175\232\162\171\228\184\173\230\150\173\228\186\134 platform_id : ", platform_id, myupdate_count, " -> ", update_count)
                            return
                          end
                          print("XXXXXXXXX \229\185\191\229\145\138\229\136\157\229\167\139\229\140\150\229\174\140\230\136\144")
                          if client_M.already_init_ad_platform_map[platform_id] == true then
                            while myupdate_count == update_count do
                              local apiid = LuaInterface:getApiId()
                              if apiid == 3 then
                                print("ad_loop UC \229\146\140\229\174\152\230\150\185\229\185\179\229\143\176\232\166\129\230\177\130\229\143\170\233\162\132\229\138\160\232\189\189\229\185\191\229\145\138 3\230\172\161 platform_id : ", platform_id, myupdate_count, " -> ", update_count)
                                for x = 1, 3 do
                                  if myupdate_count ~= update_count then
                                    return
                                  end
                                  preload(platform_id, 0)
                                end
                                print("ad_loop UC \229\146\140\229\174\152\230\150\185\233\162\132\229\138\160\232\189\189\229\185\191\229\145\138\231\187\147\230\157\159\228\186\134platform_id : ", platform_id, myupdate_count, " -> ", update_count)
                              else
                                while myupdate_count == update_count do
                                  if ApiID == 303 or ApiID == 310 or ApiID == 313 then
                                    preload(platform_id, 10)
                                  end
                                  local load_ok, refresh_fuli_flag = preload(platform_id, 0)
                                  if load_ok and refresh_fuli_flag and refresh_fuli_flag == "refresh_fuli" then
                                    local cycling_range_count = 3
                                    if v.cycling_range_count and 0 < v.cycling_range_count then
                                      cycling_range_count = v.cycling_range_count
                                    end
                                    if cycling_range_count >= update_fuli_count then
                                      if ActivityMainCtrl and ActivityMainCtrl.RequestWelfareRewardData then
                                        print("ad_loop \229\136\183\230\150\176\231\166\143\229\136\169\231\149\140\233\157\162 1", platform_id, " position_id ", position_id)
                                        ActivityMainCtrl:RequestWelfareRewardData("loop=1")
                                      elseif ns_ma and ns_ma.func and ns_ma.func.MarketActivityFrame_get_reward_list then
                                        print("ad_loop \229\136\183\230\150\176\231\166\143\229\136\169\231\149\140\233\157\162 2", platform_id, " position_id ", position_id)
                                        ns_ma.func.MarketActivityFrame_get_reward_list()
                                      end
                                      update_fuli_count = update_fuli_count + 1
                                    end
                                    print("ad_loop \233\162\132\229\138\160\232\189\189\229\185\191\229\145\138OK platform_id : ", platform_id, myupdate_count, " -> ", update_count)
                                  end
                                  threadpool:wait(60)
                                  update_fuli_count = 0
                                end
                                print("ad_loop \232\191\153\230\172\161\230\137\167\232\161\140\229\186\148\232\175\165\230\152\175\232\162\171\228\184\173\230\150\173\228\186\134 platform_id : ", platform_id, myupdate_count, " -> ", update_count)
                              end
                            end
                            print("ad_loop \232\191\153\230\172\161\230\137\167\232\161\140\229\186\148\232\175\165\230\152\175\232\162\171\228\184\173\230\150\173\228\186\134 platform_id : ", platform_id, myupdate_count, " -> ", update_count)
                          else
                            print("ad_loop \229\136\157\229\167\139\229\140\150\229\185\191\229\145\138\229\185\179\229\143\176\229\164\177\232\180\165\228\186\134, 10\231\167\146\229\144\142\228\188\154\229\176\157\232\175\149\228\184\139\228\184\128\230\172\161\229\136\157\229\167\139\229\140\150")
                          end
                          local cycling_range = 10
                          if v.cycling_range and 0 < v.cycling_range then
                            cycling_range = v.cycling_range
                          end
                          threadpool:wait(cycling_range)
                        end
                        print("ad_loop \232\191\153\230\172\161\230\137\167\232\161\140\229\186\148\232\175\165\230\152\175\232\162\171\228\184\173\230\150\173\228\186\134 platform_id : ", platform_id, myupdate_count, " -> ", update_count)
                        print("ad_loop platform_id : ", platform_id, " loop finish update_count ", update_count)
                      end)
                    end
                  end
                end
              end
            end
          end
          local waitTime = math.random(5, 10)
          threadpool:wait("ad.info.update", waitTime)
          preload_statics = {}
          print("ad_loop \229\185\191\229\145\138\232\189\174\230\146\173\229\155\190 update_count = ", update_count, ",waitTime=", waitTime)
          update_count = update_count + 1
        end
      end
    else
      for i = 1, 120 do
        local code, platform_id = self:remote_call("shopsvr", "ad_platform_id", {
          ApiID = LuaInterface:getApiId(),
          CltVersion = LuaInterface:getCltVersion()
        })
        print("\229\185\191\229\145\138\229\185\179\229\143\176 code=", ErrorCode[code], " \229\185\179\229\143\176id=", platform_id)
        if code == ErrorCode.OK then
          if GetClientInfo().InitAdvertisementsSDK and GetClientInfo().AdvertisementsLoadStatus then
            if type(platform_id) == "number" and 0 < platform_id then
              for ii = 1, 60 do
                local init_ok = InitAdvertisementsSDK(platform_id)
                print("\229\136\157\229\167\139\229\140\150\229\185\191\229\145\1381 platform_id4=", platform_id)
                if init_ok then
                  client_M.ad_platform_id = platform_id
                  client_M.ad_init_flag = true
                  break
                end
                threadpool:wait(3)
              end
            end
            break
          end
          if type(platform_id) == "number" and 0 < platform_id then
            client_M.ad_platform_id = ad_platform_id
            client_M.ad_init_flag = true
          end
          break
        end
        threadpool:wait(60)
      end
      if client_M.ad_init_flag == false then
        return
      end
      if type(client_M.ad_platform_id) == "number" and 0 < client_M.ad_platform_id then
        threadpool:work(function()
          local apiid = LuaInterface:getApiId()
          if apiid == 3 or self:is_official_or_cps(apiid) then
            for i = 1, 3 do
              if GetClientInfo():AdvertisementsLoadStatus(client_M.ad_platform_id, 0) == false then
                statisticsGameEvent(1303, "%d", platform_id, "%d", 0)
                GetClientInfo():AdvertisementsPreLoad(client_M.ad_platform_id, 0)
              else
              end
              threadpool:wait(10)
            end
          else
            while true do
              if GetClientInfo():AdvertisementsLoadStatus(client_M.ad_platform_id, 0) == false then
                statisticsGameEvent(1303, "%d", platform_id, "%d", 0)
                GetClientInfo():AdvertisementsPreLoad(client_M.ad_platform_id, 0)
              else
              end
              threadpool:wait(10)
            end
          end
        end)
      end
      while true do
        pcall(function()
          local conn = self.conn
          print("ad loop ", conn and conn.authed, " ========= ")
          if conn and conn.authed and client_M.ad_platform_id and client_M.ad_platform_id > 0 then
            local first_req = self.account and self.account.is_ad_firstreq or false
            local code = self:remote_call("shopsvr", "ad_info", {
              ApiID = LuaInterface:getApiId(),
              CltVersion = LuaInterface:getCltVersion(),
              platform_id = client_M.ad_platform_id,
              first_req = first_req
            })
            if self.account then
              self.account.is_ad_firstreq = false
            end
            if code == ErrorCode.OK then
              print(" ========= get ad info ok ===== ")
            else
              print("====== get ad info failed code = ", code)
            end
          end
        end)
        threadpool:wait(math.random(1200, 2400))
      end
    end
  end,
  ad_check_show_share_info = function(self)
  end,
  is_official_or_cps = function(self, apiid)
    if apiid == 1 then
      return true
    end
    local ApiDef = client_M.account_def.ApiDef
    local def = ApiDef and ApiDef[apiid]
    return def and def.Tag == "cps" or false
  end,
  get_antiaddiction_def = function(self)
    local apiid = LuaInterface:getApiId()
    local account = self.account
    local svrinfo = account and account.svrinfo
    local needauthcity = svrinfo and svrinfo.needauthcity or nil
    if needauthcity and needauthcity.citycontrol == true and needauthcity.timelimit then
      local ForceAuth = 2
      local Auth = 1
      local AuthType = 2
      if needauthcity.Auth then
        Auth = needauthcity.Auth
      end
      if needauthcity.ForceAuth then
        ForceAuth = needauthcity.ForceAuth
      end
      if needauthcity.AuthType then
        AuthType = needauthcity.AuthType
      end
      if account.Account.AccountCreateTime >= needauthcity.timelimit.starttime and account.Account.AccountCreateTime <= needauthcity.timelimit.endtime then
        return {
          ApiID = 0,
          Name = "defalut",
          AntiAddiction = 1,
          Auth = Auth,
          ForceAuth = ForceAuth,
          AuthType = AuthType,
          AuthNum = math.huge
        }
      end
    end
    if account then
      return account:get_antiaddiction_def(apiid)
    end
    local ok, def = pcall(loadwwwcache, "res.antiaddiction")
    if ok and def then
      return def and apiid and def[apiid] or {
        ApiID = 0,
        Name = "defalut",
        AntiAddiction = 1,
        Auth = 1,
        ForceAuth = 2,
        AuthType = 2,
        AuthNum = math.huge
      }
    end
    return {
      ApiID = 0,
      Name = "defalut",
      AntiAddiction = 1,
      Auth = 1,
      ForceAuth = 2,
      AuthType = 2,
      AuthNum = math.huge
    }
  end,
  realname_hideall = function(self)
    if HideIdentityNameAuthFrame then
      HideIdentityNameAuthFrame()
    else
      local list = {
        "RealNameAuthFrame"
      }
      for i, v in ipairs(list) do
        local ui = getglobal(v)
        if ui and ui:IsShown() then
          ui:Hide()
        end
      end
    end
    if t_allFrame then
      for i, v in ipairs(t_allFrame) do
        local ui = getglobal(v)
        if ui and ui:IsShown() then
          ui:Hide()
        end
      end
    end
  end,
  realname_msgbox = function(self, msgname)
    self:realname_hideall()
    local Config = loadwwwcache("res.Config")
    local RealName = Config and Config.RealName
    local msg = string.gsub(RealName[msgname or "string3"], "%$([%w_]+)", {
      age = RealName.age,
      time = RealName.time
    })
    local code, btn = self:msgbox(msg, 29)
    if code == ErrorCode.OK and btn then
      if btn == "left" then
        if checkAndShowRealNameAuthFrame and IdentityNameAuthFrameIsShow then
          checkAndShowRealNameAuthFrame(0, false, function()
          end)
          while IdentityNameAuthFrameIsShow() do
            threadpool:wait(1)
          end
        elseif ShowIdentityNameAuthFrame and IdentityNameAuthFrameIsShow then
          local adsType = RealNameFunc and RealNameFunc.isShowIdentityNameAuth and RealNameFunc:isShowIdentityNameAuth(8)
          if adsType then
            ShowIdentityNameAuthFrame(nil, nil, nil, nil, nil, adsType)
          else
            ShowIdentityNameAuthFrame()
          end
          while IdentityNameAuthFrameIsShow() do
            threadpool:wait(1)
          end
        else
          local ui = getglobal("RealNameAuthFrame")
          if ui then
            ui:Show()
            while ui:IsShown() do
              threadpool:wait(1)
            end
          end
        end
      elseif GameExit then
        return GameExit()
      else
        return GetClientApp():GameExit()
      end
    end
  end,
  realname_quit = function(self, msgname)
    self:realname_hideall()
    local Config = loadwwwcache("res.Config")
    local RealName = Config and Config.RealName
    local msg = string.gsub(RealName[msgname or "string4"], "%$([%w_]+)", {
      age = RealName.age,
      time = RealName.time
    })
    local code, btn = self:msgbox(msg, 26)
    if code == ErrorCode.OK and btn == "center" then
      if GameExit then
        return GameExit()
      else
        return GetClientApp():GameExit()
      end
    end
  end,
  realname_later = function(self, msgname)
    self:realname_hideall()
    local Config = loadwwwcache("res.Config")
    local RealName = Config and Config.RealName
    local msg = string.gsub(RealName[msgname or "string3"], "%$([%w_]+)", {
      age = RealName.age,
      time = RealName.time
    })
    local code, btn = self:msgbox(msg, 30)
    if not (code == ErrorCode.OK and btn) or btn == "left" then
    elseif GameExit then
      return GameExit()
    else
      return GetClientApp():GameExit()
    end
  end,
  realname_loop = function(self)
    print("====== \232\191\155\229\133\165\228\184\187\230\184\184\230\136\143 =========")
    local Config = loadwwwcache("res.Config")
    local RealName = Config and Config.RealName
    local timeout1 = RealName.timeout1
    local timeout2 = RealName.timeout2
    local firsttime = true
    if not MessageBox then
      return
    end
    local starttime = threadpool:now()
    local time2wait = 0
    local isnewuser = false
    do
      local createtime = AccountManager:get_account_create_time()
      local now = threadpool:now()
      if now - createtime < 86400 then
        isnewuser = true
        time2wait = 300
      end
    end
    print("======= realname_loop ====== isnewuser : ", isnewuser, " time2wait : ")
    threadpool:wait(time2wait)
    do
      local t_type
      for i = 1, 100 do
        local name, value = debug.getupvalue(MessageBox, i)
        if name == "t_type" then
          t_type = value
          break
        end
      end
      if not t_type then
        return
      end
      if #t_type < 28 then
        return
      end
      t_type[29] = t_type[29] or {
        iconPath = "ui/mobile/ui2.png",
        uv = {
          x = 885,
          y = 449,
          w = 61,
          h = 61
        },
        leftNameId = 4836,
        rightNameId = 3862
      }
    end
    while true do
      local isswitchuser = threadpool:wait("account.switch", firsttime and 0 or 300) == ErrorCode.OK
      print("======= realname_loop ====== isnewuser : ", isnewuser, " time2wait : ", time2wait, " firsttime :", firsttime, " isswitchuser : ", isswitchuser)
      if isswitchuser then
        print("===== \229\136\135\230\141\162\229\184\144\229\143\183\228\186\134 =====")
        return
      end
      local intime, timeout = self:realname_check_in_limit_time()
      print("======= realname_loop ====== intime : ", intime, " timeout : ", timeout)
      if intime then
        if isnewuser then
          timeout = threadpool:now() - starttime
          if timeout < 0 then
            timeout = 0
          end
        end
        local code, info = self:realname_get_age()
        print("======= realname_loop ====== intime : ", intime, " timeout : ", timeout, " code:", code, "info:", info)
        if code == ErrorCode.OK and info then
          if isnewuser and info.status == "not_auth_yet" then
            print("======= realname_loop ====== intime : ", " \230\150\176\231\148\168\230\136\183 \230\156\170\232\174\164\232\175\129")
            if timeout1 <= timeout then
              self:realname_quit("string3")
            elseif timeout2 <= timeout then
              self:realname_msgbox("string2")
            else
              self:realname_msgbox("string2")
            end
          else
            print("======= realname_loop ====== intime : ", " \232\128\129\231\148\168\230\136\183 ")
            if info.status == "not_auth_yet" then
              if firsttime then
                print("======= realname_loop ====== intime : ", " \232\128\129\231\148\168\230\136\183 ", " \233\153\144\229\174\154\230\151\182\233\151\180\229\134\133\232\191\155\229\133\165\230\184\184\230\136\143 ")
                self:realname_quit("string1")
              else
                print("======= realname_loop ====== intime : ", " \232\128\129\231\148\168\230\136\183 ", " \233\157\158\233\153\144\229\174\154\230\151\182\233\151\180\229\134\133\232\191\155\229\133\165\230\184\184\230\136\143, \229\174\154\230\151\182\230\163\128\230\159\165,\230\163\128\230\159\165\229\136\176\232\191\155\229\133\165\233\153\144\229\174\154\230\151\182\233\151\180\228\186\134  ")
                if timeout1 <= timeout then
                  self:realname_quit("string3")
                elseif timeout2 <= timeout then
                  self:realname_msgbox("string4")
                else
                  self:realname_msgbox("string4")
                end
              end
            else
              if info.age < RealName.age then
                if firsttime then
                  self:realname_quit("string1")
                elseif timeout1 <= timeout then
                  self:realname_quit("string3")
                elseif timeout2 <= timeout then
                  self:realname_later("string3")
                else
                  self:realname_later("string3")
                end
              else
              end
            end
          end
        else
          print("\230\156\170\232\142\183\229\143\150\231\142\169\229\174\182\231\154\132\229\185\180\233\190\132\228\191\161\230\129\175")
        end
      end
      firsttime = false
    end
  end,
  check_vacation = function(self)
    local Vacation = loadwwwcache("res.Vacation")
    if not Vacation then
      return true
    end
    local date = os.date("*t", self.now)
    local today = string.format("%04d-%02d-%02d", date.year, date.month, date.day)
    return Vacation and Vacation[today] or false
  end,
  children_protect_quit = function(self, msg, timeout)
    self:realname_hideall()
    msg = msg or GetS(20502)
    _G.IgnoreEsc = true
    if MessageBox then
      MessageBox(4, msg, function(btn)
        if btn == "center" then
          _G.IgnoreEsc = false
          if GameExit then
            return GameExit()
          else
            return GetClientApp():GameExit()
          end
        end
      end)
    end
  end,
  children_protect = function(self)
    local ApiID = LuaInterface:getApiId()
    if 100 < ApiID and ApiID ~= 999 and ApiID ~= 299 then
      return
    end
    local printflag = _G.printflag or false
    local Uin = self.account and self.account.Uin or 0
    local firsttime = true
    local raise_unfrozen_msg = self:getcfg("raise_unfrozen_msg") or 0
    local raise_5_min_msg = false
    while true do
      local UinNow = self.account and self.account.Uin or 0
      if UinNow ~= Uin then
        return printflag and "children_protect : \229\136\135\230\141\162\229\184\144\229\143\183\228\186\134"
      end
      if not self:children_protect_check() then
        return printflag and print("\228\184\141\229\188\128\229\144\175\230\156\170\230\136\144\229\185\180\228\186\186\228\191\157\230\138\164")
      end
      local account = self.account
      if not account then
        return "children_protect : \229\184\144\229\143\183\230\149\176\230\141\174\230\152\175\231\169\186"
      end
      if account:children_check_frozen() then
        self:savecfg("raise_unfrozen_msg", 0)
        return self:children_protect_quit()
      end
      local adult = self:check_adult()
      if self:check_vacation() then
        return printflag and print(" children_protect : \232\138\130\229\129\135\230\151\165, \228\184\141\229\143\151\233\153\144\229\136\182 ")
      end
      local GameTime = account:children_gametime_get()
      if printflag then
        print(" \230\184\184\230\136\143\230\151\182\233\151\180 ", GameTime)
      end
      local GameTimeToday = self:statics_for_today_get("gametime")
      if GameTime > GameTimeToday and GameTime - GameTimeToday <= 300 and raise_5_min_msg == false then
        raise_5_min_msg = true
        if printflag then
          print("children_protect \228\187\138\229\164\169\231\154\132\230\184\184\230\136\143\230\151\182\233\151\180\229\137\169\228\189\153\228\184\141\232\182\1795\229\136\134\233\146\159\228\186\134 ")
        end
        self:realname_hideall()
        self:msgbox(GetS(20508))
      end
      if GameTime <= GameTimeToday then
        if printflag then
          print("children_protect \228\187\138\229\164\169\231\154\132\230\184\184\230\136\143\230\151\182\233\151\180\229\136\176\228\186\134")
        end
        return self:children_protect_quit(GetS(20501), 86400)
      end
      threadpool:wait(1)
      firsttime = false
    end
  end,
  check_stringid = function(self, stringid)
    local s = DefMgr and DefMgr.getStringDef and DefMgr:getStringDef(stringid)
    return type(s) == "string" and 0 < #s or false
  end,
  children_protect_check = function(self)
    local CltVersion = LuaInterface:getCltVersion()
    if CltVersion <= 7683 then
      return false, print("\231\137\136\230\156\172\229\143\183\232\191\135\228\189\142, \228\184\141\229\188\128\229\144\175\230\156\170\230\136\144\229\185\180\228\186\186\228\191\157\230\138\164")
    end
    local ApiID = LuaInterface:getApiId()
    if 100 < ApiID and ApiID ~= 999 and ApiID ~= 299 then
      return false, print("\230\181\183\229\164\150\231\137\136\230\156\172, \228\184\141\229\188\128\231\170\141\230\156\170\230\136\144\229\185\180\228\186\186\228\191\157\230\138\164")
    end
    if not (self:check_stringid(20502) and self:check_stringid(20503) and self:check_stringid(20501)) or not self:check_stringid(20508) then
      return false, print("\229\188\185\231\170\151\231\154\132\230\150\135\230\156\172\230\178\161\230\156\137\233\133\141\231\189\174, \228\184\141\229\188\128\229\144\175\230\156\170\230\136\144\229\185\180\228\186\186\228\191\157\230\138\164")
    end
    return true
  end,
  children_protect_loop = function(self)
    while true do
      if isInMainGame then
        break
      end
      threadpool:wait(0)
    end
    self.gametime = self.gametime or {}
    threadpool:work(function()
      local timeout = 60
      while true do
        local Uin = self.account and self.account.Uin or 0
        self.gametime[Uin] = (self.gametime[Uin] or 0) + timeout
        if self.account and self.account:children_gametime_hasset() then
          self:statics_for_today_dot("gametime", timeout)
        end
        threadpool:wait(timeout)
      end
    end)
    while true do
      self:children_protect()
      threadpool:wait(1)
    end
  end,
  update_SkinCostDef = function(self)
    local index = 1
    while true do
      if ns_version and ns_version.shop_config and true == ns_version.shop_config and ns_shop_config and ns_shop_config.skinList and AccountManager.skin_can_show then
        print(" get server")
        client_M.account_def.SkinCostDef = ns_shop_config.skinList
        local CltVersion = LuaInterface:getCltVersion()
        for _, v in pairs(client_M.account_def.SkinCostDef) do
          if type(v) == "table" then
            for ExpireTimeType, vv in pairs(v) do
              if type(vv) == "table" and vv.SkinID and vv.ExpireTimeType and CltVersion >= vv.CltVersion and 0 < ExpireTimeType then
                local def = DefMgr:getRoleSkinDef(vv.SkinID)
                if def then
                  if 6144 <= CltVersion then
                    local CostType = vv.CostType
                    if CostType and 0 < CostType then
                      def.MoneyType[vv.ExpireTimeType - 1] = CostType
                    end
                    if vv.ExpireTime == -1 then
                      def.UseDays[vv.ExpireTimeType - 1] = -1
                    else
                      def.UseDays[vv.ExpireTimeType - 1] = math.floor(vv.ExpireTime / 86400)
                    end
                    if 0 < vv.ItemID then
                      def.Price[vv.ExpireTimeType - 1] = vv.Num
                    else
                      def.Price[vv.ExpireTimeType - 1] = vv.Cost
                    end
                    if def.ItemID then
                      def.ItemID[vv.ExpireTimeType - 1] = vv.ItemID
                    end
                    def.LimitBeginTime = vv.SellBeginTime
                    def.LimitEndTime = vv.SellEndTime
                    def.OpenApiId = vv.ApiID
                    def.Tag = vv.Tag or 0
                    def.GifLogo = vv.GifLogo
                  else
                    if vv.ExpireTime == -1 then
                      def.UseDays[vv.ExpireTimeType - 1] = -1
                    else
                      def.UseDays[vv.ExpireTimeType - 1] = math.floor(vv.ExpireTime / 86400)
                    end
                    def.MoneyType[vv.ExpireTimeType - 1] = vv.ItemID
                    if 0 < vv.ItemID then
                      def.Price[vv.ExpireTimeType - 1] = vv.Num
                    else
                      def.Price[vv.ExpireTimeType - 1] = vv.Cost
                    end
                    def.LimitBeginTime = vv.SellBeginTime
                    def.LimitEndTime = vv.SellEndTime
                    def.OpenApiId = vv.ApiID
                    def.Tag = vv.Tag or 0
                  end
                end
              end
            end
          end
        end
        if GetInst("ShopDataManager") and GetInst("ShopDataManager").InitSkinDefs then
          GetInst("ShopDataManager"):InitSkinDefs()
        end
        print("ShopDataManager InitSkinDefs done")
        return true
      end
      threadpool:wait(15)
    end
  end,
  idcard_loop = function(self)
    while true do
      if isInMainGame and self.account and self.account.svrinfo then
        break
      end
      threadpool:wait(0)
    end
    threadpool:work(function()
      while true do
        if not IsOverseasVer() and not GetClientInfo():isEducationLiteGame() and AccountManager:isLogin() and ns_version and ns_version.LoginControl then
          local LoginControl = ns_version and ns_version.LoginControl
          local unRealname = LoginControl.unRealname or 0
          local day_begin = LoginControl.day_begin or -1
          local day_end = LoginControl.day_end or -1
          local needcheck = false
          local idCardInfo = AccountManager:idcard_info()
          if unRealname == 1 and not idCardInfo then
            needcheck = true
          elseif idCardInfo and idCardInfo.age and idCardInfo.age < 18 then
            needcheck = true
          end
          print("LoginControl=", LoginControl, " needcheck=", needcheck, "unRealname=", unRealname, "idCardInfo.age=", idCardInfo and idCardInfo.age or "nil")
          if needcheck and LoginControl and 0 < LoginControl.day_begin and 0 < LoginControl.day_end then
            local hour = tonumber(os.date("%H", os.time()))
            print("LoginControl=", LoginControl, " hour=", hour)
            if not (hour >= LoginControl.day_begin) or not (hour <= LoginControl.day_end) then
              _G.IgnoreEsc = true
              MessageBox(4, GetS(1332), function(btn)
                if btn == "center" then
                  _G.IgnoreEsc = false
                  if GameExit then
                    return GameExit()
                  else
                    return GetClientApp():GameExit()
                  end
                end
              end)
            end
          end
        end
        threadpool:wait(120)
      end
    end)
    threadpool:work(function()
      local Uin = self.account and self.account.Uin or 0
      while true do
        local UinNow = self.account and self.account.Uin or 0
        if Uin ~= UinNow then
          threadpool:notify("account.switch", ErrorCode.OK, Uin, UinNow)
          Uin = UinNow
        end
        threadpool:wait(1)
      end
    end)
    while true do
      self.online_start_time = self:getSvrTime()
      if self:realname_check_loop() then
        self:realname_loop()
      else
        while true do
          local code = threadpool:wait("account.switch", 3600)
          if code == ErrorCode.OK then
            if type(OnLoginAccountSvrSuccess) == "function" then
              OnLoginAccountSvrSuccess()
            end
            break
          end
        end
      end
      threadpool:wait(1)
    end
  end,
  chatpush_loop = function(self)
    local tick = 1
    local connecttime = 0
    local heartbeat = 0
    local heartbeatticknum = 5
    local heartbeatfailnum = 0
    local defaultlburl = ""
    print("chatpushconn.disable - wait 0")
    while true do
      local conn = self.conn
      if conn and conn.authed then
        break
      end
      threadpool:wait(0.05)
    end
    local env = utils.env
    if env == 1 then
      defaultlburl = "http://120.24.64.132:19601/"
    elseif env == 0 then
      defaultlburl = "http://chatpush.mini1.cn:19601/"
    elseif env == 2 then
      defaultlburl = "http://211.159.183.137:19601/"
    elseif 10 <= env then
      if get_version_ma_map_url then
        local fasturl = get_version_ma_map_url()
        if fasturl and fasturl ~= "" then
          local ip, port = fasturl:match("http://([^:]+):(%d+)")
          if ip and port then
            defaultlburl = string.format("http://%s:19601", ip)
          end
        end
      end
      if not defaultlburl or defaultlburl == "" then
        if env == 11 then
          defaultlburl = "http://shequ.miniworldplus.com:19090"
        elseif env == 10 then
          defaultlburl = "http://chatpush.miniworldgame.com:19601"
        end
      end
    end
    while true do
      local conn = self.conn
      if conn and conn.authed then
        break
      end
      threadpool:wait(0.5)
    end
    while true do
      local chatpushconn = container and container.chatpushconn
      if chatpushconn.valid then
        local Uin = AccountManager:getUin()
        if not chatpushconn.isopen then
          connecttime = connecttime + tick
          if 2 <= connecttime then
            connecttime = 0
            heartbeatticknum = 5
            heartbeatfailnum = 0
            local lburl = defaultlburl
            if ns_version.pushchat and ns_version.pushchat.pushlb and type(ns_version.pushchat.pushlb) == "string" then
              local pushlb = utils.split(ns_version.pushchat.pushlb, ",")
              if 0 < #pushlb then
                lburl = pushlb[math.random(#pushlb)]
              end
            end
            if lburl and lburl ~= "" and Uin then
              chatpushconn:connect(Uin, lburl)
            else
              print("chatpushconn get lburl error")
            end
          end
        else
          heartbeat = heartbeat + tick
          if 5 <= heartbeat then
            heartbeat = 0
            print("chatpush_loop.isopen ", Uin)
            chatpushconn:heartbeat()
          end
        end
      else
        print("chatpushconn.disable - wait 1")
        while true do
          if self.conn and self.conn.authed and self.account and self.account.svrinfo then
            break
          end
          threadpool:wait(0.1)
        end
        local Uin = AccountManager:getUin()
        print("chatpushconn.disable - start ", Uin)
        chatpushconn:start()
        if not chatpushconn.isopen then
          print("not chatpushconn.isopen " .. Uin)
          local lburl = defaultlburl
          if ns_version.pushchat and ns_version.pushchat.pushlb and type(ns_version.pushchat.pushlb) == "string" then
            local pushlb = utils.split(ns_version.pushchat.pushlb, ",")
            if 0 < #pushlb then
              lburl = pushlb[math.random(#pushlb)]
            end
          end
          if lburl and lburl ~= "" then
            chatpushconn:connect(Uin, lburl)
          else
            print("chatpushconn get lburl error")
          end
        else
          print("chatpushconn.isopen " .. Uin)
        end
      end
      threadpool:wait(tick)
    end
  end,
  device_multi_online_loop = function(self)
    local version_base_ = GetClientInfo():clientVersionFromStr("0.53.5")
    local version_now_ = GetClientInfo():GetClientVersion()
    if version_base_ <= version_now_ then
      while true do
        local account = self.account
        local svrinfo = account and account.svrinfo
        if svrinfo and svrinfo.multi_device_flag then
          svrinfo.multi_device_flag = false
          if ShowVerifyBox then
            ShowVerifyBox()
          end
        end
        threadpool:wait(10)
      end
    end
  end,
  minicoin_use_limit = function(self)
    local account = self.account
    local env = utils.env or 0
    local info = account:get_idcard_info()
    local url
    local limit = false
    local svrinfo = account and account.svrinfo
    local city = svrinfo and svrinfo.city
    if env == 1 then
      url = "http://120.24.64.132:8087/miniw/profile?act=tourist_isminicoin&CreateTime=%d&uin=%d&city=%s&json=1&apiids=%d"
    elseif env == 0 then
      url = "http://139.199.1.78:8087/miniw/profile?act=tourist_isminicoin&CreateTime=%d&uin=%d&city=%s&json=1&apiids=%d"
    end
    if city and city ~= "" and url and not info then
      local Sec = self.now
      local apiid = LuaInterface and LuaInterface.getApiId and LuaInterface:getApiId() or 0
      local query = string.format(url, account.Account.AccountCreateTime, account.Uin or 0, city, apiid)
      local seq = gen_gid()
      ns_http.func.rpc_string_raw(query, function(ret)
        threadpool:notify(seq, ErrorCode.OK, ret)
      end, nil, 2)
      local code, msg = threadpool:wait(seq, timeout)
      print("minicoin_use_limit code=", code, " msg=", msg, " city=", city)
      if code == ErrorCode.OK and msg and type(msg) == "string" then
        local ok, ret_msg = pcall(JSON.decode, JSON, msg)
        print("ret_msg=", ret_msg)
        if ok and type(ret_msg) == "table" and ret_msg.ret and ret_msg.ret == 0 and ret_msg.data and ret_msg.data.limit == 1 then
          limit = true
        end
      end
    end
    print("minicoin_rm limit=", limit)
    if limit then
      return ErrorCode.ACCOUNT_VISITOR_CANT_USE_MINICOIN
    end
    return ErrorCode.OK
  end,
  idcard_auth = function(self, idcard_number, name, idcard_type, popupscene, manualConfig)
    idcard_type = idcard_type or 1
    local def = self:get_antiaddiction_def()
    if not def then
      return ErrorCode.PRECHECK_CFG_NOT_FOUND
    end
    local info = self:idcard_info()
    if info and info.id == idcard_number and info.name == name and self:realname_state() == 1 then
      return ErrorCode.OK, info.age
    end
    local Uin = self.account and self.account.Uin or 0
    local statics = self:load_from_file("statics_" .. Uin) or {}
    if def and (def.AuthType == 2 or def.AuthType == "2") then
      local count = self:statics_for_today_get("idcard.auth")
      if count and 5 <= count then
        return ErrorCode.PRECHECK_IDCARD_AUTH_REACH_MAX_PER_USER
      end
    end
    
    local function convertCertTo18Num(certCode)
      local tmpCertCode = tostring(certCode)
      if string.len(certCode) == 15 then
        local factor = {
          7,
          9,
          10,
          5,
          8,
          4,
          2,
          1,
          6,
          3,
          7,
          9,
          10,
          5,
          8,
          4,
          2
        }
        local code = {
          "1",
          "0",
          "X",
          "9",
          "8",
          "7",
          "6",
          "5",
          "4",
          "3",
          "2"
        }
        local preCert = string.format("%s19%s", string.sub(tmpCertCode, 1, 6), string.sub(tmpCertCode, 7, 15))
        local num = 0
        for i = 1, 17 do
          num = num + tonumber(string.sub(preCert, i, i)) * factor[i]
        end
        local endCh = code[math.mod(num, 11) + 1]
        tmpCertCode = preCert .. endCh
      end
      return tmpCertCode
    end
    
    idcard_number = convertCertTo18Num(idcard_number)
    local code
    code = self:remote_call("baseinfo", "idcard_auth_country", idcard_number, name, LuaInterface:getApiId(), idcard_type, {popupscene = popupscene, manualConfig = manualConfig})
    if def and (def.AuthType == 2 or def.AuthType == "2") then
      self:statics_for_today_dot("idcard.auth")
    end
    if code == ErrorCode.OK then
      local info = self:idcard_info()
      if ns_version.opennewauth == 1 then
        self:data_update()
      end
      self:policy_limit_login_check_log()
      return code, info and info.age or 0
    elseif code == ErrorCode.PRECHECK_IDCARD_AUTHED_OK then
      self:data_update()
      local info = self:idcard_info()
      self:policy_limit_login_check_log()
      return ErrorCode.OK, info and info.age or 0
    else
      return code
    end
  end,
  get_idcard_auth_count_for_today = function(self)
    local left = 5 - (self:statics_for_today_get("idcard.auth") or 0)
    if left <= 0 then
      left = 0
    end
    return left
  end,
  idcard_info = function(self)
    local account = self.account
    return account and account:get_idcard_info()
  end,
  check_adult = function(self)
    local account = self.account
    local info = account and account:get_idcard_info()
    return type(info) == "table" and type(info.age) == "number" and info.age >= 18 or false
  end,
  get_time_since_online = function(self)
    local account = self.account
    local Uin = account and account.Uin or 0
    local time = self.gametime and self.gametime[Uin] or 0
    return time
  end,
  get_time_since_offline = function(self)
    local account = self.account
    local svrinfo = account and account.svrinfo
    local time = svrinfo and svrinfo.offline_ts and self:getSvrTime() - svrinfo.offline_ts or 0
    if time <= 0 then
      time = 0
    end
    return time
  end,
  get_skincostdef = function(self)
    return client_M.account_def.SkinCostDef
  end,
  skin_can_show = function(self, SkinID)
    local CltVersion = LuaInterface:getCltVersion()
    if CltVersion < 13578 and 114 == SkinID then
      return false
    end
    local account = self.account
    if account and account:skin_has(SkinID) then
      return true
    end
    local previous_def
    local server_SkinCostDef = client_M.account_def.SkinCostDef
    local previous_def_list = server_SkinCostDef and server_SkinCostDef[SkinID] or client_M.account_def.SkinCostDef
    if previous_def_list then
      for k, v in pairs(previous_def_list) do
        if type(v) == "table" and v.SkinID == SkinID then
          previous_def = v
          break
        end
      end
    end
    local BeginTime = type(previous_def) == "table" and type(previous_def.BeginTime) == "number" and previous_def.BeginTime or 0
    local EndTime = type(previous_def) == "table" and type(previous_def.EndTime) == "number" and previous_def.EndTime or math.huge
    local now = self.now
    if BeginTime > now or EndTime < now then
      return false
    end
    local env = utils.env
    local def = self:get_skincostdef()
    if not def or not def[SkinID] then
      return true
    end
    local cfg = def[SkinID]
    do
      local flag = true
      for k, v in pairs(cfg) do
        if type(k) == "number" and type(v) == "table" and v.OpenService then
          local OpenService = tostring(v.OpenService)
          if OpenService == "" then
            print(" OpenService \230\156\170\233\133\141\231\189\174 SkinID = ", SkinID)
            flag = false
            break
          else
            local l = utils.split(OpenService, ",")
            if type(l) == "table" then
              local ok = false
              for ii, vv in ipairs(l) do
                if tostring(env) == tostring(vv) then
                  ok = true
                  break
                end
              end
              if ok == false then
                flag = false
                break
              end
            else
              flag = false
              print("OpenService \229\136\135\229\136\134\229\144\142\228\184\141\230\152\175\228\184\170\230\149\176\231\187\132 ", OpenService, " SkinID ", SkinID)
            end
          end
        end
      end
      if flag == false then
        print(" OpenService \230\178\161\230\156\137\233\133\141\231\189\174\229\188\128\229\143\145 ")
        return false
      end
    end
    if not cfg.CloseEnv then
      for k, v in pairs(cfg) do
        if type(v) == "table" then
          local CloseEnv = v.CloseEnv
          if CloseEnv and CloseEnv == (env or 0) then
            return false
          end
        end
      end
    end
    if not cfg.CloseEnv or cfg.CloseEnv == -1 then
      return true
    end
    local env = utils.env
    if env == cfg.CloseEnv then
      return false
    end
    return true
  end,
  skin_has = function(self, SkinID)
    local account = self.account
    return SkinID and account and account:skin_has(SkinID) or false
  end,
  baseinfo_check = function(self, Uin, queryinfo)
    if type(Uin) == "number" and 0 < Uin and Uin <= client_M.__UINT32__ and type(queryinfo) == "table" then
      local code, ok = self:remote_call("baseinfo", "other_baseinfo_check", Uin, queryinfo)
      return ErrorCode.OK == code and ok == "ok" or false
    else
      return false
    end
  end,
  other_baseinfo = function(self, Uin)
    local account = self.account
    if not account then
      return ErrorCode.FAILED
    end
    if Uin == account.Uin then
      return ErrorCode.OK, account.baseinfo
    end
    return self:remote_call("baseinfo", "other_baseinfo", Uin)
  end,
  update_openid = function(self, openid)
    return self:remote_call("baseinfo", "update_baseinfo", {
      extra = {openid = openid}
    })
  end,
  wegame_loop = function(self)
    local ApiID = LuaInterface:getApiId()
    if ApiID ~= 102 then
      return
    end
    while true do
      local conn = self.conn
      if conn and conn.authed then
        break
      end
      threadpool:wait(1)
    end
    while GetClientInfo().getWeGameQueryOrderString and GetClientInfo().getWeGameFinishOrderString and GetClientInfo().getWeGamePayformentResult and GetClientInfo().WeGamePayComplete do
      if GetClientInfo():getWeGamePayformentResult() == true then
        local queryString = GetClientInfo():getWeGameQueryOrderString()
        local finishString = GetClientInfo():getWeGameFinishOrderString()
        if queryString and finishString and queryString ~= "" and finishString ~= "" then
          local code = AccountManager:wegame_order_finish(queryString, finishString)
          if code == ErrorCode.OK then
            GetClientInfo():WeGamePayComplete()
          end
        end
      end
      threadpool:wait(1)
    end
  end,
  wegame_order_new = function(self, openstring)
    if SdkManager:check_realname_auth() == false then
      return
    end
    self.cluster.shopsvr.wegame_order_new(openstring)
  end,
  wegame_order_finish = function(self, query_string, finish_string)
    return self:remote_call("shopsvr", "wegame_order_finish", query_string, finish_string)
  end,
  steam_loop = function(self)
    local ApiID = LuaInterface:getApiId()
    if ApiID ~= 402 then
      return
    end
    while true do
      local conn = self.conn
      if conn and conn.authed then
        break
      end
      threadpool:wait(1)
    end
    while GetClientInfo().getSteamQueryOrderString and GetClientInfo().getSteamFinishOrderString and GetClientInfo().SteamAuthorizeResult and GetClientInfo().SteamPayComplete do
      if GetClientInfo():SteamAuthorizeResult() == true then
        local queryString = GetClientInfo():getSteamQueryOrderString()
        local finishString = GetClientInfo():getSteamFinishOrderString()
        if queryString and finishString and queryString ~= "" and finishString ~= "" then
          for i = 1, 3 do
            local code = AccountManager:steam_order_finish(queryString, finishString)
            print("steam_order_finish ret ", code)
            if code == ErrorCode.OK then
              break
            end
            threadpool:wait(1)
          end
          GetClientInfo():SteamPayComplete()
        end
      end
      threadpool:wait(1)
    end
  end,
  steam_order_new = function(self, openstring)
    if SdkManager:check_realname_auth() == false then
      return false
    end
    local apiId = GetClientInfo():getApiId()
    if apiId == 47 then
      return false
    end
    local code = self:remote_call("shopsvr", "steam_order_new", openstring)
    print("steam_order_new ret ", code)
    return code == ErrorCode.OK
  end,
  steam_order_finish = function(self, query_string, finish_string)
    return self:remote_call("shopsvr", "steam_order_finish", query_string, finish_string)
  end,
  get_token_for_app = function(self)
    local conn = self.conn
    local account = self.account
    if account and conn and conn.sign and #conn.sign > 10 then
      return JSON:encode({
        Uin = account.Uin,
        sign = conn.sign,
        code = ErrorCode[ErrorCode.OK],
        token = conn.token
      })
    else
      return JSON:encode({
        code = ErrorCode[conn and conn.errorcode or ErrorCode.FAILED]
      })
    end
  end,
  get_outer_ip_and_delay = function(self)
    local conn = self.conn
    return conn and conn.other and conn.other[1] and conn.other[1].ip or "0.0.0.0", conn and conn.delay or 0
  end,
  on_network_status_calllback = function(self, tbl)
    self.cluster.baseinfo.network_report(tbl)
  end,
  get_country_code = function(self)
    local conn = self.conn
    return conn and conn.other and conn.other[1] and conn.other[1].country or ""
  end,
  mobileqq_notify = function(self, b, msg)
    self.cluster.baseinfo.mobileqq_notify(b, msg)
  end,
  mobileqq_msglist = function(self)
    local code, list = self:remote_call("baseinfo", "mobileqq_msglist")
    if code == ErrorCode.LEVELDB_NO_SUCH_DATA then
      return ErrorCode.OK, {}
    else
      return code, list
    end
  end,
  request_ai_recommend_skin_list = function(self, uuid, key)
    local account = self.account
    if not account then
      return {-1000, "Failed!!!!"}
    end
    return self:remote_call("shopsvr", "ai_recommend_skin_list", account.Uin, uuid, key)
  end,
  mobileqq_delmsg = function(self, key)
    return self:remote_call("baseinfo", "mobileqq_delmsg", key)
  end,
  mobileqq_vip_info = function(self, openid)
    local code, info = self:remote_call("baseinfo", "mobileqq_vip_info", openid)
    if code == ErrorCode.OK and info and info.vip then
      local data = JSON:decode(info.vip.data)
      if data and data.msg_time then
        local msg_time = tonumber(data.msg_time)
        local ts = self.now
        if ts - msg_time <= 300 then
          return true
        else
          return false
        end
      else
        return false
      end
    else
      return false
    end
  end,
  statics_loop = function(self)
    while statisticsGameEvent do
      threadpool:wait(60)
      local account = self.account
      statisticsGameEvent(8009, "%d", 60, "%d", account and account.IsBinding and 1 or 0)
      if StatisticsTools and StatisticsTools.send then
        StatisticsTools:send(true, false)
      else
        GetClientInfo():sendStatistics(true, false)
      end
      print("statics_loop ", 8009, "%d", 60, "%d", account and account.IsBinding and 1 or 0)
    end
  end,
  bind_facebook = function(self, facebook_id, facebook_token, facebook_nickname, baseParam)
    print("xxxxxxxxxxxxx bind_facebook xxxxxxxxxxx ", facebook_id, facebook_token)
    if baseParam then
      baseParam.id = facebook_id
      baseParam.token = facebook_token
      baseParam.nickname = facebook_nickname
    else
      baseParam = {
        id = facebook_id,
        token = facebook_token,
        nickname = facebook_nickname
      }
    end
    return self:remote_call("baseinfo", "bind_facebook", baseParam)
  end,
  check_facebook_login = function(self)
    return false
  end,
  get_active_days = function(self)
    local account = self.account
    local leveldb = account and account.leveldb
    local today = leveldb and leveldb.today
    return today and today.num or 0
  end,
  itemlist_can_add = function(self, list)
    local account = self.account
    return account and account:itemlist_can_add(list) or false
  end,
  is_iteminfo_full = function(self)
    local account = self.account
    return account and account:is_iteminfo_full()
  end,
  item_reclaim_onestep = function(self)
    return self:remote_call("shopsvr", "item_reclaim_onestep")
  end,
  get_item_reclaim_onestep_value = function(self)
    local account = self.account
    return account and account:get_item_reclaim_onestep_value()
  end,
  get_item_reclaim_onestep_list = function(self)
    local account = self.account
    local list = account and account:get_item_reclaim_onestep_list()
    local n = #list
    for i = n, 1, -1 do
      if list[i][2] <= 0 then
        table.remove(list, i)
      end
    end
    return list
  end,
  get_network_delay = function(self)
    local conn = self.conn
    return conn and conn.delay or 0
  end,
  avatar_skin_buy = function(self, Uin, ModelID)
    return self.cluster.avatar.skin_buy(Uin, ModelID)
  end,
  avatar_skin_buy_list = function(self, list)
    return self.cluster.avatar.skin_buy_list(list)
  end,
  avatar_skin_info_page = function(self, Part, Min, Max)
    return self.cluster.avatar.skin_info_page(Part, Min, Max)
  end,
  avatar_skin_cfg_page = function(self, Part, Min, Max)
    return self.cluster.avatar.skin_cfg_page(Part, Min, Max)
  end,
  avatar_seat_unlock = function(self, seatid)
    return self.cluster.avatar.seat_unlock(seatid)
  end,
  avatar_seat_info = function(self, seatid)
    local code, seatDef = self.cluster.avatar.seat_info(seatid)
    if seatDef then
      for k, v in pairs(seatDef.skin or {}) do
        if v.skin and v.skin.ModelID == 679 then
          seatDef.skin[k].skin.Data = nil
          break
        end
      end
    end
    return code, seatDef
  end,
  avatar_other_seat_info = function(self, Uin, seatid)
    local ret = {
      self.cluster.avatar.other_seat_info(Uin, seatid)
    }
    return unpack(ret)
  end,
  avatar_seat_save = function(self, seatid, info)
    return self.cluster.avatar.seat_save(seatid, info)
  end,
  avatar_seat_reset = function(self, seatid)
    return self.cluster.avatar.seat_reset(seatid)
  end,
  avatar_wear_save = function(self, seatid)
    print("avatar_wear_save", seatid)
    local ret = self:remote_call("shopsvr", "avatar_wear_save", seatid)
    return ret
  end,
  avatar_seat_wear_get = function(self)
    local account = self.account
    if not account then
      return -1
    end
    return self:remote_call("shopsvr", "avatar_wear_get")
  end,
  avatar_seat_list = function(self)
    local account = self.account
    if not account then
      return ErrorCode.FAILED
    end
    local list = account:avatar_seat_list()
    for i = #list, 0, -1 do
      self.cluster.avatar.seat_info(list[i])
    end
    if list and 0 < #list then
      return ErrorCode.OK, list
    end
    local code = self:remote_call("shopsvr", "avatar_seat_init")
    if code ~= ErrorCode.OK then
      return code
    end
    return ErrorCode.OK, account:avatar_seat_list()
  end,
  avatar_free_seat_list = function(self)
    local account = self.account
    if not account then
      return ErrorCode.FAILED
    end
    local list = account:avatar_free_seat_list()
    if list and 0 < #list then
      return ErrorCode.OK, list
    end
    local code = self:remote_call("shopsvr", "avatar_seat_init")
    if code ~= ErrorCode.OK then
      return code
    end
    return ErrorCode.OK, account:avatar_free_seat_list()
  end,
  avatar_seat_current = function(self)
    local account = self.account
    if not account then
      return 0
    end
    local seatid = account:avatar_seat_current()
    if not seatid then
      return 0
    end
    return tonumber(seatid)
  end,
  avatar_seat_count_info = function(self)
    local code, ret = self:remote_call("shopsvr", "avatar_seat_count_info")
    return ret
  end,
  avatar_seat_takeoff = function(self)
    return self:remote_call("shopsvr", "avatar_seat_takeoff")
  end,
  avatar_seat_use = function(self, seatid)
    return self:remote_call("shopsvr", "avatar_seat_use", seatid)
  end,
  avatar_current_wear_set = function(self, scale, skins, texture)
    print("avatar_current_wear_set", scale, skins, table.tostring(texture))
    return self:remote_call("shopsvr", "avatar_wear_set", scale, skins, texture)
  end,
  avatar_wear_takeoff = function(self)
    return self:remote_call("shopsvr", "avatar_wear_takeoff")
  end,
  avatar_seat_cfg = function(self, seatid)
    local AvatarSeat = loadwwwcache("res.AvatarSeat")
    if seatid then
      return AvatarSeat and AvatarSeat[tonumber(seatid)] or nil
    else
      return AvatarSeat
    end
  end,
  avatar_default_cfg_list = function(self)
    local account = self.account
    local leveldb = account and account.leveldb
    return leveldb and leveldb.avatar and leveldb.avatar.default or nil
  end,
  avatar_official_skin_cfg_list = function(self)
    if self.cluster.avatar.official_skin_cfg_list then
      local code, list = self.cluster.avatar.official_skin_cfg_list()
      if code == ErrorCode.OK then
        return list
      else
        return {}
      end
    else
      return {}
    end
  end,
  avatar_skin_info_list = function(self, cfglist)
    local ret = {
      self.cluster.avatar.skin_info_list(cfglist)
    }
    return unpack(ret)
  end,
  avatar_skin_count = function(self)
    if self.cluster.avatar.avatar_skin_count then
      local code, count = self.cluster.avatar.avatar_skin_count()
      if code == ErrorCode.OK then
        return count
      end
    end
    return 0
  end,
  avatar_had_list = function(self)
    if self.cluster.avatar.avatar_had_list then
      local code, list = self.cluster.avatar.avatar_had_list()
      if code == ErrorCode.OK then
        return list
      end
    end
    return {}
  end,
  avatar_shopsvr_ad_info_by_business = function(self)
    print("avatar_shopsvr_ad_info_by_business start")
    local code, ret2, ret3 = self:remote_call("shopsvr", "ad_info_by_business", {business = "avatar"})
    print("avatar_shopsvr_ad_info_by_business record ", code, ret2, ret3)
    return code, ret2
  end,
  avatar_shopsvr_ad_finish_by_business = function(self, set_id, list_id, ModelID, ad_id)
    print("avatar_shopsvr_ad_finish_by_business start")
    local call_param = {
      business = "avatar",
      set_id = set_id,
      list_id = list_id,
      avt_id = ModelID,
      ad_id = ad_id
    }
    local code, retInfo = self:remote_call("shopsvr", "ad_finish_by_business", call_param)
    print("avatar_shopsvr_ad_finish_by_business record ", code, retInfo)
    return code, retInfo
  end,
  avatar_wish_list = function(self)
    local account = self.account
    return table.clone(account:avatar_wish_list())
  end,
  avatar_wish_add = function(self, id)
    return self.cluster.avatar.wish_add(id)
  end,
  avatar_wish_rm = function(self, id)
    return self.cluster.avatar.wish_rm(id)
  end,
  write_off = function(self, info)
    local account = self.account
    if not account then
      return ErrorCode.FAILED
    end
    local Uin = account.Uin
    if not Uin then
      return ErrorCode.FAILED
    end
    local code = self:remote_call("baseinfo", "write_off", info)
    if code == ErrorCode.OK then
      account:setuin(0)
      account:OnAccountDirty()
      local conn = self.conn
      conn:close()
      local chatpushconn = self.chatpushconn
      chatpushconn:close()
    end
    return code
  end,
  check_written_off = function(self)
    local account = self.account
    return account and account:check_written_off() or false
  end,
  order_loop = function(self)
    while true do
      pcall(function()
        local account = self.account
        local order_info = account and account.order_info
        local order = order_info and order_info.order
        local OrderID = order and order.OrderID
        local OrderTime = order and order.OrderTime
        local order_notify_params = order_info and order_info.notify_params
        local now = self.now
        if type(OrderID) == "number" and type(OrderTime) == "number" and 60 <= now - OrderTime then
          if type(order_notify_params) == "table" then
            local code = self:remote_call("shopsvr", "order_notify", unpack(order_notify_params))
            if code == ErrorCode.OK or code == ErrorCode.PRECHECK_ORDER_CANCEL or code == ErrorCode.PAY_VERIFY_FAILED then
              account.order_info = nil
              return print("check order, notify order code = ", code)
            end
          end
          local code = self:remote_call("shopsvr", "order_check", OrderID)
          if code == ErrorCode.OK or code == ErrorCode.PRECHECK_ORDER_CANCEL or code == ErrorCode.PAY_VERIFY_FAILED then
            account.order_info = nil
            return print("check order code = ", code)
          end
          if 300 < now - OrderTime then
            account.order_info = nil
            return print("check order timeout ", now - OrderTime, " OrderID", OrderID)
          end
        end
      end)
      threadpool:wait(30)
    end
  end,
  get_account_history_list = function(self)
    local map = {}
    local history = self:load_from_file("history")
    if not history then
      local all_accounts_json = GetClientInfo():getAllAccountInfos()
      if all_accounts_json then
        local json = JSON:decode(all_accounts_json)
        if json and type(json) == "table" then
          history = {}
          for i, v in ipairs(json) do
            if type(v) == "string" then
              local data = JSON:decode(v)
              table.insert(history, data.data)
            end
          end
          self:save_to_file("history", history)
        end
      end
    end
    if type(history) == "table" then
      for i, v in ipairs(history) do
        local Uin = type(v) == "table" and v.Uin
        if Uin then
          map[Uin] = map[Uin] or delegate(function()
            local PasswdLength = v.Passwd and #v.Passwd or 0
            local t = {
              Uin = Uin,
              Order = i,
              PasswdLength = PasswdLength
            }
            local local_data = self:load_from_file("account_" .. Uin)
            local RoleInfo = local_data and local_data.mysql and local_data.mysql.Account and local_data.mysql.Account.RoleInfo
            t.NickName = RoleInfo and RoleInfo.NickName or ""
            return t
          end)
        end
      end
    end
    local list = {}
    for k, v in pairs(map) do
      table.insert(list, v)
    end
    table.sort(list, function(a, b)
      return a.Order > b.Order
    end)
    for i, v in ipairs(list) do
      v.Order = nil
    end
    return list
  end,
  switch_account_by_history = function(self, Uin, Passwd)
    local history = self:load_from_file("history")
    Passwd = Passwd or delegate(function()
      if type(history) == "table" then
        local n = #history
        for i = n, 1, -1 do
          local v = history[i]
          if type(v) == "table" and v.Uin == Uin then
            return v.Passwd
          end
        end
      end
    end)
    if type(Passwd) == "string" then
      return self:setAccountPasswd(tostring(Uin), Passwd)
    end
    if type(history) == "table" then
      local n = #history
      for i = n, 1, -1 do
        local v = history[i]
        if type(v) == "table" and v.Uin == Uin and v.question then
          return self:question_login(Uin, v.question[1], v.question[2], true)
        end
      end
    end
    if type(history) == "table" then
      local n = #history
      for i = n, 1, -1 do
        local v = history[i]
        if type(v) == "table" and v.Uin == Uin and v.authinfo then
          return self:switchAccountByAuthInfo(v.authinfo)
        end
      end
    end
    return false, ErrorCode.ACCOUNT_PASSWD_NOT_OK
  end,
  get_account_list = function(self)
    local map = {}
    do
      local history = self:load_from_file("history")
      if type(history) == "table" then
        for i, v in ipairs(history) do
          local Uin = type(v) == "table" and v.Uin
          if Uin then
            map[Uin] = true
          end
        end
      end
    end
    do
      local current = self:load_from_file("current")
      local Uin = current and current.Uin
      if type(Uin) == "number" and 1000 < Uin then
        map[Uin] = true
      end
    end
    do
      local account = self.account
      local Uin = account and account.Uin
      if type(Uin) == "number" and 1000 < Uin then
        map[Uin] = true
      end
    end
    local list = {}
    for k, v in pairs(map) do
      table.insert(list, k)
    end
    return list
  end,
  get_user_birthday = function(self)
    local env = utils.env
    if env ~= 1 and env < 10 then
      return {year = 1980, month = 1}
    end
    local account = self.account
    local person = account and account.leveldb and account.leveldb.encrypt and account.leveldb.encrypt.person
    return person and {
      year = person.year,
      month = person.month
    } or nil
  end,
  check_older_than_13 = function(self)
    local env = utils.env or 0
    if env ~= 1 and env < 10 then
      return true
    end
    local limit = ns_version and ns_version.hw_age or 13
    local birthday = self:get_user_birthday()
    if birthday then
      local year = birthday.year
      local month = birthday.month
      local now = self.now
      local date = os.date("*t", now)
      return date.year * 12 + date.month - (year * 12 + month) >= limit * 12
    else
      return false
    end
  end,
  set_user_birthday = function(self, birthday)
    local env = utils.env
    if env ~= 1 and env < 10 then
      return ErrorCode.OK
    end
    local account = self.account
    if account then
      print("set_user_birthday ", birthday)
      if type(birthday) == "table" and type(birthday.year) == "number" and type(birthday.month) == "number" then
        account.birthday = birthday
      else
        print("birthday \230\160\188\229\188\143\228\184\141\229\175\185")
      end
      return self:data_update(true)
    end
    return ErrorCode.FAILED
  end,
  dev_mapstore_get_itemlist = function(self, Uin, MapID, Force)
    assert(Uin == tonumber(MapID) % client_M.__UINT32__)
    return self.cluster.developer.mapstore_get_itemlist(Uin, tostring(MapID), Force)
  end,
  dev_mapstore_set_item_info = function(self, Uin, MapID, Info)
    assert(Uin == tonumber(MapID) % client_M.__UINT32__)
    return self.cluster.developer.mapstore_set_iteminfo(Uin, tostring(MapID), Info)
  end,
  dev_mapstore_set_iteminfo_list = function(self, Uin, MapID, List)
    assert(Uin == tonumber(MapID) % client_M.__UINT32__)
    local ret = {
      self.cluster.developer.mapstore_set_iteminfo_list(Uin, tostring(MapID), List)
    }
    if ret[1] ~= ErrorCode.OK then
      self:show_errormsg(ret[1])
    end
    return unpack(ret)
  end,
  dev_mapstore_rm_iteminfo = function(self, Uin, MapID, ItemID)
    assert(Uin == tonumber(MapID) % client_M.__UINT32__)
    return self.cluster.developer.mapstore_rm_iteminfo(Uin, tostring(MapID), ItemID)
  end,
  dev_mapstore_rm_iteminfo_list = function(self, Uin, MapID, ItemIDList)
    assert(Uin == tonumber(MapID) % client_M.__UINT32__)
    local ret = {
      self.cluster.developer.mapstore_rm_iteminfo_list(Uin, tostring(MapID), ItemIDList)
    }
    if ret[1] ~= ErrorCode.OK then
      self:show_errormsg(ret[1])
    end
    return unpack(ret)
  end,
  dev_mapstore_get_itemgroup_list = function(self, Uin, MapID, Force)
    assert(Uin == tonumber(MapID) % client_M.__UINT32__)
    return self.cluster.developer.mapstore_get_itemgroup_list(Uin, tostring(MapID), Force)
  end,
  dev_mapstore_add_itemgroup = function(self, Uin, MapID, Info)
    assert(Uin == tonumber(MapID) % client_M.__UINT32__)
    return self.cluster.developer.mapstore_add_itemgroup(Uin, tostring(MapID), Info)
  end,
  dev_mapstore_set_itemgroup_list = function(self, Uin, MapID, List)
    assert(Uin == tonumber(MapID) % math.pow(2, 32))
    local ret = {
      self.cluster.developer.mapstore_set_itemgroup_list(Uin, tostring(MapID), List)
    }
    if ret[1] ~= ErrorCode.OK then
      self:show_errormsg(ret[1])
    end
    return unpack(ret)
  end,
  dev_mapstore_rm_itemgroup = function(self, Uin, MapID, ItemGroupID)
    assert(Uin == tonumber(MapID) % math.pow(2, 32))
    return self.cluster.developer.mapstore_rm_itemgroup(Uin, tostring(MapID), ItemGroupID)
  end,
  dev_mapstore_rm_itemgroup_list = function(self, Uin, MapID, ItemGroupList)
    assert(Uin == tonumber(MapID) % math.pow(2, 32))
    local ret = {
      self.cluster.developer.mapstore_rm_itemgroup_list(Uin, tostring(MapID), ItemGroupList)
    }
    if ret[1] ~= ErrorCode.OK then
      self:show_errormsg(ret[1])
    end
    return unpack(ret)
  end,
  dev_mapstore_check_locked = function(self, Uin, MapID, force)
    return self.cluster.developer.mapstore_check_locked(Uin, MapID, force)
  end,
  dev_mapbag_get_itemlist = function(self, AuthorUin, MapID, Force)
    return self.cluster.developer.mapbag_get_itemlist(AuthorUin, tostring(MapID), Force)
  end,
  dev_mapbag_buy_item = function(self, HostUin, AuthorUin, MapID, ItemID, ItemNum, RoomID, extend_data)
    local code, other = self.cluster.developer.mapbag_buy_item(HostUin, AuthorUin, tostring(MapID), ItemID, ItemNum, RoomID, extend_data)
    if code == ErrorCode.DEV_MAPSTORE_CHEST_LEVEL_NOT_ENOUGH then
    end
    return code
  end,
  dev_mapbag_ad_add_item_by_order = function(self, order_id)
    local code = self.cluster.developer.mapbag_dev_ad_add_item_by_order(order_id)
    return code
  end,
  dev_mapbag_ad_buy_item_order = function(self, HostUin, AuthorUin, MapID, ItemID, ItemNum, ItemDesc, AD_PosID, RoomID, extend_data)
    local code, other = self.cluster.developer.mapbag_dev_ad_buy_item_order(HostUin, AuthorUin, tostring(MapID), ItemID, ItemNum, ItemDesc, AD_PosID, RoomID, extend_data)
    if code == ErrorCode.DEV_MAPSTORE_CHEST_LEVEL_NOT_ENOUGH then
    end
    return code, other
  end,
  dev_mapbag_dev_ad_buy_item = function(self, HostUin, AuthorUin, MapID, ItemID, ItemNum, ItemDesc, AD_PosID, RoomID, extend_data)
    local code, other = self.cluster.developer.mapbag_dev_ad_buy_item(HostUin, AuthorUin, tostring(MapID), ItemID, ItemNum, ItemDesc, AD_PosID, RoomID, extend_data)
    if code == ErrorCode.DEV_MAPSTORE_CHEST_LEVEL_NOT_ENOUGH then
    end
    return code
  end,
  dev_mapbag_dev_adpoint_buy_item = function(self, HostUin, AuthorUin, MapID, ItemID, ItemNum, ItemDesc, RoomID, extend_data)
    local code, other = self.cluster.developer.mapbag_dev_adpoint_buy_item(HostUin, AuthorUin, tostring(MapID), ItemID, ItemNum, ItemDesc, RoomID, extend_data)
    if code == ErrorCode.DEV_MAPSTORE_CHEST_LEVEL_NOT_ENOUGH then
    end
    return code
  end,
  dev_mapbag_consume_item = function(self, HostUin, AuthorUin, MapID, ItemID, ItemNum)
    return self.cluster.developer.mapbag_consume_item(HostUin, AuthorUin, tostring(MapID), ItemID, ItemNum)
  end,
  dev_developer_info = function(self, Uin)
    print("dev_developer_infodev_developer_info")
    if self.query_developer_flag then
      return ErrorCode.PRECHECK_SLOWDOWN_PLEASE
    end
    self.query_developer_flag = true
    local ret = {
      self.cluster.developer.developer_info(Uin)
    }
    print("dev_developer_info ret=", ret)
    self.query_developer_flag = false
    return unpack(ret)
  end,
  realname_check_loop = function(self)
    local ApiID = LuaInterface:getApiId()
    local CltVersion = LuaInterface:getCltVersion()
    local env = utils.env
    do
      local Config = loadwwwcache("res.Config")
      local RealName = Config and Config.RealName
      if not RealName then
        return false
      end
      local closeenv = RealName.closeenv
      closeenv = tostring(closeenv)
      if closeenv ~= "" and closeenv ~= "nil" then
        local l = utils.split(closeenv, ",")
        for i, v in ipairs(l) do
          if tostring(env) == v then
            print(" \229\189\147\229\137\141\231\142\175\229\162\131\228\184\141\229\188\128\229\144\175realname_loop env = ", env, " ", v)
            return false
          end
        end
      end
      if env == 1 then
        local in_whitelist = false
        do
          local current = container and container:load_from_file("current")
          local Uin = current and current.Uin or 0
          if Uin and 1000 < Uin then
            local uinlist = RealName.uinlist
            uinlist = tostring(uinlist)
            if uinlist ~= "" and uinlist ~= "nil" then
              local l = utils.split(uinlist, ",")
              for i, v in ipairs(l) do
                if tostring(Uin) == v then
                  print("\229\145\189\228\184\173\228\186\134uin\231\153\189\229\144\141\229\141\149")
                  in_whitelist = true
                  break
                end
              end
            end
          end
        end
        if in_whitelist == false then
          return false
        end
      end
    end
    if env == 1 and ApiID == 999 then
      return true
    end
    if 100 <= ApiID then
      return false
    end
    if CltVersion <= 7683 then
      return false
    end
    return true
  end,
  realname_check_in_limit_time = function(self)
    local Config = loadwwwcache("res.Config")
    local RealName = Config and Config.RealName
    if not RealName then
      return false
    end
    local in_time = false
    local timeout = 0
    do
      local now = threadpool:now()
      local date = os.date("*t", now)
      local hour = date.hour
      local min = date.min
      local timelist = RealName.timelist
      for i, v in ipairs(timelist) do
        if hour * 60 + min >= v[1] and hour * 60 + min <= v[2] then
          in_time = true
          timeout = (hour * 60 + min - v[1]) * 60
          break
        end
      end
    end
    if in_time == false then
      return false
    end
    return true, timeout
  end,
  realname_check_age = function(self)
    local Config = loadwwwcache("res.Config")
    local RealName = Config and Config.RealName
    if not RealName then
      return ErrorCode.OK, "no_such_cfg"
    end
    local account = self.account
    local leveldb = account and account.leveldb
    if not leveldb then
      local current = container:load_from_file("current")
      local Uin = current and current.Uin
      if type(Uin) ~= "number" or Uin < 1000 then
        return ErrorCode.OK, "no_local_data"
      end
      local local_data = container:load_from_file("account_" .. Uin)
      leveldb = local_data and local_data.leveldb
    end
    local idcard_info = leveldb and leveldb.idcard
    local age = 0
    if self:realname_state() == 1 then
      age = idcard_info.age or 0
      if age >= RealName.age then
        return ErrorCode.OK, "age_ok"
      else
        return ErrorCode.FAILED, "age_nok"
      end
    else
      return ErrorCode.FAILED, "not_auth_yet"
    end
    return ErrorCode.OK, "ok"
  end,
  realname_get_age = function(self)
    local account = self.account
    local leveldb = account and account.leveldb
    local Uin = account and account.Uin
    if not leveldb then
      local current = container:load_from_file("current")
      Uin = current and current.Uin
      if type(Uin) ~= "number" or Uin < 1000 then
        return ErrorCode.FAILED
      end
      local local_data = container:load_from_file("account_" .. Uin)
      leveldb = local_data and local_data.leveldb
    end
    if type(Uin) ~= "number" or Uin < 1000 then
      return ErrorCode.FAILED
    end
    local idcard_info = leveldb and leveldb.idcard
    local age = 0
    local countryauthpi = 0
    local birthday = ""
    if self:realname_state() == 1 then
      if idcard_info.age then
        age = idcard_info.age
        countryauthpi = idcard_info.countryauthpi or 0
        birthday = idcard_info.birth
      elseif idcard_info.channelauth and idcard_info.channelauth.isauth == 1 then
        age = idcard_info.channelauth.age
      end
      return ErrorCode.OK, {
        Uin = Uin,
        age = age,
        status = "authed",
        countryauthpi = countryauthpi,
        birthday = birthday
      }
    else
      return ErrorCode.OK, {
        Uin = Uin,
        status = "not_auth_yet"
      }
    end
    return ErrorCode.FAILED
  end,
  realname_state = function(self)
    local account = self.account
    local leveldb = account and account.leveldb
    local idcard_info = leveldb and leveldb.idcard
    local ApiID = LuaInterface:getApiId()
    local version = LuaInterface:getCltVersion()
    if 66817 <= version and ns_version and ns_version.limit_rule_login_open and 1 == ns_version.limit_rule_login_open and ns_version.limit_rule_login and ns_version.limit_rule_login.limit_rule and ns_version.limit_rule_login.limit_rule.apiid_no and AccountManager:isLogin() then
      local apiid_no = ns_version.limit_rule_login.limit_rule.apiid_no
      for i = 1, #apiid_no do
        if apiid_no[i] == ApiID then
          local authState = idcard_info and idcard_info.channelauth
          if authState and authState.isauth == 1 then
            return 1
          end
        end
      end
    end
    if ns_version.opennewauth == 1 then
      local authState = leveldb and leveldb.countryauthstatus
      local pi = idcard_info and idcard_info.countryauthpi or nil
      if pi and string.len(pi) == 38 then
        return 1
      elseif pi and pi == "authing" or authState == 1 then
        return 3
      elseif pi and pi == "authfail" or authState == 2 then
        return 2
      elseif type(idcard_info) == "table" and type(idcard_info.authed) == "table" and idcard_info.authed["1"] and idcard_info.authed["1"] == "ok" and idcard_info.authed["2"] and idcard_info.authed["2"] == "ok" then
        return 1
      else
        return 0
      end
    elseif type(idcard_info) == "table" and type(idcard_info.authed) == "table" and (idcard_info.authed["1"] and idcard_info.authed["1"] == "ok" or idcard_info.authed["2"] and idcard_info.authed["2"] == "ok") then
      return 1
    else
      return 0
    end
  end,
  ar_cdkey = function(self, cdkey)
    local code, cdkeytype, list = self:remote_call("shopsvr", "ar_cdkey", cdkey)
    if code == ErrorCode.OK then
      local ret = {}
      local result = self:ctxpop("cdkey.result")
      if result then
        ret.itemlist = result
      end
      do
        local skinlist = self:ctxpop("cdkey.skinlist")
        if skinlist then
          ret.skinlist = skinlist
        end
      end
      print("ar_cdkey code:", code, " ret:", ret)
      return code, ret
    else
      print("ar_cdkey code:", code)
      return code
    end
  end,
  can_water = function(self, Uin)
    local account = self.account
    if not account then
      return false
    end
    if not Uin or Uin == account.Uin then
      return account:precheck("water_self") == ErrorCode.OK
    else
      return account:precheck("water_other", Uin) == ErrorCode.OK
    end
  end,
  can_bug = function(self, Uin)
    local account = self.account
    if not account then
      return false
    end
    if not Uin or Uin == account.Uin then
      return false
    else
      return account:precheck("bug_other", Uin) == ErrorCode.OK
    end
  end,
  getloginsafeverify = function(self)
    if self.account and self.account.leveldb and self.account.leveldb.isloginsafeverify then
      return self.account.leveldb.isloginsafeverify
    end
    return false
  end,
  get_uploadmap_flag = function(self)
    local DeviceID = GetClientInfo():getDeviceID() or "cantget"
    if self.account and self.account.leveldb and self.account.leveldb.uploadmap_sms then
      for k, v in pairs(self.account.leveldb.uploadmap_sms) do
        if v.DeviceID == DeviceID and threadpool:now() - v.time < 15552000 then
          return false
        end
      end
    end
    return true
  end,
  setloginsafeverify = function(self, state)
    return self:remote_call("baseinfo", "set_loginsafeverify", state)
  end,
  setDeviceID = function(self, DeviceID)
    if self.account then
      return self:remote_call("baseinfo", "set_DeviceID", DeviceID)
    end
  end,
  set_guest = function(self, flag)
    return self:remote_call("baseinfo", "set_guest", flag)
  end,
  bindopenid = function(self, type, openid)
    return self:remote_call("baseinfo", "bindopenid", type, openid)
  end,
  unbindopenid = function(self, uin, type, openid)
    return self:remote_call("baseinfo", "unbindopenid", uin, type, openid)
  end,
  isbindopenid = function(self, type)
    if false == AccountManager:isLogin() then
      return false
    end
    local openid = self.account and self.account.leveldb and self.account.leveldb.openid
    if openid and openid[type] and 0 < #openid[type] then
      return true
    end
    return false
  end,
  is_bind_qq = function(self)
    local current = AccountManager:load_from_file("current")
    if current.authinfo and current.authinfo.openid_type and "qq" == current.authinfo.openid_type then
      return true
    end
    return false
  end,
  is_bind_wechat = function(self)
    local current = AccountManager:load_from_file("current")
    if current.authinfo and current.authinfo.openid_type and "wechat" == current.authinfo.openid_type then
      return true
    end
    return false
  end,
  bind_unionid = function(self, info)
    local account = self.account
    local Uin = account.Uin
    local conn = self.conn
    if not info.code and not info.access_token then
      return ErrorCode.FAILED, "is no code or access_token"
    end
    info.uin = Uin
    info.bind = 1
    info.token = conn.token
    local ret = self:http_login("login", "bind_openid", info)
    if ret and ret.code == 0 then
      self:data_update(true)
      ret.code = "OK"
    end
    return ret
  end,
  unbind_unionid = function(self, info)
    local account = self.account
    local Uin = account.Uin
    if not info.code and not info.access_token then
      return ErrorCode.FAILED, "is no code or access_token"
    end
    info.uin = Uin
    info.bind = 0
    local conn = self.conn
    info.token = conn.token
    local ret = self:http_login("login", "bind_openid", info)
    if ret and ret.code == 0 then
      self:data_update(true)
      ret.code = "OK"
    end
    return ret
  end,
  unionid_login = function(self, info, switch)
    local first_login
    local ret = {}
    if info and info.appid then
      ret = self:http_login("login", "openid_login", info)
      if ret and ret.code == "OK" then
        container:save_to_file("current", {
          Uin = ret.baseinfo.Uin,
          authinfo = ret.authinfo
        })
        if ret.baseinfo.RoleInfo.NickName and "" == ret.baseinfo.RoleInfo.NickName then
          first_login = "first_login"
        end
        local history = self:load_from_file("history")
        if history then
          table.insert(history, {
            Uin = ret.baseinfo.Uin,
            authinfo = ret.authinfo
          })
          self:save_to_file("history", history)
        else
          history = {}
          table.insert(history, {
            Uin = ret.baseinfo.Uin,
            authinfo = ret.authinfo
          })
          self:save_to_file("history", history)
        end
      else
        return false, ret and ret.msg, ret and ret.code
      end
    else
      local current = self:load_from_file("current")
      local Uin = current and current.Uin
      local token = current and current.authinfo and current.authinfo.token
      local appid = current and current.authinfo and current.authinfo.appid
      if not Uin and not token and not appid then
        return false, ret.msg, ret.code
      end
      local info_token = {
        appid = appid,
        token = token,
        source = 3
      }
      ret = self:http_login("login", "openid_login", info_token)
      if ret and ret.code == "OK" then
        container:save_to_file("current", {
          Uin = ret.baseinfo.Uin,
          authinfo = ret.authinfo
        })
        if ret.baseinfo.RoleInfo.NickName and "" == ret.baseinfo.RoleInfo.NickName then
          first_login = "first_login"
        end
        local history = self:load_from_file("history")
        local history = self:load_from_file("history")
        if history then
          table.insert(history, {
            Uin = ret.baseinfo.Uin,
            authinfo = ret.authinfo
          })
          self:save_to_file("history", history)
        else
          history = {}
          table.insert(history, {
            Uin = ret.baseinfo.Uin,
            authinfo = ret.authinfo
          })
          self:save_to_file("history", history)
        end
      else
        return false, ret and ret.msg, ret and ret.code
      end
    end
    local enter_ret = ErrorCode.FAILED
    if switch then
      enter_ret = self:switchAccountByAuthInfo_reg(ret.authinfo, first_login)
    else
      enter_ret = self:requestEnterGameWithAuthInfo(ret.authinfo)
    end
    if ErrorCode.OK == enter_ret then
      enter_ret = true
      self.account:flush()
      if ReportMgr and ReportMgr.setLoginType then
        ReportMgr:setLoginType(tostring(ret.authinfo and ret.authinfo.openid_type))
      end
    else
      if ReportMgr and ReportMgr.setLoginType then
        ReportMgr:setLoginType("")
      end
      return false, "\232\191\155\229\133\165\230\184\184\230\136\143\229\164\177\232\180\165", enter_ret
    end
    return enter_ret, first_login
  end,
  unionid_reg_bind_login = function(self, info, switch)
    local ret = self:http_login("login", "reg_bind_login", info)
    if ret and ret.code == "OK" then
      container:save_to_file("current", {
        Uin = ret.baseinfo.Uin,
        authinfo = ret.authinfo
      })
    else
      return false, ret.msg
    end
    local enter_ret = ErrorCode.FAILED
    local first_login
    ret.authinfo.isnewuser = true
    if switch then
      enter_ret = self:switchAccountByAuthInfo_reg(ret.authinfo, true)
    else
      enter_ret = self:requestEnterGameWithAuthInfo(ret.authinfo)
    end
    if ErrorCode.OK == enter_ret then
      enter_ret = true
      first_login = "first_login"
      self.account:flush()
    else
      enter_ret = false
    end
    return enter_ret, first_login
  end,
  unionid_bind_login = function(self, info, switch)
    local ret = self:http_login("login", "openid_bind_login", info)
    if ret and ret.code == "OK" then
      container:save_to_file("current", {
        Uin = ret.baseinfo.Uin,
        authinfo = ret.authinfo
      })
    else
      return false, ret.msg
    end
    local enter_ret = ErrorCode.FAILED
    if switch then
      enter_ret = self:switchAccountByAuthInfo_reg(ret.authinfo)
    else
      enter_ret = self:requestEnterGameWithAuthInfo(ret.authinfo)
    end
    if ErrorCode.OK == enter_ret then
      enter_ret = true
      self.account:flush()
    else
      return false, "\232\191\155\229\133\165\230\184\184\230\136\143\229\164\177\232\180\165"
    end
    return enter_ret
  end,
  unionid_reg_bind_login_kuaishou = function(self, info, switch)
    print("unionid_reg_bind_login_kuaishou", ret)
    local ret = self:http_login("login", "reg_bind_login_kuaishou", info)
    if ret then
      if ret.code == "OK" then
        container:save_to_file("current", {
          Uin = ret.baseinfo.Uin,
          authinfo = ret.authinfo
        })
      else
        return false, ret.msg
      end
    else
      return false
    end
    local enter_ret = ErrorCode.FAILED
    local first_login
    ret.authinfo.isnewuser = true
    if switch then
      enter_ret = self:switchAccountByAuthInfo_reg(ret.authinfo, true)
    else
      enter_ret = self:requestEnterGameWithAuthInfo(ret.authinfo)
    end
    if ErrorCode.OK == enter_ret then
      enter_ret = true
      first_login = "first_login"
      self.account:flush()
    else
      enter_ret = false
    end
    return enter_ret, first_login
  end,
  unionid_bind_login_kuaishou = function(self, info, switch)
    local ret = self:http_login("login", "openid_bind_login_kuaishou", info)
    print("unionid_bind_login_kuaishou", ret)
    if ret then
      if ret.code == "OK" then
        container:save_to_file("current", {
          Uin = ret.baseinfo.Uin,
          authinfo = ret.authinfo
        })
      else
        return false, ret.msg
      end
    else
      return false
    end
    local enter_ret = ErrorCode.FAILED
    if switch then
      enter_ret = self:switchAccountByAuthInfo_reg(ret.authinfo)
    else
      enter_ret = self:requestEnterGameWithAuthInfo(ret.authinfo)
    end
    if ErrorCode.OK == enter_ret then
      enter_ret = true
      self.account:flush()
    else
      return false, "\232\191\155\229\133\165\230\184\184\230\136\143\229\164\177\232\180\165"
    end
    return enter_ret
  end,
  unionid_login_kuaishou = function(self, info, switch)
    local first_login
    local ret = {}
    local selfswitch = false
    if switch then
      local current = self:load_from_file("current")
      local Uin = current and current.Uin
      local authinfo = current and current.authinfo
      if info and info.Uin and Uin and Uin == info.Uin and authinfo then
        selfswitch = true
      end
    end
    if not selfswitch then
      ret = self:http_login("login", "openid_login_kuaishou", info)
      print("unionid_login_kuaishou", ret)
      if ret then
        if ret.code == "OK" then
          container:save_to_file("current", {
            Uin = ret.baseinfo.Uin,
            authinfo = ret.authinfo
          })
          if ret.baseinfo.RoleInfo.NickName and "" == ret.baseinfo.RoleInfo.NickName then
            first_login = "first_login"
          end
          local history = self:load_from_file("history")
          if history then
            table.insert(history, {
              Uin = ret.baseinfo.Uin,
              authinfo = ret.authinfo
            })
            self:save_to_file("history", history)
          else
            history = {}
            table.insert(history, {
              Uin = ret.baseinfo.Uin,
              authinfo = ret.authinfo
            })
            self:save_to_file("history", history)
          end
        else
          return false, ret and ret.msg, ret and ret.code
        end
      else
        return false
      end
    else
      local current = self:load_from_file("current")
      ret.authinfo = current.authinfo
    end
    local enter_ret = ErrorCode.FAILED
    if switch then
      enter_ret = self:switchAccountByAuthInfo_reg(ret.authinfo, first_login)
    else
      enter_ret = self:requestEnterGameWithAuthInfo(ret.authinfo)
    end
    if ErrorCode.OK == enter_ret then
      enter_ret = true
      self.account:flush()
      if ReportMgr and ReportMgr.setLoginType then
        ReportMgr:setLoginType(tostring(ret.authinfo and ret.authinfo.openid_type))
      end
    else
      if ReportMgr and ReportMgr.setLoginType then
        ReportMgr:setLoginType("")
      end
      return false, "\232\191\155\229\133\165\230\184\184\230\136\143\229\164\177\232\180\165", enter_ret
    end
    return enter_ret, first_login
  end,
  bind_unionid_kuaishou = function(self, info)
    local account = self.account
    local Uin = account.Uin
    if not info.game_id and not info.game_token then
      return {
        code = ErrorCode.FAILED,
        msg = "is no game_id or game_token"
      }
    end
    info.uin = Uin
    info.bind = 1
    local ret = self:http_login("login", "bind_openid_kuaishou", info)
    print("bind_unionid_kuaishou", ret)
    if ret and ret.code == 0 then
      self:data_update(true)
    end
    return ret
  end,
  loadSingleRoleInfo = function(self, roleinfo)
    if roleinfo and self.account and self.account.Account then
      local leveldb = self.account.leveldb
      local RoleSkinID = leveldb.RoleSkinID or RoleInfo.SkinID or 0
      roleinfo.SkinID = RoleSkinID
      self.account.Account.RoleInfo = roleinfo
    end
  end,
  unionid_bind_login_dycloud = function(self, info)
    local ret = self:http_login_post("login", "unionid_bind_login_dycloud", info)
    print("unionid_bind_login_dycloud", ret)
    if ret then
      if ret.code == "OK" then
        container:save_to_file("current", {
          Uin = ret.baseinfo.Uin,
          authinfo = ret.authinfo
        })
      else
        return false, ret.msg
      end
    else
      return false
    end
    local enter_ret = ErrorCode.FAILED
    if switch then
      enter_ret = self:switchAccountByAuthInfo_reg(ret.authinfo)
    else
      enter_ret = self:requestEnterGameWithAuthInfo(ret.authinfo)
    end
    if ErrorCode.OK == enter_ret then
      enter_ret = true
      self.account:flush()
    else
      return false, "\232\191\155\229\133\165\230\184\184\230\136\143\229\164\177\232\180\165"
    end
    return enter_ret
  end,
  personal_show_buy_seat = function(self, seat)
    if self.account then
      return self:remote_call("baseinfo", "personal_show_buy_seat", seat)
    end
  end,
  personal_show_set = function(self, seat, type, infos)
    if self.account then
      return self:remote_call("baseinfo", "personal_show_set", seat, type, infos)
    end
  end,
  query_personal_show_list = function(self)
    local account = self.account
    return account:personal_show_get_all()
  end,
  other_query_personal_show_list = function(self, Uin)
    local account = self.account
    if not account then
      return ErrorCode.FAILED
    end
    if Uin == account.Uin then
      return ErrorCode.OK, account.leveldb.personalShowSeats
    end
    return self:remote_call("baseinfo", "other_query_personal_show_list", Uin)
  end,
  get_week_day = function(self, wday)
    if wday then
      if 7 == wday then
        return 6
      elseif 6 == wday then
        return 5
      elseif 5 == wday then
        return 4
      elseif 4 == wday then
        return 3
      elseif 3 == wday then
        return 2
      elseif 2 == wday then
        return 1
      elseif 1 == wday then
        return 7
      end
    end
    return 0
  end,
  realname_check_login = function(self)
    while true do
      local netstate = GetClientInfo():getNetworkState() or 1
      if netstate == 1 then
        local ApiID = LuaInterface:getApiId()
        if ns_version and ns_version.limit_rule_login_open and 1 == ns_version.limit_rule_login_open and ns_version.limit_rule_login and ns_version.limit_rule_login.limit_rule and ns_version.limit_rule_login.limit_rule.apiid_no and true == realname_auth then
          local apiid_no = ns_version.limit_rule_login.limit_rule.apiid_no
          for i = 1, #apiid_no do
            if apiid_no[i] == ApiID then
              return
            end
          end
        end
        local code, info = self:realname_get_age()
        if code == ErrorCode.OK and info and info.status == "not_auth_yet" and self.conn.authed == true then
          local adsType = RealNameFunc and RealNameFunc.isShowIdentityNameAuth and RealNameFunc:isShowIdentityNameAuth(8)
          if adsType then
            if ShowIdentityNameAuthFrame then
              ShowIdentityNameAuthFrame(nil, nil, nil, nil, nil, adsType)
            end
          elseif ShowIdentityNameAuthFrame then
            ShowIdentityNameAuthFrame()
          end
        end
      end
      threadpool:wait(10)
    end
  end,
  oplog_login_check = function(self, is_realname_conf, is_realname_pass)
    local url = "http://tj3.mini1.cn/miniworld"
    local env = utils.env or 0
    if env == 1 then
      url = "http://120.24.64.132:8080/miniworld"
    end
    local account = self.account
    local code, info = self:realname_get_age()
    local age = 0
    local realname_auth = 0
    local birthday = ""
    if code == ErrorCode.OK and info then
      if info.status == "authed" then
        age = info.age or 0
        realname_auth = 1
        birthday = info.birthday
      elseif info.status == "not_auth_yet" then
      end
    end
    local is_adult = 0
    if 18 <= age then
      is_adult = 1
    end
    local json3 = {
      [1] = {
        log = "login_check",
        uin = self.Uin,
        apiid = account and account.Account and account.Account.ApiID or 0,
        cltapiid = LuaInterface:getApiId(),
        cltversion = LuaInterface:getCltVersion(),
        country = type(gFunc_getCountry) == "function" and gFunc_getCountry() or "null",
        language = get_game_lang and get_game_lang() or 0,
        ip = self:get_outer_ip_and_delay(),
        ts = self.now,
        device_id = GetClientInfo():getDeviceID(),
        is_channel_realname_pass = 0,
        channel_isrealname = 0,
        channel_age = 0,
        is_realname_conf = is_realname_conf or 0,
        is_realname_pass = is_realname_pass or 0,
        countryauthpi = info and info.countryauthpi or 0,
        is_real_neme = realname_auth,
        birthday = birthday,
        is_adult = is_adult,
        age = age,
        id = 66000,
        env = env
      }
    }
    local data = "json3=" .. table2json(json3)
    ns_http.func.rpc_do_http_post(url, nil, nil, data)
  end,
  oplog_login_check_connect = function(self, uin, msg)
  end,
  oplog_login_error = function(self, uin, fun, error, msg)
  end,
  oplog_login_error_version = function(self, uin, fun, error, msg)
  end,
  disconnect_check_login = function(self)
    local Disconnect_net_num = 0
    local Disconn_net_num = 0
    
    local function checkLogout()
      if LoginService and LoginService:UseLoginV2() and LoginService:GetLoginStatus() ~= LoginService.LoginStatus.Login then
        return
      end
      if not IsStandAloneMode() then
        local accountSocketIsOpen = self.conn:isSocketOpen()
        local netstate = GetClientInfo() and GetClientInfo().getNetworkState and GetClientInfo():getNetworkState() or 1
        if netstate == 0 and not accountSocketIsOpen then
          Disconnect_net_num = Disconnect_net_num + 1
          if 3 <= Disconnect_net_num then
            local conn = self.conn
            conn:close()
            if ShowGameTipsWithoutFilter then
              ShowGameTipsWithoutFilter(GetS(35206))
            end
            threadpool:wait(5)
            if g_returnToLoginFrame_Logout then
              g_returnToLoginFrame_Logout()
            end
          end
        else
          Disconnect_net_num = 0
        end
        if ns_version and ns_version.disconnect_check and true == ns_version.disconnect_check then
          local conn = self.conn
          print("disconnect_check_login check", Disconn_net_num, conn.authed)
          if not conn.authed then
            print("disconnect_check_login", Disconn_net_num)
            Disconn_net_num = Disconn_net_num + 1
            if 3 <= Disconn_net_num then
              threadpool:wait(5)
              if g_returnToLoginFrame_Logout then
                g_returnToLoginFrame_Logout()
                return
              else
                GetInst("UIManager"):Close("AccountGameMode")
                MessageBox(14, tips)
              end
            end
          else
            Disconn_net_num = 0
          end
        end
      end
    end
    
    while true do
      checkLogout()
      threadpool:wait(10)
    end
  end,
  account_websocket_keep_connent = function(self)
    local checkReconnentDelay = 1
    while true do
      local conn = self.conn
      if not conn.isopen and not conn.connectting and conn.isSocketDeadClosed and conn:isSocketDeadClosed() then
        conn:connect()
        if not conn.login_common_param then
          local common_param
          if g_generateCommonParamForServer then
            local scene_info = {
              scene_id = "",
              card_id = "",
              comp_id = "",
              event_code = "",
              cid_type = "",
              cid = ""
            }
            common_param = g_generateCommonParamForServer(scene_info, "", "user")
            common_param.reconnect = 1
            common_param.is_login = 0
          end
          conn.login_common_param = common_param
        end
        local code = conn:heartbeat(true)
        print("netstate account_websocket_keep_connent code=", code)
        if code == ErrorCode.TIMEOUT then
          print(pcall(function()
            conn.authed = false
            conn:closesocket()
            conn:connect()
            if not conn.login_common_param then
              conn.login_common_param = common_param
            end
            conn:heartbeat(true)
          end))
        end
      end
      threadpool:wait(checkReconnentDelay)
    end
  end,
  online_report_loop = function(self)
    local space_time = 60
    while true do
      threadpool:wait(space_time)
      print("online_report_loop", self.conn.authed)
      if self.account then
        self:remote_call("baseinfo", "online_report", space_time)
      end
    end
  end,
  version_check_login = function(self)
    local env = utils.env or 0
    if 10 <= env then
      return true
    elseif LoginForceRealNameIns and LoginForceRealNameIns.PreSetAuthInfo then
      LoginForceRealNameIns:PreSetAuthInfo()
    end
    self.is_real_login = false
    local ApiID = LuaInterface:getApiId()
    local version = LuaInterface:getCltVersion() or 66561
    local loginflag = false
    local tips_msg = "\231\137\136\230\156\172\232\191\135\228\189\142\239\188\140\232\175\183\229\137\141\229\190\128\229\186\148\231\148\168\229\149\134\229\186\151\229\141\135\231\186\167\232\135\179\230\156\128\230\150\176\231\137\136\230\156\172"
    local wait_time = 0
    while not ns_version or not ns_version.limit_rule_login_open do
      if true then
        if WWW_file_version and wait_time == 0 then
          WWW_file_version()
        end
        if 2 < wait_time then
          if not ns_version then
            local error_report = "ns_version is null"
            self:oplog_login_error(uin, "version_check_login", error_report)
          else
            local file_name_, download_ = getLuaConfigFileInfo("version")
            local md5_ = ns_data.cf_md5s.version
            local error_report = "ns_version limit_rule_login_open is null file_name_:" .. file_name_ .. " download_:" .. download_ .. "ns_data:" .. md5_
            if not ifNetworkStateOK() then
              error_report = error_report .. " net state false"
            elseif gFunc_isStdioFileExist(download_) then
              local check_md5_ = string.sub(gFunc_getSmallFileMd5(download_, ns_http.sec), 1, #md5_)
              if check_md5_ == md5_ then
                error_report = error_report .. " find md5"
              elseif 0 < #md5_ and ns_data.cf_md5s and ns_data.cf_md5s.cdn then
                local function cb_func_(ret_)
                  if ret_ then
                    error_report = error_report .. " cdn success"
                  else
                    error_report = error_report .. " cdn failed"
                  end
                end
                
                local cdn_url = ns_data.cf_md5s.cdn .. md5_
                ns_http.func.private_cb_downloadLuaConfig(cdn_url, download_, md5_, cb_func_)
                error_report = error_report .. " diff md5 down cdn" .. cdn_url
              else
                error_report = error_report .. " diff md5 down url"
              end
            elseif 0 < #md5_ and ns_data.cf_md5s and ns_data.cf_md5s.cdn then
              error_report = error_report .. " down cdn"
            else
              error_report = error_report .. " down url"
            end
            local prefix = StdioRoot .. "iworld.cfg"
            local iworld
            local ff = io.open(prefix, "r")
            local DnsCacheinfo = ""
            if ff then
              iworld = ff:read("*a")
              ff:close()
              local pos1 = string.find(iworld, "DnsCache", 1)
              local pos2 = string.find(iworld, "/DnsCache", 1)
              if pos1 and pos2 then
                DnsCacheinfo = " DnsCache: " .. string.sub(iworld, pos1, pos2)
              end
            end
            error_report = error_report .. "iworld:" .. DnsCacheinfo
            local socket1 = require("socket")
            
            function getAdd(hostname)
              local ip, resolved = socket1.dns.toip(hostname)
              local ListTab = {}
              for k, v in ipairs(resolved.ip) do
                table.insert(ListTab, v)
              end
              return ListTab
            end
            
            error_report = error_report .. "openroom.mini1.cn:" .. table.tostring(getAdd("openroom.mini1.cn"))
            error_report = error_report .. "wskacchm.mini1.cn:" .. table.tostring(getAdd("wskacchm.mini1.cn"))
            error_report = error_report .. "baidu.com:" .. table.tostring(getAdd("baidu.com"))
            error_report = error_report .. "shequ.mini1.cn:" .. table.tostring(getAdd("shequ.mini1.cn"))
            error_report = error_report .. "cdn-operate2.mini1.cn:" .. table.tostring(getAdd("cdn-operate2.mini1.cn"))
            error_report = error_report .. "getNetworkState:" .. GetClientInfo():getNetworkState() or ""
            self:oplog_login_error_version(uin, "version_check_login", error_report)
          end
          tips_msg = "\229\189\147\229\137\141DNS\228\184\141\229\143\175\231\148\168\239\188\140\232\175\183\229\136\135\230\141\162\231\189\145\231\187\156\230\136\150\231\168\141\229\144\142\233\135\141\232\175\149"
          MessageBox(4, tips_msg)
          return loginflag
        end
        tips_msg = "\230\173\163\229\156\168\230\155\180\230\150\176\230\156\141\229\138\161\229\153\168\233\133\141\231\189\174,\232\175\183\231\168\141\229\144\142."
        ShowGameTips(tips_msg)
        wait_time = wait_time + 1
        threadpool:wait(5)
      else
        break
      end
    end
    if ns_version and ns_version.limit_rule_login_open and 1 == ns_version.limit_rule_login_open then
      if ns_version.limit_rule_login and ns_version.limit_rule_login.version_rule then
        local version_rule = ns_version.limit_rule_login.version_rule
        tips_msg = version_rule and version_rule.tips_msg or tips_msg
        local appoint_apiid = version_rule.appoint_apiid or {}
        if appoint_apiid[ApiID] then
          local ver_min = GetClientInfo():clientVersionFromStr(appoint_apiid[ApiID])
          if version > ver_min then
            loginflag = true
          end
        else
          local min_version = version_rule and version_rule.min_version
          local ver_min = GetClientInfo():clientVersionFromStr(min_version)
          if version > ver_min then
            loginflag = true
          end
        end
      end
    else
      loginflag = true
    end
    if false == loginflag then
      local conn = self.conn
      conn:close()
      _G.IgnoreEsc = true
      if ClientCurGame and ClientCurGame.setOperateUI then
        ClientCurGame:setOperateUI(true)
      end
      GetInst("UIManager"):Close("AccountGameMode")
      MessageBox(14, tips_msg)
      self:oplog_login_error("", "version_pull_fail_direct", getPullVersionFailReportData() or "")
      threadpool:wait(10)
      if g_returnToLoginFrame then
        g_returnToLoginFrame()
      end
    end
    return loginflag
  end,
  real_oplog_login_check = function(self)
    local login_check = false
    local login_check_uin = 0
    threadpool:wait(40)
    while true do
      local conn = self.conn
      local account = self.account
      if account then
        if self.is_real_login == false then
          ogin_check = false
        end
        if self.is_real_login == true and IdentityNameAuthFrameIsShow and IdentityNameAuthFrameIsShow() == 0 and AccountManager:isLogin() then
          if login_check == false then
            login_check_uin = self.Uin
            self.is_real_login = false
          end
          if login_check_uin ~= 0 and login_check_uin ~= self.Uin then
            login_check_uin = self.Uin
            self.is_real_login = false
          end
          login_check = true
        end
      end
      threadpool:wait(30)
    end
  end,
  policy_limit_login_check_tips = function(self, tips)
    tips = tips or ns_version and ns_version.limit_rule_login and ns_version.limit_rule_login.tips_msg or "\228\186\178\231\136\177\231\154\132\229\134\146\233\153\169\229\174\182\239\188\140\230\160\185\230\141\174\229\155\189\229\174\182\230\184\184\230\136\143\233\152\178\230\178\137\232\191\183\232\167\132\229\174\154\239\188\14018\229\178\129\228\187\165\228\184\139\231\154\132\230\156\170\230\136\144\229\185\180\228\186\186\228\187\133\232\131\189\229\156\168\230\179\149\229\174\154\232\138\130\229\129\135\230\151\165\229\146\140\230\175\143\229\145\168\228\186\148\227\128\129\229\145\168\229\133\173\227\128\129\229\145\168\230\151\16520:00 ~ 21:00\231\142\169\230\184\184\230\136\143\227\128\130"
    local conn = self.conn
    conn:close()
    self.conn.authed = false
    self.conn.token = nil
    self.conn.sign = nil
    self.conn.other = nil
    _G.IgnoreEsc = true
    if ClientCurGame and ClientCurGame.setOperateUI then
      ClientCurGame:setOperateUI(true)
    end
    if OpenAntiAddictionBox then
      OpenAntiAddictionBox()
      threadpool:wait(30)
      if g_returnToLoginFrame then
        g_returnToLoginFrame()
      end
    else
      GetInst("UIManager"):Close("AccountGameMode")
      MessageBox(14, tips)
      threadpool:wait(30)
      if g_returnToLoginFrame then
        g_returnToLoginFrame()
      end
    end
    return
  end,
  policy_limit_login_check_log = function(self)
    if isAbroadEvn and isAbroadEvn() then
      return ErrorCode.OK
    end
    local cltapiid = LuaInterface:getApiId()
    if ns_version and ns_version.limit_rule_login_server then
      for i = 1, #ns_version.limit_rule_login_server.apiid do
        if cltapiid == ns_version.limit_rule_login_server.apiid[i] then
          self:login_limit()
        end
      end
    end
    local code, login_check_form, off_time = self:policy_limit_login_check()
    print("off_time", code, login_check_form, off_time or "no")
    if code == ErrorCode.OK then
      if off_time and 0 < off_time then
        threadpool:work(function()
          local flag = false
          while true do
            local curTime = AccountManager:getSvrTime() or os.time()
            local tb = os.date("*t", curTime)
            local curT = tonumber(tb.hour) * 3600 + tonumber(tb.min) * 60 + tonumber(tb.sec)
            local last_on_time = off_time - curT
            print("last_on_time", last_on_time, off_time, curT)
            if last_on_time < 600 and flag == false then
              flag = true
              local tips = "\228\186\178\231\136\177\231\154\132\229\134\146\233\153\169\229\174\182\239\188\140\230\160\185\230\141\174\229\155\189\229\174\182\230\156\128\230\150\176\231\154\132\230\184\184\230\136\143\233\152\178\230\178\137\232\191\183\232\167\132\229\174\154\239\188\14010\229\136\134\233\146\159\229\144\142\228\189\160\229\176\134\230\151\160\230\179\149\231\187\167\231\187\173\230\184\184\230\136\143\239\188\140\232\175\183\229\144\136\231\144\134\229\174\137\230\142\146\230\151\182\233\151\180"
              MessageBox(4, tips)
            end
            if last_on_time < 0 then
              self:oplog_login_check(1, 0)
              self:policy_limit_login_check_tips(login_check_form.tips)
              return
            end
            threadpool:wait(60)
          end
        end)
      end
      self:oplog_login_check(1, 1)
    else
      self:oplog_login_check(1, 0)
      if 0 == login_check_form.is_channel_pass then
        GetInst("UIManager"):Close("AccountGameMode")
        MessageBox(14, login_check_form.tips)
        threadpool:wait(30)
        if g_returnToLoginFrame then
          g_returnToLoginFrame()
        end
        return code
      end
      threadpool:work(function()
        self:policy_limit_login_check_tips(login_check_form.tips)
      end)
      return code
    end
    threadpool:work(function()
      self:disconnect_check_login()
    end)
    local parents_guard_code, parents_guard_time_time, limit_conf, total_time = self:parents_guard_limit_login()
    if false == parents_guard_code then
      self:oplog_login_check(1, 0)
      local tips = self:get_parents_guard_tips(limit_conf)
      if OpenParentsGuardFrame then
        OpenParentsGuardFrame(tips, true)
      else
        MessageBox(14, tips)
        threadpool:wait(30)
        if g_returnToLoginFrame then
          g_returnToLoginFrame()
        end
      end
      local conn = self.conn
      conn:close()
      self.conn.authed = false
      self.conn.token = nil
      self.conn.sign = nil
      self.conn.other = nil
      return ErrorCode.FAILED
    end
    print("parents_guard_limit_login res", parents_guard_code, parents_guard_time_time, total_time, limit_conf)
    if parents_guard_time_time and 0 < parents_guard_time_time then
      threadpool:work(function()
        self:online_report_loop()
      end)
      threadpool:work(function()
        local flag = false
        while true do
          local curTime = AccountManager:getSvrTime() or os.time()
          local tb = os.date("*t", curTime)
          local curT = tonumber(tb.hour) * 3600 + tonumber(tb.min) * 60 + tonumber(tb.sec)
          local last_on_time = parents_guard_time_time - curT
          print("parents_guard_limit_login limit", parents_guard_time_time, curT, flag, math.ceil(last_on_time / 60))
          if last_on_time < 600 and flag == false then
            flag = true
            local tipes = "\229\143\151\229\136\176\232\191\183\228\189\160\229\174\136\230\138\164\231\155\145\231\174\161\239\188\140\230\130\168\229\141\179\229\176\134\229\156\168%s\229\136\134\233\146\159\229\144\142\229\129\156\230\173\162\230\184\184\230\136\143\239\188\140\232\175\183\229\143\138\230\151\182\228\191\157\229\173\152\230\184\184\230\136\143\232\191\155\229\186\166"
            if OpenParentsGuardTips then
              OpenParentsGuardTips(tipes, math.ceil(last_on_time / 60), true)
            else
              local tipes = "\229\143\151\229\136\176\232\191\183\228\189\160\229\174\136\230\138\164\231\155\145\231\174\161\239\188\140\230\130\168\229\141\179\229\176\134\229\156\168" .. math.ceil(last_on_time / 60) .. "\229\136\134\233\146\159\229\144\142\229\129\156\230\173\162\230\184\184\230\136\143\239\188\140\232\175\183\229\143\138\230\151\182\228\191\157\229\173\152\230\184\184\230\136\143\232\191\155\229\186\166"
              MessageBox(4, tipes)
            end
          end
          if last_on_time < 0 then
            local tips = self:get_parents_guard_tips(limit_conf)
            local conn = self.conn
            conn:close()
            self.conn.authed = false
            self.conn.token = nil
            self.conn.sign = nil
            self.conn.other = nil
            self:oplog_login_check(1, 0)
            print("last_on_time 60 limit ", last_on_time, tips)
            if OpenParentsGuardFrame then
              OpenParentsGuardFrame(tips, true)
            else
              MessageBox(14, tips)
              threadpool:wait(30)
              if g_returnToLoginFrame then
                g_returnToLoginFrame()
              end
            end
            return ErrorCode.FAILED
          end
          threadpool:wait(60)
        end
      end)
      threadpool:work(function()
        local flag2 = false
        while true do
          local curTime = AccountManager:getSvrTime() or os.time()
          local tb = os.date("*t", curTime)
          local curT = tonumber(tb.hour) * 3600 + tonumber(tb.min) * 60 + tonumber(tb.sec)
          local last_on_time = parents_guard_time_time - curT
          if last_on_time < 90 and flag2 == false then
            flag2 = true
            local tipes = "\229\143\151\229\136\176\232\191\183\228\189\160\229\174\136\230\138\164\231\155\145\231\174\161\239\188\140\230\130\168\229\141\179\229\176\134\229\156\168%s\231\167\146\229\144\142\229\129\156\230\173\162\230\184\184\230\136\143\239\188\140\232\175\183\229\143\138\230\151\182\228\191\157\229\173\152\230\184\184\230\136\143\232\191\155\229\186\166"
            if OpenParentsGuardTips then
              OpenParentsGuardTips(tipes, 90, false, true)
            else
              local tipes = "\229\143\151\229\136\176\232\191\183\228\189\160\229\174\136\230\138\164\231\155\145\231\174\161\239\188\140\230\130\168\229\141\179\229\176\134\229\156\16890s\229\144\142\229\129\156\230\173\162\230\184\184\230\136\143\239\188\140\232\175\183\229\143\138\230\151\182\228\191\157\229\173\152\230\184\184\230\136\143\232\191\155\229\186\166"
              MessageBox(4, tipes)
            end
          end
          if last_on_time < 0 then
            local conn = self.conn
            conn:close()
            self.conn.authed = false
            self.conn.token = nil
            self.conn.sign = nil
            self.conn.other = nil
            self:oplog_login_check(1, 0)
            local tips = self:get_parents_guard_tips(limit_conf)
            print("last_on_time 10 limit ", last_on_time, tips)
            if OpenParentsGuardFrame then
              OpenParentsGuardFrame(tips, true)
            else
              MessageBox(14, tips)
              if g_returnToLoginFrame then
                g_returnToLoginFrame()
              end
            end
          end
          threadpool:wait(10)
        end
      end)
    end
    if total_time and 0 < total_time then
      threadpool:work(function()
        while true do
          local code, online_time = self:remote_call("baseinfo", "get_online_report")
          print("total_time res", code, online_time, total_time)
          if code == ErrorCode.OK and online_time > total_time then
            local conn = self.conn
            conn:close()
            self.conn.authed = false
            self.conn.token = nil
            self.conn.sign = nil
            self.conn.other = nil
            self:oplog_login_check(1, 0)
            local tips = self:get_parents_guard_tips(limit_conf)
            print("total limit ", online_time, total_time, tips)
            if OpenParentsGuardFrame then
              print("total limit OpenParentsGuardFrame", online_time, total_time, tips)
              OpenParentsGuardFrame(tips, true)
            else
              print("total limit MessageBox", online_time, total_time, tips)
              MessageBox(14, tips)
              threadpool:wait(30)
              if g_returnToLoginFrame then
                g_returnToLoginFrame()
              end
            end
            print("total limit end", online_time, total_time, tips)
            return ErrorCode.FAILED
          end
          threadpool:wait(60)
        end
      end)
    end
    return code
  end,
  policy_limit_login_check = function(self)
    local off_time
    local allow_login_flag = true
    local allow_login_time_flag = true
    local ApiID = LuaInterface:getApiId()
    local login_check_form = {
      is_channel_realname_pass = 0,
      channel_isrealname = 0,
      channel_age = 0,
      is_realname_conf = 1,
      is_realname_pass = 0,
      tips = ns_version and ns_version.limit_rule_login and ns_version.limit_rule_login.tips_msg or "\228\186\178\231\136\177\231\154\132\229\134\146\233\153\169\229\174\182\239\188\140\230\160\185\230\141\174\229\155\189\229\174\182\230\184\184\230\136\143\233\152\178\230\178\137\232\191\183\232\167\132\229\174\154\239\188\14018\229\178\129\228\187\165\228\184\139\231\154\132\230\156\170\230\136\144\229\185\180\228\186\186\228\187\133\232\131\189\229\156\168\230\179\149\229\174\154\232\138\130\229\129\135\230\151\165\229\146\140\230\175\143\229\145\168\228\186\148\227\128\129\229\145\168\229\133\173\227\128\129\229\145\168\230\151\16520:00 ~ 21:00\231\142\169\230\184\184\230\136\143\227\128\130"
    }
    if ns_version and ns_version.limit_rule_login_open and 1 == ns_version.limit_rule_login_open and ns_version.limit_rule_login and ns_version.limit_rule_login.limit_rule and ns_version.limit_rule_login.limit_rule.apiid_no then
      local apiid_no = ns_version.limit_rule_login.limit_rule.apiid_no
      for i = 1, #apiid_no do
        if apiid_no[i] == ApiID then
          login_check_form.is_realname_pass = 1
          login_check_form.is_channel_realname_pass = 1
          return ErrorCode.OK, login_check_form
        end
      end
    end
    local code, info = self:realname_get_age()
    if code ~= ErrorCode.OK then
      return ErrorCode.FAILED, login_check_form
    end
    if info.status == "authed" then
      age = info.age or 1
    elseif info.status == "not_auth_yet" then
      return ErrorCode.OK, "not_auth_yet"
    end
    if ns_version and ns_version.limit_rule_login_open and 1 == ns_version.limit_rule_login_open then
      if ns_version.limit_rule_login and ns_version.limit_rule_login.limit_rule then
        local curTime = AccountManager:getSvrTime() or os.time()
        local tb = os.date("*t", curTime)
        local wday = self:get_week_day(tonumber(tb.wday))
        local cdate = os.date("%Y-%m-%d", curTime)
        local curT = tonumber(tb.hour) * 3600 + tonumber(tb.min) * 60 + tonumber(tb.sec)
        local limit_rule_list = ns_version.limit_rule_login.limit_rule
        for irule = 1, #limit_rule_list do
          local login_min_age = limit_rule_list[irule]["login_min_age_" .. ApiID]
          if login_min_age and login_min_age >= age then
            login_check_form.tips = limit_rule_list[irule]["login_min_age_" .. ApiID .. "_tips"] or "\228\186\178\231\136\177\231\154\132\229\134\146\233\153\169\229\174\182\239\188\140\230\160\185\230\141\174\229\155\189\229\174\182\230\179\149\229\190\139\232\167\132\229\174\154\239\188\14014\229\178\129\228\187\165\228\184\139\230\156\170\230\136\144\229\185\180\228\186\186\231\142\169\230\184\184\230\136\143\233\156\128\231\187\143\229\174\182\233\149\191\229\144\140\230\132\143\239\188\140\231\165\157\229\188\128\229\191\131\231\148\159\230\180\187\239\188\140\229\129\165\229\186\183\230\136\144\233\149\191\227\128\130"
            return ErrorCode.FAILED, login_check_form
          end
          if age >= limit_rule_list[irule].age.min and age <= limit_rule_list[irule].age.max then
            allow_login_flag = false
            allow_login_time_flag = false
            for iallow_week_day = 1, #limit_rule_list[irule].allow_week_day do
              if wday == limit_rule_list[irule].allow_week_day[iallow_week_day] then
                allow_login_flag = true
                break
              end
            end
            for iallow_day = 1, #limit_rule_list[irule].allow_day do
              if limit_rule_list[irule].allow_day[iallow_day] == cdate then
                allow_login_flag = true
                break
              end
            end
            for inot_allow_day = 1, #limit_rule_list[irule].not_allow_day do
              if limit_rule_list[irule].not_allow_day[inot_allow_day] == cdate then
                allow_login_flag = false
                break
              end
            end
            if true == allow_login_flag then
              for iallow_time = 1, #limit_rule_list[irule].allow_time do
                local allow_time_list = limit_rule_list[irule].allow_time[iallow_time]
                local minT = string.sub(allow_time_list.min, 1, 2) * 3600 + string.sub(allow_time_list.min, 4, 5) * 60
                local maxT = string.sub(allow_time_list.max, 1, 2) * 3600 + string.sub(allow_time_list.max, 4, 5) * 60
                if curT >= minT and curT <= maxT then
                  allow_login_time_flag = true
                  off_time = maxT
                end
              end
            end
            break
          else
            allow_login_flag = true
            allow_login_time_flag = true
          end
        end
      end
      if allow_login_flag == true and allow_login_time_flag == true then
        login_check_form.is_realname_pass = 0
        login_check_form.is_channel_realname_pass = 1
        return ErrorCode.OK, login_check_form, off_time
      else
        return ErrorCode.FAILED, login_check_form
      end
    else
      login_check_form.is_realname_pass = 1
      return ErrorCode.OK, login_check_form, off_time
    end
  end,
  get_parents_guard_tips = function(self, limit_config_time)
    local tips = "\229\143\151\229\136\176\232\191\183\228\189\160\229\174\136\230\138\164\231\155\145\231\174\161\239\188\140\230\130\168\230\151\160\230\179\149\229\156\168\229\189\147\229\137\141\230\151\182\230\174\181\232\191\155\232\161\140\230\184\184\230\136\143\n\n\232\167\132\229\136\153:\n"
    local total_time = ""
    local login_time = {}
    local login_time_tips = ""
    local wday_tips = ""
    local wday_tips_list = {}
    local wday_tips_list_sort = {}
    
    local function get_total_time(minute)
      local msg = ""
      local hour = math.floor(minute / 60)
      local lminute = minute % 60
      if 0 < hour then
        msg = msg .. hour .. "\229\176\143\230\151\182 "
      end
      if 0 < lminute then
        msg = msg .. lminute .. "\229\136\134\233\146\159"
      end
      return msg
    end
    
    if limit_config_time then
      if limit_config_time.time_type == 2 then
        local wday_table_cn = {
          mon = {num = 1, msg = "\229\145\168\228\184\128"},
          tue = {num = 2, msg = "\229\145\168\228\186\140"},
          wed = {num = 3, msg = "\229\145\168\228\184\137"},
          thu = {num = 4, msg = "\229\145\168\229\155\155"},
          fri = {num = 5, msg = "\229\145\168\228\186\148"},
          sat = {num = 6, msg = "\229\145\168\229\133\173"},
          sun = {num = 7, msg = "\229\145\168\230\151\165"}
        }
        for k, v in pairs(limit_config_time.time) do
          table.insert(wday_tips_list, wday_table_cn[k])
        end
        for k, v in pairs(limit_config_time.time) do
          login_time = limit_config_time.time[k].section
          total_time = get_total_time(limit_config_time.time[k].total)
          break
        end
        for k, v in ipairs(wday_tips_list) do
          wday_tips_list_sort[v.num] = v.msg
        end
        for k, v in pairs(wday_tips_list_sort) do
          wday_tips = wday_tips .. v .. ","
        end
        wday_tips = string.sub(wday_tips, 1, #wday_tips - 1)
        for k, v in pairs(login_time) do
          login_time_tips = login_time_tips .. v .. "\n"
        end
        login_time_tips = string.sub(login_time_tips, 1, #login_time_tips - 1)
      end
      if limit_config_time.time_type == 1 then
        login_time = limit_config_time.time.day.section
        total_time = get_total_time(limit_config_time.time.day.total)
        wday_tips = "\230\175\143\230\151\165"
        for k, v in ipairs(login_time) do
          login_time_tips = login_time_tips .. v .. "\n"
        end
        login_time_tips = string.sub(login_time_tips, 1, #login_time_tips - 1)
      end
    end
    if "" == login_time_tips then
      login_time_tips = "00:00-24:00"
    end
    tips = tips .. wday_tips .. "\229\143\175\230\184\184\230\136\143\230\151\182\233\149\191" .. total_time .. [[


]] .. "\229\143\175\231\153\187\229\189\149\230\151\182\230\174\181:\n" .. login_time_tips .. [[


]]
    return tips
  end,
  parents_guard_limit_login = function(self)
    local end_time = 0
    local tips
    local seq = gen_gid()
    local url = mapservice.getserver() .. "/miniw/anti_addiction?cmd=get_anti_addiction_info&uin=" .. self.Uin
    local curTime = AccountManager:getSvrTime() or os.time()
    local token = self.Uin .. "#LY1006#" .. curTime .. "#get_anti_addiction_info#"
    token = gFunc_getmd5(token)
    url = "http://120.24.64.132:8087/miniw/anti_addiction?time=" .. curTime .. "&uin=" .. self.Uin .. "&ver=" .. LuaInterface:getCltVersion() .. "&cmd=get_anti_addiction_info&token=" .. token .. "&json=1"
    if utils.env == 0 then
      url = mapservice.getserver() .. "/miniw/anti_addiction?time=" .. curTime .. "&uin=" .. self.Uin .. "&ver=" .. LuaInterface:getCltVersion() .. "&cmd=get_anti_addiction_info&token=" .. token .. "&json=1"
    end
    if ns_version and ns_version.parents_guard and true == ns_version.parents_guard then
      while not ns_http do
        threadpool:wait(0)
      end
      ns_http.func.rpc_string_raw(url, function(ret)
        threadpool:notify(seq, ErrorCode.OK, ret)
      end, nil, 2)
      local code, http_result = threadpool:wait(seq, 5, tick)
      print("parents_guard url res", code, url, http_result)
      local ok, ret_msg
      if code == ErrorCode.OK then
        ok, ret_msg = pcall(JSON.decode, JSON, http_result)
      else
        return true, end_time
      end
      print("parents_guard url jiexi", ok, ret_msg)
      if ok and ret_msg and ret_msg.ret == 0 and ret_msg.data then
        local curTime = AccountManager:getSvrTime() or os.time()
        local tb = os.date("*t", curTime)
        local wday = self:get_week_day(tonumber(tb.wday))
        local curT = tonumber(tb.hour) * 3600 + tonumber(tb.min) * 60 + tonumber(tb.sec)
        local wday_table = {
          [1] = "mon",
          [2] = "tue",
          [3] = "wed",
          [4] = "thu",
          [5] = "fri",
          [6] = "sat",
          [7] = "sun"
        }
        local wday_en = wday_table[wday]
        local limit_conf = ret_msg.data
        if limit_conf.time_type == 2 and limit_conf.time then
          local code, online_time = self:remote_call("baseinfo", "get_online_report")
          for k, v in pairs(limit_conf.time) do
            if wday_en == k and 0 < #limit_conf.time[wday_en].section then
              if not limit_conf.time[wday_en].section or #limit_conf.time[wday_en].section == 0 then
                limit_conf.time[wday_en].section = {
                  "00:00-24:00"
                }
              end
              for i = 1, #limit_conf.time[wday_en].section do
                local minT = string.sub(limit_conf.time[wday_en].section[i], 1, 2) * 3600 + string.sub(limit_conf.time[wday_en].section[i], 4, 5) * 60
                local maxT = string.sub(limit_conf.time[wday_en].section[i], 7, 8) * 3600 + string.sub(limit_conf.time[wday_en].section[i], 10, 11) * 60
                if curT >= minT and curT <= maxT then
                  end_time = maxT
                  if online_time >= tonumber(limit_conf.time[wday_en].total) * 60 then
                    end_time = curT
                  end
                  if end_time >= tonumber(limit_conf.time[wday_en].total) * 60 - (online_time or 0) + curT then
                    end_time = tonumber(limit_conf.time[wday_en].total) * 60 + curT - (online_time or 0)
                  end
                  return true, end_time, limit_conf, tonumber(limit_conf.time[wday_en].total) * 60
                end
              end
              return false, end_time, limit_conf
            end
          end
          return true, end_time
        end
        if limit_conf.time_type == 1 and limit_conf.time then
          local code, online_time = self:remote_call("baseinfo", "get_online_report")
          if not limit_conf.time.day.section or #limit_conf.time.day.section == 0 then
            limit_conf.time.day.section = {
              "00:00-24:00"
            }
          end
          for i = 1, #limit_conf.time.day.section do
            local minT = string.sub(limit_conf.time.day.section[i], 1, 2) * 3600 + string.sub(limit_conf.time.day.section[i], 4, 5) * 60
            local maxT = string.sub(limit_conf.time.day.section[i], 7, 8) * 3600 + string.sub(limit_conf.time.day.section[i], 10, 11) * 60
            if curT >= minT and curT <= maxT then
              end_time = maxT
              if online_time >= tonumber(limit_conf.time.day.total) * 60 then
                end_time = curT
              end
              if end_time >= tonumber(limit_conf.time.day.total) * 60 - (online_time or 0) + curT then
                end_time = tonumber(limit_conf.time.day.total) * 60 + curT - (online_time or 0)
              end
              return true, end_time, limit_conf, tonumber(limit_conf.time.day.total) * 60
            end
          end
          return false, end_time, limit_conf
        end
      end
    end
    return true, end_time
  end,
  get_channel_realname_info = function(self)
    local ApiID = LuaInterface:getApiId()
    local def = AccountManager:get_antiaddiction_def(ApiID)
    local ok, def = pcall(loadwwwcache, "res.antiaddiction")
    if not ok then
      def = {}
    end
    local account = self.account
    local leveldb = account.leveldb
    local realname_info_res = {
      isrealname = false,
      use_channel_realname = false,
      channel_name = ""
    }
    if ns_version and ns_version.limit_rule_login_open and 1 == ns_version.limit_rule_login_open and ns_version.limit_rule_login and ns_version.limit_rule_login.limit_rule and ns_version.limit_rule_login.limit_rule.apiid_no then
      local apiid_no = ns_version.limit_rule_login.limit_rule.apiid_no
      for i = 1, #apiid_no do
        if apiid_no[i] == ApiID then
          realname_info_res.use_channel_realname = true
          realname_info_res.isrealname = leveldb and leveldb.idcard and leveldb.idcard and leveldb.idcard.channelauth and leveldb.idcard.channelauth.isauth or false
          realname_info_res.channel_name = def and def[ApiID].Name or "defalut"
          return realname_info_res
        end
      end
    end
    if self:realname_state() == 1 then
      realname_info_res.isrealname = true
    end
    realname_info_res.use_channel_realname = false
    realname_info_res.channel_name = def and def[ApiID].Name or "defalut"
    return realname_info_res
  end,
  policy_limit_login = function(self)
    local allow_login_flag = true
    local allow_login_time_flag = true
    local limit10min_tips = 1
    local retry_num = 0
    local retry_ver_num = 0
    local login_min_age_tips = ""
    while true do
      local ApiID = LuaInterface:getApiId()
      local code, info = self:realname_get_age()
      local age = 0
      local realname_auth = false
      if code == ErrorCode.OK and info then
        if info.status == "authed" then
          age = info.age or 0
          realname_auth = true
        elseif info.status == "not_auth_yet" then
        end
      end
      if not ns_version.ver and age < 18 and realname_auth == true then
        retry_ver_num = retry_ver_num + 1
        if 2 < retry_ver_num then
          self.is_real_login = false
          if ShowGameTipsWithoutFilter then
            ShowGameTipsWithoutFilter(GetS(35206))
          end
          threadpool:wait(5)
          if g_returnToLoginFrame then
            if self.conn then
              self.conn.authed = false
              self.conn:close()
            end
            g_returnToLoginFrame()
          end
        end
      end
      if ns_version and ns_version.limit_rule_login_open and 1 == ns_version.limit_rule_login_open and ns_version.limit_rule_login and ns_version.limit_rule_login.limit_rule and ns_version.limit_rule_login.limit_rule.apiid_no and true == realname_auth then
        local apiid_no = ns_version.limit_rule_login.limit_rule.apiid_no
        local login_flag = true
        for i = 1, #apiid_no do
          if apiid_no[i] == ApiID then
            self.is_real_login = true
            return true
          end
        end
        if login_flag == true then
          local curTime = AccountManager:getSvrTime() or os.time()
          local tb = os.date("*t", curTime)
          local wday = self:get_week_day(tonumber(tb.wday))
          local cdate = os.date("%Y-%m-%d", curTime)
          local curT = tonumber(tb.hour) * 3600 + tonumber(tb.min) * 60 + tonumber(tb.sec)
          local limit_rule_list = ns_version.limit_rule_login.limit_rule
          for irule = 1, #limit_rule_list do
            local login_min_age = limit_rule_list[irule]["login_min_age_" .. ApiID]
            if login_min_age and age <= login_min_age then
              allow_login_flag = false
              allow_login_time_flag = false
              login_min_age_tips = limit_rule_list[irule]["login_min_age_" .. ApiID .. "_tips"] or "\228\186\178\231\136\177\231\154\132\229\134\146\233\153\169\229\174\182\239\188\140\230\160\185\230\141\174\229\155\189\229\174\182\230\179\149\229\190\139\232\167\132\229\174\154\239\188\14014\229\178\129\228\187\165\228\184\139\230\156\170\230\136\144\229\185\180\228\186\186\231\142\169\230\184\184\230\136\143\233\156\128\231\187\143\229\174\182\233\149\191\229\144\140\230\132\143\239\188\140\231\165\157\229\188\128\229\191\131\231\148\159\230\180\187\239\188\140\229\129\165\229\186\183\230\136\144\233\149\191\227\128\130"
              break
            end
            if age >= limit_rule_list[irule].age.min and age <= limit_rule_list[irule].age.max then
              if self.conn.authed == true then
                allow_login_flag = false
                allow_login_time_flag = false
                for iallow_week_day = 1, #limit_rule_list[irule].allow_week_day do
                  if wday == limit_rule_list[irule].allow_week_day[iallow_week_day] then
                    allow_login_flag = true
                    break
                  end
                end
                for iallow_day = 1, #limit_rule_list[irule].allow_day do
                  if limit_rule_list[irule].allow_day[iallow_day] == cdate then
                    allow_login_flag = true
                    break
                  end
                end
                for inot_allow_day = 1, #limit_rule_list[irule].not_allow_day do
                  if limit_rule_list[irule].not_allow_day[inot_allow_day] == cdate then
                    allow_login_flag = false
                    break
                  end
                end
                if true == allow_login_flag then
                  for iallow_time = 1, #limit_rule_list[irule].allow_time do
                    local allow_time_list = limit_rule_list[irule].allow_time[iallow_time]
                    local minT = string.sub(allow_time_list.min, 1, 2) * 3600 + string.sub(allow_time_list.min, 4, 5) * 60
                    local maxT = string.sub(allow_time_list.max, 1, 2) * 3600 + string.sub(allow_time_list.max, 4, 5) * 60
                    local last10minT = string.sub(allow_time_list.max, 1, 2) * 3600 + string.sub(allow_time_list.max, 4, 5) * 60 - 600
                    if curT >= minT and curT <= maxT then
                      allow_login_time_flag = true
                      if curT >= last10minT and limit10min_tips == 1 then
                        limit10min_tips = 2
                      end
                    end
                  end
                end
                break
              end
            else
              allow_login_flag = true
              allow_login_time_flag = true
            end
          end
        end
      end
      if limit10min_tips == 2 then
        limit10min_tips = 3
        local tips = "\228\186\178\231\136\177\231\154\132\229\134\146\233\153\169\229\174\182\239\188\140\230\160\185\230\141\174\229\155\189\229\174\182\230\156\128\230\150\176\231\154\132\230\184\184\230\136\143\233\152\178\230\178\137\232\191\183\232\167\132\229\174\154\239\188\14010\229\136\134\233\146\159\229\144\142\228\189\160\229\176\134\230\151\160\230\179\149\231\187\167\231\187\173\230\184\184\230\136\143\239\188\140\232\175\183\229\144\136\231\144\134\229\174\137\230\142\146\230\151\182\233\151\180"
        MessageBox(4, tips)
      end
      if (allow_login_flag == false or allow_login_time_flag == false) and realname_auth == true and self.conn.authed == true then
        self.is_real_login = false
        local conn = self.conn
        conn:close()
        self.conn.authed = false
        self.conn.token = nil
        self.conn.sign = nil
        self.conn.other = nil
        if login_min_age_tips ~= "" then
          _G.IgnoreEsc = true
          if ClientCurGame and ClientCurGame.setOperateUI then
            ClientCurGame:setOperateUI(true)
          end
          GetInst("UIManager"):Close("AccountGameMode")
          MessageBox(14, login_min_age_tips)
          threadpool:wait(30)
          if g_returnToLoginFrame then
            g_returnToLoginFrame()
          end
        elseif OpenAntiAddictionBox then
          OpenAntiAddictionBox()
          threadpool:wait(30)
          if g_returnToLoginFrame then
            g_returnToLoginFrame()
          end
        else
          _G.IgnoreEsc = true
          if ClientCurGame and ClientCurGame.setOperateUI then
            ClientCurGame:setOperateUI(true)
          end
          GetInst("UIManager"):Close("AccountGameMode")
          local tips = ns_version and ns_version.limit_rule_login and ns_version.limit_rule_login.tips_msg or "\228\186\178\231\136\177\231\154\132\229\134\146\233\153\169\229\174\182\239\188\140\230\160\185\230\141\174\229\155\189\229\174\182\230\184\184\230\136\143\233\152\178\230\178\137\232\191\183\232\167\132\229\174\154\239\188\14018\229\178\129\228\187\165\228\184\139\231\154\132\230\156\170\230\136\144\229\185\180\228\186\186\228\187\133\232\131\189\229\156\168\230\179\149\229\174\154\232\138\130\229\129\135\230\151\165\229\146\140\230\175\143\229\145\168\228\186\148\227\128\129\229\145\168\229\133\173\227\128\129\229\145\168\230\151\16520:00 ~ 21:00\231\142\169\230\184\184\230\136\143\227\128\130"
          MessageBox(14, tips)
          threadpool:wait(30)
          if g_returnToLoginFrame then
            g_returnToLoginFrame()
          end
        end
      else
        self.is_real_login = true
      end
      threadpool:wait(10)
    end
  end,
  is_policy_limit_login = function(self)
    local info = self:idcard_info()
    if self.conn.authed == true and info and self:realname_state() == 1 and info.age and info.age < 18 then
      local curTime = AccountManager:getSvrTime() or os.time()
      local tb = os.date("*t", curTime)
      local wday = tonumber(tb.wday)
      local minT = 72000
      local maxT = 75600
      local minute_tip = maxT - 600
      local curT = tonumber(tb.hour) * 3600 + tonumber(tb.min) * 60 + tonumber(tb.sec)
      if not ((wday == 6 or wday == 7 or wday == 1) and minT <= curT) or not (maxT > curT) then
        return false
      end
    end
    return true
  end,
  is_policy_allow_login_day = function(self)
    if not ns_version then
      return false
    end
    if 1 == ns_version.limit_rule_login_open and ns_version.limit_rule_login and ns_version.limit_rule_login.limit_rule and ns_version.limit_rule_login.limit_rule.apiid_no then
      local apiid_no = ns_version.limit_rule_login.limit_rule.apiid_no
      local ApiID = LuaInterface:getApiId()
      for i = 1, #apiid_no do
        if apiid_no[i] == ApiID then
          return true
        end
      end
      local curTime = AccountManager:getSvrTime() or os.time()
      local tb = os.date("*t", curTime)
      local cdate = os.date("%Y-%m-%d", curTime)
      local limit_rule_list = ns_version.limit_rule_login.limit_rule or {}
      for irule = 1, #limit_rule_list do
        for iallow_day = 1, #limit_rule_list[irule].allow_day do
          if limit_rule_list[irule].allow_day[iallow_day] == cdate then
            return true
          end
        end
        for inot_allow_day = 1, #limit_rule_list[irule].not_allow_day do
          if limit_rule_list[irule].not_allow_day[inot_allow_day] == cdate then
            return false
          end
        end
      end
    end
    return true
  end,
  channel_real_name = function(self)
    print("channel_real_name start")
    local isauth
    local apiid = GetClientInfo():GetAppId()
    local age = 0
    local isadult = 0
    local user_id = ""
    local unifiedToken = ""
    local mac = ""
    local imei = ""
    local model = ""
    local udid = ""
    if GetChannelAuthorInfo then
      local authInfo = GetChannelAuthorInfo()
      if not authInfo then
        return ErrorCode.CHANNEL_AUTH_GET_NIL
      end
      local json = JSON:decode(authInfo)
      if not json then
        return ErrorCode.CHANNEL_AUTH_GET_NIL
      end
      print("GetChannelAuthorInfo", authInfo)
      if type(json.channel_isRealName) == "boolean" and json.channel_isRealName then
        isauth = 1
      end
      if type(json.channel_isRealName) == "number" and 0 < json.channel_isRealName then
        isauth = 1
      end
      if type(json.channel_isRealName) == "string" then
        local szReal = string.lower(json.channel_isRealName)
        if szReal == "true" or szReal == "1" then
          isauth = 1
        end
      end
      if isauth == 1 then
        age = tonumber(json.channel_age or 0)
        if 18 <= age then
          isadult = 1
        end
      end
      unifiedToken = json.unifiedToken
      mac = json.mac
      imei = json.imei
      model = json.model
      udid = json.udid
    end
    if isauth then
      self:remote_call("baseinfo", "channel_real_name", {
        apiid = apiid,
        isauth = isauth,
        isadult = isadult,
        age = age,
        unifiedToken = unifiedToken,
        mac = mac,
        imei = imei,
        model = model,
        udid = udid
      })
    end
    return ErrorCode.OK
  end,
  setLoginToken = function(self, token)
    if self.conn then
      self.conn.token = token
    end
  end,
  getLoginToken = function(self)
    return self.conn and self.conn.token or ""
  end,
  setV2Token = function(self, newToken)
    print("setV2Token newToken = ", newToken)
    if self.conn then
      self.conn.newToken = newToken
      print("testUpdateToken setV2Token newToken succ ", self.conn.newToken)
      if GetInst("MutualParamsMgr") then
        GetInst("MutualParamsMgr"):SetMiniAuth(newToken)
      end
    end
  end,
  getV2Token = function(self)
    if self.conn then
      print("testUpdateToken getV2Token", self.conn.newToken)
      return self.conn.newToken
    end
  end,
  getUserName = function(self)
    return self.Uname
  end,
  setUserName = function(self, username)
    print("AccountManager.setUserName = ", username)
    self.Uname = username
  end,
  hasUserName = function(self)
    local Uname = self.Uname
    if not Uname then
      return -1
    end
    if Uname == "" then
      return 0
    end
    return 1
  end,
  bindUname = function(self, uname, passwd)
    if not uname or not passwd then
      return
    end
    local result = self:remote_call("baseinfo", "bind_uname", {uname = uname, passwd = passwd})
    print("AccountManager.bindUname result = ", result)
    return result
  end,
  loginV2ByAuthInfo = function(self, authinfo, mini_auth, notSwitchAcc)
    print("loginV2ByAuthInfo switchAccountByAuthInfo ", authinfo)
    if OWorldList and OWorldList:getInstance().beforeSwitchAccount then
      OWorldList:getInstance():beforeSwitchAccount()
    elseif CSMgr.beforeSwitchAccount then
      CSMgr:beforeSwitchAccount()
    end
    local origin_account = self.account
    if origin_account then
      origin_account:flush()
    end
    local conn = self.conn or container.conn
    conn:close()
    conn.sign = nil
    local chatpushconn = self.chatpushconn or container.chatpushconn
    chatpushconn:close()
    local origin_auth_func = conn:get_auth_func()
    conn:set_auth_func(function()
      local account = self.account
      conn.authed = false
      conn.token = authinfo.token
      conn.errorcode = nil
      conn.errorinfo = nil
      self:setV2Token(mini_auth)
      local common_param
      if g_generateCommonParamForServer then
        local scene_info = {
          scene_id = "10000",
          card_id = "tech_login_page",
          comp_id = "",
          event_code = "login_active",
          cid_type = "",
          cid = ""
        }
        common_param = g_generateCommonParamForServer(scene_info, "", "user")
      end
      conn.login_common_param = common_param
      local code = conn:heartbeat(true)
      conn.errorcode = code
      if code == ErrorCode.OK then
        conn.authed = true
        print("testGetS2t conn.sign:", conn.sign)
        conn.other = authinfo.other
        self.account.islogin = true
        account:setuin(authinfo.Uin)
        conn.isnewuser = authinfo.isnewuser
        self:oplog_login_check_connect(authinfo.Uin, "switchAccountByAuthInfo")
        if GetClientInfo().luaLoginCallback then
          print("GetClientInfo():luaLoginCallback(2" .. tostring(authinfo.Uin))
          GetClientInfo():luaLoginCallback(2, authinfo.Uin)
        end
      else
        local error_report = " switchAccountByAuthInfo code:" .. code
        self:oplog_login_error("", "switchAccountByAuthInfo", error_report, {authinfo = authinfo})
        conn.authed = false
        conn.token = nil
        conn.sign = nil
        conn.other = nil
        self:setV2Token(nil)
      end
    end)
    eventcache = {}
    self:get_account_info(1)
    print("switchAccountByAuthInfo   state = ", conn.state, ",conn.other = ", type(conn.other))
    local code = self:data_update()
    if code == ErrorCode.OK and conn.authed == true then
      self.account:OnBuddyDirty()
      self.account:OnAccountDirty()
      BuddyManager:on_switch_account()
      local account = self.account
      local CltVersion = LuaInterface:getCltVersion()
      local isFirsLogin
      if account then
        local Account = account.Account
        local leveldb = account.leveldb
        local RoleInfo = Account.RoleInfo
        print("RoleInfo=", RoleInfo)
        local RoleSkinID = leveldb.RoleSkinID or RoleInfo.SkinID or 0
        if LuaInterface.setRoleInfoWithAvatarSkin and account.avatar_seat_current then
          local seatidData = account:getCurSeatIdData()
          LuaInterface:setRoleInfoWithAvatarSkin(RoleInfo.Model, RoleInfo.NickName, RoleSkinID, Account.Uin, seatidData)
        else
          LuaInterface:setRoleInfo(RoleInfo.Model, RoleInfo.NickName, RoleSkinID, Account.Uin)
        end
        local isnewuser = false
        if authinfo and authinfo.NickName and authinfo.NickName ~= "" then
        elseif RoleInfo and RoleInfo.NickName and RoleInfo.NickName ~= "" then
        elseif not conn.isnewuser then
        else
          isnewuser = true
          isFirsLogin = "first_login"
        end
        if not isnewuser then
          LoginService:UpdateAuthParams({isnewuser = false})
        end
        if origin_account and not notSwitchAcc then
          self:trigger("postSetAccount", 0, "")
        end
      end
      return true, code, isFirsLogin
    else
      print("\229\155\158\230\187\154 \229\136\176\229\142\159\230\157\165\229\184\144\229\143\183 code = ", code)
      self.account = origin_account
      conn:set_auth_func(origin_auth_func)
      if origin_account then
        conn.authed = false
        self:data_update(true)
      end
      return false, code or ErrorCode.ACCOUNT_AUTHINFO_NOT_OK
    end
  end,
  getCurrentFileName = function(self)
    if LoginService and LoginService:UseLoginV2() then
      return "currentv2"
    else
      return "current"
    end
  end,
  getHistoryFileName = function(self)
    if LoginService and LoginService:UseLoginV2() then
      return "historyv2"
    else
      return "history"
    end
  end,
  getCurrentInfo = function(self)
    local current = self:load_from_file("current")
    if not LoginService:UseLoginV2() then
      return current
    end
    local currentv2 = self:load_from_file("currentv2")
    if currentv2 then
      return currentv2
    else
      return current
    end
  end,
  del_uin_history_v2 = function(self, uin)
    if not LoginService:UseLoginV2() then
      return
    end
    print("del_uin_history_v2 uin:", uin)
    local history = self:load_from_file("historyv2")
    for i = #history, 1, -1 do
      if history[i].Uin and history[i].Uin == uin then
        table.remove(history, i)
      end
    end
    self:save_to_file("historyv2", history)
    local current = self:load_from_file("currentv2")
    if current and current.Uin == uin then
      self:delete_file("currentv2")
      if GetClientInfo().WriteMemFile then
        local env = utils.env
        GetClientInfo():WriteMemFile("currentv2", "currentv2" .. env, "")
      end
    end
    if SdkManager.DeleteAccount then
      SdkManager:DeleteAccount(uin)
    end
  end,
  del_current_v2 = function(self, uin)
    if LoginService:UseLoginV2() then
      AccountManager:save_to_file("currentv2", {})
      AccountManager:delete_file("currentv2")
    end
  end,
  saveV2DataToFile = function(fileName, data)
    if not fileName == "currentv2" or not fileName == "historyv2" then
      return
    end
    local originPath = fileName == "currentv2" and "current" or "history"
    local originData = AccountManager:load_from_file(originPath)
    local bExist = false
    for k, v in pairs(originData) do
      if table.equal(v, data) then
        bExist = true
        break
      end
    end
    if not bExist then
      AccountManager:save_to_file(fileName, data)
    end
  end,
  mergeHistoryFile = function(self)
    local history_ = container:load_from_file("history") or {}
    if not LoginService:UseLoginV2() then
      return history_
    end
    local history_v2 = container:load_from_file("historyv2") or {}
    for k, v in pairs(history_v2) do
      table.insert(history_, v)
    end
    print("mergeHistoryFile result = ", history_)
    print("mergeHistoryFile resultStr = ", JSON:encode(history_))
    return history_
  end,
  findCurrentInfoByUin = function(self, uin)
    local currentv2 = self:load_from_file("currentv2")
    if currentv2.Uin == uin then
      return currentv2
    end
    local history = self:mergeHistoryFile()
    for k, v in pairs(history) do
      if v.Uin == uin then
        return v
      end
    end
    return
  end,
  appendHttpHeader = function(self, header, isBeforeLogin)
    local mini_payload = g_GetMiniPayload(false)
    local mini_auth
    if not isBeforeLogin then
      mini_auth = g_GetMiniAuth(false)
    end
    header = header or ""
    if mini_payload and mini_payload ~= "" then
      header = string.format("%s\r\nMN-PAYLOAD:%s", header, mini_payload)
    end
    if mini_auth and mini_auth ~= "" then
      header = string.format("%s\r\nMN-AUTH:%s", header, mini_auth)
    end
    print("appendHttpHeader \230\179\168\230\132\143\230\141\162\232\161\140 header=", header)
    return header
  end,
  email_bind_status_check_v2 = function(self, email)
    print("email_bind_status_check_v2 email = ", email)
    local key = LoginService.HTTP_ENCRYPT_KEY
    local url = ClientUrl:GetUrlString("AccountRegister") .. "check/only"
    local request_id = generateRequestID()
    local sign_ver = 2
    local mode = "email"
    local realAddress = string.format("%s?request_id=%s&sign_ver=%s&mode=%s&email=%s", url, request_id, sign_ver, mode, email)
    local seq = gen_gid()
    ns_http.func.rpc_sortMd5(realAddress, function(retStr, user_data)
      threadpool:notify(seq, ErrorCode.OK, retStr, user_data)
    end, key, true, {})
    local code, retStr, user_data = threadpool:wait(seq, 5, tick)
    local ok, json = pcall(JSON.decode, JSON, retStr)
    print("email\229\148\175\228\184\128\230\128\167 ret =", ok, json)
    local result
    if ok and json.code == 0 then
      if json.data.exists == true then
        result = false
      else
        result = true
      end
    end
    return json.code, result, json.msg
  end,
  email_bind_send_code = function(self, email, reqType)
    print("email_bind_send_code email = ", email)
    local key = LoginService.HTTP_ENCRYPT_KEY
    local url = ClientUrl:GetUrlString("AccountRegister") .. "auth/send"
    local request_id = generateRequestID()
    local sign_ver = 2
    local mode = "email"
    local sendType = reqType
    local realAddress = string.format("%s?request_id=%s&sign_ver=%s&mode=%s&email=%s&type=%s", url, request_id, sign_ver, mode, email, reqType)
    local seq = gen_gid()
    ns_http.func.rpc_sortMd5(realAddress, function(retStr, user_data)
      threadpool:notify(seq, ErrorCode.OK, retStr, user_data)
    end, key, false, {})
    local code, retStr, user_data = threadpool:wait(seq, 5, tick)
    local ok, json = pcall(JSON.decode, JSON, retStr)
    print("emial_bind_send_code ret =", ok, json)
    json = json or {}
    return json.code, json.msg
  end,
  bindApple = function(self, code, client_id, beforeLogin)
    local reqParams = {
      attach = g_uNameLoginCommonParam(),
      mode = "apple",
      data = {code = code, client_id = client_id}
    }
    local reqParamsStr = JSON:encode(reqParams)
    local key = LoginService.HTTP_ENCRYPT_KEY
    local url = ClientUrl:GetUrlString("AccountRegister") .. "auth/bind"
    local sign_ver = 2
    url = string.format("%s?sign_ver=%s&request_id=%s", url, sign_ver, generateRequestID())
    local https_header = AccountManager:appendHttpHeader("Content-Type:application/json", beforeLogin)
    local mini_payload = g_GetMiniPayload()
    local mini_auth = AccountManager:getV2Token()
    local seq = gen_gid()
    ns_http.func.rpc_sort_md5_do_post(url, function(retStr, user_data)
      threadpool:notify(seq, ErrorCode.OK, retStr, user_data)
    end, key, reqParamsStr, false, nil, nil, nil, https_header, nil, mini_auth, mini_payload, 30, 45)
    local _, ret, http_code = threadpool:wait(seq, 60, tick)
    print("bindApple \232\191\148\229\155\158\239\188\154 ", ret)
    local ok, jsontb = pcall(JSON.decode, JSON, ret)
    if not ok then
      return
    end
    jsontb = jsontb or {}
    return jsontb.code
  end,
  unbindApple = function(self, beforeLogin)
    local reqParams = {
      attach = g_uNameLoginCommonParam(),
      mode = "apple"
    }
    local reqParamsStr = JSON:encode(reqParams)
    local key = LoginService.HTTP_ENCRYPT_KEY
    local url = ClientUrl:GetUrlString("AccountRegister") .. "auth/unbind"
    local sign_ver = 2
    url = string.format("%s?sign_ver=%s&request_id=%s", url, sign_ver, generateRequestID())
    local https_header = AccountManager:appendHttpHeader("Content-Type:application/json", beforeLogin)
    local mini_payload = g_GetMiniPayload()
    local mini_auth = AccountManager:getV2Token()
    local seq = gen_gid()
    ns_http.func.rpc_sort_md5_do_post(url, function(retStr, user_data)
      threadpool:notify(seq, ErrorCode.OK, retStr, user_data)
    end, key, reqParamsStr, false, nil, nil, nil, https_header, nil, mini_auth, mini_payload, 30, 45)
    local _, ret, http_code = threadpool:wait(seq, 60, tick)
    print("bindApple \232\191\148\229\155\158\239\188\154 ", ret)
    local ok, jsontb = pcall(JSON.decode, JSON, ret)
    if not ok then
      return
    end
    jsontb = jsontb or {}
    return jsontb.code
  end,
  bindGoogle = function(self, id_token, client_id, beforeLogin)
    local reqParams = {
      attach = g_uNameLoginCommonParam(),
      mode = "google",
      data = {id_token = id_token, client_id = client_id}
    }
    local reqParamsStr = JSON:encode(reqParams)
    local key = LoginService.HTTP_ENCRYPT_KEY
    local url = ClientUrl:GetUrlString("AccountRegister") .. "auth/bind"
    local sign_ver = 2
    url = string.format("%s?sign_ver=%s&request_id=%s", url, sign_ver, generateRequestID())
    local https_header = AccountManager:appendHttpHeader("Content-Type:application/json", beforeLogin)
    local mini_payload = g_GetMiniPayload()
    local mini_auth = AccountManager:getV2Token()
    local seq = gen_gid()
    ns_http.func.rpc_sort_md5_do_post(url, function(retStr, user_data)
      threadpool:notify(seq, ErrorCode.OK, retStr, user_data)
    end, key, reqParamsStr, false, nil, nil, nil, https_header, nil, mini_auth, mini_payload, 30, 45)
    local _, ret, http_code = threadpool:wait(seq, 60, tick)
    print("bindGoogle \232\191\148\229\155\158\239\188\154 ", ret)
    local ok, jsontb = pcall(JSON.decode, JSON, ret)
    if not ok then
      return
    end
    jsontb = jsontb or {}
    return jsontb.code
  end,
  unbindGoogle = function(self, beforeLogin)
    local reqParams = {
      attach = g_uNameLoginCommonParam(),
      mode = "google"
    }
    local reqParamsStr = JSON:encode(reqParams)
    local key = LoginService.HTTP_ENCRYPT_KEY
    local url = ClientUrl:GetUrlString("AccountRegister") .. "auth/unbind"
    local sign_ver = 2
    url = string.format("%s?sign_ver=%s&request_id=%s", url, sign_ver, generateRequestID())
    local https_header = AccountManager:appendHttpHeader("Content-Type:application/json", beforeLogin)
    local mini_payload = g_GetMiniPayload()
    local mini_auth = AccountManager:getV2Token()
    local seq = gen_gid()
    ns_http.func.rpc_sort_md5_do_post(url, function(retStr, user_data)
      threadpool:notify(seq, ErrorCode.OK, retStr, user_data)
    end, key, reqParamsStr, false, nil, nil, nil, https_header, nil, mini_auth, mini_payload, 30, 45)
    local _, ret, http_code = threadpool:wait(seq, 60, tick)
    print("bindGoogle \232\191\148\229\155\158\239\188\154 ", ret)
    local ok, jsontb = pcall(JSON.decode, JSON, ret)
    if not ok then
      return
    end
    jsontb = jsontb or {}
    return jsontb.code
  end,
  bindEmailv2 = function(self, email, code, beforeLogin)
    local reqParams = {
      attach = g_uNameLoginCommonParam(),
      mode = "email",
      data = {email = email, code = code}
    }
    local reqParamsStr = JSON:encode(reqParams)
    local key = LoginService.HTTP_ENCRYPT_KEY
    local url = ClientUrl:GetUrlString("AccountRegister") .. "auth/bind"
    local sign_ver = 2
    url = string.format("%s?sign_ver=%s&request_id=%s", url, sign_ver, generateRequestID())
    local https_header = AccountManager:appendHttpHeader("Content-Type:application/json", beforeLogin)
    local mini_payload = g_GetMiniPayload()
    local mini_auth = AccountManager:getV2Token()
    print("bindEmailv2 https_header = ", https_header)
    print("bindEmailv2 reqParamsStr = ", reqParamsStr)
    print("bindEmailv2 mini_payload = ", mini_payload)
    local seq = gen_gid()
    ns_http.func.rpc_sort_md5_do_post(url, function(retStr, user_data)
      threadpool:notify(seq, ErrorCode.OK, retStr, user_data)
    end, key, reqParamsStr, false, nil, nil, nil, https_header, nil, mini_auth, mini_payload, 30, 45)
    local _, ret, http_code = threadpool:wait(seq, 60, tick)
    print("bindEmailv2 \232\191\148\229\155\158\239\188\154 ", ret)
    local ok, jsontb = pcall(JSON.decode, JSON, ret)
    if not ok then
      return
    end
    jsontb = jsontb or {}
    return jsontb.code
  end,
  email_set_password_v2 = function(self, email, code, password, questions, isBeforeLogin)
    isBeforeLogin = isBeforeLogin or false
    local reqParams = {
      attach = g_uNameLoginCommonParam(),
      mode = "emailreset",
      data = {
        email = email,
        code = code,
        passwd = password
      }
    }
    if questions then
      reqParams.data.question = questions
    end
    local reqParamsStr = JSON:encode(reqParams)
    local key = LoginService.HTTP_ENCRYPT_KEY
    local url = ClientUrl:GetUrlString("AccountRegister") .. "auth/passwd"
    local sign_ver = 2
    url = string.format("%s?sign_ver=%s&request_id=%s", url, sign_ver, generateRequestID())
    local https_header = AccountManager:appendHttpHeader("Content-Type:application/json", isBeforeLogin)
    local mini_payload = g_GetMiniPayload()
    local mini_auth = AccountManager:getV2Token()
    print("email_set_password_v2 https_header = ", https_header)
    print("email_set_password_v2 reqParamsStr = ", reqParamsStr)
    print("email_set_password_v2 mini_payload = ", mini_payload)
    local seq = gen_gid()
    ns_http.func.rpc_sort_md5_do_post(url, function(retStr, user_data)
      threadpool:notify(seq, ErrorCode.OK, retStr, user_data)
    end, key, reqParamsStr, false, nil, nil, nil, https_header, nil, mini_auth, mini_payload, 30, 45)
    local _, ret, http_code = threadpool:wait(seq, 60, tick)
    print("email_set_password_v2 \232\191\148\229\155\158\239\188\154 ", ret)
    local ok, jsontb = pcall(JSON.decode, JSON, ret)
    if not ok then
      return -1
    end
    jsontb = jsontb or {}
    local uin, nickname, uname
    if jsontb.data then
      uin = jsontb.data.uin
      nickname = jsontb.data.nickname
      uname = jsontb.data.uname
    end
    if uin and jsontb.code == ErrorCode.OK then
      if self.account and self.account.Uin == uin and not isBeforeLogin then
        do
          local conn = self.conn
          conn:close()
          local chatpushconn = self.chatpushconn
          chatpushconn:close()
        end
        local result, code
        if LoginService:UseLoginV2() then
          local reqParam = {}
          reqParam.attach = g_uNameLoginCommonParam()
          reqParam.mode = "uin"
          reqParam.data = {uin = uin, passwd = password}
          result, code = LoginService:loginV2(reqParam, nil, true)
        else
          local filename = AccountManager:getCurrentFileName()
          self:save_to_file(filename, {Uin = uin, Passwd = password})
          code = self:login(uin, password)
        end
        if code == ErrorCode.OK then
          self:setDeviceID(GetClientInfo():getDeviceID())
        end
        return code, uin, nickname, uname
      else
        getglobal("ActivateAccountFrame"):Hide()
        return jsontb.code, uin, nickname, uname
      end
    end
    return jsontb.code, uin, nickname, uname
  end,
  save_to_file_v2 = function(self, path, data)
    print("save_to_file_v2 data = ", data)
    
    local function removeDuplicateData(t, Uin)
      if t and next(t) then
        for i = #t, 1, -1 do
          if t[i].Uin == Uin then
            table.remove(t, i)
          end
        end
      end
    end
    
    data = IS_WeGame_SaveAccount and IS_WeGame_SaveAccount(path) and Handle_NewWeGame_RecordData and Handle_NewWeGame_RecordData(path, data) or data
    if path == "currentv2" then
      local env = utils.env
      local old = self:load_from_file(path)
      local same = table.equal(old, data)
      local filename = "historyv2"
      if not old then
        local history = self:load_from_file(filename)
        if type(history) ~= "table" then
          history = {}
        end
        removeDuplicateData(history, data.Uin)
        table.insert(history, data)
        self:save_to_file(filename, history)
        GetClientInfo():writeDocumentsFile(filename .. env, JSON:encode(history))
      end
      if old and same == false then
        local history = self:load_from_file(filename)
        if type(history) ~= "table" then
          history = {}
        end
        removeDuplicateData(history, data.Uin)
        table.insert(history, data)
        self:save_to_file(filename, history)
        GetClientInfo():writeDocumentsFile(filename .. env, JSON:encode(history))
      end
      do
        local env = utils.env
        local ok, jsonstr = pcall(JSON.encode, JSON, data)
        if ok and jsonstr then
          if xxtea then
            local b64string = xxtea.encrypt(jsonstr, string.len(jsonstr), "b64")
            GetClientInfo():writeDocumentsFile(path .. env, JSON:encode({encrypt = b64string}))
          else
            GetClientInfo():writeDocumentsFile(path .. env, jsonstr)
          end
        end
      end
      local env = utils.env
      local ok, jsonstr = pcall(JSON.encode, JSON, data)
      if ok and jsonstr then
        if xxtea then
          local b64string = xxtea.encrypt(jsonstr, string.len(jsonstr), "b64")
          GetClientInfo():WriteMemFile(path, path .. env, JSON:encode({encrypt = b64string}))
        else
          GetClientInfo():WriteMemFile(path, path .. env, jsonstr)
        end
      end
    end
    return self.container:save_to_file(path, data)
  end,
  updateV2Token = function(self, token)
    local uin = AccountManager:getUin()
    print("testUpdateToken AccountManager updateV2Token = ", uin, token)
    self:setV2Token(token)
  end,
  get_uin_bind_deviceID_v2 = function(self)
    local key = "5voia6l2amee816i6zxonlgkhmerfd4o"
    local url = ClientUrl:GetUrlString("DeviceBind") .. "sdk/deviceid/query"
    local uin = AccountManager:getUin()
    local request_id = generateRequestID()
    local sign_ver = 2
    local realAddress = string.format("%s?request_id=%s&sign_ver=%s&uin=%s", url, request_id, sign_ver, uin)
    print("get_uin_bind_deviceID_v2 realAddress = ", realAddress)
    local seq = gen_gid()
    ns_http.func.rpc_sortMd5(realAddress, function(retStr, user_data)
      threadpool:notify(seq, ErrorCode.OK, retStr, user_data)
    end, key, true, {})
    local code, retStr, user_data = threadpool:wait(seq, 15, tick)
    local ok, json = pcall(JSON.decode, JSON, retStr)
    print("get_uin_bind_deviceID_v2 ret =", ok, json)
    local bindDeviceID = ""
    if ok and json and json.code == ErrorCode.OK then
      bindDeviceID = json.data.deviceid
    end
    return bindDeviceID
  end,
  unbind_deviceID_v2 = function(self, passwd)
    local key = "5voia6l2amee816i6zxonlgkhmerfd4o"
    local url = ClientUrl:GetUrlString("DeviceBind") .. "sdk/deviceid/unbind"
    local uin = AccountManager:getUin()
    local request_id = generateRequestID()
    local sign_ver = 2
    local deviceID = GetClientInfo():getDeviceID()
    local realAddress = string.format("%s?request_id=%s&sign_ver=%s&uin=%s&deviceid=%s", url, request_id, sign_ver, uin, deviceID)
    if passwd then
      realAddress = realAddress .. "&pwd=" .. passwd
    end
    print("unbind_deviceID_v2 realAddress = ", realAddress)
    local seq = gen_gid()
    ns_http.func.rpc_sortMd5(realAddress, function(retStr, user_data)
      threadpool:notify(seq, ErrorCode.OK, retStr, user_data)
    end, key, true, {})
    local code, retStr, user_data = threadpool:wait(seq, 15, tick)
    local ok, json = pcall(JSON.decode, JSON, retStr)
    print("unbind_deviceID_v2 ret =", ok, json)
    if ok and json and json.code == ErrorCode.OK then
      return true
    end
    return false, json.code
  end,
  save_paswd_to_ios_keychain = function(self, data)
    local apiid = LuaInterface:getApiId()
    if apiid == 45 or apiid == 345 or apiid == 346 then
      local ok, jsonstr = pcall(JSON.encode, JSON, {
        data = data,
        url = LuaInterface:geturl()
      })
      if ok and jsonstr then
        GetClientInfo():saveUserAccountInfo(jsonstr)
      end
    end
  end
}, class.ManagerBase)
