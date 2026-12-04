local SocialRoomDetailView = Class("SocialRoomDetailView", ClassList.UIBaseView)

function SocialRoomDetailView:Create(param)
  return ClassList.SocialRoomDetailView.new(param)
end

function SocialRoomDetailView:Init(param)
  self.super:Init(param)
end

function SocialRoomDetailView:InitView()
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  local screenEdgeOffset = (UIFrameMgr:GetScreenEdge() or 0) - 10
  if 0 < screenEdgeOffset then
    self.widgets.edgeObj:setWidth(screenEdgeOffset)
  end
  self.widgets.playerList:setVirtual()
  self.widgets.playerList:getScrollPane():cancelDragging()
  self.widgets.playerList:setNumItems(0)
  self.widgets.teamList:setVirtual()
  self.widgets.teamList:getScrollPane():cancelDragging()
  self.widgets.teamList:setNumItems(0)
  self.widgets.switchWidgets.friendSocialList:setVirtual()
  self.widgets.switchWidgets.friendSocialList:getScrollPane():cancelDragging()
  self.widgets.switchWidgets.friendSocialList:setNumItems(0)
  self.widgets.switchWidgets.recommendSocialList:setVirtual()
  self.widgets.switchWidgets.recommendSocialList:getScrollPane():cancelDragging()
  self.widgets.switchWidgets.recommendSocialList:setNumItems(0)
  self.widgets.switchWidgets.intraCitySocialList:setVirtual()
  self.widgets.switchWidgets.intraCitySocialList:getScrollPane():cancelDragging()
  self.widgets.switchWidgets.intraCitySocialList:setNumItems(0)
  self.widgets.tabMember:setTitle(GetS(28647))
  self.widgets.tabTeam:setTitle(GetS(28648))
  self:RefreshSetView()
  if NewbieGuideManagerExt and not NewbieGuideManagerExt:GetGuideFinishFlag(NewbieGuideManagerExt.GUIDE_SOCIAL_SWITCH_BTN) then
    self.widgets.switchBtnGuide:setVisible(true)
    NewbieGuideManagerExt:SetGuideFinishFlag(NewbieGuideManagerExt.GUIDE_SOCIAL_SWITCH_BTN, true)
    NewbieGuideManagerExt:SetGuideFlagByPos(NewbieGuideManagerExt.GUIDE_SOCIAL_SWITCH_BTN)
    local customData = self.widgets.switchBtnGuide:getCustomData()
    if "table" ~= type(customData) then
      customData = {}
    end
    if customData.schedulerKey then
      GetInst("MiniUIScheduler"):unreg(customData.schedulerKey)
      customData.schedulerKey = nil
    end
    customData.schedulerKey = GetInst("MiniUIScheduler"):regPrivate(self.widgets.switchBtnGuide, function()
      self.widgets.switchBtnGuide:setVisible(false)
    end, 0, 0, 3, false)
    self.widgets.switchBtnGuide:setCustomData(customData)
    local content = self.widgets.switchBtnGuide:getChild("content")
    content:setText(GetS(55671))
  end
end

function SocialRoomDetailView:RefreshSetView()
  local socialDataMgr = GetInst("SocialHallDataMgr")
  local bubbleSt, bubbleSw = socialDataMgr:GetBubbleSwitch()
  self.controllers.detialSetBubble:setSelectedPage(self.controllerPages.detialSetBubble.open)
  if bubbleSt or bubbleSw == socialDataMgr.BubbleSwType.open then
    self.controllers.detialSetBubble:setSelectedPage(self.controllerPages.detialSetBubble.open)
  elseif bubbleSw == socialDataMgr.BubbleSwType.close5m then
    self.controllers.detialSetBubble:setSelectedPage(self.controllerPages.detialSetBubble.close1)
  elseif bubbleSw == socialDataMgr.BubbleSwType.close30m then
    self.controllers.detialSetBubble:setSelectedPage(self.controllerPages.detialSetBubble.close2)
  elseif bubbleSw == socialDataMgr.BubbleSwType.close60m then
    self.controllers.detialSetBubble:setSelectedPage(self.controllerPages.detialSetBubble.close3)
  end
  if socialDataMgr:GetStrangeTeamInviteSwitch() then
    self.controllers.detialSetStrangeTeamInvite:setSelectedPage(self.controllerPages.detialSetStrangeTeamInvite.open)
  else
    self.controllers.detialSetStrangeTeamInvite:setSelectedPage(self.controllerPages.detialSetStrangeTeamInvite.close)
  end
  if socialDataMgr:GetMiniChatPosLockSwitch() then
    self.controllers.detialSetMiniChatPosLock:setSelectedPage(self.controllerPages.detialSetMiniChatPosLock.lock)
  else
    self.controllers.detialSetMiniChatPosLock:setSelectedPage(self.controllerPages.detialSetMiniChatPosLock.unlock)
  end
  if socialDataMgr:GetLocUploadSwitch() then
    self.controllers.detialSetLocUpload:setSelectedPage(self.controllerPages.detialSetLocUpload.open)
  else
    self.controllers.detialSetLocUpload:setSelectedPage(self.controllerPages.detialSetLocUpload.close)
  end
end

function SocialRoomDetailView:UpdatePlayerHead(headicon, headframe, profile, uin)
  if not (headicon and headframe and profile) or not uin then
    return
  end
  local modelId = 2
  local skinId = 0
  local hasAvatar = 0
  if profile.RoleInfo then
    modelId = profile.RoleInfo.Model or 0
    skinId = profile.RoleInfo.SkinID or 0
    hasAvatar = profile.RoleInfo.HasAvatar or 0
    if modelId <= 0 then
      modelId = 2
    end
  end
  HeadCtrl:SetPlayerHeadByUin(headicon, uin, modelId, skinId, hasAvatar)
  local image = PEC_GetHeadFrameName(profile.head_frame_id)
  headframe:setURL(image)
end

function SocialRoomDetailView:SetObjBindUin(obj, fromUin)
  local customData = obj:getCustomData()
  if "table" ~= type(customData) then
    customData = {}
  end
  customData.__bind_uin = fromUin
  if next(customData) then
    obj:setCustomData(customData)
  else
    obj:setCustomData(nil)
  end
end

function SocialRoomDetailView:GetObjBindUin(obj)
  local customData = obj:getCustomData()
  if "table" ~= type(customData) then
    customData = {}
  end
  return customData.__bind_uin
end

function SocialRoomDetailView:ResetPlayerList(num, keepPos)
  local plane = self.widgets.playerList:getScrollPane()
  local curY = plane:getPosY()
  self.widgets.playerList:setNumItems(num)
  self.widgets.playerList:getScrollPane():cancelDragging()
  if keepPos then
    plane:scrollToView({
      x = 0,
      y = curY,
      width = 0,
      height = 0
    }, false, true)
  end
end

function SocialRoomDetailView:ResetTeamList(num, keepPos)
  local plane = self.widgets.teamList:getScrollPane()
  local curY = plane:getPosY()
  self.widgets.teamList:setNumItems(num)
  self.widgets.teamList:getScrollPane():cancelDragging()
  self.controllers.detialFirstHasTeam:setSelectedPage(0 < num and self.controllerPages.detialFirstHasTeam.has or self.controllerPages.detialFirstHasTeam.none)
  if keepPos then
    plane:scrollToView({
      x = 0,
      y = curY,
      width = 0,
      height = 0
    }, false, true)
  end
end

function SocialRoomDetailView:ResetFriendSocialList(num, keepPos)
  local friendSocialList = self.widgets.switchWidgets.friendSocialList
  local plane = friendSocialList:getScrollPane()
  local curY = plane:getPosY()
  friendSocialList:setNumItems(num)
  friendSocialList:getScrollPane():cancelDragging()
  if 0 < num then
    local height = plane:getContentSize().height
    local maxHeight = friendSocialList:getParent():getViewHeight() - friendSocialList:getY() - self.widgets.switchWidgets.otherSwitchComp:getViewHeight()
    height = math.min(height, maxHeight)
    friendSocialList:setViewHeight(height)
  else
    friendSocialList:setViewHeight(0)
  end
  if keepPos then
    plane:scrollToView({
      x = 0,
      y = curY,
      width = 0,
      height = 0
    }, false, true)
  end
end

function SocialRoomDetailView:ResetRecommendSocialList(num, keepPos)
  local recommendSocialList = self.widgets.switchWidgets.recommendSocialList
  local plane = recommendSocialList:getScrollPane()
  local curY = plane:getPosY()
  recommendSocialList:setNumItems(num)
  recommendSocialList:getScrollPane():cancelDragging()
  if keepPos then
    plane:scrollToView({
      x = 0,
      y = curY,
      width = 0,
      height = 0
    }, false, true)
  end
end

function SocialRoomDetailView:ResetIntraCitySocialList(num, keepPos)
  local intraCitySocialList = self.widgets.switchWidgets.intraCitySocialList
  local plane = intraCitySocialList:getScrollPane()
  local curY = plane:getPosY()
  intraCitySocialList:setNumItems(num)
  intraCitySocialList:getScrollPane():cancelDragging()
  if keepPos then
    plane:scrollToView({
      x = 0,
      y = curY,
      width = 0,
      height = 0
    }, false, true)
  end
end

function SocialRoomDetailView:UpdatePlayerCntLabel(cur, max, wholeNum)
  self.widgets.hallDesc:setText(string.format(GetS(28610), tostring(cur), tostring(wholeNum)))
end

function SocialRoomDetailView:RenderPlayerItem(obj, interface, playerInfo, showTitle, titleCnt)
  local sourceObj = obj
  obj = tolua.cast(obj, "miniui.GComponent")
  local headComp = obj:getChild("headComp")
  local playerName = obj:getChild("playerName")
  local giveGiftBtn = obj:getChild("giveGiftBtn")
  local teamBtn = obj:getChild("teamBtn")
  local voiceBtn = obj:getChild("voiceBtn")
  local voiceController = voiceBtn:getController("state")
  teamBtn = tolua.cast(teamBtn, "miniui.GComponent")
  local addFridBtn = obj:getChild("addFridBtn")
  local applyedAddFridBtn = obj:getChild("applyedAddFridBtn")
  local fridChatBtn = obj:getChild("fridChatBtn")
  local relationLabel = obj:getChild("relationLabel")
  applyedAddFridBtn:setTouchable(false)
  local battlePassIconLoader = obj:getChild("battlePassIconLoader")
  local expertIconLoader = obj:getChild("expertIconLoader")
  local achievementIcon = obj:getChild("achievementIcon")
  local title = obj:getChild("title")
  local c_titleShow = obj:getController("c_showTitle")
  battlePassIconLoader:setVisible(false)
  expertIconLoader:setVisible(false)
  achievementIcon:setVisible(false)
  c_titleShow:setSelectedPage("hide")
  battlePassIconLoader:setCustomData(0)
  expertIconLoader:setCustomData(0)
  achievementIcon:setCustomData(0)
  interface:ReAddEventListener(headComp, UIEventType_Click, nil)
  interface:ReAddEventListener(giveGiftBtn, UIEventType_Click, nil)
  interface:ReAddEventListener(teamBtn, UIEventType_Click, nil)
  interface:ReAddEventListener(addFridBtn, UIEventType_Click, nil)
  interface:ReAddEventListener(applyedAddFridBtn, UIEventType_Click, nil)
  interface:ReAddEventListener(fridChatBtn, UIEventType_Click, nil)
  interface:ReAddEventListener(voiceBtn, UIEventType_Click, nil)
  local teamBtnCustomData = teamBtn:getCustomData()
  if "table" ~= type(teamBtnCustomData) then
    teamBtnCustomData = {}
  end
  if teamBtnCustomData.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(teamBtnCustomData.schedulerKey)
    teamBtnCustomData.schedulerKey = nil
    teamBtn:setCustomData(teamBtnCustomData)
  end
  if not playerInfo then
    obj:setVisible(false)
    return
  end
  if showTitle and titleCnt then
    c_titleShow:setSelectedPage("show")
    if playerInfo.isMyFriend then
      title:setText(string.format(GetS(28651), tostring(titleCnt)))
    else
      title:setText(string.format(GetS(28652), tostring(titleCnt)))
    end
  end
  local headIcon = headComp:getChild("icon")
  local headFrame = headComp:getChild("frame")
  if playerInfo.uin == AccountManager:getUin() then
    HeadCtrl:CurrentIconHead(headIcon)
  else
    HeadCtrl:SetPlayerHeadByUin(headIcon, playerInfo.uin, playerInfo.model, playerInfo.skin)
  end
  headFrame:setURL(HeadFrameCtrl:getTexPath(playerInfo.frameid) or "")
  local showNickName = GetFriendNote and GetFriendNote(playerInfo.uin) or nil
  if "string" ~= type(showNickName) or showNickName == "" then
    showNickName = playerInfo.name or ""
  end
  showNickName = GetInst("GameHallToolInterface"):CutStringByWord(showNickName, 7)
  G_VipNamePreFixEntrency(playerName, playerInfo.uin, showNickName, playerName:getColor())
  relationLabel:setVisible(true)
  applyedAddFridBtn:setVisible(false)
  fridChatBtn:setVisible(false)
  if playerInfo.uin == AccountManager:getUin() then
    headComp:setTouchable(false)
    giveGiftBtn:setVisible(false)
    teamBtn:setVisible(false)
    addFridBtn:setVisible(false)
    voiceBtn:setVisible(false)
    relationLabel:setText(GetS(28607))
  else
    relationLabel:setVisible(false)
    headComp:setTouchable(true)
    giveGiftBtn:setVisible(false)
    teamBtn:setVisible(true)
    addFridBtn:setVisible(true)
    local uin = playerInfo.uin
    if YouMeVoiceMgr:configIsOpen() then
      voiceBtn:setVisible(true)
      local isBlack = YouMeVoiceMgr:IsBlackListByChanel(false, uin)
      voiceController:setSelectedIndex(isBlack and 1 or 0)
    else
      voiceBtn:setVisible(false)
    end
    interface:ReAddEventListener(headComp, UIEventType_Click, function(obj, context)
      interface:PlayerItemHeadClick(playerInfo, headComp)
    end)
    interface:ReAddEventListener(giveGiftBtn, UIEventType_Click, function(obj, context)
      interface:PlayerItemGiveGiftClick(uin)
    end)
    interface:ReAddEventListener(fridChatBtn, UIEventType_Click, function(obj, context)
      interface:PlayerItemFridChatClick(uin)
    end)
    interface:ReAddEventListener(voiceBtn, UIEventType_Click, function(obj, context)
      local isblack = YouMeVoiceMgr:IsBlackListByChanel(false, uin)
      interface:VoiceBtnClick(uin, isblack, sourceObj, playerInfo, showTitle, titleCnt)
    end)
    local schedulerKey
    
    local function resetTeamBtnSt(btnObj, uin, schedulerKey)
      if tolua.isnull(btnObj) then
        MiniLog("shawanyier juran kong")
        if schedulerKey then
          GetInst("MiniUIScheduler"):unreg(schedulerKey)
        end
        return
      end
      local leftTime = FriendMgr:GetFriendInviteCountDownTimeByUin(uin) or 0
      if 0 < leftTime then
        btnObj:getController("cst"):setSelectedPage("wait")
        btnObj:setTitle(tostring(leftTime))
      else
        btnObj:getController("cst"):setSelectedPage("nor")
      end
    end
    
    interface:ReAddEventListener(teamBtn, UIEventType_Click, function(obj, context)
      interface:PlayerItemTeamClick(uin)
      resetTeamBtnSt(teamBtn, uin)
    end)
    teamBtnCustomData = teamBtn:getCustomData()
    if "table" ~= type(teamBtnCustomData) then
      teamBtnCustomData = {}
    end
    teamBtnCustomData.schedulerKey = GetInst("MiniUIScheduler"):regPrivate(teamBtn, function()
      resetTeamBtnSt(teamBtn, uin, schedulerKey)
    end, 0.2, 4294967280, 0, false)
    schedulerKey = teamBtnCustomData.schedulerKey
    teamBtn:setCustomData(teamBtnCustomData)
    interface:ReAddEventListener(addFridBtn, UIEventType_Click, function(obj, context)
      local customData = addFridBtn:getCustomData()
      if "table" ~= type(customData) then
        customData = {}
      end
      customData.opUin = uin
      addFridBtn:setCustomData(customData)
      threadpool:work(function()
        local result = interface:PlayerItemAddFridClick(uin)
        if result and not tolua.isnull(addFridBtn) then
          local customData = addFridBtn:getCustomData()
          if "table" == type(customData) and customData.opUin == uin then
            applyedAddFridBtn:setVisible(true)
            addFridBtn:setVisible(false)
          end
        end
      end)
    end)
    if IsMyFriend(uin) then
      fridChatBtn:setVisible(true)
      addFridBtn:setVisible(false)
    else
      fridChatBtn:setVisible(false)
      if playerInfo.isApplyAddFriend then
        addFridBtn:setVisible(false)
        applyedAddFridBtn:setVisible(true)
      end
    end
  end
  local reqDesUin = playerInfo.uin
  achievementIcon:setCustomData(reqDesUin)
  local achieveUserData = {obj = achievementIcon, uin = reqDesUin}
  GetInst("GameHallToolInterface"):AutoBatchReqAchieveTask(reqDesUin, function(achieveData, userData)
    self:SetArchivementIconObj(achieveData, userData.obj, userData.uin)
  end, achieveUserData)
  expertIconLoader:setCustomData(reqDesUin)
  local expertUserData = {obj = expertIconLoader, uin = reqDesUin}
  GetInst("GameHallToolInterface"):AutoBatchReqProfile(reqDesUin, function(ret, userData)
    if ret then
      self:SetExpertObj(ret.profile, userData.obj, userData.uin)
    end
  end, expertUserData)
end

function SocialRoomDetailView:RenderTeamItem(obj, interface, teamDesc)
  obj = tolua.cast(obj, "miniui.GComponent")
  if not teamDesc then
    obj:setVisible(false)
    return
  end
  obj:setVisible(true)
  local mapTypeBkg = obj:getChild("mapTypeBkg")
  local mapType = obj:getChild("mapType")
  local TxtTeamTitle = obj:getChild("TxtTeamTitle")
  local TxtPlayerNum = obj:getChild("TxtPlayerNum")
  local playerHeads = {}
  for index = 0, 5 do
    local headObj = obj:getChild("player" .. index)
    interface:ReAddEventListener(headObj, UIEventType_Click, nil)
    headObj:setVisible(index < teamDesc.cap)
    headObj:setTouchable(false)
    table.insert(playerHeads, headObj)
  end
  local btnMore = obj:getChild("btnMore")
  local reportObj = obj:getChild("reportObj")
  local reportBtn = reportObj:getChild("m2_ReportBtn")
  reportObj:setVisible(false)
  if AccountManager:getUin() == tonumber(teamDesc.leader) then
    btnMore:setVisible(false)
  else
    btnMore:setVisible(true)
  end
  btnMore:setVisible(false)
  interface:ReAddEventListener(btnMore, UIEventType_Click, nil)
  interface:ReAddEventListener(reportBtn, UIEventType_Click, nil)
  interface:ReAddEventListener(obj, UIEventType_Click, nil)
  if "string" == type(teamDesc.lableName) and teamDesc.lableName ~= "" then
    mapTypeBkg:setVisible(true)
    mapType:setVisible(true)
    mapType:setText(teamDesc.lableName)
  else
    mapTypeBkg:setVisible(false)
    mapType:setVisible(false)
  end
  TxtTeamTitle:setText(DefMgr:filterString(teamDesc.name or ""))
  TxtPlayerNum:setText(string.format("[color=#F6841E]%s[/color][color=#3D4546]/%s[/color]", tostring(#teamDesc.members), tostring(teamDesc.cap)))
  local teamPlayerList = {}
  table.insert(teamPlayerList, teamDesc.leader)
  for index, uin in ipairs(teamDesc.members) do
    if uin ~= teamDesc.leader then
      table.insert(teamPlayerList, uin)
    end
  end
  for index, headObj in ipairs(playerHeads) do
    local headIcon = headObj:getChild("icon")
    local headFrame = headObj:getChild("frame")
    headIcon:setURL("")
    headFrame:setURL("")
    if not teamPlayerList[index] then
      self:SetObjBindUin(headIcon, 0)
    else
      local uin = teamPlayerList[index]
      self:SetObjBindUin(headIcon, uin)
      GetInst("GameHallToolInterface"):AutoBatchReqProfile(uin, function(ret)
        if not ret or tolua.isnull(self.root) or tolua.isnull(headIcon) then
          return
        end
        if self:GetObjBindUin(headIcon) == uin then
          self:UpdatePlayerHead(headIcon, headFrame, ret.profile, uin)
        end
      end)
    end
  end
  interface:ReAddEventListener(btnMore, UIEventType_Click, function(obj, context)
    context:stopPropagation()
    local visible = reportObj:isVisible()
    self:HideAllReportPanel()
    reportObj:setVisible(not visible)
    interface:TeamListItemMoreClick(teamDesc)
  end)
  interface:ReAddEventListener(reportBtn, UIEventType_Click, function(obj, context)
    context:stopPropagation()
    reportObj:setVisible(false)
    interface:TeamListItemReportClick(teamDesc)
  end)
  interface:ReAddEventListener(obj, UIEventType_Click, function(obj, context)
    interface:TeamListItemClick(teamDesc)
  end)
end

function SocialRoomDetailView:HideAllReportPanel()
  local function doHideAllReportPanel(list)
    if not list or not list:isVisible() then
      return
    end
    local allNum = list:numChildren()
    for i = 1, allNum do
      local nodeItem = list:getChildAt(i - 1)
      if nodeItem then
        local reportPanel = nodeItem:getChild("n16")
        if reportPanel then
          reportPanel:setVisible(false)
        end
      end
    end
  end
  
  doHideAllReportPanel(self.widgets.teamList)
end

function SocialRoomDetailView:SetArchivementIconObj(achieveData, achievementIcon, uin)
  if tolua.isnull(achievementIcon) or achievementIcon:getCustomData() ~= uin then
    return
  end
  achievementIcon:setVisible(false)
  if "table" == type(achieveData) and achieveData.id and achieveData.level then
    UIAchievementMgr.t_data:InitAchieveResources()
    local icon_Res = UIAchievementMgr:GetIconResources(achieveData.id)
    local frame_Res = UIAchievementMgr:GetFrameResources(achieveData.level)
    local achieveIcon = achievementIcon:getChild("iconLoader")
    local achieveFrame = achievementIcon:getChild("frameLoader")
    achieveIcon:setIcon("")
    achieveFrame:setIcon("")
    if icon_Res then
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/IconSourceAchievement"
      })
      achieveIcon:setIcon("ui://IconSourceAchievement/" + icon_Res.icon_name)
      achievementIcon:setVisible(true)
    end
    if frame_Res then
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/IconSourceAchievement"
      })
      achieveFrame:setIcon("ui://IconSourceAchievement/" + frame_Res)
      achievementIcon:setVisible(true)
    end
  end
end

function SocialRoomDetailView:SetExpertObj(profile, expertIconLoader, uin)
  if tolua.isnull(expertIconLoader) or expertIconLoader:getCustomData() ~= uin then
    return
  end
  expertIconLoader:setVisible(false)
  if "table" == type(profile) and "table" == type(profile.expert) then
    local expert = profile.expert
    local stat = expert.stat or 0
    local level = expert.level or 0
    if stat == 2 then
      local index = level + 1
      local uvName = "cwjsj_huizhang0" .. index
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/IconSourceExpert"
      })
      expertIconLoader:setIcon("ui://IconSourceExpert/" + uvName)
      expertIconLoader:setVisible(true)
    end
  end
end

function SocialRoomDetailView:RenderPlayerSocialItem(obj, interface, socialDesc, titleStr, dataType)
  obj = tolua.cast(obj, "miniui.GComponent")
  if not socialDesc then
    obj:setVisible(false)
    return
  end
  obj:setVisible(true)
  local title = obj:getChild("title")
  local mutHeadsComp = obj:getChild("mutHeadsComp")
  local roleLab = obj:getChild("roleLab")
  local socilLab = obj:getChild("socilLab")
  local headComps = {
    mutHeadsComp:getChild("headComp0"),
    mutHeadsComp:getChild("headComp1")
  }
  local c_titleShow = obj:getController("c_showTitle")
  local c_mutHeads = mutHeadsComp:getController("c_mut")
  interface:ReAddEventListener(obj, UIEventType_Click, nil)
  interface:ReAddEventListener(mutHeadsComp, UIEventType_Click, function(obj, context)
    context:stopPropagation()
  end)
  for index, headObj in ipairs(headComps) do
    headObj:setTouchable(false)
  end
  if titleStr then
    title:setText(titleStr)
    c_titleShow:setSelectedPage("show")
  else
    c_titleShow:setSelectedPage("hide")
  end
  local names = {}
  for index = 1, math.max(#headComps, #socialDesc.playerInfos) do
    local headObj = headComps[index]
    local playerInfo = socialDesc.playerInfos[index]
    if headObj then
      local headIcon = headObj:getChild("icon")
      local headFrame = headObj:getChild("frame")
      headIcon:setURL("")
      headFrame:setURL("")
      if playerInfo then
        HeadCtrl:SetPlayerHeadByUin(headIcon, playerInfo.uin, playerInfo.model, playerInfo.skin, playerInfo.hasAvatar)
        headFrame:setURL(HeadFrameCtrl:getTexPath(playerInfo.frameid) or "")
      end
    end
    if playerInfo then
      local name = DefMgr:filterString(playerInfo.name or "")
      if name and name ~= "" then
        table.insert(names, playerInfo.name)
      end
    end
  end
  local descStr = ""
  if 1 < #names then
    local nameStr = table.concat(names, ",")
    nameStr = GetInst("GameHallToolInterface"):CutStringByWord(nameStr, 10)
    descStr = string.format(GetS(28653), nameStr, tostring(#socialDesc.playerInfos))
  elseif #names == 1 then
    local nameStr = GetInst("GameHallToolInterface"):CutStringByWord(names[1], 10)
    descStr = string.format(GetS(28655), nameStr)
  else
    descStr = GetS(28654)
  end
  roleLab:setText(descStr)
  socilLab:setText(string.format(GetS(28656), tostring(socialDesc.id), tostring(socialDesc.player_num)))
  c_mutHeads:setSelectedPage(1 < #socialDesc.playerInfos and "mut" or "single")
  interface:ReAddEventListener(obj, UIEventType_Click, function(obj, context)
    interface:PlayerSocialItemClick(socialDesc, dataType)
  end)
end

function SocialRoomDetailView:GetDetailViewShow()
  return not tolua.isnull(self.widgets.detialView) and self.widgets.detialView:isVisible()
end

function SocialRoomDetailView:SetDetailViewShow(bShow)
  self.root:setVisible(bShow and true or false)
end

function SocialRoomDetailView:ChangeSwitchTitle(str)
  self.widgets.switchWidgets.title:setText(str or "")
end
