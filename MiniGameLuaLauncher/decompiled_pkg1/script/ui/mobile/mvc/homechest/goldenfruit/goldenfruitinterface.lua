GOLDENFRUIT_ENUM = {
  PRIZE_TYPE = {
    ITEM = 1,
    SKIN = 2,
    HORSE = 3
  },
  SPECIAL_ITEM = {BEAN = 10000, EXP = 10001},
  PRIZE_RANK = {
    HIGH = 1,
    MIDDLE = 2,
    NORMAL = 3
  },
  HOME_TIPCOLOR = {
    [1] = "f3b122",
    [2] = "b246f7",
    [3] = "39adff"
  },
  CURRENCY_TYPE = {BEAN = 1, COIN = 2}
}
GoldenFruitDetailInterface = {
  isInited = false,
  define = {
    goldenFruitUI = "HomeChestFrameFruit100",
    posDef = {
      0,
      -100,
      -194,
      -285,
      -375,
      -455
    }
  },
  config = {},
  data = {
    fruitNum = 0,
    lastRequirePos1 = 0,
    lastRequirePos2 = 0,
    tryRequireTimes = 0,
    cMainPagePlayTips = 0,
    cache = {
      timestamp = 0,
      filename = "goldenfruitinterface",
      key_requirepos = "requirepos"
    },
    nCurEnabledFruitsID = -1
  }
}
local deep_copy

function deep_copy(obj, b_tpl)
  if type(obj) == "table" then
    if obj.__cls__ == "class" then
    elseif (type(obj.get) == "function" or type(obj.set) == "function" or obj.pre or obj.post) and not b_tpl then
    else
      local ret = {}
      for k, v in pairs(obj) do
        if b_tpl then
          if k ~= "trace" and k ~= "pre" and k ~= "post" then
            ret[k] = deep_copy(v)
          end
        else
          ret[k] = deep_copy(v)
        end
      end
      return ret
    end
  elseif type(obj) == "number" or type(obj) == "string" or type(obj) == "boolean" then
    return obj
  end
end

function GoldenFruitDetailInterface:Init()
  if not self.isInited then
    self.isInited = true
    self.config = {}
    self.config.startTime = 0
    self.config.endTime = 0
    self.config.lobbyTipSwitch = true
    self.config.homechestTipSwitch = true
    self.config.pullPrizeTimeInterval = 120
    self.config.pullPrizeMaxNum = 20
    self.config.tipswitch = {}
    self.config.fruitInfo = {}
    self.config.fruitInfo.highestItemId = 20031
    self.config.fruitInfo.highestItemType = 2
    self.config.fruitInfo.highestItemDefID = 22
    self.config.fruitInfo.highestItemHorseLevel = 2
    self.config.fruitInfo.name = ""
    self.config.fruitInfo.desc = ""
    self.config.fruitInfo.rewarddesc = ""
    self.config.fruitInfo.currency_type = GOLDENFRUIT_ENUM.CURRENCY_TYPE.COIN
    self.config.fruitInfo.price = 10
    self.config.fruitInfo.price10 = 100
    self.config.fruitInfo.IconId = 0
    self.config.originalTipInterval = 10
    self.config.probabilityInfo = {}
    self.config.previewPrizeList = {}
    self.config.prizePlayers = {}
    self.config.prizePlayers_Lobby = {}
    self.config.prizePlayers_Home = {}
    self.data.lobbyframe = getglobal("MiniLobbyFrame")
    self.data.homechestframe = getglobal("HomeChestFrame")
    self.data.notNeedTickFrames = {}
    self.data.notNeedTickFramesUI = {
      "HomeChestFrameFruitInfo",
      "OpenFruitFrame",
      "GoldenFruitPrizeFrame",
      "GoldenFruitDetail",
      "GoldenFruitEffectFrame",
      "PokedexFrame",
      "BeanConvertFrame"
    }
    for i = 1, #self.data.notNeedTickFramesUI do
      table.insert(self.data.notNeedTickFrames, self.data.notNeedTickFramesUI[i])
    end
    self.data.curTipIndexLobby = 0
    self.data.curTipIndexHome = 0
    self.data.curTickForPrizePlayers = 0
    self.timer = {}
    self.timer.isRun = false
    self.lobbyTip = {}
    self.lobbyTip.TickStep = 6
    self.lobbyTip.offset = 10
    self.lobbyTip.uiobj = getglobal("MiniLobbyFrameBottomNoticeText")
    self.lobbyTip.uiwidth = 1000
    self.lobbyTip.priseList = {}
    self.homeTip = {}
    self.homeTip.timeInterval = 4
    self.homeTip.timer_gid = 0
    self.homeTip.priseList = {}
  end
  self:PullConfig()
end

function GoldenFruitDetailInterface:PullConfig()
  print("GoldenFruitDetailInterface:PullConfig:")
  
  local function callback(ret)
    print(ret)
    local httpData = ret.fruits
    local curVersion = GetClientInfo():GetClientVersion()
    self.data.nCurEnabledFruitsID = -1
    for i = 1, 5 do
      local key = "fruits" .. i
      if ret[key] then
        print("key = ", key)
        print("version_min = ", ret[key].version_min)
        print("version_max = ", ret[key].version_max)
        local version_min = ret[key].version_min and GetClientInfo():clientVersionFromStr(ret[key].version_min) or 0
        local version_max = ret[key].version_max and GetClientInfo():clientVersionFromStr(ret[key].version_max) or 1000000
        if curVersion >= version_min and curVersion <= version_max then
          print("enable key:", key)
          httpData = ret[key]
          self.data.nCurEnabledFruitsID = i
          break
        end
      end
    end
    if self.data.nCurEnabledFruitsID < 0 and ret.fruits then
      print("check fruits:")
      local version_min = ret.fruits.version_min and GetClientInfo():clientVersionFromStr(ret.fruits.version_min) or 0
      local version_max = ret.fruits.version_max and GetClientInfo():clientVersionFromStr(ret.fruits.version_max) or 1000000
      if curVersion >= version_min and curVersion <= version_max then
        print("enable key fruits")
        self.data.nCurEnabledFruitsID = 0
      end
    end
    if httpData and "table" == type(httpData) and next(httpData) then
      self.config.startTime = httpData.start_time and getTimeByString(httpData.start_time) or 0
      self.config.endTime = httpData.end_time and getTimeByString(httpData.end_time) or 0
      self.config.fruitInfo.price = httpData.pay_one or 0
      self.config.fruitInfo.price10 = httpData.pay_ten or 0
      local lang = get_game_lang()
      local namekey = "name_" .. lang
      local desckey = "desc_" .. lang
      local prizekey = "rewarddesc_" .. lang
      self.config.fruitInfo.name = httpData[namekey] or "\230\156\170\233\133\141\231\189\174\229\144\141\231\167\176:" .. namekey
      self.config.fruitInfo.desc = httpData[desckey] or "\230\156\170\233\133\141\231\189\174\230\143\143\232\191\176:" .. desckey
      self.config.fruitInfo.rewarddesc = httpData[prizekey] or "\230\156\170\233\133\141\231\189\174\229\165\150\229\138\177\230\143\143\232\191\176:" .. prizekey
      self.config.fruitInfo.IconId = httpData.IconId or self.config.fruitInfo.IconId
      self.config.originalTipInterval = httpData.originalTipInterval or self.config.originalTipInterval
      self.config.lobbyTipSwitch = true
      self.config.homechestTipSwitch = true
      self.config.tipswitch = httpData.tipswitch
      self:GetCurLangLoopTipsSwitchState()
      self.config.pullPrizeTimeInterval = httpData.pullPrizeTimeInterval or self.config.pullPrizeTimeInterval
      print("**********************config*******************************")
      print(self.config)
      local _rank = 0
      local _itemId = 0
      self.config.previewPrizeList = {}
      self.config.fruitInfo.highestItemId = 0
      if httpData.rewardconf and httpData.rewardconf[1] then
        local curVersionRewardConf = httpData.rewardconf
        for i = 1, #curVersionRewardConf do
          local node = {}
          local data = curVersionRewardConf[i]
          print(data)
          node.itemId = data.itemid
          node.itemNum = data.num
          node.probability = self:TostringAndDeleteInvalid0(data.probability)
          node.rank = data.level
          if data.type and data.def_id then
            node.type = data.type
            node.def_id = data.def_id
            node.horse_level = data.horse_level
          else
          end
          table.insert(self.config.previewPrizeList, node)
          print("data.probability:", data.probability)
          print("str: data.probability:", tostring(data.probability))
          if _rank < node.rank then
            _rank = node.rank
            _itemId = node.itemId
          end
        end
        print(self.config.previewPrizeList[1])
        self.config.fruitInfo.highestItemId = self.config.previewPrizeList[1] and self.config.previewPrizeList[1].itemId or 0
        self.config.fruitInfo.highestItemDefID = self.config.previewPrizeList[1] and self.config.previewPrizeList[1].def_id or 0
        self.config.fruitInfo.highestItemType = self.config.previewPrizeList[1] and self.config.previewPrizeList[1].type or 0
        self.config.fruitInfo.highestItemHorseLevel = self.config.previewPrizeList[1] and self.config.previewPrizeList[1].horse_level or 1
      end
      print("*******************previewPrizeList**********************************")
      print(self.config.previewPrizeList)
      self.config.probabilityInfo = httpData.probability
      print("*******************config_probability**********************************")
      print(self.config.probabilityInfo)
      local canShow = self:CheckCanShow()
      if canShow and not self.timer.isRun then
        self.data.curTickForPrizePlayers = 0
        self:StartTimer()
        self:PullPrizePlayersInfo("lobby")
        self:PullPrizePlayersInfo("home")
      end
      if getglobal("HomeChestFrame"):IsShown() and getglobal("HomeChestFrameFruit2"):IsShown() and self.data.fruitNum and 0 < self.data.fruitNum then
        local param = {}
        param.isMyselfHome = true
        param.fruitNum = self.data.fruitNum
        self:UpdateGolderFruit(param)
      end
      self:UpdateFruitIcon()
    end
  end
  
  if ns_garden and ns_garden.fruits and check_apiid_ver_conditions(ns_garden.fruits) then
    print("OK:")
    callback(ns_garden)
  end
end

function GoldenFruitDetailInterface:UpdateFruitIcon(IconId)
  local IconId = self.config.fruitInfo.IconId
  if IconId and 0 < IconId then
    local filename = "items/fruit_activity" .. IconId .. ".png"
    getglobal("HomeChestFrameFruit100Icon"):SetTexture(filename)
    if GetInst("UIManager"):GetCtrl("GoldenFruitDetail") then
      getglobal("GoldenFruitDetailTitleFrameIcon"):SetTexture(filename)
      getglobal("GoldenFruitEffectFrameOpenBtnIcon"):SetTexture(filename)
    end
  end
end

function GoldenFruitDetailInterface:PullPrizePlayersInfo(strType, notuse_cache)
  print("PullPrizePlayersInfo:")
  
  local function callback(ret, tp, usecache)
    print("PullPrizePlayersInfo:callback:strType = ", strType)
    print(ret)
    local curtime = os.time()
    if not usecache then
      if tp == 1 then
        if not g_HttpMergeData.get_fruit_noti_1 then
          g_HttpMergeData.get_fruit_noti_1 = {}
        end
        g_HttpMergeData.get_fruit_noti_1.data = ret
        g_HttpMergeData.get_fruit_noti_1.time = curtime
      else
        if not g_HttpMergeData.get_fruit_noti_2 then
          g_HttpMergeData.get_fruit_noti_2 = {}
        end
        g_HttpMergeData.get_fruit_noti_2.data = ret
        g_HttpMergeData.get_fruit_noti_2.time = curtime
      end
    end
    if ret and ret.pos and ret.notis then
      local tempNotis = {}
      for i = #ret.notis, 1, -1 do
        table.insert(tempNotis, ret.notis[i])
      end
      print("tempNotis:")
      print(tempNotis)
      local tempPrizePlayerList = {}
      for i = 1, #ret.notis do
        local notice = tempNotis[i]
        local _, _, name, itemId, num, rank = string.find(notice, "(.+),(.+),(.+),(.+)")
        local node = {}
        node.name = name and unescape(name) or ""
        node.itemId = itemId and tonumber(itemId) or 0
        node.itemNum = num and tonumber(num) or 0
        node.rank = rank and tonumber(rank) or 2
        table.insert(tempPrizePlayerList, node)
      end
      if strType == "lobby" then
        self.data.lastRequirePos1 = ret.pos
        self.config.prizePlayers_Lobby = tempPrizePlayerList
        self.data.curTipIndexLobby = 0
        if self.data.lobbyframe:IsShown() and self.data.curTipIndexLobby == 0 then
          self:PlayNextPrizeInfo()
        end
      else
        self.data.lastRequirePos2 = ret.pos
        self.config.prizePlayers_Home = tempPrizePlayerList
        self.data.curTipIndexHome = 0
      end
    end
  end
  
  local url_func = "get_fruit_noti_1"
  local tp = 1
  local lastRequirePos = self.data.lastRequirePos1
  if strType == "lobby" then
    url_func = "get_fruit_noti_1"
    tp = 1
    lastRequirePos = self.data.lastRequirePos1
  else
    url_func = "get_fruit_noti_2"
    tp = 2
    lastRequirePos = self.data.lastRequirePos2
  end
  local url_ = g_http_root_map .. "/miniw/php_cmd?act=" .. url_func .. "&pos=" .. lastRequirePos
  url_ = url_ .. "&" .. http_getS1()
  if tp == 1 then
    if g_HttpMergeData.get_fruit_noti_1 and g_HttpMergeData.get_fruit_noti_1.data and not notuse_cache then
      if type(g_HttpMergeData.get_fruit_noti_1.data) == "string" then
        g_HttpMergeData.get_fruit_noti_1.data = safe_string2table(g_HttpMergeData.get_fruit_noti_1.data)
      end
      callback(g_HttpMergeData.get_fruit_noti_1.data, tp, true)
    else
      ns_http.func.rpc(url_, callback, tp, nil, true)
    end
  elseif g_HttpMergeData.get_fruit_noti_2 and g_HttpMergeData.get_fruit_noti_2.data and not notuse_cache then
    if type(g_HttpMergeData.get_fruit_noti_2.data) == "string" then
      g_HttpMergeData.get_fruit_noti_2.data = safe_string2table(g_HttpMergeData.get_fruit_noti_2.data)
    end
    callback(g_HttpMergeData.get_fruit_noti_2.data, tp, true)
  else
    ns_http.func.rpc(url_, callback, tp, nil, true)
  end
end

function GoldenFruitDetailInterface:CheckPrizePlayerInfo()
  if self:CheckCanShow() then
    local length = #self.config.prizePlayers_Lobby
    if self.config.prizePlayers_Lobby and 0 < length and length >= self.data.curTipIndexLobby then
      return true
    end
  end
  return false
end

function GoldenFruitDetailInterface:PlayNextPrizeInfo()
  if self.config.lobbyTipSwitch then
    local length = #self.config.prizePlayers_Lobby
    self.data.curTipIndexLobby = self.data.curTipIndexLobby + 1
    if self.data.curTipIndexLobby <= 0 then
      self.data.curTipIndexLobby = 1
    end
    if length <= self.data.curTipIndexLobby then
      self:PullPrizePlayersInfo("lobby")
    end
    if length < self.data.curTipIndexLobby then
      activeMiniLobbyRotateNitice()
      return
    end
    if self.data.cMainPagePlayTips % self.config.originalTipInterval == 0 then
      activeMiniLobbyRotateNitice()
      self.data.cMainPagePlayTips = self.data.cMainPagePlayTips + 1
    end
    local curPlayer = self.config.prizePlayers_Lobby[self.data.curTipIndexLobby]
    if curPlayer then
      local text = self:makeShowText(curPlayer)
      local uiobj = self.lobbyTip.uiobj
      print("PlayNextPrizeInfo:text = ", text)
      uiobj:resizeRect(uiobj:GetTextExtentWidth(text), 26)
      uiobj:SetText(text, 77, 132, 131)
      uiobj:SetDispPosX(-750)
      uiobj:SetWidth(580)
      self.data.cMainPagePlayTips = self.data.cMainPagePlayTips + 1
      if not uiobj:IsShown() then
        uiobj:Show()
      end
      self:PrintPrizePlayers("lobby")
    end
  end
end

function GoldenFruitDetailInterface:PlayNextPrizeInfo_Home()
  if self.config.homechestTipSwitch then
    local length = #self.config.prizePlayers_Home
    self.data.curTipIndexHome = self.data.curTipIndexHome + 1
    print("PlayNextPrizeInfo:length = ", length, ", index = ", self.data.curTipIndexHome)
    if self.data.curTipIndexHome <= 0 then
      self.data.curTipIndexHome = 1
    end
    if length <= self.data.curTipIndexHome then
      self:PullPrizePlayersInfo("home")
    end
    if length < self.data.curTipIndexHome then
      return
    end
    local curPlayer = self.config.prizePlayers_Home[self.data.curTipIndexHome]
    if curPlayer then
      local text = self:makeShowText(curPlayer)
      local color = GOLDENFRUIT_ENUM.HOME_TIPCOLOR[curPlayer.rank]
      text = "#c" .. color .. text .. "#n"
      ShowGameTips(text, 3)
      self:PrintPrizePlayers("home")
    end
  end
end

function GoldenFruitDetailInterface:ResetTimer_Home()
  local gid = self.homeTip.timer_gid or 0
  if 0 < gid then
    threadpool:reset(gid)
  end
end

function GoldenFruitDetailInterface:InsertMyPrizeInfo(strType, prizeInfo)
  print("InsertMyPrizeInfo:strType = ", strType)
  print(prizeInfo)
  if prizeInfo then
    local playerInfo = {}
    local nickname = getglobal("HomeChestFrameRoleInfoName"):GetText()
    playerInfo.name = nickname
    playerInfo.itemId = prizeInfo.itemId
    playerInfo.itemNum = prizeInfo.itemNum
    playerInfo.rank = prizeInfo.rank
    if prizeInfo.rank == GOLDENFRUIT_ENUM.PRIZE_RANK.HIGH or prizeInfo.rank == GOLDENFRUIT_ENUM.PRIZE_RANK.MIDDLE then
      local desc = {}
      local curIndex = 1
      if strType == "lobby" then
        desc = self.config.prizePlayers_Lobby
        if self.data.curTipIndexLobby > #desc then
          self.data.curTipIndexLobby = #desc
        end
        curIndex = self.data.curTipIndexLobby
      else
        desc = self.config.prizePlayers_Home
        if self.data.curTipIndexHome > #desc then
          self.data.curTipIndexHome = #desc
        end
        curIndex = self.data.curTipIndexHome
      end
      if curIndex < #desc then
        table.insert(desc, curIndex + 1, playerInfo)
      end
    end
  end
end

function GoldenFruitDetailInterface:UpdateGolderFruit(param)
  repeat
    local posDef = self.define.posDef
    local goldenFruitUI = self.define.goldenFruitUI
    local canShow = self:CheckCanShow()
    local fruitNum = param.fruitNum
    local firstFruit = getglobal("HomeChestFrameFruit1")
    local goldenFruit = getglobal(goldenFruitUI)
    self.data.fruitNum = fruitNum
    if param and param.isMyselfHome == false then
      goldenFruit:Hide()
      return
    end
    goldenFruit:Show()
    getglobal("HomeChestFrameFruit100RipeUvA"):Hide()
    getglobal("HomeChestFrameFruit100Icon"):SetTextureHuiresXml("ui/mobile/texture0/lottery.xml")
    getglobal("HomeChestFrameFruit100Icon"):SetTexUV("icon_entrance_ck")
    fruitNum = fruitNum + 1
    goldenFruit:SetPoint("top", "HomeChestFrameFruit", "top", posDef[fruitNum], 0)
    firstFruit:SetPoint("left", goldenFruitUI, "right", 40, 0)
    do break end -- pseudo-goto
    goldenFruit:Hide()
    firstFruit:SetPoint("top", "HomeChestFrameFruit", "top", posDef[fruitNum], 0)
  until true
end

function GoldenFruitDetailInterface:GetGoldenFruitConfig()
  local config = {}
  config.itemId = self.config.fruitInfo.highestItemId
  config.name = self.config.fruitInfo.name
  config.desc = self.config.fruitInfo.desc
  config.rewarddesc = self.config.fruitInfo.rewarddesc
  config.endTime = self.config.endTime
  config.currency_type = self.config.fruitInfo.currency_type
  config.price = self.config.fruitInfo.price
  config.price10 = self.config.fruitInfo.price10
  config.IconId = self.config.fruitInfo.IconId
  config.highestItemType = self.config.fruitInfo.highestItemType
  config.highestItemDefID = self.config.fruitInfo.highestItemDefID
  config.highestItemHorseLevel = self.config.fruitInfo.highestItemHorseLevel
  return config
end

function GoldenFruitDetailInterface:GetPreviewPrizeList()
  return self.config.previewPrizeList
end

function GoldenFruitDetailInterface:GetProbabilityInfo()
  local probabilityInfo = self.config.probabilityInfo
  local probabilityList = {}
  local needShow = false
  local curLang = get_game_lang()
  local title_key = "title_" .. curLang
  if probabilityInfo and probabilityInfo.langs then
    for i = 1, #probabilityInfo.langs do
      if curLang == probabilityInfo.langs[i] then
        needShow = true
        break
      end
    end
    if needShow and probabilityInfo.itemList then
      for i = 1, #probabilityInfo.itemList do
        local itemNode = {}
        itemNode.title = probabilityInfo.itemList[i][title_key]
        itemNode.value = probabilityInfo.itemList[i].value
        table.insert(probabilityList, itemNode)
      end
    end
  end
  return needShow, probabilityList
end

function GoldenFruitDetailInterface:SortPriseList(prizeList)
  local function func(a, b)
    if a and b then
      return a.rank < b.rank
    end
    return false
  end
  
  if prizeList and 1 < #prizeList then
    table.sort(prizeList, func)
  end
end

function GoldenFruitDetailInterface:CheckCanShow()
  if not self.isInited then
    return false
  end
  local startTime = self.config.startTime
  local endTime = self.config.endTime
  local curTime = AccountManager:getSvrTime()
  print("GoldenFruitDetailInterface:CheckCanShow:")
  print("startTime = ", startTime)
  print("endTime = ", endTime)
  print("curTime = ", curTime)
  if startTime < curTime and endTime > curTime then
    print("time ok:")
    if self.data.nCurEnabledFruitsID >= 0 then
      return true
    else
      return false
    end
  else
    print("time error:")
    return false
  end
end

function GoldenFruitDetailInterface:getRemainingTime()
  local startTime = self.config.startTime
  local endTime = self.config.endTime
  local curTime = AccountManager:getSvrTime()
  local ret = {}
  if startTime > curTime or endTime < curTime then
    return nil
  end
  local remainingTime = endTime - curTime
  local showTxt = ""
  if 86400 < remainingTime then
    local count = math.floor(remainingTime / 86400)
    showTxt = GetS(9009, count)
  else
    local count = math.floor(remainingTime / 3600)
    showTxt = GetS(100612, count)
    showTxt = showTxt .. GetS(4088)
  end
  ret.time = remainingTime
  ret.showTxt = showTxt
  return ret
end

function GoldenFruitDetailInterface:StartTimer()
  print("GoldenFruitDetailInterface:StartTimer:")
  self.timer.isRun = true
  
  local function lobby_func()
    if self.data.lobbyframe:IsShown() then
      local uiobj = self.lobbyTip.uiobj
      local curPosX = uiobj:GetDispPosX()
      local lineWidth = uiobj:getLineWidth(0)
      if curPosX > lineWidth then
        if not self:CheckCanShow() then
          return
        end
        self:PlayNextPrizeInfo()
      end
    end
  end
  
  local function home_func()
    if self.data.homechestframe:IsShown() then
      if not self:CheckCanShow() then
        return
      end
      if self.data.notNeedTickFrames then
        for i = 1, #self.data.notNeedTickFrames do
          if HasUIFrame(self.data.notNeedTickFrames[i]) and getglobal(self.data.notNeedTickFrames[i]):IsShown() then
            return
          end
        end
      end
      self:PlayNextPrizeInfo_Home()
    end
  end
  
  if self.config.lobbyTipSwitch then
    local timeInterval = 0.5
    threadpool:timer(800000, timeInterval, lobby_func, nil)
  end
  if self.config.homechestTipSwitch then
    local timeInterval = self.homeTip.timeInterval
    self.homeTip.timer_gid = threadpool:timer(800000, timeInterval, home_func, nil)
  end
end

function GoldenFruitDetailInterface:makeShowText(player)
  local text = ""
  if player then
    local name = player.name or ""
    local itemId = player.itemId or 0
    local itemNum = player.itemNum or 0
    local itemdef = ItemDefCsv:get(itemId)
    if itemdef then
      text = GetS(100611, name, itemdef.Name, "x" .. itemNum)
    end
  end
  return text
end

function GoldenFruitDetailInterface:getRankByItemId(itemId)
  if self.config.previewPrizeList and itemId and 0 < itemId then
    for i = 1, #self.config.previewPrizeList do
      if itemId == self.config.previewPrizeList[i].itemId then
        local rank = self.config.previewPrizeList[i].rank
        return rank
      end
    end
  end
  print("not find")
  return GOLDENFRUIT_ENUM.PRIZE_RANK.NORMAL
end

function GoldenFruitDetailInterface:TostringAndDeleteInvalid0(f)
  if f then
    local str = string.format("%7f", f)
    local len = string.len(str)
    local index = 0
    for i = len, 1, -1 do
      local c = string.sub(str, i, i)
      if c ~= "0" then
        index = i
        break
      end
    end
    if 0 < index then
      str = string.sub(str, 1, index)
    end
    return str
  end
  return ""
end

function GoldenFruitDetailInterface:AddPrizePlayerList(desc, source)
  print("AddPrizePlayerList:")
  if source then
    for i = 1, #source do
      table.insert(desc, source[i])
    end
  end
  if #desc >= 3 * self.config.pullPrizeMaxNum then
    print("delete old:")
    local index = 1
    while index <= 2 * self.config.pullPrizeMaxNum do
      table.remove(desc, 1)
      index = index + 1
    end
  end
end

function GoldenFruitDetailInterface:IsNeedTickTimerForPullPrizePlayers(pos)
  if self.data.notNeedTickFrames then
    for i = 1, #self.data.notNeedTickFrames do
      if HasUIFrame(self.data.notNeedTickFrames[i]) and getglobal(self.data.notNeedTickFrames[i]):IsShown() then
        return false
      end
    end
  end
  if self.data.lobbyframe:IsShown() or self.data.homechestframe:IsShown() then
    return true
  end
  return false
end

function GoldenFruitDetailInterface:PrintPrizePlayers(strType)
end

function GoldenFruitDetailInterface:GetCurLangLoopTipsSwitchState()
  local curLang = get_game_lang()
  if self.config.tipswitch and next(self.config.tipswitch) then
    for i = 1, #self.config.tipswitch do
      local code = self.config.tipswitch[i].code
      local langs = self.config.tipswitch[i].langs
      for j = 1, #langs do
        if curLang == langs[j] then
          if code == 0 then
            self.config.lobbyTipSwitch = false
            self.config.homechestTipSwitch = false
          elseif code == 1 then
            self.config.lobbyTipSwitch = true
            self.config.homechestTipSwitch = false
          elseif code == 2 then
            self.config.lobbyTipSwitch = false
            self.config.homechestTipSwitch = true
          end
          return
        end
      end
    end
  end
end

function GoldenFruitDetailInterface:GetModelTypeByItemId(itemId)
  local itemdef = ItemDefCsv:get(itemId)
  if itemdef then
    local icon = itemdef.Icon
    if icon and "" ~= icon and string.sub(icon, 1, 2) == "#" then
      local def_id = tonumber(string.sub(icon, 2, -1)) or 0
      return GOLDENFRUIT_ENUM.PRIZE_TYPE.SKIN, def_id
    end
    if icon and "" ~= icon and string.sub(icon, 1, 2) == "@" then
      local def_id = tonumber(string.sub(icon, 2, -1)) or 0
      return GOLDENFRUIT_ENUM.PRIZE_TYPE.HORSE, def_id
    end
  end
  return GOLDENFRUIT_ENUM.PRIZE_TYPE.ITEM, 0
end

function GoldenFruitDetailInterface:NeedShowLevelPreviewBtn(horseId)
  if self.config.previewPrizeList and #self.config.previewPrizeList > 0 then
    for i = 1, #self.config.previewPrizeList do
      if self.config.previewPrizeList[i].type == GOLDENFRUIT_ENUM.PRIZE_TYPE.HORSE and self.config.previewPrizeList[i].def_id == horseId then
        return true, self.config.previewPrizeList[i].horse_level
      end
    end
    return false
  else
    return false
  end
end

function GoldenFruitDetailInterface:GetCurEnabledFruitsID()
  return self.data.nCurEnabledFruitsID
end
