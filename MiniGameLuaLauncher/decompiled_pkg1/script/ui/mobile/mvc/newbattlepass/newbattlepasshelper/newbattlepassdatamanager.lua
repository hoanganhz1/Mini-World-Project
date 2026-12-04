local NewBattlePassDataManager = Class("NewBattlePassDataManager")
local instance

function NewBattlePassDataManager:GetInst()
  if instance == nil then
    instance = ClassList.NewBattlePassDataManager.instance()
  end
  return instance
end

function NewBattlePassDataManager:Init()
  self.BPSeasonInfo = nil
  self.BPPlayerInfo = nil
end

_G.BPDownLoadImgType = {
  buyCardPic1 = "buyCardPic1",
  buyCardPic2 = "buyCardPic2",
  buyExpPic1 = "buyExpPic1",
  buyExpPic2 = "buyExpPic2",
  levelIcon1 = "levelIcon1",
  levelIcon2 = "levelIcon2",
  Bg = "Bg"
}

function NewBattlePassDataManager:DownLoadBPShowInfo()
  local seasonId = self:GetCurSeasonId()
  if tonumber(seasonId) == 0 then
    return
  end
  local seasonCfg = self:GetBPConfBySeasonId(seasonId)
  if not seasonCfg then
    return
  end
  local BuyCardPicUrl1 = seasonCfg.BuyCardPicUrl
  local BuyCardPicUrl2 = seasonCfg.BuyCardPicUrl2
  local buyExpUrl1 = seasonCfg.BuyExpPicUrl
  local buyExpUrl2 = seasonCfg.BuyExpPicUrl2
  local lvIcon1 = seasonCfg["LV icon1"]
  local lvIcon2 = seasonCfg["LV icon2"]
  local Seasonal = seasonCfg.Seasonal
  self:DownLoadImg(BPDownLoadImgType.buyCardPic1, BuyCardPicUrl1)
  self:DownLoadImg(BPDownLoadImgType.buyCardPic2, BuyCardPicUrl2)
  self:DownLoadImg(BPDownLoadImgType.buyExpPic1, buyExpUrl1)
  self:DownLoadImg(BPDownLoadImgType.buyExpPic2, buyExpUrl2)
  self:DownLoadImg(BPDownLoadImgType.levelIcon1, lvIcon1)
  self:DownLoadImg(BPDownLoadImgType.levelIcon2, lvIcon2)
  self:DownLoadImg(BPDownLoadImgType.Bg, Seasonal)
end

function NewBattlePassDataManager:DownLoadImg(ImgName, url)
  local cache_file_path = self:GetImgSavePath(ImgName)
  if not url or url == "" then
    if gFunc_isStdioFileExist(cache_file_path) then
      gFunc_deleteStdioFile(cache_file_path)
    end
    return
  end
  
  local function downLoadImg()
    GetInst("NewMiniWorksService"):DownloadPng(url, cache_file_path, nil, 0, {url = url, imgName = ImgName}, function(status, errcode, filepath, param)
      local eventMgr = GetInst("eventMgr")
      eventMgr:dispatch(EnumGameEvent.BattlePass_OnImgDownLoaded)
    end)
  end
  
  if getkv(ImgName) == url and gFunc_isStdioFileExist(cache_file_path) then
    local eventMgr = GetInst("eventMgr")
    eventMgr:dispatch(EnumGameEvent.BattlePass_OnImgDownLoaded)
  else
    if gFunc_isStdioFileExist(cache_file_path) then
      gFunc_deleteStdioFile(cache_file_path)
    end
    downLoadImg()
  end
end

function NewBattlePassDataManager:GetImgSavePath(ImgName)
  return string.format(g_download_root .. "%s.png_", ImgName .. get_game_lang())
end

function NewBattlePassDataManager:SetPic(ImgName, imgItem)
  local pic1 = self:GetImgSavePath(ImgName)
  if gFunc_isStdioFileExist(pic1) then
    imgItem:setURL(pic1)
  else
    local defaultPath = self:GetDefaultPath(ImgName)
    if defaultPath then
      imgItem:setURL(defaultPath)
    else
      imgItem:setURL("")
    end
  end
end

function NewBattlePassDataManager:GetDefaultPath(ImgName)
  if ImgName == BPDownLoadImgType.buyCardPic1 then
    return nil
  end
  if ImgName == BPDownLoadImgType.buyCardPic2 then
    return
  end
  if ImgName == BPDownLoadImgType.buyExpPic1 then
    return
  end
  return string.format("ui/mobile/texture2/bigtex/bp_deafault_" .. "%s.png", ImgName)
end

function NewBattlePassDataManager:SetPicOldUI(ImgName, imgItem)
  local pic1 = self:GetImgSavePath(ImgName)
  if gFunc_isStdioFileExist(pic1) then
    imgItem:SetTexture(pic1)
    return true
  else
    local defaultPath = self:GetDefaultPath(ImgName)
    if defaultPath then
      imgItem:SetTexture(defaultPath)
      return true
    end
  end
  return false
end

function NewBattlePassDataManager:InitBPSeasonInfo()
  if ns_battle_pass_conf.battle_pass and ns_battle_pass_conf.battle_pass.Setting then
    self.BPSeasonInfo = {}
    local BPConfig = ns_battle_pass_conf.battle_pass
    for key, value in pairs(BPConfig.Setting) do
      if value.SeasonId then
        self.BPSeasonInfo[value.SeasonId] = {}
        self.BPSeasonInfo[value.SeasonId].Setting = value
      end
    end
    for key, value in pairs(BPConfig.Reward) do
      if not self.BPSeasonInfo[value.SeasonId] then
        self.BPSeasonInfo[value.SeasonId] = {}
      end
      if not self.BPSeasonInfo[value.SeasonId].Reward then
        self.BPSeasonInfo[value.SeasonId].Reward = {}
      end
      self.BPSeasonInfo[value.SeasonId].Reward[value.Level] = value
      local LevelReward = {ItemId = 0, ItemNum = 0}
      local str = split(value.LevelReward or "", "_")
      if str[1] and str[2] then
        LevelReward.ItemId = tonumber(str[1]) or 0
        LevelReward.ItemNum = tonumber(str[2]) or 0
      end
      self.BPSeasonInfo[value.SeasonId].Reward[value.Level].LevelReward = LevelReward
      local temp = split(value.AddedReward or "", ",")
      local AddedReward = {}
      for i = 1, #temp do
        local reward = split(temp[i] or "", "_")
        AddedReward[i] = {ItemId = 0, ItemNum = 0}
        if reward[1] and reward[2] then
          AddedReward[i].ItemId = tonumber(reward[1]) or 0
          AddedReward[i].ItemNum = tonumber(reward[2]) or 0
        end
      end
      self.BPSeasonInfo[value.SeasonId].Reward[value.Level].AddedReward = AddedReward
      if value.ModelId and type(value.ModelId) == "string" and type(value.ItemType) == "number" and value.ItemType == 2 then
        local avatarList = {}
        local str = split(value.ModelId, ",")
        for i = 1, #str do
          avatarList[i] = tonumber(str[i]) or 0
        end
        self.BPSeasonInfo[value.SeasonId].Reward[value.Level].AvatarList = avatarList
      end
    end
    self.BPSeasonInfo.Shop = {}
    for i = 1, #BPConfig.Shop do
      local value = BPConfig.Shop[i]
      self.BPSeasonInfo.Shop[i] = value
      if value.ModelId and type(value.ModelId) == "string" and value.Type == 2 then
        local avatarList = {}
        local str = split(value.ModelId, ",")
        for i = 1, #str do
          avatarList[i] = tonumber(str[i]) or 0
        end
        self.BPSeasonInfo.Shop[i].AvatarList = avatarList
      end
    end
    if BPConfig.Level then
      self.BPSeasonInfo.Exp = {}
      for key, value in pairs(BPConfig.Level) do
        local exp = {}
        exp.Exp = value.Exp
        exp.Level = value.Level
        self.BPSeasonInfo.Exp[value.Level] = exp
      end
    end
    if BPConfig.New_Reward then
      for key, value in pairs(BPConfig.New_Reward) do
        if not self.BPSeasonInfo[value.SeasonId] then
          self.BPSeasonInfo[value.SeasonId] = {}
        end
        if not self.BPSeasonInfo[value.SeasonId].New_Reward then
          self.BPSeasonInfo[value.SeasonId].New_Reward = {}
        end
        self.BPSeasonInfo[value.SeasonId].New_Reward[key] = value
        if value.FreeReward then
          local strFreeReward = split(value.FreeReward or "", ",")
          local strFreeQuality = split(value.Quality_free or "", ",")
          local strFreeItemType = split(value.ItemType_free or "", ",")
          local strFreeRewardValue = split(value.RewardValue_free or "", ",")
          local strFreeModelId = split(value.ModelId_free or "", ",")
          local FreeReward = {}
          for i = 1, #strFreeReward do
            local reward = split(strFreeReward[i] or "", "_")
            FreeReward[i] = {ItemId = 0, ItemNum = 0}
            if reward[1] and reward[2] then
              FreeReward[i].ItemId = tonumber(reward[1]) or 0
              FreeReward[i].ItemNum = tonumber(reward[2]) or 0
            end
            FreeReward[i].Quality = tonumber(strFreeQuality[i]) or 0
            FreeReward[i].ItemType = tonumber(strFreeItemType[i]) or 0
            FreeReward[i].RewardValue = tonumber(strFreeRewardValue[i]) or 0
            if FreeReward[i].ItemType ~= 0 then
              local ModelList = {}
              for i = 1, #strFreeModelId do
                ModelList[i] = tonumber(strFreeModelId[i])
              end
              FreeReward[i].ModelList = ModelList
            end
          end
          self.BPSeasonInfo[value.SeasonId].New_Reward[key].FreeReward = FreeReward
        end
        if value.PayReward then
          local strPayReward = split(value.PayReward or "", ",")
          local strPayQuality = split(value.Quality_pay or "", ",")
          local strPayItemType = split(value.ItemType_pay or "", ",")
          local strPayRewardValue = split(value.RewardValue_pay or "", ",")
          local strPayModelId = split(value.ModelId_pay or "", ",")
          local PayReward = {}
          for i = 1, #strPayReward do
            local reward = split(strPayReward[i] or "", "_")
            PayReward[i] = {ItemId = 0, ItemNum = 0}
            if reward[1] and reward[2] then
              PayReward[i].ItemId = tonumber(reward[1]) or 0
              PayReward[i].ItemNum = tonumber(reward[2]) or 0
            end
            PayReward[i].Quality = tonumber(strPayQuality[i]) or 0
            PayReward[i].ItemType = tonumber(strPayItemType[i]) or 0
            PayReward[i].RewardValue = tonumber(strPayRewardValue[i]) or 0
            if PayReward[i].ItemType ~= 0 then
              local ModelList = {}
              for i = 1, #strPayModelId do
                ModelList[i] = tonumber(strPayModelId[i])
              end
              PayReward[i].ModelList = ModelList
            end
          end
          self.BPSeasonInfo[value.SeasonId].New_Reward[key].PayReward = PayReward
        end
      end
    end
  end
  GetInst("BPMissionCfg"):RebuildData()
  StartNewBPBatchReportThread()
end

function NewBattlePassDataManager:GetCurSeasonLevelReward(rewardlist, level)
  if not rewardlist or not level then
    return
  end
  local lastItem = rewardlist[#rewardlist]
  if level > lastItem.Level then
    local makeRewardlist = self:InsertLevelRward(rewardlist)
    return self:GetCurSeasonLevelReward(makeRewardlist, level)
  end
  for i = 1, #rewardlist do
    local item = rewardlist[i]
    if item.Level == level then
      return item
    end
  end
  return nil
end

function NewBattlePassDataManager:InsertLevelRward(rewardlist, nInsertNum)
  nInsertNum = nInsertNum or 10
  local newRewardlist = copy_table(rewardlist)
  local lastItem = newRewardlist[#newRewardlist]
  for i = 1, nInsertNum do
    local item = copy_table(lastItem)
    item.Level = item.Level + i
    item.Exp = item.Exp + i * 300
    table.insert(newRewardlist, item)
  end
  return newRewardlist
end

function NewBattlePassDataManager:InsertLevelExp(explist, nInsertNum)
  nInsertNum = nInsertNum or 10
  local newExplist = explist
  local lastItem = newExplist[#newExplist]
  local lastButOneItem = newExplist[#newExplist - 1]
  for i = 1, nInsertNum do
    local item = copy_table(lastItem)
    item.Level = item.Level + i
    item.Exp = item.Exp + i * (lastItem.Exp - lastButOneItem.Exp)
    table.insert(newExplist, item)
  end
  return newExplist
end

function NewBattlePassDataManager:GetExpByLevel(explist, level)
  if not explist then
    return
  end
  local lastItem = explist[#explist]
  if level > lastItem.Level then
    self:InsertLevelExp(explist)
    return self:GetExpByLevel(explist, level)
  end
  return explist[level].Exp
end

function NewBattlePassDataManager:GetPBBasicConf()
  if ns_battle_pass_conf.battle_pass and ns_battle_pass_conf.battle_pass.Setting then
    return ns_battle_pass_conf.battle_pass.Setting
  end
  return nil
end

function NewBattlePassDataManager:GetBPConfBySeasonId(curSeason)
  local curSeason = curSeason or self:GetCurSeasonId()
  if curSeason and 0 < curSeason and ns_battle_pass_conf.battle_pass and ns_battle_pass_conf.battle_pass.Setting then
    return ns_battle_pass_conf.battle_pass.Setting[curSeason]
  end
  return nil
end

function NewBattlePassDataManager:GetBuyBpRewardCfg(curSeason)
  local curSeason = curSeason or self:GetCurSeasonId()
  if curSeason and self.BPRewardCfgInfo and self.BPRewardCfgInfo[curSeason] then
    return self.BPRewardCfgInfo[curSeason]
  end
  if curSeason and 0 < curSeason and ns_battle_pass_conf.battle_pass and ns_battle_pass_conf.battle_pass.reward_display then
    local buyRewardInfo = {}
    for i, v in ipairs(ns_battle_pass_conf.battle_pass.reward_display) do
      if v.SeasonId == curSeason and v.Payment_gear == 1 then
        table.insert(buyRewardInfo, v)
      end
    end
    table.sort(buyRewardInfo, function(rewardInfoA, rewardInfoB)
      return rewardInfoA.sort < rewardInfoB.sort
    end)
    if not self.BPRewardCfgInfo then
      self.BPRewardCfgInfo = {}
    end
    self.BPRewardCfgInfo[curSeason] = buyRewardInfo
    return buyRewardInfo
  end
  return {}
end

function NewBattlePassDataManager:GetBpBuyReward(Level)
  local id, name = self:GetBPSeasonInfo()
  local reward = self:GetBPConfRewardBySeasonId_New(id)
  MiniLog("NewBattlePassDataManager GetBpBuyReward", table2json(reward))
  local buyRewardInfo = deep_copy_table(self:GetBuyBpRewardCfg())
  local currentLevelReward = deep_copy_table(self:GetBPCardReward(Level))
  for i = #buyRewardInfo, 1, -1 do
    local v = buyRewardInfo[i]
    local levelReward = currentLevelReward[v.GoodsItem]
    if levelReward then
      currentLevelReward[v.GoodsItem] = nil
    end
  end
  local currentLevelReward = self:SortCardReward(currentLevelReward)
  local retTable = {}
  for i, v in ipairs(buyRewardInfo) do
    local quality, level = self:FundPayRewardQuality(v.GoodsItem)
    MiniLog("GetBpBuyReward quality, level", quality, level)
    level = level or 0
    quality = quality or 1
    local rewardItemInfo = {
      itemNum = v.Count,
      order = v.sort,
      itemId = v.GoodsItem,
      getLevel = level,
      quality = quality
    }
    table.insert(retTable, rewardItemInfo)
  end
  for i, v in ipairs(currentLevelReward) do
    table.insert(retTable, v)
  end
  return retTable
end

function NewBattlePassDataManager:FundPayRewardQuality(itemId)
  local id, name = self:GetBPSeasonInfo()
  local reward = self:GetBPConfRewardBySeasonId_New(id)
  MiniLog("NewBattlePassDataManager FundPayRewardQuality", itemId)
  for level, v in ipairs(reward) do
    if v.AddedReward then
      for j = 1, #v.AddedReward do
        local rewardCfg = v.AddedReward[j]
        if rewardCfg.ItemId == itemId then
          return rewardCfg.Quality, level
        end
      end
    end
    if v.PayReward then
      for j = 1, #v.PayReward do
        local rewardCfg = v.PayReward[j]
        if rewardCfg.ItemId == itemId then
          return rewardCfg.Quality, level
        end
      end
    end
  end
end

function NewBattlePassDataManager:GetBPCardReward(level)
  if self.bpCardReward and self.bpCardReward[level] then
    return self.bpCardReward[level]
  end
  local id, name = self:GetBPSeasonInfo()
  local reward = self:GetBPConfRewardBySeasonId_New(id)
  print("seasson reward cfg is", reward)
  local tempReward = {}
  for i = 1, level do
    local levelCfg = reward[i]
    if levelCfg then
      if levelCfg.AddedReward then
        for j = 1, #levelCfg.AddedReward do
          self:FilterItem(tempReward, levelCfg.AddedReward[j], i)
        end
      end
      if levelCfg.PayReward then
        for key, value in pairs(levelCfg.PayReward) do
          self:FilterItem(tempReward, value, i)
        end
      end
    end
  end
  if not self.bpCardReward then
    self.bpCardReward = {}
  end
  self.bpCardReward[level] = tempReward
  print("current level reward is", tempReward)
  return self.bpCardReward[level]
end

function NewBattlePassDataManager:SortCardReward(tempReward)
  local retTable = {}
  for i, v in pairs(tempReward) do
    table.insert(retTable, v)
  end
  if 1 < #retTable then
    table.sort(retTable, function(rewardA, rewardB)
      return rewardA.order < rewardB.order
    end)
  end
  return retTable
end

function NewBattlePassDataManager:FilterItem(resultTable, rewardCfg, level)
  local sortByItemType = {
    [1] = 1,
    [3] = 3,
    [6] = 4,
    [8] = 5,
    [4] = 7
  }
  local sortByItemID = {
    [10002] = 2,
    [10040] = 8,
    [10032] = 6
  }
  local showType = ItemDefCsv:get(rewardCfg.ItemId).ShowType
  local order = sortByItemType[showType] or sortByItemID[rewardCfg.ItemId]
  if not order then
    return
  end
  if not resultTable[rewardCfg.ItemId] then
    if level == nil then
      MiniLog("level is nil", gDebugTraceback())
    end
    local buyGetItemInfo = {
      itemNum = 0,
      order = order,
      itemId = rewardCfg.ItemId,
      getLevel = level,
      quality = rewardCfg.Quality
    }
    resultTable[rewardCfg.ItemId] = buyGetItemInfo
  end
  resultTable[rewardCfg.ItemId].itemNum = resultTable[rewardCfg.ItemId].itemNum + rewardCfg.ItemNum
end

function NewBattlePassDataManager:GetCurSeasonBigReward(id)
  local Setting = self:GetBPConfBySeasonId()
  if Setting and Setting.ModelId then
    if type(Setting.ModelId) == "string" then
      local temp = split(Setting.ModelId, ",")
      if id and temp[id] then
        return temp[id]
      else
        return temp[1]
      end
    elseif type(Setting.ModelId) == "number" then
      return Setting.ModelId
    end
  end
end

function NewBattlePassDataManager:GetCurSeasonId()
  local curTime = getServerNow()
  if ns_battle_pass_conf.battle_pass and ns_battle_pass_conf.battle_pass.Setting then
    local Setting = ns_battle_pass_conf.battle_pass.Setting
    for key, value in pairs(Setting) do
      if value.OpenTime and value.EndTime and curTime >= value.OpenTime and curTime <= value.EndTime then
        return value.SeasonId
      end
    end
  end
  return 0
end

function NewBattlePassDataManager:IsCurSeasonOpen(curSeason)
  local curSeason = curSeason or self:GetCurSeasonId()
  if curSeason and 0 < curSeason and ns_battle_pass_conf.battle_pass and ns_battle_pass_conf.battle_pass.Setting then
    local curTime = getServerNow()
    local Setting = ns_battle_pass_conf.battle_pass.Setting
    if Setting[curSeason] and Setting[curSeason].OpenTime and curTime >= Setting[curSeason].OpenTime and Setting[curSeason].EndTime and curTime <= Setting[curSeason].EndTime then
      return true
    end
  end
  return false
end

function NewBattlePassDataManager:GetCurSeasonTime(curSeason)
  local curSeason = curSeason or self:GetCurSeasonId()
  if curSeason and 0 < curSeason and ns_battle_pass_conf.battle_pass and ns_battle_pass_conf.battle_pass.Setting then
    local Setting = ns_battle_pass_conf.battle_pass.Setting
    if Setting[curSeason] and Setting[curSeason].OpenTime and Setting[curSeason].EndTime then
      return os.date("%Y.%m.%d", Setting[curSeason].OpenTime) .. "-" .. os.date("%Y.%m.%d", Setting[curSeason].EndTime)
    end
  end
  return ""
end

function NewBattlePassDataManager:GetBPConfRewardBySeasonId(curSeason)
  local curSeason = curSeason or self:GetCurSeasonId()
  if curSeason and 0 < curSeason and self.BPSeasonInfo and self.BPSeasonInfo[curSeason] then
    return self.BPSeasonInfo[curSeason].Reward
  end
  return nil
end

function NewBattlePassDataManager:GetBPConfRewardBySeasonId_New(curSeason)
  local curSeason = curSeason or self:GetCurSeasonId()
  if GetNewBpABResult() and curSeason and 0 < curSeason and self.BPSeasonInfo and self.BPSeasonInfo[curSeason] then
    return self.BPSeasonInfo[curSeason].New_Reward
  end
  return nil
end

function NewBattlePassDataManager:GetCurSeasonBPConfReward()
  local id, name = self:GetBPSeasonInfo()
  return self:GetBPConfRewardBySeasonId(id)
end

function NewBattlePassDataManager:GetCurSeasonBPConfReward_New()
  local id, name = self:GetBPSeasonInfo()
  return self:GetBPConfRewardBySeasonId_New(id)
end

function NewBattlePassDataManager:GetCurSeasonBPConfExp()
  return self.BPSeasonInfo.Exp
end

function NewBattlePassDataManager:GetCurSeasonBPConfExpByLevel(level)
  local expList = self:GetCurSeasonBPConfExp()
  return expList[level]
end

function NewBattlePassDataManager:AddSeasonReward(configLevel, maxLevel)
  local curSeason = self:GetCurSeasonId()
  if 0 < configLevel and curSeason and 0 < curSeason and self.BPSeasonInfo and self.BPSeasonInfo[curSeason] and (self.BPSeasonInfo[curSeason].Reward or self.BPSeasonInfo[curSeason].New_Reward) then
    for i = configLevel + 1, maxLevel do
      if self.BPSeasonInfo[curSeason].Reward then
        self.BPSeasonInfo[curSeason].Reward[i] = copy_table(self.BPSeasonInfo[curSeason].Reward[configLevel])
        self.BPSeasonInfo[curSeason].Reward[i].Level = self.BPSeasonInfo[curSeason].Reward[i - 1].Level + 1
        self.BPSeasonInfo[curSeason].Reward[i].Exp = self.BPSeasonInfo[curSeason].Reward[i - 1].Exp + 300
      end
      if GetNewBpABResult() and self.BPSeasonInfo[curSeason].New_Reward then
        self.BPSeasonInfo[curSeason].New_Reward[i] = copy_table(self.BPSeasonInfo[curSeason].New_Reward[configLevel])
        self.BPSeasonInfo[curSeason].New_Reward[i].Level = self.BPSeasonInfo[curSeason].New_Reward[i - 1].Level + 1
      end
    end
  end
end

function NewBattlePassDataManager:GetCurSeasonFirstRewardCount(curSeason)
  local curSeason = curSeason or self:GetCurSeasonId()
  if curSeason and 0 < curSeason and self.BPSeasonInfo and self.BPSeasonInfo[curSeason] then
    if GetNewBpABResult() then
      local reward = self.BPSeasonInfo[curSeason].New_Reward
      if reward and reward[1] and reward[1].PayReward then
        return #reward[1].PayReward
      end
    end
    local reward = self.BPSeasonInfo[curSeason].Reward
    if reward and reward[1] and reward[1].AddedReward then
      return #reward[1].AddedReward
    end
  end
  return 1
end

function NewBattlePassDataManager:GetBPConfShop()
  if self.BPSeasonInfo and self.BPSeasonInfo.Shop then
    return self.BPSeasonInfo.Shop
  end
  return nil
end

function NewBattlePassDataManager:GetBPMission()
  if ns_battle_pass_conf.battle_pass and ns_battle_pass_conf.battle_pass.Mission then
    return ns_battle_pass_conf.battle_pass.Mission
  end
  return nil
end

function NewBattlePassDataManager:GetBPMissionGroup()
  if ns_battle_pass_conf.battle_pass and ns_battle_pass_conf.battle_pass.MissionGroup then
    return ns_battle_pass_conf.battle_pass.MissionGroup
  end
  return nil
end

function NewBattlePassDataManager:ResetBPPlayerInfo()
  print("BP\230\130\166\228\186\171\229\141\161-\233\135\141\231\189\174\229\189\147\229\137\141\231\142\169\229\174\182BP\230\149\176\230\141\174")
  self.BPPlayerInfo = nil
end

function NewBattlePassDataManager:UpdateBPPlayerInfo(playerInfo, needCalculate)
  self.BPPlayerInfo = playerInfo
  self:UpdateBPPlayerExpAndLevel(needCalculate)
end

function NewBattlePassDataManager:getConfigLevel()
  return self.BPPlayerInfo.configLevel or 0
end

function NewBattlePassDataManager:UpdateBPPlayerExpAndLevel(needCalculate)
  local exp = self.BPPlayerInfo and self.BPPlayerInfo.season_exp or 0
  local level, maxLevel, configLevel = self.BPPlayerInfo.level, 120, 0
  local seasonReward
  if GetNewBpABResult() then
    seasonReward = self:GetBPConfRewardBySeasonId_New()
  else
    seasonReward = self:GetBPConfRewardBySeasonId()
  end
  if seasonReward and exp then
    local explist = self:GetCurSeasonBPConfExp()
    if not explist then
      return
    end
    self:GetExpByLevel(self:GetCurSeasonBPConfExp(), level > maxLevel and level or maxLevel)
    for index, value in ipairs(explist) do
      if exp >= value.Exp and level < value.Level then
        level = value.Level
      end
    end
    configLevel = #seasonReward
    self.BPPlayerInfo.configLevel = configLevel
    if 110 < level then
      maxLevel = level + 10
    else
      maxLevel = 120
    end
    if configLevel < maxLevel then
      self:AddSeasonReward(configLevel, maxLevel)
      self:GetExpByLevel(self:GetCurSeasonBPConfExp(), maxLevel)
    end
  end
  self.BPPlayerInfo.season_level = level
  self.BPPlayerInfo.max_level = maxLevel
  LogRedDot("BP\230\130\166\228\186\171\229\141\161-\230\155\180\230\150\176\231\173\137\231\186\167 level=", level, ",max_level=", max_level, gDebugTraceback())
end

function NewBattlePassDataManager:GetBPPlayerInfo()
  return self.BPPlayerInfo
end

function NewBattlePassDataManager:GetBPSeasonInfo()
  local id, name
  if self.BPPlayerInfo then
    id = self.BPPlayerInfo.season_id or 0
    name = self.BPPlayerInfo.season_name or ""
  end
  return id, name
end

function NewBattlePassDataManager:SetBPPlayerExp(exp)
  if self.BPPlayerInfo and self.BPPlayerInfo.season_exp and exp and 0 < exp then
    self.BPPlayerInfo.season_exp = self.BPPlayerInfo.season_exp + exp
  end
end

function NewBattlePassDataManager:GetBPPlayerExp()
  if self.BPPlayerInfo and self.BPPlayerInfo.season_exp then
    return self.BPPlayerInfo.season_exp
  end
  return 0
end

function NewBattlePassDataManager:SetBPPlayerScore(score)
  if self.BPPlayerInfo and self.BPPlayerInfo.integral and score then
    self.BPPlayerInfo.integral = score
  end
  local eventMgr = GetInst("eventMgr")
  eventMgr:dispatch(EnumGameEvent.BattlePass_OnScoreChange)
end

function NewBattlePassDataManager:GetBPPlayerScore()
  if self.BPPlayerInfo and self.BPPlayerInfo.integral then
    return self.BPPlayerInfo.integral
  end
  return 0
end

function NewBattlePassDataManager:SetPBCardBuySucc(tradeID)
  if self.BPPlayerInfo then
    if tradeID == 20 then
      self.BPPlayerInfo.purchase_card = 1
    end
    if tradeID == 201 then
      self.BPPlayerInfo.purchase_card_level = 1
    end
  end
  return false
end

function NewBattlePassDataManager:IsBPPlayerHaveCard()
  local hasOwnBPCard = GetInst("NewBattlePassPay"):isOwnBPCard()
  if self.BPPlayerInfo or hasOwnBPCard then
    if hasOwnBPCard then
      return hasOwnBPCard
    end
    return self.BPPlayerInfo.purchase_card == 1 or self.BPPlayerInfo.purchase_card_level == 1 or hasOwnBPCard
  end
  return false
end

function NewBattlePassDataManager:IsBPPlayerHaveLevel()
  if self.BPPlayerInfo and self.BPPlayerInfo.purchase_level then
    return self.BPPlayerInfo.purchase_level == 1 or self.BPPlayerInfo.purchase_card_level == 1
  end
  return false
end

function NewBattlePassDataManager:IsBPPlayerHaveReward()
  if self.BPPlayerInfo and self.BPPlayerInfo.redpoint then
    return self.BPPlayerInfo.redpoint > 0
  end
  return false
end

function NewBattlePassDataManager:GetBPPlayerCurLevel()
  if self.BPPlayerInfo and self.BPPlayerInfo.season_level then
    return self.BPPlayerInfo.season_level
  end
  return 0
end

function NewBattlePassDataManager:GetBPPlayerMaxLevel()
  if self.BPPlayerInfo and self.BPPlayerInfo.max_level then
    return self.BPPlayerInfo.max_level
  end
  return 0
end

function NewBattlePassDataManager:SetBPPlayerRewardState(rewardList)
  self.RewardList = rewardList
end

function NewBattlePassDataManager:GetBPPlayerRewardList()
  return self.RewardList
end

function NewBattlePassDataManager:GetBPPlayerRewardStateByLevel(level, id)
  if self.RewardList then
    local temp = self.RewardList
    for i = 1, #temp do
      if temp[i] and temp[i].level == level then
        if id then
          if id == 0 then
            return temp[i].status
          elseif 0 < id and temp[i].ex_reward then
            for j = 1, #temp[i].ex_reward do
              if temp[i].ex_reward[j] and temp[i].ex_reward[j].id == id then
                return temp[i].ex_reward[j].status
              end
            end
          end
        else
          return temp[i]
        end
      end
    end
  end
  return nil
end

function NewBattlePassDataManager:GetBPPlayerRewardIdByLevel(level)
  local stateList = GetInst("NewBattlePassDataManager"):GetBPPlayerRewardStateByLevel(level)
  if stateList and stateList.ex_reward then
    for i = 1, #stateList.ex_reward do
      if stateList.ex_reward[i].status == 1 then
        return stateList.ex_reward[i].id
      end
    end
  end
  return nil
end

function NewBattlePassDataManager:FindFirstNotReceiveReward()
  if self.RewardList and next(self.RewardList) then
    return self.RewardList[1]
  end
end

function NewBattlePassDataManager:GetBPPlayerAllRewardData()
  local parma = {
    bAddReward = false,
    TotleRewardValue = 0,
    LevelReward = {},
    AddedReward = {}
  }
  local curLevel = self:GetBPPlayerCurLevel()
  local bHasBp = self:IsBPPlayerHaveCard()
  local id, name = self:GetBPSeasonInfo()
  local rewardlist = self.RewardList
  if not rewardlist then
    return
  end
  local reward
  if GetNewBpABResult() then
    reward = self.BPSeasonInfo[id].New_Reward
  else
    reward = self.BPSeasonInfo[id].Reward
  end
  local tempLevel = {}
  local tempAdded = {}
  
  local function insertItem(list, key, value)
    if not list[key] then
      list[key] = {ItemId = key, ItemNum = 0}
    end
    list[key].ItemNum = list[key].ItemNum + value
  end
  
  for k, v in pairs(rewardlist) do
    local itemRewardInfo = v
    local itemReward = reward[itemRewardInfo.level]
    if itemRewardInfo and itemReward then
      if itemRewardInfo.status == 1 then
        if GetNewBpABResult() then
          if itemReward.FreeReward then
            for key, value in pairs(itemReward.FreeReward) do
              insertItem(tempLevel, value.ItemId, value.ItemNum)
            end
          end
        else
          insertItem(tempLevel, itemReward.LevelReward.ItemId, itemReward.LevelReward.ItemNum)
        end
      end
      local ex_reward = itemRewardInfo.ex_reward
      if GetNewBpABResult() then
        for index = 1, #ex_reward do
          local item = itemReward.PayReward[ex_reward[index].id]
          if item and ex_reward[index] and ex_reward[index].status == 1 then
            insertItem(tempLevel, item.ItemId, item.ItemNum)
          end
        end
      else
        for j = 1, #itemReward.AddedReward do
          local item = itemReward.AddedReward[j]
          if item and ex_reward[j] and ex_reward[j].status == 1 then
            insertItem(tempLevel, item.ItemId, item.ItemNum)
          end
        end
      end
      if not bHasBp and not parma.bAddReward and 0 < #ex_reward then
        parma.bAddReward = true
      end
    end
  end
  if not bHasBp then
    if GetNewBpABResult() then
      for i = 1, curLevel do
        local levelAward = reward[i]
        if levelAward.PayReward and next(levelAward.PayReward) then
          for key, value in pairs(levelAward.PayReward) do
            parma.TotleRewardValue = parma.TotleRewardValue + value.RewardValue
            insertItem(tempAdded, value.ItemId, value.ItemNum)
          end
        end
      end
    else
      for i = 1, curLevel do
        local levelAward = reward[i]
        if levelAward.IsPay == 1 then
          parma.TotleRewardValue = parma.TotleRewardValue + levelAward.RewardValue
          for j = 1, #levelAward.AddedReward do
            insertItem(tempAdded, levelAward.AddedReward[j].ItemId, levelAward.AddedReward[j].ItemNum)
          end
        end
      end
    end
  end
  for k, v in pairs(tempLevel) do
    table.insert(parma.LevelReward, v)
  end
  if #parma.LevelReward > 1 then
    table.sort(parma.LevelReward, function(a, b)
      return a.ItemId < b.ItemId
    end)
  end
  for k, v in pairs(tempAdded) do
    table.insert(parma.AddedReward, v)
  end
  if #parma.AddedReward > 1 then
    table.sort(parma.AddedReward, function(a, b)
      return a.ItemId < b.ItemId
    end)
  end
  if not bHasBp and 0 < #parma.AddedReward then
    parma.bAddReward = true
  end
  return parma
end

function NewBattlePassDataManager:SetBPPlayerExchangeState(list)
  self.BPPlayerInfo.ExchangeList = list
end

function NewBattlePassDataManager:GetBPPlayerExchangeState(goodId)
  if self.BPPlayerInfo.ExchangeList and goodId then
    for i = 1, #self.BPPlayerInfo.ExchangeList do
      if goodId == self.BPPlayerInfo.ExchangeList[i].goodid then
        return self.BPPlayerInfo.ExchangeList[i].count
      end
    end
  end
  return 0
end

function NewBattlePassDataManager:UpdateRewardRedDot(rewardList)
  NewRedDotMgr:CancelRedDot(NewRedDotConst.E_DataType.BpReward)
  local TAG = "BP\230\130\166\228\186\171\229\141\161-"
  local rewardDatas = self:GetCurSeasonBPConfReward_New()
  if not rewardDatas then
    LogRedDot(TAG .. "\229\165\150\229\138\177-\232\191\152\230\178\161\230\156\137\230\139\137\229\136\176\230\149\176\230\141\174\239\188\140\229\143\175\232\131\189\230\152\175ABTest\232\191\152\230\178\161\230\156\137\230\139\137\229\136\176\239\188\140\231\173\137\229\164\167\229\142\133\228\184\187\229\138\168\229\136\183\230\150\176")
    return
  end
  local curLevel = self:GetBPPlayerCurLevel()
  local totalLevel = self:GetBPPlayerMaxLevel()
  local totalRedDot = 0
  for level = 1, curLevel do
    local levelRewardData = rewardDatas[level]
    for i = 1, 2 do
      if levelRewardData and levelRewardData.FreeReward and levelRewardData.FreeReward[i] then
        local redDotKey = "LevelFree" .. level .. "_" .. i
        local free_state = GetInst("NewBattlePassDataManager"):GetBPPlayerRewardStateByLevel(levelRewardData.Level, 0)
        if free_state and free_state == 1 then
          NewRedDotMgr:UpdateRedDotItem(NewRedDotConst.E_DataType.BpReward, redDotKey)
          totalRedDot = totalRedDot + 1
        else
          NewRedDotMgr:CancelRedDotItem(NewRedDotConst.E_DataType.BpReward, redDotKey)
        end
      end
      if levelRewardData and levelRewardData.PayReward and levelRewardData.PayReward[i] then
        local redDotKey = "LevelPay" .. level .. "_" .. i
        local pay_state = GetInst("NewBattlePassDataManager"):GetBPPlayerRewardStateByLevel(levelRewardData.Level, i)
        if pay_state and pay_state == 1 then
          NewRedDotMgr:UpdateRedDotItem(NewRedDotConst.E_DataType.BpReward, redDotKey)
          totalRedDot = totalRedDot + 1
        else
          NewRedDotMgr:CancelRedDotItem(NewRedDotConst.E_DataType.BpReward, redDotKey)
        end
      end
    end
  end
  LogRedDot(TAG .. "\229\165\150\229\138\177-\231\186\162\231\130\185\230\128\187\230\149\176=" .. totalRedDot, ",\231\148\168\230\136\183=", AccountManager:getUin())
  NewRedDotMgr:RefreshRedDot(NewRedDotConst.E_DataType.BpReward)
end

function NewBattlePassDataManager:UpdateMissionRedDot(taskList)
  if not taskList then
    taskList = {}
    taskList.common = GetInst("BPMissionCfg"):GetWeekMissionGroups()
    taskList.challenge = GetInst("BPMissionCfg"):GetChallengeMissionGroups()
  end
  local TAG = "BP\230\130\166\228\186\171\229\141\161-"
  NewRedDotMgr:CancelRedDot(NewRedDotConst.E_DataType.BPMission)
  local totalMission = 0
  if taskList.common and type(taskList.common) == "table" then
    local groupType = 1
    for week, weekMission in ipairs(taskList.common) do
      local groupId = weekMission.groupID
      local missionList = weekMission.missionList
      if missionList then
        for id, mission in ipairs(missionList) do
          local taskId = mission.id
          local redDotKey = groupType .. "_" .. groupId .. "_" .. taskId
          if mission.state == 1 then
            totalMission = totalMission + 1
            NewRedDotMgr:UpdateRedDotItem(NewRedDotConst.E_DataType.BPMission, redDotKey)
          else
            NewRedDotMgr:CancelRedDotItem(NewRedDotConst.E_DataType.BPMission, redDotKey)
          end
        end
      end
    end
  end
  LogRedDot(TAG .. "\228\187\187\229\138\161-\231\186\162\231\130\185\230\128\187\230\149\176=", totalMission)
  NewRedDotMgr:RefreshRedDot(NewRedDotConst.E_DataType.BPMission)
  NewRedDotMgr:CancelRedDot(NewRedDotConst.E_DataType.BpChallenge)
  local totalChallenge = 0
  if taskList.challenge and type(taskList.challenge) == "table" then
    local groupType = 2
    for missionType, challengeMission in ipairs(taskList.challenge) do
      local groupId = challengeMission.groupID
      local missionList = challengeMission.missionList
      for id, mission in ipairs(missionList) do
        local taskId = mission.id
        local redDotKey = groupType .. "_" .. groupId .. "_" .. taskId
        if mission.state == 1 then
          totalChallenge = totalChallenge + 1
          NewRedDotMgr:UpdateRedDotItem(NewRedDotConst.E_DataType.BpChallenge, redDotKey)
        else
          NewRedDotMgr:CancelRedDotItem(NewRedDotConst.E_DataType.BpChallenge, redDotKey)
        end
      end
    end
  end
  LogRedDot(TAG .. "\230\140\145\230\136\152-\231\186\162\231\130\185\230\128\187\230\149\176=", totalChallenge, ",\231\148\168\230\136\183=", AccountManager:getUin())
  NewRedDotMgr:RefreshRedDot(NewRedDotConst.E_DataType.BpChallenge)
end
