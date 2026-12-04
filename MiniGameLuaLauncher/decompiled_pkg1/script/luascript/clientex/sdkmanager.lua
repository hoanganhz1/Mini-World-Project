local class = _G.class
if not class then
  return
end
local container = _G.container
require("luascript.clientEx.ManagerBase")
class.define("SdkManager", {
  origin = nil,
  service = nil,
  account = {
    get = function(self)
      return self.service.AccountManager.account
    end
  },
  constructor = function(self, service, origin)
    self.service = service
    self.origin = origin
    threadpool:work(function()
      self:loop()
    end)
    service:listento("recharge", function(version_info, minicoin)
      local account = self.account
      local conn = self.conn
      while conn.is_doing_rpc do
        threadpool:wait(1)
      end
      local local_version_info = account:version_info()
      local same = true
      for i, v in ipairs(local_version_info) do
        if v ~= version_info[i] then
          same = false
        end
      end
      if not same then
        return
      end
      account:recharge(minicoin)
    end)
    service:listento("recharge.ok", function()
      threadpool:notify(client_M.recharge_event_id, ErrorCode.OK)
    end)
  end,
  destroy = function(self)
    self.service = nil
    self.origin = nil
  end,
  authbox = function(self, msg)
    while threadpool:waitting("msgbox") do
      threadpool:wait(0)
    end
    threadpool:work(function()
      if standReportEvent then
        standReportEvent("9904", "MINI_REALNAME_ADS_D", "TextPopup", "view")
        standReportEvent("9904", "MINI_REALNAME_ADS_D", "Authorized", "view")
        standReportEvent("9904", "MINI_REALNAME_ADS_D", "Cancel", "view")
      end
      MessageBox(17, msg, function(btn)
        if btn and btn == "left" then
          if standReportEvent then
            standReportEvent("9904", "MINI_REALNAME_ADS_D", "Authorized", "click")
          end
          threadpool:notify("msgbox", ErrorCode.OK, true)
        else
          if standReportEvent then
            standReportEvent("9904", "MINI_REALNAME_ADS_D", "Cancel", "click")
          end
          threadpool:notify("msgbox", ErrorCode.OK, false)
        end
        if IdentityNameAuthClass and IdentityNameAuthClass.SetStatisticsPopupScene and IdentityNameAuthClass.IdentityNameAuthStatistics then
          IdentityNameAuthClass:SetStatisticsPopupScene(IdentityNameAuthClass.StatisticsPopupScene.recharge)
          IdentityNameAuthClass:IdentityNameAuthStatistics(3, {
            playSelect = btn == "left" and 1 or 2
          })
        end
      end)
    end)
    local code, ok = threadpool:wait("msgbox", 86400)
    if code == ErrorCode.OK and ok == true then
      if checkAndShowRealNameAuthFrame then
        checkAndShowRealNameAuthFrame(0, false, function()
        end)
      elseif ShowIdentityNameAuthFrame then
        local adsType = RealNameFunc and RealNameFunc.isShowIdentityNameAuth and RealNameFunc:isShowIdentityNameAuth(8)
        if adsType then
          ShowIdentityNameAuthFrame(nil, nil, nil, nil, nil, adsType, true)
        else
          ShowIdentityNameAuthFrame()
        end
      else
        local ui = getglobal("RealNameAuthFrame")
        if ui then
          ui:Show()
        end
      end
    end
  end,
  check_haiwai_addcoin = function(self)
    local account = self.account
    local env = utils.env
    print("check_haiwai_addcoin", env, IsIosPlatform(), get_game_lang(), account:recharge_minimoney_total(), account.svrinfo.country)
    if (10 == env or 12 == env or 1 == env) and IsIosPlatform() and get_game_lang() == 0 and account and account.svrinfo and account.svrinfo.country and "CN" == account.svrinfo.country then
      local coin = account:recharge_minimoney_total()
      if 5000 <= coin then
        return false
      end
    end
    return true
  end,
  check_recharge_limit = function(self, apiidlist, age, amount, city)
    local env = utils.env or 0
    local account = self.account
    local leveldb = account.leveldb
    if not city or city == "" then
      city = "unknown"
    end
    if 0 == env or 1 == env or 2 == env then
      local limit_rule = ns_version.anti_addiction and ns_version.anti_addiction.limit_rule
      if limit_rule then
        for k, v in ipairs(limit_rule) do
          local apiids_limit = delegate(function()
            for index, apiid in ipairs(apiidlist) do
              if v.apiids then
                local finder_ = "," .. apiid .. ","
                local ret = string.find("," .. v.apiids .. ",", finder_)
                if ret then
                  return true
                else
                  return false
                end
              elseif v.apiids_no then
                local finder_ = "," .. apiid .. ","
                local ret = string.find("," .. v.apiids_no .. ",", finder_)
                if ret then
                  return false
                else
                  return true
                end
              end
            end
            return true
          end)
          local city_limit = delegate(function()
            if v.city then
              if v.city == "*" then
                return true
              end
              local finder_ = "," .. city .. ","
              local ret = string.find("," .. v.city .. ",", finder_)
              if ret then
                return true
              else
                return false
              end
            elseif v.city_no then
              local finder_ = "," .. city .. ","
              local ret = string.find("," .. v.city_no .. ",", finder_)
              if ret then
                return false
              else
                return true
              end
            end
            return true
          end)
          if city_limit and apiids_limit then
            local stage_minimoney = 0
            if leveldb and leveldb.stage_recharge and type(leveldb.stage_recharge) == "table" then
              stage_minimoney = leveldb.stage_recharge.stage_minimoney
            end
            local displace = client_M.policyAgeControlConfig and client_M.policyAgeControlConfig.policyAgeControlurl and client_M.policyAgeControlConfig.policyAgeControlurl.displace or 10
            local account = self.account
            local money = account:recharge_minimoney_total() / displace
            local stage_money = stage_minimoney / displace
            if v.age_control then
              local age_control = v.age_control
              for k, v in ipairs(age_control) do
                print("check_recharge_moneyage policyAgeControl= v.age.min=", v.age.min, "v.age.max", v.age.max)
                if v.age and age >= v.age.min and age <= v.age.max then
                  if v.pay and v.pay.once and amount > v.pay.once then
                    print("check_recharge_moneyage once ")
                    if GameModeShowPayLimitHint then
                      GameModeShowPayLimitHint(AccountGameModeEnum.PayHintType.ONCE)
                    else
                      local msg = "\228\186\178\231\136\177\231\154\132\229\176\143\228\188\153\228\188\180,\230\132\159\232\176\162\230\130\168\229\175\185\232\191\183\228\189\160\228\184\150\231\149\140\228\184\128\231\155\180\228\187\165\230\157\165\231\154\132\229\150\156\231\136\177\228\184\142\230\148\175\230\140\129,\232\175\183\230\156\170\230\136\144\229\185\180\231\154\132\230\130\168\233\128\130\229\186\166\229\168\177\228\185\144,\231\144\134\230\128\167\230\182\136\232\180\185!"
                      self:msgbox(msg)
                    end
                    return false
                  end
                  local AccountCreateTime = account.Account and account.Account.AccountCreateTime or 0
                  if v.pay and v.pay.acc_createtime_limit and type(v.pay.acc_createtime_limit) == "string" then
                    local acclimit = utils.split(v.pay.acc_createtime_limit, "-")
                    if acclimit then
                      local tlimit = os.time({
                        year = tonumber(acclimit[1]),
                        month = tonumber(acclimit[2]),
                        day = tonumber(acclimit[3])
                      })
                      if tlimit and AccountCreateTime and AccountCreateTime > tlimit and v.pay and v.pay.amount and money + amount > v.pay.amount then
                        print("acc_createtime_limit check_recharge_moneyage amount ")
                        if GameModeShowPayLimitHint then
                          GameModeShowPayLimitHint(AccountGameModeEnum.PayHintType.AMOUNT)
                        else
                          local msg = "\228\186\178\231\136\177\231\154\132\229\176\143\228\188\153\228\188\180,\230\132\159\232\176\162\230\130\168\229\175\185\232\191\183\228\189\160\228\184\150\231\149\140\228\184\128\231\155\180\228\187\165\230\157\165\231\154\132\229\150\156\231\136\177\228\184\142\230\148\175\230\140\129,\232\175\183\230\156\170\230\136\144\229\185\180\231\154\132\230\130\168\233\128\130\229\186\166\229\168\177\228\185\144,\231\144\134\230\128\167\230\182\136\232\180\185!"
                          self:msgbox(msg)
                        end
                        return false
                      end
                    end
                  end
                  if v.pay and v.pay.amount and money > v.pay.amount then
                    print("check_recharge_moneyage amount ")
                    if GameModeShowPayLimitHint then
                      GameModeShowPayLimitHint(AccountGameModeEnum.PayHintType.AMOUNT)
                    else
                      local msg = "\228\186\178\231\136\177\231\154\132\229\176\143\228\188\153\228\188\180,\230\132\159\232\176\162\230\130\168\229\175\185\232\191\183\228\189\160\228\184\150\231\149\140\228\184\128\231\155\180\228\187\165\230\157\165\231\154\132\229\150\156\231\136\177\228\184\142\230\148\175\230\140\129,\232\175\183\230\156\170\230\136\144\229\185\180\231\154\132\230\130\168\233\128\130\229\186\166\229\168\177\228\185\144,\231\144\134\230\128\167\230\182\136\232\180\185!"
                      self:msgbox(msg)
                    end
                    return false
                  end
                  if v.pay and v.pay.history and 0 < stage_money and stage_money > v.pay.history then
                    print("check_recharge_moneyage stage_minimoney ")
                    if GameModeShowPayLimitHint then
                      GameModeShowPayLimitHint(AccountGameModeEnum.PayHintType.HISTORY)
                    else
                      local msg = "\228\186\178\231\136\177\231\154\132\229\176\143\228\188\153\228\188\180\239\188\140\230\132\159\232\176\162\230\130\168\229\175\185\232\191\183\228\189\160\228\184\150\231\149\140\228\184\128\231\155\180\228\187\165\230\157\165\231\154\132\229\150\156\231\136\177\228\184\142\230\148\175\230\140\129\239\188\140\230\130\168\231\154\132\229\133\133\229\128\188\233\135\145\233\162\157\229\183\178\232\190\190\228\184\138\233\153\144\239\188\140\232\175\183\230\156\170\230\136\144\229\185\180\231\154\132\230\130\168\233\128\130\229\186\166\229\168\177\228\185\144\239\188\140\231\144\134\230\128\167\230\182\136\232\180\185\239\188\129"
                      self:msgbox(msg)
                    end
                    return false
                  end
                end
              end
            end
          end
        end
        return true
      end
    end
    local msg = "\228\186\178\231\136\177\231\154\132\229\176\143\228\188\153\228\188\180,\230\132\159\232\176\162\230\130\168\229\175\185\232\191\183\228\189\160\228\184\150\231\149\140\228\184\128\231\155\180\228\187\165\230\157\165\231\154\132\229\150\156\231\136\177\228\184\142\230\148\175\230\140\129,\232\175\183\233\135\141\230\150\176\231\153\187\229\189\149\229\134\141\229\133\133\229\128\188\239\188\129"
    self:msgbox(msg)
    return false
  end,
  parents_guard_recharge = function(self, amount)
    if ns_version and ns_version.parents_guard and true == ns_version.parents_guard then
      local seq = gen_gid()
      local url = mapservice.getserver() .. "/miniw/anti_addiction?cmd=get_anti_addiction_info&uin=" .. self.Uin
      local curTime = AccountManager:getSvrTime() or os.time()
      local token = self.Uin .. "#LY1006#" .. curTime .. "#get_anti_addiction_info#"
      token = gFunc_getmd5(token)
      url = "http://120.24.64.132:8087/miniw/anti_addiction?time=" .. curTime .. "&uin=" .. self.Uin .. "&ver=" .. LuaInterface:getCltVersion() .. "&cmd=get_anti_addiction_info&token=" .. token .. "&json=1"
      if utils.env == 0 then
        url = mapservice.getserver() .. "/miniw/anti_addiction?time=" .. curTime .. "&uin=" .. self.Uin .. "&ver=" .. LuaInterface:getCltVersion() .. "&cmd=get_anti_addiction_info&token=" .. token .. "&json=1"
      end
      while not ns_http do
        threadpool:wait(0)
      end
      ns_http.func.rpc_string_raw(url, function(ret)
        threadpool:notify(seq, ErrorCode.OK, ret)
      end, nil, 2)
      local code, http_result = threadpool:wait(seq, 5, tick)
      local ok, ret_msg
      if code == ErrorCode.OK then
        ok, ret_msg = pcall(JSON.decode, JSON, http_result)
      else
        return true, end_time
      end
      if ok and ret_msg and ret_msg.ret == 0 and ret_msg.data then
        if ret_msg.data.money_type == -1 then
          return true
        end
        if ret_msg.data.money_type == 1 then
          local account = self.account
          local day_recharge = ret_msg.data.money.single
          local month_recharge = ret_msg.data.money.month
          local displace = client_M.policyAgeControlConfig and client_M.policyAgeControlConfig.policyAgeControlurl and client_M.policyAgeControlConfig.policyAgeControlurl.displace or 10
          local month_money = account:recharge_minimoney_total() / displace
          local day_money = 0
          local leveldb = account.leveldb
          if leveldb.recharge_curday then
            local curTime = AccountManager:getSvrTime() or os.time()
            local cdate = os.date("%Y%m%d", curTime)
            if leveldb.recharge_curday and leveldb.recharge_curday.day == cdate then
              day_money = leveldb.recharge_curday.minimoney / displace
            end
          end
          local tips = "\229\143\151\229\136\176\232\191\183\228\189\160\229\174\136\230\138\164\231\155\145\231\174\161\239\188\140\230\130\168\230\151\160\230\179\149\231\187\167\231\187\173\229\133\133\229\128\188\n\n\232\167\132\229\136\153\n\229\141\149\230\151\165\229\133\133\229\128\188\228\184\138\233\153\144" .. day_recharge .. "\n\229\141\149\230\156\136\229\133\133\229\128\188\228\184\138\233\153\144" .. month_recharge .. [[


]]
          if day_recharge < day_money + amount then
            if OpenParentsGuardFrame then
              OpenParentsGuardFrame(tips, false)
            else
              self:msgbox(tips)
            end
            return false
          end
          if month_recharge < month_money + amount then
            if OpenParentsGuardFrame then
              OpenParentsGuardFrame(tips, false)
            else
              self:msgbox(tips)
            end
            return false
          end
        end
      end
    end
    return true
  end,
  check_unrealname_can_recharge = function(self, apiidlist, amount, city)
    local env = utils.env or 0
    local stage_minimoney = 0
    if not city or city == "" then
      city = "unknown"
    end
    local leveldb = self.account.leveldb
    if leveldb and leveldb.stage_recharge and type(leveldb.stage_recharge) == "table" then
      stage_minimoney = leveldb.stage_recharge.stage_minimoney
    end
    if 0 == env or 1 == env or 2 == env then
      local displace = client_M.policyAgeControlConfig and client_M.policyAgeControlConfig.policyAgeControlurl and client_M.policyAgeControlConfig.policyAgeControlurl.displace or 10
      local account = self.account
      local money = account:recharge_minimoney_total() / displace
      local stage_money = stage_minimoney / displace
      if ns_version and ns_version.anti_addiction and ns_version.anti_addiction.unrealname_recharge then
        local unrealname_cfg = ns_version.anti_addiction.unrealname_recharge
        if unrealname_cfg then
          local apiids_limit = delegate(function()
            for index, apiid in ipairs(apiidlist) do
              if unrealname_cfg.apiids then
                local finder_ = "," .. apiid .. ","
                local ret = string.find("," .. unrealname_cfg.apiids .. ",", finder_)
                if ret then
                  return true
                else
                  return false
                end
              elseif unrealname_cfg.apiids_no then
                local finder_ = "," .. apiid .. ","
                local ret = string.find("," .. unrealname_cfg.apiids_no .. ",", finder_)
                if ret then
                  return false
                else
                  return true
                end
              end
            end
            return true
          end)
          local city_limit = delegate(function()
            if unrealname_cfg.city then
              if unrealname_cfg.city == "*" then
                return true
              end
              local finder_ = "," .. city .. ","
              local ret = string.find("," .. unrealname_cfg.city .. ",", finder_)
              if ret then
                return true
              else
                return false
              end
            elseif unrealname_cfg.city_no then
              local finder_ = "," .. city .. ","
              local ret = string.find("," .. unrealname_cfg.city_no .. ",", finder_)
              if ret then
                return false
              else
                return true
              end
            end
            return true
          end)
          if city_limit and apiids_limit then
            if unrealname_cfg.pay and unrealname_cfg.pay.once and amount > unrealname_cfg.pay.once then
              print("check_recharge_moneyage once ")
              if GameModeShowPayLimitHint then
                GameModeShowPayLimitHint(AccountGameModeEnum.PayHintType.UNAUTH)
              else
                local msg = "\231\148\177\228\186\142\230\130\168\230\156\170\229\174\140\230\136\144\229\174\158\229\144\141\232\174\164\232\175\129\239\188\140\229\133\133\229\128\188\229\143\151\229\136\176\233\153\144\229\136\182\239\188\140\232\175\183\229\174\140\230\136\144\229\174\158\229\144\141\232\174\164\232\175\129\229\144\142\233\135\141\232\175\149!"
                self:msgbox(msg)
              end
              return false
            end
            if unrealname_cfg.pay and unrealname_cfg.pay.amount and money > unrealname_cfg.pay.amount then
              print("check_recharge_moneyage amount ")
              if GameModeShowPayLimitHint then
                GameModeShowPayLimitHint(AccountGameModeEnum.PayHintType.UNAUTH)
              else
                local msg = "\231\148\177\228\186\142\230\130\168\230\156\170\229\174\140\230\136\144\229\174\158\229\144\141\232\174\164\232\175\129\239\188\140\229\133\133\229\128\188\229\143\151\229\136\176\233\153\144\229\136\182\239\188\140\232\175\183\229\174\140\230\136\144\229\174\158\229\144\141\232\174\164\232\175\129\229\144\142\233\135\141\232\175\149!"
                self:msgbox(msg)
              end
              return false
            end
            if unrealname_cfg.pay and unrealname_cfg.pay.history and 0 < stage_money and stage_money > unrealname_cfg.pay.history then
              print("check_recharge_moneyage stage_minimoney ")
              print("check_recharge_moneyage amount ")
              if GameModeShowPayLimitHint then
                GameModeShowPayLimitHint(AccountGameModeEnum.PayHintType.UNAUTH)
              else
                local msg = "\231\148\177\228\186\142\230\130\168\230\156\170\229\174\140\230\136\144\229\174\158\229\144\141\232\174\164\232\175\129\239\188\140\229\133\133\229\128\188\229\143\151\229\136\176\233\153\144\229\136\182\239\188\140\232\175\183\229\174\140\230\136\144\229\174\158\229\144\141\232\174\164\232\175\129\229\144\142\233\135\141\232\175\149\239\188\129"
                self:msgbox(msg)
              end
              return false
            end
            return true
          end
        end
      end
    end
    local msg = "\230\132\159\232\176\162\230\130\168\231\154\132\229\150\156\231\136\177\228\184\142\230\148\175\230\140\129,\229\155\189\229\174\182\230\179\149\229\190\139\230\179\149\232\167\132\232\166\129\230\177\130,\230\156\170\229\174\158\229\144\141\232\174\164\232\175\129\228\184\141\232\131\189\229\133\133\229\128\188.\232\175\183\229\133\136\229\174\158\229\144\141\232\174\164\232\175\129\229\134\141\229\133\133\229\128\188!"
    local days = AccountManager:get_idcard_auth_count_for_today()
    if 0 < days then
      self:authbox(msg)
    else
      self:msgbox(msg)
    end
    return false
  end,
  check_special_recharge_limit = function(self, apiidlist, age, amount, city)
    local env = utils.env or 0
    local account = self.account
    local leveldb = account.leveldb
    if not city or city == "" then
      city = "unknown"
    end
    if 0 == env or 1 == env or 2 == env then
      local limit_rule = ns_version.anti_addiction and ns_version.anti_addiction.special_limit_rule
      if limit_rule then
        for k, v in ipairs(limit_rule) do
          local apiids_limit = delegate(function()
            for index, apiid in ipairs(apiidlist) do
              if v.apiids then
                local finder_ = "," .. apiid .. ","
                local ret = string.find("," .. v.apiids .. ",", finder_)
                if ret then
                  return true
                else
                  return false
                end
              elseif v.apiids_no then
                local finder_ = "," .. apiid .. ","
                local ret = string.find("," .. v.apiids_no .. ",", finder_)
                if ret then
                  return false
                else
                  return true
                end
              end
            end
            return true
          end)
          local city_limit = delegate(function()
            if v.city then
              if v.city == "*" then
                return true
              end
              local finder_ = "," .. city .. ","
              local ret = string.find("," .. v.city .. ",", finder_)
              if ret then
                return true
              else
                return false
              end
            elseif v.city_no then
              local finder_ = "," .. city .. ","
              local ret = string.find("," .. v.city_no .. ",", finder_)
              if ret then
                return false
              else
                return true
              end
            end
            return true
          end)
          if city_limit and apiids_limit then
            local stage_minimoney = 0
            if leveldb and leveldb.stage_recharge and type(leveldb.stage_recharge) == "table" then
              stage_minimoney = leveldb.stage_recharge.stage_minimoney
            end
            local displace = client_M.policyAgeControlConfig and client_M.policyAgeControlConfig.policyAgeControlurl and client_M.policyAgeControlConfig.policyAgeControlurl.displace or 10
            local account = self.account
            local money = account:recharge_minimoney_total() / displace
            local stage_money = stage_minimoney / displace
            if v.age_control then
              local age_control = v.age_control
              for k, v in ipairs(age_control) do
                print("check_recharge_moneyage policyAgeControl= v.age.min=", v.age.min, "v.age.max", v.age.max)
                if v.age and age >= v.age.min and age <= v.age.max then
                  if v.pay and v.pay.once and amount > v.pay.once then
                    print("check_recharge_moneyage once ")
                    if GameModeShowPayLimitHint then
                      GameModeShowPayLimitHint(AccountGameModeEnum.PayHintType.SPECIAL)
                    else
                      local msg = "\228\186\178\231\136\177\231\154\132\229\176\143\228\188\153\228\188\180,\230\132\159\232\176\162\230\130\168\229\175\185\232\191\183\228\189\160\228\184\150\231\149\140\228\184\128\231\155\180\228\187\165\230\157\165\231\154\132\229\150\156\231\136\177\228\184\142\230\148\175\230\140\129,\232\175\183\230\156\170\230\136\144\229\185\180\231\154\132\230\130\168\233\128\130\229\186\166\229\168\177\228\185\144,\231\144\134\230\128\167\230\182\136\232\180\185!"
                      self:msgbox(msg)
                    end
                    return false
                  end
                  if v.pay and v.pay.amount and money > v.pay.amount then
                    print("check_recharge_moneyage amount ")
                    if GameModeShowPayLimitHint then
                      GameModeShowPayLimitHint(AccountGameModeEnum.PayHintType.SPECIAL)
                    else
                      local msg = "\228\186\178\231\136\177\231\154\132\229\176\143\228\188\153\228\188\180,\230\132\159\232\176\162\230\130\168\229\175\185\232\191\183\228\189\160\228\184\150\231\149\140\228\184\128\231\155\180\228\187\165\230\157\165\231\154\132\229\150\156\231\136\177\228\184\142\230\148\175\230\140\129,\232\175\183\230\156\170\230\136\144\229\185\180\231\154\132\230\130\168\233\128\130\229\186\166\229\168\177\228\185\144,\231\144\134\230\128\167\230\182\136\232\180\185!"
                      self:msgbox(msg)
                    end
                    return false
                  end
                  if v.pay and v.pay.history and 0 < stage_money and stage_money > v.pay.history then
                    print("check_recharge_moneyage stage_minimoney ")
                    if GameModeShowPayLimitHint then
                      GameModeShowPayLimitHint(AccountGameModeEnum.PayHintType.SPECIAL)
                    else
                      local msg = "\228\186\178\231\136\177\231\154\132\229\176\143\228\188\153\228\188\180\239\188\140\230\132\159\232\176\162\230\130\168\229\175\185\232\191\183\228\189\160\228\184\150\231\149\140\228\184\128\231\155\180\228\187\165\230\157\165\231\154\132\229\150\156\231\136\177\228\184\142\230\148\175\230\140\129\239\188\140\230\130\168\231\154\132\229\133\133\229\128\188\233\135\145\233\162\157\229\183\178\232\190\190\228\184\138\233\153\144\239\188\140\232\175\183\230\156\170\230\136\144\229\185\180\231\154\132\230\130\168\233\128\130\229\186\166\229\168\177\228\185\144\239\188\140\231\144\134\230\128\167\230\182\136\232\180\185\239\188\129"
                      self:msgbox(msg)
                    end
                    return false
                  end
                end
              end
            end
          end
        end
        return true
      end
    end
    local msg = "\228\186\178\231\136\177\231\154\132\229\176\143\228\188\153\228\188\180,\230\132\159\232\176\162\230\130\168\229\175\185\232\191\183\228\189\160\228\184\150\231\149\140\228\184\128\231\155\180\228\187\165\230\157\165\231\154\132\229\150\156\231\136\177\228\184\142\230\148\175\230\140\129,\232\175\183\233\135\141\230\150\176\231\153\187\229\189\149\229\134\141\229\133\133\229\128\188\239\188\129"
    self:msgbox(msg)
    return false
  end,
  check_realname_auth_v2 = function(self, amount)
    local ApiID = LuaInterface:getApiId()
    local env = utils.env or 0
    if 10 <= env or 300 < ApiID and ApiID ~= 999 then
      return true
    end
    if gIsSingleGame then
      return true
    end
    local account = self.account
    if not account then
      return false
    end
    local svrinfo = account.svrinfo
    local city = svrinfo and svrinfo.city
    local def = AccountManager:get_antiaddiction_def(ApiID)
    if not def then
      return true
    end
    if def.Auth and def.Auth == 0 then
      return true
    end
    local idcard_info = AccountManager:idcard_info()
    if AccountManager:realname_state() == 1 then
      local age = idcard_info.age or 0
      local cltapiid = LuaInterface:getApiId()
      local svrapiid = self.account.Account.ApiID
      print("check_realname_auth_v2 \229\183\178\231\187\143\232\174\164\232\175\129  age1=", age, " svrapiid=", svrapiid, "cltapiid=", cltapiid, " idcardinfo=", idcard_info, " amount=", amount, "city=", city or "")
      if idcard_info.serverauth or idcard_info.idcardtype and 1 < idcard_info.idcardtype then
        return self:check_special_recharge_limit({svrapiid, cltapiid}, age, amount, city)
      else
        return self:check_recharge_limit({svrapiid, cltapiid}, age, amount, city)
      end
    else
      print("check_realname_auth_v2 \230\156\170\232\174\164\232\175\129 ")
      local svrinfo = account.svrinfo
      local runtime = svrinfo and svrinfo.runtime
      local realname = runtime and runtime.realname
      local cltapiid = LuaInterface:getApiId()
      local svrapiid = self.account.Account.ApiID
      print("check_realname_auth_v2 \230\156\170\232\174\164\232\175\129  cltapiid=", cltapiid, " svrapiid=", svrapiid, " amount=", amount, "city=", city or "")
      return self:check_unrealname_can_recharge({svrapiid, cltapiid}, amount, city)
    end
  end,
  check_realname_auth = function(self, amount)
    do return self:policy_limit_recharge(amount) end
    if gIsSingleGame then
      return false
    end
    local env = utils.env
    print("111111 check_realname_auth env = ", env)
    if 10 <= env then
      if not self:check_haiwai_addcoin() then
        if GameModeShowPayLimitHint and AccountGameModeEnum and AccountGameModeEnum.PayHintType and AccountGameModeEnum.PayHintType.IOSDIPOSvr then
          GameModeShowPayLimitHint(AccountGameModeEnum.PayHintType.IOSDIPOSvr)
          print("check_haiwai_addcoin GameModeShowPayLimitHint true")
        else
          local msg = "\230\160\185\230\141\174\229\129\165\229\186\183\228\191\157\230\138\164\232\167\132\229\136\153\239\188\140\230\130\168\230\175\143\230\156\136\231\180\175\232\174\161\229\133\133\229\128\188\233\135\145\233\162\157\229\183\178\232\190\190\229\136\176\233\153\144\233\162\157\239\188\140\232\175\183\233\128\130\229\186\166\229\168\177\228\185\144\239\188\140\231\144\134\230\128\167\230\182\136\232\180\185\227\128\130"
          print("check_haiwai_addcoin GameModeShowPayLimitHint false")
          self:msgbox(msg)
        end
        return false
      end
      return true
    end
    local CltVersion = LuaInterface:getCltVersion()
    if CltVersion < 7168 then
      return true
    end
    local account = self.account
    if not account then
      return false
    end
    do
      local svrinfo = account.svrinfo
      local runtime = svrinfo and svrinfo.runtime
      if runtime and runtime.realname and runtime.realname.auth == true then
        return self:check_realname_auth_v2(amount)
      end
    end
    do
      local msg = "\228\186\178\231\136\177\231\154\132\229\176\143\228\188\153\228\188\180,\230\132\159\232\176\162\230\130\168\229\175\185\232\191\183\228\189\160\228\184\150\231\149\140\228\184\128\231\155\180\228\187\165\230\157\165\231\154\132\229\150\156\231\136\177\228\184\142\230\148\175\230\140\129,\232\175\183\233\135\141\230\150\176\231\153\187\229\189\149\229\134\141\229\133\133\229\128\188\239\188\129"
      self:msgbox(msg)
      return false
    end
    local ApiID = LuaInterface:getApiId()
    print("222222 check_realname_auth env = ", env, " ApiID = ", ApiID)
    if ApiID == 3 or ApiID == 7 or ApiID == 11 or ApiID == 34 then
      return true
    end
    if (ApiID == 121 or ApiID == 122 or ApiID == 126 or isQQGamePc()) and GetClientInfo():getAudit() == 1 then
      print("qq\229\164\167\229\142\133, 4399 7k7k 360 \229\174\158\229\144\141\232\174\164\232\175\129\232\191\135\228\186\134")
      return true
    end
    local def = AccountManager:get_antiaddiction_def(ApiID)
    if not def then
      return true
    end
    if not def.Auth or def.Auth ~= 1 then
      return true
    end
    print("333333 check_realname_auth env = ", env, " ApiID = ", ApiID)
    local idcard_info = AccountManager:idcard_info()
    print("444444 check_realname_auth env = ", env, " ApiID = ", ApiID, " idcard_info : ", idcard_info)
    if AccountManager:realname_state() == 1 then
      print("555555 check_realname_auth env = ", env, " ApiID = ", ApiID, " idcard_info : ", idcard_info, " \232\174\164\232\175\129\232\191\135\228\186\134")
      return true
    end
    self:statics_for_today_dot("shopsvr.order_new")
    local count = self:statics_for_today_get("shopsvr.order_new")
    print("666666 check_realname_auth env = ", env, " ApiID = ", ApiID, " \232\174\162\229\141\149\230\172\161\230\149\176 : ", count)
    if count <= 1 then
      if checkAndShowRealNameAuthFrame then
        checkAndShowRealNameAuthFrame(0, false, function()
        end)
      elseif ShowIdentityNameAuthFrame then
        local adsType = RealNameFunc and RealNameFunc.isShowIdentityNameAuth and RealNameFunc:isShowIdentityNameAuth(8)
        if adsType then
          ShowIdentityNameAuthFrame(nil, nil, nil, nil, nil, adsType, true)
        else
          ShowIdentityNameAuthFrame()
        end
      else
        local ui = getglobal("RealNameAuthFrame")
        if ui then
          ui:Show()
        end
      end
      return false
    end
    local minicoin = account:recharge_minicoin_total() or 0
    print("777777 check_realname_auth env = ", env, " ApiID = ", ApiID, " \229\133\133\229\128\188\232\191\183\228\189\160\229\184\129 : ", minicoin)
    if minicoin <= 10000 then
      return true
    end
    print("888888 check_realname_auth env = ", env, " ApiID = ", ApiID, " \229\143\150\230\182\136\229\133\133\229\128\188 ")
    ShowGameTips(GetS(4835), 3)
    return false
  end,
  policy_limit_recharge = function(self, pay_money)
    local recharge_flag = true
    local msg = "\230\160\185\230\141\174\229\129\165\229\186\183\228\191\157\230\138\164\232\167\132\229\136\153\239\188\140\231\148\177\228\186\142\230\130\168\231\154\132\229\185\180\233\190\132\228\184\141\230\187\1618\229\145\168\229\178\129\239\188\140\230\154\130\230\151\182\230\151\160\230\179\149\228\184\186\228\189\160\230\143\144\228\190\155\229\133\133\229\128\188\230\156\141\229\138\161\227\128\130"
    local ApiID = LuaInterface:getApiId()
    local account = self.account
    local leveldb = account.leveldb
    local displace = client_M.policyAgeControlConfig and client_M.policyAgeControlConfig.policyAgeControlurl and client_M.policyAgeControlConfig.policyAgeControlurl.displace or 10
    local money = account:recharge_minimoney_total() / displace
    if ns_version and ns_version.limit_rule_recharge_open and 1 == ns_version.limit_rule_recharge_open then
      local limit_rule = ns_version.limit_rule_recharge.limit_rule
      local apiid_no = limit_rule.apiid_no
      for i = 1, #apiid_no do
        if apiid_no[i] == ApiID then
          return true
        end
      end
      local code, info = AccountManager:realname_get_age()
      local age = 0
      if code == ErrorCode.OK and info and info.status == "authed" then
        age = info.age or 0
      else
      end
      if age <= limit_rule.pay_min_age then
        recharge_flag = false
        msg = limit_rule.pay_min_age_tips or "\228\186\178\231\136\177\231\154\132\229\134\146\233\153\169\229\174\182\239\188\140\230\160\185\230\141\174\229\155\189\229\174\182\230\184\184\230\136\143\233\152\178\230\178\137\232\191\183\232\167\132\229\174\154\239\188\140\228\184\141\229\190\151\229\144\145\228\184\141\230\187\1618\229\145\168\229\178\129\231\154\132\231\148\168\230\136\183\230\143\144\228\190\155\229\133\133\229\128\188\230\156\141\229\138\161\227\128\130"
      else
        for ilimit_rule = 1, #limit_rule do
          if age >= limit_rule[ilimit_rule].age.min and age <= limit_rule[ilimit_rule].age.max then
            if pay_money > limit_rule[ilimit_rule].pay.once then
              recharge_flag = false
              msg = "\230\160\185\230\141\174\229\129\165\229\186\183\228\191\157\230\138\164\232\167\132\229\136\153\239\188\140\230\130\168\230\175\143\230\172\161\229\133\133\229\128\188\233\135\145\233\162\157\228\184\141\229\190\151\232\182\133\232\191\135" .. limit_rule[ilimit_rule].pay.once .. "\229\133\131\239\188\140\232\175\183\233\135\141\230\150\176\233\128\137\230\139\169\229\133\133\229\128\188\233\135\145\233\162\157"
            end
            if money + pay_money > limit_rule[ilimit_rule].pay.amount then
              recharge_flag = false
              msg = "\230\160\185\230\141\174\229\129\165\229\186\183\228\191\157\230\138\164\232\167\132\229\136\153\239\188\140\230\130\168\230\175\143\230\156\136\231\180\175\232\174\161\229\133\133\229\128\188\233\135\145\233\162\157\228\184\141\229\190\151\232\182\133\232\191\135" .. limit_rule[ilimit_rule].pay.amount .. "\229\133\131\239\188\140\232\175\183\233\128\130\229\186\166\229\168\177\228\185\144\239\188\140\231\144\134\230\128\167\230\182\136\232\180\185"
            end
            break
          end
        end
      end
    end
    if recharge_flag == false then
      self:msgbox(msg)
    end
    return recharge_flag
  end,
  pay = function(self, productName, amount, productId, payType, serverNotify, businessCode)
    print("new PlatformSdkManager::pay")
    if AccountManager.data_update then
      AccountManager:data_update()
    end
    local account = self.account
    if account.order_info then
      local orderid = account.order_info.OrderID
      local code = self:remote_call("shopsvr", "order_check", orderid)
      if code ~= ErrorCode.OK or code ~= ErrorCode.PRECHECK_ORDER_CANCEL then
        return -999, "order_check_fail"
      end
      account.order_info = nil
    end
    if false == self:policy_limit_recharge(amount) then
      return ErrorCode.FAILED, "policy_limit_recharge_fail"
    end
    if false == self:parents_guard_recharge(amount) then
      return ErrorCode.FAILED, "parents_guard_recharge_fail"
    end
    serverNotify = serverNotify or 0
    businessCode = businessCode or ""
    local apiId = GetClientInfo():GetAppId()
    local ext = {ApiID = apiId}
    if apiId == 21 or apiId == 47 then
      local Prepay_id = GetClientInfo():setPayExtendParamsToSdk(0)
      local Signature = GetClientInfo():setPayExtendParamsToSdk(1)
      local strext = GetClientInfo():setPayExtendParamsToSdk(2)
      ext = {
        Prepay_id = Prepay_id,
        Signature = Signature,
        strext = strext,
        ApiID = apiId
      }
    else
      local Prepay_id, Signature, strext, b
      b, Prepay_id, Signature, strext = GetClientInfo():setPayExtendParamsByQQ(Prepay_id, Signature, strext)
      if b then
        ext = {
          Prepay_id = Prepay_id,
          Signature = Signature,
          strext = strext,
          ApiID = apiId
        }
      end
    end
    ext.device_id = GetClientInfo():getDeviceID() or ""
    ext.channel = GetClientInfo():getApiId() or "nil"
    ext.lang = get_game_lang()
    ext.country = get_game_country() or "nil"
    ext.country_os = get_game_country_os()
    local code, info = self:remote_call("shopsvr", "order_new", amount, serverNotify, businessCode, ext)
    if code ~= ErrorCode.OK then
      return code, "order_new_fail"
    end
    account.order_info = info
    local enableQrPay = false
    if type(SdkManager.isQrPayEnabled) == "function" then
      enableQrPay = SdkManager:isQrPayEnabled()
    end
    if account.second_order_info then
      account.second_order_info = nil
    end
    local second_code, second_info
    if enableQrPay then
      second_code, second_info = self:remote_call("shopsvr", "order_new", amount, serverNotify, businessCode, ext)
      if second_code == ErrorCode.OK then
        account.second_order_info = second_info
      end
    end
    AccountManager:getAccountData():setPayExtendParamsToServer(0, info.ext.Prepay_id)
    AccountManager:getAccountData():setPayExtendParamsToServer(1, info.ext.Signature)
    AccountManager:getAccountData():setPayExtendParamsToServer(2, info.ext.strext)
    local Account = account and account.Account
    local Uin = Account and Account.Uin or 0
    local sid = string.format("%d_%d", Uin, threadpool:msec())
    if type(SdkManager.payToNew2) == "function" then
      if enableQrPay and account.second_order_info then
        SdkManager:payToNew2(info.order.OrderID, productName, amount, productId, payType, sid, second_info.order.OrderID)
      else
        SdkManager:payToNew2(info.order.OrderID, productName, amount, productId, payType, sid)
      end
      SdkManager:td_recharge(sid)
    else
      SdkManager:payToNew(info.order.OrderID, productName, amount, productId, payType)
    end
    return code, "pay_finish_ok"
  end,
  td_recharge = function(self, sid)
    threadpool:work(function()
      local account = self.account
      local Account = account and account.Account
      local Uin = Account and Account.Uin
      if not Uin then
        return
      end
      local MiniCoin = Account and Account.MiniCoin
      if not MiniCoin then
        return
      end
      if threadpool:waitting(client_M.recharge_event_id) then
        threadpool:notify(client_M.recharge_event_id, ErrorCode.FAILED)
      end
      local ok = threadpool:wait(client_M.recharge_event_id, 300)
      if not ok or ok ~= ErrorCode.OK then
        return
      end
      if StatisticsOnChargeSuccess then
        StatisticsOnChargeSuccess(sid)
      end
    end)
  end
}, class.ManagerBase)
