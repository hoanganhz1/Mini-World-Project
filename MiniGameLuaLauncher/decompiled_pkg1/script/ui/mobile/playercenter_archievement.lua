local m_Archievement_TypeMap = {
  {
    taskId = 1001,
    taskType = "daemon_hunter",
    name = "\231\140\142\233\173\148\232\128\133",
    param_add = true,
    param_count = false,
    param_pos = true
  },
  {
    taskId = 1002,
    taskType = "treasures_hunter",
    name = "\229\174\157\232\151\143\231\140\142\230\137\139",
    param_add = true,
    param_count = false,
    param_pos = true
  },
  {
    taskId = 1003,
    taskType = "survival_expert",
    name = "\231\148\159\229\173\152\232\190\190\228\186\186",
    param_add = false,
    param_count = true,
    param_pos = false
  },
  {
    taskId = 1004,
    taskType = "extremity_god",
    name = "\230\158\129\233\153\144\230\136\152\231\165\158",
    param_add = true,
    param_count = false,
    param_pos = true
  },
  {
    taskId = 1005,
    taskType = "mystery_gift",
    name = "\231\165\158\231\167\152\231\164\188\231\137\169/\231\165\158\231\167\152\230\131\138\229\150\156",
    param_add = true,
    param_count = false,
    param_pos = false
  },
  {
    taskId = 1006,
    taskType = "gold_celeb",
    name = "\233\135\145\231\137\140\231\189\145\231\186\162",
    param_add = false,
    param_count = true,
    param_pos = false
  },
  {
    taskId = 1007,
    taskType = "appreciate_expert",
    name = "\233\137\180\232\181\143\229\164\167\229\184\136",
    param_add = false,
    param_count = true,
    param_pos = false
  },
  {
    taskId = 1008,
    taskType = "happy_partner",
    name = "\229\191\171\228\185\144\229\176\143\228\188\153\228\188\180",
    param_add = false,
    param_count = true,
    param_pos = false
  },
  {
    taskId = 1009,
    taskType = "super_star",
    name = "\232\182\133\231\186\167\230\152\142\230\152\159",
    param_add = false,
    param_count = true,
    param_pos = false
  },
  {
    taskId = 1010,
    taskType = "like_friendship",
    name = "\231\130\185\232\181\158\228\185\139\228\186\164",
    param_add = false,
    param_count = true,
    param_pos = false
  },
  {
    taskId = 1011,
    taskType = "green_house",
    name = "\231\187\191\232\137\178\229\174\182\229\155\173/\230\137\139\231\149\153\228\189\153\233\166\153",
    param_add = true,
    param_count = false,
    param_pos = false
  },
  {
    taskId = 1012,
    taskType = "deinsectization_expert",
    name = "\233\153\164\232\153\171\229\183\167\230\137\139",
    param_add = true,
    param_count = false,
    param_pos = false
  },
  {
    taskId = 1013,
    taskType = "encyclopaedia",
    name = "\231\153\190\231\167\145\229\133\168\228\185\166/\230\148\182\232\151\143\233\166\134\233\149\191",
    param_add = false,
    param_count = true,
    param_pos = false
  },
  {
    taskId = 1014,
    taskType = "harvest",
    name = "\229\164\167\228\184\176\230\148\182/\232\128\149\232\128\152\228\184\142\230\148\182\232\142\183",
    param_add = true,
    param_count = false,
    param_pos = false
  },
  {
    taskId = 1015,
    taskType = "thrive",
    name = "\232\140\129\229\163\174\230\136\144\233\149\191",
    param_add = false,
    param_count = true,
    param_pos = false
  },
  {
    taskId = 1016,
    taskType = "fully_assembled",
    name = "\229\133\168\229\145\152\233\155\134\231\187\147",
    param_add = false,
    param_count = true,
    param_pos = false
  },
  {
    taskId = 1017,
    taskType = "strong",
    name = "\229\188\186\229\164\167\229\166\130\230\136\145",
    param_add = false,
    param_count = true,
    param_pos = false
  },
  {
    taskId = 1018,
    taskType = "transfiguration",
    name = "\229\141\142\228\184\189\229\143\152\232\186\171",
    param_add = false,
    param_count = true,
    param_pos = false
  },
  {
    taskId = 1019,
    taskType = "beast_train",
    name = "\233\169\175\229\133\189\233\171\152\230\137\139",
    param_add = false,
    param_count = true,
    param_pos = false
  },
  {
    taskId = 1020,
    taskType = "wardrobe",
    name = "\231\153\190\229\143\152\232\161\163\230\169\177",
    param_add = false,
    param_count = true,
    param_pos = false
  },
  {
    taskId = 1021,
    taskType = "who_am_i",
    name = "\230\136\145\230\152\175\232\176\129\239\188\159",
    param_add = true,
    param_count = false,
    param_pos = false
  },
  {
    taskId = 1022,
    taskType = "day_day_up",
    name = "\229\164\169\229\164\169\229\144\145\228\184\138",
    param_add = true,
    param_count = false,
    param_pos = false
  }
}
local m_PlayerCenter_Archievement = {
  func = {
    data = {
      fileKey = "playercenter_archivement"
    },
    Report2Server = function(self, _type, _param, _callback)
      print("Report2Server:")
      print("_type:", _type, ", param: ", _param)
      _param = _param or {}
      local url_param = ""
      local bIsNeedReport = false
      local playerUin
      if _param and _param.uin and _param.uin > 0 then
        playerUin = _param.uin
      end
      for i = 1, #m_Archievement_TypeMap do
        if _type == m_Archievement_TypeMap[i].taskId then
          print("OK:")
          local item = m_Archievement_TypeMap[i]
          print(item)
          url_param = url_param .. "&" .. item.taskType .. "=1"
          if item.param_add then
            local add = _param and _param.add or 1
            url_param = url_param .. "&add=" .. add
          end
          if item.param_count and _param.count then
            url_param = url_param .. "&count=" .. _param.count
          end
          if item.param_pos and _param.pos then
            url_param = url_param .. "&pos=" .. _param.pos
          end
          if _param.test then
            url_param = url_param .. "&test=" .. _param.test
          end
          print("url_param:")
          print(url_param)
          bIsNeedReport = true
          break
        end
      end
      if ns_version and ns_version.proxy_url then
        print("ns_version.proxy_url = " .. ns_version.proxy_url)
        if bIsNeedReport then
          url = g_http_common .. "/miniw/achieve?"
          url_param = "act=" .. "set_achieve_task" .. url_param .. "&"
          url_param = url_param .. http_getS1() .. "&" .. "user_action=" .. "achieve"
          if playerUin then
            url_param = url_param .. "&" .. "op_uin=" .. playerUin
          end
          local encodekey = ""
          if ns_version.ach_check_param_cfg and ns_version.ach_check_param_cfg.check_key ~= "" then
            encodekey = XorEncrypt(ns_version.ach_check_param_cfg.check_key)
          end
          local res = split(url_param, "&")
          table.sort(res)
          local new_url_param = ""
          for i = 1, #res do
            if i ~= #res then
              new_url_param = new_url_param .. res[i] .. "&"
            else
              new_url_param = new_url_param .. res[i]
            end
          end
          local md5 = gFunc_getmd5(new_url_param .. encodekey)
          url = url .. new_url_param .. "&auth=" .. md5
          print("url=" .. url)
          
          local function callback(ret, _param)
            print("Report2Server_callback:")
            print(ret)
            if ret and ret.ret == 0 then
              print("OK:")
              if not _param or _param._type == 1002 then
              end
            end
          end
          
          _callback = _callback or callback
          _param._type = _type
          ns_http.func.rpc(url, _callback, _param, nil, true)
        end
      else
        print("error:IP\233\133\141\231\189\174\230\150\135\228\187\182\230\139\137\229\143\150\229\164\177\232\180\165")
        return
      end
    end,
    checkRoleInfo = function(self)
      print("checkRoleInfo:")
      local t_StorePlayerModel = {
        1,
        2,
        8,
        7,
        6,
        4,
        9,
        10,
        5,
        3
      }
      local count = 0
      local maxRoleLv = 0
      for i = 1, #t_StorePlayerModel do
        local genuisLv = AccountManager:getAccountData():getGenuisLv(i)
        if 0 <= genuisLv then
          count = count + 1
          print("genuisLv = ", genuisLv)
          maxRoleLv = maxRoleLv + genuisLv
        else
          print("\230\156\170\232\167\163\233\148\129: i = ", i)
        end
      end
      print("count = ", count)
      if 0 < count then
        self:compareWithCache(1016, count, "roleCount")
      end
      print("maxRoleLv = ", maxRoleLv)
      if 0 < maxRoleLv then
        self:compareWithCache(1017, maxRoleLv, "maxRoleLv")
      end
    end,
    checkSkinInfo = function(self)
      print("checkSkinInfo:")
      local skinNum = RoleSkinCsv:getNum()
      local skinCount = 0
      for i = 1, skinNum do
        local skinDef = RoleSkinCsv:getByIndex(i - 1)
        if skinDef then
          local skinTime = AccountManager:getAccountData():getSkinTime(skinDef.ID)
          if skinTime < 0 then
            print("skinDef.Name:", skinDef.Name)
            skinCount = skinCount + 1
          end
        end
      end
      local k = self.data.fileKey
      local cacheInfo = getkv(k, k) or {}
      print("cacheInfo1:", cacheInfo)
      if 0 < skinCount then
        self:compareWithCache(1018, skinCount, "skinCount")
      end
    end,
    checkAvatorSkinInfo = function(self)
      print("checkAvatorSkinInfo:")
      threadpool:work(function()
        local avatorPartCount = 0
        avatorPartCount = AccountManager:avatar_skin_count()
        print("checkAvatorSkinInfo:333")
        if avatorPartCount and 0 < avatorPartCount then
          self:compareWithCache(1020, avatorPartCount, "avatorPartCount")
        end
      end)
    end,
    checkHorseInfo = function(self)
      print("checkHorseInfo:")
      local num = DefMgr:getStoreHorseNum()
      local houseCount = 0
      local BaseHorseIdList = {}
      for i = 1, num do
        local storeHorseDef = DefMgr:getStoreHorseByIndex(i - 1)
        if storeHorseDef then
          local id = storeHorseDef.BaseHorseID
          if BaseHorseIdList and BaseHorseIdList[id] then
            print("\229\183\178\231\187\143\231\174\151\232\191\135\228\184\128\230\172\161:id=", id)
          else
            local level = AccountManager:getAccountData():getHorseLevel(id)
            print("horse id=", id, "level = ", level)
            BaseHorseIdList[id] = true
            if 0 <= level then
              print("\232\167\163\233\148\129\228\186\134:")
              houseCount = houseCount + 1
            end
          end
        end
      end
      print("houseCount = ", houseCount)
      self:compareWithCache(1019, houseCount, "houseCount")
    end,
    checkStoreInfo = function(self)
      print("checkStoreInfo:")
      self:checkRoleInfo()
      self:checkSkinInfo()
      self:checkHorseInfo()
      self:checkAvatorSkinInfo()
    end,
    checkFriendInfo = function(self, friendCount, fansCount, expert)
      print("checkFriendInfo:")
      print("friendCount = ", friendCount, ", fansCount = ", fansCount, ", expert = ", expert)
      if 0 < friendCount then
        self:compareWithCache(1008, friendCount, "friendCount")
      end
      if 0 < friendCount then
        self:compareWithCache(1009, fansCount, "fansCount")
      end
      local stat = expert and expert.stat or 0
      local level = expert and expert.level or 0
      print("checkFriendInfo:expert: expert = ", expert)
      if stat == 2 then
        self:compareWithCache(1007, level, "expertLevel")
      end
    end,
    checkLoginCount = function(self)
      print("checkLoginCount:")
      local date = os.date("*t", os.time())
      print(date)
      if date then
        local loginTime = date.year + date.month + date.day
        self:compareWithCache(1022, loginTime, "loginTime")
      end
    end,
    checkChosenMapCount = function(self, chosenMapCount)
      print("checkChosenMapCount:")
      if 0 < chosenMapCount then
        self:compareWithCache(1006, chosenMapCount, "chosenMapCount")
      end
    end,
    checkPlaneLevel = function(self, level)
      print("checkPlaneLevel:", level)
      if 0 < level then
        self:compareWithCache(1015, level, "plantLevel")
      end
    end,
    checkHandbookCount = function(self)
      threadpool:work(function()
        threadpool:wait(1)
        local handbookCount = getUnlockedBookSum()
        print("checkHandbookCount:, handbookCount = ", handbookCount)
        if 0 < handbookCount then
          self:compareWithCache(1013, handbookCount, "handbookCount")
        end
      end)
    end,
    compareWithCache = function(self, _type, curCount, cacheKey)
      print("compareWithCache:")
      print("uin = ", AccountManager:getUin())
      local k = self.data.fileKey
      local cacheInfo = getkv(k, k) or {}
      print(_type, curCount, cacheKey, cacheInfo)
      local timeKey = cacheKey .. "_lasttime"
      local lasttime = cacheInfo[timeKey] or 0
      local nowtime = os.time()
      if 259200 < nowtime - lasttime then
        print("\230\184\133\231\144\134\231\188\147\229\173\152:")
        cacheInfo[cacheKey] = 0
        cacheInfo[timeKey] = nowtime
      end
      local cacheCount = cacheInfo[cacheKey] or 0
      cacheCount = tonumber(cacheCount)
      print("cacheCount = ", cacheCount)
      if 0 < curCount and curCount ~= cacheCount then
        print("111:")
        local _param = {count = curCount, test = 1}
        
        local function callback(ret, userdata)
          if ret and ret.ret == 0 then
            print("222:successful:")
            cacheInfo[cacheKey] = curCount
            setkv(k, cacheInfo, k)
            print("cacheKey = ", cacheKey)
            print("cacheInfo2:", cacheInfo)
          end
        end
        
        self:Report2Server(_type, _param, callback)
      end
    end,
    clearkvCache = function(self)
      print("clearkvCache:")
      local k = self.data.fileKey
      local cacheInfo = getkv(k, k) or {}
      print(cacheInfo)
      clearkv(k, k)
      local cacheInfo = getkv(k, k) or {}
      print(cacheInfo)
    end,
    canChestReport = function(self, pos)
      print("checkChest:")
      if not pos then
        print("pos\230\178\161\229\128\188:")
        return false
      end
      local canReport = true
      local cacheKey = "chestPosList"
      local k = self.data.fileKey
      local cacheInfo = getkv(k, k) or {}
      print("cacheInfo1:", cacheInfo)
      if cacheInfo and cacheInfo[cacheKey] then
        for i = 1, #cacheInfo[cacheKey] do
          if pos == cacheInfo[cacheKey][i] then
            print("111: dont report chest:")
            canReport = false
            break
          end
        end
      else
        print("333:")
        canReport = true
      end
      if canReport then
        self:saveChestCache(pos)
      end
      return canReport
    end,
    saveChestCache = function(self, pos)
      print("saveChestCache:")
      if not pos then
        return
      end
      local cacheKey = "chestPosList"
      local k = self.data.fileKey
      local cacheInfo = getkv(k, k) or {}
      print("cacheInfo1:", cacheInfo)
      cacheInfo[cacheKey] = cacheInfo[cacheKey] or {}
      table.insert(cacheInfo[cacheKey], pos)
      setkv(k, cacheInfo, k)
      print("cacheInfo2:", cacheInfo)
    end,
    checkReward = function(self, task_id)
      print("checkReward: task_id = ", task_id)
      if task_id and 0 < task_id then
        print("checkReward:\231\165\158\231\167\152\231\164\188\231\137\169\230\149\176\233\135\143+1:")
        local _type = 1005
        local _add = 1
        local threshold = 3
        local cacheKey = "Reward"
        self:checkTotalAdd(_type, _add, threshold, cacheKey)
      end
    end,
    checkTotalAdd = function(self, _type, _add, threshold, cacheKey, onlyReport)
      print("checkTotalAdd:", _type, add, threshold, cacheKey, onlyReport)
      local k = self.data.fileKey
      local cacheInfo = getkv(k, k) or {}
      local value = cacheInfo[cacheKey] or 0
      value = value + _add
      print("reward value = " .. value)
      if onlyReport then
        print("onlyReport111:")
      end
      
      local function callback(ret, userdata)
        if ret and ret.ret == 0 then
          print("checkTotalAdd:successful:")
          cacheInfo[cacheKey] = 0
          setkv(k, cacheInfo, k)
        end
      end
      
      if 0 < value and (threshold <= value or onlyReport) then
        print("need report:")
        local _param = {add = value}
        self:Report2Server(_type, _param, callback)
      else
        print("do not need report:")
        cacheInfo[cacheKey] = value
        setkv(k, cacheInfo, k)
      end
    end,
    checkTotalAdd_OnlyReport = function(self)
      print("checkTotalAdd_OnlyReport:")
      self:checkTotalAdd(1011, 0, 5, "homechest_water", true)
      self:checkTotalAdd(1012, 0, 3, "homechest_monster", true)
      self:checkTotalAdd(1014, 0, 5, "homechest_fruit", true)
      self:checkTotalAdd(1005, 0, 3, "Reward", true)
    end,
    checkRealname = function(self)
      print("checkRealname:")
      if AccountManager.idcard_info then
        local idCardInfo = AccountManager:idcard_info()
        if idCardInfo == nil then
        else
          print("checkRealname:ok:")
          local k = self.data.fileKey
          local cacheInfo = getkv(k, k) or {}
          local cacheKey = "RealName"
          local value = cacheInfo[cacheKey] or 0
          local date = os.date("*t", os.time())
          print(date)
          if date then
            local now = date.year + date.month + date.day
            if now ~= value then
              print("\228\184\138\230\138\165\229\174\158\229\144\141\232\174\164\232\175\129:")
              local _param = {add = 1}
              self:Report2Server(1021, _param)
              cacheInfo[cacheKey] = now
              setkv(k, cacheInfo, k)
            else
            end
          end
        end
      end
    end
  }
}

function ArchievementGetInstance()
  print("ArchievementGetInstance:")
  return m_PlayerCenter_Archievement
end
