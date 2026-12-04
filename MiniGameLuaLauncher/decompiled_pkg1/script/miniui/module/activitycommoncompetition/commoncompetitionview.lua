local CommonCompetitionView = Class("CommonCompetitionView", ClassList.UIBaseView)

function CommonCompetitionView:Create(param)
  return ClassList.CommonCompetitionView.new(param)
end

function CommonCompetitionView:Init(param)
  self.root:SetFrameStrata(FS_MEDIUM)
  local playerCenterLevel = getglobal("PlayerExhibitionCenter"):GetFrameLevel()
  local roomFrameLevel = getglobal("RoomFrame"):GetFrameLevel()
  self.root:SetFrameLevel(playerCenterLevel - 2)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function CommonCompetitionView:DoUpdate()
end

function CommonCompetitionView:Start()
  if not self.widgets or not self.root then
    return
  end
  self:updatePvpStaticView()
  self:refreshPvpContentView()
  HideNoTransparentLoadLoop()
end

function CommonCompetitionView:loadMapCover(subConfig, state)
  if not subConfig then
    return
  end
  if subConfig.pic then
    GetInst("CommonCompetitionManager"):loadPvpMapBackImage(subConfig.pic, self.widgets.main_bgTexture)
  end
  if #subConfig.mapConfig == 1 then
    self.widgets.ctrl_enterMap:setSelectedIndex(0)
    local url = subConfig.mapConfig[1].cover
    if url then
      GetInst("CommonCompetitionManager"):loadPvpMapBackImage(url, self.widgets.Map1_comp1_load_card)
    end
    local langConfig = GetInst("CommonCompetitionManager"):getConfigByLang(subConfig.mapConfig[1].mapLangConfig)
    self.widgets.Map1_comp1_map_title:setText(langConfig.name or "")
    self.widgets.Map1_comp1_map_enter:setVisible(state == 1)
  elseif #subConfig.mapConfig == 2 then
    self.widgets.ctrl_enterMap:setSelectedIndex(1)
    local url = subConfig.mapConfig[1].cover
    if url then
      GetInst("CommonCompetitionManager"):loadPvpMapBackImage(url, self.widgets.Map2_comp1_load_card)
    end
    local langConfig = GetInst("CommonCompetitionManager"):getConfigByLang(subConfig.mapConfig[1].mapLangConfig)
    self.widgets.Map2_comp1_map_title:setText(langConfig.name or "")
    url = subConfig.mapConfig[2].cover
    if url then
      GetInst("CommonCompetitionManager"):loadPvpMapBackImage(url, self.widgets.Map2_comp2_load_card)
    end
    langConfig = GetInst("CommonCompetitionManager"):getConfigByLang(subConfig.mapConfig[2].mapLangConfig)
    self.widgets.Map2_comp2_map_title:setText(langConfig.name or "")
    self.widgets.Map2_comp1_map_enter:setVisible(state == 1)
    self.widgets.Map2_comp2_map_enter:setVisible(state == 1)
  elseif #subConfig.mapConfig == 3 then
    self.widgets.ctrl_enterMap:setSelectedIndex(2)
    local url = subConfig.mapConfig[1].cover
    if url then
      GetInst("CommonCompetitionManager"):loadPvpMapBackImage(url, self.widgets.Map3_comp1_load_card)
    end
    local langConfig = GetInst("CommonCompetitionManager"):getConfigByLang(subConfig.mapConfig[1].mapLangConfig)
    self.widgets.Map3_comp1_map_title:setText(langConfig.name or "")
    url = subConfig.mapConfig[2].cover
    if url then
      GetInst("CommonCompetitionManager"):loadPvpMapBackImage(url, self.widgets.Map3_comp2_load_card)
    end
    langConfig = GetInst("CommonCompetitionManager"):getConfigByLang(subConfig.mapConfig[2].mapLangConfig)
    self.widgets.Map3_comp2_map_title:setText(langConfig.name or "")
    url = subConfig.mapConfig[3].cover
    if url then
      GetInst("CommonCompetitionManager"):loadPvpMapBackImage(url, self.widgets.Map3_comp3_load_card)
    end
    langConfig = GetInst("CommonCompetitionManager"):getConfigByLang(subConfig.mapConfig[3].mapLangConfig)
    self.widgets.Map3_comp3_map_title:setText(langConfig.name or "")
    self.widgets.Map3_comp1_map_enter:setVisible(state == 1)
    self.widgets.Map3_comp2_map_enter:setVisible(state == 1)
    self.widgets.Map3_comp3_map_enter:setVisible(state == 1)
  end
end

function CommonCompetitionView:updatePvpStaticView()
  self.widgets.main_bgTexture:setURL("ui/mobile/texture0/bigtex/bg_common_ompetition_event.png")
  self.widgets.Map1_comp1_load_card:setURL("ui/mobile/texture0/bigtex/bg_common_competition_card.png")
  self.widgets.Map2_comp1_load_card:setURL("ui/mobile/texture0/bigtex/bg_common_competition_card.png")
  self.widgets.Map2_comp2_load_card:setURL("ui/mobile/texture0/bigtex/bg_common_competition_card.png")
  self.widgets.Map3_comp1_load_card:setURL("ui/mobile/texture0/bigtex/bg_common_competition_card.png")
  self.widgets.Map3_comp2_load_card:setURL("ui://activity_commonCompetition_main/c_img/img_map_s")
  self.widgets.Map3_comp3_load_card:setURL("ui://activity_commonCompetition_main/c_img/img_map_s")
end

function CommonCompetitionView:refreshPvpContentView()
  if not GetInst("CommonCompetitionManager"):hitPvpLocalConfigs() then
    GetInst("MiniUIManager"):CloseUI("CommonCompetitionAutoGen", true)
    GetInst("CommonCompetitionManager"):resetRequestDataFlag()
    return
  end
  local cfg = CanViewActivity:GetCfgById(1082)
  local url = CanViewActivity:GetCfgJumpUrl(cfg)
  standReportEvent("93", "MAIN_PAGE", "-", "view", {act_id = url})
  local state = GetInst("CommonCompetitionManager"):getPvPActivityState()
  if state == 0 then
    self.widgets.top_actTimeDesc:setText(GetS(70791))
  elseif state == 1 then
    local localConfigData = GetInst("CommonCompetitionManager"):getCachePvpConfigData()
    if localConfigData and localConfigData.basic then
      local startTime = GetInst("CommonCompetitionManager"):strConvertToUnixTime(localConfigData.basic.basicCondition.timeStart, localConfigData.basic.basicCondition.localTimeSwitch)
      local endTime = GetInst("CommonCompetitionManager"):strConvertToUnixTime(localConfigData.basic.basicCondition.timeEnd, localConfigData.basic.basicCondition.localTimeSwitch)
      local startDay = os.date("%m/%d %H:%M", startTime)
      local endDay = os.date("%m/%d %H:%M", endTime)
      local langId = get_game_lang() or "nil"
      if langId == 16 or langId == 14 or langId == 13 or langId == 11 or langId == 10 or langId == 18 then
        startDay = os.date("%d/%m %H:%M", startTime)
        endDay = os.date("%d/%m %H:%M", endTime)
      end
      self.widgets.top_actTimeDesc:setText(string.format("%s%s-%s", GetS(35951), startDay, endDay))
    end
  elseif state == 2 then
    self.widgets.top_actTimeDesc:setText(GetS(50579))
  end
  local subConfig = GetInst("CommonCompetitionManager"):getPvpSubConfigData(2)
  if subConfig and subConfig.langConfig then
    local titleConfig = GetInst("CommonCompetitionManager"):getConfigByLang(subConfig.langConfig)
    self.widgets.pvpIntro_contentValue:setText(GenerateUBBStr(titleConfig.desc) or "")
    self.widgets.top_title:setText(titleConfig.theme or "")
    self:loadMapCover(subConfig, state)
    self.widgets.btn_show_adPanel:setIcon(GetInst("CommonCompetitionManager"):getRewardPropIconTexture(self.widgets.btn_moneyObtain, tonumber(subConfig.propsConfig[1].id)))
    self.widgets.sharerewardStateImgCup:setURL(GetInst("CommonCompetitionManager"):getRewardPropIconTexture(self.widgets.btn_moneyObtain, tonumber(subConfig.propsConfig[1].id)))
  end
  self.updateRemainTime = GetInst("CommonCompetitionManager"):nextUpdateRemainTime("2022-11-11 00:00:00")
  self:refreshRemainTime()
  self:updateCoinsNum()
end

function CommonCompetitionView:updateCoinsNum()
  self.widgets.totalCoin:setText(GetInst("CommonCompetitionManager"):getCompetitionRewardConins())
end

function CommonCompetitionView:refreshRemainTime()
  if tolua.isnull(self.root) then
    return
  end
  self.widgets.remainTime_group:setVisible(false)
end
