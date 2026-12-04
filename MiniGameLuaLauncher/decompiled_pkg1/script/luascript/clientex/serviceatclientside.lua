local class = _G.class
if not class then
  return
end
local container = _G.container
require("luascript.clientEx.ManagerBase")
return class.define("ServiceAtClientSide", {
  ClientMgr = nil,
  AccountManager = nil,
  BuddyManager = nil,
  HomeChestMgr = nil,
  SdkManager = nil,
  CSMgr = nil,
  UIActorBodyManager = nil,
  uiroot = nil,
  listeners = {},
  OnlineNoticeNum = 0,
  account = {
    get = function(self)
      return self.AccountManager and self.AccountManager.account or nil
    end
  },
  gm = nil,
  OnCreate = function(self)
    print("ClientService OnCreate Called ......")
  end,
  OnInit = function(self)
    if GetClientInfo():isPureServer() == true then
      return
    end
    if container.cfg.debug and LuaInterface:ispc() then
      self.gm = class.GM.new(self)
    end
    local blockmsg = {
      "hasVersionParamsLoaded",
      "getVersionParamInt",
      "getChestInfo",
      "getChestInfosNum",
      "getSvrTime",
      "getAccountData",
      "getItemIcon",
      "getOfflineChat",
      "getUin",
      "getNoviceGuideState",
      "getMyWorldList",
      "getApiId",
      "isPC",
      "getPlatform",
      "getMultiPlayer",
      "getNullItemIcon",
      "isMobile",
      "is7k7kVip",
      "is7k7kYearVip",
      "getSelfChestTreeInfo",
      "getVisitInfo",
      "check_chest_bonus",
      "getWorms",
      "getWater",
      "useTpRealNameAuth",
      "get_time_since_online",
      "get_chest_traderdef",
      "get_chest_trader_info",
      "getWeGamePayformentResult",
      "AdvertisementsLoadStatus",
      "getGameData",
      "SteamAuthorizeResult",
      "get_network_delay",
      "getNetworkState",
      "getNetworkCardState",
      "get_time_since_create",
      "OperationVipInfo",
      "OperationUnlockItemFlag",
      "OperationUnlockHorse",
      "OperationAccountItem",
      "getAccountData",
      "getRoleSkinModel",
      "skin_can_show",
      "getPointBody"
    }
    for i, v in ipairs(blockmsg) do
      blockmsg[v] = true
    end
    if type(_G.AccountManager) == "table" then
      local tbl = _G.AccountManager
      _G.AccountManager = _G.AccountManager.origin
      tbl:destroy()
    end
    if type(_G.AccountManager) == "userdata" then
      self.AccountManager = class.AccountManager.new(self, _G.AccountManager)
      print("Hook AccountManager, new lua class AccountManager", tostring(self.AccountManager))
      local AccountManagerSave = _G.AccountManager
      _G.AccountManager = setmetatable({origin = AccountManagerSave}, {
        __index = function(t, k)
          local hook = self.AccountManager[k]
          if hook then
            if type(hook) == "function" then
              return function(tt, ...)
                local a = {
                  ...
                }
                local s = "Hook AccountManager:" .. k .. "("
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
                local result = {
                  pcall(hook, self.AccountManager, ...)
                }
                if not result[1] then
                  print("Error", s .. "=>", result[2])
                elseif not blockmsg[k] then
                  print(s .. "=>", result[2])
                end
                return unpack(result, 2)
              end
            else
              return hook
            end
          else
            local v = AccountManagerSave[k]
            if type(v) == "function" then
              return function(tt, ...)
                local a = {
                  ...
                }
                local s = "Call C++ AccountManager:" .. k .. "("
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
                local result = {
                  pcall(v, AccountManagerSave, ...)
                }
                s = s .. "=>" .. tostring(result[2])
                if not blockmsg[k] then
                end
                if not result[1] then
                  print(result)
                else
                  return unpack(result, 2)
                end
              end
            else
              return v
            end
          end
        end
      })
      print("AccountManager", _G.AccountManager, tostring(_G.AccountManager))
    end
    if type(_G.HomeChestMgr) == "table" then
      local tbl = _G.HomeChestMgr
      _G.HomeChestMgr = _G.HomeChestMgr.origin
      tbl:destroy()
    end
    if type(_G.HomeChestMgr) == "userdata" then
      self.HomeChestMgr = class.HomeChestMgr.new(self, _G.HomeChestMgr)
      print("Hook HomeChestMgr, new lua class HomeChestMgr", tostring(self.HomeChestMgr))
      local HomeChestMgrSave = _G.HomeChestMgr
      _G.HomeChestMgr = setmetatable({origin = HomeChestMgrSave}, {
        __index = function(t, k)
          local hook = self.HomeChestMgr[k]
          if hook then
            if type(hook) == "function" then
              return function(tt, ...)
                local a = {
                  ...
                }
                local s = "Hook HomeChestMgr:" .. k .. "("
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
                local result = {
                  pcall(hook, self.HomeChestMgr, ...)
                }
                if not result[1] then
                  print("Error", s .. "=>", result[2])
                elseif not blockmsg[k] then
                  print(s .. "=>", result[2])
                end
                return unpack(result, 2)
              end
            else
              return hook
            end
          else
            local v = HomeChestMgrSave[k]
            if type(v) == "function" then
              return function(tt, ...)
                local a = {
                  ...
                }
                local s = "Call C++ HomeChestMgr:" .. k .. "("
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
                local result = {
                  pcall(v, HomeChestMgrSave, ...)
                }
                s = s .. "=>" .. tostring(result[2])
                if not blockmsg[k] then
                  print(s)
                end
                if not result[1] then
                  print(result)
                else
                  return unpack(result, 2)
                end
              end
            else
              return v
            end
          end
        end
      })
      print("HomeChestMgr", _G.HomeChestMgr, tostring(_G.HomeChestMgr))
    end
    if type(_G.BuddyManager) == "table" then
      local tbl = _G.BuddyManager
      _G.BuddyManager = _G.BuddyManager.origin
      tbl:destroy()
    end
    if type(_G.BuddyManager) == "userdata" then
      self.BuddyManager = class.BuddyManager.new(self, _G.BuddyManager)
      print("Hook BuddyManager, new lua class BuddyManager", tostring(self.BuddyManager))
      local BuddyManagerSave = _G.BuddyManager
      _G.BuddyManager = setmetatable({origin = BuddyManagerSave}, {
        __index = function(t, k)
          local hook = self.BuddyManager[k]
          if hook then
            if type(hook) == "function" then
              return function(tt, ...)
                local a = {
                  ...
                }
                local s = "Hook BuddyManager:" .. k .. "("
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
                local result = {
                  pcall(hook, self.BuddyManager, ...)
                }
                if not result[1] then
                  print("Error", s .. "=>", result[2])
                elseif not blockmsg[k] then
                  print(s .. "=>", result[2])
                end
                return unpack(result, 2)
              end
            else
              return hook
            end
          else
            local v = BuddyManagerSave[k]
            if type(v) == "function" then
              return function(tt, ...)
                local a = {
                  ...
                }
                local s = "Call C++ BuddyManager:" .. k .. "("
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
                local result = {
                  pcall(v, BuddyManagerSave, ...)
                }
                s = s .. "=>" .. tostring(result[2])
                if not blockmsg[k] then
                  print(s)
                end
                if not result[1] then
                else
                  return unpack(result, 2)
                end
              end
            else
              return v
            end
          end
        end
      })
      print("BuddyManager", _G.BuddyManager, tostring(_G.BuddyManager))
    end
    if type(_G.ClientMgr) == "table" then
      local tbl = _G.ClientMgr
      _G.ClientMgr = _G.ClientMgr.origin
      tbl:destroy()
    end
    if type(_G.ClientMgr) == "userdata" then
      self.ClientMgr = class.ClientMgr.new(self, _G.ClientMgr)
      print("Hook ClientMgr, new lua class ClientMgr", tostring(self.ClientMgr))
      local ClientMgrSave = _G.ClientMgr
      _G.ClientMgr = setmetatable({origin = ClientMgrSave}, {
        __index = function(t, k)
          local hook = self.ClientMgr[k]
          if hook then
            if type(hook) == "function" then
              return function(tt, ...)
                local a = {
                  ...
                }
                local s = "Hook ClientMgr:" .. k .. "("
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
                local result = {
                  pcall(hook, self.ClientMgr, ...)
                }
                if not result[1] then
                  print("Error", s .. "=>", result[2])
                elseif not blockmsg[k] then
                  print(s .. "=>", result[2])
                end
                return unpack(result, 2)
              end
            else
              return hook
            end
          else
            local v = ClientMgrSave[k]
            if type(v) == "function" then
              return function(tt, ...)
                local a = {
                  ...
                }
                local s = "Call C++ ClientMgr:" .. k .. "("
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
                local result = {
                  pcall(v, ClientMgrSave, ...)
                }
                s = s .. "=>" .. tostring(result[2])
                if not blockmsg[k] then
                end
                if not result[1] then
                  print(result)
                else
                  return unpack(result, 2)
                end
              end
            else
              return v
            end
          end
        end
      })
      print("ClientMgr", _G.ClientMgr, tostring(_G.ClientMgr))
    end
    if type(_G.SdkManager) == "table" then
      local tbl = _G.SdkManager
      _G.SdkManager = _G.SdkManager.origin
      tbl:destroy()
    end
    if type(_G.SdkManager) == "userdata" then
      self.SdkManager = class.SdkManager.new(self, _G.SdkManager)
      print("Hook SdkManager, new lua class SdkManager", tostring(self.SdkManager))
      local SdkManagerSave = _G.SdkManager
      _G.SdkManager = setmetatable({origin = SdkManagerSave}, {
        __index = function(t, k)
          local hook = self.SdkManager[k]
          if hook then
            if type(hook) == "function" then
              return function(tt, ...)
                local a = {
                  ...
                }
                local s = "Hook SdkManager:" .. k .. "("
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
                local result = {
                  pcall(hook, self.SdkManager, ...)
                }
                if not result[1] then
                  print("Error", s .. "=>", result[2])
                elseif not blockmsg[k] then
                  print(s .. "=>", result[2])
                end
                return unpack(result, 2)
              end
            else
              return hook
            end
          else
            local v = SdkManagerSave[k]
            if type(v) == "function" then
              return function(tt, ...)
                local a = {
                  ...
                }
                local s = "Call C++ SdkManager:" .. k .. "("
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
                local result = {
                  pcall(v, SdkManagerSave, ...)
                }
                s = s .. "=>" .. tostring(result[2])
                if not blockmsg[k] then
                  print(s)
                end
                if not result[1] then
                  print(result)
                else
                  return unpack(result, 2)
                end
              end
            else
              return v
            end
          end
        end
      })
      print("SdkManager", _G.SdkManager, tostring(_G.SdkManager))
    end
    if type(_G.CSMgr) == "table" then
      local tbl = _G.CSMgr
      _G.CSMgr = _G.CSMgr.origin
      if tbl.destroy then
        tbl:destroy()
      end
    end
    if not _G.CSMgr or type(_G.CSMgr) == "userdata" then
      self.CSMgr = class.CSMgr.new(self, _G.CSMgr)
      print("Hook CSMgr, new lua class CSMgr", tostring(self.CSMgr))
      local CSMgrSave = _G.CSMgr or {}
      _G.CSMgr = setmetatable({origin = CSMgrSave}, {
        __index = function(t, k)
          local hook = self.CSMgr[k]
          if hook then
            if type(hook) == "function" then
              return function(tt, ...)
                local a = {
                  ...
                }
                local s = "Hook CSMgr:" .. k .. "("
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
                local result = {
                  pcall(hook, self.CSMgr, ...)
                }
                if not result[1] then
                  print("Error", s .. "=>", result[2])
                elseif not blockmsg[k] then
                  print(s .. "=>", result[2])
                end
                return unpack(result, 2)
              end
            else
              return hook
            end
          else
            local v = CSMgrSave[k]
            if type(v) == "function" then
              return function(tt, ...)
                local a = {
                  ...
                }
                local s = "Call C++ CSMgr:" .. k .. "("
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
                local result = {
                  pcall(v, CSMgrSave, ...)
                }
                s = s .. "=>" .. tostring(result[2])
                if not blockmsg[k] then
                  print(s)
                end
                if not result[1] then
                  print(result)
                else
                  return unpack(result, 2)
                end
              end
            else
              return v
            end
          end
        end
      })
      print("CSMgr", _G.CSMgr, tostring(_G.CSMgr))
    end
    if type(_G.UIActorBodyManager) == "table" then
      local tbl = _G.UIActorBodyManager
      _G.UIActorBodyManager = _G.UIActorBodyManager.origin
      tbl:destroy()
    end
    if type(_G.UIActorBodyManager) == "userdata" then
      self.UIActorBodyManager = class.UIActorBodyManager.new(self, _G.UIActorBodyManager)
      print("Hook UIActorBodyManager, new lua class UIActorBodyManager", tostring(self.UIActorBodyManager))
      local UIActorBodyManagerSave = _G.UIActorBodyManager
      _G.UIActorBodyManager = setmetatable({origin = UIActorBodyManagerSave}, {
        __index = function(t, k)
          local hook = self.UIActorBodyManager[k]
          if hook then
            if type(hook) == "function" then
              return function(tt, ...)
                local a = {
                  ...
                }
                local s = "Hook UIActorBodyManager:" .. k .. "("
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
                local result = {
                  pcall(hook, self.UIActorBodyManager, ...)
                }
                if not result[1] then
                  print("Error", s .. "=>", result[2])
                elseif not blockmsg[k] then
                  print(s .. "=>", result[2])
                end
                return unpack(result, 2)
              end
            else
              return hook
            end
          else
            local v = UIActorBodyManagerSave[k]
            if type(v) == "function" then
              return function(tt, ...)
                local a = {
                  ...
                }
                local s = "Call C++ UIActorBodyManager:" .. k .. "("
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
                local result = {
                  pcall(v, UIActorBodyManagerSave, ...)
                }
                s = s .. "=>" .. tostring(result[2])
                if not blockmsg[k] then
                  print(s)
                end
                if not result[1] then
                  print(result)
                else
                  return unpack(result, 2)
                end
              end
            else
              return v
            end
          end
        end
      })
      print("UIActorBodyManager", _G.UIActorBodyManager, tostring(_G.UIActorBodyManager))
    end
    if GetIWorldConfig():getGameData("game_env") >= 10 then
      if type(_G.ClientMgr) == "table" then
        local tbl = _G.ClientMgr
        _G.ClientMgr = _G.ClientMgr.origin
        tbl:destroy()
      end
      if type(_G.ClientMgr) == "userdata" then
        self.ClientMgr = class.ClientMgr.new(self, _G.ClientMgr)
        print("Hook ClientMgr, new lua class ClientMgr", tostring(self.ClientMgr))
        local ClientMgrSave = _G.ClientMgr
        local state = ClientMgrSave and ClientMgrSave.getNetworkState and ClientMgrSave:getNetworkState() or 1
        threadpool:work(function()
          while true do
            state = ClientMgrSave and ClientMgrSave.getNetworkState and ClientMgrSave:getNetworkState() or 1
            threadpool:wait(60)
          end
        end)
        _G.ClientMgr = setmetatable({
          origin = ClientMgrSave,
          getNetworkState = function()
            return state
          end
        }, {
          __index = function(t, k)
            local hook = self.ClientMgr[k]
            if hook then
              if type(hook) == "function" then
                return function(tt, ...)
                  local a = {
                    ...
                  }
                  local s = "Hook ClientMgr:" .. k .. "("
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
                  local result = {
                    pcall(hook, self.ClientMgr, ...)
                  }
                  if not result[1] then
                    print("Error", s .. "=>", result[2])
                  elseif not blockmsg[k] then
                    print(s .. "=>", result[2])
                  end
                  return unpack(result, 2)
                end
              else
                return hook
              end
            else
              local v = ClientMgrSave[k]
              if type(v) == "function" then
                return function(tt, ...)
                  local a = {
                    ...
                  }
                  local s = "Call C++ ClientMgr:" .. k .. "("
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
                  local result = {
                    pcall(v, ClientMgrSave, ...)
                  }
                  s = s .. "=>" .. tostring(result[2])
                  if not blockmsg[k] then
                  end
                  if not result[1] then
                  else
                    return unpack(result, 2)
                  end
                end
              else
                return v
              end
            end
          end
        })
        print("ClientMgr", _G.ClientMgr, tostring(_G.ClientMgr))
      end
    end
    self:loadShopInfo()
    self:loadLuaConst()
    local mode = 1
    if mode ~= 0 then
      loadwwwcache("ui.base")
      loadwwwcache("ui.login")
      loadwwwcache("ui.store")
      loadwwwcache("ui.messagebox")
      for i = 1, 10000 do
        if _G.friendservice then
          loadwwwcache("ui.friendservice")
          break
        end
        threadpool:wait(0.001)
      end
      for i = 1, 10000 do
        if _G.BattleFrameCloseBtn_OnClick then
          loadwwwcache("ui.battle")
          break
        end
        threadpool:wait(0.001)
      end
      local uiroot = class.UIRoot.new(self)
      uiroot:init()
    end
    print("ServiceAtClientSide OnInit OK........ 2222222222222222222")
  end,
  OnLoop = function(self)
    local mode = 1
    if mode == 0 then
      return
    end
    local ok, msg = pcall(function()
      local starttime = threadpool:now()
      local heartbeattime = 0
      while self.valid and container and container.cfg and container.cfg.heartbeat do
        while true do
          local conn = container and container.conn
          if type(conn) == "table" then
            if not conn.isopen then
              conn:connect()
            end
            break
          end
          threadpool:wait(1)
        end
        local ok, msg = pcall(function()
          while true do
            local ts = threadpool:now()
            threadpool:wait(1)
            if threadpool:now() - ts > 60 then
              local conn = container and container.conn
              if type(conn) == "table" and conn.authed then
                conn:closesocket()
                print("close conn ")
              end
              print("========= must be a snap ========== ")
            else
            end
          end
        end)
      end
    end)
    print("OnLoop ", ok, msg)
  end,
  OnDestroy = function(self)
    if self.gm then
      self.gm:destroy()
      self.gm = nil
    end
  end,
  on = function(self, eid, ...)
    print("\230\156\141\229\138\161\229\153\168\230\138\155\229\135\186\231\154\132\228\186\139\228\187\182", eid, ...)
    local listener = self.listeners[eid]
    if listener then
      if type(listener) then
        local data = {
          ...
        }
        print("\230\156\137\229\135\189\230\149\176\231\155\145\229\144\172\232\191\153\228\184\170\228\186\139\228\187\182 eid=", eid, data)
        if eid == "rss.room_state_changed" then
          print("[\229\136\183\230\150\176\230\136\191\233\151\180\231\138\182\230\128\129]\230\156\141\229\138\161\229\153\168\230\138\155\229\135\186", eid)
        end
        local ok, why = pcall(listener, ...)
        if not ok then
          print("on event ", why)
        end
      end
    else
      print("\232\191\153\228\184\170\228\186\139\228\187\182\230\178\161\230\156\137\228\186\186\231\155\145\229\144\172", eid, ...)
    end
  end,
  online = function(self, list, cb)
    print("\230\148\182\229\136\176\229\165\189\229\143\139\231\138\182\230\128\129\233\128\154\231\159\165", list)
    self.OnlineNoticeNum = self.OnlineNoticeNum + 1
    cb(ErrorCode.OK)
    if type(list) == "table" then
      local account = self.account
      while true do
        if not self.valid or account then
          break
        end
        threadpool:wait(1)
        account = self.account
      end
      local m = {}
      for i, Uin in ipairs(list) do
        m[Uin] = true
      end
      local BuddyDetail = account.BuddyDetail
      if BuddyDetail then
        for i, v in ipairs(BuddyDetail) do
          if self.OnlineNoticeNum > 1 and v.isonline ~= m[v.uin] then
            if m[v.uin] then
              ShowGameTips(GetS(3811, v.nickname), 3)
            elseif v.isonline then
              ShowGameTips(GetS(3812, v.nickname), 3)
            end
          end
          v.isonline = m[v.uin] or false
        end
      end
      table.sort(BuddyDetail, function(a, b)
        return a.isonline and not b.isonline
      end)
      UpdateAttentionList()
    end
  end,
  listento = function(self, eid, func)
    self.listeners[eid] = func
  end,
  unlistento = function(self, eid)
    self.listeners[eid] = nil
  end,
  info = function(self, cb)
    if type(cb) == "function" then
      cb(ErrorCode.OK, {
        ApiID = LuaInterface:getApiId(),
        CltVersion = LuaInterface:getCltVersion(),
        CltType = LuaInterface:getCltTye(),
        DeviceID = GetClientInfo():getDeviceID() or "cantget",
        Latitude = LuaInterface:getLantitude(),
        Longitude = LuaInterface:getLongtitude(),
        status = friendservice and friendservice.is_in_game and (friendservice.is_in_game() and "ingame" or "outgame") or "none"
      })
    end
  end,
  whoami = function(self)
    print("\230\156\141\229\138\161\229\153\168\232\176\131\231\148\168\229\174\162\230\136\183\231\171\175\229\135\189\230\149\176 whoami ")
    return ErrorCode.OK, "I am haha"
  end,
  dohttp = function(self, url)
    while not ns_http do
      threadpool:wait(0)
    end
    if not url:match("/") then
      url = url:gsub("%.lua", "")
      local updateurl = LuaInterface:geturl()
      updateurl = updateurl:gsub("/$", "")
      url = updateurl .. "/" .. url .. ".lua"
    end
    local timeout = 120
    local seq = gen_gid()
    ns_http.func.rpc_string(url, function(ret)
      threadpool:notify(seq, ErrorCode.OK, ret)
    end)
    local code, str = threadpool:wait(seq, timeout)
    if code == ErrorCode.OK and str then
      local ok, func = pcall(loadstring, str)
      if not ok or type(func) ~= "function" then
        return print(func)
      end
      setfenv(func, setmetatable({
        self = self,
        container = container,
        class = class,
        ErrorCode = ErrorCode
      }, {__index = _G}))
      local ok, result = pcall(func)
      if ok then
        return ErrorCode.OK, result
      end
    end
    return ErrorCode.FAILED
  end,
  upload = function(self, filepath)
    if GetClientInfo().zipAndUploadSpecFile and type(filepath) == "string" and mapservice and mapservice.getserver_buginfo then
      local account = self.account
      local Uin = account and account.Uin or 12345
      GetClientInfo():zipAndUploadSpecFile(Uin, mapservice.getserver_buginfo(), filepath)
      print("\228\184\138\228\188\160\230\150\135\228\187\182 ", filepath)
      return ErrorCode.OK, "ok"
    else
      if GetClientInfo().getDataFiles and mapservice and mapservice.getserver_buginfo then
        local account = self.account
        local Uin = account and account.Uin or 12345
        if Uin then
          return ErrorCode.OK, GetClientInfo():getDataFiles(Uin, mapservice.getserver_buginfo(), false)
        else
          return ErrorCode.OK
        end
      end
      return ErrorCode.OK
    end
  end,
  dofile = function(self, file)
    file = file or "./res/luascript/test.lua"
    if not file:match("^%./") then
      file = "./" .. file
    end
    local f = io.open(file, "r")
    if f then
      local str = f:read("*a")
      f:close()
      if pause and pause.files then
        pause.files[file] = nil
      end
      local ok, func = pcall(loadstring, str, file)
      if not ok or type(func) ~= "function" then
        return print(func)
      end
      setfenv(func, setmetatable({
        self = self,
        container = container,
        class = class,
        ErrorCode = ErrorCode,
        msgpack = loadwwwcache("MessagePack"),
        xxtea = xxtea
      }, {__index = _G}))
      local ok, result = pcall(func)
      if ok then
        return ErrorCode.OK, result
      else
        print("EXCEPTION : ", result)
        return ErrorCode.EXCEPTION, result
      end
    else
      return ErrorCode.FAILED, "file not found " .. file
    end
  end,
  dostring = function(self, str, ...)
    local ok, func = pcall(loadstring, str)
    if not ok or type(func) ~= "function" then
      return print(func)
    end
    setfenv(func, setmetatable({
      self = self,
      container = container,
      class = class,
      ErrorCode = ErrorCode,
      msgpack = loadwwwcache("MessagePack"),
      xxtea = xxtea,
      arg = {
        ...
      }
    }, {__index = _G}))
    local ok, result = pcall(func)
    if ok then
      return ErrorCode.OK, result
    else
      return ErrorCode.EXCEPTION, result
    end
  end,
  ls = function(self, modulename)
    local container = self.container
    local cfg = container.cfg
    local services = cfg.services
    if modulename then
      print("modulename", modulename, services[modulename])
      return ErrorCode.OK, services[modulename].methods
    else
      local info = {}
      for k, v in pairs(services) do
        if v.service then
          info[k] = v.methods
        end
      end
      return ErrorCode.OK, info
    end
  end,
  reload = function(self)
    self.uiroot:destroy()
    local ok, msg = pcall(self.container.reload, self.container)
    if ok then
      local newinst = self.container.servicemap[self.name]
      newinst.AccountManager:login()
      return ErrorCode.OK, "reload ok"
    else
      return ErrorCode.FAILED, msg
    end
  end,
  query = function(self, ...)
    local AccountManager = self.AccountManager
    local account = AccountManager and AccountManager.account
    local a = {
      ...
    }
    local info = {}
    for i, v in ipairs(a) do
      utils.set_data_by_path(info, v, utils.get_data_by_path(account, v))
    end
    return ErrorCode.OK, info
  end,
  ping = function(self)
    return ErrorCode.OK, "ok"
  end,
  dbg = function(self)
    self.gm = self.gm or class.GM.new(self)
    return ErrorCode.OK, "dbg start"
  end,
  loadShopInfo = function(self)
    local CltVersion = LuaInterface:getCltVersion()
    local UnlockRoleCostDef = client_M.account_def.UnlockRoleCostDef
    for ModelID, v in pairs(UnlockRoleCostDef) do
      if type(v) == "table" then
        for GenuisLv, tbl in pairs(v) do
          if type(tbl) == "table" and tbl.ModelID and tbl.GenuisLv and CltVersion >= tbl.CltVersion then
            local def = DefMgr:getRoleDef(ModelID, GenuisLv)
            if def then
              def.Ratio = tbl.ItemRate
              def.ULConsumeID = tbl.ItemID
              if def.ULConsumeID > 0 then
                def.ULConsumeValue = tbl.Num
              else
                def.ULConsumeValue = tbl.Cost
              end
            end
          end
        end
      end
    end
    local FirstWeekGiftDef = client_M.account_def.FirstWeekGiftDef
    for DayID, v in pairs(FirstWeekGiftDef) do
      if type(v) == "table" and v.DayID and CltVersion >= v.CltVersion then
        local def = DefMgr:getSignInDef(1, DayID + 1)
        if def then
          def.RewardID = v.ItemID
          def.RewardNum = v.Num
        end
      end
    end
    local WeekGiftDef = client_M.account_def.WeekGiftDef
    for DayID, v in pairs(WeekGiftDef) do
      if type(v) == "table" and v.DayID and CltVersion >= v.CltVersion then
        local def = DefMgr:getSignInDef(2, DayID + 1)
        if def then
          def.RewardID = v.ItemID
          def.RewardNum = v.Num
        end
      end
    end
    local LimitID2Conf = {}
    local MiniCoinCostDef = client_M.account_def.MiniCoinCostDef
    for PayID, v in pairs(MiniCoinCostDef) do
      if type(v) == "table" and v.PayID and CltVersion >= v.CltVersion then
        local def = DefMgr:getMiniCoinDef(PayID)
        if def then
          def.BuyNum = v.BuyLimitMax
          if def.PurchaseLimitID and def.PurchaseLimitID ~= 0 then
            LimitID2Conf[def.PurchaseLimitID] = def
          end
        end
      end
    end
    client_M.clientcfg.LimitID2Conf = LimitID2Conf
    local ItemCostDef = client_M.account_def.ItemCostDef
    for ItemID, v in pairs(ItemCostDef) do
      if type(v) == "table" and v.ItemID and CltVersion >= v.CltVersion then
        local def = DefMgr:getStorePropByID(ItemID)
        if def then
          def.Cost = v.Cost
        end
      end
    end
    local SkinCostDef = client_M.account_def.SkinCostDef
    for _, v in pairs(SkinCostDef) do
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
                if vv.ItemID > 0 then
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
                if vv.ItemID > 0 then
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
    local ItemUnlockDef = client_M.account_def.ItemUnlockDef
    for FragmentItemID, v in pairs(ItemUnlockDef) do
      if type(v) == "table" and v.FragmentItemID then
        local def = DefMgr:getItemDef(v.ItemID)
        if def then
          def.ChipNum = v.Num
        end
      end
    end
    local UnlockRiderCostDef = client_M.account_def.UnlockRiderCostDef
    for RiderID, v in pairs(UnlockRiderCostDef) do
      if type(v) == "table" then
        for Level, vv in pairs(v) do
          if type(vv) == "table" and vv.RiderID and vv.Level and CltVersion >= vv.CltVersion then
            local def = DefMgr:getStoreHorseByID(RiderID + Level)
            if def then
              def.UnlockType = vv.CostType
              if def.UnlockType == 2 or def.UnlockType == 4 or def.UnlockType == 5 then
                def.UnlockNum = vv.Cost
              else
                def.UnlockItemID = vv.ItemID
                def.UnlockNum = vv.Num
              end
              def.Ratio = vv.ItemRate
            end
          end
        end
      end
    end
    local NationalDayGiftDef = client_M.account_def.NationalDayGiftDef
    for DayID, v in pairs(NationalDayGiftDef) do
      if type(v) == "table" and v.DayID and CltVersion >= v.CltVersion then
        local def = DefMgr:getSignInDef(3, DayID)
        if def then
          def.RewardID = v.ItemID
          def.RewardNum = v.Num
        end
      end
    end
    local UnOpenedResouceDef = client_M.account_def.UnOpenedResouceDef
    if UnOpenedResouceDef and DefMgr.setCannotReadPathReady then
      DefMgr:setCannotReadPathReady(false)
      for index, v in pairs(UnOpenedResouceDef) do
        if type(v) == "table" and v.ResourcePath and CltVersion < v.CltVersion then
          DefMgr:addCannotReadPath(v.ResourcePath)
        end
      end
      DefMgr:setCannotReadPathReady(true)
    end
  end,
  loadLuaConst = function(self)
    if LuaConstants and LuaConstants.load then
      LuaConstants:load()
      return
    end
    if type(LuaInterface.get_lua_const) == "function" then
      local t = loadwwwcache("res.const")
      local c = LuaInterface:get_lua_const()
      if t and c then
        for k, v in pairs(t) do
          if type(v) ~= "table" and c[k] ~= nil then
            c[k] = v
          end
        end
      end
      print("set lua const ok ")
    end
  end
}, class.ServiceBase)
