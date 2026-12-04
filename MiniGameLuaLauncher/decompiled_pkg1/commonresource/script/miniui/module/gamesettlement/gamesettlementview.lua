local GameSettlementView = Class("GameSettlementView", ClassList.UIBaseView)

function GameSettlementView:Create(param)
  return ClassList.GameSettlementView.new(param)
end

function GameSettlementView:Init(param)
  self.super:Init(param)
  self.autoReopenTime = -1
  self.bubbleShowTime = 0
  self.waitWinPlayerEffectTime = 0
  self.WaitDefeatPlayerShowTime = 0
  self.playWinAnimCoolDown = 5
  self.playDefeatAnimCoolDown = 4
  self.delayRefreshUITime = 0
  self.t_PlayerCenterBindPos = {}
  self.hostUin = 0
  self.t_PlayAnimIndex = {
    win = {},
    defeat = {}
  }
  self.curGameEndTime = getServerTime()
end

function GameSettlementView:InitView()
  GetMusicManager():PlaySound2D("sounds/pvp/end.ogg", 1)
  self.root:SetFrameLevel(6000)
  self.widgets.comp_bg = self.root:getChild("comp_bg")
  self.widgets.loader_bg3 = self.root:getChild("bg3")
  self.widgets.loader_bg2 = self.root:getChild("bg2")
  self.widgets.loader_bg1 = self.root:getChild("bg1")
  self.widgets.loader_bg3:setURL("ui/mobile/texture0/bigtex/settle_bg3.png")
  self.widgets.loader_bg2:setURL("ui/mobile/texture0/bigtex/settle_bg2.png")
  self.widgets.loader_bg1:setURL("ui/mobile/texture0/bigtex/settle_bg1.png")
  self.widgets.img_title_bg = self.widgets.comp_bg:getChild("img_board_victory")
  self.widgets.title_win = self.widgets.comp_bg:getChild("title_win")
  self.widgets.loaderModelView3D = self.root:getChild("modelview_players")
  self.widgets.modelview = self.widgets.loaderModelView3D:getOrInitModelView()
  self.widgets.title_roomDesc = self.root:getChild("title_roomDesc")
  self.widgets.lbl_join = self.widgets.comp_bg:getChild("lbl_join_tips")
  self.widgets.comp_bubble = self.root:getChild("comp_bubble")
  self.widgets.comp_bubble:setVisible(false)
  self.listviewCells = {}
  self.giveLikePlayerNames = {}
  self.panelPlayerInfo = {}
  self.root:makeFullScreen()
  local designW = 1280
  self.widgets.loaderModelView3D:setX(self.root:getWidth() - designW)
end

function GameSettlementView:Refresh()
  if GetInst("MiniUIManager"):IsShown("BattleEndShadeFrameAutoGen") then
    GetInst("MiniUIManager"):CloseUI("BattleEndShadeFrameAutoGen")
  end
  self.widgets.list_ranking:setVirtual()
  self.widgets.list_ranking:setNumItems(0)
  self.widgets.img_title_bg:setVisible(false)
  self.widgets.title_win:setText("")
  self.widgets.btn_again:setVisible(false)
  self.widgets.lbl_join:setText(string.format("(%s)", GetS(4888)))
  self.widgets.btn_join:setTitle(GetS(9000005))
  self.widgets.btn_share:setTitle(GetS(9000002))
  self.widgets.btn_observe:setTitle(GetS(9000003))
  self.widgets.lbl_join_tips = self.widgets.comp_bg:getChild("lbl_join_tips")
  self.widgets.lbl_join_tips:setText(GetS(9000010))
  self.waitWinPlayerEffectTime = 0
  self.WaitDefeatPlayerShowTime = 0
  self.hasRefreshview = false
  self.t_PlayAnimIndex = {
    win = {},
    defeat = {}
  }
  self.autoReopenTime = -1
  self.playerShadows = {}
  self:InitPlayerDefaultShow()
  if self.define.fast_run_flag then
  elseif WorldMgr and WorldMgr.getCurWorldName then
    self.widgets.title_roomDesc:setText(WorldMgr:getCurWorldName())
  end
  if self.define.fast_run_flag then
  else
    self:CheckIfBeInviteToJoinGame()
    PlayMainFrameUIHide()
  end
  if CurWorld and CurWorld:getOWID() == NewbieWorldId2 or MiniBaseManager and MiniBaseManager:isMiniBaseGame() then
    self.widgets.btn_share:setVisible(false)
  else
    self.widgets.btn_share:setVisible(true)
  end
  if self.define.fast_run_flag then
  elseif GetClientInfo():clientVersion() >= 6144 then
    if ClientCurGame and ClientCurGame:getRuleOptionVal(40) == 1 and 1 <= ClientCurGame:getRuleOptionVal(31) and ClientCurGame:isInGame() and CurMainPlayer ~= nil and 0 < CurMainPlayer:getGameResults() then
      if AccountManager:getMultiPlayer() == 0 then
        self:SetSpectatorModeBtnVisible(false)
      elseif ClientCurGame:getGameStage() == 4 then
        self:SetSpectatorModeBtnVisible(false)
      elseif ClientCurGame:getGameStage() == 3 then
        self:SetSpectatorModeBtnVisible(true)
      end
    else
      self:SetSpectatorModeBtnVisible(false)
    end
  end
  if self.define.fast_run_flag then
  elseif GetClientInfo():isPC() then
    self.widgets.list_ranking:setHeight(self.define.LIST_HEIGHT.NO_AD)
  else
    self.widgets.list_ranking:setHeight(self.define.LIST_HEIGHT.HAS_AD)
    local reviveAdPositionId, authorUin, mapId = GetInst("DeathFrameManager"):GetReviveAdPositionId()
    if reviveAdPositionId ~= 105 then
      ShowNativeAd(self.define.AD_CONFIG.posId, GetScreenWidth() * self.define.AD_CONFIG.width / 1560, GetScreenHeight() * self.define.AD_CONFIG.height / 720, GetScreenWidth() * self.define.AD_CONFIG.margin_left / 1560, GetScreenHeight() * self.define.AD_CONFIG.margin_top / 720)
    end
  end
  GetInst("MiniUIScheduler"):regPrivate(self.root, function()
    print("qiwi MiniUIScheduler regPrivate")
    self:BattleEndFrameInit()
  end, 0, 0, 0.5, false)
end

function GameSettlementView:InitPlayerDefaultShow()
  for i = 1, self.define.MAX_SHOW_PLAYER_NUM do
    self.playerShadows[i] = self.root:getChild("shadow" .. i)
    self.playerShadows[i]:setVisible(false)
    local compPlayerInfo = self.root:getChild("player_info" .. i)
    compPlayerInfo:setVisible(false)
    self.widgets.modelview:stopEffect("scene_halo", i - 1)
    self.widgets.modelview:setActorPosition(self.define.PLAYER_POS[i].x, self.define.PLAYER_POS[i].y, self.define.PLAYER_POS[i].z, i - 1)
  end
end

function GameSettlementView:Reset()
  local MAX_ACTORBODY_NUM = 6
  for i = 1, MAX_ACTORBODY_NUM do
    local body = self.widgets.modelview:getActorBody(i - 1)
    if body then
      if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
        self.widgets.modelview:detachActorBody(body, i - 1)
      else
        body:detachUIModelView(self.widgets.modelview, i - 1)
      end
    end
  end
  if self.define.fast_run_flag then
  else
    PlayMainFrameUIShow()
  end
  self:SetSpectatorModeBtnVisible(false)
  getglobal("BattleBtnTime"):Show()
  if G_Battle_UI then
    for k, v in pairs(G_Battle_UI) do
      if v.text then
        v.text = ""
      end
      if v.isShow ~= nil then
        v.isShow = true
      end
    end
  end
  GetInst("GameSettlementGData"):SetAutoGoToMainMenuTime(0)
  self.giveLikePlayerNames = {}
  self.listviewCells = {}
  RemoveNativeAd(61)
end

function GameSettlementView:RefreshPlayerMateCount(count)
  self.listviewCells = {}
  self.widgets.list_ranking:setNumItems(count)
end

function GameSettlementView:RankListItemRenderer(comp, idx, obj, briefInfo)
  if not obj or tolua.isnull(obj) then
    return
  end
  obj = tolua.cast(obj, "miniui.GComponent")
  local teamId = briefInfo.teamid + 1
  local score = briefInfo.cgamevar[0]
  local icon_head = obj:getChild("loader_headicon")
  local icon_headFrame = obj:getChild("loader_frame")
  local icon_sended = obj:getChild("img_sended")
  local lbl_nickname = obj:getChild("title_name")
  local lbl_score = obj:getChild("title_score")
  local lbl_likeNum = obj:getChild("title_likeNum")
  local btn_like = obj:getChild("btn_like")
  local btn_add = obj:getChild("btn_addfriend")
  local img_line = obj:getChild("img_line")
  lbl_nickname:setColor(self.define.TEAM_DESC[teamId].lbl_color)
  lbl_nickname:setOutlineColor(self.define.TEAM_DESC[teamId].boder_color)
  lbl_score:setColor(self.define.TEAM_DESC[teamId].lbl_color)
  lbl_score:setOutlineColor(self.define.TEAM_DESC[teamId].boder_color)
  lbl_score:setText(score)
  lbl_likeNum:setVisible(false)
  icon_sended:setVisible(false)
  btn_add:setVisible(false)
  btn_like:setVisible(true)
  img_line:setVisible(true)
  local nameStr = briefInfo.nickname
  local strlen, bdef = getStringLength(nameStr, 12)
  if bdef then
    nameStr = string.sub(nameStr, 1, strlen) .. "..."
  end
  lbl_nickname:setText(nameStr)
  local ctrl_bg = obj:getController("c1")
  self.listviewCells[briefInfo.uin] = obj
  local myUin = 0
  if self.define.fast_run_flag then
    myUin = 10086
  else
    myUin = AccountManager:getUin()
  end
  if briefInfo.uin == myUin then
    if self.define.fast_run_flag then
      btn_like:setTouchable(true)
    else
      HeadCtrl:CurrentHeadIcon(icon_head)
      HeadFrameCtrl:CurrentHeadFramePic(icon_headFrame)
      btn_like:setTouchable(false)
    end
    ctrl_bg:setSelectedIndex(1)
  else
    ctrl_bg:setSelectedIndex(0)
    btn_like:setTouchable(true)
    if not IsMyFriend(briefInfo.uin) then
      btn_add:setVisible(true)
    else
      btn_add:setVisible(false)
    end
    standReportEvent("415", "GAME_END", "ADDfriend", "view")
    standReportEvent("415", "GAME_END", "Like", "view")
    GetInst("MiniUIEventDispatcher"):addEventListener(btn_add, UIEventType_Click, function()
      icon_sended:setVisible(true)
      btn_add:setVisible(false)
      SandboxLua.eventDispatcher:Emit(nil, self.define.EVENT.ADD_FRIEND, MNSandbox.SandboxContext():SetData_Number("uin", briefInfo.uin))
      standReportEvent("415", "GAME_END", "ADDfriend", "click")
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(btn_like, UIEventType_Click, function()
      local curLikeNum = GetInst("GameSettlementGData"):GetLikeCount(briefInfo.uin) + 1
      local lbl_likeNum = obj:getChild("title_likeNum")
      lbl_likeNum:setVisible(true)
      lbl_likeNum:setText("+" .. curLikeNum)
      GetInst("GameSettlementGData"):ReqGiveALike({
        from_uin = AccountManager:getUin(),
        to_uin = briefInfo.uin,
        from_name = AccountManager:getNickName(),
        curGameEndTime = self.curGameEndTime
      })
      standReportEvent("415", "GAME_END", "Like", "click")
    end)
    HeadCtrl:SetPlayerHeadByUin(icon_head, briefInfo.uin, briefInfo.model, briefInfo.skinid)
    HeadFrameCtrl:SetPlayerheadFrame_FGUI(icon_headFrame, briefInfo.frameid)
  end
end

function GameSettlementView:InitPlayerInfoFrameInfo(idx, briefInfo)
  local teamId = briefInfo.teamid + 1
  local playerInfo = self.root:getChild("player_info" .. idx)
  self.panelPlayerInfo[briefInfo.uin] = playerInfo
  local achieveIcon = playerInfo:getChild("loader_ahievement_icon")
  local achieveFrame = playerInfo:getChild("loader_ahievement_frame")
  local lbl_nickName = playerInfo:getChild("lbl_nickname")
  lbl_nickName:setText(briefInfo.nickname)
  if self.define.TEAM_DESC[teamId] then
    lbl_nickName:setOutlineColor(self.define.TEAM_DESC[teamId].boder_color)
  end
  local nameBg = playerInfo:getChild("loader_name_bg")
  nameBg:setIcon(self.define.NAME_BG_RES[teamId])
  local img_host_icon = playerInfo:getChild("img_host_icon")
  img_host_icon:setVisible(false)
  local ctrl_title = playerInfo:getController("title_style")
  if self.define.fast_run_flag then
    if briefInfo.isHost then
      self.hostUin = briefInfo.uin
      img_host_icon:setVisible(true)
    end
  elseif GetIsHost(briefInfo.uin) then
    self.hostUin = briefInfo.uin
    img_host_icon:setVisible(true)
  end
  if self.define.fast_run_flag then
    achieveIcon:setVisible(true)
    achieveFrame:setVisible(true)
    UIAchievementMgr.t_data:InitAchieveResources()
    local icon_Res = UIAchievementMgr:GetIconResources(1001)
    local frame_Res = UIAchievementMgr:GetFrameResources(1)
    if icon_Res then
      achieveIcon:setIcon(string.format("ui/mobile/texture0/achievement/%s.png", icon_Res.icon_name))
    end
    if frame_Res then
      achieveFrame:setIcon(string.format("ui/mobile/texture0/achievement/%s.png", frame_Res))
    end
    if self.hostUin then
      img_host_icon:setX(achieveIcon:getX() - 40)
    end
  else
    achieveIcon:setVisible(false)
    achieveFrame:setVisible(false)
  end
end

function GameSettlementView:GetModelFromViewByIdx(Idx, briefInfo)
  local body = self.widgets.modelview:getActorBody(Idx - 1)
  if not body then
    local seatSkinDef
    if briefInfo.customjson and string.len(briefInfo.customjson) > 0 and g_MpActorAvatarInfo_Table[briefInfo.uin] then
      seatSkinDef = g_MpActorAvatarInfo_Table[briefInfo.uin]
    end
    if seatSkinDef and seatSkinDef.skin then
      local bodyId = briefInfo.skinid + Idx
      local skin_id = GetInst("AvatarBodyManager"):GetCurAvtarBodyModel(seatSkinDef)
      if 0 < skin_id then
        local playerIndex = ComposePlayerIndex(briefInfo.model, briefInfo.geniuslv, skin_id)
        body = UIActorBodyManager:getBattleEndBody(briefInfo.uin, 1, playerIndex)
      else
        body = UIActorBodyManager:getBattleEndBody(briefInfo.uin, 2, bodyId)
      end
      if body then
        SeatInfoSetAvatarBody(body, seatSkinDef, briefInfo.uin)
      end
    else
      local playerIndex = ComposePlayerIndex(briefInfo.model, briefInfo.geniuslv, briefInfo.skinid)
      body = UIActorBodyManager:getBattleEndBody(briefInfo.uin, 1, playerIndex)
    end
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      self.widgets.modelview:attachActorBody(body, Idx - 1)
    else
      body:attachUIModelView(self.widgets.modelview, Idx - 1)
    end
    self.widgets.modelview:setCustomActorPosition(self.define.PLAYER_POS[Idx].x, self.define.PLAYER_POS[Idx].y, self.define.PLAYER_POS[Idx].z, Idx - 1)
  end
  return body
end

function GameSettlementView:ShowWinPlayer()
  local t_WinPlayerInfo = GetInst("GameSettlementGData"):GetWinPlayerInfo()
  for i = 1, #t_WinPlayerInfo do
    if i <= self.define.MAX_SHOW_PLAYER_NUM then
      self.widgets.modelview:playEffect("scene_halo", i - 1)
      local briefInfo = t_WinPlayerInfo[i]
      self:InitPlayerInfoFrameInfo(i, briefInfo)
      local body = self:GetModelFromViewByIdx(i, briefInfo)
      if body then
        body:playAnimBySeqId(100100)
      end
      table.insert(self.t_PlayAnimIndex.win, i - 1)
    end
  end
  self.playWinAnimCoolDown = 0.5
end

function GameSettlementView:ShowDefeatPlayer()
  local t_DefeatPlayerInfo = GetInst("GameSettlementGData"):GetDefeatPlayerInfo()
  local t_WinPlayerInfo = GetInst("GameSettlementGData"):GetWinPlayerInfo()
  for i = 1, #t_DefeatPlayerInfo do
    local index = i + #t_WinPlayerInfo
    if index <= self.define.MAX_SHOW_PLAYER_NUM then
      local briefInfo = t_DefeatPlayerInfo[i]
      table.insert(self.t_PlayAnimIndex.defeat, index - 1)
      self:InitPlayerInfoFrameInfo(index, briefInfo)
      local body = self:GetModelFromViewByIdx(index, briefInfo)
      if body then
        body:playAnimBySeqId(100130)
      end
    end
  end
end

function GameSettlementView:CheckAutoTriggerReopen()
  if self.autoReopenTime > 0 then
    self.autoReopenTime = self.autoReopenTime - tonumber(self.define.TICK_INTERVAL)
    self.widgets.btn_again:setTitle(string.format("%s(%d)", GetS("4886"), math.ceil(self.autoReopenTime)))
    if self.autoReopenTime < 0 then
      BattleFrameReopen_OnClick()
    end
  end
end

function GameSettlementView:OnUpdate()
  self:CheckAutoGoToMainMenu()
  self:CheckToShowWinPlayerEffect()
  self:CheckToShowDefeatPlayer()
  self:CheckAutoTriggerReopen()
  self:RefreshShadowAndPlayerPos()
  self:RefreshModelShadow()
  self:PlayActorAnimInterval()
  self:RefreshGiveLikeBubbleShow()
  if ClientCurGame and not ClientCurGame:isOperateUI() then
    ClientCurGame:setOperateUI(true)
  end
end

function GameSettlementView:CheckAutoGoToMainMenu()
  local goToMenuCountdownTime = GetInst("GameSettlementGData"):GetAutoGoToMainMenuTime()
  if 0 < goToMenuCountdownTime then
    goToMenuCountdownTime = goToMenuCountdownTime - self.define.TICK_INTERVAL
    GetInst("GameSettlementGData"):SetAutoGoToMainMenuTime(goToMenuCountdownTime)
    if goToMenuCountdownTime <= 0 then
    end
  end
end

function GameSettlementView:RefreshShadowAndPlayerPos()
  if self.delayRefreshUITime > 0 then
    self.delayRefreshUITime = self.delayRefreshUITime - tonumber(self.define.TICK_INTERVAL)
    if self.delayRefreshUITime < 0 then
      self:SetBattleEndUIPosition()
    end
  end
end

function GameSettlementView:CheckToShowWinPlayerEffect()
  if self.waitWinPlayerEffectTime > 0 then
    self.waitWinPlayerEffectTime = self.waitWinPlayerEffectTime - self.define.TICK_INTERVAL
    if self.waitWinPlayerEffectTime <= 0 then
      self.waitWinPlayerEffectTime = 0
      local t_WinPlayerInfo = GetInst("GameSettlementGData"):GetWinPlayerInfo()
      for i = 1, #t_WinPlayerInfo do
        if i <= self.define.MAX_SHOW_PLAYER_NUM then
          self.widgets.modelview:playEffect("scene_halo", i - 1)
        end
      end
    end
  end
end

function GameSettlementView:CheckToShowDefeatPlayer()
  if self.WaitDefeatPlayerShowTime > 0 then
    self.WaitDefeatPlayerShowTime = self.WaitDefeatPlayerShowTime - self.define.TICK_INTERVAL
    if self.WaitDefeatPlayerShowTime <= 0 then
      self.WaitDefeatPlayerShowTime = 0
    end
  end
end

function GameSettlementView:RefreshGiveLikeBubbleShow()
  if self.bubbleShowTime > 0 then
    self.bubbleShowTime = self.bubbleShowTime - self.define.TICK_INTERVAL
    if self.bubbleShowTime <= 0 then
      self.widgets.comp_bubble:setVisible(false)
    end
  end
end

function GameSettlementView:RefreshModelShadow()
  if tolua.isnull(self.widgets.modelview) or not MiniUI_GameSettlement.IsShown() then
    return
  end
  local YOffset = self.root:getHeight() - 720
  local XOffset = self.root:getWidth() - 1280
  for i = 1, self.define.MAX_SHOW_PLAYER_NUM do
    local body = self.widgets.modelview:getActorBody(i - 1)
    if self.playerShadows[i] and self.playerShadows[i]:isVisible() and body and self.t_PlayerCenterBindPos[i] then
      local x = 0
      local y = 0
      local z = 0
      x, y, z = body:getBindPointPos(105, x, y, z)
      local shadowScale = self.t_PlayerCenterBindPos[i].y / ((y - self.t_PlayerCenterBindPos[i].y) * 0.2 + self.t_PlayerCenterBindPos[i].y)
      if shadowScale <= 1 then
        self.playerShadows[i]:setSize(125 * shadowScale, 24 * shadowScale)
      end
      local ScreenX = self.widgets.modelview:getActroPosX2Screen(i - 1, 109)
      local ScreenY = self.widgets.modelview:getActroPosY2Screen(i - 1, 109)
      self.playerShadows[i]:setPosition(ScreenX - 26 + XOffset, ScreenY + YOffset)
    end
  end
end

function GameSettlementView:BattleEndFrameInit()
  GetMusicManager():PlaySound2D("sounds/pvp/end.ogg", 1)
  self.playDefeatAnimCoolDown = 10
  self.waitWinPlayerEffectTime = 0
  self.delayRefreshUITime = 0.5
  local t_WinPlayerInfo = GetInst("GameSettlementGData"):GetWinPlayerInfo()
  if 0 < #t_WinPlayerInfo then
    self.waitWinPlayerEffectTime = 0.5
    self.WaitDefeatPlayerShowTime = 1.5
  else
    self.WaitDefeatPlayerShowTime = 0.05
  end
  self:ShowWinPlayer()
  self:ShowDefeatPlayer()
  self.delayRefreshUITime = 0.5
  self.playDefeatAnimCoolDown = 4
  self:UpdateAllModelRotation()
  self:CheckCanShowReopen()
  if CurMainPlayer ~= nil and CurMainPlayer.getGameResults and CurMainPlayer:getGameResults() ~= 2 then
    self.widgets.modelview:addBackgroundEffect("particles/Ribbon.ent", 0, 80, 150)
  end
  local teamNum = ClientCurGame:getNumTeam()
  if 1 < teamNum and next(t_WinPlayerInfo) then
    local teamPlayerInfo = t_WinPlayerInfo[1]
    local result = GetPlayerGameResult(teamPlayerInfo)
    if result == 1 then
      local teamId = teamPlayerInfo.teamid + 1
      self.widgets.img_title_bg:setVisible(true)
      self.widgets.title_win:setText(GetS(self.define.TEAM_DESC[teamId].strID) .. GetS(270))
    end
  end
  self.widgets.btn_close:setVisible(true)
  standReportEvent("415", "GAME_END", "GameExit", "view", G_GetGameStandReportDataA())
  if self.define.fast_run_flag then
  else
  end
end

function GameSettlementView:PlayActorAnimInterval()
  local function playActorAnim(actorIdxList, animID)
    for i = 1, #actorIdxList do
      if i <= self.define.MAX_SHOW_PLAYER_NUM then
        local actor = self.widgets.modelview:getActorBody(actorIdxList[i])
        
        if actor then
          actor:playAnimBySeqId(animID)
        end
      end
    end
  end
  
  self.playWinAnimCoolDown = self.playWinAnimCoolDown - self.define.TICK_INTERVAL
  if self.playWinAnimCoolDown < 0 then
    self.playWinAnimCoolDown = 5
    local winID = GetInst("StoreActionMgr") and GetInst("StoreActionMgr").GetActionUsedById and GetInst("StoreActionMgr"):GetActionUsedById(100155) or 100155
    playActorAnim(self.t_PlayAnimIndex.win, winID)
  end
  self.playDefeatAnimCoolDown = self.playDefeatAnimCoolDown - self.define.TICK_INTERVAL
  if 0 > self.playDefeatAnimCoolDown then
    self.playDefeatAnimCoolDown = 4
    local loseID = GetInst("StoreActionMgr") and GetInst("StoreActionMgr").GetActionUsedById and GetInst("StoreActionMgr"):GetActionUsedById(100130) or 100130
    playActorAnim(self.t_PlayAnimIndex.defeat, loseID)
  end
end

function GameSettlementView:SetBattleEndUIPosition()
  local view = self.widgets.modelview
  local YOffset = self.root:getHeight() - 720
  local XOffset = self.root:getWidth() - 1280
  for i = 1, self.define.MAX_SHOW_PLAYER_NUM do
    local body = view:getActorBody(i - 1)
    if body then
      local ScreenX = 0
      local ScreenY = 0
      ScreenX = view:getActroPosX2Screen(i - 1, 0)
      ScreenY = view:getActroPosY2Screen(i - 1, 0)
      local scale = UIFrameMgr:GetScreenScale()
      ScreenX = math.ceil(ScreenX)
      ScreenY = math.ceil(ScreenY - 105)
      local compPlayerInfo = self.root:getChild("player_info" .. i)
      compPlayerInfo:setPosition(ScreenX + XOffset, ScreenY + YOffset)
      compPlayerInfo:setVisible(true)
      ScreenX = view:getActroPosX2Screen(i - 1, 109)
      ScreenY = view:getActroPosY2Screen(i - 1, 109)
      ScreenX = math.ceil(ScreenX)
      ScreenY = math.ceil(ScreenY)
      self.playerShadows[i]:setPosition(ScreenX + XOffset, ScreenY + YOffset)
      self.playerShadows[i]:setVisible(true)
      local x = 0
      local y = 0
      local z = 0
      x, y, z = body:getBindPointPos(105, x, y, z)
      self.t_PlayerCenterBindPos[i] = {y = y}
    end
  end
end

function GameSettlementView:SetJoinBtnVisible(bool)
  if not self.widgets.btn_join then
    return
  end
  self.widgets.btn_join:setVisible(bool)
  self.widgets.lbl_join:setVisible(bool)
end

function GameSettlementView:SetSpectatorModeBtnVisible(bool)
  if not self.widgets.btn_observe then
    return
  end
  self.widgets.btn_observe:setVisible(bool)
end

function GameSettlementView:CheckCanShowReopen()
  if self.define.fast_run_flag then
  else
    if CurWorld:isGameMakerRunMode() and IsCurRoomOwner() and ClientCurGame:getGameStage() == 4 then
      if CurWorld and CurWorld:getOWID() ~= NewbieWorldId2 then
        self.widgets.btn_again:setVisible(true)
      end
      self.autoReopenTime = 15
      self.widgets.btn_again:setTitle(GetS("4886") .. "(" .. self.autoReopenTime .. ")")
    end
    if CurWorld:isGameMakerRunMode() and AccountManager:getMultiPlayer() == 0 and ClientCurGame:getGameStage() == 4 then
      if CurWorld and CurWorld:getOWID() ~= NewbieWorldId2 then
        self.widgets.btn_again:setVisible(true)
      end
      self.widgets.btn_again:setTitle(GetS("4886"))
    end
  end
end

function GameSettlementView:UpdateBubbleContent(likeDatas)
  print("qiwi UpdateBubbleContent:", likeDatas)
  if not self.widgets.comp_bubble or tolua.isnull(self.widgets.comp_bubble) then
    return
  end
  local mapLikeCount = likeDatas.mapLikeCount or {}
  for uin, likeCount in pairs(mapLikeCount) do
    local obj = self.listviewCells[uin]
    if obj and not tolua.isnull(obj) then
      local lbl_likeNum = obj:getChild("title_likeNum")
      lbl_likeNum:setText("+" + likeCount)
      lbl_likeNum:setVisible(true)
    end
  end
  if likeDatas.to_uin == AccountManager:getUin() then
    if not self.widgets.comp_bubble:isVisible() then
      self.widgets.comp_bubble:setVisible(true)
      self.bubbleShowTime = 1.5
    end
    if not self.widgets.lbl_bubble then
      self.widgets.lbl_bubble = self.widgets.comp_bubble:getChild("lbl_desc")
    end
    self.giveLikePlayerNames[likeDatas.from_uin] = likeDatas.from_name
    local strNameList = ""
    for k, v in pairs(self.giveLikePlayerNames) do
      strNameList = strNameList .. "," .. v
    end
    strNameList = string.sub(strNameList, 2, -1)
    self.widgets.lbl_bubble:setText(strNameList .. "\231\130\185\232\181\158\228\186\134\228\189\160")
  end
end

function GameSettlementView:UpdatePlayerAchievement(achievedatas)
  UIAchievementMgr.t_data:InitAchieveResources()
  for uin, achieveData in pairs(achievedatas) do
    local uin = tonumber(uin)
    local playerInfo = self.panelPlayerInfo[uin]
    if playerInfo and not tolua.isnull(playerInfo) then
      local achieveIcon = playerInfo:getChild("loader_ahievement_icon")
      local achieveFrame = playerInfo:getChild("loader_ahievement_frame")
      achieveIcon:setVisible(true)
      achieveFrame:setVisible(true)
      local img_host_icon = playerInfo:getChild("img_host_icon")
      if uin == self.hostUin then
        img_host_icon:setX(achieveIcon:getX() - 40)
      end
      local icon_Res = UIAchievementMgr:GetIconResources(achieveData.id)
      local frame_Res = UIAchievementMgr:GetFrameResources(achieveData.level)
      if icon_Res then
        achieveIcon:setIcon(string.format("ui/mobile/texture0/achievement/%s.png", icon_Res.icon_name))
      end
      if frame_Res then
        achieveFrame:setIcon(string.format("ui/mobile/texture0/achievement/%s.png", frame_Res))
      end
    end
  end
end

function GameSettlementView:UpdateAllModelRotation()
  for idx = 1, self.define.MAX_SHOW_PLAYER_NUM do
    local body = self.widgets.modelview:getActorBody(idx - 1)
    if body then
      self.widgets.modelview:setRotateAngle(self.define.PLAYER_ANGLE[idx], idx - 1)
    end
  end
end

function GameSettlementView:UpdatePlayerBaseInfoDisplay()
  local posIdx = self.curPlayerIdx
  local x = self.curX[posIdx] or self.define.PLAYER_POS[posIdx].x
  local y = self.curY[posIdx] or self.define.PLAYER_POS[posIdx].y
  local z = self.curZ[posIdx] or self.define.PLAYER_POS[posIdx].z
  self.angle[posIdx] = self.angle[posIdx] or self.define.PLAYER_ANGLE[posIdx]
  self.curX[posIdx] = x
  self.curY[posIdx] = y
  self.curZ[posIdx] = z
  self.define.PLAYER_ANGLE[posIdx] = self.angle[posIdx]
  self.lbl_x:setText("x:" .. x)
  self.lbl_y:setText("y:" .. y)
  self.lbl_z:setText("z:" .. z)
  self.lbl_angle:setText("angle:" .. self.angle[posIdx])
  self.widgets.modelview:setActorPosition(x, y, z, posIdx - 1)
  self:UpdateAllModelRotation()
end

function GameSettlementView:CreateTestUI()
  self.curX = {}
  self.curY = {}
  self.curZ = {}
  self.angle = {}
  self.curScale = 0
  self.curPlayerIdx = 0
  self.curCalOffset = 0.1
  self.panelHelper = self.root:getChild("comp_helper")
  self.lbl_x = self.panelHelper:getChild("x")
  self.lbl_y = self.panelHelper:getChild("y")
  self.lbl_z = self.panelHelper:getChild("z")
  self.lbl_scale = self.panelHelper:getChild("scale")
  self.lbl_angle = self.panelHelper:getChild("angle")
  self.playerInputbox = self.panelHelper:getChild("PlayerIdxInputbox")
  self.offsetInputbox = self.panelHelper:getChild("OffsetInputbox")
  self.btn_ok = self.panelHelper:getChild("Btn_Ok")
  self.btn_up = self.panelHelper:getChild("Btn_Up")
  self.btn_down = self.panelHelper:getChild("Btn_Down")
  self.btn_left = self.panelHelper:getChild("Btn_Left")
  self.btn_right = self.panelHelper:getChild("Btn_Right")
  self.btn_zSub = self.panelHelper:getChild("Btn_ZReduce")
  self.btn_zAdd = self.panelHelper:getChild("Btn_ZAdd")
  self.btn_aSub = self.panelHelper:getChild("Btn_AngleReduce")
  self.btn_aAdd = self.panelHelper:getChild("Btn_AngleAdd")
  local CALLBACK_CFG = {
    MODEL_POS = {
      UP = function()
        self.curY[self.curPlayerIdx] = self.curY[self.curPlayerIdx] + self.curCalOffset
        self:UpdatePlayerBaseInfoDisplay()
      end,
      DOWN = function()
        self.curY[self.curPlayerIdx] = self.curY[self.curPlayerIdx] - self.curCalOffset
        self:UpdatePlayerBaseInfoDisplay()
      end,
      LEFT = function()
        self.curX[self.curPlayerIdx] = self.curX[self.curPlayerIdx] - self.curCalOffset
        self:UpdatePlayerBaseInfoDisplay()
      end,
      RIGHT = function()
        self.curX[self.curPlayerIdx] = self.curX[self.curPlayerIdx] + self.curCalOffset
        self:UpdatePlayerBaseInfoDisplay()
      end,
      FORWARD = function()
        self.curZ[self.curPlayerIdx] = self.curZ[self.curPlayerIdx] + self.curCalOffset
        self:UpdatePlayerBaseInfoDisplay()
      end,
      BACKWARD = function()
        self.curZ[self.curPlayerIdx] = self.curZ[self.curPlayerIdx] - self.curCalOffset
        self:UpdatePlayerBaseInfoDisplay()
      end,
      SUB_LEFT = function()
        self.angle[self.curPlayerIdx] = self.angle[self.curPlayerIdx] - self.curCalOffset
        self:UpdatePlayerBaseInfoDisplay()
      end,
      SUB_RIGHT = function()
        self.angle[self.curPlayerIdx] = self.angle[self.curPlayerIdx] + self.curCalOffset
        self:UpdatePlayerBaseInfoDisplay()
      end,
      OK = function()
        self.curPlayerIdx = tonumber(self.playerInputbox:getText())
        self.curCalOffset = tonumber(self.offsetInputbox:getText())
        self:UpdatePlayerBaseInfoDisplay()
      end
    },
    CAMERA_LOOK_AT = {
      UP = function()
        self.curY[self.curPlayerIdx] = self.curY[self.curPlayerIdx] + self.curCalOffset
        self:UpdatePlayerBaseInfoDisplay()
      end,
      DOWN = function()
        self.curY[self.curPlayerIdx] = self.curY[self.curPlayerIdx] - self.curCalOffset
        self:UpdatePlayerBaseInfoDisplay()
      end,
      LEFT = function()
        self.curX[self.curPlayerIdx] = self.curX[self.curPlayerIdx] - self.curCalOffset
        self:UpdatePlayerBaseInfoDisplay()
      end,
      RIGHT = function()
        self.curX[self.curPlayerIdx] = self.curX[self.curPlayerIdx] + self.curCalOffset
        self:UpdatePlayerBaseInfoDisplay()
      end,
      FORWARD = function()
        self.curZ[self.curPlayerIdx] = self.curZ[self.curPlayerIdx] + self.curCalOffset
        self:UpdatePlayerBaseInfoDisplay()
      end,
      BACKWARD = function()
        self.curZ[self.curPlayerIdx] = self.curZ[self.curPlayerIdx] - self.curCalOffset
        self:UpdatePlayerBaseInfoDisplay()
      end,
      SUB_LEFT = function()
        self.angle[self.curPlayerIdx] = self.angle[self.curPlayerIdx] - self.curCalOffset
        self:UpdatePlayerBaseInfoDisplay()
      end,
      SUB_RIGHT = function()
        self.angle[self.curPlayerIdx] = self.angle[self.curPlayerIdx] + self.curCalOffset
        self:UpdatePlayerBaseInfoDisplay()
      end,
      OK = function()
        self.curPlayerIdx = tonumber(self.playerInputbox:getText())
        self.curCalOffset = tonumber(self.offsetInputbox:getText())
        self:UpdatePlayerBaseInfoDisplay()
      end
    }
  }
  local operaType = "MODEL_POS"
  GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_up, UIEventType_Click, function(obj, context)
    CALLBACK_CFG[operaType].UP()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_down, UIEventType_Click, function(obj, context)
    CALLBACK_CFG[operaType].DOWN()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_left, UIEventType_Click, function(obj, context)
    CALLBACK_CFG[operaType].LEFT()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_right, UIEventType_Click, function(obj, context)
    CALLBACK_CFG[operaType].RIGHT()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_aSub, UIEventType_Click, function(obj, context)
    CALLBACK_CFG[operaType].SUB_LEFT()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_aAdd, UIEventType_Click, function(obj, context)
    CALLBACK_CFG[operaType].SUB_RIGHT()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_zSub, UIEventType_Click, function(obj, context)
    CALLBACK_CFG[operaType].BACKWARD()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_zAdd, UIEventType_Click, function(obj, context)
    CALLBACK_CFG[operaType].FORWARD()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_ok, UIEventType_Click, function(obj, context)
    CALLBACK_CFG[operaType].OK()
  end)
end

function GameSettlementView:CheckIfBeInviteToJoinGame()
  GetInst("GameSettlementGData"):SetAutoGoToMainMenuTime(30)
  if IsCurRoomOwner() or not GetInst("GameSettlementGData"):IsBeInvited() then
    self:SetJoinBtnVisible(false)
  elseif not IsCurRoomOwner() and GetInst("GameSettlementGData"):IsBeInvited() then
    self:SetJoinBtnVisible(true)
  end
  self:SetSpectatorModeBtnVisible(false)
end
