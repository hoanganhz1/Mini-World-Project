local PvpCompetitionView = Class("PvpCompetitionView", ClassList.UIBaseView)

function PvpCompetitionView:Create(param)
  return ClassList.PvpCompetitionView.new(param)
end

function PvpCompetitionView:Init(param)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function PvpCompetitionView:Start()
  if not self.widgets or not self.widgets.rewardGroup_listReward then
    return
  end
  self.widgets.rewardGroup_listReward:setNumItems(0)
  self:updatePvpStaticView()
  self:refreshPvpContentView()
  HideNoTransparentLoadLoop()
end

function PvpCompetitionView:loadMapCover()
  local sonConfig = GetInst("PvpCompetitionManager"):getPvpSonConfigData()
  local localConfigs = GetInst("PvpCompetitionManager"):getCachePvpConfigData()
  local url = sonConfig.map
  if not url then
    return
  end
  GetInst("PvpCompetitionManager"):loadPvpMapBackImage(url, self.widgets.img_mainMapBg)
  self.widgets.rewardGroup_listReward:setNumItems(#localConfigs.reward.award)
end

function PvpCompetitionView:updatePvpStaticView()
  self.widgets.main_bgTexture:setURL("ui/mobile/texture0/bigtex/img_PVP_board_bg_pvp.png")
  self.widgets.top_loaderBg:setURL("ui/mobile/texture0/bigtex/img_PVP_tittle_big_yellow_pvp.png")
  self.root:getChild("n83"):setURL("ui://activity_PVP_Eventupgrade/img_pvp/board_tipes_pvp")
  self.widgets.img_mainMapBg:setURL("ui://activity_PVP_Eventupgrade/img_pvp/img_placeholder")
  self.widgets.txt_title_myscore:setText(GetS(50565))
  self.widgets.txt_title_myrank:setText(GetS(50564))
  self.widgets.btn_jumpToGame:setTitle(GetS(50570))
  self.widgets.rewardGroup_btnConfirm:setText(GetS(50591))
  self.widgets.ownInfo_victory_title:setText(GetS(50593))
  self.widgets.ownInfo_defeat_title:setText(GetS(50594))
  self.widgets.ownInfo_draw_title:setText(GetS(50595))
  self.widgets.ownInfo_totalCnt_title:setText(GetS(50566))
  self.widgets.ownInfo_lastGameTime_title:setText(GetS(50569))
  self.widgets.reportGroup_btnCancel:setTitle(GetS(50592))
  self.widgets.reportGroup_btnConfirm:setTitle(GetS(50591))
  self.widgets.reportGroup_title:setText(GetS(50580))
  self.widgets.reportGroup_uin_title:setText(GetS(50581))
  self.widgets.reportGroup_cheat_title:setText(GetS(50582))
end

function PvpCompetitionView:refreshPvpContentView()
  if not GetInst("PvpCompetitionManager"):hitPvpLocalConfigs() then
    GetInst("MiniUIManager"):CloseUI("PvpCompetitionAutoGen", true)
    GetInst("PvpCompetitionManager"):resetRequestDataFlag()
    return
  end
  local localConfigs = GetInst("PvpCompetitionManager"):getCachePvpConfigData()
  local state = GetInst("PvpCompetitionManager"):getPvPActivityState()
  if not localConfigs and not next(localConfigs) then
    return
  end
  if state == 0 then
    self.widgets.btn_jumpToGame:setVisible(false)
    self.widgets.top_actTimeDesc:setText(GetS(70791))
  elseif state == 1 or state == 2 then
    self.widgets.btn_jumpToGame:setVisible(state == 1)
    local localConfigData = GetInst("PvpCompetitionManager"):getCachePvpConfigData()
    if localConfigData then
      local startTime = GetInst("PvpCompetitionManager"):strConvertToUnixTime(localConfigData.activityStartTime, localConfigData.timeType)
      local endTime = GetInst("PvpCompetitionManager"):strConvertToUnixTime(localConfigData.activityEndTime, localConfigData.timeType)
      local startDay = os.date("%m/%d %H:%M", startTime)
      local endDay = os.date("%m/%d %H:%M", endTime)
      local autoreceiveAwardTime = GetInst("PvpCompetitionManager"):strConvertToUnixTime(localConfigData.autoAwardReceiveTime, localConfigData.timeType)
      local awardDay = os.date("%m/%d %H:%M", autoreceiveAwardTime)
      local langId = get_game_lang() or "nil"
      if langId == 16 or langId == 14 or langId == 13 or langId == 11 or langId == 10 or langId == 18 then
        startDay = os.date("%d/%m %H:%M", startTime)
        endDay = os.date("%d/%m %H:%M", endTime)
        awardDay = os.date("%d/%m %H:%M", autoreceiveAwardTime)
      end
      self.widgets.top_actTimeDesc:setText(string.format("%s%s-%s    %s%s", GetS(35951), startDay, endDay, GetS(50659), awardDay))
    end
  elseif state == 3 then
    self.widgets.btn_jumpToGame:setVisible(false)
    self.widgets.top_actTimeDesc:setText(GetS(50579))
  end
  if localConfigs and localConfigs.config then
    local localPvpConfigConfig = GetInst("PvpCompetitionManager"):getCachePvpConfigData()
    local sonConfig = GetInst("PvpCompetitionManager"):getPvpSonConfigData()
    self.widgets.pvpIntro_contentValue:setText(sonConfig.activityIntro or "")
    self.widgets.top_title:setText(sonConfig.activityName or "")
    self:loadMapCover()
  else
    ShowGameTips(GetS(771))
    return
  end
end

function PvpCompetitionView:UpdateRewardListCellAtIndex(cell, idx, info)
  if not cell then
    return
  end
  local item = tolua.cast(cell, "miniui.GButton")
  local title = item:getChild("n69")
  local propListView = item:getChild("n68")
  local rankIndex = string.split(info.rank, "-")
  title:setText(string.format("No.%d ~ No.%d", rankIndex[1], rankIndex[2]))
  local parentId = idx
  GetInst("MiniUIComponents"):setCallback(propListView, "GList.itemRenderer", function(comp, idx, obj)
    if self.UpdateRewardPropListCellAtIndex then
      self:UpdateRewardPropListCellAtIndex(comp, idx, obj, parentId)
    end
  end)
  propListView:setNumItems(#info.virtualAward)
end

function PvpCompetitionView:UpdateRewardPropListCellAtIndex(comp, idx, cell, parentId)
  idx = idx + 1
  local info = GetInst("PvpCompetitionManager"):getRewardDescList(parentId) or {}
  if not cell then
    return
  end
  local item = tolua.cast(cell, "miniui.GButton")
  local num = tolua.cast(item:getChild("n66"), "miniui.GTextField")
  local propBg = item:getChild("loader_iconbg")
  local propIcon = item:getChild("loader_icon")
  propIcon:setURL(self:getRewardPropIconTexture(propIcon, tonumber(info.virtualAward[idx].awardId)))
  GetInst("MiniUIEventDispatcher"):addEventListener(propIcon, UIEventType_Click, function(obj, context)
    self.widgets.ctrl_mainUI:setSelectedIndex(3)
    local propId = tonumber(info.virtualAward[idx].awardId)
    local propNum = info.virtualAward[idx].number
    self:showRewardPropDetail(propId, propNum)
    GetInst("PvpCompetitionManager"):pvpEventReport("9813", "REWARD_POPUP", "Item_Icon", "click", {standby1 = propId, standby2 = propNum})
  end)
  num:setText(string.format("x<font size=\"20\">%d", info.virtualAward[idx].number))
end

function PvpCompetitionView:showRewardPropDetail(id, num)
  local itemDef = ItemDefCsv:get(id)
  self.widgets.propInfo_icon:setURL(self:getRewardPropIconTexture(propIcon, tonumber(id)))
  self.widgets.propInfo_name:setText(itemDef.Name)
  self.widgets.propInfo_desc:setText(GenerateUBBStr(itemDef.Desc))
  self.widgets.propInfo_num:setText("X" .. num)
end

function PvpCompetitionView:getRewardPropIconTexture(item_, id_)
  local itemDef = ItemDefCsv:get(id_)
  local texture_path = ""
  if itemDef and itemDef.Icon then
    local first_ = string.sub(itemDef.Icon, 1, 1)
    if first_ == "@" then
      texture_path = "ui/rideicons/" .. string.sub(itemDef.Icon, 2) .. ".png"
    elseif first_ == "#" then
      texture_path = "ui/roleicons/" .. string.sub(itemDef.Icon, 2) .. ".png"
    elseif first_ == "h" then
      if string.sub(itemDef.Icon, 1, 2) == "hf" then
        texture_path = HeadFrameCtrl:getTexPath(tonumber(string.sub(itemDef.Icon, 3)))
      end
    elseif first_ == "$" or first_ == "[" or first_ == "<" then
      Log("call SetItemIcon =" .. id_)
    elseif IsWeaponSkinIcon(itemDef) then
      local iconID = tonumber(string.sub(itemDef.Icon, 4)) or 0
      texture_path = "ui/gunicons/" .. iconID .. ".png"
    elseif not itemDef.Icon or #itemDef.Icon == 0 then
    else
      texture_path = "items/" .. itemDef.Icon .. ".png"
    end
  end
  return texture_path
end

function PvpCompetitionView:refreshMainOwnInfo(info)
  if GetInst("MiniUIManager"):IsShown("PvpCompetitionAutoGen") then
    local state = GetInst("PvpCompetitionManager"):getPvPActivityState()
    self.widgets.Img_gift_red:setVisible(false)
    self.widgets.txt_value_myscore:setText(info.self.score)
    self.widgets.txt_value_myrank:setText(info.self.rank or GetS(50652))
    GetInst("PvpCompetitionManager"):pvpEventReport("9813", "MAIN_PAGE", "-", "view")
  end
end

function PvpCompetitionView:refreshDetailOwnInfo(info)
  if info and type(info) == "table" then
    self.widgets.ownInfo_victory_value:setText(info.self.win)
    self.widgets.ownInfo_defeat_value:setText(info.self.lose)
    self.widgets.ownInfo_draw_value:setText(info.self.draw)
    self.widgets.ownInfo_totalCnt_value:setText(info.self.join)
    self.widgets.ownInfo_lastGameTime_value:setText(os.date("%m/%d/ %H:%M", info.self.last_join))
  end
end
