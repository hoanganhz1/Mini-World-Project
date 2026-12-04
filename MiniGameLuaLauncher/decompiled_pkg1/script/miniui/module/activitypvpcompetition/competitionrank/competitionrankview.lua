local CompetitionRankView = Class("CompetitionRankView", ClassList.UIBaseView)

function CompetitionRankView:Create(param)
  return ClassList.CompetitionRankView.new(param)
end

function CompetitionRankView:Init(param)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  print("CompetitionRankView:Init 1")
end

function CompetitionRankView:Start()
  self.widgets.listView_rank:setVirtual()
  self.widgets.listView_rank:setNumItems(0)
  self:updateRankTopView()
end

function CompetitionRankView:refreshRankListItemCnt(count)
  if GetInst("MiniUIManager"):IsShown("CompetitionRankAutoGen") then
    if tolua.isnull(self.widgets.listView_rank) then
      return
    end
    self.widgets.listView_rank:setNumItems(count)
  end
end

function CompetitionRankView:updateRankTopView()
  self.widgets.main_tumeimeiTexture:setURL("ui/mobile/texture0/bigtex/img_PVP_tumeimei.png")
  self.widgets.ownPanel_bgTexture:setURL("ui/mobile/texture0/bigtex/img_PVP_board_blue.png")
  self.widgets.main_bgTexture:setURL("ui/mobile/texture0/bigtex/img_PVP_board_bg_pvp.png")
  self.widgets.topComp_bgTexture:setURL("ui/mobile/texture0/bigtex/img_PVP_tittle_black.png")
  self.widgets.topComp_rankTitle:setText(GetS(50572))
  self.widgets.topComp_nameTitle:setText(GetS(50573))
  self.widgets.topComp_uinTitle:setText(GetS(50574))
  self.widgets.topComp_scoreTitle:setText(GetS(50575))
  self.widgets.topComp_totalCntTitle:setText(GetS(50566))
  self.widgets.topComp_totalDetailTitle:setText(GetS(50568))
  self.widgets.topComp_lastGameTimeTitle:setText(GetS(50569))
  GetInst("PvpCompetitionManager"):pvpEventReport("9813", "User_Rank", "-", "view")
end

function CompetitionRankView:updateRankOwnInfoView(ownInfo)
  if GetInst("MiniUIManager"):IsShown("CompetitionRankAutoGen") then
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
  end
end

function CompetitionRankView:UpdateRankListCellAtIndex(cell, idx, info)
  if not cell then
    return
  end
  local item = tolua.cast(cell, "miniui.GButton")
  local rankIcon = item:getChild("loader_icon")
  local rankNo = item:getChild("title")
  local rankName = item:getChild("title01_01")
  local rankUin = item:getChild("title01_02")
  local rankScore = item:getChild("title01_03")
  local rankCount = item:getChild("title01_04")
  local rankCountDetail = item:getChild("title01_05")
  local rankTime = item:getChild("title01_06")
  local rankCtrl = item:getController("c1")
  if idx == 1 then
    rankCtrl:setSelectedIndex(0)
    rankIcon:setURL("ui://activity_PVP_Eventupgrade/img_ranking/icon_1")
  elseif idx == 2 then
    rankCtrl:setSelectedIndex(1)
    rankIcon:setURL("ui://activity_PVP_Eventupgrade/img_ranking/icon_2")
  elseif idx == 3 then
    rankCtrl:setSelectedIndex(2)
    rankIcon:setURL("ui://activity_PVP_Eventupgrade/img_ranking/icon_3")
  else
    rankCtrl:setSelectedIndex(3)
  end
  rankNo:setText(idx)
  rankName:setText(info.nick_name)
  rankUin:setText(info.uin)
  rankScore:setText(info.score)
  rankCount:setText(info.join)
  rankCountDetail:setText(string.format("%s/%s/%s", info.win, info.lose, info.draw))
  rankTime:setText(os.date("%m/%d/ %H:%M", info.last_join))
end
