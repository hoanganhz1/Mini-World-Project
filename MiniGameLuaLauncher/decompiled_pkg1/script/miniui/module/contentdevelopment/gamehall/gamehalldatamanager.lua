local GameHallDataManager = ClassEx("GameHallDataManager")
local instance

function GameHallDataManager:GetInst()
  if instance == nil then
    instance = ClassList.GameHallDataManager.instance()
  end
  return instance
end

function GameHallDataManager:Init()
  self.Def_RespCfgHandler = self:_Handler(self, self.RespCfg)
  self.Def_Frame_abkey = "client_default_zhang"
  self.Def_SecondPageCfgClass = {
    [6] = "GameHallContentSubCfgRoom",
    [7] = "GameHallContentSubCfgLittleGameMap"
  }
  self.pullingMainPage = false
  self.mainPageDataPulled = {}
  self.def_collect = 1000
  self.def_like = 2000
  self.def_playing = 500
  self.topiccfg_share = {}
  self.topiccfg_createSwitch = false
  self.topiccfg_exInfos = {}
  self.topiccfg_mapList = {}
  self.def_cfg_name = "GameLobby"
  
  function self._reqCfgCallBack()
  end
  
  self._outTimeWaitSeq = -1
  self.cache_topic_content = {}
  self.def_outTime = 15
  self.handSelectedMapCfg = {}
  self.handActivityMapCfg = {}
  self.handLittleGameMapCfg = {}
  self.handACreateRoomCfg = {}
  self.fullLoad = true
end

function GameHallDataManager:GetCfgKey(recalc)
  return "GameLobby"
end

function GameHallDataManager:_Handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function GameHallDataManager:CheckBaseABKeySupport()
  return true
end

function GameHallDataManager:IsCfgPulled(key)
  if key == nil then
    key = self:GetCfgKey(true)
  end
  return self.mainPageDataPulled[key]
end

function GameHallDataManager:SetCfgPulled(key)
  if key then
    self.mainPageDataPulled[key] = true
  end
end

function GameHallDataManager:ReqCfg(outtime, callback)
  threadpool:work(function()
    if not self.pullingMainPage then
      self.pullingMainPage = true
      callback = callback or function()
      end
      
      function self._reqCfgCallBack()
        HideLoadLoopFrameByTag("GameHallDataManager_ReqCfg")
        callback()
      end
      
      if "number" == type(outtime) and 0 < outtime and "function" == type(callback) then
        threadpool:kick(self._outTimeWaitSeq)
        self._outTimeWaitSeq = threadpool:timer(outtime, outtime, nil, function()
          g_ASLog("-\232\129\148\230\156\186\229\164\167\229\142\133--GameHallDataManager:ReqCfg-\229\143\145\233\128\129\230\139\137\229\143\150\233\133\141\231\189\174\228\191\161\230\129\175\232\182\133\230\151\182\229\155\158\232\176\131--", self.pullingMainPage)
          if self.pullingMainPage then
            self:RespCfg(-1)
          end
        end)
        ShowLoadLoopFrame(true, "GameHallDataManager_ReqCfg")
      end
      g_ASLog("-\232\129\148\230\156\186\229\164\167\229\142\133--GameHallDataManager:ReqCfg-\229\143\145\233\128\129\230\139\137\229\143\150\233\133\141\231\189\174\228\191\161\230\129\175--")
      GetInst("VisualCfgMgr"):ReqCfg(self:GetCfgKey(true), self.Def_RespCfgHandler)
    end
    self:ReqHandActivityMapCfg()
    self:ReqHandLittleGameMapCfg()
    self:ReqHandACreateRoomCfg()
    GetInst("RecentlyDataManager"):LoadLocalHistoryData()
  end)
end

function GameHallDataManager:RespCfg(code)
  g_ASLog("-\232\129\148\230\156\186\229\164\167\229\142\133--GameHallDataManager:RespCfg-\232\191\148\229\155\158\230\139\137\229\143\150\233\133\141\231\189\174\228\191\161\230\129\175-code-self.pullingMainPage-", code, self.pullingMainPage)
  if not self.pullingMainPage then
    return
  end
  self.pullingMainPage = false
  if code == 0 then
    local cfg_key = self:InitCfg()
    if cfg_key then
      self:SetCfgPulled(cfg_key)
    end
  else
    self:InitCfg()
  end
  local cb = self._reqCfgCallBack or function()
  end
  
  function self._reqCfgCallBack()
  end
  
  cb()
end

function GameHallDataManager:ReqHandActivityMapCfg()
  if not self.pullingHandActivityMapCfg then
    self.pullingHandActivityMapCfg = true
    
    local function callBack()
      GetInst("GameHallDataManager").pullingHandActivityMapCfg = false
      local cfg = GetInst("VisualCfgMgr"):GetCfg("GH_ActMaps", true) or {}
      GetInst("GameHallDataManager"):_in_parseHandActivityMapCfg(cfg)
    end
    
    GetInst("VisualCfgMgr"):ReqCfg("GH_ActMaps", callBack)
  end
end

function GameHallDataManager:ReqHandLittleGameMapCfg()
  if not self.pullingLittleGameMapCfg then
    self.pullingLittleGameMapCfg = true
    
    local function callBack()
      GetInst("GameHallDataManager").pullingLittleGameMapCfg = false
      local cfg = GetInst("VisualCfgMgr"):GetCfg("LittleGameInsertMapIds", true) or {}
      GetInst("GameHallDataManager"):_in_parseHandLittleGameMapCfg(cfg)
    end
    
    GetInst("VisualCfgMgr"):ReqCfg("LittleGameInsertMapIds", callBack)
  end
end

function GameHallDataManager:ReqHandACreateRoomCfg()
  if not self.pullingACreateRoomCfg then
    self.pullingACreateRoomCfg = true
    
    local function callBack()
      GetInst("GameHallDataManager").pullingACreateRoomCfg = false
      local cfg = GetInst("VisualCfgMgr"):GetCfg("ACInsertRoomIds", true) or {}
      GetInst("GameHallDataManager"):_in_parseHandACreateRoomCfg(cfg)
    end
    
    GetInst("VisualCfgMgr"):ReqCfg("ACInsertRoomIds", callBack)
  end
end

function GameHallDataManager:_CheckTimeValidity(beginTime, endTime)
  local curTime = getServerTime() * 1000
  beginTime = tonumber(beginTime) or curTime - 1
  endTime = tonumber(endTime) or curTime + 1
  return curTime >= beginTime and curTime < endTime
end

function GameHallDataManager:_GetMainTabIcon(idx)
  idx = idx or 1
  local iconpath = {
    {
      "ui://c_hpm_commonicon/icon_adv_h",
      "ui://c_hpm_commonicon/icon_adv_o"
    },
    {
      "ui://c_hpm_commonicon/icon_ranking_tab_n",
      "ui://c_hpm_commonicon/icon_ranking_tab_h"
    },
    {
      "ui://c_hpm_commonicon/icon_sort_tab_n",
      "ui://c_hpm_commonicon/icon_sort_tab_h"
    },
    {
      "ui://c_hpm_commonicon/icon_preferred_tab_n",
      "ui://c_hpm_commonicon/icon_preferred_tab_h"
    },
    {
      "ui://c_hpm_commonicon/tab_create02",
      "ui://c_hpm_commonicon/tab_create01"
    },
    {
      "ui://c_hpm_commonicon/icon_game_h",
      "ui://c_hpm_commonicon/icon_game_o"
    }
  }
  return iconpath[idx] or iconpath[1]
end

function GameHallDataManager:_in_mergeSecondTabCfg(cfg)
  cfg = cfg or {}
  local totalSecondTabs = {}
  if cfg.secondTabs and cfg.secondTabs.list then
    for _, temp in pairs(cfg.secondTabs.list) do
      temp.cfg_token = gen_gid()
      table.insert(totalSecondTabs, temp)
    end
  end
  if cfg.secondRankTabs and cfg.secondRankTabs.list then
    for _, temp in pairs(cfg.secondRankTabs.list) do
      temp.cfg_token = gen_gid()
      table.insert(totalSecondTabs, temp)
    end
  end
  if cfg.SelectedMapsSecondTabs and cfg.SelectedMapsSecondTabs.list then
    for _, temp in pairs(cfg.SelectedMapsSecondTabs.list) do
      temp.cfg_token = gen_gid()
      table.insert(totalSecondTabs, temp)
    end
  end
  if cfg.TopicSecondTabs and cfg.TopicSecondTabs.list then
    for _, temp in pairs(cfg.TopicSecondTabs.list) do
      temp.cfg_token = gen_gid()
      table.insert(totalSecondTabs, temp)
    end
  end
  if cfg.cusActMapTab and cfg.cusActMapTab.list then
    for _, temp in pairs(cfg.cusActMapTab.list) do
      temp.cfg_token = gen_gid()
      table.insert(totalSecondTabs, temp)
    end
  end
  if cfg.dispatchRoomSecondTabs and cfg.dispatchRoomSecondTabs.list then
    for _, temp in pairs(cfg.dispatchRoomSecondTabs.list) do
      temp.cfg_token = gen_gid()
      table.insert(totalSecondTabs, temp)
    end
  end
  if cfg.littleGameMapTab and cfg.littleGameMapTab.list then
    for _, temp in pairs(cfg.littleGameMapTab.list) do
      temp.cfg_token = gen_gid()
      table.insert(totalSecondTabs, temp)
    end
  end
  return totalSecondTabs
end

function GameHallDataManager:_in_parseAbCfg(cfg)
  local cfg_ABKeys = {}
  local fullLoad = false
  cfg = cfg or {}
  if cfg.ABKeys and "table" == type(cfg.ABKeys) then
    cfg_ABKeys = cfg.ABKeys
    fullLoad = cfg_ABKeys.fullSwitch
  end
  return cfg_ABKeys, fullLoad
end

function GameHallDataManager:_in_parseHandSelectMapCfg(cfg)
  self.handSelectedMapCfg = {}
  cfg = cfg or {}
  if cfg.selectMaps and cfg.selectMaps.configs then
    for _, selectCfg in pairs(cfg.selectMaps.configs) do
      if "table" == type(selectCfg) and "table" == type(selectCfg.list) and selectCfg.id and #selectCfg.list then
        self.handSelectedMapCfg[selectCfg.id] = copy_table(selectCfg)
        self.handSelectedMapCfg[selectCfg.id].lowPriList = {}
      end
    end
  end
end

function GameHallDataManager:_in_parseHandActivityMapCfg(cfg)
  self.handActivityMapCfg = {}
  cfg = cfg or {}
  if cfg.configs then
    for _, idCfgs in pairs(cfg.configs) do
      if "table" == type(idCfgs) and "table" == type(idCfgs.list) and idCfgs.id and #idCfgs.list then
        self.handActivityMapCfg[idCfgs.id] = copy_table(idCfgs)
        self.handActivityMapCfg[idCfgs.id].lowPriList = {}
      end
    end
  end
end

function GameHallDataManager:_in_parseHandLittleGameMapCfg(cfg)
  self.handLittleGameMapCfg = {}
  cfg = cfg or {}
  if cfg.configs then
    for _, idCfgs in pairs(cfg.configs) do
      if "table" == type(idCfgs) and "table" == type(idCfgs.list) and idCfgs.id and #idCfgs.list then
        self.handLittleGameMapCfg[idCfgs.id] = copy_table(idCfgs)
        self.handLittleGameMapCfg[idCfgs.id].lowPriList = {}
      end
    end
  end
end

function GameHallDataManager:_in_parseHandACreateRoomCfg(cfg)
  self.handACreateRoomCfg = {}
  cfg = cfg or {}
  if cfg.configs then
    for _, idCfgs in pairs(cfg.configs) do
      if "table" == type(idCfgs) and "table" == type(idCfgs.list) and idCfgs.id and #idCfgs.list then
        self.handACreateRoomCfg[idCfgs.id] = copy_table(idCfgs)
        self.handACreateRoomCfg[idCfgs.id].lowPriList = {}
      end
    end
  end
end

function GameHallDataManager:_in_parseSpreadCfg(cfg)
  GetInst("GameHallSpreadManager"):InitCfg(cfg.spreadContents)
end

function GameHallDataManager:_in_parseBannerCfg(cfg)
  GetInst("GameHallBannerManager"):InitCfg(cfg.bannersCfg)
end

function GameHallDataManager:_in_parseMapCardCfg(cfg)
  local cfg_map_cards = {}
  cfg = cfg or {}
  if cfg.cards and cfg.cards.list then
    for _, temp in pairs(cfg.cards.list) do
      cfg_map_cards[temp.id] = temp
    end
  end
  self.cfg_map_cards = cfg_map_cards
end

function GameHallDataManager:GetMapCardCfg(cardId)
  if "table" == type(self.cfg_map_cards) then
    return self.cfg_map_cards[cardId]
  end
end

function GameHallDataManager:_in_parseTopicCardCfg(cfg)
  local cfg_topic_cards = {}
  cfg = cfg or {}
  if cfg.topicCards and cfg.topicCards.list then
    for _, temp in pairs(cfg.topicCards.list) do
      cfg_topic_cards[temp.id] = temp
    end
  end
  self.cfg_topic_cards = cfg_topic_cards
end

function GameHallDataManager:GetTopicCardCfg(cardId)
  if "table" == type(self.cfg_topic_cards) then
    return self.cfg_topic_cards[cardId]
  end
end

function GameHallDataManager:_in_parseRoomCardCfg(cfg)
  local cfg_room_cards = {}
  cfg = cfg or {}
  if cfg.cards and cfg.cards.list then
    for _, temp in pairs(cfg.cards.list) do
      cfg_room_cards[temp.id] = temp
    end
  end
  self.cfg_room_cards = cfg_room_cards
end

function GameHallDataManager:GetRoomCardCfg(cardId)
  if "table" == type(self.cfg_room_cards) then
    return self.cfg_room_cards[cardId]
  end
end

function GameHallDataManager:_in_parseSecondTabCfg(totalSecondTabs)
  totalSecondTabs = totalSecondTabs or {}
  local cfg_secondTabs = {}
  for _, temp in pairs(totalSecondTabs) do
    local tmpThirds = {}
    for _, third in ipairs(temp.thirdTabs or {}) do
      third = copy_table(third)
      if false ~= third.funcSwitch then
        local urlParams = third.urlParams or {}
        third.urlParams = {}
        third.cfg_token = gen_gid()
        for key, value in pairs(urlParams) do
          if tonumber(key) then
            local param = string.split(value, "=")
            if next(param) then
              third.urlParams[param[1]] = param[2]
            end
          else
            third.urlParams[key] = value
          end
        end
        table.insert(tmpThirds, third)
      end
    end
    temp.thirdTabs = tmpThirds
    if temp.type and self.Def_SecondPageCfgClass[temp.type] and #temp.thirdTabs > 0 then
      temp.cfgClassName = self.Def_SecondPageCfgClass[temp.type]
      cfg_secondTabs[temp.id] = temp
    end
  end
  return cfg_secondTabs
end

function GameHallDataManager:_in_parseContentCfg(cfg, cfg_secondTabs)
  local cfg_contents = {}
  cfg = cfg or {}
  if cfg.contents and cfg.contents.list then
    for _, temp in pairs(cfg.contents.list) do
      temp.secondTabs = {}
      for _, value in ipairs(temp.secondTabIDs) do
        if value.secondTabId and cfg_secondTabs[value.secondTabId] then
          local secTab = copy_table(cfg_secondTabs[value.secondTabId])
          secTab.RptCompID = value.RptCompID
          table.insert(temp.secondTabs, secTab)
        end
      end
      temp.cfg_token = gen_gid()
      if #temp.secondTabs > 0 then
        cfg_contents[temp.id] = temp
      end
    end
  end
  return cfg_contents
end

function GameHallDataManager:_in_parseFrameCfg(cfg, cfg_contents)
  local cfg_frames = {}
  cfg = cfg or {}
  if cfg.frames and cfg.frames.list then
    for _, temp in pairs(cfg.frames.list) do
      local ftabs = {}
      for _, tab in ipairs(temp.tabs) do
        if cfg_contents[tab.moduleId] then
          tab.content = cfg_contents[tab.moduleId]
          tab.RptCompID = tab.RptCompID or "-"
          table.insert(ftabs, tab)
        end
      end
      temp.tabs = ftabs
      for index = #temp.tabs, 1, -1 do
        if 1 ~= temp.tabs[index].showState or nil == temp.tabs[index].content then
          table.remove(temp.tabs, index)
        end
      end
      table.sort(temp.tabs, function(a, b)
        return a.index < b.index
      end)
      if #temp.tabs > 0 then
        cfg_frames[temp.id] = temp
      end
    end
  end
  return cfg_frames
end

function GameHallDataManager:_in_parseProjectCfg(cfg)
  local cfg_projects = {}
  cfg = cfg or {}
  if cfg.projects and cfg.projects.list then
    local defaultcfg
    for _, temp in pairs(cfg.projects.list) do
      if 1 == temp.useState then
        if temp.abKey == self.Def_Frame_abkey then
          defaultcfg = temp
        end
        table.insert(cfg_projects, temp)
      end
    end
    if defaultcfg then
      cfg_projects[self.Def_Frame_abkey] = defaultcfg
    end
  end
  return cfg_projects
end

function GameHallDataManager:_in_parseComAttrCfg(cfg)
  self.oftenDays = 7
  self.oftenCnt = 10
  if "table" == type(cfg.comAttrCfg) and "table" == type(cfg.comAttrCfg.list) then
    local temp = {}
    for index, value in ipairs(cfg.comAttrCfg.list) do
      if "table" == type(value) and value.k then
        temp[value.k] = value.v
      end
    end
    if tonumber(temp.oftenDays) then
      self.oftenDays = tonumber(temp.oftenDays)
    end
    if tonumber(temp.oftenCnt) then
      self.oftenCnt = tonumber(temp.oftenCnt)
    end
  end
end

function GameHallDataManager:InitCfg()
  self.hallcfg = nil
  local cfg_key = self:GetCfgKey()
  local cfg = GetInst("VisualCfgMgr"):GetCfg(cfg_key, true) or {}
  g_ASLog("-\232\129\148\230\156\186\229\164\167\229\142\133--GameHallDataManager:InitCfg--cfg:", table_tostring(cfg))
  local cfg_ABKeys = {}
  local fullLoad = true
  if cfg[self.def_cfg_name] then
    cfg = copy_table(cfg[self.def_cfg_name])
  else
    cfg = copy_table(GameHallDefaultCfg or {})
    cfg_ABKeys = {}
    fullLoad = true
  end
  self:_in_parseSpreadCfg(cfg)
  self:_in_parseBannerCfg(cfg)
  self:_in_parseComAttrCfg(cfg)
  self:_in_parseRoomCardCfg(cfg)
  self:_in_parseMapCardCfg(cfg)
  self:_in_parseTopicCardCfg(cfg)
  self:_in_parseHandSelectMapCfg(cfg)
  local totalSecondTabs = self:_in_mergeSecondTabCfg(cfg)
  local cfg_secondTabs = self:_in_parseSecondTabCfg(totalSecondTabs)
  local cfg_contents = self:_in_parseContentCfg(cfg, cfg_secondTabs)
  local cfg_frames = self:_in_parseFrameCfg(cfg, cfg_contents)
  local cfg_projects = self:_in_parseProjectCfg(cfg)
  self:Init_TopicCfg(cfg)
  self.hallcfg = {
    cfg_frames = cfg_frames,
    cfg_projects = cfg_projects,
    ABKeys = cfg_ABKeys
  }
  self.fullLoad = fullLoad
  return cfg_key
end

function GameHallDataManager:Init_TopicCfg(cfg)
  cfg.TopicExInfo = cfg.TopicExInfo or {}
  cfg.TopicMaps = cfg.TopicMaps or {}
  self.topiccfg_share = cfg.TopicExInfo.inShareArchive or {}
  self.topiccfg_createSwitch = cfg.TopicExInfo.createTopicSwitch
  self.topiccfg_exInfos = {}
  self.topiccfg_mapList = {}
  for index, value in ipairs(cfg.TopicExInfo.handChangeCfg or {}) do
    if value and value.id then
      self.topiccfg_exInfos[value.id] = value
    end
  end
  for index, value in ipairs(cfg.TopicMaps.list or {}) do
    if value and value.id and value.map_list then
      self.topiccfg_mapList[value.id] = value.map_list
    end
  end
end

function GameHallDataManager:GetTopicHandMapIds(topicId)
  return self.topiccfg_mapList[topicId]
end

function GameHallDataManager:GetTopicExInfo(topicId)
  return self.topiccfg_exInfos[topicId]
end

function GameHallDataManager:GetTopicShareIds()
  local ret = {}
  for index, value in ipairs(self.topiccfg_share) do
    if self:_CheckTimeValidity(value.startTime, value.endTime) then
      table.insert(ret, value.topicId)
    end
  end
  return ret
end

function GameHallDataManager:GetTopicCreateSwitch()
  return self.topiccfg_createSwitch
end

function GameHallDataManager:CheckSupport()
  return self.fullLoad or GetInst("GameHallDataManager"):GetHallMatchedCfg() ~= nil
end

function GameHallDataManager:GetHallMatchedCfg()
  local ret
  if self.hallcfg then
    local lv1Matched = false
    if self.fullLoad then
      lv1Matched = true
    elseif self.hallcfg.ABKeys and self.hallcfg.ABKeys.level1Keys then
      for _, value in ipairs(self.hallcfg.ABKeys.level1Keys) do
        if ABTestMgr.IsABHitExpAccount(value) then
          lv1Matched = true
        end
      end
    end
    print("GetHallMatchedCfg lv1Matched " .. tostring(lv1Matched))
    if IsShowFguiMain and IsShowFguiMain() then
      lv1Matched = true
    end
    local cfg_project
    if lv1Matched and self.hallcfg.cfg_projects then
      for index, temp in ipairs(self.hallcfg.cfg_projects) do
        if ABTestMgr.IsABHitExpAccount(temp.abKey) then
          cfg_project = temp
          break
        end
      end
      cfg_project = cfg_project or self.hallcfg.cfg_projects[self.Def_Frame_abkey]
    end
    local cfg_frame
    if cfg_project then
      cfg_frame = self.hallcfg.cfg_frames[cfg_project.frameId]
    end
    ret = cfg_frame
  end
  return ret
end

function GameHallDataManager:_In_ScanSupport()
  local apiId = GetClientInfo() and GetClientInfo():getApiId() or 0
  if apiId == 21 then
    return false
  end
  if GetClientInfo():isPC() or GetChannelConfig():getVersionParamInt("JoinRoomQREnabled", 0) == 0 then
    return false
  else
    return true
  end
end

function GameHallDataManager:GetFuncShow()
  local cfg_frame = self:GetHallMatchedCfg()
  local ret = {}
  if cfg_frame then
    ret = cfg_frame.funcShowState or {}
    ret.scan = self:_In_ScanSupport() and 1 or 0
    return ret
  end
  return {
    scan = self:_In_ScanSupport() and 1 or 0
  }
end

function GameHallDataManager:_TransFrameCfgToTabInfo(cfg_frame)
  local tabInfos = {}
  if cfg_frame then
    local funcShowState = cfg_frame.funcShowState or {}
    for index, param in ipairs(cfg_frame.tabs) do
      local cfgParam = {}
      cfgParam.title = param.name
      cfgParam.RptCompID = param.RptCompID
      cfgParam.RptCardID = param.content.RptCardID
      cfgParam.localurls = self:_GetMainTabIcon(param.iconId)
      cfgParam.httpurls = param.iconHttp
      cfgParam.hideCreate = 1 ~= funcShowState.createRoom
      cfgParam.hideTeam = 1 ~= funcShowState.teamUp
      cfgParam.hideRecently = 1 ~= funcShowState.lastTime
      cfgParam.hideScan = not self:_In_ScanSupport()
      cfgParam.card = param.content.card
      cfgParam.subPages = param.content.secondTabs
      cfgParam.cfg_frame = cfg_frame
      cfgParam.cfg_token = param.content.cfg_token
      local cfg = ClassList.GameHallContentCfgHome.new({type = "Custom", cfgParam = cfgParam})
      table.insert(tabInfos, cfg)
    end
  end
  return tabInfos
end

function GameHallDataManager:_In_PopRandomMapIds(handMapIdsCfg, popCnt)
  local wids = {}
  local insertPos = 1
  if not handMapIdsCfg then
  else
    insertPos = math.max(1, tonumber(handMapIdsCfg.insertPos) or 1)
    repeat
      local popCnt = tonumber(popCnt) or tonumber(handMapIdsCfg.insertCnt) or 0
      if popCnt <= 0 then
      else
        handMapIdsCfg.list = handMapIdsCfg.list or {}
        handMapIdsCfg.lowPriList = handMapIdsCfg.lowPriList or {}
        if #handMapIdsCfg.list == 0 then
          handMapIdsCfg.list = handMapIdsCfg.lowPriList
          handMapIdsCfg.lowPriList = {}
        end
        if #handMapIdsCfg.list == 0 then
        elseif popCnt >= #handMapIdsCfg.list then
          wids = copy_table(handMapIdsCfg.list)
          handMapIdsCfg.list = {}
          for index, value in ipairs(wids) do
            table.insert(handMapIdsCfg.lowPriList, value)
          end
        else
          math.randomseed(tostring(os.time()):reverse():sub(1, 6))
          math.random(#handMapIdsCfg.list)
          math.random(#handMapIdsCfg.list)
          math.random(#handMapIdsCfg.list)
          for index = 1, popCnt do
            local pos = math.random(#handMapIdsCfg.list)
            table.insert(handMapIdsCfg.lowPriList, handMapIdsCfg.list[pos])
            table.insert(wids, handMapIdsCfg.list[pos])
            table.remove(handMapIdsCfg.list, pos)
          end
          break -- pseudo-goto
        end
      end
    until true
  end
  return wids, insertPos
end

function GameHallDataManager:PopHandSelectedMapIds(handSelectId, popCnt)
  return self:_In_PopRandomMapIds(self.handSelectedMapCfg[handSelectId], popCnt)
end

function GameHallDataManager:PopHandActivityMapIds(cfgId, popCnt)
  return self:_In_PopRandomMapIds(self.handActivityMapCfg[cfgId], popCnt)
end

function GameHallDataManager:PopHandLittleGameMapIds(cfgId, popCnt)
  return self:_In_PopRandomMapIds(self.handLittleGameMapCfg[cfgId], popCnt)
end

function GameHallDataManager:PopHandACreateRoomIds(cfgId, popCnt)
  local handMapIdsCfg = self.handACreateRoomCfg[cfgId]
  return self:_In_PopRandomMapIds(handMapIdsCfg, popCnt)
end

function GameHallDataManager:GetTabData()
  local cfg_frame = self:GetHallMatchedCfg()
  local ret = self:_TransFrameCfgToTabInfo(cfg_frame)
  return ret
end

function GameHallDataManager:OpenUI(keepLastShow, jumpParam)
  local ScreenFitParam = {Type = "Normal", bkgName = "back"}
  MiniLog("-GameHallDataManager:OpenUI-", gDebugTraceback())
  GetInst("MiniWorksTopicDataManager"):InitData()
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common_comp",
    "miniui/miniworld/common",
    "miniui/miniworld/c_miniwork",
    "miniui/miniworld/c_hpm_common",
    "miniui/miniworld/c_hpm_commonicon"
  })
  GetInst("MiniUIManager"):OpenUI("GameHallMain", "miniui/miniworld/GameHall", "GameHallMainAutoGen", {keepLastShow = keepLastShow, jumpParam = jumpParam})
end

function GameHallDataManager:CacheShowingData(data)
  if not getglobal("LoadingFrame"):IsShown() then
    self.lastShowingData = data
  end
end

function GameHallDataManager:GetLastShowingData()
  return self.lastShowingData
end

function GameHallDataManager:_in_initRecentCntCache()
  local uin = AccountManager:getUin()
  if not self.recentCntCache or self.recentCntCache.uin ~= uin then
    self.recentCntCache = {}
    self.recentCntCache.uin = uin
    self.recentCntCache.data = {}
    local cacheStr = getkv("RecentCnt", "GHall_DM") or ""
    self.recentCntCache.data = safe_string2table(cacheStr) or {}
    local now = getServerTime()
    local t = os.date("*t", now)
    local taday0dian = os.time({
      year = t.year,
      month = t.month,
      day = t.day,
      hour = 0,
      min = 0,
      sec = 0
    })
    for key, value in pairs(self.recentCntCache.data) do
      if "number" ~= type(key) then
        self.recentCntCache.data[key] = nil
      elseif taday0dian > key + 2592000 then
        self.recentCntCache.data[key] = nil
      end
    end
  end
end

function GameHallDataManager:_in_saveRecentCntCache()
  if self.recentCntCache and self.recentCntCache.uin then
    local str = table_tostring(self.recentCntCache.data or {})
    setkv("RecentCnt", str, "GHall_DM", self.recentCntCache.uin)
  end
end

function GameHallDataManager:AddRecentPlayed(fromowid)
  if fromowid and tonumber(fromowid) then
    local key = tostring(fromowid)
    self:_in_initRecentCntCache()
    local now = getServerTime()
    local t = os.date("*t", now)
    local taday0dian = os.time({
      year = t.year,
      month = t.month,
      day = t.day,
      hour = 0,
      min = 0,
      sec = 0
    })
    if not self.recentCntCache.data[taday0dian] then
      self.recentCntCache.data[taday0dian] = {}
    end
    self.recentCntCache.data[taday0dian][key] = (tonumber(self.recentCntCache.data[taday0dian][key]) or 0) + 1
    self:_in_saveRecentCntCache()
  end
end

function GameHallDataManager:IsOftenRecent(fromowids)
  local ret = {}
  for _, fromowid in ipairs(fromowids or {}) do
    ret[fromowid] = 0
  end
  self:_in_initRecentCntCache()
  local perDays = self.oftenDays or 7
  local cntMin = self.oftenCnt or 10
  local now = getServerTime()
  local t = os.date("*t", now)
  local taday0dian = os.time({
    year = t.year,
    month = t.month,
    day = t.day,
    hour = 0,
    min = 0,
    sec = 0
  })
  for dian0, cache in pairs(self.recentCntCache.data) do
    if taday0dian <= dian0 + perDays * 86400 then
      for idstr, cnt in pairs(cache) do
        if ret[tonumber(idstr)] then
          ret[tonumber(idstr)] = ret[tonumber(idstr)] + tonumber(cnt)
        end
      end
    end
  end
  for key, value in pairs(ret) do
    ret[key] = cntMin <= ret[key]
  end
  return ret
end

function GameHallDataManager:SyncRpc(url, timeout, checkInGame, showLoadLoop)
  if checkInGame and ClientCurGame:isInGame() then
    return nil
  end
  local gid = gen_gid()
  local timeout = timeout or self.def_outTime
  local bNeedWaiting = true
  local code = 0
  local ret
  
  local function callback(_ret)
    print("GameHallDataManager:SyncRpc:callback:")
    bNeedWaiting = false
    ret = _ret
    threadpool:notify(gid, ErrorCode.OK, _ret)
  end
  
  local loopTag = "file:GameHallDataManager - func:SyncRpc " .. gid
  if showLoadLoop then
    ShowLoadLoopFrame(true, loopTag)
  end
  ns_http.func.rpc(url, callback, nil, nil, true)
  if bNeedWaiting then
    code, _ret = threadpool:wait(gid, timeout)
  end
  if showLoadLoop then
    HideLoadLoopFrameByTag(loopTag)
  end
  return ret
end

function GameHallDataManager:SyncRpcString(url, timeout, checkInGame, showLoadLoop)
  if checkInGame and ClientCurGame:isInGame() then
    return nil
  end
  local gid = gen_gid()
  local timeout = timeout or self.def_outTime
  local bNeedWaiting = true
  local code = 0
  local ret
  if showLoadLoop == nil then
    showLoadLoop = true
  end
  
  local function callback(_ret)
    print("GameHallDataManager:SyncRpcString:callback:")
    bNeedWaiting = false
    ret = _ret
    threadpool:notify(gid, ErrorCode.OK, _ret)
  end
  
  local loopTag = "file:GameHallDataManager - func:SyncRpcString " .. gid
  if showLoadLoop then
    ShowLoadLoopFrame(true, loopTag)
  end
  ns_http.func.rpc_string(url, callback, nil, nil, true)
  if bNeedWaiting then
    code, _ret = threadpool:wait(gid, timeout)
  end
  if showLoadLoop then
    HideLoadLoopFrameByTag(loopTag)
  end
  return ret
end

function GameHallDataManager:SyncRpcPost(url, postdata, timeout, checkInGame, showLoadLoop)
  local gid = gen_gid()
  local timeout = timeout or 6
  local bNeedWaiting = true
  local code = 0
  local ret
  if showLoadLoop == nil then
    showLoadLoop = true
  end
  
  local function callback(_ret)
    bNeedWaiting = false
    ret = _ret
    threadpool:notify(gid, ErrorCode.OK, _ret)
  end
  
  local loopTag = "file:GameHallDataManager - func:SyncRpcPost " .. gid
  if showLoadLoop then
    ShowLoadLoopFrame(true, loopTag)
  end
  ns_http.func.rpc_do_http_post(url, callback, nil, postdata)
  if bNeedWaiting then
    code, _ret = threadpool:wait(gid, timeout)
  end
  if showLoadLoop then
    HideLoadLoopFrameByTag(loopTag)
  end
  return ret
end

function GameHallDataManager:SyncGetRoomConfig()
  if self.section then
    return self.section
  end
  local url = ClientUrl:GetUrlString("RoomHostHttp") .. "server/room?cmd=get_config"
  print("SyncGetRoomConfig url is ", url)
  local ret = self:SyncRpcString(url)
  local ok, result = pcall(JSON.decode, JSON, ret)
  if ok and type(result) == "table" and result and result.room_config and result.room_config.server_config and result.room_config.server_config.block_type then
    self.section = result.room_config.server_config.block_type
  end
  return self.section
end

function GameHallDataManager:SyncReqSimpleMapList(urlParams, timeout, checkInGame, showLoadLoop)
  if checkInGame and ClientCurGame:isInGame() then
    return {}
  end
  timeout = timeout or self.def_outTime
  local retData = {}
  urlParams = urlParams or {}
  urlParams.section = self:SyncGetRoomConfig()
  urlParams.channel = GetClientInfo():getApiId() or 0
  local device_id = GetClientInfo():getDeviceID() or ""
  if string.match(device_id, "[%w%-]+") == device_id and string.len(device_id) >= 30 then
    urlParams.device_id = device_id
  else
    urlParams.device_id = ""
  end
  urlParams.terminal_model = ""
  urlParams.os_type = GetClientInfo():getPlatformStr() or ""
  urlParams.resolution = ""
  if GetClientInfo():isPC() then
    urlParams.terminal_model = "windows"
  elseif GetClientInfo().getMobilePhoneInfo then
    local infoJson = GetClientInfo():getMobilePhoneInfo()
    if infoJson then
      local t_info = JSON:decode(infoJson)
      if t_info then
        local model = ns_http.func.url_encode(t_info.Model or "")
        if string.match(model, "[%w%-%s+]+") == model then
          urlParams.terminal_model = model
        else
          urlParams.terminal_model = ""
        end
        urlParams.resolution = t_info.WindowWidth .. "*" .. t_info.WindowHeigh
      end
    end
  end
  urlParams.ip_v4 = AccountManager:get_outer_ip_and_delay() or ""
  local url = mapservice.getserver()
  if 0 < #url and string.sub(url, -1) ~= "/" then
    url = url .. "/"
  end
  url = url .. "miniw/map/?act=get_map_list"
  for key, value in pairs(urlParams) do
    url = url .. "&" .. key .. "=" .. value
  end
  url = AddPlayableArg(url)
  url = UrlAddAuth(url)
  url = GetInst("RoomService"):AppenAiRecommendSwitchArg(url)
  local preTime = os.time()
  local reqRet = self:SyncRpc(url, timeout, checkInGame, showLoadLoop) or {}
  if "table" == type(reqRet) then
    print("SyncReqSimpleMapList act=get_map_list msg" .. table_tostring(reqRet))
    if 0 == reqRet.code and "table" == type(reqRet.data) then
      retData = reqRet.data.list or {}
    end
  else
    print("SyncReqSimpleMapList act=get_map_list return " .. tostring(reqRet))
  end
  local owids = {}
  for _, info in ipairs(retData) do
    table.insert(owids, info.map_id)
  end
  if 0 < #owids then
    local leftTime = math.max(0, timeout - (os.time() - preTime))
    CheckSupportAllCloud_SyncReqWeakCheck(owids, math.max(leftTime, 2), showLoadLoop)
  end
  return retData
end

function GameHallDataManager:SyncReqHotRankList(urlParams, timeout, checkInGame, showLoadLoop)
  if checkInGame and ClientCurGame:isInGame() then
    return {}
  end
  timeout = timeout or self.def_outTime
  local retData = {}
  urlParams = urlParams or {}
  local url = mapservice.getserver()
  if 0 < #url and string.sub(url, -1) ~= "/" then
    url = url .. "/"
  end
  url = url .. "miniw/map/?act=get_hot_rank_list"
  for key, value in pairs(urlParams) do
    url = url .. "&" .. key .. "=" .. value
  end
  url = AddPlayableArg(url)
  url = UrlAddAuth(url)
  local preTime = os.time()
  local reqRet = self:SyncRpc(url, timeout, checkInGame, showLoadLoop) or {}
  if "table" == type(reqRet) then
    print("SyncReqHotRankList act=get_hot_rank_list msg" .. table_tostring(reqRet))
    if 0 == reqRet.code and "table" == type(reqRet.data) then
      retData = reqRet.data.list or {}
    end
  else
    print("SyncReqHotRankList act=get_hot_rank_list return " .. tostring(reqRet))
  end
  local owids = {}
  for _, info in ipairs(retData) do
    table.insert(owids, info.map_id)
  end
  if 0 < #owids then
    local leftTime = math.max(0, timeout - (os.time() - preTime))
    CheckSupportAllCloud_SyncReqWeakCheck(owids, math.max(leftTime, 2), showLoadLoop)
  end
  return retData
end

function GameHallDataManager:SyncReqSelectedMapList(urlParams, timeout, checkInGame, showLoadLoop)
  if checkInGame and ClientCurGame and ClientCurGame:isInGame() then
    return {}
  end
  if not CheckUin() then
    return {}
  end
  timeout = timeout or self.def_outTime
  local retData = {}
  urlParams = urlParams or {}
  local url = mapservice.getserver()
  if 0 < #url and string.sub(url, -1) ~= "/" then
    url = url .. "/"
  end
  url = url .. "miniw/map/?act=get_selection_of_recommended"
  for key, value in pairs(urlParams) do
    url = url .. "&" .. key .. "=" .. value
  end
  url = UrlAddAuth(url)
  local preTime = os.time()
  local reqRet = self:SyncRpc(url, timeout, checkInGame, showLoadLoop) or {}
  if "table" == type(reqRet) then
    print("SyncReqSelectedMapList act=get_selection_of_recommended msg" .. table_tostring(reqRet))
    if 0 == reqRet.code and "table" == type(reqRet.data) then
      retData = reqRet.data.list or {}
    end
  else
    print("SyncReqSelectedMapList act=get_selection_of_recommended return " .. tostring(reqRet))
  end
  local owids = {}
  for _, info in ipairs(retData) do
    table.insert(owids, info.map_id)
  end
  if 0 < #owids then
    local leftTime = math.max(0, timeout - (os.time() - preTime))
    CheckSupportAllCloud_SyncReqWeakCheck(owids, math.max(leftTime, 2), showLoadLoop)
  end
  return retData
end

function GameHallDataManager:SyncReqTopicContentByIds(ids, useCache, timeout, checkInGame, showLoadLoop)
  if checkInGame and ClientCurGame and ClientCurGame:isInGame() then
    return {}
  end
  ids = ids or {}
  if #ids == 0 then
    return {}
  end
  local reqIds = {}
  if useCache then
    for index, value in ipairs(ids) do
      if not self.cache_topic_content[value] then
        table.insert(reqIds, value)
      end
    end
  else
    reqIds = ids
  end
  if 0 < #reqIds then
    local url = mapservice.getserver() .. "/miniw/talk_topic?&act=getTopicContentListByIds&id_list=" .. table.concat(reqIds, "-")
    url = UrlAddAuth(url)
    local reqRet = self:SyncRpc(url, timeout, checkInGame, showLoadLoop) or {}
    if "table" == type(reqRet) then
      print("SyncReqTopicContentByIds act=getTopicContentListByIds msg" .. table_tostring(reqRet))
      for _, value in ipairs(reqRet) do
        if value.ttid and value.content then
          self.cache_topic_content[value.ttid] = value.content
        end
      end
    else
      print("SyncReqTopicContentByIds act=getTopicContentListByIds return " .. tostring(reqRet))
    end
  end
  local retData = {}
  for index, value in ipairs(ids) do
    if tonumber(value) and self.cache_topic_content[value] then
      table.insert(retData, {
        id = tonumber(value),
        content = self.cache_topic_content[value],
        remarks = ""
      })
    end
  end
  return retData
end

function GameHallDataManager:SyncReqLittleGameMapList(urlParams, timeout, checkInGame, showLoadLoop)
  if checkInGame and ClientCurGame:isInGame() then
    return {}
  end
  timeout = timeout or self.def_outTime
  local retData = {}
  urlParams = urlParams or {}
  urlParams.section = self:SyncGetRoomConfig()
  urlParams.channel = GetClientInfo():getApiId() or 0
  local device_id = GetClientInfo():getDeviceID() or ""
  if string.match(device_id, "[%w%-]+") == device_id and string.len(device_id) >= 30 then
    urlParams.device_id = device_id
  else
    urlParams.device_id = ""
  end
  urlParams.terminal_model = ""
  urlParams.os_type = GetClientInfo():getPlatformStr() or ""
  urlParams.resolution = ""
  if GetClientInfo():isPC() then
    urlParams.terminal_model = "windows"
  elseif GetClientInfo().getMobilePhoneInfo then
    local infoJson = GetClientInfo():getMobilePhoneInfo()
    if infoJson then
      local t_info = JSON:decode(infoJson)
      if t_info then
        local model = ns_http.func.url_encode(t_info.Model or "")
        if string.match(model, "[%w%-%s+]+") == model then
          urlParams.terminal_model = model
        else
          urlParams.terminal_model = ""
        end
        urlParams.resolution = t_info.WindowWidth .. "*" .. t_info.WindowHeigh
      end
    end
  end
  urlParams.ip_v4 = AccountManager:get_outer_ip_and_delay() or ""
  local url = mapservice.getserver()
  if 0 < #url and string.sub(url, -1) ~= "/" then
    url = url .. "/"
  end
  if not urlParams.act then
    urlParams.act = "get_casual_map_list"
  end
  url = url .. "miniw/map/?"
  for key, value in pairs(urlParams) do
    url = url .. "&" .. key .. "=" .. value
  end
  url = AddPlayableArg(url)
  url = UrlAddAuth(url)
  url = GetInst("RoomService"):AppenAiRecommendSwitchArg(url)
  print("-GameHallDataManager:SyncReqLittleGameMapList-url->", url)
  local preTime = os.time()
  local reqRet = self:SyncRpc(url, timeout, checkInGame, showLoadLoop) or {}
  if "table" == type(reqRet) then
    print("-SGameHallDataManager:SyncReqLittleGameMapList-reqRet->" .. table_tostring(reqRet))
    if 0 == reqRet.code and "table" == type(reqRet.data) then
      retData = reqRet.data.list or {}
    end
  else
    print("-SGameHallDataManager:SyncReqLittleGameMapList-reqRet->" .. tostring(reqRet))
  end
  return retData
end
