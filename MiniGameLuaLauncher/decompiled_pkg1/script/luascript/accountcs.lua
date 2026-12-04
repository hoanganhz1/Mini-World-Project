local cjson = require("cjson")
if not class then
  return
end

local function dbg(...)
  print(...)
end

local weaktable = {}
setmetatable(weaktable, {__mode = "kv"})
local ItemUseSkinDef = {
  [12981] = {ExpireTimeType = 4, SkinID = 1},
  [12989] = {ExpireTimeType = 4, SkinID = 13},
  [12990] = {ExpireTimeType = 4, SkinID = 12},
  [12991] = {ExpireTimeType = 4, SkinID = 11},
  [12992] = {ExpireTimeType = 4, SkinID = 10},
  [12993] = {ExpireTimeType = 4, SkinID = 9},
  [12994] = {ExpireTimeType = 4, SkinID = 8},
  [12995] = {ExpireTimeType = 4, SkinID = 7},
  [12996] = {ExpireTimeType = 4, SkinID = 6},
  [12997] = {ExpireTimeType = 4, SkinID = 5},
  [12998] = {ExpireTimeType = 4, SkinID = 4},
  [12999] = {ExpireTimeType = 4, SkinID = 3},
  [13000] = {ExpireTimeType = 4, SkinID = 2}
}
local versionkeys = {
  "Account",
  "Chest",
  "Buddy",
  "UinQQInfo",
  "BuddyInfoExt",
  "leveldb"
}
for i, v in ipairs(versionkeys) do
  versionkeys[v] = i
end
class.define("DateData", {
  account = nil,
  leveldb = nil,
  valid = true,
  destroy = function(self)
    self.account = nil
    self.leveldb = nil
  end,
  markdirty = function(self)
    local account = self.account
    account:markdirty("leveldb")
  end,
  get = function(self, key)
    if self.valid then
      return self.data[key]
    end
  end,
  set = function(self, key, value)
    if self.valid then
      self.data[key] = value
      self:markdirty()
    end
  end
})
class.define("Data4Today", {
  data = {
    get = function(self)
      return self.leveldb.today.data
    end,
    set = function(self, value)
      self.leveldb.today.data = value
    end
  },
  day = {
    get = function(self)
      return self.leveldb.today.day
    end,
    set = function(self, value)
      self.leveldb.today.day = value
    end
  },
  constructor = function(self, account)
    self.account = account
    self.leveldb = account.leveldb
    if not self.leveldb.today then
      self.leveldb.today = {
        data = {}
      }
    end
  end,
  tick = function(self, ts)
    local utils = self.account.utils
    local day
    print("ukey_tick", utils.env, self.account.universe)
    if self.account.universe then
      day = math.ceil((ts - utils.time_2017_01_01 - 72000) / 86400)
    else
      day = math.ceil((ts - utils.time_2017_01_01 - 14400) / 86400)
    end
    local today = self.leveldb.today
    if day ~= today.day then
      today.data = {}
      today.day = day
      today.num = (today.num or 0) + 1
    end
  end
}, class.DateData)
class.define("Data4Week", {
  week = {
    get = function(self)
      return self.leveldb.week.week
    end,
    set = function(self, value)
      self.leveldb.week.week = value
    end
  },
  data = {
    get = function(self)
      return self.leveldb.week.data
    end,
    set = function(self, value)
      self.leveldb.week.data = value
    end
  },
  constructor = function(self, account)
    self.account = account
    self.leveldb = account.leveldb
    if not self.leveldb.week then
      self.leveldb.week = {
        data = {}
      }
    end
  end,
  tick = function(self, ts)
    local utils = self.account.utils
    local week = math.ceil((ts - utils.time_2017_01_01 - 86400 - 14400) / 604800)
    if week ~= self.week then
      self.data = {}
      self.week = week
    end
  end
}, class.DateData)
class.define("TimeData", {
  name = nil,
  data = {
    get = function(self)
      return self.leveldb.timedata[self.name]
    end,
    set = function(self, value)
      self.leveldb.timedata[self.name] = value
    end
  },
  constructor = function(self, account)
    self.account = account
    self.leveldb = account.leveldb
    local leveldb = self.leveldb
    leveldb.timedata = leveldb.timedata or {}
  end,
  destroy = function(self)
    self.account = nil
    self.leveldb = nil
  end,
  tick = function(self, ts)
    local timedata = self.leveldb.timedata
    local l = {}
    for name, t in pairs(timedata) do
      table.insert(l, name)
    end
    for i, name in ipairs(l) do
      local t = timedata[name]
      if ts >= t.timestart and ts <= t.timeend then
      else
        timedata[name] = nil
      end
    end
  end,
  get = function(self, name, key)
    local timedata = self.leveldb.timedata
    return timedata[name] and timedata[name][key]
  end,
  set = function(self, name, key, value)
    local timedata = self.leveldb.timedata
    if timedata and timedata[name] then
      timedata[name][key] = value
      self:markdirty()
    end
  end,
  add = function(self, name, timestart, timeend)
    local timedata = self.leveldb.timedata
    timedata[name] = {
      timestart = timestart,
      timeend = timeend,
      data = {}
    }
    self:markdirty()
  end,
  has = function(self, name, timestart, timeend)
    local timedata = self.leveldb.timedata
    return timedata[name] and timedata[name].timestart == timestart and timedata[name].timeend == timeend and true or false
  end
})
local statics = {
  check = {
    number = function(n)
      if type(n) == "number" then
        return ErrorCode.OK
      end
      return ErrorCode.PRECHECK_TYPE_ERROR, tostring(n) .. " not a number "
    end,
    uint = function(n)
      if type(n) == "number" and 0 < n and n < math.pow(2, 32) then
        return ErrorCode.OK
      end
      return ErrorCode.PRECHECK_TYPE_ERROR, tostring(n) .. " not a uint"
    end,
    int = function(n)
      if type(n) == "number" and 0 < n and n < math.pow(2, 31) and n > -math.pow(2, 31) then
        return ErrorCode.OK
      end
      return ErrorCode.PRECHECK_TYPE_ERROR, tostring(n) .. " not a int"
    end,
    string = function(str)
      if type(str) == "string" then
        return ErrorCode.OK
      end
      return ErrorCode.PRECHECK_TYPE_ERROR, tostring(str) .. " not a string"
    end,
    string64 = function(str)
      if type(str) == "string" and #str <= 64 then
        return ErrorCode.OK
      end
      return ErrorCode.PRECHECK_TYPE_ERROR, tostring(str) .. " not a string64"
    end,
    string128 = function(str)
      if type(str) == "string" and #str <= 128 then
        return ErrorCode.OK
      end
      return ErrorCode.PRECHECK_TYPE_ERROR, tostring(str) .. " not a string128"
    end,
    string1k = function(str)
      if type(str) == "string" and #str <= 1024 then
        return ErrorCode.OK
      end
      return ErrorCode.PRECHECK_TYPE_ERROR, tostring(str) .. " not a string1k"
    end,
    string256 = function(str)
      if type(str) == "string" and #str <= 256 then
        return ErrorCode.OK
      end
      return ErrorCode.PRECHECK_TYPE_ERROR, tostring(str) .. " not a string256"
    end,
    table = function(t)
      if type(t) == "table" then
        return ErrorCode.OK
      end
      return ErrorCode.PRECHECK_TYPE_ERROR, tostring(t) .. " not a table"
    end
  },
  MapStore = {
    methods = {
      set_iteminfo = true,
      rm_iteminfo = true,
      set_iteminfo_list = true,
      rm_iteminfo_list = true,
      get_itemgroup_list = true,
      set_itemgroup_list = true,
      add_itemgroup = true,
      rm_itemgroup = true
    },
    Info = {
      ItemID = "uint",
      Desc = "string1k",
      Name = "string64",
      CostType = "uint",
      CostNum = "uint",
      Tag = "uint"
    }
  },
  MapBag = {
    methods = {item_buy = true, item_consume = true}
  }
}

function statics.valid(value, tp)
  if type(tp) == "string" then
    local f = statics.check[tp]
    if type(f) == "function" then
      return statics.check[tp](value)
    else
      return ErrorCode.PRECHECK_TYPE_ERROR, " \230\178\161\230\156\137\229\174\154\228\185\137\231\177\187\229\158\139 " .. type(tp)
    end
  elseif type(tp) == "table" and type(value) == "table" then
    local num = 0
    for k, v in pairs(tp) do
      num = num + 1
      local vv = value[k]
      local code, msg = statics.valid(vv, v)
      if code ~= ErrorCode.OK then
        return code, msg
      end
    end
    local valuenum = 0
    for k, v in pairs(value) do
      valuenum = valuenum + 1
    end
    return ErrorCode.OK
  else
    return ErrorCode.PRECHECK_TYPE_ERROR, " \231\177\187\229\158\139\228\184\141\229\175\185 " .. type(tp)
  end
end

local special_item = {
  [10003] = "\232\191\183\228\189\160\229\174\157\231\155\146",
  [10004] = "\228\184\137\229\145\168\229\185\180\231\164\188\229\141\183",
  [10017] = "\232\191\183\228\189\160\229\156\163\232\175\158\232\162\156",
  [10018] = "\232\191\183\228\189\160\233\147\131\233\147\155",
  [10019] = "\232\191\183\228\189\160\233\135\145\232\155\139"
}
class.define("AccountForServerAndClient", {
  Uin = {
    get = function(self)
      return self.Account.Uin
    end
  },
  Account = {
    get = function(self)
      local mysql = self.mysql
      if not mysql and not self.isclient then
        local dbagent = self.dbagent
        if dbagent then
          dbagent:error("ERROR : valid = ", self.valid, debug.traceback())
        end
      end
      return self.mysql.Account
    end
  },
  special_item = {
    get = function(self)
      return special_item
    end
  },
  MMConfig = {
    get = function(self)
      assert(false)
    end
  },
  Buddy = {
    get = function(self)
      return self.mysql.Buddy
    end
  },
  Chest = {
    get = function(self)
      return self.mysql.Chest
    end
  },
  UinQQInfo = {
    get = function(self)
      return self.mysql.UinQQInfo
    end
  },
  BuddyInfoExt = {
    get = function(self)
      return self.mysql.BuddyInfoExt
    end
  },
  istable = {
    get = function(self)
      return type(self.mysql.Account) == "table"
    end
  },
  ItemUseSkinDef = {
    get = function(self)
      return ItemUseSkinDef
    end
  },
  universe = nil,
  AvatarSeat = {
    get = function(self)
      assert(false)
    end
  },
  utils = nil,
  ChestTreeLevel = {
    get = function(self)
      local Chest = self.Chest
      return Chest and Chest.ChestTreeInfo and Chest.ChestTreeInfo.Level or 0
    end
  },
  ChestTreeExtraInfo = {
    get = function(self)
      local Chest = self.Chest
      local exp = Chest and Chest.ChestTreeInfo and Chest.ChestTreeInfo.Exp or 0
      return {exp = exp}
    end
  },
  baseinfo = {
    get = function(self)
      local Account = self.Account
      local leveldb = self.leveldb
      return Account and leveldb and {
        UinFlag = Account.UinFlag,
        apiid = Account.ApiID,
        cltversion = Account.CltVersion,
        minibean = Account.MiniBean + (leveldb and leveldb.MiniBean or 0),
        minicoin = Account.MiniCoin + (leveldb and leveldb.MiniCoin or 0) + (leveldb and leveldb.MiniCoinCDKey or 0),
        level = self.ChestTreeLevel,
        RoleInfo = {
          SkinID = leveldb.RoleSkinID or Account.RoleInfo.SkinID,
          SkinIDTime = leveldb.RoleSkinIDTime or -1,
          NickName = self:tostring(Account.RoleInfo.NickName),
          Model = Account.RoleInfo.Model
        },
        extra = leveldb.extra,
        pkg = self:get_pkg_list(),
        Uin = Account.Uin,
        MiniCoinTotal = leveldb and leveldb.MiniCoinTotal or 0,
        LastLoginTime = Account.LastLoginTime,
        CreateTime = Account.AccountCreateTime,
        LastLoginIP = Account.LastLoginIP,
        isfreeze = self:isFreeze(),
        production_channelid = leveldb and leveldb.production and leveldb.production.production_channelid or 0,
        production_id = leveldb and leveldb.production and leveldb.production.production_id or 0,
        isdeveloper = self:is_developer()
      } or {}
    end
  },
  lockinfo = {
    get = function(self)
      local lockinfo = self:role_lock_info()
      return lockinfo or nil
    end
  },
  Country = {
    get = function(self)
      local leveldb = self.leveldb
      return leveldb and leveldb.extra and leveldb.extra.Country or ""
    end
  },
  MiniCoin = {
    get = function(self)
      local Account = self.Account
      local leveldb = self.leveldb
      return (Account and Account.MiniCoin or 0) + (leveldb and leveldb.MiniCoin or 0) + (leveldb and leveldb.MiniCoinCDKey or 0)
    end
  },
  MiniBean = {
    get = function(self)
      local Account = self.Account
      local leveldb = self.leveldb
      return (Account and Account.MiniBean or 0) + (leveldb and leveldb.MiniBean or 0)
    end
  },
  ADPoint = {
    get = function(self)
      local leveldb = self.leveldb
      return leveldb and leveldb.ADPoint or 0
    end
  },
  ItemInfo = {
    get = function(self)
      local Account = self.Account
      local leveldb = self.leveldb
      local list = {}
      local m = {}
      local ItemInfo_money = leveldb and leveldb.ItemInfo or {}
      for i, v in ipairs(ItemInfo_money) do
        table.insert(list, {
          ItemID = v.ItemID,
          Num = v.Num
        })
        m[v.ItemID] = i
      end
      if self.universe then
        local ItemInfoEx = leveldb and leveldb.ItemInfoEx or {}
        for i, v in ipairs(ItemInfoEx) do
          local Item = v
          if Item and Item.Num and Item.Num > 0 and Item.ItemID then
            local o = m[Item.ItemID] and list[m[Item.ItemID]]
            if o then
              o.Num = o.Num + Item.Num
            else
              table.insert(list, {
                ItemID = Item.ItemID,
                Num = Item.Num
              })
            end
          end
        end
      else
        for i, Item in ipairs(leveldb and leveldb.ItemInfoNew or {}) do
          if Item and Item.Num and Item.Num > 0 and Item.ItemID then
            local o = m[Item.ItemID] and list[m[Item.ItemID]]
            if o then
              o.Num = o.Num + Item.Num
            else
              table.insert(list, {
                ItemID = Item.ItemID,
                Num = Item.Num
              })
              m[Item.ItemID] = #list
            end
          end
        end
      end
      local BillDataSvr = Account.BillDataSvr
      local ItemInfoNum = BillDataSvr.ItemInfoNum
      local ItemInfo = BillDataSvr.ItemInfo
      local istable = self.istable
      for i = istable and 1 or 0, istable and ItemInfoNum or ItemInfoNum - 1 do
        local Item = ItemInfo[i]
        if Item and Item.Num and Item.Num > 0 and Item.ItemID then
          local o = m[Item.ItemID] and list[m[Item.ItemID]]
          if o then
            o.Num = o.Num + Item.Num
          else
            table.insert(list, {
              ItemID = Item.ItemID,
              Num = Item.Num
            })
          end
        end
      end
      return list
    end
  },
  PreUnLockSkin = {
    get = function(self)
      local utils = self.utils
      local DefCache = self.DefCache
      DefCache.PreUnLockSkin = DefCache.PreUnLockSkin or delegate(function()
        local t = {}
        local account_def = self.account_def
        local SkinCostDef = account_def.SkinCostDef
        for k, v in pairs(SkinCostDef) do
          if type(v) == "table" then
            for kk, vv in pairs(v) do
              local PreUnLockSkin = tostring(vv.PreUnLockSkin)
              if PreUnLockSkin ~= "" then
                local l = utils.split(PreUnLockSkin, ",")
                if l and 0 < #l then
                  for iii, vvv in ipairs(l) do
                    l[iii] = tonumber(vvv)
                  end
                  for iii, SkinID in ipairs(l) do
                    if SkinID then
                      t[SkinID] = {
                        l,
                        vv.SkinID
                      }
                    end
                  end
                end
              end
            end
          end
        end
        return t
      end)
      return DefCache.PreUnLockSkin
    end
  },
  FreezeTimeLeft = {
    get = function(self)
      local Account = self.Account
      local now = self.now
      local FreezeStartTime = Account.FreezeStartTime or 0
      local FreezeEndTime = Account.FreezeEndTime or 0
      if 0 <= FreezeStartTime and 0 < FreezeEndTime then
        if now >= FreezeStartTime and now <= FreezeEndTime then
          return FreezeEndTime - now
        else
          return 0
        end
      end
      return 0
    end
  },
  FreezeReason = {
    get = function(self)
      local Account = self.Account
      return self:tostring(Account.FreezeReason)
    end
  },
  ITEM_UNLOCK_COST_COIN = {
    get = function(self)
      return 2
    end
  },
  versionkeys = {
    get = function(self)
      return versionkeys
    end
  },
  today = nil,
  week = nil,
  timedata = nil,
  bit = nil,
  cache = {},
  pre = {
    version_check = function(self, info)
      local version = self.version
      for i, v in ipairs(versionkeys) do
        if version[v] ~= info[i] then
          return ErrorCode.PRECHECK_VERSION_MISMATCH
        end
      end
      return ErrorCode.OK
    end,
    recharge = function(self, MiniCoin, MiniCoin_From_Money, MiniCoin_From_cdkey)
      if type(MiniCoin) ~= "number" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      if MiniCoin <= 0 then
        return ErrorCode.PRECHECK_OUT_OF_RANGE
      end
      return ErrorCode.OK
    end,
    exchange = function(self, minicoin)
      if type(minicoin) ~= "number" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      if minicoin <= 0 then
        return ErrorCode.PRECHECK_OUT_OF_RANGE
      end
      if not self:minicoin_enough(minicoin) then
        return ErrorCode.PRECHECK_MINICOIN_NOT_ENOUGH
      end
      return ErrorCode.OK
    end,
    exchange_item = function(self, minicoin, itemid)
      if type(minicoin) ~= "number" or type(itemid) ~= "number" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      if minicoin <= 0 then
        return ErrorCode.PRECHECK_OUT_OF_RANGE
      end
      if itemid ~= 12751 and itemid ~= 12752 then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      if not self:minicoin_enough(minicoin) then
        return ErrorCode.PRECHECK_MINICOIN_NOT_ENOUGH
      end
      return ErrorCode.OK
    end,
    order_new = function(self, AddMiniCoin, ServerNotify, BusinessCode, ext)
      if type(AddMiniCoin) ~= "number" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      if AddMiniCoin <= 0 then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      if BusinessCode == nil then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      return ErrorCode.OK
    end,
    exchange_star = function(self, star_num)
      if type(star_num) ~= "number" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      local account_def = self.account_def
      local StarCostDef = account_def.StarCostDef
      if not StarCostDef[1] then
        return ErrorCode.PRECHECK_CFG_NOT_FOUND
      end
      local Price = StarCostDef[1].Cost
      if not self:minicoin_enough(Price * star_num) then
        return ErrorCode.PRECHECK_MINICOIN_NOT_ENOUGH
      end
      return ErrorCode.OK
    end,
    order_notify = function(self, orderid, transaction_id)
      return ErrorCode.OK
    end,
    wegame_order_new = function(self, openstring)
      if type(openstring) ~= "string" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      return ErrorCode.OK
    end,
    wegame_order_finish = function(self, query_string, finish_string)
      if type(query_string) ~= "string" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      if type(finish_string) ~= "string" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      return ErrorCode.OK
    end,
    item_reclaim = function(self, itemid, itemnum)
      if type(itemid) ~= "number" or type(itemnum) ~= "number" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      if itemnum <= 0 then
        return ErrorCode.PRECHECK_OUT_OF_RANGE
      end
      local account_def = self.account_def
      if not account_def then
        return ErrorCode.PRECHECK_ACCOUNT_DEF_NOT_GET
      end
      local cfg = account_def.ItemReclaimDef[itemid]
      if not cfg then
        return ErrorCode.PRECHECK_CAN_NOT_GET_CFG_BY_ITEMID
      end
      if not self:item_enough(itemid, itemnum) then
        return ErrorCode.PRECHECK_ITEM_NOT_ENOUGH
      end
      return ErrorCode.OK
    end,
    item_add = function(self, itemid, itemnum)
      if type(itemid) ~= "number" or type(itemnum) ~= "number" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      if itemid <= 0 or itemnum <= 0 then
        return ErrorCode.PRECHECK_OUT_OF_RANGE
      end
      if self.special_item[itemid] then
        return ErrorCode.OK
      end
      local ItemUseSkinDef = self.ItemUseSkinDef
      local item_use_skin_def = ItemUseSkinDef[itemid]
      local Tag = item_use_skin_def and item_use_skin_def.Tag
      if Tag and Tag == 4 then
        return ErrorCode.OK
      end
      if Tag and Tag == 7 then
        return ErrorCode.OK
      end
      if Tag and Tag == 6 then
        if 1 < itemnum then
        end
        local already_has_num = self:item_num(itemid)
        if 0 < already_has_num then
          return ErrorCode.OK
        end
        local skinid = item_use_skin_def.SkinID
        local already_has_this_skin, already_has_skin_expiretime, already_has_skin_position = self:skin_has(skinid)
        if not already_has_this_skin then
          return ErrorCode.OK
        end
        if already_has_this_skin and already_has_skin_expiretime ~= -1 then
          return ErrorCode.OK
        end
      end
      local const = self.const
      local account_def = self.account_def
      if not account_def then
        return ErrorCode.PRECHECK_ACCOUNT_DEF_NOT_GET
      end
      if not self.universe then
        local account_def = self.account_def
        local ItemConvertDef = account_def.ItemConvertDef
        if ItemConvertDef then
          local iteminfo = ItemConvertDef[itemid]
          if iteminfo then
            return ErrorCode.OK
          end
        end
      end
      local leveldb = self.leveldb
      local Account = self.Account
      local BillDataSvr = Account.BillDataSvr
      local ItemInfoNum = BillDataSvr.ItemInfoNum
      local ItemInfo = BillDataSvr.ItemInfo
      if itemid ~= const.ITEM_ID_MINI_BEAN and itemid ~= const.ITEM_ID_MINI_COIN and itemid == const.ITEM_ID_TREE_EXP then
        local MAX_ITEM_INFO_NUM = const.MAX_ITEM_INFO_NUM
        if self.universe then
          local found = false
          local istable = self.istable
          for i = istable and 1 or 0, istable and ItemInfoNum or ItemInfoNum - 1 do
            local Item = ItemInfo[i]
            if Item.ItemID == itemid then
              found = true
              break
            end
          end
          if not found then
            local leveldb = self.leveldb
            local ItemInfoEx = leveldb and leveldb.ItemInfoEx or {}
            for i, v in ipairs(ItemInfoEx) do
              if v.ItemID == itemid then
                found = true
                break
              end
            end
          end
          if not found and ItemInfoNum >= MAX_ITEM_INFO_NUM and MAX_ITEM_INFO_NUM <= table.getn(leveldb.ItemInfoEx or {}) then
            return ErrorCode.OUTER_INTERFACE_ACCOUNT_ITEMINFO_NUM_MAX
          end
        elseif ItemInfoNum >= MAX_ITEM_INFO_NUM and MAX_ITEM_INFO_NUM <= table.getn(leveldb.ItemInfoNew or {}) then
          local found = false
          local istable = self.istable
          for i = istable and 1 or 0, istable and ItemInfoNum or ItemInfoNum - 1 do
            local Item = ItemInfo[i]
            if Item.ItemID == itemid then
              found = true
              break
            end
          end
          local found_leveldb = false
          for i, v in ipairs(leveldb.ItemInfoNew or {}) do
            if v.ItemID == itemid then
              found_leveldb = true
              break
            end
          end
          if not found and not found_leveldb then
            return ErrorCode.OUTER_INTERFACE_ACCOUNT_ITEMINFO_NUM_MAX
          end
        end
      end
      return ErrorCode.OK
    end,
    item_reclaim_onestep = function(self)
      return ErrorCode.OK
    end,
    item_buy = function(self, itemid, itemnum)
      if type(itemid) ~= "number" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      itemnum = itemnum or 1
      local account_def = self.account_def
      local ItemCostDef = account_def.ItemCostDef
      local cfg = ItemCostDef[itemid]
      if not cfg then
        return ErrorCode.PRECHECK_CFG_NOT_FOUND
      end
      local Account = self.Account
      if Account.CltVersion < cfg.CltVersion then
        return ErrorCode.PRECHECK_CLIENT_NEED_UPGRADE
      end
      if not self:minicoin_enough(cfg.Cost * itemnum) then
        return ErrorCode.PRECHECK_MINICOIN_NOT_ENOUGH
      end
      if not self:item_can_add(itemid) then
        return ErrorCode.PRECHECK_ITEMINFO_IS_FULL
      end
      return ErrorCode.OK
    end,
    item_use = function(self, itemid, itemnum)
      if type(itemid) ~= "number" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      itemnum = itemnum or 1
      local account_def = self.account_def
      local ItemUseDef = account_def.ItemUseDef
      local cfg = ItemUseDef and ItemUseDef[itemid]
      local ItemUseSkinDef = self.ItemUseSkinDef
      local item_use_skin_def = ItemUseSkinDef[itemid]
      local Tag = item_use_skin_def and item_use_skin_def.Tag
      if not cfg and not item_use_skin_def then
        return ErrorCode.PRECHECK_CFG_NOT_FOUND
      end
      if not self:item_enough(itemid, itemnum) then
        return ErrorCode.PRECHECK_ITEM_NOT_ENOUGH
      end
      return ErrorCode.OK
    end,
    item_unlock = function(self, fragmentItemID)
      if type(fragmentItemID) ~= "number" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      local const = self.const
      local account_def = self.account_def
      local ItemUnlockDef = account_def.ItemUnlockDef
      local cfg = ItemUnlockDef[fragmentItemID]
      if not cfg then
        return ErrorCode.PRECHECK_CFG_NOT_FOUND
      end
      local FlagPos = cfg.FlagPos
      if self:flagpos_check(FlagPos) then
        return ErrorCode.PRECHECK_ITEM_IS_ALREADY_UNLOCKED
      end
      local CostType = cfg.CostType
      if CostType == const.ITEM_UNLOCK_COST_ITEM then
        if not self:item_enough(cfg.FragmentItemID, cfg.Num) then
          return ErrorCode.PRECHECK_ITEM_NOT_ENOUGH
        end
      elseif CostType == const.ITEM_UNLOCK_COST_BEAN then
        if not self:minibean_enough(cfg.Num * cfg.ReplaceItemNum) then
          return ErrorCode.PRECHECK_MINIBEAN_NOT_ENOUGH
        end
      elseif CostType == const.ITEM_UNLOCK_COST_BOTH then
        local num = self:item_num(cfg.FragmentItemID)
        if num < cfg.Num and not self:minibean_enough((cfg.Num - num) * cfg.ReplaceItemNum) then
          return ErrorCode.PRECHECK_MINIBEAN_NOT_ENOUGH
        end
      else
        return ErrorCode.PRECHECK_UNKNOW_COSTTYPE_OF_ITEMUNLOCKDEF
      end
      return ErrorCode.OK
    end,
    item_consume = function(self, itemid, num)
      if type(itemid) ~= "number" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      if type(num) ~= "number" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      if not self:item_enough(itemid, num) then
        return ErrorCode.PRECHECK_ITEM_NOT_ENOUGH
      end
      return ErrorCode.OK
    end,
    item_consume_manor = function(self, itemid, num, manordata)
      if type(itemid) ~= "number" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      if type(num) ~= "number" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      if not self:item_enough(itemid, num) then
        return ErrorCode.PRECHECK_ITEM_NOT_ENOUGH
      end
      return ErrorCode.OK
    end,
    group_unlock_award = function(self, groupid)
      if type(groupid) ~= "number" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      local account_def = self.account_def
      local ItemUnlockAwardDef = account_def.ItemUnlockAwardDef
      local cfg = ItemUnlockAwardDef[groupid]
      if not cfg then
        return ErrorCode.PRECHECK_CFG_NOT_FOUND
      end
      if self:awardflag_check(groupid) then
        return ErrorCode.PRECHECK_AWARD_HAS_BEEN_GOT_ALREADY
      end
      local ItemUnlockDef = account_def.ItemUnlockDef
      if not ItemUnlockDef.ItemIDListByGroupID then
        local ItemIDListByGroupID = {}
        for k, v in pairs(ItemUnlockDef) do
          ItemIDListByGroupID[v.GroupID] = ItemIDListByGroupID[v.GroupID] or {}
          table.insert(ItemIDListByGroupID[v.GroupID], k)
        end
        ItemUnlockDef.ItemIDListByGroupID = ItemIDListByGroupID
      end
      local ItemIDList = ItemUnlockDef.ItemIDListByGroupID[groupid]
      if not ItemIDList then
        return ErrorCode.PRECHECK_NO_ITEM_IN_THIS_GROUP
      end
      for i, itemid in ipairs(ItemIDList) do
        local itemcfg = ItemUnlockDef[itemid]
        if not self:flagpos_check(itemcfg.FlagPos) then
          return ErrorCode.PRECHECK_STILL_HAS_LOCKED_ITEM_IN_THIS_GROUP
        end
      end
      if not self:item_can_add(cfg.ItemID) then
        return ErrorCode.PRECHECK_ITEMINFO_IS_FULL
      end
      return ErrorCode.OK
    end,
    role_create = function(self, name, model, skinid, production_id, production_channelid)
      if type(name) ~= "string" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      if type(model) ~= "number" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      local Account = self.Account
      local RoleInfo = Account.RoleInfo
      if RoleInfo.Model ~= 0 then
        return ErrorCode.ACCOUNT_ROLE_HAS_BEEN_CREATE
      end
      return ErrorCode.OK
    end,
    role_lock = function(self, roleinfo)
      return ErrorCode.OK
    end,
    rename = function(self, new_name, forfree)
      if type(new_name) ~= "string" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      local const = self.const
      local Account = self.Account
      local RoleInfo = Account.RoleInfo
      local leveldb = self.leveldb
      if self:tostring(RoleInfo.NickName) == new_name then
        return ErrorCode.ACCOUNT_NO_NEED_TO_BE_SET
      end
      if #new_name >= const.NAME_LEN then
        return ErrorCode.PRECHECK_NICKNAME_TO_LONG
      end
      if leveldb.rename_review and leveldb.rename_review == 3 then
        return ErrorCode.ACCOUNT_RENAME_REVIEWING
      end
      local account_def = self.account_def
      local RenameTimes = Account.BillDataSvr.RenameTimes
      local MiniCoinCost = account_def.RenameCostDef[1].Cost
      if not forfree then
        if 0 < RenameTimes and not self:minicoin_enough(MiniCoinCost) then
          return ErrorCode.ACCOUNT_MINICOIN_NOT_ENOUGH
        end
      elseif 0 < RenameTimes and self:item_num(12856) == 0 then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      return ErrorCode.OK
    end,
    role_use = function(self, roleid)
      if type(roleid) ~= "number" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      local Account = self.Account
      if roleid == Account.RoleInfo.Model then
        return ErrorCode.ACCOUNT_NO_NEED_TO_BE_SET
      end
      local found = false
      local BillDataSvr = Account.BillDataSvr
      local UnlockRoleInfo = BillDataSvr.UnlockRoleInfo
      local UnlockRoleInfoNum = BillDataSvr.UnlockRoleInfoNum
      local istable = self.istable
      for i = istable and 1 or 0, istable and UnlockRoleInfoNum or UnlockRoleInfoNum - 1 do
        if UnlockRoleInfo[i].Model == roleid then
          found = true
          break
        end
      end
      if not found then
        return ErrorCode.ACCOUNT_ROLE_MODEL_NOT_UNLOCK
      end
      return ErrorCode.OK
    end,
    role_upgrade = function(self, model, lv)
      if type(model) ~= "number" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      lv = lv or 0
      local const = self.const
      local account_def = self.account_def
      local UnlockRoleCostDef = account_def.UnlockRoleCostDef
      local cfg = UnlockRoleCostDef[model] and UnlockRoleCostDef[model][lv]
      if not cfg then
        return ErrorCode.PRECHECK_CFG_NOT_FOUND
      end
      local Account = self.Account
      local BillDataSvr = Account.BillDataSvr
      local UnlockRoleInfo = BillDataSvr.UnlockRoleInfo
      local UnlockRoleInfoNum = BillDataSvr.UnlockRoleInfoNum
      local istable = self.istable
      if 0 < lv then
        local ok = false
        for i = istable and 1 or 0, istable and UnlockRoleInfoNum or UnlockRoleInfoNum - 1 do
          if UnlockRoleInfo[i].Model == model then
            if UnlockRoleInfo[i].GenuisLV == lv - 1 then
              ok = true
              break
            end
            do return ErrorCode.PRECHECK_UPGRADE_ROLE_GENUIS_LV_NOT_OK end
            break
          end
        end
        if not ok then
          return ErrorCode.PRECHECK_UPGRADE_ROLE_NOT_UNLOCKED
        end
      else
        local has = false
        for i = istable and 1 or 0, istable and UnlockRoleInfoNum or UnlockRoleInfoNum - 1 do
          if UnlockRoleInfo[i].Model == model then
            has = true
            break
          end
        end
        if has then
          return ErrorCode.PRECHECK_NO_NEED_TO_UNLOCK
        end
        if UnlockRoleInfoNum >= const.MAX_UNLOCK_ROLE_INFO_NUM then
          return ErrorCode.PRECHECK_UNLOCKROLEINFO_REACH_MAX
        end
      end
      local CostType = cfg.CostType
      if CostType == const.ITEM_UNLOCK_COST_ITEM then
        local num = self:item_num(cfg.ItemID)
        if num < cfg.Num then
          return ErrorCode.PRECHECK_ITEM_NOT_ENOUGH
        else
        end
      else
        local num = self:item_num(cfg.ItemID)
        if num < cfg.Num and not self:minicoin_enough(cfg.Num - num) then
          return ErrorCode.PRECHECK_MINICOIN_NOT_ENOUGH
        else
        end
      end
      return ErrorCode.OK
    end,
    rider_upgrade = function(self, riderid, lv)
      if type(riderid) ~= "number" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      if type(lv) ~= "number" and type(lv) ~= "nil" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      lv = lv or 1
      local account_def = self.account_def
      local UnlockRiderCostDef = account_def.UnlockRiderCostDef
      local cfg = UnlockRiderCostDef[riderid] and UnlockRiderCostDef[riderid][lv]
      if not cfg then
        return ErrorCode.PRECHECK_CFG_NOT_FOUND
      end
      local Account = self.Account
      local BillDataSvr = Account.BillDataSvr
      local UnlockRiderInfoNum = BillDataSvr.UnlockRiderInfoNum
      local UnlockRiderInfo = BillDataSvr.UnlockRiderInfo or {}
      local istable = self.istable
      local const = self.const
      local leveldb = self.leveldb
      local leveldbUnlockRiderInfo = leveldb.UnlockRiderInfo or {}
      local ride_time_out = false
      local iEndTime = tonumber(cfg.EndTime) or 0
      local iStartTime = tonumber(cfg.StartTime) or 0
      local iTimeNow = self.now
      self:error("account.rider_upgrade1", iStartTime, iEndTime, cfg)
      if 0 < iEndTime and iEndTime < iTimeNow then
        ride_time_out = true
      end
      if 0 < iStartTime and iStartTime > iTimeNow then
        ride_time_out = true
      end
      if cfg.CostType ~= 3 and cfg.CostType ~= 2 and ride_time_out then
        self:error("account.rider_upgrade2")
        return ErrorCode.PRECHECK_CFG_NOT_FOUND
      end
      if lv == 1 then
        local already_has_this_rider = false
        for i = istable and 1 or 0, istable and UnlockRiderInfoNum or UnlockRiderInfoNum - 1 do
          if UnlockRiderInfo[i] and UnlockRiderInfo[i].RiderID == riderid then
            already_has_this_rider = true
            break
          end
        end
        if already_has_this_rider then
          return ErrorCode.PRECHECK_NO_NEED_TO_UNLOCK
        end
        for k, v in ipairs(leveldbUnlockRiderInfo) do
          if v.RiderID == riderid and v.RiderLevel == lv then
            already_has_this_rider = true
            break
          end
        end
        if already_has_this_rider then
          return ErrorCode.PRECHECK_NO_NEED_TO_UNLOCK
        end
      else
        for i = istable and 1 or 0, istable and UnlockRiderInfoNum or UnlockRiderInfoNum - 1 do
          if UnlockRiderInfo[i] and UnlockRiderInfo[i].RiderID == riderid and UnlockRiderInfo[i].RiderLevel ~= lv - 1 then
            return ErrorCode.PRECHECK_RIDER_UPGRADE_LV_NOT_OK
          end
        end
        for k, v in ipairs(leveldbUnlockRiderInfo) do
          if v.RiderID == riderid and v.RiderLevel ~= lv - 1 then
            return ErrorCode.PRECHECK_RIDER_UPGRADE_LV_NOT_OK
          end
        end
      end
      local GoodsID = tonumber(cfg.GoodsID) or 0
      local GoodsNum = tonumber(cfg.GoodsNum) or 0
      if 0 < GoodsID and 0 < GoodsNum and self:item_enough(GoodsID, GoodsNum) then
        return ErrorCode.OK
      end
      if cfg.CostType == 1 then
        local num = self:item_num(cfg.ItemID)
        if num < cfg.Num then
          do
            local cost_minicoin = (cfg.Num - num) * cfg.ItemRate
            if not self:minicoin_enough(cost_minicoin) then
              return ErrorCode.PRECHECK_MINICOIN_NOT_ENOUGH
            else
            end
          end
        end
      elseif cfg.CostType == 2 then
        if ride_time_out then
          self:error("account.rider_upgrade3")
          return ErrorCode.PRECHECK_CFG_NOT_FOUND
        end
        if not self:minicoin_enough(cfg.Cost) then
          return ErrorCode.PRECHECK_MINICOIN_NOT_ENOUGH
        end
      elseif cfg.CostType == 3 then
        local itemnum = 0
        if cfg.ItemID and 0 < cfg.ItemID then
          itemnum = self:item_num(cfg.ItemID)
        end
        if itemnum < cfg.Num then
          if ride_time_out then
            self:error("account.rider_upgrade4")
            return ErrorCode.PRECHECK_CFG_NOT_FOUND
          end
          local fragmentnum = 0
          if cfg.FragmentID and 0 < cfg.FragmentID and if_show_fragment_convert() then
            fragmentnum = self:rider_fragment_num(cfg.FragmentID)
            if itemnum + fragmentnum >= cfg.Num then
              return ErrorCode.OK
            end
          end
          return ErrorCode.PRECHECK_ITEM_NOT_ENOUGH, "cfgnum = " .. cfg.Num .. " itemnum=" .. itemnum .. " fragmentnum=" .. fragmentnum
        end
      elseif cfg.CostType == 4 then
        if not self:adpoint_enough(cfg.Cost) then
          return ErrorCode.ACCOUNT_AD_POINT_NOT_ENOUGH, " Cost=" .. cfg.Cost
        end
      elseif cfg.CostType == 5 then
        if not self:minibean_enough(cfg.Cost) then
          return ErrorCode.PRECHECK_MINIBEAN_NOT_ENOUGH, "Cost" .. cfg.Cost
        end
      else
        return ErrorCode.PRECHECK_RIDER_UPGRADE_COSTTYPE_ERROR
      end
      return ErrorCode.OK
    end,
    skin_buy = function(self, skinid, buytype)
      if type(skinid) ~= "number" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      if type(buytype) ~= "number" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      local account_def = self.account_def
      local SkinCostDef = account_def.SkinCostDef
      local cfg = SkinCostDef[skinid] and SkinCostDef[skinid][buytype]
      if not cfg then
        return ErrorCode.PRECHECK_CFG_NOT_FOUND
      end
      local now = self.now
      local BeginTime = type(cfg.BeginTime) == "number" and cfg.BeginTime or 0
      local EndTime = type(cfg.EndTime) == "number" and cfg.EndTime or math.huge
      if now < BeginTime or now > EndTime then
        return ErrorCode.PRECHECK_SKIN_BUY_NOT_VALID_TIME
      end
      local FrontID = tonumber(cfg.FrontID) or 0
      if 0 < FrontID then
        local bAlreadyHas, bExpiretime = self:skin_has(FrontID)
        if not bAlreadyHas then
          return ErrorCode.PRECHECK_SKIN_BUY_PRE_SKIN_CHECK
        end
      end
      local Account = self.Account
      local leveldb = self.leveldb
      local const = self.const
      if Account.CltVersion < cfg.CltVersion then
        return ErrorCode.PRECHECK_CLIENT_NEED_UPGRADE
      end
      local CostType = cfg.CostType
      repeat
        if CostType == 6 then
          return ErrorCode.PRECHECK_SKIN_BUY_ONLY_BY_CDKEY
        end
        if CostType == const.ITEM_UNLOCK_COST_ITEM then
          local CostItemID = cfg.ItemID
          local CostItemNum = cfg.Num
          if not self:item_enough(CostItemID, CostItemNum) then
            return ErrorCode.PRECHECK_ITEM_NOT_ENOUGH
          else
          end
        end
        if CostType == self.ITEM_UNLOCK_COST_COIN then
          local CostMiniCoin = cfg.Cost
          if 0 < CostMiniCoin and not self:minicoin_enough(CostMiniCoin) then
            return ErrorCode.PRECHECK_MINICOIN_NOT_ENOUGH
          else
          end
        end
        if CostType == const.ITEM_UNLOCK_COST_BEAN then
          local CostMiniBean = cfg.Cost
          if CostMiniBean and 0 < CostMiniBean and not self:minibean_enough(CostMiniBean) then
            return ErrorCode.PRECHECK_MINIBEAN_NOT_ENOUGH
          else
          end
        end
        if 0 < cfg.SellBeginTime and 0 < cfg.SellEndTime and (now < cfg.SellBeginTime or now > cfg.SellEndTime) then
          return ErrorCode.PRECHECK_SKIN_OFF_SELL
        else
        end
        break -- pseudo-goto
      until true
      local preskin = {}
      if skinid == 114 or skinid == 142 then
        preskin[21] = false
        preskin[37] = false
      end
      local already_has_this_skin = false
      local BillDataSvr = Account.BillDataSvr
      local RoleSkinNum = BillDataSvr.RoleSkinNum
      local RoleSkinInfo = BillDataSvr.RoleSkinInfo
      local istable = self.istable
      for i = istable and 1 or 0, istable and RoleSkinNum or RoleSkinNum - 1 do
        if RoleSkinInfo[i].SkinID == skinid then
          already_has_this_skin = true
          if RoleSkinInfo[i].ExpireTime == -1 then
            return ErrorCode.PRECHECK_ALREADY_HAS_THIS_SKIN
          end
          if skinid == 114 or skinid == 142 then
          else
            break
          end
        end
        if (skinid == 114 or skinid == 142) and preskin[RoleSkinInfo[i].SkinID] and preskin[RoleSkinInfo[i].SkinID] == false then
          preskin[RoleSkinInfo[i].SkinID] = true
        end
      end
      local exRoleSkinInfo = leveldb.RoleSkinInfo
      if exRoleSkinInfo then
        for key, value in pairs(exRoleSkinInfo) do
          if value.SkinID == skinid then
            already_has_this_skin = true
            if value.ExpireTime == -1 then
              return ErrorCode.PRECHECK_ALREADY_HAS_THIS_SKIN
            end
            if skinid == 114 or skinid == 142 then
            else
              break
            end
          end
          if (skinid == 114 or skinid == 142) and preskin[value.SkinID] and preskin[value.SkinID] == false then
            preskin[value.SkinID] = true
          end
        end
      end
      if skinid == 114 and preskin[21] and preskin[21] == false then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      if skinid == 142 and preskin[37] and preskin[37] == false then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      return ErrorCode.OK
    end,
    skin_use = function(self, skinid)
      if type(skinid) ~= "number" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      local account_def = self.account_def
      local SkinCostDef = account_def.SkinCostDef
      if not SkinCostDef[skinid] then
        return ErrorCode.PRECHECK_CFG_NOT_FOUND
      end
      local Account = self.Account
      local leveldb = self.leveldb
      local RoleInfo = Account.RoleInfo
      local RoleSkinID = leveldb.RoleSkinID or RoleInfo.SkinID
      if RoleSkinID == skinid then
        return ErrorCode.PRECHECK_ALREADY_USE_THIS_SKIN
      end
      local now = self.now
      local ok = false
      local BillDataSvr = Account.BillDataSvr
      local RoleSkinNum = BillDataSvr.RoleSkinNum
      local RoleSkinInfo = BillDataSvr.RoleSkinInfo
      local istable = self.istable
      for i = istable and 1 or 0, istable and RoleSkinNum or RoleSkinNum - 1 do
        if RoleSkinInfo[i].SkinID == skinid then
          ok = true
          local ExpireTime = RoleSkinInfo[i].ExpireTime
          if ExpireTime == -1 then
            ok = true
            break
          end
          if now <= ExpireTime then
            ok = true
            break
          end
          do return ErrorCode.PRECHECK_SKIN_OUTDATE end
          break
        end
      end
      if not ok then
        local leveldb = self.leveldb
        local exRoleSkinInfo = leveldb.RoleSkinInfo
        if exRoleSkinInfo then
          for key, value in pairs(exRoleSkinInfo) do
            if value.SkinID == skinid then
              ok = true
              local ExpireTime = value.ExpireTime
              if ExpireTime == -1 then
                ok = true
                break
              end
              if now <= ExpireTime then
                ok = true
                break
              end
              do return ErrorCode.PRECHECK_SKIN_OUTDATE end
              break
            end
          end
        end
      end
      if not ok then
        return ErrorCode.PRECHECK_DO_NOT_HAS_THIS_SKIN
      end
      return ErrorCode.OK
    end,
    skin_takeoff = function(self)
      local Account = self.Account
      local leveldb = self.leveldb
      local RoleInfo = Account.RoleInfo
      local RoleSkinID = leveldb.RoleSkinID or RoleInfo.SkinID or 0
      if RoleSkinID == 0 then
        return ErrorCode.PRECHECK_ALREADY_TAKEOFF_SKIN
      end
      return ErrorCode.OK
    end,
    cdkey = function(self, key, CDKeyGiftType, list)
      if type(key) ~= "string" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      if CDKeyGiftType and list then
        for i, v in ipairs(list) do
          local ItemID, ItemNum = unpack(v)
          local code, msg = self:precheck("item_add", ItemID, ItemNum)
          if code ~= ErrorCode.OK then
            return code, msg
          end
        end
      end
      return ErrorCode.OK
    end,
    ar_cdkey = function(self, key, CDKeyGiftType, list)
      if type(key) ~= "string" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      if CDKeyGiftType and list then
        for i, v in ipairs(list) do
          local ItemID, ItemNum = unpack(v)
          local code, msg = self:precheck("item_add", ItemID, ItemNum)
          if code ~= ErrorCode.OK then
            return code, msg
          end
        end
      end
      return ErrorCode.OK
    end,
    login_reward = function(self)
      local Account = self.Account
      local BillDataSvr = Account.BillDataSvr
      local FirstSevenDayGift = BillDataSvr.FirstSevenDayGift
      local FirstSevenDayGiftTime = BillDataSvr.FirstSevenDayGiftTime
      local CltVersion = Account.CltVersion
      local account_def = self.account_def
      local now = self.now
      local AccountCreateTime = Account.AccountCreateTime
      local MinVersion = 4613
      local week = math.floor((now - AccountCreateTime) / 86400)
      if self:IsSameDay(now, FirstSevenDayGiftTime) then
        return ErrorCode.PRECHECK_LOGIN_REWARD_HAS_BEEN_REWARDED
      end
      if FirstSevenDayGift < 7 then
        local FirstWeekGiftDef = account_def.FirstWeekGiftDef
        local cfg = FirstWeekGiftDef[FirstSevenDayGift]
        if not cfg then
          return ErrorCode.PRECHECK_CFG_NOT_FOUND
        end
        if CltVersion < cfg.CltVersion then
          return ErrorCode.PRECHECK_CLIENT_NEED_UPGRADE
        end
        if not self:item_can_add(cfg.ItemID) then
          return ErrorCode.PRECHECK_ITEMINFO_IS_FULL
        end
      else
        local bit = self.bit
        local WeekGiftDef = account_def.WeekGiftDef
        local iWeekDay = os.date("*t", now).wday - 1
        if iWeekDay == 0 then
          iWeekDay = 7
        end
        if CltVersion >= MinVersion then
          iWeekDay = week % 7 + 1
        end
        local cfg = WeekGiftDef[iWeekDay - 1]
        if not cfg then
          return ErrorCode.PRECHECK_CFG_NOT_FOUND
        end
        if not self:item_can_add(cfg.ItemID) then
          return ErrorCode.PRECHECK_ITEMINFO_IS_FULL
        end
        if self:IsSameWeek(now, FirstSevenDayGiftTime) then
          local SevenDayGiftFlag = BillDataSvr.SevenDayGiftFlag
          if bit.band(SevenDayGiftFlag, bit.lshift(1, iWeekDay)) ~= 0 then
            return ErrorCode.PRECHECK_LOGIN_REWARD_HAS_BEEN_REWARDED
          else
          end
        else
        end
      end
      return ErrorCode.OK
    end,
    share_gift = function(self)
      return ErrorCode.OK
    end,
    task_reward = function(self, taskid)
      if type(taskid) ~= "number" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      return ErrorCode.OK
    end,
    mail_items = function(self, mailid)
      return ErrorCode.OK
    end,
    ad_info = function(self)
      return ErrorCode.OK
    end,
    ad_info_update = function(self)
      return ErrorCode.OK
    end,
    ad_show = function(self, position_id)
      if type(position_id) ~= "number" and type(position_id) ~= "string" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      return ErrorCode.OK
    end,
    ad_finish = function(self, position_id, other, baseinfo)
      if type(position_id) ~= "number" and type(position_id) ~= "string" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      return ErrorCode.OK
    end,
    chest_open = function(self, index)
      local const = self.const
      local Chest = self.Chest
      local ChestTreeInfo = Chest.ChestTreeInfo
      local ChestInfo = ChestTreeInfo.ChestInfo
      local ChestNum = ChestTreeInfo.ChestNum
      local online_def = self.online_def
      local ChestDef = online_def.ChestDef
      local ChestTreeDef = online_def.ChestTreeDef
      if index >= ChestNum then
        return ErrorCode.PRECHECK_NO_SUCH_CHESTINFO
      end
      local istable = self.istable
      local theone = istable and ChestInfo[index + 1] or ChestInfo[index]
      if not theone then
        return ErrorCode.PRECHECK_NO_SUCH_CHESTINFO
      end
      if theone.Status ~= const.CHEST_STATUS_INIT then
        return ErrorCode.PRECHECK_CHESTOPEN_STATUS_NOT_OK
      end
      local mianfei = true
      local GoldChestNum = ChestTreeDef[ChestTreeInfo.Level].GoldChestNum
      for i = GoldChestNum + (istable and 1 or 0), istable and ChestNum or ChestNum - 1 do
        if ChestInfo[i].Status == const.CHEST_STATUS_TIME then
          mianfei = false
          break
        end
      end
      if not mianfei then
        local chestcfg = ChestDef[theone.Type]
        if not chestcfg then
          return ErrorCode.PRECHECK_NO_DEF_FOUND
        end
        local OpenCost = chestcfg.OpenCost
        if not self:minibean_enough(OpenCost) then
          return ErrorCode.PRECHECK_MINIBEAN_NOT_ENOUGH
        end
      end
      return ErrorCode.OK
    end,
    chest_speedup = function(self, index)
      local const = self.const
      local now = self.now
      local Chest = self.Chest
      local ChestTreeInfo = Chest.ChestTreeInfo
      local ChestInfo = ChestTreeInfo.ChestInfo
      local ChestNum = ChestTreeInfo.ChestNum
      local online_def = self.online_def
      local ChestDef = online_def.ChestDef
      if index >= ChestNum then
        return ErrorCode.PRECHECK_NO_SUCH_CHESTINFO
      end
      local istable = self.istable
      local theone = istable and ChestInfo[index + 1] or ChestInfo[index]
      if theone.Status ~= const.CHEST_STATUS_TIME then
        return ErrorCode.PRECHECK_CHESTSPEEDUP_STATUS_NOT_OK
      end
      if now >= theone.Time then
        return ErrorCode.PRECHECK_CHESTSPEEDUP_TIME_OK_NO_SPEEDUP
      end
      local chestcfg = ChestDef[theone.Type]
      local TimeLeft = theone.Time - now
      local MiniBeanCost = chestcfg.SpeedCost * math.ceil(TimeLeft / 600)
      if not self:minibean_enough(MiniBeanCost) then
        return ErrorCode.PRECHECK_MINIBEAN_NOT_ENOUGH
      end
      return ErrorCode.OK
    end,
    chest_lot_one = function(self, index)
      local const = self.const
      local now = self.now
      local online_def = self.online_def
      local ChestDef = online_def.ChestDef
      local Chest = self.Chest
      local ChestTreeInfo = Chest.ChestTreeInfo
      local ChestInfo = ChestTreeInfo.ChestInfo
      local ChestNum = ChestTreeInfo.ChestNum
      if index >= ChestNum then
        return ErrorCode.PRECHECK_NO_SUCH_CHESTINFO
      end
      local istable = self.istable
      local theone = istable and ChestInfo[index + 1] or ChestInfo[index]
      if theone.Type == const.CHEST_TYPE_GOLDEN then
        if self:item_num(10011) == 0 then
          local chestcfg = ChestDef[theone.Type]
          if not self:minibean_enough(chestcfg.OpenCost) then
            return ErrorCode.PRECHECK_MINIBEAN_NOT_ENOUGH
          end
        end
      else
        if theone.Status ~= const.CHEST_STATUS_TIME and theone.Status ~= const.CHEST_STATUS_DONE then
          return ErrorCode.PRECHECK_CHESTSPEEDUP_STATUS_NOT_OK
        end
        if now < theone.Time then
          return ErrorCode.PRECHECK_CHESTLOG_TIME_NOT_OK
        end
      end
      return ErrorCode.OK
    end,
    chest_lot_ten = function(self)
      local const = self.const
      local Type = const.CHEST_TYPE_GOLDEN_TEN
      local online_def = self.online_def
      local ChestDef = online_def.ChestDef
      local chestcfg = ChestDef[Type]
      if not self:minibean_enough(chestcfg.OpenCost) then
        return ErrorCode.PRECHECK_MINIBEAN_NOT_ENOUGH
      end
      return ErrorCode.OK
    end,
    chest_bonus = function(self)
      local HomeAwardDef = self.HomeAwardDef and self.HomeAwardDef[1]
      if not HomeAwardDef then
        return ErrorCode.PRECHECK_CFG_NOT_FOUND
      end
      if not self:check_chest_bonus() then
        return ErrorCode.PRECHECK_NO_CHEST_BONUS
      end
      return ErrorCode.OK
    end,
    chest_lingqu_baoxiang = function(self)
      local HomeLevelLoveDef = self:get_homelevellovedef()
      if not HomeLevelLoveDef then
        return ErrorCode.PRECHECK_CFG_NOT_FOUND
      end
      local leveldb = self.leveldb
      local baoxiang = leveldb and leveldb.chest and leveldb.chest.baoxiang
      if not baoxiang or not baoxiang.id then
        return ErrorCode.PRECHECK_NO_CHEST_BAOXIANG
      end
      local def = HomeLevelLoveDef.ID2Def and HomeLevelLoveDef.ID2Def[baoxiang.id]
      if not def then
        return ErrorCode.PRECHECK_CFG_NOT_FOUND
      end
      if baoxiang.status ~= "weilingqu" then
        return ErrorCode.PRECHECK_CHEST_BAOXIANG_YILINGQU
      end
      local tick = baoxiang.tick or 0
      if tick < def.Time then
        return ErrorCode.PRECHECK_CHEST_LOT_NOT_ENOUGH
      end
      return ErrorCode.OK
    end,
    chest_trader_buy = function(self, itemid, itemnum)
      itemnum = itemnum or 1
      if type(itemid) ~= "number" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      local HomeTraderDef = self:get_chest_traderdef()
      if not HomeTraderDef then
        return ErrorCode.PRECHECK_CFG_NOT_FOUND
      end
      local cfg = HomeTraderDef.ByItemID[itemid]
      if not cfg then
        return ErrorCode.PRECHECK_CFG_NOT_FOUND
      end
      local leveldb = self.leveldb
      local trader = leveldb and leveldb.chest and leveldb.chest.trader
      if not trader then
        return ErrorCode.PRECHECK_CHEST_NO_TRADER
      end
      local list = trader.list
      if not list then
        return ErrorCode.PRECHECK_CHEST_NO_TRADER_ITEM
      end
      local ok = false
      for i, v in ipairs(list) do
        if v == itemid then
          ok = true
          break
        end
      end
      if not ok then
        return ErrorCode.PRECHECK_CHEST_NO_TRADER_ITEM
      end
      if not self:item_can_add(itemid) then
        return ErrorCode.PRECHECK_ITEMINFO_IS_FULL
      end
      local h = not trader.history or trader.history[itemid] or trader.history[tostring(itemid)]
      local BuyNum = h and h.BuyNum or 1
      if BuyNum > cfg.MaxNum then
        return ErrorCode.PRECHECK_CHEST_TRADER_REACH_MAX_BUYNUM
      end
      local Price = h and h.Price
      if not Price then
        return ErrorCode.PRECHECK_CHEST_TRADER_PRICE_NOT_FOUND
      end
      if cfg.MoneyType == 1 then
      elseif cfg.MoneyType == 2 then
      elseif cfg.MoneyType == 3 then
      else
        if cfg.MoneyType == 4 then
          local Num = math.floor(Price * math.pow(cfg.PriceAdd, BuyNum - 1))
          if not self:minibean_enough(Num) then
            return ErrorCode.PRECHECK_MINIBEAN_NOT_ENOUGH
          end
        else
        end
      end
      return ErrorCode.OK
    end,
    water_self = function(self)
      local now = self.now
      local const = self.const
      local online_def = self.online_def
      local Type = const.WATER_ADD_TYPE_SELF
      local cfg = online_def.WaterAddDef[Type]
      if not cfg then
        return ErrorCode.PRECHECK_CFG_NOT_FOUND
      end
      local Chest = self.Chest
      local ChestTreeInfo = Chest.ChestTreeInfo
      local Water = ChestTreeInfo.Water
      if Water >= cfg.WaterMax then
        return ErrorCode.PRECHECK_WATER_SELF_CHESTTREE_WATER_REACH_MAX
      end
      local action = const.CHEST_TREE_ACTION_WATER_SELF_ADD
      local visitcfg = online_def.VisitDef[action]
      if not visitcfg then
        return ErrorCode.PRECHECK_CFG_NOT_FOUND
      end
      local DayLimit = visitcfg.DayLimit
      local today = self.today
      if today and DayLimit <= (today:get("water.self.count") or 0) then
        return ErrorCode.PRECHECK_WATER_SELF_REACH_LIMIT
      end
      return ErrorCode.OK
    end,
    water_other = function(self, Uin)
      if type(Uin) ~= "number" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      local const = self.const
      local online_def = self.online_def
      local Type = const.WATER_ADD_TYPE_OTHER
      local cfg = online_def.WaterAddDef[Type]
      if not cfg then
        return ErrorCode.PRECHECK_CFG_NOT_FOUND
      end
      local action = const.CHEST_TREE_ACTION_WATER_OTHER_ADD
      local visitcfg = online_def.VisitDef[action]
      if not visitcfg then
        return ErrorCode.PRECHECK_CFG_NOT_FOUND
      end
      local DayLimit = visitcfg.DayLimit
      local today = self.today
      if today and DayLimit <= (today:get("water.other.count") or 0) then
        return ErrorCode.PRECHECK_WATER_SELF_REACH_LIMIT
      end
      return ErrorCode.OK
    end,
    bug_other = function(self, Uin)
      if type(Uin) ~= "number" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      local const = self.const
      local online_def = self.online_def
      local Type = const.WATER_ADD_TYPE_BUG
      local cfg = online_def.WaterAddDef[Type]
      if not cfg then
        return ErrorCode.PRECHECK_CFG_NOT_FOUND
      end
      local action = const.CHEST_TREE_ACTION_BUG
      local visitcfg = online_def.VisitDef[action]
      if not visitcfg then
        return ErrorCode.PRECHECK_CFG_NOT_FOUND
      end
      local DayLimit = visitcfg.DayLimit
      local today = self.today
      if today and DayLimit <= (today:get("bug.other.count") or 0) then
        return ErrorCode.PRECHECK_WATER_SELF_REACH_LIMIT
      end
      return ErrorCode.OK
    end,
    water_by_other = function(self, visitor)
      if type(visitor) ~= "table" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      if not (visitor.Uin and visitor.Model and visitor.NickName and visitor.SkinID) or not visitor.Credit then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      return ErrorCode.OK
    end,
    bug_by_other = function(self, visitor)
      if type(visitor) ~= "table" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      if not (visitor.Uin and visitor.Model and visitor.NickName and visitor.SkinID) or not visitor.Credit then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      return ErrorCode.OK
    end,
    buddy_add = function(self, Uin)
      if type(Uin) ~= "number" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      if self:buddy_has(Uin) then
        return ErrorCode.PRECHECK_BUDDY_NO_NEED_TO_ADD
      end
      if Uin < 1000 then
        return ErrorCode.PRECHECK_BUDDY_UIN_LESS_THAN_1000
      end
      if Uin == 1000 then
        return ErrorCode.PRECHECK_BUDDY_UIN_IS_1000
      end
      local const = self.const
      local MAX_BUDDY = const.MAX_BUDDY
      local Buddy = self.Buddy
      local BuddyList = Buddy.BuddyList
      local BuddyNum = BuddyList.BuddyNum
      if MAX_BUDDY <= BuddyNum then
        return ErrorCode.PRECHECK_BUDDY_REACH_MAX
      end
      return ErrorCode.OK
    end,
    buddy_rm = function(self, Uin)
      if type(Uin) ~= "number" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      if not self:buddy_has(Uin) then
        return ErrorCode.PRECHECK_BUDDY_RM_NO_NEED_TO_RM
      end
      if Uin == 1000 then
        return ErrorCode.PRECHECK_BUDDY_UIN_IS_1000
      end
      if Uin < 1000 then
        return ErrorCode.PRECHECK_BUDDY_UIN_LESS_THAN_1000
      end
      return ErrorCode.OK
    end,
    update = function(self, cltinfo, svrinfo)
      if type(cltinfo) ~= "table" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      return ErrorCode.OK
    end,
    passwd = function(self, newpasswd, src)
      if type(newpasswd) ~= "string" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      return ErrorCode.OK
    end,
    question_set = function(self, idx, key, value)
      if type(idx) ~= "number" or type(key) ~= "string" or type(value) ~= "string" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      if idx < 1 or 2 < idx then
        return ErrorCode.PARAM_VALUE_ERR, " \232\175\149\231\157\128\233\151\174\233\162\152\231\154\132idx\229\186\148\232\175\165\228\189\1411\230\136\150\232\128\1332"
      end
      return ErrorCode.OK
    end,
    auth_set = function(self, list)
      if type(list) ~= "table" then
        return ErrorCode.PRECHECK_TYPE_ERROR, "list not a table"
      end
      if #list <= 0 then
        return ErrorCode.PRECHECK_ERROR, "list has no element"
      end
      for i, v in ipairs(list) do
        if type(v[1]) ~= "number" then
          return ErrorCode.PRECHECK_TYPE_ERROR, " v[1] must be a number"
        end
        if 0 > v[1] or v[1] > 2 then
          return ErrorCode.PRECHECK_ERROR, " v[1] must be 0,1,2"
        end
        if v[1] == 0 then
          if #v ~= 2 or type(v[2]) ~= "string" then
            return ErrorCode.PRECHECK_TYPE_ERROR, "passwd must be a string"
          end
        elseif #v ~= 3 or type(v[2]) ~= "string" or type(v[3]) ~= "string" then
          return ErrorCode.PRECHECK_TYPE_ERROR, "quest must be a string"
        end
      end
      return ErrorCode.OK
    end,
    set_noviceGuideFlag = function(self, val)
      return ErrorCode.OK
    end,
    question_verify = function(self, key, value)
      local leveldb = self.leveldb
      local question = leveldb and leveldb.encrypt and leveldb.encrypt.question
      if not question or not question[1] then
        return ErrorCode.QUESTION_NOT_SET, "\230\178\161\230\156\137\232\174\190\231\189\174\233\151\174\233\162\152\229\146\140\231\173\148\230\161\136"
      end
      local ok = false
      for i, v in ipairs(question) do
        if v[1] == key and v[2] == value then
          ok = true
          break
        end
      end
      if not ok then
        return ErrorCode.QUESTION_NOT_MATCH, "\231\173\148\230\161\136\233\148\153\232\175\175"
      end
      return ErrorCode.OK
    end,
    smscode = function(self, phonenum)
      if type(phonenum) ~= "string" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      local ok = pcall(tonumber, phonenum)
      if not ok then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      return ErrorCode.OK
    end,
    verify_phone_code = function(self, phonenum, verify_code, checktype)
      if type(phonenum) ~= "string" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      local ok = pcall(tonumber, phonenum)
      if not ok then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      return ErrorCode.OK
    end,
    verify_email_code = function(self, email, verify_code, checktype)
      if type(email) ~= "string" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      if type(verify_code) ~= "string" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      if type(checktype) ~= "number" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      return ErrorCode.OK
    end,
    set_loginsafeverify = function(self, state)
      return ErrorCode.OK
    end,
    latest_device_rec = function(self, DeviceID)
      return ErrorCode.OK
    end,
    Add_DeviceID_uploadmap = function(self, DeviceID)
      return ErrorCode.OK
    end,
    set_DeviceID = function(self, DeviceID)
      return ErrorCode.OK
    end,
    set_guest = function(self, flag)
      return ErrorCode.OK
    end,
    emailcode = function(self, email)
      if type(email) ~= "string" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      if string.match(email, "[A-Za-z0-9%_%.%%%+%-]+@[A-Za-z0-9%.%%%+%-]+%.%w%w%w?%w?") ~= email then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      return ErrorCode.OK
    end,
    bindphone = function(self, phonenum, verify_code)
      if type(phonenum) ~= "string" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      if type(verify_code) ~= "string" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      local Account = self.Account
      local ph = self:tostring(Account.Phone)
      if not ph or ph ~= "" then
        return ErrorCode.PRECHECK_SMS_PHONENUM_HAS_ALREADY_BEAN_BOUND
      end
      return ErrorCode.OK
    end,
    bindemail = function(self, email, verify_code)
      if type(email) ~= "string" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      if type(verify_code) ~= "string" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      local Account = self.Account
      local e = self:tostring(Account.Email)
      if not e or e ~= "" then
        return ErrorCode.PRECHECK_EMAIL_HAS_ALREADY_BEAN_BOUND
      end
      return ErrorCode.OK
    end,
    smsreset = function(self, phonenum, binduin)
      if type(phonenum) ~= "string" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      local ok = pcall(tonumber, phonenum)
      if not ok then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      return ErrorCode.OK
    end,
    smsverify = function(self, phonenum, verify_code)
      if type(phonenum) ~= "string" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      local ok = pcall(tonumber, phonenum)
      if not ok then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      if type(verify_code) ~= "string" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      local ok = pcall(tonumber, verify_code)
      if not ok then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      return ErrorCode.OK
    end,
    emailreset = function(self, email)
      if type(email) ~= "string" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      return ErrorCode.OK
    end,
    emailverify = function(self, email, verify_code)
      if type(email) ~= "string" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      if type(verify_code) ~= "string" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      local ok = pcall(tonumber, verify_code)
      if not ok then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      return ErrorCode.OK
    end,
    passwd_by_sms = function(self, Uin, newpasswd, verify_code, question)
      if type(newpasswd) ~= "string" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      if type(Uin) ~= "number" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      return ErrorCode.OK
    end,
    passwd_by_email = function(self, Uin, newpasswd, verify_code, question)
      if type(newpasswd) ~= "string" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      if type(Uin) ~= "number" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      return ErrorCode.OK
    end,
    bug = function(self, msg, qq, phonenum)
      if type(msg) ~= "string" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      if type(qq) ~= "string" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      if type(phonenum) ~= "string" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      return ErrorCode.OK
    end,
    bind = function(self, AccountName, OpenString)
      if type(AccountName) ~= "string" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      if type(OpenString) ~= "string" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      return ErrorCode.OK
    end,
    idcard_auth = function(self, idcard_number, name, apiid, idcard_type, info)
      if idcard_type and idcard_type ~= 1 then
        return ErrorCode.OK
      end
      if type(idcard_number) ~= "string" or type(name) ~= "string" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      if #idcard_number ~= 15 and #idcard_number ~= 18 then
        return ErrorCode.PRECHECK_IDCARD_NOT_VALID
      end
      if 80 <= #name then
        return ErrorCode.PRECHECK_IDCARD_NAME_NOT_VALID
      end
      if #name <= 2 then
        return ErrorCode.PRECHECK_IDCARD_NAME_NOT_VALID
      end
      local s = ""
      for x in name:gmatch("[\194-\244][\128-\191]*") do
        s = s .. x
      end
      if s ~= name then
        return ErrorCode.PRECHECK_IDCARD_NAME_NOT_VALID
      end
      return ErrorCode.OK
    end,
    baseinfo_check = function(self, queryinfo)
      if type(queryinfo) ~= "table" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      return ErrorCode.OK
    end,
    update_baseinfo = function(self, baseinfo)
      if type(baseinfo) ~= "table" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      return ErrorCode.OK
    end,
    bind_facebook = function(self, info)
      if type(info) ~= "table" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      return ErrorCode.OK
    end,
    pet_buy = function(self, pet_id, pet_buy_type)
      if type(pet_id) ~= "number" or type(pet_buy_type) ~= "number" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      local account_def = self.account_def
      local cfg = pet_id and account_def and account_def.PetDef and account_def.PetDef[pet_id]
      if not cfg then
        return ErrorCode.PRECHECK_CFG_NOT_FOUND
      end
      local money_type = cfg.MoneyType and cfg.MoneyType[pet_buy_type]
      if not money_type then
        return ErrorCode.PRECHECK_CFG_NOT_FOUND
      end
      if money_type == 1 then
      elseif money_type == 2 then
      elseif money_type == 3 then
      elseif money_type == 4 then
      elseif money_type == 5 then
      else
        return ErrorCode.PRECHECK_CFG_NOT_FOUND
      end
      local itemid = cfg.ItemID and cfg.ItemID[pet_buy_type]
      if not itemid or itemid == 0 then
        return ErrorCode.PRECHECK_CFG_NOT_FOUND
      end
      return ErrorCode.OK
    end,
    avatar_seat_unlock = function(self, seatid)
      if type(seatid) ~= "number" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      local cfg = self.AvatarSeat and self.AvatarSeat[seatid]
      if not cfg then
        return ErrorCode.PRECHECK_CFG_NOT_FOUND
      end
      if self:avatar_seat_has(seatid) then
        return ErrorCode.PRECHECK_AVATAR_SEAT_ALREADY_UNLOCKED
      end
      local CostType = cfg.CostType
      if CostType == 0 then
      elseif CostType == 1 then
        if not self:minibean_enough(cfg.Num) then
          return ErrorCode.PRECHECK_MINIBEAN_NOT_ENOUGH
        end
      elseif CostType == 2 then
        if not self:minicoin_enough(cfg.Num) then
          return ErrorCode.PRECHECK_MINICOIN_NOT_ENOUGH
        end
      else
        self:error("UnKnow CostType for AvatarSeat ", seatid)
        return ErrorCode.PRECHECK_CFG_NOT_FOUND
      end
      return ErrorCode.OK
    end,
    avatar_seat_reset = function(self, seatid)
      if type(seatid) ~= "number" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      local cfg = self.AvatarSeat and self.AvatarSeat[seatid]
      if not cfg then
        self:avatar_seat_init_vip()
        cfg = self.AvatarSeatVip[seatid]
        if not cfg then
          return ErrorCode.PRECHECK_CFG_NOT_FOUND
        end
      end
      if not self:avatar_seat_has(seatid) then
        return ErrorCode.PRECHECK_AVATAR_SEAT_LOCKED
      end
      return ErrorCode.OK
    end,
    avatar_wear_takeoff = function(self)
      return ErrorCode.OK
    end,
    avatar_wear_set = function(self, scale, skins, texture, cache_list)
      if skins then
        if type(skins) ~= "table" then
          return ErrorCode.PRECHECK_ERROR, "\231\148\168\230\136\183\232\135\170\229\174\154\228\185\137\231\154\132\233\133\141\231\189\174\233\135\140\233\157\162,skin\228\184\141\230\152\175\228\184\170table"
        end
        for k, v in pairs(skins) do
          if type(k) ~= "string" or type(v) ~= "table" then
            return ErrorCode.PRECHECK_ERROR, "\231\148\168\230\136\183\229\174\154\228\185\137\231\154\132\233\133\141\231\189\174\233\135\140\233\157\162, skin\231\154\132kv\231\177\187\229\158\139\228\184\141\229\175\185 k = " .. tostring(k) .. " v = " .. tostring(v)
          end
          if type(v.AuthorUin) ~= "number" or type(v.ModelID) ~= "number" or type(v.Part) ~= "number" then
            return ErrorCode.PRECHECK_TYPE_ERROR, "\231\148\168\230\136\183\229\174\154\228\185\137\231\154\132avatar\231\154\174\232\130\164\228\191\161\230\129\175AuthorUin, Part, ModelID \229\191\133\229\161\171"
          end
        end
      end
      return ErrorCode.OK
    end,
    avatar_wear_save = function(self, target_seatid)
      local seatid = tostring(target_seatid)
      if not self:avatar_seat_has(target_seatid) then
        return ErrorCode.PRECHECK_AVATAR_SEAT_LOCKED
      end
      return ErrorCode.OK
    end,
    avatar_seat_use = function(self, seatid)
      if type(seatid) ~= "number" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      local cfg = self.AvatarSeat and self.AvatarSeat[seatid]
      if not cfg then
        self:avatar_seat_init_vip()
        cfg = self.AvatarSeatVip[seatid]
        if not cfg then
          return ErrorCode.PRECHECK_CFG_NOT_FOUND
        end
      end
      if not self:avatar_seat_has(seatid) then
        return ErrorCode.PRECHECK_AVATAR_SEAT_LOCKED
      end
      return ErrorCode.OK
    end,
    avatar_seat_takeoff = function(self)
      local seatid = self:avatar_seat_current()
      if type(seatid) ~= "number" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      local cfg = self.AvatarSeat and self.AvatarSeat[seatid]
      if not cfg then
        self:avatar_seat_init_vip()
        cfg = self.AvatarSeatVip[seatid]
        if not cfg then
          return ErrorCode.PRECHECK_CFG_NOT_FOUND
        end
      end
      if not self:avatar_seat_has(seatid) then
        return ErrorCode.PRECHECK_AVATAR_SEAT_LOCKED
      end
      return ErrorCode.OK
    end,
    avatar_seat_save = function(self, seatid, user_define_config)
      if type(user_define_config) ~= "table" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      if type(seatid) ~= "number" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      local cfg = self.AvatarSeat and self.AvatarSeat[seatid]
      if not cfg then
        self:avatar_seat_init_vip()
        cfg = self.AvatarSeatVip[seatid]
        if not cfg then
          return ErrorCode.PRECHECK_CFG_NOT_FOUND
        end
      end
      if not self:avatar_seat_has(seatid) then
        return ErrorCode.PRECHECK_AVATAR_SEAT_LOCKED
      end
      local keys = self:avatar_seat_valid_keys()
      for k, v in pairs(user_define_config) do
        if keys[k] and keys[k] ~= type(v) then
          return ErrorCode.PRECHECK_ERROR, "\231\148\168\230\136\183\232\135\170\229\174\154\228\185\137\231\154\132\233\133\141\231\189\174\233\135\140\233\157\162\230\156\137\233\157\158\230\179\149\229\173\151\230\174\181  " .. tostring(k)
        end
      end
      if user_define_config.skin then
        if type(user_define_config.skin) ~= "table" then
          return ErrorCode.PRECHECK_ERROR, "\231\148\168\230\136\183\232\135\170\229\174\154\228\185\137\231\154\132\233\133\141\231\189\174\233\135\140\233\157\162,skin\228\184\141\230\152\175\228\184\170table"
        end
        for k, v in pairs(user_define_config.skin) do
          if type(k) ~= "string" or type(v) ~= "table" then
            return ErrorCode.PRECHECK_ERROR, "\231\148\168\230\136\183\229\174\154\228\185\137\231\154\132\233\133\141\231\189\174\233\135\140\233\157\162, skin\231\154\132kv\231\177\187\229\158\139\228\184\141\229\175\185 k = " .. tostring(k) .. " v = " .. tostring(v)
          end
          if type(v.AuthorUin) ~= "number" or type(v.ModelID) ~= "number" or type(v.Part) ~= "number" then
            return ErrorCode.PRECHECK_TYPE_ERROR, "\231\148\168\230\136\183\229\174\154\228\185\137\231\154\132avatar\231\154\174\232\130\164\228\191\161\230\129\175AuthorUin, Part, ModelID \229\191\133\229\161\171"
          end
        end
      end
      return ErrorCode.OK
    end,
    avatar_seat_save_new = function(self, seatid, user_define_config)
      if type(user_define_config) ~= "table" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      if type(seatid) ~= "number" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      local cfg = self.AvatarSeat and self.AvatarSeat[seatid]
      if not cfg then
        self:avatar_seat_init_vip()
        cfg = self.AvatarSeatVip[seatid]
        if not cfg then
          return ErrorCode.PRECHECK_CFG_NOT_FOUND
        end
      end
      if not self:avatar_seat_has(seatid) then
        return ErrorCode.PRECHECK_AVATAR_SEAT_LOCKED
      end
      local keys = self:avatar_seat_valid_keys()
      for k, v in pairs(user_define_config) do
        if keys[k] and keys[k] ~= type(v) then
          return ErrorCode.PRECHECK_ERROR, "\231\148\168\230\136\183\232\135\170\229\174\154\228\185\137\231\154\132\233\133\141\231\189\174\233\135\140\233\157\162\230\156\137\233\157\158\230\179\149\229\173\151\230\174\181  " .. tostring(k)
        end
      end
      if user_define_config.skin then
        if type(user_define_config.skin) ~= "table" then
          return ErrorCode.PRECHECK_ERROR, "\231\148\168\230\136\183\232\135\170\229\174\154\228\185\137\231\154\132\233\133\141\231\189\174\233\135\140\233\157\162,skin\228\184\141\230\152\175\228\184\170table"
        end
        for k, v in pairs(user_define_config.skin) do
          if type(k) ~= "string" or type(v) ~= "table" then
            return ErrorCode.PRECHECK_ERROR, "\231\148\168\230\136\183\229\174\154\228\185\137\231\154\132\233\133\141\231\189\174\233\135\140\233\157\162, skin\231\154\132kv\231\177\187\229\158\139\228\184\141\229\175\185 k = " .. tostring(k) .. " v = " .. tostring(v)
          end
          if type(v.AuthorUin) ~= "number" or type(v.ModelID) ~= "number" or type(v.Part) ~= "number" then
            return ErrorCode.PRECHECK_TYPE_ERROR, "\231\148\168\230\136\183\229\174\154\228\185\137\231\154\132avatar\231\154\174\232\130\164\228\191\161\230\129\175AuthorUin, Part, ModelID \229\191\133\229\161\171"
          end
        end
      end
      return ErrorCode.OK
    end,
    avatar_skin_buy = function(self, author_uin, modelid, cfg)
      if type(author_uin) ~= "number" or type(modelid) ~= "number" then
        return ErrorCode.PRECHECK_TYPE_ERROR, "avatar\231\154\174\232\130\164\231\154\132\228\189\156\232\128\133id\230\136\150\232\128\133ModelID\228\184\141\230\152\175\228\184\170\230\149\176\229\173\151"
      end
      if type(cfg) == "table" then
        if cfg.ModelID ~= modelid or cfg.Uin ~= author_uin then
          return ErrorCode.PRECHECK_ERROR, "\233\133\141\231\189\174\231\154\132Uin\229\146\140ModelID\229\146\140\229\143\130\230\149\176\233\135\140\233\157\162\231\154\132\228\184\141\228\184\128\232\135\180"
        end
        local now = self.now
        if cfg.BeginTime and cfg.BeginTime ~= 0 and now < cfg.BeginTime then
          return ErrorCode.PRECHECK_ERROR, "\229\188\128\229\167\139\230\151\182\233\151\180\232\191\152\230\178\161\230\156\137\229\136\176 cfg.BeginTime = " .. tostring(cfg.BeginTime)
        end
        if cfg.EndTime and cfg.EndTime ~= 0 and now > cfg.EndTime then
          return ErrorCode.PRECHECK_ERROR, "\229\183\178\231\187\143\232\191\135\228\186\134\231\187\147\230\157\159\230\151\182\233\151\180\228\186\134, cfg.EndTime = " .. tostring(cfg.EndTime)
        end
        local env = self.utils and self.utils.env or 0
        if cfg.CloseEnv and cfg.CloseEnv == env then
          return ErrorCode.PRECHECK_ERROR, "\229\189\147\229\137\141\231\142\175\229\162\131\228\184\141\229\188\128\230\148\190, current env = " .. tostring(env) .. " cfg.CloseEnv = " .. tostring(cfg.CloseEnv)
        end
        local CostType = cfg.CostType
        if CostType and 0 < CostType then
          if CostType == 1 then
            local ItemID = cfg.ItemID
            if ItemID <= 0 then
              return ErrorCode.PRECHECK_ERROR, "avatar\231\154\174\232\130\164, \231\154\174\232\130\164\231\154\132\228\187\183\230\160\188, \233\129\147\229\133\183ID\230\178\161\230\156\137\233\133\141\231\189\174"
            end
            local num = self:item_num(ItemID)
            if num < cfg.Num then
              local diff = cfg.Num - num
              local minicoin = diff * cfg.ExchangeRate
              if not self:minicoin_enough(minicoin) then
                return ErrorCode.PRECHECK_MINICOIN_NOT_ENOUGH, "avatar\231\154\174\232\130\164, \233\129\147\229\133\183\228\184\141\232\182\179,\232\191\183\228\189\160\229\184\129\228\185\159\228\184\141\229\164\159"
              else
              end
            else
            end
          elseif CostType == 2 then
            if not self:minicoin_enough(cfg.Num) then
              return ErrorCode.PRECHECK_MINICOIN_NOT_ENOUGH, "avatar\231\154\174\232\130\164, \232\191\183\228\189\160\229\184\129\228\184\141\229\164\159"
            else
            end
          elseif CostType == 3 then
            if 0 >= cfg.ItemID then
              return ErrorCode.PRECHECK_ERROR, "avatar\231\154\174\232\130\164, \231\154\174\232\130\164\231\154\132\228\187\183\230\160\188, \233\129\147\229\133\183ID\230\178\161\230\156\137\233\133\141\231\189\174"
            end
            if not self:item_enough(cfg.ItemID) then
              return ErrorCode.PRECHECK_ITEM_NOT_ENOUGH, "avatar\231\154\174\232\130\164, \233\129\147\229\133\183\228\184\141\229\164\159"
            else
            end
          elseif CostType == 4 then
            if not self:minibean_enough(cfg.Num) then
              return ErrorCode.PRECHECK_MINIBEAN_NOT_ENOUGH, "avatar\231\154\174\232\130\164, \232\191\183\228\189\160\232\177\134\228\184\141\232\182\179"
            else
            end
          elseif CostType == 5 then
            local ItemID = cfg.ItemID
            if ItemID <= 0 then
              return ErrorCode.PRECHECK_ERROR, "avatar\231\154\174\232\130\164, \231\154\174\232\130\164\231\154\132\228\187\183\230\160\188, \233\129\147\229\133\183ID\230\178\161\230\156\137\233\133\141\231\189\174"
            end
            local num = self:item_num(ItemID)
            if num < cfg.Num then
              local diff = cfg.Num - num
              local minibean = diff * cfg.ExchangeRate
              if not self:minibean_enough(minibean) then
                return ErrorCode.PRECHECK_MINIBEAN_NOT_ENOUGH, "avatar\231\154\174\232\130\164, \233\129\147\229\133\183\228\184\141\232\182\179,\232\191\183\228\189\160\232\177\134\228\185\159\228\184\141\229\164\159"
              else
              end
            else
            end
          else
            if CostType == 8 and not self:adpoint_enough(cfg.Num) then
              return ErrorCode.ACCOUNT_AD_POINT_NOT_ENOUGH, "avatar\231\154\174\232\130\164, \232\191\183\228\189\160\231\130\185\228\184\141\232\182\179"
            else
            end
          end
        end
      end
      return ErrorCode.OK
    end,
    set_avatar_count = function(self, count)
      return ErrorCode.OK
    end,
    avatar_wish_add = function(self, id)
      if type(id) ~= "string" then
        return ErrorCode.PRECHECK_TYPE_ERROR, " id\228\184\141\230\152\175\229\173\151\228\184\178\228\184\178"
      end
      local a, b = id:match("(%d+)%.(%d+)")
      if not a or not b then
        return ErrorCode.PRECHECK_TYPE_ERROR, " id \228\184\141\230\152\175 xxx.xxx\230\160\188\229\188\143\231\154\132"
      end
      local leveldb = self.leveldb
      local list = leveldb and leveldb.avatar and leveldb.avatar.wish or {}
      for i, v in ipairs(list) do
        if v == id then
          return ErrorCode.PRECHECK_TYPE_ERROR, " \229\183\178\231\187\143\230\156\137\228\186\134"
        end
      end
      return ErrorCode.OK
    end,
    avatar_wish_rm = function(self, id)
      if type(id) ~= "string" then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      local a, b = id:match("(%d+)%.(%d+)")
      if not a or not b then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      return ErrorCode.OK
    end,
    dev_item_buy = function(self, info)
      if type(info) ~= "table" then
        return ErrorCode.PRECHECK_TYPE_ERROR, " \232\180\173\228\185\176\228\191\161\230\129\175\229\191\133\233\161\187\230\152\175\228\184\170table"
      end
      if type(info.AuthorUin) == "number" then
        info.AuthorUin = tostring(info.AuthorUin)
      end
      if type(info.AuthorUin) ~= "string" then
        return ErrorCode.PRECHECK_TYPE_ERROR, "\229\134\133\232\180\173\228\191\161\230\129\175\228\184\173\231\188\186\229\176\145\229\156\176\229\155\190\228\189\156\232\128\133Uin\228\191\161\230\129\175"
      end
      if type(info.HostUin) == "nil" then
        info.HostUin = "0"
      end
      if type(info.HostUin) == "number" then
        info.HostUin = tostring(info.HostUin)
      end
      if type(info.HostUin) ~= "string" then
        return ErrorCode.PRECHECK_TYPE_ERROR, "\229\134\133\232\180\173\228\191\161\230\129\175\228\184\173\231\188\186\229\176\145\230\136\191\228\184\187Uin\228\191\161\230\129\175"
      end
      if type(info.MapID) == "number" then
        info.MapID = tostring(info.MapID)
      end
      if type(info.MapID) ~= "string" then
        return ErrorCode.PRECHECK_TYPE_ERROR, "\229\134\133\232\180\173\228\191\161\230\129\175\231\188\186\229\176\145\229\156\176\229\155\190ID\228\191\161\230\129\175"
      end
      if type(info.ItemID) ~= "number" or info.ItemID == 0 then
        return ErrorCode.PRECHECK_TYPE_ERROR, "\229\134\133\232\180\173\228\191\161\230\129\175\228\184\173\231\188\186\229\176\145\233\129\147\229\133\183ID"
      end
      if type(info.ItemNum) ~= "number" or 0 >= info.ItemNum then
        return ErrorCode.PRECHECK_TYPE_ERROR, "\229\134\133\232\180\173\228\191\161\230\129\175\228\184\173\231\188\186\229\176\145\233\129\147\229\133\183\230\149\176\233\135\143"
      end
      return ErrorCode.OK
    end,
    dev_item_consume = function(self, info)
      return ErrorCode.OK
    end,
    children_recharge_email_set = function(self, Email)
      if type(Email) ~= "string" then
        return ErrorCode.PRECHECK_TYPE_ERROR, "Email\229\191\133\233\161\187\228\184\186\229\144\136\230\179\149\231\154\132\233\130\174\228\187\182\229\156\176\229\157\128"
      end
      return ErrorCode.OK
    end,
    adpoint_sub = function(self, num)
      local leveldb = self.leveldb
      local ADPoint = leveldb and leveldb.ADPoint or 0
      if num < 0 then
        return ErrorCode.FAILED
      end
      if num > ADPoint then
        return ErrorCode.ACCOUNT_AD_POINT_NOT_ENOUGH
      end
      return ErrorCode.OK
    end,
    personal_show_buy_seat = function(self, seat)
      if self:personal_show_seat_is_valid(seat) then
        return ErrorCode.ACCOUNT_SEAT_BUY_REPEAT
      end
      if not self:minibean_enough(100) then
        return ErrorCode.PRECHECK_MINIBEAN_NOT_ENOUGH
      end
      return ErrorCode.OK
    end,
    personal_show_set = function(self, seat, sectType, infos)
      if not self:personal_show_seat_is_valid(seat) then
        return ErrorCode.ACCOUNT_SEAT_NOT_BUY
      end
      if sectType == 1 then
        local skinid = infos
        local Account = self.Account
        if type(skinid) ~= "number" then
          return ErrorCode.PRECHECK_TYPE_ERROR
        end
        local now = self.now
        local ok = false
        local BillDataSvr = Account.BillDataSvr
        local RoleSkinNum = BillDataSvr.RoleSkinNum
        local RoleSkinInfo = BillDataSvr.RoleSkinInfo
        local istable = self.istable
        for i = istable and 1 or 0, istable and RoleSkinNum or RoleSkinNum - 1 do
          if RoleSkinInfo[i].SkinID == skinid then
            ok = true
            local ExpireTime = RoleSkinInfo[i].ExpireTime
            if ExpireTime == -1 then
              ok = true
              break
            end
            if now <= ExpireTime then
              ok = true
              break
            end
            do return ErrorCode.PRECHECK_SKIN_OUTDATE end
            break
          end
        end
        if not ok then
          local leveldb = self.leveldb
          local exRoleSkinInfo = leveldb.RoleSkinInfo
          if exRoleSkinInfo then
            for key, value in pairs(exRoleSkinInfo) do
              if value.SkinID == skinid then
                ok = true
                local ExpireTime = value.ExpireTime
                if ExpireTime == -1 then
                  ok = true
                  break
                end
                if now <= ExpireTime then
                  ok = true
                  break
                end
                do return ErrorCode.PRECHECK_SKIN_OUTDATE end
                break
              end
            end
          end
        end
        if not ok then
          return ErrorCode.PRECHECK_DO_NOT_HAS_THIS_SKIN
        end
      elseif sectType == 2 then
        local rs = self.pre.avatar_seat_use(infos)
        if rs ~= ErrorCode.OK then
          return rs
        end
      end
      return ErrorCode.OK
    end
  },
  avatar_seat_valid_keys = function(self)
    return {
      name = "string",
      scale = "number",
      status = "string",
      ts = "number"
    }
  end,
  avatar_skin_valid_keys = function(self)
    return {
      seq = "string",
      Uin = "number",
      AuthorUin = "number",
      ModelID = "number",
      Part = "number",
      ExpireTime = "number",
      Data = "table",
      CreateTime = "number",
      ModifyTime = "number",
      Tag = "number"
    }
  end,
  get_pkg_list = function(self)
    local account_def = self.account_def
    local ApiGroupDef = account_def.ApiGroupDef
    local ApiDef = account_def.ApiDef
    local DefCache = self.DefCache
    if not ApiGroupDef then
      return {}
    end
    if not ApiDef then
      return {}
    end
    if not DefCache then
      return
    end
    DefCache.ApiIDListByGroupID = DefCache.ListByGroupID or delegate(function()
      local t = {}
      for k, v in pairs(ApiGroupDef) do
        if type(v) == "table" then
          t[v.GroupID] = t[v.GroupID] or {}
          table.insert(t[v.GroupID], v.ApiID)
        end
      end
      return t
    end)
    DefCache.ApiID2GroupID = DefCache.ApiID2GroupID or delegate(function()
      local t = {}
      for k, v in pairs(ApiGroupDef) do
        if type(v) == "table" then
          t[v.ApiID] = v.GroupID
        end
      end
      return t
    end)
    local Account = self.Account
    local apiid = Account.ApiID
    local pkg = ApiDef[apiid] and ApiDef[apiid].Package
    local GroupID = DefCache.ApiID2GroupID[apiid]
    local ApiIDList = GroupID and DefCache.ApiIDListByGroupID[GroupID]
    if not ApiIDList then
      return pkg and pkg ~= "" and {pkg} or {}
    end
    local l = {}
    local t = {}
    for i, v in ipairs(ApiIDList) do
      local def = ApiDef[v]
      local pkg = def and def.Package
      if pkg and pkg ~= "" then
        t[pkg] = "ok"
      end
    end
    for k, v in pairs(t) do
      table.insert(l, k)
    end
    table.sort(l, function(a, b)
      if a == pkg then
        return true
      end
      if b == pkg then
        return false
      end
      return a < b
    end)
    return l
  end,
  logput = function(self, key, value)
  end,
  isFreeze = function(self)
    local Account = self.Account
    local now = self.now
    local FreezeStartTime = Account.FreezeStartTime or 0
    local FreezeEndTime = Account.FreezeEndTime or 0
    if 0 <= FreezeStartTime and 0 < FreezeEndTime then
      return now >= FreezeStartTime and now <= FreezeEndTime
    end
    return false
  end,
  resetdata = function(self, data)
  end,
  tick = function(self, ts)
    self.today:tick(ts)
    self.week:tick(ts)
    self.timedata:tick(ts)
  end,
  IsSameWeek = function(self, t1, t2)
    return self.utils.IsSameWeek(t1, t2)
  end,
  IsSameDay = function(self, t1, t2)
    return self.utils.IsSameDay(t1, t2)
  end,
  merge = function(self, tbl)
    assert(false)
  end,
  fill = function(self, a, b)
    assert(false)
  end,
  marklocaldirty = function(self)
  end,
  tostring = function(self, value)
    if type(value) == "string" then
      return value
    elseif type(value) == "string" then
      return tostring(value)
    end
  end,
  debug = function(self, ...)
    print(...)
  end,
  warn = function(self, ...)
    print("WARN: ", ...)
  end,
  error = function(self, ...)
    print("ERROR: ", ...)
  end,
  foreach = function(self, array, count, func)
    if type(array) == "cdata" then
      for i = 0, count - 1 do
        func(array[i])
      end
    else
      for i = 1, count do
        func(array[i])
      end
    end
  end,
  randomseed = function(self, seed)
    assert(false)
  end,
  random = function(self, min, max)
    assert(false)
  end,
  ctxput = function(self, key, value)
  end,
  ctxpop = function(self, key)
  end,
  ctxget = function(self, key)
  end,
  ctxclear = function(self, key)
  end,
  ctxset = function(self, key, value)
  end,
  version_info = function(self)
    local version = self.version
    local info = {}
    for i, v in ipairs(versionkeys) do
      info[i] = version and version[v] or 0
    end
    return info
  end,
  flagpos_check = function(self, flagpos)
    if flagpos == 0 then
      return true
    end
    local istable = self.istable
    local Account = self.Account
    local BillDataSvr = Account.BillDataSvr
    local bit = self.bit
    local ItemUnlock = BillDataSvr.ItemUnlock
    local FlagIntNum = ItemUnlock.FlagIntNum
    local FlagInt = ItemUnlock.FlagInt
    if FlagIntNum == 0 then
      return false
    end
    if not FlagInt then
      return false
    end
    local index = math.floor(flagpos / 32) + (istable and 1 or 0)
    if istable then
      if FlagIntNum < index then
        return false
      end
    elseif FlagIntNum <= index then
      return false
    end
    local bitposition = flagpos % 32
    if bit.band(FlagInt[index], bit.lshift(1, bitposition)) ~= 0 then
      return true
    end
    return false
  end,
  flagpos_set = function(self, flagpos)
    if flagpos == 0 then
      return
    end
    local istable = self.istable
    local Account = self.Account
    local BillDataSvr = Account.BillDataSvr
    local bit = self.bit
    local ItemUnlock = BillDataSvr.ItemUnlock
    local FlagIntNum = ItemUnlock.FlagIntNum
    local FlagInt = ItemUnlock.FlagInt
    if not FlagInt then
      FlagInt = {}
      ItemUnlock.FlagInt = FlagInt
    end
    local index = math.floor(flagpos / 32) + (istable and 1 or 0)
    if istable then
      if FlagIntNum < index then
        FlagIntNum = index
      end
      for i = 1, index do
        FlagInt[i] = FlagInt[i] or 0
      end
    elseif index >= FlagIntNum then
      FlagIntNum = index + 1
    end
    local bitposition = flagpos % 32
    self:merge({
      Account = {
        BillDataSvr = {
          ItemUnlock = {
            FlagIntNum = FlagIntNum,
            FlagInt = {
              [istable and index or index + 1] = bit.bor(FlagInt[index], bit.lshift(1, bitposition))
            }
          }
        }
      }
    })
    return ErrorCode.OK
  end,
  awardflag_check = function(self, groupid)
    if groupid == 0 then
      return true
    end
    local istable = self.istable
    local Account = self.Account
    local BillDataSvr = Account.BillDataSvr
    local bit = self.bit
    local ItemUnlock = BillDataSvr.ItemUnlock
    local AwardFlagIntNum = ItemUnlock.AwardFlagIntNum
    local AwardFlagInt = ItemUnlock.AwardFlagInt
    if AwardFlagIntNum == 0 then
      return false
    end
    if not AwardFlagInt then
      return false
    end
    local index = math.floor(groupid / 32) + (istable and 1 or 0)
    if istable then
      if AwardFlagIntNum < index then
        return false
      end
    elseif AwardFlagIntNum <= index then
      return false
    end
    local bitposition = groupid % 32
    if bit.band(AwardFlagInt[index], bit.lshift(1, bitposition)) ~= 0 then
      return true
    end
    return false
  end,
  awardflag_set = function(self, groupid)
    if groupid == 0 then
      return
    end
    local istable = self.istable
    local Account = self.Account
    local BillDataSvr = Account.BillDataSvr
    local bit = self.bit
    local ItemUnlock = BillDataSvr.ItemUnlock
    local AwardFlagIntNum = ItemUnlock.AwardFlagIntNum
    local AwardFlagInt = ItemUnlock.AwardFlagInt
    if not AwardFlagInt then
      AwardFlagInt = {}
      ItemUnlock.AwardFlagInt = AwardFlagInt
    end
    local index = math.floor(groupid / 32) + (istable and 1 or 0)
    if istable then
      if AwardFlagIntNum < index then
        AwardFlagIntNum = index
      end
      for i = 1, index do
        AwardFlagInt[i] = AwardFlagInt[i] or 0
      end
    elseif index >= AwardFlagIntNum then
      AwardFlagIntNum = index + 1
    end
    local bitposition = groupid % 32
    self:merge({
      Account = {
        BillDataSvr = {
          ItemUnlock = {
            AwardFlagIntNum = AwardFlagIntNum,
            AwardFlagInt = {
              [istable and index or index + 1] = bit.bor(AwardFlagInt[index], bit.lshift(1, bitposition))
            }
          }
        }
      }
    })
    return ErrorCode.OK
  end,
  item_enough = function(self, itemid, itemnum)
    if itemnum <= 0 then
      return true
    end
    local const = self.const
    if itemid == const.ITEM_ID_MINI_BEAN then
      return self:minibean_enough(itemnum)
    end
    if itemid == const.ITEM_ID_TREE_EXP then
      return self:chestexp_enough(itemnum)
    end
    if itemid == const.ITEM_ID_MINI_COIN then
      return self:minicoin_enough(itemnum)
    end
    local account_def = self.account_def
    local ItemConvertDef = account_def.ItemConvertDef
    if ItemConvertDef then
      local iteminfo = ItemConvertDef[itemid]
      if iteminfo then
        return self:rider_fragment_enough(itemid, itemnum)
      end
    end
    local Account = self.Account
    local BillDataSvr = Account.BillDataSvr
    local ItemInfoNum = BillDataSvr.ItemInfoNum
    local ItemInfo = BillDataSvr.ItemInfo
    local money_num = 0
    local leveldb = self.leveldb
    if leveldb and leveldb.ItemInfo then
      for i, v in ipairs(leveldb.ItemInfo) do
        if v.ItemID == itemid then
          money_num = v.Num
          break
        end
      end
    end
    if itemnum <= money_num then
      return true
    end
    if self.universe then
      local ItemInfoEx = leveldb and leveldb.ItemInfoEx or {}
      for i, v in ipairs(ItemInfoEx) do
        if v.ItemID == itemid and itemnum <= v.Num + money_num then
          return true
        end
      end
    elseif leveldb and leveldb.ItemInfoNew then
      for i, v in ipairs(leveldb.ItemInfoNew) do
        if v.ItemID == itemid and itemnum <= v.Num + money_num then
          return true
        end
      end
    end
    local istable = self.istable
    for i = istable and 1 or 0, istable and ItemInfoNum or ItemInfoNum - 1 do
      local Item = ItemInfo[i]
      if Item.ItemID == itemid and itemnum <= Item.Num + money_num then
        return true
      end
    end
    return false
  end,
  item_num = function(self, itemid)
    local Account = self.Account
    local BillDataSvr = Account.BillDataSvr
    local ItemInfoNum = BillDataSvr.ItemInfoNum
    local ItemInfo = BillDataSvr.ItemInfo
    local account_def = self.account_def
    local ItemConvertDef = account_def.ItemConvertDef
    if if_show_fragment_convert() and ItemConvertDef then
      local iteminfo = ItemConvertDef[itemid]
      if iteminfo then
        return self:rider_fragment_num(itemid)
      end
    end
    local money_num = 0
    local leveldb = self.leveldb
    if leveldb and leveldb.ItemInfo then
      for i, v in ipairs(leveldb.ItemInfo) do
        if v.ItemID == itemid then
          money_num = v.Num
          break
        end
      end
    end
    if self.universe then
      local ItemInfoEx = leveldb and leveldb.ItemInfoEx or {}
      for i, v in ipairs(ItemInfoEx) do
        if v.ItemID == itemid then
          return v.Num + money_num
        end
      end
    elseif leveldb and leveldb.ItemInfoNew then
      for i, v in ipairs(leveldb.ItemInfoNew) do
        if v.ItemID == itemid then
          money_num = v.Num + money_num
          break
        end
      end
    end
    local istable = self.istable
    for i = istable and 1 or 0, istable and ItemInfoNum or ItemInfoNum - 1 do
      local Item = ItemInfo[i]
      if Item.ItemID == itemid then
        return Item.Num + money_num
      end
    end
    return 0 + money_num
  end,
  item_gen = function(self, itemid, itemnum)
    itemnum = itemnum or 1
    local list = {}
    local ItemUseSkinDef = self.ItemUseSkinDef
    if ItemUseSkinDef[itemid] then
      return list
    end
    for itemidx = 1, itemnum do
      local account_def = self.account_def
      local ItemUseDef = account_def.ItemUseDef
      local cfg = ItemUseDef and ItemUseDef[itemid]
      local GenItem = cfg.GenItem
      if cfg.GenType == 1 then
        for i, o in ipairs(GenItem) do
          local id = o.GenItemID
          if type(id) == "number" and 0 < id then
            local min = o.MinNum
            local rand = o.RandNum
            table.insert(list, {
              id,
              (min + (rand == 0 and 0 or self:random(0, rand))) * 1
            })
          end
        end
      else
        local total = 0
        for i, o in ipairs(GenItem) do
          if type(o.GenItemID) == "number" and o.GenItemID > 0 then
            total = total + (type(o.Odds) == "number" and o.Odds or 1)
          end
        end
        local rato = math.ceil(total / 10000)
        if rato <= 0 then
          rato = 1
        end
        local random = self:random(1, total / rato) * rato
        local num = 0
        for i, o in ipairs(GenItem) do
          if type(o.GenItemID) == "number" and o.GenItemID > 0 then
            self:error("account item_gen:", random, num, o.GenItemID)
            num = num + (type(o.Odds) == "number" and o.Odds or 1)
            if random <= num then
              local id = o.GenItemID
              local min = o.MinNum
              local rand = o.RandNum
              table.insert(list, {
                id,
                (min + (rand == 0 and 0 or self:random(0, rand))) * 1
              })
              break
            end
          end
        end
      end
    end
    local m = {}
    for i, v in ipairs(list) do
      m[v[1]] = (m[v[1]] or 0) + v[2]
    end
    local ret = {}
    for k, v in pairs(m) do
      table.insert(ret, {k, v})
    end
    return ret
  end,
  item_rm = function(self, itemid, itemnum)
    if itemnum <= 0 then
      return
    end
    local const = self.const
    if itemid == const.ITEM_ID_MINI_BEAN then
      return self:minibean_rm(itemnum)
    end
    if itemid == const.ITEM_ID_TREE_EXP then
      return self:chestexp_rm(itemnum)
    end
    if itemid == const.ITEM_ID_MINI_COIN then
      return self:minicoin_rm(itemnum)
    end
    if if_show_fragment_convert() then
      local account_def = self.account_def
      local ItemConvertDef = account_def.ItemConvertDef
      if ItemConvertDef then
        local iteminfo = ItemConvertDef[itemid]
        if iteminfo then
          return self:rm_rider_fragment(itemid, itemnum)
        end
      end
    end
    local leveldb = self.leveldb
    local money_num = 0
    if leveldb and leveldb.ItemInfo then
      for i, v in ipairs(leveldb.ItemInfo) do
        if v.ItemID == itemid then
          if itemnum <= v.Num then
            self:merge({
              leveldb = {
                ItemInfo = {
                  [i] = {
                    ItemID = itemid,
                    Num = v.Num - itemnum
                  }
                }
              }
            })
            money_num = itemnum
            break
          end
          self:merge({
            leveldb = {
              ItemInfo = {
                [i] = {ItemID = itemid, Num = 0}
              }
            }
          })
          money_num = v.Num
          break
        end
      end
    end
    local itemnum_not_money = itemnum - money_num
    if self.universe then
      local ItemInfoEx = leveldb and leveldb.ItemInfoEx or {}
      for i, v in ipairs(ItemInfoEx) do
        if v.ItemID == itemid then
          if 0 >= v.Num - itemnum then
            local exdata = {}
            exdata.otherdata = {
              Num = v.Num,
              ItemID = v.ItemID
            }
            self:merge({
              leveldb = {
                ItemInfoEx = {}
              }
            }, exdata)
            table.remove(ItemInfoEx, i)
          else
            self:merge({
              leveldb = {
                ItemInfoEx = {
                  [i] = {
                    Num = v.Num - itemnum_not_money,
                    ItemID = itemid
                  }
                }
              }
            })
          end
          return ErrorCode.OK
        end
      end
    elseif leveldb and leveldb.ItemInfoNew then
      for i, v in ipairs(leveldb.ItemInfoNew) do
        if v.ItemID == itemid then
          if itemnum_not_money <= v.Num then
            self:merge({
              leveldb = {
                ItemInfoNew = {
                  [i] = {
                    ItemID = itemid,
                    Num = v.Num - itemnum_not_money
                  }
                }
              }
            })
          else
            leveldb.ItemInfoNew[i].Num = 0
            table.remove(leveldb.ItemInfoNew, i)
            self:markdirty("leveldb")
          end
          return ErrorCode.OK
        end
      end
    end
    if 0 < itemnum_not_money then
      local Account = self.Account
      local BillDataSvr = Account.BillDataSvr
      local ItemInfoNum = BillDataSvr.ItemInfoNum
      local ItemInfo = BillDataSvr.ItemInfo
      local istable = self.istable
      for i = istable and 1 or 0, istable and ItemInfoNum or ItemInfoNum - 1 do
        local Item = ItemInfo[i]
        if Item.ItemID == itemid then
          if 0 >= Item.Num - itemnum then
            do
              local exdata = {}
              exdata.otherdata = {
                Num = Item.Num,
                ItemID = itemid
              }
              if istable then
                self:merge({
                  Account = {
                    BillDataSvr = {
                      ItemInfoNum = ItemInfoNum - 1,
                      ItemInfo = {}
                    }
                  }
                }, exdata)
                table.remove(ItemInfo, i)
                break
              end
              self:merge({
                Account = {
                  BillDataSvr = {
                    ItemInfoNum = ItemInfoNum - 1,
                    ItemInfo = {}
                  }
                }
              }, exdata)
              for j = i, ItemInfoNum - 2 do
                local a = ItemInfo[j]
                local b = ItemInfo[j + 1]
                self:fill(a, b)
              end
              self:resetdata(ItemInfo[ItemInfoNum - 1])
            end
            break
          end
          self:merge({
            Account = {
              BillDataSvr = {
                ItemInfo = {
                  [istable and i or i + 1] = {
                    Num = Item.Num - itemnum_not_money,
                    ItemID = itemid
                  }
                }
              }
            }
          })
          break
        end
      end
    end
    return ErrorCode.OK
  end,
  fruittime_rm = function(self, fruitIndex, stime)
    if stime <= 0 then
      return ErrorCode.FAILED
    end
    local index = fruitIndex
    local now = self.now
    local Chest = self.Chest
    local ChestInfo = Chest and Chest.ChestTreeInfo and Chest.ChestTreeInfo.ChestInfo
    local istable = self.istable
    local Time = ChestInfo and ChestInfo[istable and index + 1 or index].Time
    Time = Time - stime
    if now >= Time then
      Time = now
    end
    self:merge({
      Chest = {
        ChestTreeInfo = {
          ChestInfo = {
            [index + 1] = {Time = Time}
          }
        }
      }
    })
    return 0
  end,
  item_get_skinid = function(self, itemid)
    local ItemUseSkinDef = self.ItemUseSkinDef
    local item_use_skin_def = ItemUseSkinDef[itemid]
    local Tag = item_use_skin_def and item_use_skin_def.Tag
    if Tag and Tag == 6 then
      return item_use_skin_def.SkinID
    else
      return 0
    end
  end,
  item_unlock_skinid = function(self, itemid)
    local ItemUseSkinDef = self.ItemUseSkinDef
    local item_use_skin_def = ItemUseSkinDef[itemid]
    local Tag = item_use_skin_def and item_use_skin_def.Tag
    if Tag and Tag == 6 then
      return self:skin_unlock_skinid2(item_use_skin_def.SkinID)
    else
      return 0
    end
  end,
  item_add = function(self, itemid, itemnum, money_num)
    if not self.special_item then
      return ErrorCode.FAILED
    end
    if self.special_item[itemid] then
      return ErrorCode.OK
    end
    if itemnum <= 0 then
      return ErrorCode.FAILED
    end
    local ItemUseSkinDef = self.ItemUseSkinDef
    local item_use_skin_def = ItemUseSkinDef[itemid]
    local Tag = item_use_skin_def and item_use_skin_def.Tag
    if Tag and Tag == 4 then
      return ErrorCode.OK
    end
    if if_show_fragment_convert() then
      local account_def = self.account_def
      local ItemConvertDef = account_def.ItemConvertDef
      if ItemConvertDef then
        local iteminfo = ItemConvertDef[itemid]
        if iteminfo then
          return self:item_add_rider_fragment_2(itemid, itemnum)
        end
      end
    end
    if Tag and Tag == 6 then
      local SkinID = item_use_skin_def.SkinID
      local skin_expiretime = item_use_skin_def.ExpireTimeType
      local skin_add_num = 0
      local max_add = itemnum
      if 100 < max_add then
        max_add = 100
      end
      for i = 1, max_add do
        local already_has_this_skin, expiretime = self:skin_has(SkinID)
        self:error("item_add skin_has", self.Account.Uin, itemid, itemnum, SkinID, skin_add_num, already_has_this_skin, expiretime)
        if not already_has_this_skin or expiretime ~= -1 then
          self:skin_add(SkinID, skin_expiretime)
          skin_add_num = skin_add_num + 1
        else
          break
        end
      end
      if itemnum <= skin_add_num then
        return ErrorCode.OK
      end
      itemnum = itemnum - skin_add_num
      self:error("item_add skin", self.Account.Uin, itemid, itemnum, SkinID, skin_add_num)
    else
      self:error("item_add Tag~=6", self.Account.Uin, itemid, itemnum, Tag)
    end
    if Tag and Tag == 7 then
      local leveldb = self.leveldb
      local starttime = self.now
      if leveldb.avatar_pvc and leveldb.avatar_pvc > self.now then
        starttime = leveldb.avatar_pvc
      end
      self:merge({
        leveldb = {
          avatar_pvc = starttime + item_use_skin_def.Day * 86400
        }
      })
      return ErrorCode.OK
    end
    money_num = money_num or 0
    local const = self.const
    if itemid == const.ITEM_ID_MINI_BEAN then
      return self:minibean_add(itemnum)
    end
    if itemid == const.ITEM_ID_TREE_EXP then
      return self:chestexp_add(itemnum)
    end
    if itemid == const.ITEM_ID_MINI_COIN then
      return self:minicoin_add(itemnum)
    end
    local ITEM_ID_MINI_ADPOINT = 10009
    if itemid == ITEM_ID_MINI_ADPOINT then
      return self:adpoint_add(itemnum, true)
    end
    local leveldb = self.leveldb
    local Account = self.Account
    local BillDataSvr = Account.BillDataSvr
    local ItemInfoNum = BillDataSvr.ItemInfoNum
    local ItemInfo = BillDataSvr.ItemInfo
    local MAX_ITEM_INFO_NUM = const.MAX_ITEM_INFO_NUM
    local itemnum_not_money = itemnum - money_num
    if 0 < money_num then
      local found_money = false
      for i, v in ipairs(leveldb.ItemInfo or {}) do
        if v.ItemID == itemid then
          self:merge({
            leveldb = {
              ItemInfo = {
                [i] = {
                  Num = (v.Num or 0) + money_num,
                  ItemID = itemid
                }
              }
            }
          })
          found_money = true
          break
        end
      end
      if not found_money then
        local size = table.getn(leveldb.ItemInfo or {})
        self:merge({
          leveldb = {
            ItemInfo = {
              [size + 1] = {Num = money_num, ItemID = itemid}
            }
          }
        })
      end
    end
    local found = false
    local istable = self.istable
    for i = istable and 1 or 0, istable and ItemInfoNum or ItemInfoNum - 1 do
      local Item = ItemInfo[i]
      if Item.ItemID == itemid then
        found = true
        self:merge({
          Account = {
            BillDataSvr = {
              ItemInfo = {
                [istable and i or i + 1] = {
                  Num = Item.Num + itemnum_not_money,
                  ItemID = itemid
                }
              }
            }
          }
        })
        break
      end
    end
    if not found then
      local found_leveldb = false
      if self.universe then
        for i, v in ipairs(leveldb.ItemInfoEx or {}) do
          if v.ItemID == itemid then
            self:merge({
              leveldb = {
                ItemInfoEx = {
                  [i] = {
                    Num = (v.Num or 0) + itemnum_not_money,
                    ItemID = itemid
                  }
                }
              }
            })
            found_leveldb = true
            break
          end
        end
      else
        for i, v in ipairs(leveldb.ItemInfoNew or {}) do
          if v.ItemID == itemid then
            self:merge({
              leveldb = {
                ItemInfoNew = {
                  [i] = {
                    Num = (v.Num or 0) + itemnum_not_money,
                    ItemID = itemid
                  }
                }
              }
            })
            found_leveldb = true
            break
          end
        end
      end
      if not found_leveldb then
        if ItemInfoNum >= MAX_ITEM_INFO_NUM then
          if self.universe then
            local size = table.getn(leveldb.ItemInfoEx or {})
            if MAX_ITEM_INFO_NUM > size then
              self:merge({
                leveldb = {
                  ItemInfoEx = {
                    [size + 1] = {Num = itemnum_not_money, ItemID = itemid}
                  }
                }
              })
              return ErrorCode.OK
            end
            self:ctxput("item.full", {
              itemid,
              itemnum,
              money_num
            })
            return ErrorCode.OK, "full"
          else
            local size = table.getn(leveldb.ItemInfoNew or {})
            if MAX_ITEM_INFO_NUM <= size then
              self:ctxput("item.full", {
                itemid,
                itemnum,
                money_num
              })
              return ErrorCode.OK, "full"
            else
              self:merge({
                leveldb = {
                  ItemInfoNew = {
                    [size + 1] = {Num = itemnum_not_money, ItemID = itemid}
                  }
                }
              })
            end
          end
        else
          if not self.istable then
            self:resetdata(ItemInfo[ItemInfoNum])
          end
          self:merge({
            Account = {
              BillDataSvr = {
                ItemInfoNum = ItemInfoNum + 1,
                ItemInfo = {
                  [ItemInfoNum + 1] = {ItemID = itemid, Num = itemnum_not_money}
                }
              }
            }
          })
        end
      end
    end
    return ErrorCode.OK
  end,
  item_can_add = function(self, itemid)
    local const = self.const
    if itemid == const.ITEM_ID_MINI_BEAN then
      return true
    end
    if itemid == const.ITEM_ID_TREE_EXP then
      return true
    end
    if itemid == const.ITEM_ID_MINI_COIN then
      return true
    end
    if itemid == 24601 then
      return true
    end
    local leveldb = self.leveldb
    local Account = self.Account
    local BillDataSvr = Account.BillDataSvr
    local ItemInfoNum = BillDataSvr.ItemInfoNum
    local ItemInfo = BillDataSvr.ItemInfo
    local MAX_ITEM_INFO_NUM = const.MAX_ITEM_INFO_NUM
    if self.universe then
      if ItemInfoNum >= MAX_ITEM_INFO_NUM and MAX_ITEM_INFO_NUM <= table.getn(leveldb.ItemInfoEx or {}) then
        local istable = self.istable
        for i = istable and 1 or 0, istable and ItemInfoNum or ItemInfoNum - 1 do
          local Item = ItemInfo[i]
          if Item.ItemID == itemid then
            return true
          end
        end
        for i, v in ipairs(leveldb.ItemInfoEx or {}) do
          if v.ItemID == itemid then
            return true
          end
        end
        return false
      end
    elseif ItemInfoNum >= MAX_ITEM_INFO_NUM and MAX_ITEM_INFO_NUM <= table.getn(leveldb.ItemInfoNew or {}) then
      local istable = self.istable
      for i = istable and 1 or 0, istable and ItemInfoNum or ItemInfoNum - 1 do
        local Item = ItemInfo[i]
        if Item.ItemID == itemid then
          return true
        end
      end
      for i, v in ipairs(leveldb.ItemInfoNew or {}) do
        if v.ItemID == itemid then
          return true
        end
      end
      return false
    end
    return true
  end,
  itemlist_can_add = function(self, list)
    local n = #list
    local ItemUseSkinDef = self.ItemUseSkinDef
    if 0 < n then
      local const = self.const
      local Account = self.Account
      local BillDataSvr = Account.BillDataSvr
      local ItemInfoNum = BillDataSvr.ItemInfoNum
      local ItemInfo = BillDataSvr.ItemInfo
      local leveldb = self.leveldb
      local MAX_ITEM_INFO_NUM = const.MAX_ITEM_INFO_NUM
      if self.universe then
        local m = {}
        local istable = self.istable
        for i = istable and 1 or 0, istable and ItemInfoNum or ItemInfoNum - 1 do
          local Item = ItemInfo[i]
          m[Item.ItemID] = true
        end
        for i, v in ipairs(leveldb.ItemInfoEx or {}) do
          m[v.ItemID] = true
        end
        for i = n, 1, -1 do
          local v = list[i]
          local itemid = type(v) == "number" and v or type(v.ItemID) == "number" and v.ItemID or nil
          if not itemid or m[itemid] or self.special_item and self.special_item[itemid] then
            n = n - 1
          end
          local item_use_skin_def = ItemUseSkinDef[itemid]
          local Tag = item_use_skin_def and item_use_skin_def.Tag
          if Tag and Tag == 4 then
            n = n - 1
          end
        end
        if n + ItemInfoNum + table.getn(leveldb.ItemInfoEx or {}) > 2 * MAX_ITEM_INFO_NUM then
          return false
        end
      elseif ItemInfoNum + table.getn(leveldb.ItemInfoNew or {}) + n >= MAX_ITEM_INFO_NUM * 2 then
        local m = {}
        local istable = self.istable
        for i = istable and 1 or 0, istable and ItemInfoNum or ItemInfoNum - 1 do
          local Item = ItemInfo[i]
          m[Item.ItemID] = true
        end
        for i, v in ipairs(leveldb.ItemInfoNew or {}) do
          m[v.ItemID] = true
        end
        for i = n, 1, -1 do
          local v = list[i]
          local itemid = type(v) == "number" and v or type(v.ItemID) == "number" and v.ItemID or nil
          if not itemid or m[itemid] or self.special_item[itemid] then
            n = n - 1
          end
          local item_use_skin_def = ItemUseSkinDef[itemid]
          local Tag = item_use_skin_def and item_use_skin_def.Tag
          if Tag and Tag == 4 then
            n = n - 1
          end
        end
        if ItemInfoNum + table.getn(leveldb.ItemInfoNew or {}) + n > MAX_ITEM_INFO_NUM * 2 then
          return false
        end
      end
    end
    return true
  end,
  is_iteminfo_full = function(self)
    local const = self.const
    local MAX_ITEM_INFO_NUM = const.MAX_ITEM_INFO_NUM
    local Account = self.Account
    local BillDataSvr = Account.BillDataSvr
    local ItemInfoNum = BillDataSvr.ItemInfoNum
    local leveldb = self.leveldb
    if self.universe then
      return MAX_ITEM_INFO_NUM <= ItemInfoNum and MAX_ITEM_INFO_NUM <= table.getn(leveldb.ItemInfoEx or {})
    end
    return MAX_ITEM_INFO_NUM <= ItemInfoNum and MAX_ITEM_INFO_NUM <= table.getn(leveldb.ItemInfoNew or {})
  end,
  rider_add = function(self, riderid, lv)
    local const = self.const
    local Account = self.Account
    local BillDataSvr = Account.BillDataSvr
    local UnlockRiderInfoNum = BillDataSvr.UnlockRiderInfoNum
    if UnlockRiderInfoNum < const.MAX_UNLOCK_ROLE_INFO_NUM then
      self:merge({
        Account = {
          BillDataSvr = {
            UnlockRiderInfoNum = UnlockRiderInfoNum + 1,
            UnlockRiderInfo = {
              [UnlockRiderInfoNum + 1] = {
                RiderID = riderid,
                RiderLevel = lv or 1
              }
            }
          }
        }
      })
      return
    end
    local leveldb = self.leveldb
    local leveldbUnlockRiderInfo = leveldb.UnlockRiderInfo or {}
    self:merge({
      leveldb = {
        UnlockRiderInfo = {
          [#leveldbUnlockRiderInfo + 1] = {
            RiderID = riderid,
            RiderLevel = lv or 1,
            ExpireTime = -1
          }
        }
      }
    })
  end,
  rider_add_bytime = function(self, riderid, lv, ExpireTime)
    local Account = self.Account
    local BillDataSvr = Account.BillDataSvr
    local UnlockRiderInfoNum = BillDataSvr.UnlockRiderInfoNum or 0
    local UnlockRiderInfo = BillDataSvr.UnlockRiderInfo or {}
    local add_flag
    local istable = self.istable
    if -1 == ExpireTime then
      local already_has, has_lv = self:rider_has(riderid)
      if not already_has then
        self:rider_add(riderid, lv)
        return true
      end
      if lv <= has_lv then
        return false
      end
      for i = has_lv, lv - 1 do
        self:rider_levelup(riderid)
      end
      return true
    end
    for key = istable and 1 or 0, istable and UnlockRiderInfoNum or UnlockRiderInfoNum - 1 do
      if UnlockRiderInfo[key].RiderID == riderid and lv <= UnlockRiderInfo[key].RiderLevel then
        return false
      end
    end
    local leveldb = self.leveldb
    local leveldbUnlockRiderInfo = leveldb.UnlockRiderInfo or {}
    for k, v in ipairs(leveldbUnlockRiderInfo) do
      if v.RiderID == riderid and lv <= v.RiderLevel and v.ExpireTime == -1 then
        return false
      end
    end
    local add_flag = false
    for key, value in ipairs(leveldbUnlockRiderInfo) do
      if leveldbUnlockRiderInfo[key].RiderID == riderid and leveldbUnlockRiderInfo[key].RiderLevel == lv then
        add_flag = true
        local ExpireTime_end = 0
        if leveldbUnlockRiderInfo[key].ExpireTime > self.now then
          ExpireTime_end = leveldbUnlockRiderInfo[key].ExpireTime + ExpireTime
        else
          ExpireTime_end = self.now + ExpireTime
        end
        leveldbUnlockRiderInfo[key].RiderLevel = lv
        leveldbUnlockRiderInfo[key].ExpireTime = ExpireTime_end
      end
    end
    if false == add_flag then
      local ExpireTime_end = self.now + ExpireTime
      table.insert(leveldbUnlockRiderInfo, {
        RiderID = riderid,
        RiderLevel = lv,
        ExpireTime = ExpireTime_end
      })
    end
    leveldb.UnlockRiderInfo = leveldbUnlockRiderInfo
    self:markdirty("leveldb")
    return true
  end,
  rider_levelup = function(self, riderid)
    local Account = self.Account
    local BillDataSvr = Account.BillDataSvr
    local UnlockRiderInfoNum = BillDataSvr.UnlockRiderInfoNum
    local UnlockRiderInfo = BillDataSvr.UnlockRiderInfo
    local istable = self.istable
    for i = istable and 1 or 0, istable and UnlockRiderInfoNum or UnlockRiderInfoNum - 1 do
      if UnlockRiderInfo[i] and UnlockRiderInfo[i].RiderID == riderid then
        self:merge({
          Account = {
            BillDataSvr = {
              UnlockRiderInfo = {
                [istable and i or i + 1] = {
                  RiderID = riderid,
                  RiderLevel = UnlockRiderInfo[i].RiderLevel + 1
                }
              }
            }
          }
        })
        return
      end
    end
    local leveldb = self.leveldb
    local leveldbUnlockRiderInfo = leveldb.UnlockRiderInfo or {}
    for k, v in ipairs(leveldbUnlockRiderInfo) do
      if v.RiderID == riderid then
        leveldbUnlockRiderInfo[k].RiderLevel = v.RiderLevel + 1
      end
    end
    leveldb.UnlockRiderInfo = leveldbUnlockRiderInfo
    self:markdirty("leveldb")
  end,
  rider_has = function(self, riderid)
    local Account = self.Account
    local BillDataSvr = Account.BillDataSvr
    local UnlockRiderInfoNum = BillDataSvr.UnlockRiderInfoNum
    local UnlockRiderInfo = BillDataSvr.UnlockRiderInfo
    local istable = self.istable
    for i = istable and 1 or 0, istable and UnlockRiderInfoNum or UnlockRiderInfoNum - 1 do
      if UnlockRiderInfo[i] and UnlockRiderInfo[i].RiderID == riderid then
        return true, UnlockRiderInfo[i].RiderLevel
      end
    end
    local leveldb = self.leveldb
    local leveldbUnlockRiderInfo = leveldb.UnlockRiderInfo or {}
    for k, v in ipairs(leveldbUnlockRiderInfo) do
      if v.RiderID == riderid then
        return true, v.RiderLevel
      end
    end
    return false, 0
  end,
  rider_has_with_fullid = function(self, fullid)
    local Account = self.Account
    local BillDataSvr = Account.BillDataSvr
    local UnlockRiderInfoNum = BillDataSvr.UnlockRiderInfoNum
    local UnlockRiderInfo = BillDataSvr.UnlockRiderInfo
    local istable = self.istable
    for i = istable and 1 or 0, istable and UnlockRiderInfoNum or UnlockRiderInfoNum - 1 do
      if UnlockRiderInfo[i] and UnlockRiderInfo[i].RiderID == fullid or UnlockRiderInfo[i].RiderID + 1 == fullid or UnlockRiderInfo[i].RiderID + 2 == fullid then
        return true
      end
    end
    local leveldb = self.leveldb
    local UnlockRiderInfo = leveldb.UnlockRiderInfo or {}
    for key, value in ipairs(UnlockRiderInfo) do
      if UnlockRiderInfo[key] and (UnlockRiderInfo[key].RiderID == fullid or UnlockRiderInfo[key].RiderID + 1 == fullid or UnlockRiderInfo[key].RiderID + 2 == fullid) and (UnlockRiderInfo[key].ExpireTime > self.now or UnlockRiderInfo[key].ExpireTime == -1) then
        return true
      end
    end
    return false
  end,
  rider_has_with_fullid_level = function(self, riderid, lv)
    local Account = self.Account
    local BillDataSvr = Account.BillDataSvr
    local UnlockRiderInfoNum = BillDataSvr.UnlockRiderInfoNum
    local UnlockRiderInfo = BillDataSvr.UnlockRiderInfo
    local istable = self.istable
    for i = istable and 1 or 0, istable and UnlockRiderInfoNum or UnlockRiderInfoNum - 1 do
      if UnlockRiderInfo[i] and (UnlockRiderInfo[i].RiderID == riderid and lv <= UnlockRiderInfo[i].RiderLevel or riderid + lv == UnlockRiderInfo[i].RiderID) then
        return true
      end
    end
    local leveldb = self.leveldb
    local UnlockRiderInfo = leveldb.UnlockRiderInfo or {}
    for key, value in ipairs(UnlockRiderInfo) do
      if UnlockRiderInfo[key] and (UnlockRiderInfo[key].RiderID == riderid and lv <= UnlockRiderInfo[key].RiderLevel or riderid + lv == UnlockRiderInfo[key].RiderID) and (UnlockRiderInfo[key].ExpireTime > self.now or UnlockRiderInfo[key].ExpireTime == -1) then
        return true
      end
    end
    return false
  end,
  rider_rm = function(self, riderid)
    local Account = self.Account
    local BillDataSvr = Account.BillDataSvr
    local UnlockRiderInfoNum = BillDataSvr.UnlockRiderInfoNum
    local UnlockRiderInfo = BillDataSvr.UnlockRiderInfo
    local istable = self.istable
    local inaccount = false
    for i = istable and 1 or 0, istable and UnlockRiderInfoNum or UnlockRiderInfoNum - 1 do
      if UnlockRiderInfo[i] and UnlockRiderInfo[i].RiderID == riderid then
        inaccount = true
        if istable then
          self:merge({
            Account = {
              BillDataSvr = {
                UnlockRiderInfoNum = UnlockRiderInfoNum - 1
              }
            }
          })
          table.remove(UnlockRiderInfo, i)
        else
          self:merge({
            Account = {
              BillDataSvr = {
                UnlockRiderInfoNum = UnlockRiderInfoNum - 1
              }
            }
          })
          for j = i, UnlockRiderInfoNum - 2 do
            local a = UnlockRiderInfo[j]
            local b = UnlockRiderInfo[j + 1]
            self:fill(a, b)
          end
          self:resetdata(UnlockRiderInfo[UnlockRiderInfoNum - 1])
        end
      end
    end
    if not inaccount then
      local isexist = false
      local leveldb = self.leveldb
      local leveldbUnlockRiderInfo = leveldb.UnlockRiderInfo or {}
      for k, v in ipairs(leveldbUnlockRiderInfo) do
        if v and v.RiderID == riderid then
          table.remove(leveldbUnlockRiderInfo, k)
          isexist = true
          break
        end
      end
      if isexist then
        leveldb.UnlockRiderInfo = leveldbUnlockRiderInfo
        self:markdirty("leveldb")
      end
    end
    return ErrorCode.OK
  end,
  skin_has = function(self, skinid)
    local Account = self.Account
    local leveldb = self.leveldb
    local BillDataSvr = Account.BillDataSvr
    local RoleSkinNum = BillDataSvr.RoleSkinNum
    local RoleSkinInfo = BillDataSvr.RoleSkinInfo
    local istable = self.istable
    local now = self.now
    local inleveldb = false
    for i = istable and 1 or 0, istable and RoleSkinNum or RoleSkinNum - 1 do
      if RoleSkinInfo[i].SkinID == skinid then
        local ExpireTime = RoleSkinInfo[i].ExpireTime
        if ExpireTime == -1 then
          return true, -1, istable and i or i + 1
        elseif now < ExpireTime then
          return true, ExpireTime, istable and i or i + 1
        end
      end
    end
    local exRoleSkinInfo = leveldb.RoleSkinInfo
    if exRoleSkinInfo then
      for key, value in pairs(exRoleSkinInfo) do
        key = tonumber(key)
        if value.SkinID == skinid then
          inleveldb = true
          local ExpireTime = value.ExpireTime
          if ExpireTime == -1 then
            return true, -1, key, inleveldb
          elseif now < ExpireTime then
            return true, ExpireTime, key, inleveldb
          end
        end
      end
    end
    return false, 0, 0, inleveldb
  end,
  skin_unlock_skinid = function(self, skinid)
    do
      local PreUnLockSkin = self.PreUnLockSkin
      local PreUnLockSkinConfig = PreUnLockSkin and PreUnLockSkin[skinid]
      if PreUnLockSkinConfig then
        local UnLockList, UnLockSkinID = unpack(PreUnLockSkinConfig)
        if UnLockList and 0 < #UnLockList and UnLockSkinID then
          local ok = true
          for i, v in ipairs(UnLockList) do
            local already_has_this_skin, expiretime = self:skin_has(v)
            if already_has_this_skin and expiretime == -1 then
            else
              ok = false
              break
            end
          end
          if ok then
            return UnLockSkinID
          end
        end
      end
    end
    return 0
  end,
  skin_unlock_rider = function(self, skinid)
    local account_def = self.account_def
    local SkinCostDef = account_def.SkinCostDef
    local skin_cfg = skinid and SkinCostDef and SkinCostDef[skinid] and SkinCostDef[skinid][3]
    if skin_cfg and skin_cfg.ClearType and (1 == skin_cfg.ClearType or 3 == skin_cfg.ClearType) then
      self:error("skin_unlock_rider skin_cfg.ClearType:", skin_cfg.ClearType)
      local PreUnLockSkin = skin_cfg.PreUnLockSkin
      local already_has, lv = self:rider_has(PreUnLockSkin)
      if PreUnLockSkin and not already_has then
        self:rider_add(PreUnLockSkin, 0)
      end
    end
    return ErrorCode.OK
  end,
  skin_unlock_skinid2 = function(self, skinid)
    do
      local PreUnLockSkin = self.PreUnLockSkin
      local PreUnLockSkinConfig = PreUnLockSkin and PreUnLockSkin[skinid]
      if PreUnLockSkinConfig then
        local UnLockList, UnLockSkinID = unpack(PreUnLockSkinConfig)
        if UnLockList and 0 < #UnLockList and UnLockSkinID then
          local ok = true
          for i, v in ipairs(UnLockList) do
            if v ~= skinid then
              local already_has_this_skin, expiretime = self:skin_has(v)
              if already_has_this_skin and expiretime == -1 then
              else
                ok = false
                break
              end
            end
          end
          if ok then
            return UnLockSkinID
          end
        end
      end
    end
    return 0
  end,
  get_itemid_by_skinid = function(self, skinid, expire_time_type)
    if not skinid then
      return 0
    end
    skinid = tonumber(skinid) or 0
    expire_time_type = tonumber(expire_time_type) or 0
    self:error("get_itemid_by_skinid", skinid, expire_time_type)
    for itemid, item in pairs(self.ItemUseSkinDef) do
      if tonumber(item.SkinID) == skinid and tonumber(item.ExpireTimeType) == expire_time_type then
        return tonumber(itemid)
      end
    end
    return 0
  end,
  skin_modify_expiretime_batch = function(self, SkinList, reason)
    if type(SkinList) ~= "table" then
      self:error("skin_modify_expiretime_batch", SkinList, reason)
      return ErrorCode.FAILED, {}
    end
    local bAccountUpdate = false
    local bLeveldbUpdate = false
    local tbSkinsIDsOK = {}
    local tbSkinsIDsFailed = {}
    for i, Item in pairs(SkinList) do
      local code, bAccount, bLeveldb = self:skin_modify_expiretime(Item.SkinID, Item.ExpireTime, reason, true)
      if bAccount then
        bAccountUpdate = true
      end
      if bLeveldb then
        bLeveldbUpdate = true
      end
      if code == ErrorCode.OK then
        table.insert(tbSkinsIDsOK, Item.SkinID)
      else
        table.insert(tbSkinsIDsFailed, Item.SkinID)
      end
    end
    if bAccountUpdate then
      self.dirty.localdb = true
      self.dirty.mysqldb = true
      self.cache.Account = nil
      self.version.Account = (self.version.Account or 0) + 1
    end
    if bLeveldbUpdate then
      self.dirty.leveldb = true
      self.dirty.localdb = true
      self.cache.leveldb = nil
      self.version.leveldb = (self.version.leveldb or 0) + 1
    end
    if bAccountUpdate or bLeveldbUpdate then
      self.dbagent:markdirty(self.Account.Uin)
    end
    local retInfo = {Succ = tbSkinsIDsOK, Failed = tbSkinsIDsFailed}
    self:error("skin_modify_expiretime_batch", SkinList, retInfo)
    return ErrorCode.OK, retInfo
  end,
  skin_modify_expiretime = function(self, SkinID, ExpireTime, reason, bNoDirtyData)
    local iExpireTime = tonumber(ExpireTime) or 0
    local Account = self.Account
    local leveldb = self.leveldb
    local dirty = self.dirty
    local cache = self.cache
    local dbagent = self.dbagent
    local version = self.version
    local BillDataSvr = Account.BillDataSvr
    local RoleSkinNum = BillDataSvr.RoleSkinNum
    local RoleSkinInfo = BillDataSvr.RoleSkinInfo
    local istable = self.istable
    local now = self.now
    for i = istable and 1 or 0, istable and RoleSkinNum or RoleSkinNum - 1 do
      if RoleSkinInfo[i].SkinID == SkinID then
        RoleSkinInfo[i].ExpireTime = iExpireTime
        self.cluster.logger.printf("skin_modify_expiretime", {
          Uin = Account.Uin,
          ts = self.now,
          SkinID = SkinID,
          ExpireTime = iExpireTime,
          reason = reason,
          result = "ok"
        })
        if not bNoDirtyData then
          dirty.localdb = true
          dirty.mysqldb = true
          cache.Account = nil
          version.Account = (version.Account or 0) + 1
          dbagent:markdirty(Account.Uin)
        end
        return ErrorCode.OK, true, false
      end
    end
    local exRoleSkinInfo = leveldb.RoleSkinInfo
    if exRoleSkinInfo then
      for key, value in pairs(exRoleSkinInfo) do
        key = tonumber(key)
        if value.SkinID == SkinID then
          value.ExpireTime = iExpireTime
          self.cluster.logger.printf("skin_modify_expiretime", {
            Uin = Account.Uin,
            ts = self.now,
            SkinID = SkinID,
            ExpireTime = iExpireTime,
            reason = reason,
            result = "ok"
          })
          if not bNoDirtyData then
            dirty.leveldb = true
            dirty.localdb = true
            cache.leveldb = nil
            version.leveldb = (version.leveldb or 0) + 1
            dbagent:markdirty(Account.Uin)
          end
          return ErrorCode.OK, false, true
        end
      end
    end
    self.cluster.logger.printf("skin_modify_expiretime", {
      Uin = Account.Uin,
      ts = self.now,
      SkinID = SkinID,
      ExpireTime = iExpireTime,
      reason = reason,
      result = "failed"
    })
    return ErrorCode.FAILED, false, false
  end,
  skin_add_linkskin = function(self, skinid, ExpireTimeType)
    local account_def = self.account_def
    local SkinCostDef = account_def.SkinCostDef
    local expire_time_type = ExpireTimeType
    if ExpireTimeType == -1 then
      expire_time_type = 3
    end
    skinid = tonumber(skinid) or 0
    if skinid <= 0 then
      self:error("skin_add_linkskin1:", self.Account.Uin, skinid, ExpireTimeType)
      return
    end
    local bAlreadyHas_skinid, bExpiretime_skinid = self:skin_has(skinid)
    if not bAlreadyHas_skinid then
      self:error("skin_add_linkskin2:", self.Account.Uin, skinid, ExpireTimeType, bAlreadyHas_skinid, bExpiretime_skinid)
      return
    end
    local cfg = SkinCostDef[skinid] and SkinCostDef[skinid][expire_time_type]
    if not cfg then
      self:error("skin_add_linkskin3:", self.Account.Uin, skinid, ExpireTimeType, bAlreadyHas_skinid, bExpiretime_skinid)
      return
    end
    local szLinkSkin = cfg.LinkSkin
    if not szLinkSkin or szLinkSkin == "" then
      self:error("skin_add_linkskin4:", self.Account.Uin, skinid, ExpireTimeType, bAlreadyHas_skinid, bExpiretime_skinid)
      return
    end
    local tSkins = self.utils.split(tostring(szLinkSkin), ",")
    if not tSkins or #tSkins <= 0 then
      self:error("skin_add_linkskin5:", self.Account.Uin, skinid, ExpireTimeType, bAlreadyHas_skinid, bExpiretime_skinid, szLinkSkin)
      return
    end
    self:error("skin_add_linkskin7:", self.Account.Uin, skinid, ExpireTimeType, szLinkSkin)
    for i, id in ipairs(tSkins) do
      while true do
        local iSkinID = tonumber(id) or 0
        if iSkinID <= 0 then
          break
        end
        local bAlreadyHas, bExpiretime = self:skin_has(iSkinID)
        if not bAlreadyHas then
          self:skin_add(iSkinID, ExpireTimeType)
          break
        end
        if bExpiretime == -1 then
          break
        end
        if bExpiretime_skinid == -1 then
          self:skin_modify_expiretime(iSkinID, -1, "accountcs.skin_link_skin")
          break
        end
        if bExpiretime_skinid <= bExpiretime then
          break
        end
        self:skin_modify_expiretime(iSkinID, bExpiretime_skinid, "accountcs.skin_link_skin")
        break
      end
    end
  end,
  skin_add = function(self, skinid, ExpireTimeType)
    local code = self:skin_add_do(skinid, ExpireTimeType)
    if code == ErrorCode.OK then
      self:skin_add_linkskin(skinid, ExpireTimeType)
    end
    return code
  end,
  skin_add_do = function(self, skinid, ExpireTimeType)
    local now = self.now
    local Account = self.Account
    local leveldb = self.leveldb
    local BillDataSvr = Account.BillDataSvr
    local RoleSkinNum = BillDataSvr.RoleSkinNum
    local RoleSkinInfo = BillDataSvr.RoleSkinInfo
    local ok = false
    local istable = self.istable
    local ExpireTime = -1
    local expire_time_type = ExpireTimeType
    if ExpireTimeType == 1 then
      ExpireTime = 604800
    elseif ExpireTimeType == 2 then
      ExpireTime = 2592000
    elseif ExpireTimeType == 4 then
      ExpireTime = 86400
    else
      ExpireTime = -1
      expire_time_type = 3
    end
    local already_has_this_skin, already_has_skin_expiretime, already_has_skin_position, inleveldb = self:skin_has(skinid)
    self:error("skin_add:", self.Account.Uin, skinid, ExpireTimeType, already_has_this_skin, already_has_skin_expiretime, already_has_skin_position, inleveldb)
    if inleveldb then
      local exRoleSkinInfo = leveldb.RoleSkinInfo
      if already_has_this_skin and already_has_skin_expiretime then
        if already_has_skin_expiretime == -1 then
          local itemid = self:get_itemid_by_skinid(skinid, expire_time_type)
          self:error("skin_add-->item_add:", self.Account.Uin, skinid, ExpireTimeType, itemid)
          if 0 < itemid then
            self:item_add(itemid, 1)
          end
          return ErrorCode.OK
        end
        if ExpireTime ~= -1 then
          repeat
            self:merge({
              leveldb = {
                RoleSkinInfo = {
                  [already_has_skin_position] = {
                    ExpireTime = already_has_skin_expiretime + ExpireTime,
                    SkinID = skinid
                  }
                }
              }
            })
            do return ErrorCode.OK end
            do break end -- pseudo-goto
            if ExpireTime <= already_has_skin_expiretime - now then
              return ErrorCode.OK
            else
            end
          until true
        else
        end
      end
      for key, value in pairs(exRoleSkinInfo) do
        if value.SkinID == skinid then
          if ExpireTime ~= -1 then
            ExpireTime = (now >= value.ExpireTime and now or value.ExpireTime) + ExpireTime
          end
          ok = true
          self:merge({
            leveldb = {
              RoleSkinInfo = {
                [key] = {ExpireTime = ExpireTime, SkinID = skinid}
              }
            }
          })
          self:ctxput("skin_add.log", {ExpireTime = ExpireTime})
          break
        end
      end
    else
      if already_has_this_skin and already_has_skin_expiretime then
        if already_has_skin_expiretime == -1 then
          local itemid = self:get_itemid_by_skinid(skinid, expire_time_type)
          self:error("skin_add-->item_add:", self.Account.Uin, skinid, ExpireTimeType, itemid)
          if 0 < itemid then
            self:item_add(itemid, 1)
          end
          return ErrorCode.OK
        end
        if ExpireTime ~= -1 then
          repeat
            self:merge({
              Account = {
                BillDataSvr = {
                  RoleSkinInfo = {
                    [already_has_skin_position] = {
                      ExpireTime = already_has_skin_expiretime + ExpireTime,
                      SkinID = skinid
                    }
                  }
                }
              }
            })
            do return ErrorCode.OK end
            do break end -- pseudo-goto
            if ExpireTime <= already_has_skin_expiretime - now then
              return ErrorCode.OK
            else
            end
          until true
        else
        end
      end
      for i = istable and 1 or 0, istable and RoleSkinNum or RoleSkinNum - 1 do
        if RoleSkinInfo[i].SkinID == skinid then
          if ExpireTime ~= -1 then
            ExpireTime = (now >= RoleSkinInfo[i].ExpireTime and now or RoleSkinInfo[i].ExpireTime) + ExpireTime
          end
          ok = true
          self:merge({
            Account = {
              BillDataSvr = {
                RoleSkinInfo = {
                  [istable and i or i + 1] = {ExpireTime = ExpireTime, SkinID = skinid}
                }
              }
            }
          })
          self:ctxput("skin_add.log", {ExpireTime = ExpireTime})
          break
        end
      end
    end
    if not ok then
      if ExpireTime ~= -1 then
        ExpireTime = ExpireTime + now
      end
      local const = self.const
      local MAX_ROLE_SKIN_NUM = const.MAX_ROLE_SKIN_NUM
      if RoleSkinNum >= MAX_ROLE_SKIN_NUM then
        local newItemIndex = 1
        local lvRoleSkinInfo = leveldb.RoleSkinInfo or {}
        if lvRoleSkinInfo and type(lvRoleSkinInfo) == "table" then
          for index, item in pairs(lvRoleSkinInfo) do
            index = tonumber(index)
            if newItemIndex < index then
              newItemIndex = index
            end
          end
          newItemIndex = newItemIndex + 1
        end
        self:merge({
          leveldb = {
            RoleSkinInfo = {
              [newItemIndex] = {SkinID = skinid, ExpireTime = ExpireTime}
            }
          }
        })
        self:ctxput("skin_add.log", {ExpireTime = ExpireTime})
      else
        self:merge({
          Account = {
            BillDataSvr = {
              RoleSkinNum = RoleSkinNum + 1,
              RoleSkinInfo = {
                [RoleSkinNum + 1] = {SkinID = skinid, ExpireTime = ExpireTime}
              }
            }
          }
        })
        self:ctxput("skin_add.log", {ExpireTime = ExpireTime})
      end
    end
    if ExpireTime == -1 then
      local UnLockSkinID = self:skin_unlock_skinid(skinid)
      if 0 < UnLockSkinID then
        local code = self:skin_add(UnLockSkinID)
        if code ~= ErrorCode.OK then
          return code
        end
      end
      return self:skin_unlock_rider(skinid)
    end
    return ErrorCode.OK
  end,
  minicoin_rm = function(self, num)
    if num < 0 then
      return ErrorCode.OK
    end
    if not self:minicoin_enough(num) then
      return ErrorCode.PRECHECK_MINICOIN_NOT_ENOUGH
    end
    local leveldb = self.leveldb
    local account = self.Account
    local MiniCoin_From_CDKey = leveldb and leveldb.MiniCoinCDKey or 0
    local MiniCoin_From_Money = leveldb and leveldb.MiniCoin or 0
    local MiniCoin_From_Account = account and account.MiniCoin or 0
    local CanSendOther_Minicoin = leveldb and leveldb.CanSendOther_Minicoin or self.MiniCoin
    local rm_from_money = true
    local old_minicoin = self.MiniCoin
    local sub_num = num
    if 0 < sub_num then
      if MiniCoin_From_Money < sub_num then
        sub_num = sub_num - MiniCoin_From_Money
        MiniCoin_From_Money = 0
      else
        MiniCoin_From_Money = MiniCoin_From_Money - sub_num
        sub_num = 0
      end
    end
    if 0 < sub_num then
      if MiniCoin_From_CDKey < sub_num then
        sub_num = sub_num - MiniCoin_From_CDKey
        MiniCoin_From_CDKey = 0
      else
        MiniCoin_From_CDKey = MiniCoin_From_CDKey - sub_num
        sub_num = 0
      end
    end
    if 0 < sub_num then
      rm_from_money = false
      if MiniCoin_From_Account < sub_num then
        sub_num = sub_num - MiniCoin_From_Account
        MiniCoin_From_Account = 0
      else
        MiniCoin_From_Account = MiniCoin_From_Account - sub_num
        sub_num = 0
      end
    end
    if CanSendOther_Minicoin < old_minicoin then
      if CanSendOther_Minicoin > old_minicoin - num then
        CanSendOther_Minicoin = old_minicoin - num
      end
    else
      CanSendOther_Minicoin = CanSendOther_Minicoin - num
    end
    if MiniCoin_From_Money == 0 and MiniCoin_From_CDKey == 0 and MiniCoin_From_Account == 0 or CanSendOther_Minicoin < 0 then
      CanSendOther_Minicoin = 0
    end
    self:merge({
      leveldb = {
        MiniCoin = MiniCoin_From_Money,
        MiniCoinCDKey = MiniCoin_From_CDKey,
        CanSendOther_Minicoin = CanSendOther_Minicoin
      },
      Account = {MiniCoin = MiniCoin_From_Account}
    })
    return ErrorCode.OK, rm_from_money
  end,
  minicoin_add = function(self, num, MiniCoin_From_Money, MiniCoin_From_CDkey, MiniCoin_Cant_Present)
    if num <= 0 then
      return ErrorCode.OK
    end
    MiniCoin_Cant_Present = MiniCoin_Cant_Present or 0
    MiniCoin_From_Money = MiniCoin_From_Money or 0
    MiniCoin_From_CDkey = MiniCoin_From_CDkey or 0
    local leveldb = self.leveldb
    if not leveldb.CanSendOther_Minicoin then
      leveldb.CanSendOther_Minicoin = self.MiniCoin
    end
    if 0 > leveldb.CanSendOther_Minicoin then
      leveldb.CanSendOther_Minicoin = 0
    end
    self:merge({
      Account = {
        MiniCoin = self.Account.MiniCoin + (num - MiniCoin_From_Money - MiniCoin_From_CDkey)
      },
      leveldb = {
        MiniCoin = (leveldb and leveldb.MiniCoin or 0) + MiniCoin_From_Money,
        MiniCoinTotal = (leveldb and leveldb.MiniCoinTotal or 0) + MiniCoin_From_Money,
        MiniCoinCDKey = (leveldb and leveldb.MiniCoinCDKey or 0) + MiniCoin_From_CDkey,
        MiniCoinCDKeyTotal = (leveldb and leveldb.MiniCoinCDKeyTotal or 0) + MiniCoin_From_CDkey,
        CanSendOther_Minicoin = leveldb.CanSendOther_Minicoin + num - MiniCoin_Cant_Present
      }
    })
    return ErrorCode.OK
  end,
  minicoin_enough = function(self, num)
    local leveldb = self.leveldb
    return num <= self.Account.MiniCoin + (self.leveldb.MiniCoin or 0) + (self.leveldb.MiniCoinCDKey or 0)
  end,
  adpoint_add = function(self, num)
    if num <= 0 then
      return ErrorCode.FAILED
    end
    local today = self.today
    local adpoint = today:get("adpoint.add") or 0
    if 10000 < adpoint then
      return ErrorCode.ACCOUNT_AD_POINT_CANT_GET
    end
    today:set("adpoint.add", adpoint + num)
    self:merge({
      leveldb = {
        ADPoint = (self.leveldb.ADPoint or 0) + num
      }
    })
    return ErrorCode.OK
  end,
  adpoint_rm = function(self, num)
    if num <= 0 then
      return ErrorCode.FAILED
    end
    self:merge({
      leveldb = {
        ADPoint = (self.leveldb.ADPoint or 0) - num
      }
    })
    return ErrorCode.OK
  end,
  adpoint_enough = function(self, num)
    local leveldb = self.leveldb
    return ErrorCode.OK, num <= (leveldb.ADPoint or 0)
  end,
  minibean_add = function(self, num, MiniBean_From_MiniCoin)
    if num <= 0 then
      return
    end
    MiniBean_From_MiniCoin = MiniBean_From_MiniCoin or 0
    self:merge({
      Account = {
        MiniBean = self.Account.MiniBean + (num - MiniBean_From_MiniCoin)
      },
      leveldb = {
        MiniBean = (self.leveldb.MiniBean or 0) + MiniBean_From_MiniCoin
      }
    })
    return ErrorCode.OK
  end,
  minibean_rm = function(self, num)
    if num <= 0 then
      return
    end
    if not self:minibean_enough(num) then
      return ErrorCode.PRECHECK_MINIBEAN_NOT_ENOUGH
    end
    local leveldb = self.leveldb
    local MiniBean_From_MiniCoin = leveldb.MiniBean or 0
    local diff_free = 0
    local diff = 0
    if num <= MiniBean_From_MiniCoin then
      diff = num
      self:merge({
        leveldb = {
          MiniBean = MiniBean_From_MiniCoin - num
        },
        Account = {
          MiniBean = self.Account.MiniBean
        }
      })
    else
      diff = MiniBean_From_MiniCoin
      diff_free = num - MiniBean_From_MiniCoin
      self:merge({
        leveldb = {MiniBean = 0},
        Account = {
          MiniBean = self.Account.MiniBean - diff_free
        }
      })
    end
    return ErrorCode.OK, diff, diff_free
  end,
  minibean_enough = function(self, num)
    return num <= self.Account.MiniBean + (self.leveldb.MiniBean or 0)
  end,
  gen_key = function(self, newpasswd)
  end,
  chestexp_rm = function(self, num)
    local Chest = self.Chest
    self:merge({
      Chest = {
        ChestTreeInfo = {
          Exp = Chest.ChestTreeInfo.Exp - num
        }
      }
    })
    return ErrorCode.OK
  end,
  chestexp_add = function(self, num)
    local Chest = self.Chest
    self:merge({
      Chest = {
        ChestTreeInfo = {
          Exp = Chest.ChestTreeInfo.Exp + num
        }
      }
    })
    return ErrorCode.OK
  end,
  chestexp_enough = function(self, num)
    local Chest = self.Chest
    return num <= Chest.ChestTreeInfo.Exp
  end,
  random_chest_type = function(self)
    local online_def = self.online_def
    local ChestDef = online_def.ChestDef
    if not ChestDef.lot then
      local lot = {}
      local total = 0
      for k, v in pairs(ChestDef) do
        total = total + v.Prob
        for i = 1, v.Prob do
          table.insert(lot, v.Type)
        end
      end
      lot.n = total
      ChestDef.lot = lot
    end
    return ChestDef.lot[self:random(1, ChestDef.lot.n)]
  end,
  water2level = function(self, water)
    local online_def = self.online_def
    local WaterDef = online_def.WaterDef
    if not WaterDef.water2level then
      local t = {}
      for i, v in ipairs(WaterDef) do
        local from = v.Water
        local to = WaterDef[i + 1] and WaterDef[i + 1].Water - 1 or 100
        for w = from, to do
          t[w] = v.Level
        end
      end
      WaterDef.water2level = t
    end
    return WaterDef.water2level[water]
  end,
  exp2treelevel = function(self, exp)
    local online_def = self.online_def
    local ChestTreeDef = online_def.ChestTreeDef
    local lv = 1
    for i, def in ipairs(ChestTreeDef) do
      if exp < def.Exp then
        break
      end
      lv = def.Level
    end
    return lv
  end,
  getexpmax = function(self)
    local online_def = self.online_def
    local ChestTreeDef = online_def.ChestTreeDef
    if not ChestTreeDef.ExpMax then
      local max = 0
      for i, v in ipairs(ChestTreeDef) do
        if max < v.Exp then
          max = v.Exp
        end
      end
      ChestTreeDef.ExpMax = max
    end
    return ChestTreeDef.ExpMax
  end,
  chest_init = function(self)
    local now = self.now
    local const = self.const
    local online_def = self.online_def
    local Level = 1
    local chesttreecfg = online_def.ChestTreeDef[Level]
    local GoldChestNum = chesttreecfg.GoldChestNum
    local NormalChestNum = chesttreecfg.NormalChestNum
    local ChestInfo = {}
    for i = 1, GoldChestNum do
      table.insert(ChestInfo, {
        Status = const.CHEST_STATUS_DONE,
        Type = const.CHEST_TYPE_GOLDEN,
        Time = 0
      })
    end
    for i = 1, NormalChestNum do
      table.insert(ChestInfo, {
        Status = const.CHEST_STATUS_INIT,
        Type = self:random_chest_type(),
        Time = 0
      })
    end
    local WaterDef = online_def.WaterDef
    local WaterLevel = WaterDef[#WaterDef].Level
    local leveldb = self.leveldb
    self:merge({
      Account = {
        MiniBean = self.Account.MiniBean + 200
      },
      leveldb = {
        MiniBean = leveldb and leveldb.MiniBean or 0
      },
      Chest = {
        ChestTreeInfo = {
          Level = 1,
          Water = 100,
          Exp = 0,
          WaterLevel = WaterLevel,
          LastEffectWaterLevel = WaterLevel,
          LastWaterTime = now,
          ChestNum = GoldChestNum + NormalChestNum,
          ChestInfo = ChestInfo,
          IsLevelUp = 2,
          AddLevel = 0
        }
      }
    }, {reason = "chest_init"})
  end,
  get_homeharvestupdef = function(self)
    local DefCache = self.DefCache
    if not DefCache then
      return
    end
    if not DefCache.HomeHarvestUpDef then
      local HomeHarvestUpDef = self.HomeHarvestUpDef
      if HomeHarvestUpDef then
        for k, v in pairs(HomeHarvestUpDef) do
          DefCache.HomeHarvestUpDef = v
          break
        end
      end
    end
    return DefCache.HomeHarvestUpDef
  end,
  chest_lot = function(self, chesttype)
    local online_def = self.online_def
    local ChestGiftDef = online_def.ChestGiftDef
    local RandClusterDef = online_def.RandClusterDef
    local RandGroupDef = online_def.RandGroupDef
    local chest_gift_cfg = ChestGiftDef[chesttype]
    local list = {}
    for i, v in ipairs(chest_gift_cfg.RandCluster) do
      local RandTimes = v.RandTimes
      if v.ClusterID ~= 0 and RandTimes ~= 0 then
        for j = 1, RandTimes do
          local rand_cluster_cfg = RandClusterDef[v.ClusterID]
          if not rand_cluster_cfg.TotalProb then
            local total = 0
            for ii, GroupID in ipairs(rand_cluster_cfg.Group) do
              if GroupID ~= 0 then
                local rand_group_def = RandGroupDef[GroupID]
                for iii, vvv in ipairs(rand_group_def.ProbItem) do
                  total = total + vvv.Prob
                end
              end
            end
            rand_cluster_cfg.TotalProb = total
          end
          local TotalProb = rand_cluster_cfg.TotalProb
          local random = self:random(1, TotalProb)
          local item_def
          local num = 0
          for ii, GroupID in ipairs(rand_cluster_cfg.Group) do
            if GroupID ~= 0 then
              local rand_group_def = RandGroupDef[GroupID]
              for iii, vvv in ipairs(rand_group_def.ProbItem) do
                num = num + vvv.Prob
                if random <= num then
                  item_def = vvv
                  break
                end
              end
              if item_def then
                break
              end
            end
          end
          if item_def then
            if 0 < item_def.RandAddNum then
              table.insert(list, {
                ItemID = item_def.ItemID,
                ItemNum = item_def.MinNum + self:random(0, item_def.RandAddNum)
              })
            else
              table.insert(list, {
                ItemID = item_def.ItemID,
                ItemNum = item_def.MinNum
              })
            end
          else
          end
        end
      end
    end
    local HomeLevelLoveDef = self:get_homelevellovedef()
    if HomeLevelLoveDef then
      local leveldb = self.leveldb
      local baoxiang = leveldb and leveldb.chest and leveldb.chest.baoxiang
      if baoxiang and baoxiang.id and baoxiang.status == "weilingqu" then
        local tick = HomeLevelLoveDef.chesttype2tick[chesttype] or 0
        local origin = baoxiang.tick or 0
        self:merge({
          leveldb = {
            chest = {
              baoxiang = {
                tick = tick + origin
              }
            }
          }
        })
      end
    end
    local HomeHarvestUpDef = self:get_homeharvestupdef()
    local env = self.utils and self.utils.env
    local now = self.now
    if HomeHarvestUpDef and HomeHarvestUpDef.Open == 1 and type(HomeHarvestUpDef.UpMultiple) == "number" and now >= HomeHarvestUpDef.StartTime and now <= HomeHarvestUpDef.EndTime then
      for i, v in ipairs(list) do
        v.ItemNum = v.ItemNum * HomeHarvestUpDef.UpMultiple
      end
    end
    return list
  end,
  set_vip_chest_info = function(self, is_vip)
    local now = self.now
    local leveldb = self.leveldb
    local Viping = leveldb.Viping or false
    local FreeGoldenTime = leveldb.FreeGoldenTime or 0
    if is_vip then
      Viping = true
      if FreeGoldenTime == 0 then
        FreeGoldenTime = now + 172800
      end
    else
      Viping = false
      if 0 < FreeGoldenTime then
        FreeGoldenTime = 0
      end
    end
    self:merge({
      leveldb = {FreeGoldenTime = FreeGoldenTime, Viping = Viping}
    })
  end,
  chest_update_water = function(self)
    local now = self.now
    local Chest = self.Chest
    local ChestTreeInfo = Chest.ChestTreeInfo
    local LastWaterTime = ChestTreeInfo.LastWaterTime
    local WaterLevel = ChestTreeInfo.WaterLevel
    local Water = ChestTreeInfo.Water
    local iTime = now - LastWaterTime
    local dirty = false
    if 600 <= iTime then
      dirty = true
      LastWaterTime = now
    end
    local reduce_num = math.floor(iTime / 600)
    if 0 < reduce_num then
      Water = Water - reduce_num
      if Water < 1 then
        Water = 1
      end
      dirty = true
    end
    WaterLevel = self:water2level(Water)
    if WaterLevel ~= ChestTreeInfo.WaterLevel then
      dirty = true
    end
    if dirty then
      self:merge({
        Chest = {
          ChestTreeInfo = {
            Water = Water,
            WaterLevel = WaterLevel,
            LastWaterTime = LastWaterTime
          }
        }
      })
    end
  end,
  chest_update_tree = function(self)
    local const = self.const
    local now = self.now
    local Chest = self.Chest
    local ChestTreeInfo = Chest.ChestTreeInfo
    local Level = ChestTreeInfo.Level
    local Exp = ChestTreeInfo.Exp
    if Exp > self:getexpmax() then
      Exp = self:getexpmax()
      self:merge({
        Chest = {
          ChestTreeInfo = {Exp = Exp}
        }
      })
    end
    local NewLevel = self:exp2treelevel(Exp)
    if Level < NewLevel then
      self:merge({
        Chest = {
          ChestTreeInfo = {
            Level = NewLevel,
            IsLevelUp = 1,
            AddLevel = NewLevel - Level
          }
        }
      })
      local online_def = self.online_def
      local ChestTreeDef = online_def.ChestTreeDef
      for i = Level + 1, NewLevel do
        local cfg = ChestTreeDef[i]
        local RewardMiniBean = cfg.RewardMiniBean
        self:minibean_add(RewardMiniBean)
      end
      local ChestNum = ChestTreeInfo.ChestNum
      if ChestNum == 0 then
        self:chest_init()
        ChestNum = ChestTreeInfo.ChestNum
      end
      local newcfg = ChestTreeDef[NewLevel]
      local NewChestNum = newcfg.GoldChestNum + newcfg.NormalChestNum
      if ChestNum < NewChestNum then
        local ChestInfo = {}
        for i = ChestNum + 1, NewChestNum do
          ChestInfo[i] = {
            Time = 0,
            Type = self:random_chest_type(),
            Status = const.CHEST_STATUS_INIT
          }
        end
        self:merge({
          Chest = {
            ChestTreeInfo = {ChestNum = NewChestNum, ChestInfo = ChestInfo}
          }
        })
      end
    elseif ChestTreeInfo.IsLevelUp == 1 then
      self:merge({
        Chest = {
          ChestTreeInfo = {IsLevelUp = 0, AddLevel = 0}
        }
      })
    end
  end,
  get_chest_traderdef = function(self)
    local HomeTraderDef = self.HomeTraderDef
    local HomeTraderOptions = self.HomeTraderOptions
    if not HomeTraderDef then
      return
    end
    local DefCache = self.DefCache
    if not DefCache then
      return
    end
    if not DefCache.HomeTraderDef then
      local l = {}
      for k, v in pairs(HomeTraderDef) do
        if type(v) == "table" then
          table.insert(l, v)
        end
      end
      table.sort(l, function(a, b)
        return a.ItemID < b.ItemID
      end)
      local env = self.utils and self.utils.env
      local already_set = false
      if HomeTraderOptions then
        for k, opt_def in pairs(HomeTraderOptions) do
          if opt_def.Env == env then
            DefCache.HomeTraderDef = {
              List = l,
              RefreshTimeOut = opt_def.RefreshTimeOut,
              TryTimeOut = opt_def.TryTimeOut,
              ShowTimeOut = opt_def.ShowTimeOut,
              StuffNum = opt_def.StuffNum,
              OpenLevel = opt_def.OpenLevel,
              RandomRate = opt_def.RandomRate,
              ByItemID = HomeTraderDef
            }
            already_set = true
            break
          end
        end
      end
      if not already_set then
        if env == 1 then
          DefCache.HomeTraderDef = {
            List = l,
            RefreshTimeOut = 180,
            TryTimeOut = 1,
            ShowTimeOut = 170,
            StuffNum = 4,
            OpenLevel = 5,
            RandomRate = 20,
            ByItemID = HomeTraderDef
          }
        else
          DefCache.HomeTraderDef = {
            List = l,
            RefreshTimeOut = 172800,
            TryTimeOut = 3600,
            ShowTimeOut = 3600,
            StuffNum = 4,
            OpenLevel = 5,
            RandomRate = 20,
            ByItemID = HomeTraderDef
          }
        end
      end
    end
    return DefCache.HomeTraderDef
  end,
  random_chest_trader_stuff = function(self)
    local HomeTraderDef = self:get_chest_traderdef()
    if not HomeTraderDef then
      return
    end
    local StuffNum = HomeTraderDef.StuffNum
    local List = HomeTraderDef.List
    local odds_map = {}
    local account_def = self.account_def
    for i, v in ipairs(List) do
      local tp = v and v.Type
      if tp then
        if tp == 1 then
          local ItemUnlockDef = account_def.ItemUnlockDef
          local unlock_cfg = ItemUnlockDef and v.ItemID and ItemUnlockDef[v.ItemID]
          if unlock_cfg and unlock_cfg.FlagPos then
            if self:flagpos_check(unlock_cfg.FlagPos) then
              odds_map[v.ItemID] = 1
            else
              local already_has_num = self:item_num(v.ItemID)
              local unlock_num = unlock_cfg.Num
              self:debug("\229\155\190\233\137\180", v.ItemID, " \229\183\178\230\156\137", already_has_num, " \232\167\163\233\148\129\230\137\128\233\156\128", unlock_num)
              if already_has_num and unlock_num and already_has_num < unlock_num then
                odds_map[v.ItemID] = 1 / (1 - already_has_num / unlock_num)
              else
                odds_map[v.ItemID] = 1
              end
            end
          end
        elseif tp == 2 then
          local role_id = v.InvolvedID
          local UnlockRoleCostDef = account_def.UnlockRoleCostDef
          local unlock_role_cfg = delegate(function()
            local already_has, lv = self:role_has(role_id)
            return role_id and lv and UnlockRoleCostDef[role_id] and UnlockRoleCostDef[role_id][lv + 1] or nil
          end)
          if unlock_role_cfg then
            local already_has_num = self:item_num(v.ItemID)
            local unlock_num = unlock_role_cfg.Num
            self:debug("\232\167\146\232\137\178 ", v.ItemID, " \229\183\178\230\156\137", already_has_num, " \232\167\163\233\148\129\230\137\128\233\156\128", unlock_num)
            if already_has_num and unlock_num and already_has_num < unlock_num then
              odds_map[v.ItemID] = 1 / (1 - already_has_num / unlock_num)
            else
              odds_map[v.ItemID] = 1
            end
          else
            odds_map[v.ItemID] = 1
          end
        elseif tp == 3 then
          local skin_id = v.InvolvedID
          local SkinCostDef = account_def.SkinCostDef
          local skin_cfg = skin_id and SkinCostDef and SkinCostDef[skin_id] and SkinCostDef[skin_id][3]
          if skin_id then
            local already_has_this_skin, expiretime = self:skin_has(skin_id)
            if already_has_this_skin and expiretime == -1 then
              odds_map[v.ItemID] = 1
            else
              local already_has_num = self:item_num(v.ItemID)
              local unlock_num = skin_cfg.Num
              self:debug("\231\154\174\232\130\164 ", v.ItemID, " \229\183\178\230\156\137", already_has_num, " \232\167\163\233\148\129\230\137\128\233\156\128", unlock_num)
              if already_has_num and unlock_num and already_has_num < unlock_num then
                odds_map[v.ItemID] = 1 / (1 - already_has_num / unlock_num)
              else
                odds_map[v.ItemID] = 1
              end
            end
          else
            odds_map[v.ItemID] = 1
          end
        else
          if tp == 4 then
            local rider_id = v.InvolvedID
            local UnlockRiderCostDef = account_def.UnlockRiderCostDef
            local unlock_rider_cfg = delegate(function()
              local already_has, lv = self:rider_has(rider_id)
              return rider_id and lv and UnlockRiderCostDef[rider_id] and UnlockRiderCostDef[rider_id][lv + 1] or nil
            end)
            if unlock_rider_cfg then
              local already_has_num = self:item_num(v.ItemID)
              local unlock_num = unlock_rider_cfg.Num
              self:debug("\229\157\144\233\170\145 ", v.ItemID, " \229\183\178\230\156\137", already_has_num, " \232\167\163\233\148\129\230\137\128\233\156\128", unlock_num)
              if already_has_num and unlock_num and already_has_num < unlock_num then
                odds_map[v.ItemID] = 1 / (1 - already_has_num / unlock_num)
              else
                odds_map[v.ItemID] = 1
              end
            else
              odds_map[v.ItemID] = 1
            end
          else
          end
        end
      end
    end
    self:debug(" ===== \230\157\131\233\135\141 : ", odds_map, " TradeDefList ", List)
    local l = {}
    if StuffNum >= #List then
      for i, v in ipairs(List) do
        table.insert(l, v.ItemID)
      end
    else
      local toroll = {}
      for i, v in ipairs(List) do
        table.insert(toroll, v)
      end
      for i = 1, StuffNum do
        local total_odds = 0
        for j, v in ipairs(toroll) do
          total_odds = total_odds + (v.Odds or 0) * (odds_map[v.ItemID] or 1)
        end
        local random = self:random(1, total_odds)
        self:debug(" ===== random ", random, " total_odds ", total_odds)
        local num = 0
        for ii, vv in ipairs(toroll) do
          num = num + (vv.Odds or 0) * (odds_map[vv.ItemID] or 1)
          if random <= num then
            table.insert(l, vv.ItemID)
            table.remove(toroll, ii)
            self:debug(" ===== lot ", vv.ItemID)
            break
          end
        end
      end
    end
    return l
  end,
  get_chest_trader_info = function(self)
    local Chest = self.Chest
    local ChestTreeInfo = Chest.ChestTreeInfo
    local Level = ChestTreeInfo.Level
    local now = self.now
    local default = {
      ShowTime = 0,
      list = {}
    }
    local HomeTraderDef = self:get_chest_traderdef()
    if not HomeTraderDef then
      return default
    end
    local OpenLevel = HomeTraderDef.OpenLevel or 5
    if Level < OpenLevel then
      return default
    end
    local leveldb = self.leveldb
    local trader = leveldb and leveldb.chest and leveldb.chest.trader or {}
    local ShowTime = trader.ShowTime or 0
    return {
      ShowTime = ShowTime or 0,
      istimeout = now - ShowTime >= HomeTraderDef.ShowTimeOut,
      list = trader.list or {},
      history = delegate(function()
        local h = trader.history or {}
        local hh = {}
        for k, v in pairs(h) do
          hh[tonumber(k)] = v
        end
        return hh
      end)
    }
  end,
  chest_update_trader = function(self)
    local Chest = self.Chest
    local ChestTreeInfo = Chest.ChestTreeInfo
    local Level = ChestTreeInfo.Level
    local HomeTraderDef = self:get_chest_traderdef()
    if not HomeTraderDef then
      return
    end
    local OpenLevel = HomeTraderDef.OpenLevel or 5
    if Level < OpenLevel then
      return
    end
    local leveldb = self.leveldb
    local trader = leveldb and leveldb.chest and leveldb.chest.trader or {}
    local now = self.now
    local ShowTime = trader.ShowTime or 0
    if now - ShowTime <= HomeTraderDef.ShowTimeOut then
      self:debug("trader is showing")
    else
      trader.list = nil
      trader.history = nil
      if now - ShowTime >= HomeTraderDef.RefreshTimeOut then
        self:debug("\229\136\183\230\150\176\230\151\182\233\151\180\229\136\176\228\186\134, ", now - ShowTime, " timeout ", HomeTraderDef.RefreshTimeOut)
        local TryTime = trader.TryTime or 0
        if now - TryTime >= HomeTraderDef.TryTimeOut then
          do
            local tryrandom = self:random(0, 100)
            self:debug("tryrandom = ", tryrandom, " RandomRate = ", HomeTraderDef.RandomRate)
            if tryrandom <= HomeTraderDef.RandomRate then
              self:debug("\229\145\189\228\184\173\228\186\134 rate", HomeTraderDef.RandomRate)
              local stuff_id_list = self:random_chest_trader_stuff()
              if stuff_id_list then
                self:ctxput("chest.trader", stuff_id_list)
                self:merge({
                  leveldb = {
                    chest = {
                      trader = {
                        list = stuff_id_list,
                        ShowTime = now,
                        TryTime = now - now % HomeTraderDef.TryTimeOut,
                        history = delegate(function()
                          local h = {}
                          for i, v in ipairs(stuff_id_list) do
                            local c = HomeTraderDef.ByItemID[v]
                            h[tostring(v)] = {
                              BuyNum = 1,
                              Price = self:random(c.PriceMin, c.PriceMax)
                            }
                          end
                          return h
                        end)
                      }
                    }
                  }
                })
              end
            else
              self:debug("\230\178\161\230\156\137\229\145\189\228\184\173")
              local TryThisTime = now - now % HomeTraderDef.TryTimeOut
              if TryTime ~= TryThisTime then
                self:merge({
                  leveldb = {
                    chest = {
                      trader = {TryTime = TryThisTime}
                    }
                  }
                })
              else
              end
            end
          end
        end
      else
        self:debug("\232\191\152\230\178\161\230\156\137\229\136\176\229\136\183\230\150\176\230\151\182\233\151\180 , ", now - ShowTime, " timeout ", HomeTraderDef.RefreshTimeOut)
      end
    end
  end,
  chest_trader_buy = function(self, itemid, itemnum)
    itemnum = itemnum or 1
    local HomeTraderDef = self:get_chest_traderdef()
    local cfg = HomeTraderDef.ByItemID[itemid]
    local leveldb = self.leveldb
    local trader = leveldb and leveldb.chest and leveldb.chest.trader
    local h = trader and (not trader.history or trader.history[itemid] or trader.history[tostring(itemid)])
    local BuyNum = h and h.BuyNum or 1
    local Price = h and h.Price or 0
    if cfg.MoneyType == 1 then
    elseif cfg.MoneyType == 2 then
    elseif cfg.MoneyType == 3 then
    else
      if cfg.MoneyType == 4 then
        local Num = math.floor(Price * math.pow(cfg.PriceAdd, BuyNum - 1))
        self:minibean_rm(Num)
      else
      end
    end
    self:item_add(itemid, itemnum)
    self:merge({
      leveldb = {
        chest = {
          trader = {
            history = {
              [tostring(itemid)] = {
                BuyNum = BuyNum + itemnum
              }
            }
          }
        }
      }
    })
    return ErrorCode.OK
  end,
  get_homelevellovedef = function(self)
    local HomeLevelLoveDef = self.HomeLevelLoveDef
    if not HomeLevelLoveDef then
      return
    end
    local HomeLevelLoveAddDef = self.HomeLevelLoveAddDef
    if not HomeLevelLoveAddDef then
      return
    end
    local DefCache = self.DefCache
    if not DefCache then
      return
    end
    if not DefCache.HomeLevelLoveDef then
      local l = {}
      local id2def = {}
      for k, v in pairs(HomeLevelLoveDef) do
        if type(v) == "table" and v.OpenLevel then
          table.insert(l, v)
          id2def[tostring(v.ID)] = v
        end
      end
      table.sort(l, function(a, b)
        return a.OpenLevel < b.OpenLevel
      end)
      local ChestTreeDef = self.online_def.ChestTreeDef
      local MaxLv = 0
      for k, v in pairs(ChestTreeDef) do
        if type(v) == "table" and MaxLv < v.Level then
          MaxLv = v.Level
        end
      end
      local c = {}
      local n = #l
      for i = 1, n do
        local v = l[i]
        local from = v.OpenLevel
        local to = i == n and MaxLv + 1 or l[i + 1].OpenLevel
        for j = from, to - 1 do
          c[j] = v
        end
      end
      local chesttype2tick = {}
      for k, v in pairs(HomeLevelLoveAddDef) do
        if type(v) == "table" then
          chesttype2tick[k] = v.LoveAdd
        end
      end
      DefCache.HomeLevelLoveDef = {
        Level2Def = c,
        List = l,
        ID2Def = id2def,
        chesttype2tick = chesttype2tick
      }
    end
    return DefCache.HomeLevelLoveDef
  end,
  get_itemunlockdef = function(self)
    local account_def = self.account_def
    local ItemUnlockDef = account_def.ItemUnlockDef
    local DefCache = self.DefCache
    if not DefCache then
      return
    end
    if not DefCache.ItemUnlockDef then
      local itemid2flagpos = {}
      for k, v in pairs(ItemUnlockDef) do
        itemid2flagpos[v.ItemID] = v.FlagPos
      end
      DefCache.ItemUnlockDef = {itemid2flagpos = itemid2flagpos}
    end
    return DefCache.ItemUnlockDef
  end,
  get_chest_baoxianginfo = function(self)
    local leveldb = self.leveldb
    local baoxiang = leveldb.chest and leveldb.chest.baoxiang or {}
    local HomeLevelLoveDef = self:get_homelevellovedef()
    if not HomeLevelLoveDef then
      return
    end
    if not baoxiang.id then
      return
    end
    local def = HomeLevelLoveDef.ID2Def[baoxiang.id]
    if not def then
      return
    end
    local kelingqu = false
    if (baoxiang.tick or 0) >= def.Time then
      kelingqu = true
    end
    return {
      status = kelingqu and baoxiang.status and baoxiang.status == "weilingqu" and "kelingqu" or baoxiang.status,
      tick = baoxiang.tick,
      def = def
    }
  end,
  chest_update_baoxiang = function(self)
    local Chest = self.Chest
    local ChestTreeInfo = Chest.ChestTreeInfo
    local Level = ChestTreeInfo.Level
    local HomeLevelLoveDef = self:get_homelevellovedef()
    if not HomeLevelLoveDef then
      return
    end
    local List = HomeLevelLoveDef.List
    local leveldb = self.leveldb
    local baoxiang = leveldb.chest and leveldb.chest.baoxiang or {}
    for i, def in ipairs(List) do
      if Level >= def.OpenLevel then
        local ID = tostring(def.ID)
        if not baoxiang.id or baoxiang.status == "yilingqu" and (not baoxiang.history or not baoxiang.history[ID]) then
          self:ctxput("chest.baoxiang", ID)
          self:merge({
            leveldb = {
              chest = {
                baoxiang = {
                  id = ID,
                  status = "weilingqu",
                  tick = 0
                }
              }
            }
          })
          break
        end
      end
    end
  end,
  visit_log_add = function(self, visitor, action)
    local Chest = self.Chest
    local ChestTreeInfo = Chest.ChestTreeInfo
    local VisitLog = ChestTreeInfo.VisitLog
    local const = self.const
    local VisitNum = VisitLog.VisitNum
    local max = const.MAX_VISIT_INFO
    if 10 <= max then
      max = 10
    end
    if max <= VisitLog.VisitNum then
      local istable = self.istable
      if istable then
        for i = 1, VisitNum do
          table.remove(VisitLog.VisitInfo)
        end
        self:merge({
          Chest = {
            ChestTreeInfo = {
              VisitLog = {VisitNum = 0}
            }
          }
        })
      else
        self:merge({
          Chest = {
            ChestTreeInfo = {
              VisitLog = {VisitNum = 0}
            }
          }
        })
        self:resetdata(VisitLog)
      end
      VisitNum = 0
    end
    local istable = self.istable
    if not istable then
      self:resetdata(VisitLog.VisitInfo[VisitNum])
    end
    self:merge({
      Chest = {
        ChestTreeInfo = {
          VisitLog = {
            VisitNum = VisitNum + 1,
            VisitInfo = {
              [VisitNum + 1] = {
                Buddy = {
                  Uin = visitor.Uin,
                  RoleInfo = {
                    Model = visitor.Model,
                    NickName = visitor.NickName,
                    SkinID = visitor.SkinID
                  },
                  Credit = visitor.Credit
                },
                Action = action
              }
            }
          }
        }
      }
    })
  end,
  get_info_for_buddy = function(self)
    local Account = self.Account
    local leveldb = self.leveldb
    local RoleInfo = Account.RoleInfo
    local UinQQInfo = self.UinQQInfo
    local BuddyInfoExt = self.BuddyInfoExt
    local const = self.const
    local RoleSkinID = leveldb.RoleSkinID or RoleInfo.SkinID or 0
    local RoleSkinIDTime = leveldb.RoleSkinIDTime or -1
    return {
      Uin = Account.Uin,
      RoleInfo = {
        Model = RoleInfo.Model,
        NickName = self:tostring(RoleInfo.NickName, const.NAME_LEN or 32),
        SkinID = RoleSkinID,
        SkinIDTime = RoleSkinIDTime
      },
      Credit = Account.Credit,
      UinQQInfo = UinQQInfo,
      yayaid = BuddyInfoExt.yayaid or 0,
      AchievementScore = Account.AchievementScore,
      Diamond = Account.Diamond,
      Flower = Account.Flower
    }
  end,
  get_info_as_a_fans = function(self)
    return self:get_info_for_buddy()
  end,
  get_info_as_speeker = function(self)
    return self:get_info_for_buddy()
  end,
  buddy_has = function(self, Uin)
    self:buddy_cache()
    return self.cache.Buddy.hash[Uin] and true or false
  end,
  buddy_get = function(self, Uin)
    self:buddy_cache()
    return self.cache.Buddy.hash[Uin]
  end,
  buddy_cache = function(self)
    local cache = self.cache
    cache.Buddy = cache.Buddy or {}
    if not cache.Buddy.hash then
      local hash = {}
      local Buddy = self.Buddy
      local BuddyList = Buddy and Buddy.BuddyList
      local BuddyNum = BuddyList and BuddyList.BuddyNum or 0
      if 0 < BuddyNum then
        local BuddyInfos = BuddyList.BuddyInfos
        local istable = self.istable
        for i = istable and 1 or 0, istable and BuddyNum or BuddyNum - 1 do
          hash[BuddyInfos[i].Uin] = BuddyInfos[i]
        end
      end
      cache.Buddy.hash = hash
    end
  end,
  skin_buy = function(self, skinid, buytype)
    local now = self.now
    local Account = self.Account
    local BillDataSvr = Account.BillDataSvr
    local account_def = self.account_def
    local SkinCostDef = account_def.SkinCostDef
    local cfg = SkinCostDef[skinid] and SkinCostDef[skinid][buytype]
    local const = self.const
    local CostType = cfg.CostType
    if CostType == const.ITEM_UNLOCK_COST_BEAN then
      self:minibean_rm(cfg.Cost)
    end
    if CostType == self.ITEM_UNLOCK_COST_COIN then
      self:minicoin_rm(cfg.Cost)
    end
    if CostType == const.ITEM_UNLOCK_COST_ITEM then
      self:item_rm(cfg.ItemID, cfg.Num)
    end
    self:skin_add(skinid, cfg.ExpireTimeType)
    local skin_add_log = self:ctxpop("skin_add.log")
    self:ctxput("skin_buy.log", {
      Uin = Account.Uin,
      CostMiniCoin = cfg.Cost,
      SkinID = skinid,
      ExpireTime = skin_add_log and skin_add_log.ExpireTime or 0,
      ExpireTimeType = cfg.ExpireTimeType,
      ItemID = cfg.ItemID,
      Num = cfg.Num
    })
    return ErrorCode.OK
  end,
  skin_use = function(self, skinid)
    local Account = self.Account
    local leveldb = self.leveldb
    local BillDataSvr = Account.BillDataSvr
    local RoleSkinNum = BillDataSvr.RoleSkinNum
    local RoleSkinInfo = BillDataSvr.RoleSkinInfo
    local expireTime
    for i = self.istable and 1 or 0, self.istable and RoleSkinNum or RoleSkinNum - 1 do
      if RoleSkinInfo[i].SkinID == skinid then
        expireTime = RoleSkinInfo[i].ExpireTime
        break
      end
    end
    if expireTime == nil then
      local exRoleSkinInfo = leveldb.RoleSkinInfo
      if exRoleSkinInfo then
        for key, value in pairs(exRoleSkinInfo) do
          if value.SkinID == skinid then
            expireTime = value.ExpireTime
            break
          end
        end
      end
    end
    self:merge({
      leveldb = {RoleSkinID = skinid, RoleSkinIDTime = expireTime}
    })
    self:merge({
      Account = {
        RoleInfo = {SkinID = skinid}
      }
    })
    local seatid = self:avatar_seat_current()
    self:avatar_seat_takeoff(seatid)
    self:skin_unlock_rider(skinid)
    return ErrorCode.OK
  end,
  skin_takeoff = function(self)
    self:merge({
      leveldb = {RoleSkinID = 0, RoleSkinIDTime = 0}
    })
    self:merge({
      Account = {
        RoleInfo = {SkinID = 0}
      }
    })
    return ErrorCode.OK
  end,
  role_use = function(self, roleid)
    self:merge({
      Account = {
        RoleInfo = {Model = roleid}
      }
    })
    return ErrorCode.OK
  end,
  rename = function(self, new_name, forfree)
    local Account = self.Account
    local account_def = self.account_def
    local MiniCoinCost = account_def.RenameCostDef[1].Cost
    local RenameTimes = Account.BillDataSvr.RenameTimes
    if not forfree then
      self:minicoin_rm(0 < RenameTimes and MiniCoinCost or 0)
    end
    self:merge({
      leveldb = {rename_review = 3}
    })
    return ErrorCode.OK
  end,
  rename_success = function(self, new_name)
    local Account = self.Account
    local RenameTimes = Account.BillDataSvr.RenameTimes
    self:merge({
      Account = {
        RoleInfo = {NickName = new_name},
        BillDataSvr = {
          RenameTimes = RenameTimes + 1
        }
      },
      leveldb = {rename_review = 0}
    })
    return ErrorCode.OK
  end,
  rename_failed = function(self)
    local Account = self.Account
    local RenameTimes = Account.BillDataSvr.RenameTimes
    self:merge({
      Account = {
        BillDataSvr = {
          RenameTimes = RenameTimes + 1
        }
      },
      leveldb = {rename_review = 0}
    })
    return ErrorCode.OK
  end,
  role_create = function(self, name, model, skinid, production_id, production_channelid)
    MiniLog("accountcs-\229\136\155\229\187\186\232\167\146\232\137\178")
    self:merge({
      Account = {
        RoleInfo = {
          NickName = name,
          Model = model,
          SkinID = skinid or 0
        }
      },
      leveldb = {
        chest = {bonus_status = "weilingqu"},
        production = {
          production_id = production_id or 0,
          production_channelid = production_channelid or 0
        }
      }
    })
    return ErrorCode.OK
  end,
  production_set = function(self, production_id, production_channelid)
    self:merge({
      leveldb = {
        production = {production_id = production_id, production_channelid = production_channelid}
      }
    })
    return ErrorCode.OK
  end,
  role_lock = function(self, roleinfo)
    if type(roleinfo) ~= "table" then
      return ErrorCode.PRECHECK_TYPE_ERROR
    end
    self:role_unlock()
    self:merge({
      leveldb = {
        role = {lockinfo = roleinfo}
      }
    })
    return ErrorCode.OK, roleinfo
  end,
  role_unlock = function(self)
    local leveldb = self.leveldb
    local role = leveldb and leveldb.role
    local info = role and role.lockinfo
    if info then
      role.lockinfo = nil
      self:markdirty("leveldb")
    end
    return ErrorCode.OK
  end,
  role_lock_info = function(self)
    local leveldb = self.leveldb
    local role = leveldb and leveldb.role
    local info = role and role.lockinfo
    return info
  end,
  write_off = function(self)
    local env = self.utils and self.utils.env or 0
    if 10 <= env then
      self:merge({
        Account = {
          FreezeStartTime = 0,
          FreezeEndTime = 2100000000,
          AccountName = string.format("off_%d", self.Uin)
        },
        leveldb = {
          role = {
            status = "write_off",
            ts = self.now
          }
        }
      })
      self:unbind_facebook()
      if not self.isclient then
        self.cluster.loginsdk.unbind_deviceid({
          uin = self.Uin
        })
      end
    else
      local old_nickname = self:tostring(self.Account.RoleInfo.NickName) or ""
      self:merge({
        Account = {
          FreezeStartTime = 0,
          FreezeEndTime = 2100000000,
          RoleInfo = {NickName = "-"}
        },
        leveldb = {
          role = {
            status = "write_off",
            ts = self.now,
            NickName = old_nickname
          }
        }
      })
    end
    return ErrorCode.OK
  end,
  check_written_off = function(self)
    local env = self.utils and self.utils.env or 0
    local leveldb = self.leveldb
    return leveldb and leveldb.role and leveldb.role.status and leveldb.role.status == "write_off" or false
  end,
  write_resume = function(self)
    local old_nickname = self.leveldb and self.leveldb.role and self.leveldb.role.NickName or self:tostring(self.Account.RoleInfo.NickName)
    self:merge({
      Account = {
        FreezeStartTime = 0,
        FreezeEndTime = 0,
        RoleInfo = {NickName = old_nickname}
      },
      leveldb = {
        role = {
          status = "normal",
          ts = self.now,
          NickName = ""
        }
      }
    })
    return ErrorCode.OK
  end,
  gm_role_upgrade = function(self, model, lv)
    lv = lv or 0
    local account_def = self.account_def
    local UnlockRoleCostDef = account_def.UnlockRoleCostDef
    local cfg = UnlockRoleCostDef[model] and UnlockRoleCostDef[model][lv]
    local Account = self.Account
    local BillDataSvr = Account.BillDataSvr
    local UnlockRoleInfo = BillDataSvr.UnlockRoleInfo
    local UnlockRoleInfoNum = BillDataSvr.UnlockRoleInfoNum
    if 0 < lv then
      local istable = type(UnlockRoleInfo) == "table"
      for i = istable and 1 or 0, istable and UnlockRoleInfoNum or UnlockRoleInfoNum - 1 do
        if UnlockRoleInfo[i].Model == model then
          self:merge({
            Account = {
              BillDataSvr = {
                UnlockRoleInfo = {
                  [istable and i or i + 1] = {GenuisLV = lv, Model = model}
                }
              }
            }
          })
        end
      end
    else
      self:merge({
        Account = {
          BillDataSvr = {
            UnlockRoleInfoNum = UnlockRoleInfoNum + 1,
            UnlockRoleInfo = {
              [UnlockRoleInfoNum + 1] = {GenuisLV = 0, Model = model}
            }
          }
        }
      })
    end
    return ErrorCode.OK
  end,
  role_upgrade = function(self, model, lv)
    lv = lv or 0
    local account_def = self.account_def
    local UnlockRoleCostDef = account_def.UnlockRoleCostDef
    local cfg = UnlockRoleCostDef[model] and UnlockRoleCostDef[model][lv]
    local Account = self.Account
    local BillDataSvr = Account.BillDataSvr
    local UnlockRoleInfo = BillDataSvr.UnlockRoleInfo
    local UnlockRoleInfoNum = BillDataSvr.UnlockRoleInfoNum
    local log = {
      Uin = Account.Uin,
      CostMiniCoin = 0,
      ItemID = cfg.ItemID,
      Num = cfg.Num,
      Model = model,
      GenuisLV = lv
    }
    local itemnum_of_already = self:item_num(cfg.ItemID)
    if itemnum_of_already >= cfg.Num then
      self:item_rm(cfg.ItemID, cfg.Num)
    elseif itemnum_of_already <= 0 then
      self:minicoin_rm(cfg.Cost)
      log.CostMiniCoin = cfg.Cost
      log.Num = 0
    else
      self:item_rm(cfg.ItemID, itemnum_of_already)
      self:minicoin_rm(cfg.Cost - itemnum_of_already)
      log.CostMiniCoin = cfg.Cost - itemnum_of_already
      log.Num = itemnum_of_already
    end
    if 0 < lv then
      local istable = type(UnlockRoleInfo) == "table"
      for i = istable and 1 or 0, istable and UnlockRoleInfoNum or UnlockRoleInfoNum - 1 do
        if UnlockRoleInfo[i].Model == model then
          self:merge({
            Account = {
              BillDataSvr = {
                UnlockRoleInfo = {
                  [istable and i or i + 1] = {GenuisLV = lv, Model = model}
                }
              }
            }
          })
        end
      end
    else
      self:merge({
        Account = {
          BillDataSvr = {
            UnlockRoleInfoNum = UnlockRoleInfoNum + 1,
            UnlockRoleInfo = {
              [UnlockRoleInfoNum + 1] = {GenuisLV = 0, Model = model}
            }
          }
        }
      })
    end
    self:ctxput("role_upgrade.log", log)
    return ErrorCode.OK
  end,
  role_has = function(self, model)
    local Account = self.Account
    local BillDataSvr = Account.BillDataSvr
    local UnlockRoleInfo = BillDataSvr.UnlockRoleInfo
    local UnlockRoleInfoNum = BillDataSvr.UnlockRoleInfoNum
    local istable = type(UnlockRoleInfo) == "table"
    for i = istable and 1 or 0, istable and UnlockRoleInfoNum or UnlockRoleInfoNum - 1 do
      if UnlockRoleInfo[i].Model == model then
        return true, UnlockRoleInfo[i].GenuisLV
      end
    end
    return false, 0
  end,
  get_item_reclaim_onestep_list = function(self)
    local ret = {}
    local items = {}
    local leveldb = self.leveldb
    local m = leveldb and leveldb.ItemInfo or {}
    for i, v in ipairs(m) do
      items[v.ItemID] = (items[v.ItemID] or 0) + v.Num
    end
    if self.universe then
      local ItemInfoEx = leveldb and leveldb.ItemInfoEx or {}
      for i, v in ipairs(ItemInfoEx) do
        items[v.ItemID] = (items[v.ItemID] or 0) + v.Num
      end
    else
      for i, v in ipairs(leveldb and leveldb.ItemInfoNew or {}) do
        items[v.ItemID] = (items[v.ItemID] or 0) + v.Num
      end
    end
    local BillDataSvr = self.Account.BillDataSvr
    local ItemInfoNum = BillDataSvr.ItemInfoNum
    local ItemInfo = BillDataSvr.ItemInfo
    local istable = self.istable
    for i = istable and 1 or 0, istable and ItemInfoNum or ItemInfoNum - 1 do
      local o = ItemInfo[i]
      items[o.ItemID] = (items[o.ItemID] or 0) + o.Num
    end
    local account_def = self.account_def
    local ItemReclaimDef = account_def.ItemReclaimDef
    for itemid, itemnum in pairs(items) do
      local cfg = ItemReclaimDef[itemid]
      if cfg and type(cfg.OneStep) == "number" and cfg.OneStep == 1 then
        local UnlockType = cfg.UnlockType
        if UnlockType == 3 then
          local SkinID = cfg.UnlockID
          local HasIt, ExpireTime = self:skin_has(SkinID)
          if HasIt and ExpireTime == -1 then
            table.insert(ret, {itemid, itemnum})
          end
        elseif UnlockType == 4 then
          local RiderID = cfg.UnlockID
          local HasIt, RiderLevel = self:rider_has(RiderID)
          if HasIt then
            local UnlockRiderCostDef = account_def.UnlockRiderCostDef
            local cfg = UnlockRiderCostDef[RiderID] and UnlockRiderCostDef[RiderID][RiderLevel]
            local next_cfg = UnlockRiderCostDef[RiderID] and UnlockRiderCostDef[RiderID][RiderLevel + 1]
            if cfg and not next_cfg then
              table.insert(ret, {itemid, itemnum})
            end
          end
        elseif UnlockType == 5 then
          local Model = cfg.UnlockID
          local HasIt, GenuisLV = self:role_has(Model)
          if HasIt then
            local UnlockRoleCostDef = account_def.UnlockRoleCostDef
            local cfg = UnlockRoleCostDef and UnlockRoleCostDef[Model] and UnlockRoleCostDef[Model][GenuisLV]
            local next_cfg = UnlockRoleCostDef and UnlockRoleCostDef[Model] and UnlockRoleCostDef[Model][GenuisLV + 1]
            if cfg and not next_cfg then
              table.insert(ret, {itemid, itemnum})
            end
          end
        else
          if UnlockType == 6 then
            local ItemUnlockDef = account_def.ItemUnlockDef
            local cfg = ItemUnlockDef[itemid]
            local FlagPos = cfg.FlagPos
            if self:flagpos_check(FlagPos) then
              table.insert(ret, {itemid, itemnum})
            end
          else
          end
        end
      end
    end
    return ret
  end,
  get_item_reclaim_onestep_value = function(self)
    local list = self:get_item_reclaim_onestep_list()
    local value = {}
    local def = self.account_def.ItemReclaimDef
    local const = self.const
    for i, v in ipairs(list) do
      local id, num = unpack(v)
      local c = def[id]
      value[c.GenItemID] = (value[c.GenItemID] or 0) + (c.GenItemNum or 0) * num
      value[const.ITEM_ID_TREE_EXP] = (value[const.ITEM_ID_TREE_EXP] or 0) + (c.TreeExp or 0) * num
    end
    local ret = {}
    for k, v in pairs(value) do
      table.insert(ret, {k, v})
    end
    return ret
  end,
  item_reclaim_onestep = function(self, seed)
    self:randomseed(seed)
    local list = self:get_item_reclaim_onestep_list()
    local account_def = self.account_def
    local ItemReclaimDef = account_def.ItemReclaimDef
    local const = self.const
    local Account = self.Account
    local Chest = self.Chest
    if list then
      for i, v in ipairs(list) do
        local itemid, itemnum = unpack(v)
        local cfg = ItemReclaimDef[itemid]
        self:item_rm(itemid, itemnum)
        self:item_add(cfg.GenItemID, cfg.GenItemNum * itemnum)
        if cfg.TreeExp and cfg.TreeExp > 0 then
          self:chestexp_add(cfg.TreeExp * itemnum)
        end
      end
    end
    return ErrorCode.OK, seed
  end,
  item_reclaim = function(self, itemid, itemnum, seed)
    self:randomseed(seed)
    local account_def = self.account_def
    local cfg = self.account_def.ItemReclaimDef[itemid]
    local const = self.const
    local Account = self.Account
    local Chest = self.Chest
    self:item_rm(itemid, itemnum)
    self:item_add(cfg.GenItemID, cfg.GenItemNum * itemnum)
    if cfg.TreeExp and cfg.TreeExp > 0 then
      self:chestexp_add(cfg.TreeExp * itemnum)
    end
    return ErrorCode.OK, seed
  end,
  item_buy = function(self, itemid, itemnum)
    itemnum = itemnum or 1
    local account_def = self.account_def
    local ItemCostDef = account_def.ItemCostDef
    local cfg = ItemCostDef[itemid]
    self:minicoin_rm(cfg.Cost * itemnum)
    self:item_add(itemid, itemnum, itemnum)
    if cfg.PresentItem and cfg.PresentNum then
      local PresentItem = tostring(cfg.PresentItem)
      local PresentNum = tostring(cfg.PresentNum)
      local PresentItem_list = self.utils.split(PresentItem, ",")
      local PresentNum_list = self.utils.split(PresentNum, ",")
      if #PresentItem_list == #PresentNum_list then
        for i = 1, #PresentItem_list do
          local ext_itemid = tonumber(PresentItem_list[i])
          local ext_itemnum = tonumber(PresentNum_list[i])
          self:error("item_buy_ext", self.Uin, ext_itemid, ext_itemnum)
          if 0 < ext_itemid and 0 < ext_itemnum and ext_itemnum < 100 then
            local ret = self:item_add(ext_itemid, ext_itemnum, 0)
            self:error("item_buy_ext ret ", self.Uin, ret)
          end
        end
      end
    end
    if type(cfg.MiniBean) == "number" and 0 < cfg.MiniBean then
      self:minibean_add(cfg.MiniBean)
    end
    self:ctxput("item_buy.log", {
      Uin = self.Uin,
      CostMiniCoin = cfg.Cost * itemnum,
      ItemID = itemid,
      Num = itemnum
    })
    return ErrorCode.OK
  end,
  item_use = function(self, itemid, itemnum, seed, list)
    local account_def = self.account_def
    local ItemUseSkinDef = self.ItemUseSkinDef
    local const = self.const
    local item_use_skin_def = ItemUseSkinDef[itemid]
    if item_use_skin_def then
      local Tag = item_use_skin_def.Tag
      if Tag and Tag == 4 then
        local MiniBean = 0
        if 0 < item_use_skin_def.MiniBean then
          MiniBean = item_use_skin_def.MiniBean * itemnum
          self:minibean_add(MiniBean)
        else
          self:error("item_use ErrorCode.PRECHECK_AVATAR_SEAT_FULL")
          return ErrorCode.PRECHECK_AVATAR_SEAT_FULL
        end
        self:item_rm(itemid, itemnum)
        if 0 < MiniBean then
          list = list or {
            {
              const.ITEM_ID_MINI_BEAN,
              MiniBean
            }
          }
        else
          list = list or {}
        end
        self:ctxput("item_use.list", list)
        return ErrorCode.OK, seed, list
      elseif Tag and Tag == 5 then
        local MiniBean = 0
        if not self:avatar_seat_enough(itemnum) then
          if 0 < item_use_skin_def.MiniBean then
            MiniBean = item_use_skin_def.MiniBean * itemnum
            self:minibean_add(MiniBean)
          else
            self:error("item_use ErrorCode.PRECHECK_AVATAR_SEAT_FULL")
            return ErrorCode.PRECHECK_AVATAR_SEAT_FULL
          end
        else
          for i = 1, itemnum do
            local seatid = self:avatar_seat_to_unlock()
            self:avatar_seat_reset(seatid)
          end
        end
        self:item_rm(itemid, itemnum)
        if 0 < MiniBean then
          list = list or {
            {
              const.ITEM_ID_MINI_BEAN,
              MiniBean
            }
          }
        else
          list = list or {}
        end
        self:ctxput("item_use.list", list)
        return ErrorCode.OK, seed, list
      elseif Tag and Tag == 8 then
        local RiderID = item_use_skin_def.RiderID
        local RiderLv = item_use_skin_def.RiderLv
        local UnlockTime = item_use_skin_def.UnlockTime
        if not RiderID or type(RiderID) ~= "number" then
          return ErrorCode.EIDERID_CONFIG_TYPE_ERROR
        end
        if not RiderLv or type(RiderLv) ~= "number" then
          return ErrorCode.EIDERLV_CONFIG_TYPE_ERROR
        end
        if not UnlockTime or type(UnlockTime) ~= "number" then
          return ErrorCode.EIDER_UNIOCKTIME_CONFIG_TYPE_ERROR
        end
        local code = self:item_rm(itemid, itemnum)
        if ErrorCode.OK ~= code then
          return code
        end
        if 0 < UnlockTime then
          UnlockTime = UnlockTime * 86400
        else
          UnlockTime = -1
        end
        if not self:rider_add_bytime(RiderID, RiderLv, UnlockTime) then
          if 0 < item_use_skin_def.MiniBean then
            local MiniBean = item_use_skin_def.MiniBean * itemnum
            self:minibean_add(MiniBean)
            self:error("item_use MiniBean", list, MiniBean)
            self:ctxput("item_use.list", list or {
              {
                const.ITEM_ID_MINI_BEAN,
                MiniBean
              }
            })
            return ErrorCode.OK, seed, {
              {
                const.ITEM_ID_MINI_BEAN,
                MiniBean
              }
            }
          else
            self:error("item_use ErrorCode.PRECHECK_AVATAR_SEAT_FULL")
            return ErrorCode.PRECHECK_AVATAR_SEAT_FULL
          end
        end
        self:error("item_use no MiniBean", list)
        self:ctxput("item_use.list", list or {})
        return ErrorCode.OK, seed, list
      else
        local MiniBean = 0
        for i = 1, itemnum do
          local SkinID = item_use_skin_def.SkinID
          local HasIt, ExpireTime = self:skin_has(SkinID)
          if HasIt and ExpireTime == -1 then
            MiniBean = MiniBean + (item_use_skin_def.MiniBean or 0)
          else
            self:skin_add(SkinID, item_use_skin_def.ExpireTimeType)
          end
        end
        if 0 < MiniBean then
          self:minibean_add(MiniBean)
        end
        self:item_rm(itemid, itemnum)
        if 0 < MiniBean then
          list = list or {
            {
              const.ITEM_ID_MINI_BEAN,
              MiniBean
            }
          }
        else
          list = list or {}
        end
        self:ctxput("item_use.list", list)
        return ErrorCode.OK, seed, list
      end
    else
      self:randomseed(seed)
      list = list or self:item_gen(itemid, itemnum)
      self:error("account item_gen ret:", list)
      self:item_rm(itemid, itemnum)
      local reallylist = {}
      for i, v in ipairs(list) do
        if self:item_can_add(v[1]) then
          self:item_add(v[1], v[2])
          table.insert(reallylist, {
            v[1],
            v[2]
          })
        else
          self:ctxput("item.full", {
            tonumber(v[1]),
            tonumber(v[2]),
            0
          })
        end
      end
      self:ctxput("item_use.list", reallylist)
      return ErrorCode.OK, seed, reallylist
    end
  end,
  item_unlock = function(self, fragmentItemID)
    local const = self.const
    local account_def = self.account_def
    local ItemUnlockDef = account_def.ItemUnlockDef
    local cfg = ItemUnlockDef[fragmentItemID]
    local FlagPos = cfg.FlagPos
    local log = {
      Uin = self.Uin,
      FragmentItemID = fragmentItemID,
      FlagPos = FlagPos,
      UnlockItemID = cfg.ItemID
    }
    local CostType = cfg.CostType
    if CostType == const.ITEM_UNLOCK_COST_ITEM then
      self:item_rm(cfg.FragmentItemID, cfg.Num)
      log.ItemID = cfg.FragmentItemID
      log.Num = cfg.Num
    elseif CostType == const.ITEM_UNLOCK_COST_BEAN then
      self:minibean_rm(cfg.Num * cfg.ReplaceItemNum)
    else
      if CostType == const.ITEM_UNLOCK_COST_BOTH then
        local num = self:item_num(cfg.FragmentItemID)
        if num < cfg.Num then
          self:item_rm(cfg.FragmentItemID, num)
          self:minibean_rm((cfg.Num - num) * cfg.ReplaceItemNum)
          log.ItemID = cfg.FragmentItemID
          log.Num = num
        else
          self:item_rm(cfg.FragmentItemID, cfg.Num)
          log.ItemID = cfg.FragmentItemID
          log.Num = cfg.Num
        end
      else
      end
    end
    self:flagpos_set(FlagPos)
    self:ctxput("item_unlock.log", log)
    return ErrorCode.OK
  end,
  item_consume = function(self, itemid, itemnum)
    return self:item_rm(itemid, itemnum)
  end,
  item_consume_manor = function(self, itemid, itemnum, manordata)
    return self:item_rm(itemid, itemnum), manordata
  end,
  group_unlock_award = function(self, groupid)
    local account_def = self.account_def
    local ItemUnlockAwardDef = account_def.ItemUnlockAwardDef
    local cfg = ItemUnlockAwardDef[groupid]
    self:item_add(cfg.ItemID, cfg.ItemNum)
    self:awardflag_set(groupid)
    return ErrorCode.OK
  end,
  rider_upgrade = function(self, riderid, lv)
    lv = lv or 1
    local account_def = self.account_def
    local UnlockRiderCostDef = account_def.UnlockRiderCostDef
    local cfg = UnlockRiderCostDef[riderid] and UnlockRiderCostDef[riderid][lv]
    local Account = self.Account
    local BillDataSvr = Account.BillDataSvr
    local UnlockRiderInfoNum = BillDataSvr.UnlockRiderInfoNum
    local UnlockRiderInfo = BillDataSvr.UnlockRiderInfo or {}
    local istable = self.istable
    local log = {
      Uin = Account.Uin,
      RiderID = riderid,
      RiderLevel = lv,
      ItemID = cfg.ItemID,
      Num = 0,
      CostMiniCoin = 0,
      GoodsID = 0,
      GoodsNum = 0,
      FragmentID = 0,
      FragmentNum = 0,
      CostType = cfg.CostType or "",
      diff = 0,
      diff_free = 0
    }
    local bUseOK = false
    local GoodsID = tonumber(cfg.GoodsID) or 0
    local GoodsNum = tonumber(cfg.GoodsNum) or 0
    if 0 < GoodsID and 0 < GoodsNum and self:item_enough(GoodsID, GoodsNum) then
      self:item_rm(GoodsID, GoodsNum)
      log.GoodsID = GoodsID
      log.GoodsNum = GoodsNum
      bUseOK = true
    end
    if not bUseOK then
      if cfg.CostType == 1 then
        local num = self:item_num(cfg.ItemID)
        if num < cfg.Num then
          self:item_rm(cfg.ItemID, num)
          self:minicoin_rm((cfg.Num - num) * cfg.ItemRate)
          log.CostMiniCoin = (cfg.Num - num) * cfg.ItemRate
          log.Num = num
        else
          self:item_rm(cfg.ItemID, cfg.Num)
          log.Num = cfg.Num
        end
      elseif cfg.CostType == 2 then
        local code, _, diff, diff_free = self:minicoin_rm(cfg.Cost)
        if code == ErrorCode.OK then
          log.diff = diff
          log.diff_free = diff_free
        end
        log.CostMiniCoin = cfg.Cost
      elseif cfg.CostType == 4 then
        self:adpoint_rm(cfg.Cost)
        log.diff = cfg.Cost
      elseif cfg.CostType == 5 then
        local code, diff, diff_free = self:minibean_rm(cfg.Cost)
        if code == ErrorCode.OK then
          log.diff = diff
          log.diff_free = diff_free
        end
      else
        local itemnum = 0
        if cfg.ItemID and cfg.ItemID > 0 then
          itemnum = self:item_num(cfg.ItemID)
        end
        if itemnum < cfg.Num then
          if cfg.FragmentID and 0 < cfg.FragmentID and if_show_fragment_convert() then
            local fragmentnum = self:rider_fragment_num(cfg.FragmentID)
            if itemnum + fragmentnum >= cfg.Num then
              local subnum = cfg.Num - itemnum
              self:item_rm(cfg.ItemID, itemnum)
              self:rm_rider_fragment(cfg.FragmentID, subnum)
              log.Num = itemnum
              log.FragmentID = cfg.FragmentID
              log.FragmentNum = subnum
            else
              return ErrorCode.PRECHECK_ITEM_NOT_ENOUGH
            end
          else
            return ErrorCode.PRECHECK_ITEM_NOT_ENOUGH
          end
        else
          self:item_rm(cfg.ItemID, cfg.Num)
          log.Num = cfg.Num
        end
      end
    end
    if lv == 1 then
      self:rider_add(riderid)
    else
      self:rider_levelup(riderid)
    end
    self:ctxput("rider_upgrade.log", log)
    return ErrorCode.OK, log
  end,
  item_add_rider_fragment_2 = function(self, itemid, itemnum)
    local leveldb = self.leveldb
    local found_leveldb = false
    for i, v in ipairs(leveldb.RiderFragment or {}) do
      if v.ItemID == itemid then
        self:merge({
          leveldb = {
            RiderFragment = {
              [i] = {
                Num = (v.Num or 0) + itemnum
              }
            }
          }
        })
        found_leveldb = true
        return ErrorCode.OK
      end
    end
    if not found_leveldb then
      local size = table.getn(leveldb.RiderFragment or {})
      self:merge({
        leveldb = {
          RiderFragment = {
            [size + 1] = {Num = itemnum, ItemID = itemid}
          }
        }
      })
    end
    return ErrorCode.OK
  end,
  rm_rider_fragment = function(self, itemid, itemnum)
    local zeroitems = {}
    local leveldb = self.leveldb
    for i, v in ipairs(leveldb.RiderFragment or {}) do
      if v.ItemID == itemid then
        if itemnum >= v.Num then
          table.insert(zeroitems, {
            ItemID = v.ItemID,
            Num = v.Num
          })
          leveldb.RiderFragment[i].Num = 0
          table.remove(leveldb.RiderFragment, i)
          self:markdirty("leveldb")
        else
          self:merge({
            leveldb = {
              RiderFragment = {
                [i] = {
                  Num = v.Num - itemnum
                }
              }
            }
          })
        end
        return ErrorCode.OK, zeroitems
      end
    end
    return ErrorCode.OK, zeroitems
  end,
  rider_fragment_num = function(self, itemid)
    local leveldb = self.leveldb
    for i, v in ipairs(leveldb.RiderFragment or {}) do
      if v.ItemID == itemid then
        return v.Num
      end
    end
    return 0
  end,
  rider_fragment_enough = function(self, itemid, itemnum)
    local leveldb = self.leveldb
    for i, v in ipairs(leveldb.RiderFragment or {}) do
      if v.ItemID == itemid then
        if itemnum <= v.Num then
          return true
        end
        return false
      end
    end
    return false
  end,
  recharge = function(self, MiniCoin, MiniCoin_From_Money, MiniCoin_From_cdkey, MiniCoin_Cant_Present)
    self:minicoin_add(MiniCoin, MiniCoin_From_Money, MiniCoin_From_cdkey, MiniCoin_Cant_Present)
    return ErrorCode.OK
  end,
  exchange = function(self, minicoin)
    local leveldb = self.leveldb
    local MiniCoin_From_Money = leveldb.MiniCoin or 0
    if minicoin <= MiniCoin_From_Money then
      self:minicoin_rm(minicoin)
      self:minibean_add(minicoin * 6, minicoin * 6)
    else
      self:minicoin_rm(minicoin)
      self:minibean_add(minicoin * 6, MiniCoin_From_Money * 6)
    end
    local itemid = 12750
    if self:item_can_add(itemid) then
      local account_def = self.account_def
      local ItemCostDef = account_def.ItemCostDef
      local cfg = ItemCostDef[itemid]
      local num = math.floor(minicoin / cfg.Cost)
      if 0 < num then
        self:item_add(itemid, num)
      end
    end
    return ErrorCode.OK
  end,
  exchange_item = function(self, minicoin, itemid)
    local leveldb = self.leveldb
    local MiniCoin_From_Money = leveldb.MiniCoin or 0
    self:minicoin_rm(minicoin)
    local num = math.floor(minicoin / 20)
    local exitemid = 0
    if itemid == 12751 then
      exitemid = 10010
    elseif itemid == 12752 then
      exitemid = 10012
    end
    self:item_add(itemid, num)
    self:item_add(exitemid, num)
    return ErrorCode.OK
  end,
  order_new = function(self, AddMiniCoin, ServerNotify, BusinessCode, ext, info)
    return ErrorCode.OK, info
  end,
  order_notify = function(self, orderid, transaction_id)
    return ErrorCode.OK
  end,
  exchange_star = function(self, star_num)
    local account_def = self.account_def
    local StarCostDef = account_def.StarCostDef
    local Price = StarCostDef[1].Cost
    return self:minicoin_rm(Price * star_num)
  end,
  wegame_order_new = function(self, openstring, ...)
    return ErrorCode.OK, ...
  end,
  wegame_order_finish = function(self, query_string, finish_string, ...)
    return ErrorCode.OK, ...
  end,
  cdkey = function(self, key, CDKeyGiftType, list)
    local const = self.const
    if not list then
      list = {}
      local account_def = self.account_def
      local CDKeyGiftDef = account_def.CDKeyGiftDef
      local cfg = CDKeyGiftDef[CDKeyGiftType]
      if not cfg then
        return ErrorCode.PRECHECK_CFG_NOT_FOUND
      end
      local ItemID = cfg.ItemID
      local ItemNum = cfg.ItemNum
      if ItemID then
        for i, id in ipairs(ItemID) do
          local num = ItemNum[i] or 0
          if 0 < num and 0 < id then
            table.insert(list, {id, num})
          end
        end
      end
      if 0 < cfg.MiniBean then
        table.insert(list, {
          const.ITEM_ID_MINI_BEAN,
          cfg.MiniBean
        })
      end
      if 0 < cfg.MiniCoin then
        table.insert(list, {
          const.ITEM_ID_MINI_COIN,
          cfg.MiniCoin
        })
      end
    end
    local just4client = self.isclient and {} or nil
    if just4client then
      self:ctxclear("cdkey.result")
    end
    local just4client_skinlist = self.isclient and {} or nil
    if just4client_skinlist then
      self:ctxclear("cdkey.skinlist")
    end
    for i, v in ipairs(list) do
      if 0 < v[1] and 0 < v[2] then
        if just4client and just4client_skinlist then
          local skinid = self:item_get_skinid(v[1])
          if skinid and 0 < skinid then
            table.insert(just4client_skinlist, skinid)
          else
            table.insert(just4client, v)
          end
        end
        local unlock_skinid = self:item_unlock_skinid(v[1])
        if 0 < unlock_skinid and just4client_skinlist then
          table.insert(just4client_skinlist, unlock_skinid)
        end
        self:item_add(v[1], v[2])
      end
    end
    if just4client then
      self:ctxput("cdkey.result", just4client)
    end
    if just4client_skinlist then
      self:ctxput("cdkey.skinlist", just4client_skinlist)
    end
    return ErrorCode.OK, CDKeyGiftType, list
  end,
  ar_cdkey = function(self, ...)
    return self:cdkey(...)
  end,
  login_reward = function(self)
    local now = self.now
    local Account = self.Account
    local BillDataSvr = Account.BillDataSvr
    local FirstSevenDayGift = BillDataSvr.FirstSevenDayGift
    local account_def = self.account_def
    local AccountCreateTime = Account.AccountCreateTime
    local MinVersion = 4613
    local week = math.floor((now - AccountCreateTime) / 86400)
    local CltVersion = Account.CltVersion
    if FirstSevenDayGift < 7 then
      local FirstWeekGiftDef = account_def.FirstWeekGiftDef
      local cfg = FirstWeekGiftDef[FirstSevenDayGift]
      self:item_add(cfg.ItemID, cfg.Num)
      self:merge({
        Account = {
          BillDataSvr = {
            FirstSevenDayGift = FirstSevenDayGift + 1,
            FirstSevenDayGiftTime = now
          }
        }
      })
    else
      local bit = self.bit
      local FirstSevenDayGiftTime = BillDataSvr.FirstSevenDayGiftTime
      local WeekGiftDef = account_def.WeekGiftDef
      local SevenDayGiftFlag = BillDataSvr.SevenDayGiftFlag
      local iWeekDay = os.date("*t", now).wday - 1
      if iWeekDay == 0 then
        iWeekDay = 7
      end
      if MinVersion <= CltVersion then
        iWeekDay = week % 7 + 1
      end
      local cfg = WeekGiftDef[iWeekDay - 1]
      self:item_add(cfg.ItemID, cfg.Num)
      if not self:IsSameWeek(now, FirstSevenDayGiftTime) then
        SevenDayGiftFlag = 0
      end
      self:merge({
        Account = {
          BillDataSvr = {
            SevenDayGiftFlag = bit.bor(SevenDayGiftFlag, bit.lshift(1, iWeekDay)),
            FirstSevenDayGiftTime = now
          }
        }
      })
    end
    return ErrorCode.OK
  end,
  share_gift = function(self, MiniBean, MiniBeanCampaignType)
    local today = self.today
    today:set("share.gift", (today:get("share.gift") or 0) + 1)
    local week = self.week
    week:set("share.gift", (week:get("share.gift") or 0) + 1)
    self:minibean_add(MiniBean)
    return ErrorCode.OK, MiniBean, MiniBeanCampaignType
  end,
  task_reward = function(self, taskid, randomidx, itemmap, exdata)
    if not itemmap then
      itemmap = randomidx
      randomidx = -1
    end
    for k, v in pairs(itemmap) do
      local code = self:item_add(tonumber(k), tonumber(v), 0, exdata)
      if code ~= ErrorCode.OK then
        self:ctxput("item.full", {
          tonumber(k),
          tonumber(v),
          0
        })
      end
    end
    return ErrorCode.OK, itemmap, self:ctxget("avatar.skin.to.minibean")
  end,
  mail_items = function(self, mailid, itemlist, reallylist)
    local const = self.const
    if type(itemlist) == "table" then
      if self:itemlist_can_add(itemlist) then
        for i, v in ipairs(itemlist) do
          if not self.isclient then
            local code, minibean = self:item_add(tonumber(v.ItemID), tonumber(v.ItemNum))
            if reallylist then
              if code == ErrorCode.OK and minibean then
                table.insert(reallylist, {
                  ItemID = const.ITEM_ID_MINI_BEAN,
                  ItemNum = minibean
                })
              else
                table.insert(reallylist, v)
              end
            end
          else
            self:item_add(tonumber(reallylist[i].ItemID), tonumber(reallylist[i].ItemNum))
          end
        end
      else
        return ErrorCode.PRECHECK_ITEMINFO_IS_FULL
      end
    end
    return ErrorCode.OK, itemlist, reallylist
  end,
  ad_info = function(self, baseinfo, info, dirty)
    if type(info) == "table" and dirty then
      local today = self.today
      today:set("ad.position.info", info)
      return ErrorCode.OK, info, dirty
    else
      return ErrorCode.OK
    end
  end,
  ad_info_update = function(self, baseinfo, info, dirty)
    return self:ad_info(baseinfo, info, dirty)
  end,
  ad_platform_id_list = function(self)
    local today = self.today
    local info = today:get("ad.position.info") or {}
    local l = {}
    local m = {}
    for k, v in pairs(info) do
      if type(v) == "table" and v.platform_id and v.valid ~= 0 then
        m[v.platform_id] = {
          cycling_range = v.cycling_range or 0,
          cycling_range_count = v.cycling_range_count or 0
        }
      end
    end
    for k, v in pairs(m) do
      table.insert(l, k)
    end
    return l, m
  end,
  ad_platform_id_and_position_id_list = function(self)
    local today = self.today
    local info = today:get("ad.position.info") or {}
    local l = {}
    for k, v in pairs(info) do
      if type(v) == "table" and v.platform_id then
        table.insert(l, {
          platform_id = v.platform_id,
          position_id = k
        })
      end
    end
    return l
  end,
  ad_info_by_position_id = function(self, position_id)
    if type(position_id) ~= "number" and type(position_id) ~= "string" then
      return nil
    end
    local today = self.today
    local ad_info = today:get("ad.position.info") or {}
    local ad_total_finish = today:get("ad.total.finish") or 0
    local info = ad_info and ad_info[position_id] or nil
    print("ad_info_by_position_id info = ", position_id, info)
    local cfg_total_finish = info and info.day_total_finish or 0
    local limit = info and info.num_total
    local count = info and info.finish and info.finish.count or 0
    if limit and limit ~= 0 and count and limit <= count then
      self:debug("\232\182\133\232\191\135\229\174\140\230\136\144\230\172\161\230\149\176\233\153\144\229\136\182\228\186\134 limit:", limit, " count:", count)
      return nil
    end
    if 0 < cfg_total_finish and 0 < ad_total_finish and ad_total_finish >= cfg_total_finish then
      self:debug("\232\182\133\232\191\135\230\128\187\229\174\140\230\136\144\230\172\161\230\149\176\233\153\144\229\136\182\228\186\134 limit:", cfg_total_finish, " count:", ad_total_finish)
      return nil
    end
    print("ad_info_by_position_id result info = ", position_id, info)
    return info
  end,
  ad_info_by_position_id2 = function(self, position_id)
    if type(position_id) ~= "number" and type(position_id) ~= "string" then
      return nil
    end
    local today = self.today
    local ad_info = today:get("ad.position.info") or {}
    local ad_total_finish = today:get("ad.total.finish") or 0
    local info = ad_info and ad_info[position_id] or nil
    local cfg_total_finish = info and info.day_total_finish or 0
    local limit = info and info.num_total
    local count = info and info.finish and info.finish.count or 0
    if limit and limit ~= 0 and count and limit <= count then
      self:debug("\232\182\133\232\191\135\229\174\140\230\136\144\230\172\161\230\149\176\233\153\144\229\136\182\228\186\134 limit:", limit, " count:", count)
    end
    if 0 < cfg_total_finish and 0 < ad_total_finish and ad_total_finish >= cfg_total_finish then
      self:debug("\232\182\133\232\191\135\230\128\187\229\174\140\230\136\144\230\172\161\230\149\176\233\153\144\229\136\182\228\186\134 limit:", cfg_total_finish, " count:", ad_total_finish)
    end
    return info
  end,
  ad_show_count_by_platform = function(self, platform_id)
    local today = self.today
    local ad_platform_info = today:get("ad.platform.info") or {}
    return ad_platform_info and ad_platform_info[platform_id] and ad_platform_info[platform_id].show and ad_platform_info[platform_id].show.count or 0
  end,
  ad_show_count_by_position_id = function(self, position_id)
    local today = self.today
    if type(position_id) == "number" then
      position_id = tostring(position_id)
    end
    local ad_position_info = today:get("ad.position.info") or {}
    return ad_position_info and ad_position_info[position_id] and ad_position_info[position_id].show and ad_position_info[position_id].show.count or 0
  end,
  ad_finish_count_by_position_id = function(self, position_id)
    local today = self.today
    if type(position_id) == "number" then
      position_id = tostring(position_id)
    end
    local ad_position_info = today:get("ad.position.info") or {}
    return ad_position_info and ad_position_info[position_id] and ad_position_info[position_id].finish and ad_position_info[position_id].finish.count or 0
  end,
  ad_finish_ts_by_position_id = function(self, position_id)
    local today = self.today
    if type(position_id) == "number" then
      position_id = tostring(position_id)
    end
    local ad_position_info = today:get("ad.position.info") or {}
    return ad_position_info and ad_position_info[position_id] and ad_position_info[position_id].finish and ad_position_info[position_id].finish.ts or 0
  end,
  ad_show = function(self, position_id)
    if type(position_id) == "number" then
      position_id = tostring(position_id)
    end
    if type(position_id) ~= "string" then
      return ErrorCode.PRECHECK_TYPE_ERROR
    end
    local today = self.today
    local ad_position_info = today:get("ad.position.info") or {}
    ad_position_info[position_id] = ad_position_info[position_id] or {}
    ad_position_info[position_id].show = ad_position_info[position_id].show or {}
    local show_info = ad_position_info[position_id].show
    show_info.count = (show_info.count or 0) + 1
    show_info.ts = self.now
    today:set("ad.position.info", ad_position_info)
    local platform_id = ad_position_info[position_id].platform_id
    if platform_id then
      local ad_platform_info = today:get("ad.platform.info") or {}
      ad_platform_info[platform_id] = ad_platform_info[platform_id] or {}
      ad_platform_info[platform_id].show = ad_platform_info[platform_id].show or {}
      ad_platform_info[platform_id].show.count = (ad_platform_info[platform_id].show.count or 0) + 1
      ad_platform_info[platform_id].show.ts = self.now
      today:set("ad.platform.info", ad_platform_info)
    end
    return ErrorCode.OK
  end,
  ad_finish = function(self, position_id, other, baseinfo, position_cfg, randomseed)
    self:error("ad_finish randomseed=", randomseed or "nil")
    self:randomseed(randomseed)
    local valid
    if type(position_id) == "number" then
      position_id = tostring(position_id)
    end
    if type(position_id) ~= "string" then
      return ErrorCode.PRECHECK_TYPE_ERROR
    end
    local extra = position_cfg and position_cfg.extra
    local const = self.const
    local today = self.today
    local ad_position_info = today:get("ad.position.info") or {}
    ad_position_info[position_id] = ad_position_info[position_id] or {}
    ad_position_info[position_id].finish = ad_position_info[position_id].finish or {}
    local finish_info = ad_position_info[position_id].finish
    local num_total = ad_position_info[position_id] and ad_position_info[position_id].num_total
    local finish_count = finish_info and finish_info.count or 0
    if num_total and num_total ~= 0 and num_total <= finish_count then
      return ErrorCode.AD_FINISH_REACH_MAX
    end
    local itemlist = {}
    if type(extra) == "table" then
      local tp = extra.type
      if tp == 0 or tp == "0" then
      elseif tp == 1 or tp == "1" then
      elseif tp == 2 or tp == "2" then
        local index = other and other.fruitIndex
        local JianShao = extra.value and tonumber(extra.value)
        if index and JianShao then
          local now = self.now
          local Chest = self.Chest
          local ChestInfo = Chest and Chest.ChestTreeInfo and Chest.ChestTreeInfo.ChestInfo
          local istable = self.istable
          local Time = ChestInfo and ChestInfo[istable and index + 1 or index].Time
          Time = Time - JianShao
          if now >= Time then
            Time = now
          end
          self:merge({
            Chest = {
              ChestTreeInfo = {
                ChestInfo = {
                  [index + 1] = {Time = Time}
                }
              }
            }
          })
        end
      elseif tp == 3 or tp == "3" then
        local MiniBean = extra.value and tonumber(extra.value)
        if MiniBean and 0 < MiniBean then
          self:minibean_add(MiniBean)
          table.insert(itemlist, {
            const.ITEM_ID_MINI_BEAN,
            MiniBean
          })
        end
      elseif tp == 4 or tp == "4" then
      elseif tp == 5 or tp == "5" then
      else
        if tp == 6 or tp == "6" then
          self.today:set("share.click", (self.today:get("share.click") or 0) + 1)
          self.week:set("share.click", (self.week:get("share.click") or 0) + 1)
        else
        end
      end
    else
      local bonus = position_cfg
      local channel_id = bonus and bonus.channel_id or 0
      local reward_num_add = 0
      local ApiID = self.Account.ApiID
      if type(channel_id) == "number" then
        if channel_id == 0 or channel_id == ApiID then
          reward_num_add = (bonus and bonus.reward_num_add or 0) * (finish_info.count or 0)
        end
      else
        if type(channel_id) == "string" then
          local utils = self.utils
          local list = utils.split(channel_id, ",")
          if list and 0 < #list then
            for i, v in ipairs(list) do
              if v == tostring(ApiID) then
                reward_num_add = (bonus and bonus.reward_num_add or 0) * (finish_info.count or 0)
                break
              end
            end
          end
        else
        end
      end
      local add_item_list = {}
      local reward_id = bonus.reward_id
      local reward_num = bonus.reward_num
      local reward_probability = bonus.reward_probability
      local reward_effect = bonus.adsense_effect
      if type(reward_id) == "string" and type(reward_num) == "string" and type(reward_probability) == "string" then
        local utils = self.utils
        local id_list_group = utils.split(reward_id, "|")
        local num_list_group = utils.split(reward_num, "|")
        local reward_probability_group = utils.split(reward_probability, "|")
        local reward_effect_group = utils.split(tostring(reward_effect) or "", "|")
        if #id_list_group == #num_list_group and #id_list_group == #reward_probability_group and #id_list_group == #reward_effect_group then
          for index, value in ipairs(id_list_group) do
            local id_list = utils.split(id_list_group[index], ",")
            local num_list = utils.split(num_list_group[index], ",")
            local reward_probability = utils.split(reward_probability_group[index], ",")
            if id_list and num_list and reward_probability then
              if 0 < #id_list and #id_list == #num_list and #id_list and #reward_probability then
                local select = 1
                local sum = 0
                for key, value in pairs(reward_probability) do
                  sum = sum + value
                end
                local pos = self:random(1, sum)
                for key, value in pairs(reward_probability) do
                  pos = pos - value
                  if pos <= 0 then
                    select = key
                    break
                  end
                end
                reward_id = tonumber(id_list[select])
                reward_num = tonumber(num_list[select])
                table.insert(add_item_list, {
                  adsense_effect = tonumber(reward_effect_group[index]),
                  reward_id = reward_id,
                  reward_num = reward_num
                })
                self:error("ad_finish adsense_effect =", reward_effect_group[index], "probability reward_id =", reward_id, " reward_num=", reward_num)
              else
                self:error("ad_finish probability cfg error pos =", position_id, " cfg=", position_cfg)
              end
            else
              self:error("ad_finish cfg error pos =", position_id, " cfg=", position_cfg)
            end
          end
        end
      else
        table.insert(add_item_list, {
          adsense_effect = bonus.adsense_effect,
          reward_id = bonus.reward_id,
          reward_num = bonus.reward_num
        })
      end
      self:error("ad_finish cfg pos =", position_id, " cfg=", position_cfg, "bonus=", bonus)
      for _, value in ipairs(add_item_list) do
        self:error("ad_finish value =", value)
        local reward_id = tonumber(value.reward_id)
        local adsense_effect = tonumber(value.adsense_effect)
        local reward_num = value.reward_num
        if adsense_effect then
          if adsense_effect == 2 then
            local id = reward_id
            local num = (reward_num or 0) + reward_num_add
            if id and num then
              self:item_add(id, num)
              table.insert(itemlist, {id, num})
            end
          elseif adsense_effect == 1 then
            local index = other and other.fruitIndex
            local JianShao = (reward_num or 0) + reward_num_add
            if index and JianShao then
              local now = self.now
              local Chest = self.Chest
              local ChestInfo = Chest and Chest.ChestTreeInfo and Chest.ChestTreeInfo.ChestInfo
              local istable = self.istable
              local Time = ChestInfo and ChestInfo[istable and index + 1 or index].Time
              Time = Time - JianShao
              if now >= Time then
                Time = now
              end
              self:merge({
                Chest = {
                  ChestTreeInfo = {
                    ChestInfo = {
                      [index + 1] = {Time = Time}
                    }
                  }
                }
              })
            end
          elseif adsense_effect == 3 then
            self.today:set("share.click", (self.today:get("share.click") or 0) + (reward_num or 1) + reward_num_add)
            self.week:set("share.click", (self.week:get("share.click") or 0) + (reward_num or 1) + reward_num_add)
          else
            if adsense_effect == 5 then
              local num = reward_num or 0
              if 0 < num then
                self:adpoint_add(num)
              end
            else
            end
          end
        end
      end
    end
    self:ctxput("ad.finish.itemlist", itemlist)
    finish_info.count = (finish_info.count or 0) + 1
    local now = self.now
    finish_info.ts = now
    local ad_type = ad_position_info and ad_position_info[position_id] and ad_position_info[position_id].type or 1
    self:merge({
      leveldb = {
        ad = {
          [tostring(ad_type)] = {
            ts = now,
            player_ad_interval = ad_position_info[position_id].player_ad_interval or 0,
            position_id = position_id,
            platform_id = ad_position_info[position_id].platform_id or 0
          }
        }
      }
    })
    finish_info.time_interval = position_cfg and position_cfg.time_interval or nil
    today:set("ad.position.info", ad_position_info)
    if valid then
      ad_position_info.valid = valid
    end
    today:set("ad.total.finish", (today:get("ad.total.finish") or 0) + 1)
    return ErrorCode.OK, position_cfg, randomseed
  end,
  ad_check_player_ad_interval_ok = function(self, cfg)
    local leveldb = self.leveldb
    local ad_type = tostring(cfg and cfg.ad_type or 1)
    local player_ad_interval = cfg and cfg.player_ad_interval or leveldb and leveldb.ad and leveldb.ad[ad_type] and leveldb.ad[ad_type].player_ad_interval or 0
    if type(player_ad_interval) ~= "number" or player_ad_interval <= 0 then
      return true
    end
    local ts = leveldb and leveldb.ad and leveldb.ad.ts
    if type(ts) ~= "number" then
      return true
    end
    local utils = self.utils
    return player_ad_interval < utils.ts2day(self.now) - utils.ts2day(ts)
  end,
  ad_get_last_finish_info = function(self)
    local leveldb = self.leveldb
    return leveldb and leveldb.ad or nil
  end,
  ad_check_colding = function(self, position_id)
    local today = self.today
    local ad_position_info = today:get("ad.position.info")
    if not (ad_position_info and ad_position_info[position_id]) or not ad_position_info[position_id].finish then
      return false
    end
    local now = self.now
    return now <= ad_position_info[position_id].finish.ts + (ad_position_info[position_id].time_interval or ad_position_info[position_id].finish.time_interval)
  end,
  ad_show_count = function(self, position_id)
  end,
  avatar_seat_init = function(self)
    local AvatarSeat = self.AvatarSeat
    for seatid, c in pairs(AvatarSeat) do
      if type(c) == "table" and c.CostType == 0 and c.Num == 0 and not self:avatar_seat_has(seatid) then
        self:avatar_seat_reset(seatid)
      end
    end
    self:avatar_seat_init_vip()
    return ErrorCode.OK
  end,
  avatar_seat_current = function(self)
    local leveldb = self.leveldb
    local avatar = leveldb and leveldb.avatar
    local seat = avatar and avatar.seat
    return seat and seat.seatid or nil
  end,
  avatar_current_skin_list = function(self)
    local t = {}
    local seatid = self:avatar_seat_current()
    if seatid then
      local seat = self:avatar_seat_get(seatid)
      local skin = seat and seat.skin
      local m = {}
      if skin then
        for k, v in pairs(skin) do
          local part = tonumber(k)
          if type(v) == "table" then
            m[part] = {
              v.AuthorUin,
              v.ModelID
            }
          else
            local uin, modelid = v:match("(%d+)%.(%d+)")
            if uin and modelid then
              uin = tonumber(uin)
              modelid = tonumber(modelid)
              m[part] = {uin, modelid}
            end
          end
        end
      end
      for i = 1, 10 do
        table.insert(t, m[i] or {0, 0})
      end
    else
    end
    return t
  end,
  avatar_cache_get = function(self)
    local leveldb = self.leveldb
    local avatar = leveldb and leveldb.avatar
    return avatar and avatar.cache or nil
  end,
  avatar_get = function(self)
    local leveldb = self.leveldb
    return leveldb and leveldb.avatar
  end,
  avatar_seat_init_vip = function(self)
    if not self.AvatarSeatVip then
      self.AvatarSeatVip = {}
      self.AvatarSeatVip[2001] = 1
      self.AvatarSeatVip[2002] = 1
      self.AvatarSeatVip[2003] = 1
      self.AvatarSeatVip[2004] = 1
      self.AvatarSeatVip[2005] = 1
    end
    for id, value in pairs(self.AvatarSeatVip) do
      if not self:avatar_seat_has(id) then
        self:avatar_seat_reset(id)
      end
    end
  end,
  avatar_seat_vip_expired = function(self)
    local seatid_curr = self:avatar_seat_current()
    self:avatar_seat_init_vip()
    for id, value in pairs(self.AvatarSeatVip) do
      if seatid_curr == id then
        self:skin_takeoff()
        self:avatar_seat_takeoff(id)
        return true
      end
    end
    return false
  end,
  avatar_wear_get = function(self)
    local leveldb = self.leveldb
    local avatar = leveldb and leveldb.avatar
    return ErrorCode.OK, avatar and avatar.wear or {}
  end,
  avatar_seat_list = function(self, include_vip)
    local leveldb = self.leveldb
    local avatar = leveldb and leveldb.avatar
    local seat = avatar and avatar.seat
    local info = seat and seat.info
    local list = {}
    if not info then
      return list
    end
    local AvatarSeat = self.AvatarSeat
    local utils = self.utils
    local Account = self.Account
    local CltVersion = Account.CltVersion
    local env = self.utils and self.utils.env or 0
    for k, v in pairs(info) do
      local ok = true
      local seatid = tonumber(k)
      local c = AvatarSeat[seatid]
      if type(c) == "table" then
        do
          local CloseEnv = c.CloseEnv
          if type(CloseEnv) == "string" and CloseEnv ~= "" then
            local CloseEnvList = utils.split(CloseEnv, ",")
            if CloseEnvList and CloseEnvList[1] then
              for _, Env in ipairs(CloseEnvList) do
                if tostring(env) == Env then
                  ok = false
                  break
                end
              end
            end
          end
        end
        if ok and type(c.CltVersion) == "string" and c.CltVersion ~= "" then
          local a, b, c = c.CltVersion:match("(%d+)%.(%d+)%.(%d+)")
          c = c or "0"
          if a and b and c then
            local ver = tonumber(a) * 256 * 256 + tonumber(b) * 256 + tonumber(c)
            if CltVersion < ver then
              ok = false
            end
          end
        end
      else
        ok = false
      end
      if ok then
        table.insert(list, seatid)
      end
    end
    if include_vip then
      self:avatar_seat_init_vip()
      for id, value in pairs(self.AvatarSeatVip) do
        table.insert(list, id)
      end
    end
    table.sort(list, function(a, b)
      local aa = info[tostring(a)]
      local bb = info[tostring(b)]
      if aa.status == "init" and bb.status ~= "init" then
        return false
      end
      if bb.status == "init" and aa.status ~= "init" then
        return true
      end
      return (aa.ts or 0) > (bb.ts or 0)
    end)
    return list
  end,
  avatar_free_seat_list = function(self, include_vip)
    local leveldb = self.leveldb
    local avatar = leveldb and leveldb.avatar
    local seat = avatar and avatar.seat
    local info = seat and seat.info
    local list = {}
    if not info then
      return list
    end
    local AvatarSeat = self.AvatarSeat
    local utils = self.utils
    local Account = self.Account
    local CltVersion = Account.CltVersion
    local env = self.utils and self.utils.env or 0
    for k, v in pairs(info) do
      local ok = true
      local seatid = tonumber(k)
      local c = AvatarSeat[seatid]
      if type(c) == "table" then
        do
          local CloseEnv = c.CloseEnv
          if type(CloseEnv) == "string" and CloseEnv ~= "" then
            local CloseEnvList = utils.split(CloseEnv, ",")
            if CloseEnvList and CloseEnvList[1] then
              for _, Env in ipairs(CloseEnvList) do
                if tostring(env) == Env then
                  ok = false
                  break
                end
              end
            end
          end
        end
        if ok and type(c.CltVersion) == "string" and c.CltVersion ~= "" then
          local a, b, c = c.CltVersion:match("(%d+)%.(%d+)%.(%d+)")
          c = c or "0"
          if a and b and c then
            local ver = tonumber(a) * 256 * 256 + tonumber(b) * 256 + tonumber(c)
            if CltVersion < ver then
              ok = false
            end
          end
        end
      else
        ok = false
      end
      if ok and v.status == "init" then
        table.insert(list, seatid)
      end
    end
    if include_vip then
      self:avatar_seat_init_vip()
      for id, value in pairs(self.AvatarSeatVip) do
        if info[tostring(id)].status == "init" then
          table.insert(list, id)
        end
      end
    end
    table.sort(list, function(a, b)
      local aa = info[tostring(a)]
      local bb = info[tostring(b)]
      return (aa.ts or 0) < (bb.ts or 0)
    end)
    return list
  end,
  avatar_seat_has = function(self, seatid)
    local leveldb = self.leveldb
    local avatar = leveldb and leveldb.avatar
    local seat = avatar and avatar.seat
    return seat and seat.info and seat.info[tostring(seatid)] and true or false
  end,
  avatar_seat_get = function(self, seatid)
    local leveldb = self.leveldb
    local avatar = leveldb and leveldb.avatar
    local seat = avatar and avatar.seat
    local info = seat and seat.info and seat.info[tostring(seatid)] or nil
    if type(info) == "table" and type(info.skin) == "table" then
      for k, v in pairs(info.skin) do
        if type(v) == "string" then
          local author_uin, modelid = v:match("(%d+)%.(%d+)")
          if author_uin and modelid then
            info.skin[k] = {
              AuthorUin = tonumber(author_uin),
              ModelID = tonumber(modelid)
            }
          end
        end
      end
    end
    return info
  end,
  avatar_seat_get_freeone = function(self, SeatType)
    local leveldb = self.leveldb
    local avatar = leveldb and leveldb.avatar
    local seat = avatar and avatar.seat
    local info = seat and seat.info
    if info then
      for k, v in pairs(info) do
        if v.status == "init" then
          if SeatType then
            if self.AvatarSeat[tonumber(k)] and self.AvatarSeat[tonumber(k)].SeatType == SeatType then
              return k
            end
          else
            return k
          end
        end
      end
    end
    return nil
  end,
  avatar_seat_to_unlock = function(self)
    local AvatarSeat = self.AvatarSeat
    local list = {}
    for k, v in pairs(AvatarSeat) do
      if type(v) == "table" and v.ID then
        table.insert(list, v)
      end
    end
    table.sort(list, function(a, b)
      return a.ID < b.ID
    end)
    for i, v in ipairs(list) do
      if not self:avatar_seat_has(v.ID) then
        return v.ID
      end
    end
    return nil
  end,
  avatar_seat_enough = function(self, num)
    local AvatarSeat = self.AvatarSeat
    local empty = 0
    local list = {}
    for k, v in pairs(AvatarSeat) do
      if type(v) == "table" and v.ID and not self:avatar_seat_has(v.ID) then
        empty = empty + 1
      end
    end
    return num <= empty
  end,
  avatar_wear_set = function(self, scale, skins, texture, cache_list)
    self:skin_takeoff()
    local leveldb = self.leveldb
    local avatar = leveldb and leveldb.avatar
    if avatar then
      if avatar.seat and avatar.seat.seatid then
        avatar.seat.seatid = nil
      end
      if avatar.wear then
        avatar.wear = nil
      end
      if avatar.cache then
        avatar.cache = nil
      end
      self:merge({
        leveldb = {
          avatar = {
            wear = {
              scale = scale,
              skin = skins,
              texture = texture,
              using = true
            },
            cache = cache_list
          }
        }
      })
    end
    return ErrorCode.OK
  end,
  avatar_wear_takeoff = function(self)
    local leveldb = self.leveldb
    local avatar = leveldb and leveldb.avatar
    if avatar then
      if avatar.wear then
        avatar.wear = nil
      end
      if avatar.cache then
        avatar.cache = nil
      end
      local seat = avatar.seat
      seat.seatid = nil
    end
    self:merge({
      leveldb = {
        avatar = {
          seat = {seatid = nil}
        }
      }
    })
    return ErrorCode.OK
  end,
  avatar_wear_get = function(self)
    local leveldb = self.leveldb
    local avatar = leveldb and leveldb.avatar
    return ErrorCode.OK, avatar and avatar.wear or {}
  end,
  avatar_wear_save = function(self, target_seatid)
    local seatid = tostring(target_seatid)
    local leveldb = self.leveldb
    local avatar = leveldb and leveldb.avatar
    if avatar and avatar.seat and avatar.seat.info then
      local _, src_seat_info = self:avatar_wear_get()
      if src_seat_info == nil or type(src_seat_info) ~= "table" then
        src_seat_info = {}
      end
      local seat_info = avatar.seat.info
      if seat_info[seatid] then
        seat_info[seatid] = nil
      end
      self:merge({
        leveldb = {
          avatar = {
            seat = {
              info = {
                [seatid] = {
                  status = "used",
                  name = "default",
                  ts = self.now,
                  scale = src_seat_info.scale,
                  skin = src_seat_info.skin
                }
              },
              seatid = seatid
            }
          }
        }
      })
    end
    return ErrorCode.OK
  end,
  avatar_seat_use = function(self, seatid, cache_skin_cfg_list)
    self:skin_takeoff()
    local leveldb = self.leveldb
    local avatar = leveldb and leveldb.avatar
    if avatar and avatar.seat and avatar.seat.info then
      if avatar.wear then
        avatar.wear = nil
      end
      local seat_info = avatar.seat.info[tostring(seatid)]
      if seat_info and type(seat_info) == "table" then
        self:merge({
          leveldb = {
            avatar = {
              seat = {seatid = seatid},
              wear = {
                scale = seat_info.scale,
                skin = seat_info.skin,
                texture = seat_info.texture,
                using = true
              }
            }
          }
        })
      end
    end
    if avatar and avatar.cache then
      avatar.cache = nil
    end
    if type(cache_skin_cfg_list) == "table" then
      self:merge({
        leveldb = {
          avatar = {cache = cache_skin_cfg_list}
        }
      })
    end
    return ErrorCode.OK, cache_skin_cfg_list
  end,
  avatar_seat_takeoff = function(self, seatid)
    local leveldb = self.leveldb
    local avatar = leveldb and leveldb.avatar
    if avatar then
      if avatar.cache then
        avatar.cache = nil
      end
      local seat = avatar.seat
      seat.seatid = nil
      local wear = avatar.wear
      if wear and type(avatar.wear) == "table" then
        leveldb.avatar.wear.using = false
      end
    end
    self:merge({
      leveldb = {
        avatar = {
          seat = {seatid = nil}
        }
      }
    })
    return ErrorCode.OK
  end,
  avatar_seat_unlock = function(self, seatid)
    local cfg = self.AvatarSeat[seatid]
    local CostType = cfg.CostType
    if CostType == 1 then
      self:minibean_rm(cfg.Num)
    end
    if CostType == 2 then
      self:minicoin_rm(cfg.Num)
    end
    self:avatar_seat_reset(seatid)
    return ErrorCode.OK
  end,
  avatar_seat_reset = function(self, seatid, ts)
    local leveldb = self.leveldb
    local avatar = leveldb and leveldb.avatar
    local seat = avatar and avatar.seat
    local info = seat and seat.info
    if info and info[tostring(seatid)] then
      info[tostring(seatid)] = nil
    end
    if seat and seat.seatid == seatid then
      seat.seatid = nil
    end
    self:merge({
      leveldb = {
        avatar = {
          seat = {
            info = {
              [tostring(seatid)] = {
                status = "init",
                name = "default",
                scale = 1,
                ts = ts
              }
            }
          }
        }
      }
    })
    return ErrorCode.OK
  end,
  avatar_seat_reset_keep_seatid = function(self, seatid)
    local leveldb = self.leveldb
    local avatar = leveldb and leveldb.avatar
    local seat = avatar and avatar.seat
    local info = seat and seat.info
    local seatinfo = info and info[tostring(seatid)]
    local ts = self.now
    if seatinfo then
      info[tostring(seatid)] = nil
    end
    self:merge({
      leveldb = {
        avatar = {
          seat = {
            info = {
              [tostring(seatid)] = {
                status = "init",
                name = "default",
                scale = 1,
                ts = ts
              }
            }
          }
        }
      }
    })
    return ErrorCode.OK
  end,
  avatar_seat_save = function(self, seatid, user_define_config)
    self:avatar_seat_reset_keep_seatid(seatid)
    self:merge({
      leveldb = {
        avatar = {
          seat = {
            info = {
              [tostring(seatid)] = user_define_config
            }
          }
        }
      }
    })
    self:merge({
      leveldb = {
        avatar = {
          seat = {
            info = {
              [tostring(seatid)] = {status = "used"}
            }
          }
        }
      }
    })
    return ErrorCode.OK
  end,
  avatar_seat_save_new = function(self, seatid, user_define_config)
    self:avatar_seat_reset_keep_seatid(seatid)
    local leveldb = self.leveldb
    local avatar = leveldb and leveldb.avatar
    local seat = avatar and avatar.seat
    if seat.seatid == seatid then
      seat.seatid = nil
    end
    self:merge({
      leveldb = {
        avatar = {
          seat = {
            info = {
              [tostring(seatid)] = user_define_config
            }
          }
        }
      }
    })
    self:merge({
      leveldb = {
        avatar = {
          seat = {
            info = {
              [tostring(seatid)] = {status = "used"}
            }
          }
        }
      }
    })
    return ErrorCode.OK
  end,
  avatar_skin_buy = function(self, author_uin, modelid, cfg, skin)
    local CostType = cfg.CostType
    if CostType and 0 < CostType then
      if CostType == 1 then
        local ItemID = cfg.ItemID
        local num = self:item_num(ItemID)
        if num < cfg.Num then
          local diff = cfg.Num - num
          local minicoin = diff * cfg.ExchangeRate
          self:item_rm(ItemID, num)
          self:minicoin_rm(minicoin)
        else
          self:item_rm(ItemID, cfg.Num)
        end
      elseif CostType == 2 then
        self:minicoin_rm(cfg.Num)
      elseif CostType == 3 then
        self:item_rm(cfg.ItemID, cfg.Num)
      elseif CostType == 4 then
        self:minibean_rm(cfg.Num)
      elseif CostType == 5 then
        local ItemID = cfg.ItemID
        local num = self:item_num(ItemID)
        if num < cfg.Num then
          local diff = cfg.Num - num
          local minibean = diff * cfg.ExchangeRate
          self:item_rm(ItemID, num)
          self:minibean_rm(minibean)
        else
          self:item_rm(ItemID, cfg.Num)
        end
      else
        if CostType == 8 then
          self:adpoint_rm(cfg.Num)
        else
        end
      end
    end
    return ErrorCode.OK, cfg
  end,
  set_avatar_count = function(self, count)
    if count < 0 then
      return ErrorCode.FAILED
    end
    self:merge({
      leveldb = {
        avatar = {avatarcount = count}
      }
    })
    return ErrorCode.OK
  end,
  add_avatar_count = function(self, addcount)
    if addcount < 0 then
      return ErrorCode.FAILED
    end
    local leveldb = self.leveldb
    local count = leveldb.avatar and leveldb.avatar.avatarcount or 0
    self:merge({
      leveldb = {
        avatar = {
          avatarcount = count + addcount
        }
      }
    })
    return ErrorCode.OK
  end,
  avatar_wish_list = function(self)
    local leveldb = self.leveldb
    return leveldb and leveldb.avatar and leveldb.avatar.wish or {}
  end,
  avatar_wish_add = function(self, id)
    local leveldb = self.leveldb
    local list = leveldb and leveldb.avatar and leveldb.avatar.wish or {}
    self:merge({
      leveldb = {
        avatar = {
          wish = {
            [#list + 1] = id
          }
        }
      }
    })
    return ErrorCode.OK
  end,
  avatar_wish_rm = function(self, id)
    local leveldb = self.leveldb
    local list = leveldb and leveldb.avatar and leveldb.avatar.wish or {}
    for i, v in ipairs(list) do
      if v == id then
        table.remove(list, i)
      end
    end
    self:merge({
      leveldb = {}
    })
    return ErrorCode.OK
  end,
  dev_item_buy = function(self, info, other, order)
    local const = self.const
    if type(order) ~= "table" then
      return ErrorCode.PRECHECK_TYPE_ERROR, "\229\134\133\232\180\173\231\154\132\232\174\162\229\141\149\228\191\161\230\129\175\228\184\141\230\173\163\231\161\174"
    end
    local CostItemID = order.CostItemID
    if type(CostItemID) ~= "number" or CostItemID <= 0 then
      return ErrorCode.PRECHECK_TYPE_ERROR, "\229\134\133\232\180\173\231\154\132\232\174\162\229\141\149\231\154\132\231\177\187\229\158\139\228\184\141\230\173\163\231\161\174"
    end
    if CostItemID ~= const.ITEM_ID_MINI_BEAN and CostItemID ~= const.ITEM_ID_MINI_COIN then
      return ErrorCode.PRECHECK_TYPE_ERROR, "\229\134\133\232\180\173\231\154\132\230\182\136\232\128\151\229\189\147\229\137\141\228\187\133\230\148\175\230\140\129\232\191\183\228\189\160\229\184\129\229\146\140\232\191\183\228\189\160\232\177\134, \229\133\182\228\187\150\233\129\147\229\133\183\228\184\141\230\148\175\230\140\129"
    end
    local CostPrice = order.CostPrice
    if type(CostPrice) ~= "number" or CostPrice <= 0 then
      return ErrorCode.PRECHECK_TYPE_ERROR, "\229\134\133\232\180\173\231\154\132\232\174\162\229\141\149\231\154\132\229\141\149\228\187\183\228\184\141\230\173\163\231\161\174"
    end
    if self:item_enough(CostItemID, CostPrice * info.ItemNum) == false then
      return ErrorCode.PRECHECK_ITEM_NOT_ENOUGH, "\229\156\176\229\155\190\229\134\133\232\180\173,\233\146\177\228\184\141\229\164\159"
    end
    local code = self:item_rm(CostItemID, CostPrice * info.ItemNum)
    if code ~= ErrorCode.OK then
      return code
    end
    return ErrorCode.OK
  end,
  order_moneyback_request = function(self, order)
    if type(order) ~= "table" then
      return ErrorCode.PRECHECK_TYPE_ERROR, "\232\174\162\229\141\149\229\186\148\232\175\165\230\152\175\228\184\128\228\184\170table"
    end
    if type(order.seq) ~= "number" then
      return ErrorCode.PRECHECK_TYPE_ERROR, "\232\174\162\229\141\149\231\154\132\229\186\143\229\143\183\229\186\148\232\175\165\230\152\175\228\184\170number"
    end
    if type(order.ItemID) ~= "number" then
      return ErrorCode.PRECHECK_TYPE_ERROR, "\232\174\162\229\141\149\231\154\132ItemID\229\186\148\232\175\165\230\152\175number"
    end
    if type(order.CreateTime) ~= "number" then
      return ErrorCode.PRECHECK_TYPE_ERROR, "\232\174\162\229\141\149\231\154\132CreateTime\229\186\148\232\175\165\230\152\175number"
    end
    local leveldb = self.leveldb
    leveldb.developer = leveldb.developer or {}
    leveldb.developer.moneyback = leveldb.developer.moneyback or {}
    local num = #leveldb.developer.moneyback
    if 10 <= num then
      return ErrorCode.FAILED, "\233\128\128\229\141\149\232\182\133\232\191\135\228\184\138\233\153\144\228\186\134"
    end
    local key = string.format("%d.%d.%d", order.seq, order.ItemID, order.CreateTime)
    for i = 1, num do
      if leveldb.developer.moneyback[i][1] == key then
        return ErrorCode.OK
      end
    end
    table.insert(leveldb.developer.moneyback, {key, 0})
    self:markdirty("leveldb")
    return ErrorCode.OK
  end,
  order_moneyback_confirm = function(self, order)
    if type(order) ~= "table" then
      return ErrorCode.PRECHECK_TYPE_ERROR, "\232\174\162\229\141\149\229\186\148\232\175\165\230\152\175\228\184\128\228\184\170table"
    end
    if type(order.seq) ~= "number" then
      return ErrorCode.PRECHECK_TYPE_ERROR, "\232\174\162\229\141\149\231\154\132\229\186\143\229\143\183\229\186\148\232\175\165\230\152\175\228\184\170number"
    end
    if type(order.ItemID) ~= "number" then
      return ErrorCode.PRECHECK_TYPE_ERROR, "\232\174\162\229\141\149\231\154\132ItemID\229\186\148\232\175\165\230\152\175number"
    end
    if type(order.CreateTime) ~= "number" then
      return ErrorCode.PRECHECK_TYPE_ERROR, "\232\174\162\229\141\149\231\154\132CreateTime\229\186\148\232\175\165\230\152\175number"
    end
    local leveldb = self.leveldb
    leveldb.developer = leveldb.developer or {}
    leveldb.developer.moneyback = leveldb.developer.moneyback or {}
    local num = #leveldb.developer.moneyback
    local key = string.format("%d.%d.%d", order.seq, order.ItemID, order.CreateTime)
    for i = 1, num do
      if leveldb.developer.moneyback[i][1] == key then
        table.remove(leveldb.developer.moneyback, i)
        break
      end
    end
    self:markdirty("leveldb")
    return ErrorCode.OK
  end,
  order_moneyback_execute = function(self, order)
    if type(order) ~= "table" then
      return ErrorCode.PRECHECK_TYPE_ERROR, "\232\174\162\229\141\149\229\186\148\232\175\165\230\152\175\228\184\128\228\184\170table"
    end
    if type(order.seq) ~= "number" then
      return ErrorCode.PRECHECK_TYPE_ERROR, "\232\174\162\229\141\149\231\154\132\229\186\143\229\143\183\229\186\148\232\175\165\230\152\175\228\184\170number"
    end
    if type(order.ItemID) ~= "number" then
      return ErrorCode.PRECHECK_TYPE_ERROR, "\232\174\162\229\141\149\231\154\132ItemID\229\186\148\232\175\165\230\152\175number"
    end
    if type(order.ItemNum) ~= "number" then
      return ErrorCode.PRECHECK_TYPE_ERROR, "\232\174\162\229\141\149\231\154\132ItemNum\229\186\148\232\175\165\230\152\175number"
    end
    if type(order.CreateTime) ~= "number" then
      return ErrorCode.PRECHECK_TYPE_ERROR, "\232\174\162\229\141\149\231\154\132CreateTime\229\186\148\232\175\165\230\152\175number"
    end
    local leveldb = self.leveldb
    leveldb.developer = leveldb and leveldb.developer
    local moneyback = leveldb.developer and leveldb.developer.moneyback
    if not moneyback then
      return ErrorCode.OK
    end
    local num = #moneyback
    local key = string.format("%d.%d.%d", order.seq, order.ItemID, order.CreateTime)
    for i = 1, num do
      if moneyback[i][1] == key and (moneyback[i][2] or 0) ~= 1 then
        self:item_add(order.ItemID, order.ItemNum)
        moneyback[i][2] = 1
        self:markdirty("leveldb")
        return ErrorCode.OK
      end
    end
    return ErrorCode.OK
  end,
  order_moneyback_flushlist = function(self)
    local list = {}
    local leveldb = self.leveldb
    leveldb.developer = leveldb and leveldb.developer
    local moneyback = leveldb.developer and leveldb.developer.moneyback
    if not moneyback then
      return list
    end
    local num = #moneyback
    local Uin = self.Uin
    for i = 1, num do
      if (moneyback[i][2] or 0) == 1 then
        local key = moneyback[i][1]
        local seq, ItemID, CreateTime = key:match("(%d+)%.(%d+)%.(%d+)")
        table.insert(list, {
          seq = tonumber(seq),
          CreateTime = tonumber(CreateTime),
          CostItemID = tonumber(ItemID),
          BuyerUin = Uin
        })
      end
    end
    return list
  end,
  order_moneyback_clean = function(self, force)
    local leveldb = self.leveldb
    leveldb.developer = leveldb and leveldb.developer
    local moneyback = leveldb.developer and leveldb.developer.moneyback
    if not moneyback then
      return ErrorCode.OK
    end
    local num = #moneyback
    if num <= 0 then
      return ErrorCode.OK
    end
    for i = num, 1 do
      if force and force == true or (moneyback[i][2] or 0) == 1 then
        table.remove(moneyback, i)
      end
    end
    self:markdirty("leveldb")
    return ErrorCode.OK
  end,
  order_moneyback_remove = function(self, key)
    if type(key) ~= "string" then
      return ErrorCode.PRECHECK_TYPE_ERROR
    end
    local leveldb = self.leveldb
    leveldb.developer = leveldb and leveldb.developer
    local moneyback = leveldb.developer and leveldb.developer.moneyback
    if not moneyback then
      return ErrorCode.OK
    end
    local num = #moneyback
    if num <= 0 then
      return ErrorCode.OK
    end
    for i = num, 1 do
      if moneyback[i][1] == key then
        table.remove(moneyback, i)
      end
    end
    self:markdirty("leveldb")
    return ErrorCode.OK
  end,
  order_drawout_execute = function(self, order)
    if type(order) ~= "table" then
      return ErrorCode.PRECHECK_TYPE_ERROR, "\232\174\162\229\141\149\229\186\148\232\175\165\230\152\175\228\184\128\228\184\170table"
    end
    if type(order.seq) ~= "number" and type(order.seq) ~= "string" then
      return ErrorCode.PRECHECK_TYPE_ERROR, "\232\174\162\229\141\149\231\154\132\229\186\143\229\143\183\229\186\148\232\175\165\230\152\175\228\184\170number or string"
    end
    if type(order.ItemID) ~= "number" then
      return ErrorCode.PRECHECK_TYPE_ERROR, "\232\174\162\229\141\149\231\154\132ItemID\229\186\148\232\175\165\230\152\175number"
    end
    if type(order.ItemNum) ~= "number" then
      return ErrorCode.PRECHECK_TYPE_ERROR, "\232\174\162\229\141\149\231\154\132ItemNum\229\186\148\232\175\165\230\152\175number"
    end
    local const = self.const
    local leveldb = self.leveldb
    leveldb.developer = leveldb.developer or {}
    leveldb.developer.drawout = leveldb.developer.drawout or {}
    local drawout = leveldb.developer.drawout
    if order.ItemID == const.ITEM_ID_MINI_COIN then
      drawout.minicoin = drawout.minicoin or {}
      for i, v in ipairs(drawout.minicoin) do
        if v == order.seq then
          return ErrorCode.OK
        end
      end
      self:item_add(order.ItemID, order.ItemNum)
      table.insert(drawout.minicoin, order.seq)
    elseif order.ItemID == const.ITEM_ID_MINI_BEAN then
      drawout.minibean = drawout.minibean or {}
      for i, v in ipairs(drawout.minibean) do
        if v == order.seq then
          return ErrorCode.OK
        end
      end
      self:item_add(order.ItemID, order.ItemNum)
      table.insert(drawout.minibean, order.seq)
    else
      return ErrorCode.FAILED
    end
    self:markdirty("leveldb")
    return ErrorCode.OK
  end,
  order_drawout_confirm = function(self, order)
    if type(order) ~= "table" then
      return ErrorCode.PRECHECK_TYPE_ERROR, "\232\174\162\229\141\149\229\186\148\232\175\165\230\152\175\228\184\128\228\184\170table"
    end
    if type(order.seq) ~= "number" then
      return ErrorCode.PRECHECK_TYPE_ERROR, "\232\174\162\229\141\149\231\154\132\229\186\143\229\143\183\229\186\148\232\175\165\230\152\175\228\184\170number"
    end
    if type(order.ItemID) ~= "number" then
      return ErrorCode.PRECHECK_TYPE_ERROR, "\232\174\162\229\141\149\231\154\132ItemID\229\186\148\232\175\165\230\152\175number"
    end
    local const = self.const
    local leveldb = self.leveldb
    leveldb.developer = leveldb.developer or {}
    leveldb.developer.drawout = leveldb.developer.drawout or {}
    local drawout = leveldb.developer.drawout
    if order.ItemID == const.ITEM_ID_MINI_COIN then
      drawout.minicoin = drawout.minicoin or {}
      for i, v in ipairs(drawout.minicoin) do
        if v == order.seq then
          table.remove(drawout.minicoin, i)
          break
        end
      end
    elseif order.ItemID == const.ITEM_ID_MINI_BEAN then
      drawout.minibean = drawout.minibean or {}
      for i, v in ipairs(drawout.minibean) do
        if v == order.seq then
          table.remove(drawout.minibean, i)
          break
        end
      end
    else
      return ErrorCode.FAILED
    end
    self:markdirty("leveldb")
    return ErrorCode.OK
  end,
  order_drawout_clean = function(self)
    local const = self.const
    local leveldb = self.leveldb
    if leveldb.developer and leveldb.developer.drawout then
      local drawout = leveldb.developer.drawout
      if drawout.minicoin then
        drawout.minicoin = {}
      end
      if drawout.minibean then
        drawout.minibean = {}
      end
      self:markdirty("leveldb")
    end
    return ErrorCode.OK
  end,
  order_drawout_flushlist = function(self)
    local list = {}
    local leveldb = self.leveldb
    leveldb.developer = leveldb and leveldb.developer
    local drawout = leveldb.developer and leveldb.developer.drawout
    if not drawout then
      return list
    end
    if drawout.minicoin then
      for i, v in ipairs(drawout.minicoin) do
        table.insert(list, v)
      end
    end
    if drawout.minibean then
      for i, v in ipairs(drawout.minibean) do
        table.insert(list, v)
      end
    end
    return list
  end,
  chest_open = function(self, index)
    local now = self.now
    local const = self.const
    local Chest = self.Chest
    local online_def = self.online_def
    local WaterDef = online_def.WaterDef
    local ChestDef = online_def.ChestDef
    local ChestTreeDef = online_def.ChestTreeDef
    local ChestTreeInfo = Chest.ChestTreeInfo
    local ChestInfo = ChestTreeInfo.ChestInfo
    local ChestNum = ChestTreeInfo.ChestNum
    local istable = self.istable
    local theone = istable and ChestInfo[index + 1] or ChestInfo[index]
    local chestcfg = ChestDef[theone.Type]
    local WaterLevel = ChestTreeInfo.WaterLevel
    local water_cfg = WaterDef[WaterLevel]
    local TimeRate = water_cfg.TimeRate
    local leveldb = self.leveldb
    local GoldChestNum = ChestTreeDef[ChestTreeInfo.Level].GoldChestNum
    local mianfei = true
    for i = GoldChestNum + (istable and 1 or 0), istable and ChestNum or ChestNum - 1 do
      if ChestInfo[i].Status == const.CHEST_STATUS_TIME then
        mianfei = false
        break
      end
    end
    if not mianfei then
      self:minibean_rm(chestcfg.OpenCost)
    end
    local Time = math.floor(chestcfg.GrowTime * (TimeRate / 100)) + now
    local Viping = leveldb.Viping or false
    if Viping then
      Time = math.floor(chestcfg.GrowTime * (TimeRate / 100) * 0.9) + now
    end
    self:merge({
      Chest = {
        ChestTreeInfo = {
          ChestInfo = {
            [index + 1] = {
              Status = const.CHEST_STATUS_TIME,
              Time = Time
            }
          }
        }
      }
    })
    return ErrorCode.OK
  end,
  chest_speedup = function(self, index, seed, list, ftype, logParams)
    local now = self.now
    self:randomseed(seed)
    local const = self.const
    local Chest = self.Chest
    local ChestTreeInfo = Chest.ChestTreeInfo
    local ChestInfo = ChestTreeInfo.ChestInfo
    local ChestNum = ChestTreeInfo.ChestNum
    local online_def = self.online_def
    local ChestDef = online_def.ChestDef
    local istable = self.istable
    local theone = istable and ChestInfo[index + 1] or ChestInfo[index]
    local chestcfg = ChestDef[theone.Type]
    local TimeLeft = theone.Time - now
    local MiniBeanCost = chestcfg.SpeedCost * math.ceil(TimeLeft / 600)
    self:logput("chesttype", theone.Type)
    self:minibean_rm(MiniBeanCost)
    if list then
      self:chest_lot(theone.Type)
    else
      list = self:chest_lot(theone.Type)
    end
    for i, v in ipairs(list) do
      self:item_add(v.ItemID, v.ItemNum)
    end
    local ftype = ftype or self:random_chest_type()
    self:merge({
      Chest = {
        ChestTreeInfo = {
          ChestInfo = {
            [index + 1] = {
              Time = 0,
              Status = const.CHEST_STATUS_INIT,
              Type = ftype
            }
          }
        }
      }
    })
    self:ctxput("chest.lot", {ItemList = list, Type = ftype})
    return ErrorCode.OK, seed, list, ftype
  end,
  chest_lot_one = function(self, index, seed, list)
    local now = self.now
    self:randomseed(seed)
    local const = self.const
    local online_def = self.online_def
    local ChestDef = online_def.ChestDef
    local Chest = self.Chest
    local ChestTreeInfo = Chest.ChestTreeInfo
    local ChestInfo = ChestTreeInfo.ChestInfo
    local ChestNum = ChestTreeInfo.ChestNum
    local istable = self.istable
    local theone = istable and ChestInfo[index + 1] or ChestInfo[index]
    self:logput("chesttype", theone.Type)
    if list then
      self:chest_lot(theone.Type)
    else
      list = self:chest_lot(theone.Type)
    end
    for i, v in ipairs(list) do
      self:item_add(v.ItemID, v.ItemNum)
    end
    local oplog = {
      ticket = 0,
      diff = 0,
      diff_free = 0
    }
    if theone.Type == const.CHEST_TYPE_GOLDEN then
      if 0 < self:item_num(10011) then
        oplog.ticket = 1
        self:item_rm(10011, 1)
      else
        local chestcfg = ChestDef[theone.Type]
        local code, diff, diff_free = self:minibean_rm(chestcfg.OpenCost)
        if code == ErrorCode.OK then
          oplog.diff = diff
          oplog.diff_free = diff_free
        end
      end
    else
      self:merge({
        Chest = {
          ChestTreeInfo = {
            ChestInfo = {
              [index + 1] = {
                Time = 0,
                Status = const.CHEST_STATUS_INIT,
                Type = self:random_chest_type()
              }
            }
          }
        }
      })
    end
    self:ctxput("chest.lot", {
      ItemList = list,
      Type = theone.Type
    })
    return ErrorCode.OK, seed, list, oplog
  end,
  chest_lot_ten = function(self, seed, list)
    self:randomseed(seed)
    local const = self.const
    local online_def = self.online_def
    local ChestDef = online_def.ChestDef
    local Type = const.CHEST_TYPE_GOLDEN_TEN
    local chestcfg = ChestDef[Type]
    self:logput("chesttype", Type)
    self:minibean_rm(chestcfg.OpenCost)
    if list then
      self:chest_lot(Type)
    else
      list = self:chest_lot(Type)
    end
    for i, v in ipairs(list) do
      self:item_add(v.ItemID, v.ItemNum)
    end
    self:ctxput("chest.lot", {ItemList = list, Type = Type})
    return ErrorCode.OK, seed, list
  end,
  chest_update = function(self, seed)
    self:debug("chest_update seed = ", seed)
    self:randomseed(seed)
    local now = self.now
    local Chest = self.Chest
    local const = self.const
    local ChestTreeInfo = Chest.ChestTreeInfo
    if ChestTreeInfo.ChestNum == 0 then
      self:chest_init()
    end
    self:randomseed(seed)
    self:chest_update_water()
    self:randomseed(seed)
    self:chest_update_tree()
    self:randomseed(seed)
    self:chest_update_baoxiang()
    self:randomseed(seed)
    self:chest_update_trader()
    local LastEffectWaterLevel = ChestTreeInfo.LastEffectWaterLevel
    if LastEffectWaterLevel ~= ChestTreeInfo.WaterLevel then
      local istable = self.istable
      local online_def = self.online_def
      local WaterDef = online_def.WaterDef
      local ChestInfo = ChestTreeInfo.ChestInfo
      local lastcfg = WaterDef[LastEffectWaterLevel]
      local cfg = WaterDef[ChestTreeInfo.WaterLevel]
      if lastcfg then
        local ChestNum = ChestTreeInfo.ChestNum
        for i = 1, ChestNum do
          local info = ChestInfo[istable and i or i - 1]
          if info.Status == const.CHEST_STATUS_TIME then
            local iLeft = info.Time - now
            if 0 < iLeft then
              iLeft = math.floor(iLeft / (lastcfg.TimeRate / 100))
              iLeft = math.floor(iLeft * cfg.TimeRate / 100)
              self:merge({
                Chest = {
                  ChestTreeInfo = {
                    ChestInfo = {
                      [i] = {
                        Time = now + iLeft
                      }
                    }
                  }
                }
              })
            end
          end
        end
        self:merge({
          Chest = {
            ChestTreeInfo = {
              LastEffectWaterLevel = ChestTreeInfo.WaterLevel
            }
          }
        })
      end
    end
    return ErrorCode.OK, seed
  end,
  chest_lingqu_baoxiang = function(self)
    local HomeLevelLoveDef = self:get_homelevellovedef()
    local id = self.leveldb.chest.baoxiang.id
    local def = HomeLevelLoveDef.ID2Def[id]
    local Type = def.Type
    local Level = def.Level
    local JiangLiID = def.InvolvedID
    if Type == 0 then
      self:item_add(JiangLiID, 1)
    elseif Type == 1 then
      local ItemUnlockDef = self:get_itemunlockdef()
      local FlagPos = ItemUnlockDef.itemid2flagpos[JiangLiID]
      self:flagpos_set(FlagPos)
    elseif Type == 2 then
      self:gm_role_upgrade(JiangLiID)
    elseif Type == 3 then
      self:skin_add(JiangLiID, 3)
    else
      if Type == 4 then
        self:rider_add(JiangLiID, Level)
      else
      end
    end
    self:merge({
      leveldb = {
        chest = {
          baoxiang = {
            status = "yilingqu",
            tick = 0,
            history = {
              [tostring(id)] = "ok"
            }
          }
        }
      }
    })
    self:chest_update_baoxiang()
    return ErrorCode.OK
  end,
  chest_bonus = function(self, list)
    local HomeAwardDef = self.HomeAwardDef and self.HomeAwardDef[1]
    if not list then
      list = {}
      local idx = 0
      while true do
        idx = idx + 1
        local ItemID = HomeAwardDef["ItemID" .. idx]
        local ItemNum = HomeAwardDef["ItemNum" .. idx]
        if ItemID and ItemID then
          table.insert(list, {ItemID, ItemNum})
        else
          break
        end
      end
    end
    for i, v in ipairs(list) do
      self:item_add(v[1], v[2])
    end
    self:merge({
      leveldb = {
        chest = {bonus_status = "yilingqu"}
      }
    })
    if self.isclient then
      self:ctxclear("chest.bonus")
      self:ctxput("chest.bonus", list)
    end
    return ErrorCode.OK, list
  end,
  check_chest_bonus = function(self)
    local leveldb = self.leveldb
    return leveldb and leveldb.chest and leveldb.chest.bonus_status and leveldb.chest.bonus_status == "weilingqu" or false
  end,
  water_self = function(self, seed)
    local now = self.now
    self:randomseed(seed)
    local const = self.const
    local online_def = self.online_def
    local Type = const.WATER_ADD_TYPE_SELF
    local cfg = online_def.WaterAddDef[Type]
    local Chest = self.Chest
    local ChestTreeInfo = Chest.ChestTreeInfo
    local Water = ChestTreeInfo.Water + cfg.WaterAdd
    if Water > cfg.WaterMax then
      Water = cfg.WaterMax
    end
    self:merge({
      Chest = {
        ChestTreeInfo = {Water = Water}
      }
    })
    local action = const.CHEST_TREE_ACTION_WATER_SELF_ADD
    local visitcfg = online_def.VisitDef[action]
    local TreeExp = 0
    local addminibean = 0
    local version = self.Account and self.Account.CltVersion or 0
    if visitcfg.RewardType and type(visitcfg.RewardType) == "number" and version >= visitcfg.RewardType then
      if type(visitcfg.ExpGroup1Min) == "number" and type(visitcfg.ExpGroup1Max) == "number" and type(visitcfg.ExpGroup1Weight) == "number" and type(visitcfg.ExpGroup2Min) == "number" and type(visitcfg.ExpGroup2Max) == "number" and type(visitcfg.ExpGroup2Weight) == "number" and type(visitcfg.ExpGroup3Min) == "number" and type(visitcfg.ExpGroup3Max) == "number" and type(visitcfg.ExpGroup3Weight) == "number" then
        local sum = visitcfg.ExpGroup1Weight + visitcfg.ExpGroup2Weight + visitcfg.ExpGroup3Weight
        local random = self:random(1, sum)
        if random < visitcfg.ExpGroup1Weight then
          TreeExp = self:random(visitcfg.ExpGroup1Min, visitcfg.ExpGroup1Max)
        elseif random < visitcfg.ExpGroup1Weight + visitcfg.ExpGroup2Weight then
          TreeExp = self:random(visitcfg.ExpGroup2Min, visitcfg.ExpGroup2Max)
        else
          TreeExp = self:random(visitcfg.ExpGroup3Min, visitcfg.ExpGroup3Max)
        end
      end
      if 0 < TreeExp then
        self:item_add(const.ITEM_ID_TREE_EXP, TreeExp)
      end
    else
      TreeExp = visitcfg.Exp
      self:item_add(const.ITEM_ID_TREE_EXP, visitcfg.Exp)
    end
    if visitcfg.RewardType and type(visitcfg.RewardType) == "number" and version >= visitcfg.RewardType then
      if type(visitcfg.BeanGroup1Min) == "number" and type(visitcfg.BeanGroup1Max) == "number" and type(visitcfg.BeanGroup1Weight) == "number" and type(visitcfg.BeanGroup2Min) == "number" and type(visitcfg.BeanGroup2Max) == "number" and type(visitcfg.BeanGroup2Weight) == "number" and type(visitcfg.BeanGroup3Min) == "number" and type(visitcfg.BeanGroup3Max) == "number" and type(visitcfg.BeanGroup3Weight) == "number" then
        local sum = visitcfg.BeanGroup1Weight + visitcfg.BeanGroup2Weight + visitcfg.BeanGroup3Weight
        local random = self:random(1, sum)
        if random < visitcfg.BeanGroup1Weight then
          addminibean = self:random(visitcfg.BeanGroup1Min, visitcfg.BeanGroup1Max)
        elseif random < visitcfg.BeanGroup1Weight + visitcfg.BeanGroup2Weight then
          addminibean = self:random(visitcfg.BeanGroup2Min, visitcfg.BeanGroup2Max)
        else
          addminibean = self:random(visitcfg.BeanGroup3Min, visitcfg.BeanGroup3Max)
        end
      end
      if 0 < addminibean then
        self:minibean_add(addminibean)
      end
    elseif 0 < visitcfg.MiniBeanProb and 0 < visitcfg.MiniBean then
      local random = self:random(1, 100)
      if random <= visitcfg.MiniBeanProb then
        addminibean = visitcfg.MiniBean
        self:minibean_add(addminibean)
      end
    end
    local today = self.today
    today:set("water.self.count", (today:get("water.self.count") or 0) + 1)
    self:chest_update(seed)
    return ErrorCode.OK, seed, {TreeExp = TreeExp, AddMinibean = addminibean}
  end,
  water_other = function(self, seed)
    local now = self.now
    local const = self.const
    local online_def = self.online_def
    local Type = const.WATER_ADD_TYPE_OTHER
    local cfg = online_def.WaterAddDef[Type]
    local action = const.CHEST_TREE_ACTION_WATER_OTHER_ADD
    local visitcfg = online_def.VisitDef[action]
    local TreeExp = 0
    local addminibean = 0
    local version = self.Account and self.Account.CltVersion or 0
    if visitcfg.RewardType and type(visitcfg.RewardType) == "number" and version >= visitcfg.RewardType then
      if type(visitcfg.ExpGroup1Min) == "number" and type(visitcfg.ExpGroup1Max) == "number" and type(visitcfg.ExpGroup1Weight) == "number" and type(visitcfg.ExpGroup2Min) == "number" and type(visitcfg.ExpGroup2Max) == "number" and type(visitcfg.ExpGroup2Weight) == "number" and type(visitcfg.ExpGroup3Min) == "number" and type(visitcfg.ExpGroup3Max) == "number" and type(visitcfg.ExpGroup3Weight) == "number" then
        local sum = visitcfg.ExpGroup1Weight + visitcfg.ExpGroup2Weight + visitcfg.ExpGroup3Weight
        local random = self:random(1, sum)
        if random < visitcfg.ExpGroup1Weight then
          TreeExp = self:random(visitcfg.ExpGroup1Min, visitcfg.ExpGroup1Max)
        elseif random < visitcfg.ExpGroup1Weight + visitcfg.ExpGroup2Weight then
          TreeExp = self:random(visitcfg.ExpGroup2Min, visitcfg.ExpGroup2Max)
        else
          TreeExp = self:random(visitcfg.ExpGroup3Min, visitcfg.ExpGroup3Max)
        end
      end
      if 0 < TreeExp then
        self:item_add(const.ITEM_ID_TREE_EXP, TreeExp)
      end
    else
      TreeExp = visitcfg.Exp
      self:item_add(const.ITEM_ID_TREE_EXP, visitcfg.Exp)
    end
    if visitcfg.RewardType and type(visitcfg.RewardType) == "number" and version >= visitcfg.RewardType then
      if type(visitcfg.BeanGroup1Min) == "number" and type(visitcfg.BeanGroup1Max) == "number" and type(visitcfg.BeanGroup1Weight) == "number" and type(visitcfg.BeanGroup2Min) == "number" and type(visitcfg.BeanGroup2Max) == "number" and type(visitcfg.BeanGroup2Weight) == "number" and type(visitcfg.BeanGroup3Min) == "number" and type(visitcfg.BeanGroup3Max) == "number" and type(visitcfg.BeanGroup3Weight) == "number" then
        local sum = visitcfg.BeanGroup1Weight + visitcfg.BeanGroup2Weight + visitcfg.BeanGroup3Weight
        local random = self:random(1, sum)
        if random < visitcfg.BeanGroup1Weight then
          addminibean = self:random(visitcfg.BeanGroup1Min, visitcfg.BeanGroup1Max)
        elseif random < visitcfg.BeanGroup1Weight + visitcfg.BeanGroup2Weight then
          addminibean = self:random(visitcfg.BeanGroup2Min, visitcfg.BeanGroup2Max)
        else
          addminibean = self:random(visitcfg.BeanGroup3Min, visitcfg.BeanGroup3Max)
        end
      end
      if 0 < addminibean then
        self:minibean_add(addminibean)
      end
    elseif 0 < visitcfg.MiniBeanProb and 0 < visitcfg.MiniBean then
      local random = self:random(1, 100)
      if random <= visitcfg.MiniBeanProb then
        addminibean = visitcfg.MiniBean
        self:minibean_add(addminibean)
      end
    end
    local today = self.today
    today:set("water.other.count", (today:get("water.other.count") or 0) + 1)
    self:chest_update(seed)
    return ErrorCode.OK, seed, {TreeExp = TreeExp, AddMinibean = addminibean}
  end,
  bug_other = function(self, seed)
    local now = self.now
    local const = self.const
    local online_def = self.online_def
    local Type = const.WATER_ADD_TYPE_BUG
    local cfg = online_def.WaterAddDef[Type]
    local action = const.CHEST_TREE_ACTION_BUG
    local visitcfg = online_def.VisitDef[action]
    local TreeExp = 0
    local addminibean = 0
    local version = self.Account and self.Account.CltVersion or 0
    if visitcfg.RewardType and type(visitcfg.RewardType) == "number" and version >= visitcfg.RewardType then
      if type(visitcfg.ExpGroup1Min) == "number" and type(visitcfg.ExpGroup1Max) == "number" and type(visitcfg.ExpGroup1Weight) == "number" and type(visitcfg.ExpGroup2Min) == "number" and type(visitcfg.ExpGroup2Max) == "number" and type(visitcfg.ExpGroup2Weight) == "number" and type(visitcfg.ExpGroup3Min) == "number" and type(visitcfg.ExpGroup3Max) == "number" and type(visitcfg.ExpGroup3Weight) == "number" then
        local sum = visitcfg.ExpGroup1Weight + visitcfg.ExpGroup2Weight + visitcfg.ExpGroup3Weight
        local random = self:random(1, sum)
        if random < visitcfg.ExpGroup1Weight then
          TreeExp = self:random(visitcfg.ExpGroup1Min, visitcfg.ExpGroup1Max)
        elseif random < visitcfg.ExpGroup1Weight + visitcfg.ExpGroup2Weight then
          TreeExp = self:random(visitcfg.ExpGroup2Min, visitcfg.ExpGroup2Max)
        else
          TreeExp = self:random(visitcfg.ExpGroup3Min, visitcfg.ExpGroup3Max)
        end
      end
      if 0 < TreeExp then
        self:item_add(const.ITEM_ID_TREE_EXP, TreeExp)
      end
    else
      TreeExp = visitcfg.Exp
      self:item_add(const.ITEM_ID_TREE_EXP, visitcfg.Exp)
    end
    if visitcfg.RewardType and type(visitcfg.RewardType) == "number" and version >= visitcfg.RewardType then
      if type(visitcfg.BeanGroup1Min) == "number" and type(visitcfg.BeanGroup1Max) == "number" and type(visitcfg.BeanGroup1Weight) == "number" and type(visitcfg.BeanGroup2Min) == "number" and type(visitcfg.BeanGroup2Max) == "number" and type(visitcfg.BeanGroup2Weight) == "number" and type(visitcfg.BeanGroup3Min) == "number" and type(visitcfg.BeanGroup3Max) == "number" and type(visitcfg.BeanGroup3Weight) == "number" then
        local sum = visitcfg.BeanGroup1Weight + visitcfg.BeanGroup2Weight + visitcfg.BeanGroup3Weight
        local random = self:random(1, sum)
        if random < visitcfg.BeanGroup1Weight then
          addminibean = self:random(visitcfg.BeanGroup1Min, visitcfg.BeanGroup1Max)
        elseif random < visitcfg.BeanGroup1Weight + visitcfg.BeanGroup2Weight then
          addminibean = self:random(visitcfg.BeanGroup2Min, visitcfg.BeanGroup2Max)
        else
          addminibean = self:random(visitcfg.BeanGroup3Min, visitcfg.BeanGroup3Max)
        end
      end
      if 0 < addminibean then
        self:minibean_add(addminibean)
      end
    elseif 0 < visitcfg.MiniBeanProb and 0 < visitcfg.MiniBean then
      local random = self:random(1, 100)
      if random <= visitcfg.MiniBeanProb then
        addminibean = visitcfg.MiniBean
        self:minibean_add(addminibean)
      end
    end
    local today = self.today
    today:set("bug.other.count", (today:get("bug.other.count") or 0) + 1)
    self:chest_update(seed)
    return ErrorCode.OK, seed, {TreeExp = TreeExp, AddMinibean = addminibean}
  end,
  water_by_other = function(self, visitor)
    local const = self.const
    local online_def = self.online_def
    local WaterAddDef = online_def.WaterAddDef
    local cfg = WaterAddDef[const.WATER_ADD_TYPE_OTHER]
    local Chest = self.Chest
    local ChestTreeInfo = Chest.ChestTreeInfo
    local Water = ChestTreeInfo.Water + cfg.WaterAdd
    if Water > cfg.WaterMax then
      Water = cfg.WaterMax
    end
    self:merge({
      Chest = {
        ChestTreeInfo = {Water = Water}
      }
    })
    local action = const.CHEST_TREE_ACTION_WATER_OTHER_ADD
    self:visit_log_add(visitor, action)
    return ErrorCode.OK
  end,
  bug_by_other = function(self, visitor)
    local const = self.const
    local online_def = self.online_def
    local WaterAddDef = online_def.WaterAddDef
    local cfg = WaterAddDef[const.WATER_ADD_TYPE_BUG]
    local Chest = self.Chest
    local ChestTreeInfo = Chest.ChestTreeInfo
    local Water = ChestTreeInfo.Water + cfg.WaterAdd
    if Water > cfg.WaterMax then
      Water = cfg.WaterMax
    end
    self:merge({
      Chest = {
        ChestTreeInfo = {Water = Water}
      }
    })
    local action = const.CHEST_TREE_ACTION_BUG
    self:visit_log_add(visitor, action)
    return ErrorCode.OK
  end,
  buddy_add = function(self, Uin, info)
    local Buddy = self.Buddy
    local BuddyList = Buddy.BuddyList
    local BuddyNum = BuddyList.BuddyNum
    local BuddyInfos = BuddyList.BuddyInfos
    local istable = self.istable
    if not istable then
      self:resetdata(BuddyInfos[BuddyNum])
    end
    self:merge({
      Buddy = {
        BuddyList = {
          BuddyNum = BuddyNum + 1,
          BuddyInfos = {
            [BuddyNum + 1] = info
          }
        }
      }
    })
    return ErrorCode.OK, info
  end,
  buddy_rm = function(self, Uin)
    local Buddy = self.Buddy
    local BuddyList = Buddy.BuddyList
    local BuddyNum = BuddyList.BuddyNum
    local BuddyInfos = BuddyList.BuddyInfos
    local istable = self.istable
    for i = istable and 1 or 0, istable and BuddyNum or BuddyNum - 1 do
      if BuddyInfos[i].Uin == Uin then
        if istable then
          self:merge({
            Buddy = {
              BuddyList = {
                BuddyNum = BuddyNum - 1
              }
            }
          })
          table.remove(BuddyInfos, i)
          break
        end
        self:merge({
          Buddy = {
            BuddyList = {
              BuddyNum = BuddyNum - 1
            }
          }
        })
        for j = i, BuddyNum - 2 do
          local a = BuddyInfos[j]
          local b = BuddyInfos[j + 1]
          self:fill(a, b)
        end
        self:resetdata(BuddyInfos[BuddyNum - 1])
        break
      end
    end
    return ErrorCode.OK
  end,
  fans_add = function(self, Fans)
    local Buddy = self.Buddy
    local FansNum = Buddy.FansNum
    self:merge({
      Buddy = {
        FansNum = FansNum + 1
      }
    })
    return ErrorCode.OK
  end,
  fans_rm = function(self, Uin)
    local Buddy = self.Buddy
    local FansNum = Buddy.FansNum
    self:merge({
      Buddy = {
        FansNum = FansNum - 1
      }
    })
    return ErrorCode.OK
  end,
  update_rider = function(self)
    local Account = self.Account
    local leveldb = self.leveldb
    local istable = self.istable
    local BillDataSvr = Account.BillDataSvr
    local RoleSkinNum = BillDataSvr.RoleSkinNum
    local RoleSkinInfo = BillDataSvr.RoleSkinInfo
    for i = istable and 1 or 0, istable and RoleSkinNum or RoleSkinNum - 1 do
      if RoleSkinInfo[i].ExpireTime == -1 or RoleSkinInfo[i].ExpireTime > self.now then
        self:skin_unlock_rider(RoleSkinInfo[i].SkinID)
      else
        self:skin_rm_rider(RoleSkinInfo[i].SkinID)
      end
      i = i + 1
    end
    local exRoleSkinInfo = leveldb.RoleSkinInfo
    if exRoleSkinInfo then
      for key, value in pairs(exRoleSkinInfo) do
        if value.ExpireTime == -1 or value.ExpireTime > self.now then
          self:skin_unlock_rider(value.SkinID)
        else
          self:skin_rm_rider(value.SkinID)
        end
      end
    end
    return ErrorCode.OK
  end,
  skin_rm_rider = function(self, skinid)
    local account_def = self.account_def
    local SkinCostDef = account_def.SkinCostDef
    local skin_cfg = skinid and SkinCostDef and SkinCostDef[skinid] and SkinCostDef[skinid][3]
    if skin_cfg and skin_cfg.ClearType and (1 == skin_cfg.ClearType or 3 == skin_cfg.ClearType) then
      self:error("skin_rm_rider skin_cfg.ClearType:", skin_cfg.ClearType)
      local PreUnLockSkin = skin_cfg.PreUnLockSkin
      if PreUnLockSkin then
        self:rider_rm(PreUnLockSkin)
      end
    end
    return ErrorCode.OK
  end,
  update = function(self, cltinfo, svrinfo)
    local Account = self.Account
    local leveldb = self.leveldb
    local last_loginday_count = leveldb and leveldb.loginday_count or 0
    if not svrinfo then
      print("svrinfo == null")
      MiniLog(gDebugTraceback())
    end
    if not self:IsSameDay(Account.LastLoginTime, self.now) then
      self:merge({
        leveldb = {
          loginday_count = last_loginday_count + 1
        }
      })
    end
    self:merge({
      Account = {
        Longitude = type(cltinfo.Longitude) == "number" and cltinfo.Longitude or 0,
        Latitude = type(cltinfo.Latitude) == "number" and cltinfo.Latitude or 0,
        CltVersion = cltinfo.CltVersion,
        CltType = cltinfo.CltType,
        LastLoginTime = svrinfo and svrinfo.LastLoginTime or 0,
        LastLoginIP = svrinfo and svrinfo.LastLoginIP or 0
      }
    })
    local RoleInfo = Account.RoleInfo
    if cltinfo.RoleInfo then
      if self:tostring(RoleInfo.NickName) == "" and cltinfo.RoleInfo.NickName then
        self:merge({
          Account = {
            RoleInfo = {
              NickName = cltinfo.RoleInfo.NickName
            }
          }
        })
        svrinfo.RoleInfo = svrinfo.RoleInfo or {}
        if svrinfo.RoleInfo.NickName == "" then
          svrinfo.RoleInfo.NickName = cltinfo.RoleInfo.NickName
        end
      end
      if RoleInfo.Model == 0 and cltinfo.RoleInfo.Model then
        self:merge({
          Account = {
            RoleInfo = {
              Model = cltinfo.RoleInfo.Model
            }
          }
        })
      end
    end
    local RoleSkinID = leveldb.RoleSkinID or RoleInfo.SkinID or 0
    if RoleSkinID ~= 0 and not self:skin_has(RoleSkinID) then
      self:merge({
        Account = {
          RoleInfo = {SkinID = 0}
        }
      })
      self:merge({
        leveldb = {RoleSkinID = 0, RoleSkinIDTime = 0}
      })
    end
    if cltinfo.extra then
      self:merge({
        leveldb = {
          extra = cltinfo.extra
        }
      })
    end
    if type(svrinfo.avatar) == "table" then
      self:merge({
        leveldb = {
          avatar = svrinfo.avatar
        }
      })
    end
    if svrinfo and svrinfo.RoleInfo and svrinfo.RoleInfo.NickName and svrinfo.RoleInfo.NickName ~= "" then
      local NickName = self:tostring(RoleInfo.NickName)
      if NickName ~= svrinfo.RoleInfo.NickName then
        self:merge({
          Account = {
            RoleInfo = {
              NickName = svrinfo.RoleInfo.NickName
            }
          }
        })
      end
    end
    self:idcard_update_age()
    self:avatar_seat_init()
    self:update_rider()
    if type(cltinfo.birthday) == "table" then
      self:merge({
        leveldb = {
          encrypt = {
            person = cltinfo.birthday
          }
        }
      })
    end
    return ErrorCode.OK, svrinfo
  end,
  question_set = function(self, idx, key, value)
    local leveldb = self.leveldb
    local question = leveldb and leveldb.encrypt and leveldb.encrypt.question or {}
    for i = 1, 2 do
      question[i] = question[i] or {}
    end
    self:merge({
      leveldb = {
        encrypt = {
          question = {
            [idx] = {key, value}
          }
        },
        latest_device_rec_dirty = 0
      }
    })
    return ErrorCode.OK
  end,
  auth_set = function(self, list)
    for i, v in ipairs(list) do
      if v[1] ~= 0 then
        self:question_set(unpack(v))
      end
    end
    for i, v in ipairs(list) do
      if v[1] == 0 then
        self:passwd(v[2])
      end
    end
    return ErrorCode.OK
  end,
  set_noviceGuideFlag = function(self, val)
    local leveldb = self.leveldb
    leveldb.noviceGuideFlag = val
    self:markdirty("leveldb")
    return ErrorCode.OK
  end,
  get_noviceGuideFlag = function(self, val)
    return self.leveldb.noviceGuideFlag
  end,
  personal_show_seat_is_valid = function(self, seat)
    local leveldb = self.leveldb
    local personalShowSeats = leveldb.personalShowSeats
    if type(leveldb.personalShowSeats) ~= "table" or #leveldb.personalShowSeats < 1 then
      self:merge({
        leveldb = {
          personalShowSeats = {
            [1] = {type = 0, infoid = 0}
          }
        }
      })
      leveldb = self.leveldb
      personalShowSeats = leveldb.personalShowSeats
    end
    return personalShowSeats[seat] ~= nil
  end,
  personal_show_buy_seat = function(self, seat)
    local leveldb = self.leveldb
    local personalShowSeats = leveldb.personalShowSeats
    if type(leveldb.personalShowSeats) ~= "table" or #leveldb.personalShowSeats < 1 then
      self:merge({
        leveldb = {
          personalShowSeats = {
            [1] = {type = 0, infoid = 0}
          }
        }
      })
    end
    self:merge({
      leveldb = {
        personalShowSeats = {
          [seat] = {type = 0, infoid = 0}
        }
      }
    })
    return ErrorCode.OK
  end,
  personal_show_set = function(self, seat, type, infos)
    self:merge({
      leveldb = {
        personalShowSeats = {
          [seat] = {type = type, infoid = infos}
        }
      }
    })
    return ErrorCode.OK
  end,
  personal_show_get_all = function(self)
    local leveldb = self.leveldb
    if type(leveldb.personalShowSeats) ~= "table" or #leveldb.personalShowSeats < 1 then
      self:merge({
        leveldb = {
          personalShowSeats = {
            [1] = {type = 0, infoid = 0}
          }
        }
      })
    end
    return self.leveldb.personalShowSeats
  end,
  question_verify = function(self, key, value)
    local leveldb = self.leveldb
    local question = leveldb and leveldb.encrypt and leveldb.encrypt.question
    if not question or not question[1] then
      return ErrorCode.QUESTION_NOT_SET, "\230\178\161\230\156\137\232\174\190\231\189\174\233\151\174\233\162\152\229\146\140\231\173\148\230\161\136"
    end
    local ok = false
    for i, v in ipairs(question) do
      if v[1] and v[2] and v[1] == key and v[2] == value then
        ok = true
        break
      end
    end
    if not ok then
      return ErrorCode.QUESTION_NOT_MATCH, "\231\173\148\230\161\136\233\148\153\232\175\175"
    end
    return ErrorCode.OK, self.baseinfo
  end,
  passwd = function(self, newpasswd, src)
    src = src or "game"
    if not self.isclient and src ~= "login_sdk" then
      self.cluster.loginsdk.notify_passwd_sync({
        busiUserId = self.Uin,
        pwd = newpasswd
      })
    end
    local UinFlag = self.Account.UinFlag
    local const = self.const
    const.UIN_FLAG_BIND = const.UIN_FLAG_BIND or 1
    local bit = self.bit
    local ts = self.now
    self:merge({
      Account = {
        UinFlag = bit.bor(UinFlag, const.UIN_FLAG_BIND),
        PasswdHash = self:gen_key(newpasswd),
        AccountBindTime = ts
      },
      leveldb = {latest_device_rec_dirty = 0}
    })
    return ErrorCode.OK, ts
  end,
  smscode = function(self, phonenum)
    return ErrorCode.OK
  end,
  verify_phone_code = function(self, phonenum, verify_code, checktype)
    if 1 == checktype then
      self:merge({
        Account = {Phone = phonenum}
      })
      self:merge({
        leveldb = {
          encrypt = {Phone = phonenum}
        }
      })
    elseif 2 == checktype then
      self:merge({
        Account = {Phone = ""}
      })
      self:merge({
        leveldb = {
          encrypt = {Phone = ""}
        }
      })
    end
    return ErrorCode.OK
  end,
  verify_email_code = function(self, email, verify_code, checktype)
    if 1 == checktype then
      self:merge({
        Account = {Email = email}
      })
      self:merge({
        leveldb = {
          encrypt = {Email = email}
        }
      })
    elseif 2 == checktype then
      self:merge({
        Account = {Email = ""}
      })
      self:merge({
        leveldb = {
          encrypt = {Email = ""}
        }
      })
    end
    return ErrorCode.OK
  end,
  emailcode = function(self, email)
    return ErrorCode.OK
  end,
  set_loginsafeverify = function(self, state)
    local leveldb = self.leveldb
    leveldb.isloginsafeverify = state
    self:markdirty("leveldb")
    return ErrorCode.OK
  end,
  online_report = function(self, sec)
    if "number" == type(sec) then
      local leveldb = self.leveldb
      local day_flag = os.date("%Y%m%d", self.now)
      if not leveldb.onlinetime then
        leveldb.onlinetime = {day = day_flag, online = sec}
      elseif leveldb.onlinetime.day == day_flag then
        leveldb.onlinetime.online = leveldb.onlinetime.online + sec
      else
        leveldb.onlinetime.day = day_flag
        leveldb.onlinetime.online = sec
      end
      self:markdirty("leveldb")
      return ErrorCode.OK
    else
      return ErrorCode.PRECHECK_TYPE_ERROR
    end
  end,
  latest_device_rec = function(self, DeviceID, Model)
    local rec_new = {
      DeviceID = DeviceID,
      time = self.now,
      Model = Model
    }
    local leveldb = self.leveldb
    if not leveldb.latest_device_rec then
      leveldb.latest_device_rec = {}
    end
    for k, v in pairs(leveldb.latest_device_rec) do
      if v.DeviceID == DeviceID then
        v.time = self.now
        v.Model = Model
        self:marklocaldirty("leveldb")
        return ErrorCode.OK
      end
    end
    if #leveldb.latest_device_rec > 10 then
      table.remove(leveldb.latest_device_rec, 1)
    end
    leveldb.latest_device_rec_dirty = (leveldb.latest_device_rec_dirty or 0) + 1
    table.insert(leveldb.latest_device_rec, rec_new)
    self:marklocaldirty("leveldb")
    return ErrorCode.OK
  end,
  Add_DeviceID_uploadmap = function(self, DeviceID)
    local uploadmap_sms = {
      DeviceID = DeviceID,
      time = self.now
    }
    local leveldb = self.leveldb
    if not leveldb.uploadmap_sms then
      leveldb.uploadmap_sms = {}
    end
    for k, v in pairs(leveldb.uploadmap_sms) do
      if v.DeviceID == DeviceID then
        v.time = self.now
        self:markdirty("leveldb")
        return ErrorCode.OK
      end
    end
    if #leveldb.uploadmap_sms >= 5 then
      table.remove(leveldb.uploadmap_sms, 1)
    end
    table.insert(leveldb.uploadmap_sms, uploadmap_sms)
    self:markdirty("leveldb")
    return ErrorCode.OK
  end,
  clear_deviceid_uploadmap = function(self)
    local leveldb = self.leveldb
    leveldb.uploadmap_sms = {}
    self:markdirty("leveldb")
    return ErrorCode.OK
  end,
  set_DeviceID = function(self, DeviceID)
    local leveldb = self.leveldb
    leveldb.extra.DeviceID = DeviceID
    self:markdirty("leveldb")
    return ErrorCode.OK
  end,
  set_guest = function(self, flag)
    local leveldb = self.leveldb
    leveldb.guestflag = flag
    self:markdirty("leveldb")
    return ErrorCode.OK
  end,
  bindphone = function(self, phonenum, verify_code)
    self:merge({
      Account = {Phone = phonenum}
    })
    self:merge({
      leveldb = {
        bindphonetime = self.now,
        encrypt = {Phone = phonenum}
      }
    })
    return ErrorCode.OK
  end,
  bindemail = function(self, email, verify_code)
    self:merge({
      Account = {Email = email}
    })
    self:merge({
      leveldb = {
        encrypt = {Email = email}
      }
    })
    return ErrorCode.OK
  end,
  unbindphone = function(self)
    self:merge({
      Account = {Phone = ""}
    })
    self:merge({
      leveldb = {
        bindphonetime = 0,
        encrypt = {Phone = ""}
      }
    })
    self:set_loginsafeverify(false)
    return ErrorCode.OK
  end,
  unbindemail = function(self)
    self:merge({
      Account = {Email = ""}
    })
    self:merge({
      leveldb = {
        encrypt = {Email = ""}
      }
    })
    self:set_loginsafeverify(false)
    return ErrorCode.OK
  end,
  bindopenid = function(self, type, key)
    self:merge({
      leveldb = {
        openid = {
          [type] = key
        }
      }
    })
    return ErrorCode.OK
  end,
  unbindopenid = function(self, uin, type)
    self:merge({
      leveldb = {
        openid = {
          [type] = ""
        }
      }
    })
    return ErrorCode.OK
  end,
  bindcreator = function(self)
    self:merge({
      leveldb = {bindcreator = true}
    })
    return ErrorCode.OK
  end,
  smsreset = function(self, phonenum, binduin)
    return ErrorCode.OK, binduin
  end,
  smsverify = function(self, phonenum, verify_code)
    return ErrorCode.OK
  end,
  emailreset = function(self, email, binduin)
    return ErrorCode.OK, binduin
  end,
  emailverify = function(self, email, verify_code)
    return ErrorCode.OK
  end,
  passwd_by_sms = function(self, Uin, newpasswd, verify_code, question)
    if type(question) == "table" then
      for i, v in ipairs(question) do
        if type(v) == "table" and type(v[1]) == "number" and type(v[2]) == "string" and type(v[3]) == "string" then
          self:question_set(unpack(v))
        end
      end
    end
    local Account = self.Account
    local RoleInfo = Account and Account.RoleInfo
    local nickname = self:tostring(RoleInfo.NickName) or ""
    return ErrorCode.OK, nickname
  end,
  passwd_by_email = function(self, Uin, newpasswd, verify_code, question)
    if type(question) == "table" then
      for i, v in ipairs(question) do
        if type(v) == "table" and type(v[1]) == "number" and type(v[2]) == "string" and type(v[3]) == "string" then
          self:question_set(unpack(v))
        end
      end
    end
    local Account = self.Account
    local RoleInfo = Account and Account.RoleInfo
    local nickname = self:tostring(RoleInfo.NickName) or ""
    return ErrorCode.OK, nickname
  end,
  passwd_only = function(self, newpasswd, key, value)
    local code = ErrorCode.FAILED
    if newpasswd and "" ~= newpasswd then
      code = self:passwd(newpasswd)
      if code ~= ErrorCode.OK then
        return code
      end
    end
    if key and value and "" ~= key and "" ~= value then
      local leveldb = self.leveldb
      local question = leveldb and leveldb.encrypt and leveldb.encrypt.question or {}
      local matching = false
      if question and 0 < #question then
        for idx = 1, #question do
          if question[idx][1] == key then
            matching = true
            self:merge({
              leveldb = {
                encrypt = {
                  question = {
                    [idx] = {key, value}
                  }
                },
                latest_device_rec_dirty = 0
              }
            })
          end
        end
        if matching == false then
          if #question == 1 then
            self:merge({
              leveldb = {
                encrypt = {
                  question = {
                    [1] = {key, value}
                  }
                },
                latest_device_rec_dirty = 0
              }
            })
          end
          if #question == 2 or #question == 3 then
            self:merge({
              leveldb = {
                encrypt = {
                  question = {
                    [3] = {key, value}
                  }
                },
                latest_device_rec_dirty = 0
              }
            })
          end
        end
      else
        self:merge({
          leveldb = {
            encrypt = {
              question = {
                [1] = {key, value}
              }
            },
            latest_device_rec_dirty = 0
          }
        })
      end
    end
    return ErrorCode.OK
  end,
  bug = function(self, msg, qq, phonenum)
    return ErrorCode.OK
  end,
  bind = function(self, AccountName, OpenString)
    local UinFlag = self.Account.UinFlag
    local const = self.const
    const.UIN_FLAG_BIND_ACCOUNT = const.UIN_FLAG_BIND_ACCOUNT or 16
    local bit = self.bit
    self:merge({
      Account = {
        AccountName = AccountName,
        UinFlag = bit.bor(UinFlag, const.UIN_FLAG_BIND_ACCOUNT)
      }
    })
    return ErrorCode.OK
  end,
  get_antiaddiction_def = function(self, apiid)
    local def = self.AntiAddictionDef
    local Account = self.Account
    if def then
      return def and apiid and def[apiid] or {
        ApiID = 0,
        Name = "default",
        AntiAddiction = 0,
        Auth = 0,
        ForceAuth = 1,
        AuthType = 1,
        AuthNum = math.huge
      }
    end
    return {
      ApiID = 0,
      Name = "default",
      AntiAddiction = 0,
      Auth = 0,
      ForceAuth = 1,
      AuthType = 1,
      AuthNum = math.huge
    }
  end,
  idcard_update_age = function(self)
    pcall(function()
      local leveldb = self.leveldb
      local info = leveldb and leveldb.idcard or nil
      if type(info) ~= "table" then
        return
      end
      if type(info.birth) ~= "number" then
        local id = info.id
        if type(id) == "string" and #id == 18 then
          local birth, month, day = id:match("%d%d%d%d%d%d(%d%d%d%d)(%d%d)(%d%d)")
          if birth then
            info.birth = tonumber(birth)
          end
          if month then
            info.month = tonumber(month)
          end
          if day then
            info.day = tonumber(day)
          end
        elseif type(id) == "string" and #id == 15 then
          local birth, month, day = id:match("%d%d%d%d%d%d(%d%d)(%d%d)(%d%d)")
          if birth then
            info.birth = 1900 + tonumber(birth)
          end
          if month then
            info.month = tonumber(month)
          end
          if day then
            info.day = tonumber(day)
          end
        end
      end
      if type(info.birth) == "number" then
        local id = info.id
        if type(id) == "string" and #id == 18 then
          local birth, month, day = id:match("%d%d%d%d%d%d(%d%d%d%d)(%d%d)(%d%d)")
          if birth then
            info.birth = tonumber(birth)
          end
          if month then
            info.month = tonumber(month)
          end
          if day then
            info.day = tonumber(day)
          end
        elseif type(id) == "string" and #id == 15 then
          local birth, month, day = id:match("%d%d%d%d%d%d(%d%d)(%d%d)(%d%d)")
          if birth then
            info.birth = 1900 + tonumber(birth)
          end
          if month then
            info.month = tonumber(month)
          end
          if day then
            info.day = tonumber(day)
          end
        end
        local now = self.now
        local date = os.date("*t", now)
        local age = 0
        if info.month < date.month or info.day <= date.day and info.month <= date.month then
          age = date.year - info.birth
        else
          age = date.year - info.birth - 1
        end
        if type(info.age) == "number" then
          self:merge({
            leveldb = {
              idcard = {age = age}
            }
          })
          self:merge({
            leveldb = {
              encrypt = {
                idcard = {age = age}
              }
            }
          })
        else
          self:merge({
            leveldb = {
              idcard = {age = age}
            }
          })
          self:merge({
            leveldb = {
              encrypt = {
                idcard = {age = age}
              }
            }
          })
        end
      end
    end)
  end,
  get_idcard_info = function(self)
    local leveldb = self.leveldb
    local ret = leveldb and leveldb.idcard or nil
    if ret then
      local idcard = table.clone(ret)
      local id = idcard.id or ""
      local name = idcard.name or ""
      local a, b, c = string.match(id, "(%w%w%w)(%w+)(%w%w%w%w%w%w)")
      if a and b and c then
        id = string.format("%s%s%s", a, string.gsub(b, "%w", "*"), c)
      end
      idcard.id = id
      idcard.name = "***"
      idcard.historyid = "*****"
      ret = idcard
    end
    return ret
  end,
  idcard_auth = function(self, idcard_number, name, apiid, idcard_type, info)
    local leveldb = self.leveldb
    local authtype = info.authtype
    local sex = info.sex
    local age = info.age
    local idcardtype = info.idcardtype or 1
    local serverauth = info.serverauth or false
    local opt = 0
    local historyid = ""
    if leveldb.idcard and leveldb.idcard.id then
      historyid = leveldb.idcard.id
      if leveldb.idcard.id == "" or leveldb.idcard.countryauthpi and string.len(leveldb.idcard.countryauthpi) ~= 38 then
        opt = 0
      else
        opt = 1
      end
    end
    local countryauthpi = info.countryauthpi or ""
    self:merge({
      leveldb = {
        idcard = {
          id = idcard_number,
          name = name,
          age = age,
          sex = sex,
          apiid = apiid,
          birth = info.birth,
          authtime = self.now,
          serverauth = serverauth,
          idcardtype = idcardtype,
          authed = delegate(function()
            if authtype == 1 then
              return {
                ["1"] = "ok"
              }
            elseif authtype == 2 then
              return {
                ["1"] = "ok",
                ["2"] = "ok"
              }
            else
              return nil
            end
          end),
          source = info.source,
          popupscene = info.popupscene,
          opt = opt,
          historyid = historyid,
          countryauthpi = countryauthpi
        }
      }
    })
    self:merge({
      leveldb = {
        encrypt = {
          idcard = {
            id = idcard_number,
            name = name,
            age = age,
            sex = sex,
            apiid = apiid,
            birth = info.birth,
            authtime = self.now,
            authed = delegate(function()
              if authtype == 1 then
                return {
                  ["1"] = "ok"
                }
              elseif authtype == 2 then
                return {
                  ["1"] = "ok",
                  ["2"] = "ok"
                }
              else
                return nil
              end
            end),
            source = info.source,
            popupscene = info.popupscene,
            opt = opt,
            historyid = historyid,
            countryauthpi = countryauthpi
          }
        }
      }
    })
    self:idcard_update_age()
    self:set_guest(false)
    info.age = leveldb and leveldb.idcard and leveldb.idcard.age
    info.opt = leveldb and leveldb.idcard and leveldb.idcard.opt
    info.historyid = leveldb and leveldb.idcard and leveldb.idcard.historyid
    info.countryauthpi = leveldb and leveldb.idcard and leveldb.idcard.countryauthpi
    return ErrorCode.OK, info
  end,
  idcard_auth_country = function(self, idcard_number, name, apiid, idcard_type, info1, info2)
    local info = info2 or info1
    local leveldb = self.leveldb
    local authtype = info.authtype
    local sex = info.sex
    local age = info.age
    local idcardtype = info.idcardtype or 1
    local serverauth = info.serverauth or false
    local opt = 0
    local historyid = ""
    if leveldb.idcard and leveldb.idcard.id then
      historyid = leveldb.idcard.id
      if leveldb.idcard.id == "" or leveldb.idcard.countryauthpi and string.len(leveldb.idcard.countryauthpi) ~= 38 then
        opt = 0
      else
        opt = 1
      end
    end
    local countryauthpi = info.countryauthpi or ""
    self:merge({
      leveldb = {
        countryauthstatus = 1,
        idcard = {
          id = idcard_number,
          name = name,
          age = age,
          sex = sex,
          apiid = apiid,
          birth = info.birth,
          authtime = self.now,
          serverauth = serverauth,
          idcardtype = idcardtype,
          authed = delegate(function()
            return nil
          end),
          source = info.source,
          popupscene = info.popupscene,
          opt = opt,
          historyid = historyid,
          countryauthpi = countryauthpi
        }
      }
    })
    self:merge({
      leveldb = {
        encrypt = {
          idcard = {
            id = idcard_number,
            name = name,
            age = age,
            sex = sex,
            apiid = apiid,
            birth = info.birth,
            authtime = self.now,
            authed = delegate(function()
              return nil
            end),
            source = info.source,
            popupscene = info.popupscene,
            opt = opt,
            historyid = historyid,
            countryauthpi = countryauthpi
          }
        }
      }
    })
    self:idcard_update_age()
    self:set_guest(true)
    info.age = leveldb and leveldb.idcard and leveldb.idcard.age
    info.opt = leveldb and leveldb.idcard and leveldb.idcard.opt
    info.historyid = leveldb and leveldb.idcard and leveldb.idcard.historyid
    info.countryauthpi = leveldb and leveldb.idcard and leveldb.idcard.countryauthpi
    return ErrorCode.OK, info
  end,
  update_countryauthpi = function(self, countryauthstatus, pi)
    local status = countryauthstatus or 2
    if countryauthstatus == 0 then
      self:merge({
        leveldb = {
          countryauthstatus = status,
          idcard = {
            countryauthpi = pi,
            authed = delegate(function()
              return {
                ["1"] = "ok",
                ["2"] = "ok"
              }
            end)
          },
          encrypt = {
            idcard = {
              countryauthpi = pi,
              authed = delegate(function()
                return {
                  ["1"] = "ok",
                  ["2"] = "ok"
                }
              end)
            }
          }
        }
      })
      self:set_guest(false)
    else
      self:merge({
        leveldb = {
          countryauthstatus = status,
          idcard = {authed = nil},
          encrypt = {
            idcard = {authed = nil}
          }
        }
      })
      self:set_guest(true)
    end
  end,
  baseinfo_check = function(self, queryinfo)
    local ok = true
    self:debug("\230\163\128\230\159\165\229\159\186\230\156\172\228\191\161\230\129\175ok\228\184\141ok ", queryinfo)
    local RoleInfo = queryinfo.RoleInfo
    if type(RoleInfo) == "table" then
      if ok then
        local SkinID = RoleInfo.SkinID
        if SkinID and 0 < SkinID and not self:skin_has(SkinID) then
          self:debug("baseinfo_check \231\142\169\229\174\182\228\184\141\231\148\168\230\156\137\232\191\153\228\184\170\231\154\174\232\130\164 ", SkinID)
          ok = false
        end
      end
      if ok then
        local Model = RoleInfo.Model
        local GenuisLv = RoleInfo.GenuisLv or 0
        if Model and 0 < Model and GenuisLv then
          local already_has, lv = self:role_has(Model)
          if not already_has or GenuisLv > lv then
            ok = false
          end
        end
      end
    end
    local Riders = queryinfo.Riders
    if type(Riders) == "table" and 0 < #Riders then
      for i, v in ipairs(Riders) do
        if not ok then
          break
        end
        local RiderID = v.RiderID
        if RiderID and 0 < RiderID and not self:rider_has_with_fullid(RiderID) then
          ok = false
          break
        end
      end
    end
    local Riders_lv = queryinfo.Riders_lv
    if Riders_lv and type(Riders_lv) == "table" and 0 < #Riders_lv then
      for i, v in ipairs(Riders_lv) do
        if not ok then
          break
        end
        local RiderID = v.RiderID
        local lv = v.RiderLevel
        if RiderID and 0 < RiderID and not self:rider_has_with_fullid_level(RiderID, lv) then
          ok = false
          break
        end
      end
    end
    return ErrorCode.OK, ok and "ok" or "failed"
  end,
  update_baseinfo = function(self, baseinfo)
    local extra = baseinfo.extra
    if type(extra) == "table" then
      self:merge({
        leveldb = {extra = extra}
      })
    end
    return ErrorCode.OK
  end,
  bind_facebook = function(self, info)
    info.src = info.src or "game"
    if not self.isclient and info.id and info.src ~= "login_sdk" then
      self.cluster.loginsdk.notify_platform_sync({
        busiUserId = self.Uin,
        platform = "facebook",
        thirdUserId = info.id,
        operateType = 4
      })
    end
    local leveldb = self.leveldb
    if leveldb.extra and type(leveldb.extra.facebook) ~= "table" then
      leveldb.extra.facebook = nil
    end
    local same = true
    for k, v in pairs(info) do
      local origin = leveldb and leveldb.extra and leveldb.extra.facebook and leveldb.extra.facebook[k]
      if origin == nil or origin ~= v then
        same = false
        break
      end
    end
    if not same then
      self:merge({
        leveldb = {
          extra = {facebook = info}
        }
      })
    end
    return ErrorCode.OK
  end,
  check_bind_apple = function(self)
    local leveldb = self.leveldb
    local apple = leveldb and leveldb.bind and leveldb.bind.apple
    if not apple or not apple.id then
      return false
    end
    return true, apple
  end,
  check_bind_google = function(self)
    local leveldb = self.leveldb
    local google = leveldb and leveldb.bind and leveldb.bind.google
    if not google or not google.id then
      return false
    end
    return true, google
  end,
  check_bind_facebook = function(self)
    local leveldb = self.leveldb
    local facebook = leveldb and leveldb.extra and leveldb.extra.facebook
    if not facebook or not facebook.id then
      return false
    end
    return true, facebook
  end,
  unbind_facebook = function(self, src)
    local ok, info = self:check_bind_facebook()
    if ok then
      src = src or "game"
      if not self.isclient and info.id and src ~= "login_sdk" then
        self.cluster.loginsdk.notify_platform_sync({
          busiUserId = self.Uin,
          platform = "facebook",
          thirdUserId = info.id,
          operateType = 5
        })
      end
      local leveldb = self.leveldb
      if leveldb and leveldb.extra then
        leveldb.extra.facebook = nil
      end
    end
  end,
  get_facebook_info = function(self)
    local leveldb = self.leveldb
    local facebook = leveldb and leveldb.extra and leveldb.extra.facebook
    if not facebook or not facebook.id then
      return nil
    end
    return facebook
  end,
  mobileqq_clear = function(self)
    local leveldb = self.leveldb
    if leveldb and leveldb.extra then
      self:merge({
        leveldb = {
          extra = {openid = ""}
        }
      })
    end
    return ErrorCode.OK
  end,
  mm_honor_rm = function(self, num)
    if not num or num < 0 then
      return ErrorCode.PRECHECK_TYPE_ERROR, "\229\141\176\231\171\160\229\191\133\233\161\187\230\152\175\228\184\170\230\173\163\229\174\158\230\149\176"
    end
    local leveldb = self.leveldb
    local mm = leveldb and leveldb.mm or {}
    local honor = mm and mm.honor or 0
    if num > honor then
      return ErrorCode.FAILED, "\229\141\176\231\171\160\228\184\141\232\182\179"
    end
    self:merge({
      leveldb = {
        mm = {
          honor = honor - num,
          lastrmts = self.now
        }
      }
    })
    return ErrorCode.OK
  end,
  mm_honor_add = function(self, num)
    if not num or num < 0 then
      return ErrorCode.PRECHECK_TYPE_ERROR, "\229\141\176\231\171\160\229\191\133\233\161\187\230\152\175\228\184\170\230\173\163\229\174\158\230\149\176"
    end
    local leveldb = self.leveldb
    local mm = leveldb and leveldb.mm or {}
    local honor = mm and mm.honor or 0
    self:merge({
      leveldb = {
        mm = {
          honor = honor + num,
          lastaddts = self.now
        }
      }
    })
    return ErrorCode.OK
  end,
  mm_honor_get = function(self)
    local leveldb = self.leveldb
    local mm = leveldb and leveldb.mm or {}
    return mm and mm.honor or 0
  end,
  mm_honorinfo_get = function(self)
    local leveldb = self.leveldb
    local mm = leveldb and leveldb.mm or {honor = 0}
    return mm
  end,
  mm_honor_to_item = function(self, mm_exchange_id, mm_group_id)
    local leveldb = self.leveldb
    local mm = leveldb and leveldb.mm or {}
    local today = self.today
    mm_exchange_id = tonumber(mm_exchange_id)
    local MMConfig = self.MMConfig
    local cfg = MMConfig and MMConfig.MMExchange and MMConfig.MMExchange[mm_exchange_id]
    local groupcfg = mm_group_id and MMConfig and MMConfig.MMBonus and MMConfig.MMBonus[mm_group_id]
    local ret = {}
    local bfind = false
    local sub_honor = 99999999
    if type(groupcfg) == "table" then
      local honor = mm and mm.honor or 0
      if honor < groupcfg.Honor then
        return ErrorCode.FAILED, " \229\141\176\231\171\160\228\184\141\229\164\159 "
      end
      do
        local code, msg = self:mm_check_daily(cfg, groupcfg)
        if code ~= ErrorCode.OK then
          return code, msg
        end
      end
      do
        local code, msg = self:mm_check_total(cfg, groupcfg)
        if code ~= ErrorCode.OK then
          return code, msg
        end
      end
      sub_honor = groupcfg.Honor
      bfind = true
    end
    if not bfind then
      if type(cfg) ~= "table" then
        return ErrorCode.PRECHECK_CFG_NOT_FOUND, " \231\167\187\229\138\168\231\167\175\229\136\134\229\133\145\230\141\162, mm_exchange_id \230\137\190\228\184\141\229\136\176\231\155\184\229\186\148\231\154\132\233\133\141\231\189\174"
      end
      local honor = mm and mm.honor or 0
      if honor < cfg.Honor then
        return ErrorCode.FAILED, " \229\141\176\231\171\160\228\184\141\229\164\159 "
      end
      do
        local code, msg = self:mm_check_daily(cfg, groupcfg)
        if code ~= ErrorCode.OK then
          return code, msg
        end
      end
      do
        local code, msg = self:mm_check_total(cfg, groupcfg)
        if code ~= ErrorCode.OK then
          return code, msg
        end
      end
      sub_honor = cfg.Honor
    end
    if sub_honor == 99999999 then
      return ErrorCode.PRECHECK_CFG_NOT_FOUND, " \231\167\187\229\138\168\231\167\175\229\136\134\229\133\145\230\141\162, \230\137\190\228\184\141\229\136\176\231\155\184\229\186\148\231\154\132\233\133\141\231\189\174"
    end
    self:mm_honor_rm(sub_honor)
    ret.Honor = sub_honor
    if groupcfg then
      ret.ItemID = groupcfg.ItemID
      ret.ItemNum = groupcfg.ItemNum
    else
      ret.ItemID = cfg.ItemID
      ret.ItemNum = cfg.ItemNum
    end
    do
      local key = string.format("mm.daily.%d.%d", mm_exchange_id, mm_group_id or 0)
      local today = self.today
      local daily = today:get(key) or 0
      daily = daily + 1
      today:set(key, daily)
      mm.statics = mm.statics or {}
      local totalcount = (mm.statics[key] or 0) + 1
      self:merge({
        leveldb = {
          mm = {
            statics = {
              [key] = totalcount
            }
          }
        }
      })
    end
    return ErrorCode.OK, ret
  end,
  mm_check_daily = function(self, cfg, groupcfg)
    local today = self.today
    local key = string.format("mm.daily.%d.%d", cfg and cfg.ID or 0, groupcfg and groupcfg.ID or 0)
    local count = today:get(key) or 0
    local LimitPerDay = cfg.LimitPerDay
    if count < LimitPerDay or LimitPerDay == 0 then
      return ErrorCode.OK
    else
      return ErrorCode.FAILED, " \232\182\133\232\191\135\230\175\143\230\151\165\231\154\132\230\156\128\229\164\167\233\153\144\229\136\182\228\186\134"
    end
  end,
  mm_check_item = function(self, cfg, groupcfg)
    if type(groupcfg) == "table" and groupcfg.ItemType == 1 then
      local num = self:item_num(groupcfg.ItemID)
      if 0 < num then
        return ErrorCode.FAILED, " \231\142\169\229\174\182\229\183\178\231\187\143\230\156\137\232\191\153\228\184\170\228\184\156\228\184\156\228\186\134"
      else
        local ItemUseSkinDef = self.ItemUseSkinDef
        local cfg = ItemUseSkinDef and ItemUseSkinDef[groupcfg.ItemID]
        if type(cfg) == "table" and cfg.SkinID then
          local SkinID = cfg.SkinID
          if self:skin_has(SkinID) then
            return ErrorCode.FAILED, " \231\142\169\229\174\182\229\183\178\231\187\143\230\156\137\232\191\153\228\184\170\228\184\156\228\184\156\228\186\134"
          end
        end
      end
    end
    return ErrorCode.OK
  end,
  mm_check_total = function(self, cfg, groupcfg)
    if not groupcfg then
      return ErrorCode.OK, "\230\178\161\230\156\137\230\128\187\233\153\144\229\136\182"
    end
    local leveldb = self.leveldb
    local mm = leveldb and leveldb.mm
    local statics = mm and mm.statics
    local key = string.format("mm.daily.%d.%d", cfg and cfg.ID or 0, groupcfg and groupcfg.ID or 0)
    local count = statics and statics[key] or 0
    if count < groupcfg.Limit then
      return ErrorCode.OK
    else
      return ErrorCode.FAILED, " \232\182\133\232\191\135\230\128\187\231\154\132\230\156\128\229\164\167\233\153\144\229\136\182\228\186\134"
    end
  end,
  mm_sendsms = function(self, infolist)
    if type(infolist) ~= "table" or #infolist <= 0 then
      return ErrorCode.PRECHECK_ERROR, "\232\174\162\229\141\149\229\136\151\232\161\168\228\184\186\231\169\186"
    end
    local leveldb = self.leveldb
    leveldb.mm = leveldb.mm or {}
    leveldb.mm.order = leveldb.mm.order or {}
    for i, v in ipairs(infolist) do
      local ok = false
      for ii, vv in ipairs(leveldb.mm.order) do
        if vv.order_id == v.order_id and vv.phone == v.phone then
          if vv.status ~= "ok" then
            leveldb.mm.order[ii] = {
              order_id = v.order_id,
              item_id = v.item_id,
              pm_order_id = v.pm_order_id,
              phone = v.phone,
              ts = self.now,
              status = "init"
            }
          end
          ok = true
          break
        end
      end
      if ok == false then
        table.insert(leveldb.mm.order, {
          order_id = v.order_id,
          item_id = v.item_id,
          phone = v.phone,
          ts = self.now
        })
      end
    end
    local n = #leveldb.mm.order
    for i = 100, n do
      table.remove(leveldb.mm.order, 1)
    end
    self:markdirty("leveldb")
    return ErrorCode.OK
  end,
  mm_orderlist = function(self, phone)
    local leveldb = self.leveldb
    leveldb.mm = leveldb.mm or {}
    leveldb.mm.order = leveldb.mm.order or {}
    local ret = {}
    for i, v in ipairs(leveldb.mm.order) do
      if v.phone == phone then
        table.insert(ret, {
          order_id = v.order_id
        })
      end
    end
    return ErrorCode.OK, ret
  end,
  mm_callback = function(self, info)
    local itemid, order
    do
      local leveldb = self.leveldb
      leveldb.mm = leveldb.mm or {}
      leveldb.mm.order = leveldb.mm.order or {}
      for i, v in ipairs(leveldb.mm.order) do
        if v.phone == info.phone and v.order_id == info.v_order then
          if v.status == "ok" then
            return ErrorCode.OK
          end
          order = v
          break
        end
      end
    end
    if type(order) ~= "table" then
      return ErrorCode.FAILED, "\232\174\162\229\141\149\228\184\141\229\173\152\229\156\168"
    end
    local itemid = order.item_id
    local MMConfig = self.MMConfig
    local MMItem = MMConfig and MMConfig.MMItem
    if type(MMItem) ~= "table" then
      return ErrorCode.FAILED, " MMItem not exsit "
    end
    local cfg
    for i, v in ipairs(MMItem) do
      if v.OrderItemID == itemid then
        cfg = v
        break
      end
    end
    if type(cfg) ~= "table" then
      return ErrorCode.PRECHECK_CFG_NOT_FOUND
    end
    self:mm_honor_add(cfg.Honor)
    do
      local leveldb = self.leveldb
      leveldb.mm = leveldb.mm or {}
      leveldb.mm.order = leveldb.mm.order or {}
      for i, v in ipairs(leveldb.mm.order) do
        if v.phone == info.phone and v.order_id == info.v_order then
          v.status = "ok"
          break
        end
      end
    end
    self:markdirty("leveldb")
    return ErrorCode.OK, order, cfg
  end,
  mm_callback_confirm = function(self, info)
    local leveldb = self.leveldb
    leveldb.mm = leveldb.mm or {}
    leveldb.mm.order = leveldb.mm.order or {}
    local n = #leveldb.mm.order
    for i = n, 1, -1 do
      local v = leveldb.mm.order[i]
      if v.phone == info.phone and v.order_id == info.v_order then
        table.remove(leveldb.mm.order, i)
        self:markdirty("leveldb")
      end
    end
    return ErrorCode.OK
  end,
  recharge_minicoin_total = function(self)
    local leveldb = self.leveldb
    local recharge = leveldb and leveldb.recharge
    local minicoin = 0
    if recharge then
      for k, v in pairs(recharge) do
        if type(v) == "number" or type(v) == "string" then
          minicoin = minicoin + tonumber(k) * (v or 0)
        end
      end
    end
    return minicoin
  end,
  recharge_minimoney_total = function(self)
    local utils = self.utils
    local leveldb = self.leveldb
    local recharge_curmoth = leveldb and leveldb.recharge_curmoth
    local currentmonth = utils.ts2month(self.now)
    if recharge_curmoth and recharge_curmoth.month == currentmonth then
      return recharge_curmoth.minimoney
    end
    return 0
  end,
  recharge_minimoney_total_cur_day = function(self)
    local utils = self.utils
    local leveldb = self.leveldb
    local recharge_curday = leveldb and leveldb.recharge_curday
    local day_flag = os.date("%Y%m%d", self.now)
    if recharge_curday and recharge_curday.day and recharge_curday.day == day_flag then
      return recharge_curday.minimoney
    end
    return 0
  end,
  precheck = function(self, method, ...)
    local pre = self.pre
    local f = pre[method]
    if type(f) == "function" then
      local ok, code, reason = pcall(f, self, ...)
      if ok then
        if code ~= ErrorCode.OK then
          self:error(method, " precheck failed", ErrorCode[code], tostring(reason), ...)
        end
        return code, reason
      else
        self:error("EXCEPTION : ", method, code)
        return ErrorCode.EXCEPTION, code
      end
    else
      self:debug("no precheck method , return default ok")
      return ErrorCode.OK
    end
  end,
  init_packer_unpacker = function(self)
    self.packer = {
      Account = function(Account)
        Account.BillDataLocal = nil
        Account.PasswdHash = nil
        Account.Collection = nil
        Account.UinAchievementList = nil
        local BillDataSvr = Account.BillDataSvr
        if BillDataSvr then
          local ItemInfo = BillDataSvr.ItemInfo
          if ItemInfo then
            local a = {}
            for i, v in ipairs(ItemInfo) do
              table.insert(a, {
                v.ItemID,
                v.Num
              })
            end
            BillDataSvr.ItemInfo = a
          end
        end
        return Account
      end
    }
    self.unpacker = {
      Account = function(data)
        local BillDataSvr = data.BillDataSvr
        if BillDataSvr then
          local ItemInfo = BillDataSvr.ItemInfo
          if ItemInfo then
            for i, v in ipairs(ItemInfo) do
              ItemInfo[i] = {
                ItemID = v[1],
                Num = v[2]
              }
            end
          end
        end
        return data
      end
    }
  end,
  children_recharge_email_set = function(self, Email)
    self:merge({
      leveldb = {
        children = {
          notify = {Email = Email}
        }
      }
    })
    return ErrorCode.OK
  end,
  children_recharge_email_unset = function(self)
    self:merge({
      leveldb = {
        children = {
          notify = {Email = ""}
        }
      }
    })
    return ErrorCode.OK
  end,
  children_recharge_email_get = function(self)
    local leveldb = self.leveldb
    local Email = leveldb and leveldb.children and leveldb.children.notify and leveldb.children.notify.Email or ""
    return Email
  end,
  children_gametime_set = function(self, GameTime)
    self:merge({
      leveldb = {
        children = {GameTime = GameTime}
      }
    })
    return ErrorCode.OK
  end,
  children_gametime_unset = function(self)
    self:merge({
      leveldb = {
        children = {GameTime = 86400}
      }
    })
    return ErrorCode.OK
  end,
  children_info = function(self)
    local info = self:get_idcard_info()
    return {
      GameTime = self:children_gametime_get(),
      Email = self:children_recharge_email_get(),
      Frozen = self:children_check_frozen(),
      age = info and info.age or nil,
      bindinfo = info or nil
    }
  end,
  children_gametime_get = function(self)
    local leveldb = self.leveldb
    local GameTime = leveldb and leveldb.children and leveldb.children.GameTime or 86400
    return GameTime
  end,
  children_gametime_hasset = function(self)
    local leveldb = self.leveldb
    local GameTime = leveldb and leveldb.children and leveldb.children.GameTime
    return GameTime and true or false
  end,
  children_freeze = function(self)
    self:merge({
      leveldb = {
        children = {Frozen = 1}
      }
    })
    return ErrorCode.OK
  end,
  children_unfreeze = function(self)
    self:merge({
      leveldb = {
        children = {Frozen = 0}
      }
    })
    return ErrorCode.OK
  end,
  children_check_frozen = function(self)
    local leveldb = self.leveldb
    local Frozen = leveldb and leveldb.children and leveldb.children.Frozen or 0
    return Frozen == 1
  end,
  children_check_unfrozen = function(self)
    local leveldb = self.leveldb
    local Frozen = leveldb and leveldb.children and leveldb.children.Frozen
    return Frozen and Frozen == 0 or false
  end,
  set_lookdevice = function(self, islook)
    self:merge({
      leveldb = {
        islookdevice = islook or false
      }
    })
    return ErrorCode.OK
  end,
  set_vip_items_cap = function(self, num)
    local leveldb = self.leveldb
    self:merge({
      leveldb = {vip_items_cap = num}
    })
    return ErrorCode.OK
  end,
  add_buy_items_cap = function(self, num)
    local leveldb = self.leveldb
    self:merge({
      leveldb = {
        buy_items_cap = (leveldb.buy_items_cap or 0) + num
      }
    })
    return ErrorCode.OK
  end,
  get_items_max = function(self)
    local const = self.const
    local leveldb = self.leveldb
    local maxnum = const.MAX_ITEM_INFO_NUM * 2
    if leveldb.vip_items_cap and leveldb.vip_items_cap > 0 then
      maxnum = maxnum + leveldb.vip_items_cap
    end
    if leveldb.buy_items_cap and 0 < leveldb.buy_items_cap then
      maxnum = maxnum + leveldb.buy_items_cap
    end
    return maxnum
  end
})
class.define("BaseForServerAndClient", {
  data = nil,
  Version = {
    get = function(self)
      return self.data.Version
    end
  },
  service = {
    get = function(self)
      return weaktable[self]
    end,
    set = function(self, value)
      weaktable[self] = value
    end
  },
  cluster = {
    get = function(self)
      return self.service and self.service.cluster
    end
  },
  nodes = {
    get = function(self)
      return self.service and self.service.nodes
    end
  },
  constructor = function(self, service, ...)
    weaktable[self] = service
  end,
  diff = function(self, cltinfo)
    if self.data.Version ~= cltinfo.Version then
      return {
        data = self.data
      }
    end
    return {}
  end,
  sync = function(self, tosync)
    if type(tosync) == "table" and type(tosync.data) == "table" then
      self.data = tosync.data
    end
  end,
  merge = function(self, data)
    if data then
      self.data = self.data or data
      table.merge(self.data, data)
    end
    return self
  end,
  versionup = function(self)
    local data = self.data
    if data then
      data.Version = (data.Version or 0) + 1
    end
    return ErrorCode.OK
  end,
  versioncheck = function(self, ver)
    return ver == self.data.Version
  end,
  check_caller = function(self)
    local cltinfo = self.cltinfo
    if cltinfo and tostring(cltinfo.Caller.Uin) ~= tostring(cltinfo.Uin) then
      return ErrorCode.FAILED, "\232\176\131\231\148\168\232\128\133\228\184\141\230\152\175\228\189\156\232\128\133"
    end
    return ErrorCode.OK
  end
})
class.define("MapStoreForServerAndClient", {
  methods = {
    get = function(self)
      return statics.MapStore.methods
    end
  },
  IsFrozen = {
    get = function(self)
      local data = self.data
      local Data = data.Data
      return Data and Data.IsFrozen or false
    end
  },
  IsBlocked = {
    get = function(self)
      local data = self.data
      local Data = data.Data
      return Data and Data.IsBlocked or false
    end
  },
  IsUnShared = {
    get = function(self)
      local data = self.data
      local Data = data.Data
      return Data and Data.IsUnShared or false
    end
  },
  IsLevelDownLocked = {
    get = function(self)
      local data = self.data
      local Data = data.Data
      return Data and Data.IsLevelDownLocked or false
    end
  },
  IsLocked = {
    get = function(self)
      return self.IsFrozen or self.IsBlocked or self.IsUnShared or self.IsLevelDownLocked or false
    end
  },
  devconfig = {
    get = function(self)
      return {}
    end
  },
  pre = {
    set_iteminfo = function(self, info)
      if self:check_caller() ~= ErrorCode.OK then
        return ErrorCode.FAILED
      end
      if statics.valid(info, statics.MapStore.Info) ~= ErrorCode.OK then
        return ErrorCode.PRECHECK_TYPE_ERROR, "\229\143\130\230\149\176\228\184\141\229\144\136\230\179\149"
      end
      do
        local DevConfig = self.devconfig
        if DevConfig.LimitGoods then
          local itemid = info.ItemID
          for i, limitinfo in pairs(DevConfig.LimitGoods) do
            if itemid == limitinfo.ItemID and (info.CostType ~= limitinfo.CostType or info.CostNum ~= limitinfo.CostNum or info.Tag ~= limitinfo.Tag) then
              return ErrorCode.PRECHECK_TYPE_ERROR, "\229\188\128\229\143\145\232\128\133\233\153\144\229\174\154\231\137\169\229\147\129\230\151\160\230\179\149\228\191\174\230\148\185"
            end
          end
        end
      end
      return ErrorCode.OK
    end,
    set_iteminfo_list = function(self, list)
      do
        local code, msg = self:check_caller()
        if code ~= ErrorCode.OK then
          return code, msg
        end
      end
      if type(list) ~= "table" or not list[1] then
        return ErrorCode.PRECHECK_TYPE_ERROR, "\229\136\151\232\161\168\228\184\186\231\169\186"
      end
      do
        local DevConfig = self.devconfig or {}
        if DevConfig.LimitGoods then
          for i, info in ipairs(list) do
            local itemid = info.ItemID
            for i, limitinfo in pairs(DevConfig.LimitGoods) do
              if itemid == limitinfo.ItemID and (info.CostType ~= limitinfo.CostType or info.CostNum ~= limitinfo.CostNum or info.Tag ~= limitinfo.Tag) then
                return ErrorCode.PRECHECK_TYPE_ERROR, "\229\188\128\229\143\145\232\128\133\233\153\144\229\174\154\231\137\169\229\147\129\230\151\160\230\179\149\228\191\174\230\148\185"
              end
            end
          end
        end
      end
      for i, info in ipairs(list) do
        local code, msg = statics.valid(info, statics.MapStore.Info)
        if code ~= ErrorCode.OK then
          return code, msg
        end
      end
      return ErrorCode.OK
    end,
    rm_iteminfo = function(self, itemid)
      if self:check_caller() ~= ErrorCode.OK then
        return ErrorCode.FAILED
      end
      if statics.valid(itemid, statics.MapStore.Info.ItemID) ~= ErrorCode.OK then
        return ErrorCode.PRECHECK_TYPE_ERROR
      end
      do
        local DevConfig = self.devconfig or {}
        if DevConfig.LimitGoods then
          for i, limitinfo in pairs(DevConfig.LimitGoods) do
            if itemid == limitinfo.ItemID then
              return ErrorCode.FAILED, "\229\188\128\229\143\145\232\128\133\233\153\144\229\174\154\231\137\169\229\147\129\230\151\160\230\179\149\231\167\187\233\153\164"
            end
          end
        end
      end
      return ErrorCode.OK
    end,
    rm_iteminfo_list = function(self, itemidlist)
      if self:check_caller() ~= ErrorCode.OK then
        return ErrorCode.FAILED
      end
      for i, itemid in ipairs(itemidlist) do
        if statics.valid(itemid, statics.MapStore.Info.ItemID) ~= ErrorCode.OK then
          return ErrorCode.PRECHECK_TYPE_ERROR
        end
      end
      do
        local DevConfig = self.devconfig or {}
        if DevConfig.LimitGoods then
          for i, id in ipairs(itemidlist) do
            local itemid = id
            for i, limitinfo in pairs(DevConfig.LimitGoods) do
              if itemid == limitinfo.ItemID then
                return ErrorCode.FAILED, "\229\188\128\229\143\145\232\128\133\233\153\144\229\174\154\231\137\169\229\147\129\230\151\160\230\179\149\231\167\187\233\153\164"
              end
            end
          end
        end
      end
      return ErrorCode.OK
    end
  },
  get_itemlist = function(self)
    return self.data and self.data.Data.itemlist or {}
  end,
  get_iteminfo = function(self, ItemID)
    local Data = self.data.Data
    local itemlist = Data and Data.itemlist
    if itemlist then
      for i, info in ipairs(itemlist) do
        if info.ItemID == ItemID then
          local const = self.const
          return {
            ItemID = info.ItemID,
            CostItemID = info.CostType == 4 and const.ITEM_ID_MINI_COIN or info.CostType == 1 and const.ITEM_ID_MINI_COIN or info.CostType == 2 and const.ITEM_ID_MINI_BEAN or 0,
            CostPrice = math.ceil(info.CostNum),
            DiscountCostPrice = math.ceil(info.DiscountCostNum or info.CostNum),
            Tag = info.Tag
          }
        end
      end
    end
    return nil
  end,
  get_item_detailinfo = function(self, ItemID)
    local Data = self.data.Data
    local itemlist = Data and Data.itemlist
    if itemlist then
      for i, info in ipairs(itemlist) do
        if info.ItemID == ItemID then
          return info
        end
      end
    end
    return nil
  end,
  set_iteminfo = function(self, info)
    assert(false)
    local Data = self.data.Data
    Data.itemlist = Data.itemlist or {}
    for i, v in ipairs(Data.itemlist) do
      if info.ItemID == v.ItemID then
        if info.CostNum then
          info.CostNum = math.ceil(info.CostNum)
        end
        Data.itemlist[i] = info
        self:versionup()
        return ErrorCode.OK
      end
    end
    table.insert(Data.itemlist, info)
    self:versionup()
    return ErrorCode.OK
  end,
  set_iteminfo_list = function(self, list, status, cfg)
    local Data = self.data.Data
    Data.itemlist = Data.itemlist or {}
    local newone = {}
    local updateone = {}
    local LimitMapStoreItemMiniBeanPrice = cfg.LimitMapStoreItemMiniBeanPrice
    local LimitMapStoreItemMiniCoinPrice = cfg.LimitMapStoreItemMiniCoinPrice
    for idx, info in ipairs(list) do
      if info.CostNum then
        info.CostNum = math.ceil(info.CostNum)
      end
      if info.CostType == 1 then
        if LimitMapStoreItemMiniCoinPrice < info.CostNum then
          return ErrorCode.DEV_MAPSTORE_PRICE_REACH_LIMIT, "\232\182\133\232\191\135\232\180\167\231\137\169\231\154\132\230\156\128\229\164\167\228\187\183\230\160\188"
        end
      else
        if info.CostType == 2 and LimitMapStoreItemMiniBeanPrice < info.CostNum then
          return ErrorCode.DEV_MAPSTORE_PRICE_REACH_LIMIT, "\232\182\133\232\191\135\232\180\167\231\137\169\231\154\132\230\156\128\229\164\167\228\187\183\230\160\188"
        else
        end
      end
      local found = false
      for i, v in ipairs(Data.itemlist) do
        if info.ItemID == v.ItemID then
          table.insert(updateone, {i, info})
          found = true
          break
        end
      end
      if found == false then
        table.insert(newone, info)
      end
    end
    do
      local LimitMapStoreItem = cfg.LimitMapStoreItem
      if LimitMapStoreItem < #Data.itemlist + #newone then
        return ErrorCode.DEV_MAPSTORE_ITEM_REACH_LIMIT, "\232\182\133\232\191\135\232\180\167\230\158\182\231\154\132\230\156\128\229\164\167\229\128\188"
      end
    end
    if status then
      self:merge({Data = status})
    end
    for i, v in ipairs(newone) do
      table.insert(Data.itemlist, v)
    end
    for i, v in ipairs(updateone) do
      local idx, info = unpack(v)
      Data.itemlist[i] = info
    end
    self:versionup()
    return ErrorCode.OK, status, cfg
  end,
  rm_iteminfo = function(self, itemid)
    local Data = self.data.Data
    if Data.itemlist then
      for i, v in ipairs(Data.itemlist) do
        if v.ItemID == itemid then
          self:versionup()
          table.remove(Data.itemlist, i)
        end
      end
    end
    return ErrorCode.OK
  end,
  rm_iteminfo_list = function(self, itemidlist)
    local Data = self.data.Data
    if Data.itemlist then
      for idx, itemid in ipairs(itemidlist) do
        for i, v in ipairs(Data.itemlist) do
          if v.ItemID == itemid then
            table.remove(Data.itemlist, i)
          end
        end
      end
    end
    self:versionup()
    return ErrorCode.OK
  end,
  get_itemgroup_list = function(self)
    return self.data and self.data.Data.itemgrouplist or {}
  end,
  set_itemgroup_list = function(self, list, status, cfg)
    local Data = self.data.Data
    Data.itemgrouplist = Data.itemgrouplist or {}
    local newone = {}
    local updateone = {}
    for idx, info in ipairs(list) do
      local found = false
      for i, v in ipairs(Data.itemgrouplist) do
        if info.GroupID == v.GroupID then
          table.insert(updateone, {i, info})
          found = true
          break
        end
      end
      if found == false then
        table.insert(newone, info)
      end
    end
    do
      local LimitMapStoreGroup = cfg.LimitMapStoreGroup or 16
      if LimitMapStoreGroup < #Data.itemgrouplist + #newone then
        return ErrorCode.DEV_MAPSTORE_ITEM_REACH_LIMIT, "\232\182\133\232\191\135\230\156\128\229\164\167\229\128\188"
      end
    end
    for i, v in ipairs(newone) do
      table.insert(Data.itemgrouplist, v)
    end
    for i, v in ipairs(updateone) do
      local idx, info = unpack(v)
      Data.itemgrouplist[idx] = info
    end
    self:versionup()
    return ErrorCode.OK, status, cfg
  end,
  add_itemgroup = function(self, info)
    local Data = self.data.Data
    local itemgrouplist = Data and Data.itemgrouplist
    if not itemgrouplist then
      Data.itemgrouplist = {}
      itemgrouplist = Data.itemgrouplist
    end
    local found = false
    for i, v in ipairs(Data.itemgrouplist) do
      if info.GroupID == v.GroupID then
        Data.itemgrouplist[i] = info
        found = true
        break
      end
    end
    if found == false then
      table.insert(itemgrouplist, info)
    end
    self:versionup()
    return ErrorCode.OK
  end,
  rm_itemgroup = function(self, groupID)
    local Data = self.data.Data
    local itemgrouplist = Data and Data.itemgrouplist
    if itemgrouplist then
      local pos = -1
      local groupid = -1
      for idx, info in ipairs(itemgrouplist) do
        if info.GroupID == groupID then
          pos = info.Pos
          groupid = info.GroupID
          table.remove(Data.itemgrouplist, idx)
          break
        end
      end
      if 0 < pos then
        for idx, info in ipairs(itemgrouplist) do
          if pos < info.Pos then
            info.Pos = info.Pos - 1
          end
        end
      end
      if 0 < groupid and Data.itemlist then
        for i, v in ipairs(Data.itemlist) do
          if groupid == v.ItemGroup then
            v.ItemGroup = 7
          end
        end
      end
      self:versionup()
    end
    return ErrorCode.OK
  end
}, class.BaseForServerAndClient)
class.define("MapBagForServerAndClient", {
  data = nil,
  get_itemlist = function(self)
    local Data = self.data and self.data.Data
    return Data and Data.itemlist or {}
  end,
  get_iteminfo = function(self, itemid)
    if type(itemid) ~= "number" then
      return nil
    end
    local Data = self.data and self.data.Data
    if Data.itemlist then
      for i, v in ipairs(Data.itemlist) do
        if v.ItemID == itemid then
          return v
        end
      end
    end
    return nil
  end,
  get_itemstatics = function(self, itemid)
    if type(itemid) ~= "number" then
      return nil
    end
    local Data = self.data and self.data.Data
    if Data.statics then
      for i, v in ipairs(Data.statics) do
        if v.ItemID == itemid then
          return v
        end
      end
    end
    return nil
  end,
  statics_item_buy = function(self, itemid, itemnum)
    if type(itemid) ~= "number" or type(itemnum) ~= "number" or itemid < 0 or itemnum < 0 then
      return ErrorCode.PRECHECK_TYPE_ERROR
    end
    local Data = self.data and self.data.Data
    Data.statics = Data.statics or {}
    local obj
    for i, v in ipairs(Data.statics) do
      if v.ItemID == itemid then
        obj = v
        break
      end
    end
    if not obj then
      obj = {
        ItemID = itemid,
        ItemIdx = 0,
        ItemIdxUsed = 0
      }
      table.insert(Data.statics, obj)
    end
    obj.ItemIdx = (obj.ItemIdx or 0) + itemnum
    return obj.ItemIdx
  end,
  statics_item_consume = function(self, itemid, itemnum)
    if type(itemid) ~= "number" or type(itemnum) ~= "number" or itemid < 0 or itemnum < 0 then
      return ErrorCode.PRECHECK_TYPE_ERROR
    end
    local Data = self.data and self.data.Data
    if not Data then
      return ErrorCode.FAILED, "Data\230\152\175nil"
    end
    local statics = Data.statics
    if not statics then
      return ErrorCode.FAILED, "statics \230\178\161\228\184\156\232\165\191"
    end
    local ItemIdxUsed = 0
    for i, v in ipairs(statics) do
      if v.ItemID == itemid then
        v.ItemIdxUsed = (v.ItemIdxUsed or 0) + itemnum
        ItemIdxUsed = v.ItemIdxUsed
        break
      end
    end
    return ItemIdxUsed
  end,
  can_moneyback = function(self, ItemID, ItemNum, ItemIdxFrom, ItemIdxTo)
    local Data = self.data and self.data.Data
    if not Data then
      return ErrorCode.FAILED, "Data\230\152\175nil"
    end
    local statics = Data.statics
    if not statics then
      return ErrorCode.FAILED, "statics \230\178\161\228\184\156\232\165\191"
    end
    for i, v in ipairs(statics) do
      if v.ItemID == ItemID then
        local ItemIdxUsed = v.ItemIdxUsed or 0
        if ItemIdxFrom < ItemIdxUsed then
          return ErrorCode.FAILED, "\229\183\178\231\187\143\228\189\191\231\148\168\232\191\135\228\186\134"
        end
      end
    end
    if self:item_enough(ItemID, ItemNum) then
      return ErrorCode.OK
    else
      return ErrorCode.PRECHECK_ITEM_NOT_ENOUGH, "\233\129\147\229\133\183\231\154\132\230\149\176\233\135\143\228\184\141\229\164\159"
    end
  end,
  item_moneyback = function(self, itemid, itemnum)
    if type(itemid) ~= "number" or type(itemnum) ~= "number" or itemid < 0 or itemnum < 0 then
      return ErrorCode.PRECHECK_TYPE_ERROR
    end
    local Data = self.data and self.data.Data
    if not Data then
      return ErrorCode.FAILED, "Data\230\152\175nil"
    end
    local itemlist = Data.itemlist
    if not itemlist then
      return ErrorCode.FAILED, "itemlist \230\178\161\228\184\156\232\165\191"
    end
    local ok = false
    for i, v in ipairs(itemlist) do
      if v.ItemID == itemid and itemnum <= v.ItemNum then
        v.ItemNum = v.ItemNum - itemnum
        if v.ItemNum == 0 then
          table.remove(itemlist, i)
        end
        ok = true
        break
      end
    end
    if ok then
      local ItemIdxUsed = self:statics_item_consume(itemid, itemnum)
      return self:versionup(), ItemIdxUsed
    else
      return ErrorCode.FAILED, "\230\178\161\230\156\137\230\137\190\229\136\176\232\175\165\233\129\147\229\133\183,\230\136\150\232\128\133\232\175\165\233\129\147\229\133\183\228\184\141\229\164\159\228\186\134"
    end
  end,
  item_buy = function(self, itemid, itemnum)
    if type(itemid) ~= "number" or type(itemnum) ~= "number" or itemid < 0 or itemnum < 0 then
      return ErrorCode.PRECHECK_TYPE_ERROR
    end
    local Data = self.data and self.data.Data
    Data.itemlist = Data.itemlist or {}
    local obj
    for i, v in ipairs(Data.itemlist) do
      if v.ItemID == itemid then
        obj = v
        break
      end
    end
    if not obj then
      obj = {ItemID = itemid, ItemNum = 0}
      table.insert(Data.itemlist, obj)
    end
    obj.ItemNum = obj.ItemNum + itemnum
    local ItemIdx = self:statics_item_buy(itemid, itemnum)
    return self:versionup(), ItemIdx
  end,
  item_enough = function(self, itemid, itemnum)
    local Data = self.data and self.data.Data
    if not Data then
      return false
    end
    local itemlist = Data.itemlist
    if not itemlist then
      return false
    end
    for i, v in ipairs(itemlist) do
      if v.ItemID == itemid then
        return itemnum <= v.ItemNum
      end
    end
    return false
  end,
  item_consume = function(self, itemid, itemnum)
    if type(itemid) ~= "number" or type(itemnum) ~= "number" or itemid < 0 or itemnum < 0 then
      return ErrorCode.PRECHECK_TYPE_ERROR
    end
    local Data = self.data and self.data.Data
    if not Data then
      return ErrorCode.FAILED, "Data\230\152\175nil"
    end
    local itemlist = Data.itemlist
    if not itemlist then
      return ErrorCode.FAILED, "itemlist \230\178\161\228\184\156\232\165\191"
    end
    local ok = false
    for i, v in ipairs(itemlist) do
      if v.ItemID == itemid and itemnum <= v.ItemNum then
        v.ItemNum = v.ItemNum - itemnum
        if v.ItemNum == 0 then
          table.remove(itemlist, i)
        end
        ok = true
        break
      end
    end
    if ok then
      local ItemIdxUsed = self:statics_item_consume(itemid, itemnum)
      return self:versionup(), ItemIdxUsed
    else
      return ErrorCode.FAILED, "\230\178\161\230\156\137\230\137\190\229\136\176\232\175\165\233\129\147\229\133\183,\230\136\150\232\128\133\232\175\165\233\129\147\229\133\183\228\184\141\229\164\159\228\186\134"
    end
  end
}, class.BaseForServerAndClient)
class.define("DeveloperForServerAndClient", {}, class.BaseForServerAndClient)
