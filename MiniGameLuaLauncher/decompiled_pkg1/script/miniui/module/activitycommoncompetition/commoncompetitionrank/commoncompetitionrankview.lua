local CommonCompetitionRankView = Class("CommonCompetitionRankView", ClassList.UIBaseView)

function CommonCompetitionRankView:Create(param)
  return ClassList.CommonCompetitionRankView.new(param)
end

function CommonCompetitionRankView:Init(param)
  self.root:SetFrameStrata(FS_MEDIUM)
  local playerCenterLevel = getglobal("PlayerExhibitionCenter"):GetFrameLevel()
  local roomFrameLevel = getglobal("RoomFrame"):GetFrameLevel()
  self.root:SetFrameLevel(playerCenterLevel - 1)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  print("CommonCompetitionRankView:Init 1")
end

function CommonCompetitionRankView:Start()
  self.widgets.listView_rank:setVirtual()
  self.widgets.listView_rank:setNumItems(0)
  self.widgets.rewardGroup_listReward:setNumItems(0)
  self:updateRankTopView()
end

function CommonCompetitionRankView:refresh(count)
  if GetInst("MiniUIManager"):IsShown("CommonCompetitionRankAutoGen") then
    if tolua.isnull(self.root) then
      return
    end
    self.widgets.listView_rank:setNumItems(count)
    local localPvpConfigs = GetInst("CommonCompetitionManager"):getCachePvpRankConfigData()
    if localPvpConfigs and localPvpConfigs.reward and localPvpConfigs.reward.award then
      self.widgets.rewardGroup_listReward:setNumItems(#localPvpConfigs.reward.award)
    end
    self:refreshPvpRankTitleView()
  end
end

function CommonCompetitionRankView:DoUpdate()
end

function CommonCompetitionRankView:updateRankTopView()
  self.widgets.main_bgTexture:setURL("ui/mobile/texture0/bigtex/bg_common_competition_rank.png")
  self.widgets.topComp_totalDetailTitle:setText(string.format("%s/%s/%s", GetS(50593), GetS(50594), GetS(50595)))
  self.widgets.btn_show_adPanel:getChild("n1"):setVisible(false)
end

function CommonCompetitionRankView:updateRankOwnInfoView(ownInfo)
  if GetInst("MiniUIManager"):IsShown("CommonCompetitionRankAutoGen") then
    if tolua.isnull(self.root) then
      return
    end
    self.widgets.ownPanel_rank:setText(ownInfo.rank or GetS(50652))
    self.widgets.ownPanel_name:setText(AccountManager:getNickName() or "...")
    self.widgets.ownPanel_uin:setText(AccountManager:getUin() or "...")
    self.widgets.ownPanel_score:setText(ownInfo.score or "...")
    self.widgets.ownPanel_totalCnt:setText(ownInfo.join or "...")
    self.widgets.ownPanel_totalDetail:setText(string.format("%s/%s/%s", ownInfo.win or "...", ownInfo.lose or "...", ownInfo.draw or "..."))
    self.widgets.ownPanel_lastGameTime:setText(os.date("%m/%d/ %H:%M", ownInfo.last_join or "..."))
    self:updateViretualCoinData()
  end
end

function CommonCompetitionRankView:updateViretualCoinData()
  local ownInfoData = GetInst("CommonCompetitionManager"):getRankOwnInfoData()
  local localPvpConfigs = GetInst("CommonCompetitionManager"):getCachePvpRankConfigData()
  local subConfigs = GetInst("CommonCompetitionManager"):getPvpSubConfigData(2)
  local propId = tonumber(subConfigs.propsConfig[1].id)
  
  local function findConfigById(config, id, respType)
    if config and id then
      for k, item in pairs(config) do
        if id == tonumber(item.extraRewardId) or id == item.id then
          if respType then
            return tonumber(item.limitPeriod) or tonumber(item.period_type)
          else
            return tonumber(item.limitNum) or tonumber(item.calc)
          end
        end
      end
    end
    return nil
  end
  
  local currentCoin = findConfigById(ownInfoData.pvplimit, propId) or 0
  local totalCoin = findConfigById(localPvpConfigs.rewardLimit.limit, propId)
  local periodType = findConfigById(localPvpConfigs.rewardLimit.limit, propId, true)
  if periodType then
    if periodType == 1 then
      self.widgets.txt_dailyLimit:setText(string.format(GetS(55284), string.format("[color=#EEE569]%s[/color]", currentCoin), totalCoin))
    elseif periodType == 2 then
      self.widgets.txt_dailyLimit:setText(string.format(GetS(55438), string.format("[color=#EEE569]%s[/color]", currentCoin), totalCoin))
    elseif periodType == 3 then
      self.widgets.txt_dailyLimit:setText(string.format(GetS(55439), string.format("[color=#EEE569]%s[/color]", currentCoin), totalCoin))
    elseif periodType == 4 then
      self.widgets.txt_dailyLimit:setText("")
    end
  else
    self.widgets.txt_dailyLimit:setText("")
  end
  self.widgets.txt_totalCoins:setText(GetInst("CommonCompetitionManager"):getCompetitionRewardConins())
end

function CommonCompetitionRankView:refreshPvpRankTitleView()
  local localPvpConfigs = GetInst("CommonCompetitionManager"):getCachePvpRankConfigData()
  local state = GetInst("CommonCompetitionManager"):getPvPRankActivityState()
  if localPvpConfigs then
    local remoteRankingConfig = GetInst("CommonCompetitionManager"):getPvpSubConfigData(4)
    local titleConfig = GetInst("CommonCompetitionManager"):getConfigByLang(remoteRankingConfig.langConfig)
    self.widgets.rankIntro_contentValue:setText(GenerateUBBStr(titleConfig.desc) or "")
    self.widgets.txt_rankTitle:setText(titleConfig.theme or "")
    GetInst("CommonCompetitionManager"):loadPvpMapBackImage(remoteRankingConfig.pic, self.widgets.main_bgTexture)
    local remoteIndexConfig = GetInst("CommonCompetitionManager"):getPvpSubConfigData(2)
    self.widgets.btn_show_adPanel:setIcon(GetInst("CommonCompetitionManager"):getRewardPropIconTexture(self.widgets.btn_moneyObtain, tonumber(remoteIndexConfig.propsConfig[1].id)))
  end
  self.updateRemainTime = GetInst("CommonCompetitionManager"):nextUpdateRemainTime(localPvpConfigs.autoAwardReceiveTime)
  self:updatePvpRankTimeTitle()
  local cfg = CanViewActivity:GetCfgById(1082)
  local url = CanViewActivity:GetCfgJumpUrl(cfg)
  standReportEvent("93", "RANK_PAGE", "-", "view", {act_id = url})
end

function CommonCompetitionRankView:updatePvpRankTimeTitle()
  local localConfigData = GetInst("CommonCompetitionManager"):getCachePvpRankConfigData()
  local state = GetInst("CommonCompetitionManager"):getPvPRankActivityState()
  if not localConfigData and not next(localConfigData) then
    return
  end
  if state == 0 then
    self.widgets.txt_rankDesc:setText(GetS(70791))
  elseif state == 1 or state == 2 then
    local startTime = GetInst("CommonCompetitionManager"):strConvertToUnixTime(localConfigData.activityStartTime, localConfigData.timeType)
    local endTime = GetInst("CommonCompetitionManager"):strConvertToUnixTime(localConfigData.activityEndTime, localConfigData.timeType)
    local startDay = os.date("%m/%d %H:%M", startTime)
    local endDay = os.date("%m/%d %H:%M", endTime)
    local awardEndTime = GetInst("CommonCompetitionManager"):strConvertToUnixTime(localConfigData.autoAwardReceiveTime, localConfigData.timeType)
    local awardStartDay = os.date("%m/%d %H:%M", awardStartTime)
    local awardEndDay = os.date("%m/%d %H:%M", awardEndTime)
    local langId = get_game_lang() or "nil"
    if langId == 16 or langId == 14 or langId == 13 or langId == 11 or langId == 10 or langId == 18 then
      startDay = os.date("%d/%m %H:%M", startTime)
      endDay = os.date("%d/%m %H:%M", endTime)
      awardEndDay = os.date("%d/%m %H:%M", awardEndTime)
    end
    self.widgets.txt_rankDesc:setText(string.format("%s%s-%s     %s%s", GetS(35951), startDay, endDay, GetS(50659), awardEndDay))
  elseif state == 3 then
    self.widgets.txt_rankDesc:setText(GetS(50579))
  end
end

function CommonCompetitionRankView:refreshRemainTime()
  if self.updateRemainTime then
    self.updateRemainTime = self.updateRemainTime - 60
    if self.updateRemainTime > 0 then
      self.widgets.txt_rankDesc:setVisible(true)
      local hours = math.floor(self.updateRemainTime / 3600) % 24
      local minutes = math.floor(self.updateRemainTime / 60) % 60
      self.widgets.txt_rankDesc:setText(string.format(GetS(55285), hours, minutes))
    else
      self.widgets.txt_rankDesc:setVisible(false)
    end
  else
    self.widgets.txt_rankDesc:setVisible(false)
  end
end

function CommonCompetitionRankView:UpdateRankListCellAtIndex(cell, idx, info)
  if not cell then
    return
  end
  local item = tolua.cast(cell, "miniui.GButton")
  local rankNo = item:getChild("title_ranking")
  local rankName = item:getChild("title_name")
  local rankUin = item:getChild("title_ID")
  local rankScore = item:getChild("title_score")
  local rankCount = item:getChild("title_sessions")
  local rankCountDetail = item:getChild("title_winlose")
  local rankTime = item:getChild("title_time")
  rankNo:setText(idx)
  rankName:setText(info.nick_name)
  rankUin:setText(info.uin)
  rankScore:setText(info.score)
  rankCount:setText(info.join)
  rankCountDetail:setText(string.format("%s/%s/%s", info.win, info.lose, info.draw))
  rankTime:setText(os.date("%m/%d/ %H:%M", info.last_join))
end

function CommonCompetitionRankView:UpdateRewardListCellAtIndex(cell, idx, info)
  if not cell then
    return
  end
  local item = tolua.cast(cell, "miniui.GButton")
  local title = item:getChild("title")
  local propListView = item:getChild("prop_list")
  local rankIndex = string.split(info.rank, "-")
  title:setText(string.format("No.%d ~ No.%d", rankIndex[1], rankIndex[2]))
  local parentId = idx
  GetInst("MiniUIComponents"):setCallback(propListView, "GList.itemRenderer", function(comp, idx, obj)
    if self.UpdateRewardPropListCellAtIndex then
      self:UpdateRewardPropListCellAtIndex(comp, idx, obj, parentId)
    end
  end)
  local btnGetReward = item:getChild("btn_reward")
  local ownPvpRankInfo = GetInst("CommonCompetitionManager"):getRankOwnInfoData()
  local rewardState = GetInst("CommonCompetitionManager"):getCurrentRewardState()
  if rewardState == 1 and ownPvpRankInfo and ownPvpRankInfo.self and ownPvpRankInfo.self.rank and 1 < #rankIndex and ownPvpRankInfo.self.rank >= tonumber(rankIndex[1]) and ownPvpRankInfo.self.rank <= tonumber(rankIndex[2]) then
    MiniLog("####: ", "rewardState: " .. rewardState, rankIndex, "ownRank: " .. ownPvpRankInfo.self.rank)
    if btnGetReward and not tolua.isnull(btnGetReward) then
      local customIdx = item:getCustomData()
      if customIdx and tonumber(customIdx) then
        return
      else
        item:setCustomData(customIdx)
      end
      GetInst("MiniUIEventDispatcher"):addEventListener(btnGetReward, UIEventType_Click, function(obj, context)
        local ownPvpRankInfo = GetInst("CommonCompetitionManager"):getRankOwnInfoData()
        if ownPvpRankInfo and ownPvpRankInfo.hasreward and ownPvpRankInfo.hasreward.reward then
          return
        end
        if self.isGetingRewardFlag then
          return
        end
        self.isGetingRewardFlag = true
        GetInst("CommonCompetitionManager"):getPvpRankRewardProp(function()
          if tolua.isnull(self.root) then
            return
          end
          self.isGetingRewardFlag = false
          self.widgets.rewardGroup_listReward:setNumItems(0)
          local ownPvpRankInfo = GetInst("CommonCompetitionManager"):getRankOwnInfoData()
          ownPvpRankInfo.hasreward.reward = true
          GetInst("CommonCompetitionManager"):setRankOwnInfoData(ownPvpRankInfo)
          local localPvpConfigs = GetInst("CommonCompetitionManager"):getCachePvpRankConfigData()
          self.widgets.rewardGroup_listReward:setNumItems(#localPvpConfigs.reward.award)
          ShowGameTips(GetS(50563))
        end)
        local rewardInfo = GetInst("CommonCompetitionManager"):getRewardDescList(idx + 1) or {}
        local rewardList = {}
        if rewardInfo and rewardInfo.virtualAward then
          for _, propItem in pairs(rewardInfo.virtualAward) do
            local itemDef = ItemDefCsv:get(tonumber(propItem.awardId))
            table.insert(rewardList, {
              extra_id = propItem.awardId,
              extra_id_type = itemDef.Type or 0
            })
          end
        end
        local cfg = CanViewActivity:GetCfgById(1082)
        local url = CanViewActivity:GetCfgJumpUrl(cfg)
        standReportEvent("93", "RANK_PAGE", "RankReward", "click", {
          act_id = url,
          rewardList = rewardList,
          standby1 = ownPvpRankInfo.self.rank or 0
        })
      end)
    end
  end
  propListView:setNumItems(#info.virtualAward)
end

function CommonCompetitionRankView:UpdateRewardPropListCellAtIndex(comp, idx, cell, parentId)
  idx = idx + 1
  local info = GetInst("CommonCompetitionManager"):getRewardDescList(parentId) or {}
  if not cell then
    return
  end
  local item = tolua.cast(cell, "miniui.GButton")
  local num = tolua.cast(item:getChild("num"), "miniui.GTextField")
  local propBg = item:getChild("bg")
  local propIcon = item:getChild("icon")
  propBg:setURL("ui://activity_commonCompetition_main/img_zudui/board_shop_violet")
  propIcon:setURL(GetInst("CommonCompetitionManager"):getRewardPropIconTexture(propIcon, tonumber(info.virtualAward[idx].awardId)))
  GetInst("MiniUIEventDispatcher"):addEventListener(propIcon, UIEventType_Click, function(obj, context)
    local propId = tonumber(info.virtualAward[idx].awardId)
    local itemDef = ItemDefCsv:get(propId)
    SetMTipsInfo(-1, itemDef.Name, false, propId)
    UpdateMTipsPosForMiniUINode_left(obj:getParent())
  end)
  num:setText(string.format("x<font size=\"20\">%d", info.virtualAward[idx].number))
end

function CommonCompetitionRankView:showRewardPropDetail(id, num)
  local itemDef = ItemDefCsv:get(id)
  self.widgets.propInfo_icon:setURL(GetInst("CommonCompetitionManager"):getRewardPropIconTexture(propIcon, tonumber(id)))
  self.widgets.propInfo_name:setText(itemDef.Name)
  self.widgets.propInfo_desc:setText(GenerateUBBStr(itemDef.Desc))
  self.widgets.propInfo_num:setText("X" .. num)
end
