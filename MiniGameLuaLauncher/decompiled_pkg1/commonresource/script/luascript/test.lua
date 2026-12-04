if not self then
  return
end
local self = AccountManager
local path = "d:/work/env1/bin/res/csvdef/autogen/stringdef.csv"
repeat
  do break end -- pseudo-goto
  delegate(function()
    local m = ""
    
    local function log(...)
      local a = {
        ...
      }
      for i, v in ipairs(a) do
        if type(v) == "table" then
          m = m .. " " .. table.tostring(v)
        else
          m = m .. " " .. tostring(v)
        end
      end
      m = m .. "\n"
    end
    
    local printting = false
    local blockmsg = {
      "getAccountItemNum",
      "OperationAccountItem",
      "getSkinBody",
      "getRoleBody",
      "clientVersionToStr",
      "clientVersion"
    }
    for i, v in ipairs(blockmsg) do
      blockmsg[v] = true
    end
    _G.ttymsglist = _G.ttymsglist or {}
    
    function _G.print(...)
      if printting == true then
        return
      end
      printting = true
      local ok, msg = pcall(function(...)
        local isblock = false
        local a = {
          ...
        }
        local s = ""
        for i, v in ipairs(a) do
          if not isblock then
            if type(v) == "table" then
              local ss = table.tostring and table.tostring(v) or tostring(v)
              if 1000 < #ss then
                ss = string.sub(ss, 1, 1000)
              end
              s = s .. ss .. " "
            else
              local ss = tostring(v)
              for ii, vv in ipairs(blockmsg) do
                if ss:match(vv) then
                  isblock = true
                  break
                end
              end
              if isblock then
                break
              end
              if 1000 < #ss then
                ss = string.sub(ss, 1, 1000)
              end
              s = s .. ss .. " "
            end
          end
        end
        if not isblock then
          if 1024 <= #s then
            s = string.sub(s, 1, 1023)
          end
          if #s <= 3 and 1000 >= #ttymsglist then
            table.insert(ttymsglist, debug.traceback())
          end
          if 1000 >= #ttymsglist then
            table.insert(ttymsglist, s)
          end
        end
      end, ...)
      if not ok and #ttymsglist <= 1000 then
        table.insert(ttymsglist, msg)
      end
      printting = false
    end
    
    local msgpack = loadwwwcache("MessagePack")
    
    local function http_encode(data)
      local packdata = msgpack.pack(data)
      local s = xxtea.encrypt_zip(packdata, #packdata, "b64")
      s = s:gsub("+", "-"):gsub("/", "_"):gsub("=", ":")
      return s
    end
    
    local url = LuaInterface:geturl()
    url = url:gsub("/$", "") .. "/tty/print?"
    
    local function http_print(info)
      local query = "msg=" .. http_encode(info)
      ns_http.func.rpc_string(url .. query, function()
      end)
    end
    
    _G.g_tty_loop = _G.g_tty_loop or delegate(function()
      threadpool:work(function()
        while true do
          local list = {}
          for i = 1, 10 do
            if #ttymsglist > 0 then
              table.insert(list, table.remove(ttymsglist, 1))
            else
              break
            end
          end
          if 0 < #list then
            http_print(list)
          end
          threadpool:wait(0.5)
        end
      end)
      return true
    end)
    log("test", threadpool.env.errorlist)
    print("this ceshi165")
    log("ceshi165", ttymsglist)
    return m
  end)
until true
local uiroot = g_uiroot
local account = self.account
local Uin = account and account.Uin
local MapID = 1
print(string.format("%s.%s", tostring(Uin), tostring(MapID)))
local HostUin = 0
local ItemList = {
  {
    ItemID = 230,
    Tag = 1,
    Name = "\230\150\185\229\141\151\231\147\156",
    CostNum = 100,
    CostType = 2,
    Desc = "\231\159\165\233\129\147\230\128\142\228\185\136\231\167\141\230\150\185\229\141\151\231\147\156\229\144\151\239\188\159\231\148\168\230\150\185\229\141\151\231\147\156\231\167\141\229\173\144\227\128\130\n        \232\191\152\229\143\175\228\187\165\229\144\131\239\188\140\230\129\162\229\164\14120\233\165\165\233\165\191\229\186\166\227\128\130"
  },
  {
    ItemID = 304,
    Tag = 2,
    Name = "\233\163\142\228\191\161\229\173\144",
    CostNum = 100,
    CostType = 1,
    Desc = "\229\136\182\228\189\156\231\167\141\229\173\144\227\128\129\230\183\161\232\147\157\232\137\178\233\162\156\230\150\153\229\146\140\233\171\152\231\186\167\233\163\159\231\137\169"
  },
  {
    Name = "\230\152\159\232\190\176\232\138\177",
    Desc = "\229\136\182\228\189\156\231\167\141\229\173\144\227\128\129\230\183\161\232\147\157\232\137\178\233\162\156\230\150\153\229\146\140\233\171\152\231\186\167\233\163\159\231\137\169",
    ItemID = 302,
    CostNum = 100,
    CostType = 2,
    Tag = 1
  },
  {
    Name = "\232\141\183\229\143\182",
    Desc = "\229\143\175\230\148\190\231\189\174\229\156\168\230\176\180\233\157\162\239\188\140\229\143\175\228\187\165\230\137\191\229\143\151\233\135\141\233\135\143",
    ItemID = 248,
    CostNum = 100,
    CostType = 1,
    Tag = 1
  },
  {
    Name = "\232\144\189\229\143\182\230\157\190\230\160\145\229\143\182",
    Desc = "\230\153\174\233\128\154\232\144\189\229\143\182\230\157\190\230\160\145\229\143\182\239\188\140\233\128\143\230\176\148\230\128\167\232\137\175\229\165\189",
    ItemID = 219,
    CostNum = 100,
    CostType = 2,
    Tag = 1
  }
}

local function test_buy_minicoin()
  local ItemID = 304
  local ItemNum = 1
  print("111 \229\156\176\229\155\190\232\131\140\229\140\133\231\154\132\233\135\140\233\157\162\231\154\132\228\184\156\228\184\156", AccountManager:dev_mapbag_get_itemlist(Uin, MapID))
  print("\229\156\176\229\155\190\229\134\133\232\180\173XXXX ", AccountManager:dev_mapbag_buy_item(HostUin, Uin, MapID, ItemID, ItemNum))
  print("222 \232\131\140\229\140\133\231\154\132\233\135\140\233\157\162\231\154\132\228\184\156\228\184\156", AccountManager:dev_mapbag_get_itemlist(Uin, MapID))
end

local function test_buy_minibean()
  local ItemID = 230
  local ItemNum = 1
  print("111 \229\156\176\229\155\190\232\131\140\229\140\133\231\154\132\233\135\140\233\157\162\231\154\132\228\184\156\228\184\156", AccountManager:dev_mapbag_get_itemlist(Uin, MapID))
  print("\229\156\176\229\155\190\229\134\133\232\180\173XXXX ", AccountManager:dev_mapbag_buy_item(HostUin, Uin, MapID, ItemID, ItemNum))
  print("222 \232\131\140\229\140\133\231\154\132\233\135\140\233\157\162\231\154\132\228\184\156\228\184\156", AccountManager:dev_mapbag_get_itemlist(Uin, MapID))
end

local function test_developer_info()
  local code, info, cfg = AccountManager:dev_developer_info(AccountManager:getUin())
  print(" \229\188\128\229\143\145\232\128\133\228\191\161\230\129\175 ", code, info, cfg)
end

local function test_mapstore()
  local Developer = 204849422
  local MapID = 1288695038222
  print("XXX \232\174\190\231\189\174\229\156\176\229\155\190\229\149\134\229\159\142\229\144\142, \230\159\165\231\156\139\229\156\176\229\155\190\229\149\134\229\159\142\228\184\173\231\154\132\228\184\156\228\184\156", AccountManager:dev_mapstore_get_itemlist(Uin, MapID))
end

local function test_mapbag()
  AccountManager:dev_mapbag_buy_item(0, 204849422, 1288695038222, 4098, 1)
end

local function openstore()
  getglobal("DeveloperStoreMapPurchaseFrame"):Show()
end

local function modifydeveloperstatus(Uin, Status)
  local url = "http://120.24.63.165:4103/developer/modify/status?Uin=%d&Status=%d"
  print(string.format("curl \"%s\"", string.format(url, Uin, Status)))
end

local function moneyback_request()
  local Uin = 5600168
  local seq = 72074
  local CostItemID = 10002
  local CreateTime = 1538101725
  local url = "http://120.24.63.165:4103/developer/item/moneyback/request?Uin=%d&seq=%d&CostItemID=%d&CreateTime=%d"
  print(string.format(url, Uin, seq, CostItemID, CreateTime))
end

local function moneyback_confirm()
  local Uin = 5600168
  local seq = 72074
  local CostItemID = 10002
  local CreateTime = 1538101725
  local url = "http://120.24.63.165:4103/developer/item/moneyback/confirm?Uin=%d&seq=%d&CostItemID=%d&CreateTime=%d"
  print(string.format(url, Uin, seq, CostItemID, CreateTime))
end

local function testorder()
  local order_notify_params = {
    order.OrderID,
    SdkManager.getApplePayTransactId and SdkManager:getApplePayTransactId() or "",
    productid or "",
    tradeid or "",
    303
  }
  local code = self:remote_call("shopsvr", "order_notify", unpack(order_notify_params))
end

local function realname()
  local self = AccountManager
  local Config = loadwwwcache("res.Config")
  local RealName = Config and Config.RealName
  local timeout1 = RealName.timeout1
  local timeout2 = RealName.timeout2
  local msg = string.gsub(RealName.string3, "%$([%w_]+)", {
    age = RealName.age,
    time = RealName.time
  })
  print("msg = ", msg)
  local code, btn = self:msgbox(msg, 30)
  print(ErrorCode[code], btn)
  if not (code == ErrorCode.OK and btn) or btn == "left" then
  else
    return GetClientApp():GameExit()
  end
end

local function test()
  local self = AccountManager
  local t = container:load_from_file("history")
  local current = container:load_from_file("current")
  print(" history = ", t or nil, " current = ", current)
end

local function ad()
  local self = AccountManager
  local CltVersion = LuaInterface:getCltVersion()
  local ApiID = 13
  local code = self:remote_call("shopsvr", "ad_info_update", {ApiID = ApiID, CltVersion = CltVersion})
  print("code = ", ErrorCode[code])
  local account = self.account
  local ad_platform_id_and_position_id_list = account:ad_platform_id_and_position_id_list()
  print("ad = ", ad_platform_id_and_position_id_list)
end

local function ar(cdkey)
  local self = AccountManager
  local code, ret = self:ar_cdkey(cdkey)
  print(code, ret)
end

openstore()
