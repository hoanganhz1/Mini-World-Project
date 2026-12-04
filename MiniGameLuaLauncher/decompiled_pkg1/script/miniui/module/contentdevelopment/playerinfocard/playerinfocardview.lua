local PlayerInfoCardView = ClassEx("PlayerInfoCardView", ClassList.UIBaseView)

function PlayerInfoCardView:Create(param)
  return ClassList.PlayerInfoCardView.new(param)
end

function PlayerInfoCardView:Init(param)
  self.super:Init(param)
  local infoCardMgr = GetInst("PlayerInfoCardMgr")
  self.funcBtnShowState = {
    [infoCardMgr.def_funcBtn.SwitchTop] = self.CheckState_FuncBtn_SwitchTop,
    [infoCardMgr.def_funcBtn.FriendTrack] = self.CheckState_FuncBtn_FriendTrack,
    [infoCardMgr.def_funcBtn.NearbyTrack] = self.CheckState_FuncBtn_NearbyTrack,
    [infoCardMgr.def_funcBtn.TeamInvite] = self.CheckState_FuncBtn_TeamInvite,
    [infoCardMgr.def_funcBtn.Focus] = self.CheckState_FuncBtn_Focus
  }
end

function PlayerInfoCardView:InitView()
  self.root:SetFrameStrata(FS_HIGH)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function PlayerInfoCardView:Refresh()
  self:ResetFuncBtnsCompText()
  self:ShowCardContent(false)
  self:SetGender_OutTime(nil, false)
end

function PlayerInfoCardView:GetHandleNodes()
  self.widgets = {}
  local infoCardMgr = GetInst("PlayerInfoCardMgr")
  self.widgets.touchArea = self.root:getChild("m2_touchArea")
  local cardBaseObj = self.root:getChild("m2_cardBaseObj")
  self.widgets.cardBaseObj = cardBaseObj
  self.widgets.contentBg = cardBaseObj:getChild("m2_contentBg")
  self.widgets.sizeGroup = cardBaseObj:getChild("m2_sizeGroup")
  self.widgets.exBtns = cardBaseObj:getChild("m2_exBtns")
  self.widgets.wholeInfoCompBtnHead = cardBaseObj:getChildByPath("m2_wholeInfoComp.m1_btnHead")
  self.widgets.wholeInfoCompBtnHeadIcon = cardBaseObj:getChildByPath("m2_wholeInfoComp.m1_btnHead.m2_icon")
  self.widgets.wholeInfoCompBtnHeadFrame = cardBaseObj:getChildByPath("m2_wholeInfoComp.m1_btnHead.m2_frame")
  self.widgets.wholeInfoCompGenderLoader = cardBaseObj:getChildByPath("m2_wholeInfoComp.m1_genderLoader")
  self.widgets.wholeInfoCompPlayerNameRichText = cardBaseObj:getChildByPath("m2_wholeInfoComp.m1_playerNameRichText")
  self.widgets.wholeInfoCompAchievementIcon = cardBaseObj:getChildByPath("m2_wholeInfoComp.m1_achievementIcon")
  self.widgets.wholeInfoCompExpertIconLoader = cardBaseObj:getChildByPath("m2_wholeInfoComp.m1_expertIconLoader")
  self.widgets.wholeInfoCompBattlePassIconLoader = cardBaseObj:getChildByPath("m2_wholeInfoComp.m1_battlePassIconLoader")
  self.widgets.wholeInfoCompLabelList = cardBaseObj:getChildByPath("m2_wholeInfoComp.m1_labelList")
  self.widgets.wholeInfoCompDescRichText = cardBaseObj:getChildByPath("m2_wholeInfoComp.m1_descRichText")
  self.widgets.wholeInfoComp = cardBaseObj:getChild("m2_wholeInfoComp")
  self.widgets.simpleInfoCompNameRichText = cardBaseObj:getChildByPath("m2_simpleInfoComp.m1_nameRichText")
  self.widgets.simpleInfoCompDescRichText = cardBaseObj:getChildByPath("m2_simpleInfoComp.m1_descRichText")
  self.widgets.simpleInfoComp = cardBaseObj:getChild("m2_simpleInfoComp")
  self.widgets.funcBtnsComp = cardBaseObj:getChild("m2_funcBtnsComp")
  self.widgets.funcBtnsGroup = cardBaseObj:getChild("m2_funcBtnsGroup")
  self.widgets.leftArrow = cardBaseObj:getChild("m2_leftArrow")
  self.widgets.rightArrow = cardBaseObj:getChild("m2_rightArrow")
  self.widgets.bestPartner = self.widgets.wholeInfoComp:getChild("bestPartner")
  self.widgets.bestPartnerIcon = self.widgets.bestPartner:getChild("Icon")
  self.widgets.bestPartnerValue = self.widgets.bestPartner:getChild("value")
  self.widgets.exBtnDelFrid = self.widgets.exBtns:getChild("exBtnDelFrid")
  self.widgets.exBtnReport = self.widgets.exBtns:getChild("exBtnReport")
  self.exBtns = {}
  self.exBtns[infoCardMgr.def_exBtn.DelFriend] = self.widgets.exBtnDelFrid
  self.exBtns[infoCardMgr.def_exBtn.Report] = self.widgets.exBtnReport
  self.widgets.exBtnReport:setVisible(false)
  self.widgets.funcBtnPlayerCenter = self.widgets.funcBtnsComp:getChild("funcBtnPlayerCenter")
  self.widgets.funcBtnTrack = self.widgets.funcBtnsComp:getChild("funcBtnTrack")
  self.widgets.funcBtnPrivateChat = self.widgets.funcBtnsComp:getChild("funcBtnPrivateChat")
  self.widgets.funcBtnSwitchTop = self.widgets.funcBtnsComp:getChild("funcBtnSwitchTop")
  self.widgets.funcBtnRemark = self.widgets.funcBtnsComp:getChild("funcBtnRemark")
  self.widgets.funcBtnAddFriend = self.widgets.funcBtnsComp:getChild("funcBtnAddFriend")
  self.widgets.funcBtnTeamTransLeader = self.widgets.funcBtnsComp:getChild("funcBtnTeamTransLeader")
  self.widgets.funcBtnTeamKickMember = self.widgets.funcBtnsComp:getChild("funcBtnTeamKickMember")
  self.widgets.funcBtnSendGift = self.widgets.funcBtnsComp:getChild("funcBtnSendGift")
  self.widgets.funcBtnTeamInvite = self.widgets.funcBtnsComp:getChild("funcBtnTeamInvite")
  self.widgets.funcBtnFocus = self.widgets.funcBtnsComp:getChild("funcBtnFocus")
  self.funcBtns = {}
  self.funcBtns[infoCardMgr.def_funcBtn.PlayerCenter] = self.widgets.funcBtnPlayerCenter
  self.funcBtns[infoCardMgr.def_funcBtn.AddFriend] = self.widgets.funcBtnAddFriend
  self.funcBtns[infoCardMgr.def_funcBtn.NearbyTrack] = self.widgets.funcBtnTrack
  self.funcBtns[infoCardMgr.def_funcBtn.FriendTrack] = self.widgets.funcBtnTrack
  self.funcBtns[infoCardMgr.def_funcBtn.PrivateChat] = self.widgets.funcBtnPrivateChat
  self.funcBtns[infoCardMgr.def_funcBtn.Remark] = self.widgets.funcBtnRemark
  self.funcBtns[infoCardMgr.def_funcBtn.SwitchTop] = self.widgets.funcBtnSwitchTop
  self.funcBtns[infoCardMgr.def_funcBtn.TeamTransLeader] = self.widgets.funcBtnTeamTransLeader
  self.funcBtns[infoCardMgr.def_funcBtn.TeamKickMember] = self.widgets.funcBtnTeamKickMember
  self.funcBtns[infoCardMgr.def_funcBtn.SendGift] = self.widgets.funcBtnSendGift
  self.funcBtns[infoCardMgr.def_funcBtn.TeamInvite] = self.widgets.funcBtnTeamInvite
  self.funcBtns[infoCardMgr.def_funcBtn.Focus] = self.widgets.funcBtnFocus
  self.widgets.wholeInfoCompLabelList:setVisible(false)
  self.widgets.wholeInfoCompAchievementIcon:setVisible(false)
  self.widgets.wholeInfoCompExpertIconLoader:setVisible(false)
  self.widgets.wholeInfoCompBattlePassIconLoader:setVisible(false)
end

function PlayerInfoCardView:ResetFuncBtnsCompText()
  local wv, hv = 70, 26
  local px, py = -8, 56
  local widgetTable = {
    self.widgets.funcBtnPlayerCenter,
    self.widgets.funcBtnTrack,
    self.widgets.funcBtnPrivateChat,
    self.widgets.funcBtnSwitchTop,
    self.widgets.funcBtnRemark,
    self.widgets.funcBtnAddFriend,
    self.widgets.funcBtnTeamTransLeader,
    self.widgets.funcBtnTeamKickMember,
    self.widgets.funcBtnSendGift,
    self.widgets.funcBtnTeamInvite,
    self.widgets.funcBtnFocus
  }
  for _, widget in ipairs(widgetTable) do
    local title = widget:getChild("title")
    title:setSize(wv, hv)
    title:setX(px)
    title:setY(py)
  end
end

function PlayerInfoCardView:ShowCardContent(visible, delay)
  if self.handleCardBaseObjScheduler then
    GetInst("MiniUIScheduler"):unreg(self.handleCardBaseObjScheduler)
    self.handleCardBaseObjScheduler = nil
  end
  if self.widgets.cardBaseObj:isVisible() == visible then
    return
  end
  self.widgets.cardBaseObj.__lastSetVisible = visible
  if delay then
    self.handleCardBaseObjScheduler = GetInst("MiniUIScheduler"):regPrivate(self.widgets.cardBaseObj, function()
      self.widgets.cardBaseObj:setVisible(visible)
    end, 0, 0, 0.03, false)
  else
    self.widgets.cardBaseObj:setVisible(visible)
  end
end

function PlayerInfoCardView:setBestPartnerInfo(BestPartner)
  if BestPartner then
    self.widgets.bestPartner:setVisible(true)
    self.widgets.bestPartnerIcon:setURL(BestPartner.newIconPath)
    self.widgets.bestPartnerValue:setText(tostring(BestPartner.tacitnum))
  else
    self.widgets.bestPartner:setVisible(false)
  end
end

function PlayerInfoCardView:IsCardNodeShown()
  if not tolua.isnull(self.widgets.cardBaseObj) then
    if self.widgets.cardBaseObj.__lastSetVisible then
      return self.widgets.cardBaseObj.__lastSetVisible
    else
      return self.widgets.cardBaseObj:isVisible()
    end
  end
end

function PlayerInfoCardView:ResetCardBaseObjPos(posCfg)
  self.widgets.cardBaseObj:setHeight(self.widgets.sizeGroup:getHeight())
  if "table" ~= type(posCfg) or "table" ~= type(posCfg.alignPos) then
    return
  end
  if "number" ~= type(posCfg.alignPos.x) or "number" ~= type(posCfg.alignPos.y) then
    return
  end
  local infoCardMgr = GetInst("PlayerInfoCardMgr")
  self.widgets.leftArrow:setVisible(false)
  self.widgets.rightArrow:setVisible(false)
  local viewSize = self.widgets.cardBaseObj:getSize()
  local contentBgSize = self.widgets.contentBg:getSize()
  local sceneSzie = GRoot:getInstance():getSize()
  local showArrow = posCfg.showArrow
  local alignPos = self.root:globalToLocal({
    x = posCfg.alignPos.x,
    y = posCfg.alignPos.y
  })
  local offset = {x = 0, y = 0}
  if "table" == type(posCfg.posFix) then
    offset.x = tonumber(posCfg.posFix.x) or 0
    offset.y = tonumber(posCfg.posFix.y) or 0
  end
  local newPos = {x = 0, y = 0}
  newPos.y = alignPos.y - infoCardMgr.def_arrowLimitY.top
  if posCfg.alignPos.direction == infoCardMgr.def_direction.left then
    newPos.x = alignPos.x - viewSize.width
  elseif posCfg.alignPos.direction == infoCardMgr.def_direction.right then
    newPos.x = alignPos.x
  end
  newPos.x = newPos.x + offset.x
  newPos.y = newPos.y + offset.y
  if newPos.x + viewSize.width > sceneSzie.width - infoCardMgr.def_margin.right then
    newPos.x = sceneSzie.width - infoCardMgr.def_margin.right - viewSize.width
  elseif newPos.x < infoCardMgr.def_margin.left then
    newPos.x = infoCardMgr.def_margin.left
  end
  if newPos.y + viewSize.height > sceneSzie.height - infoCardMgr.def_margin.bottom then
    newPos.y = sceneSzie.height - infoCardMgr.def_margin.bottom - viewSize.height
  elseif newPos.y < infoCardMgr.def_margin.top then
    newPos.y = infoCardMgr.def_margin.top
  end
  self.widgets.cardBaseObj:setPosition(newPos.x, newPos.y)
  if showArrow then
    local temp = self.widgets.contentBg:globalToLocal({
      x = posCfg.alignPos.x,
      y = posCfg.alignPos.y
    })
    local arrowY = temp.y
    if posCfg.alignPos.direction == infoCardMgr.def_direction.left then
      local arrowMinY = infoCardMgr.def_arrowLimitY.top
      local arrowMaxY = contentBgSize.height - infoCardMgr.def_arrowLimitY.bottom
      if arrowY >= arrowMinY and arrowY <= arrowMaxY then
        self.widgets.rightArrow:setVisible(true)
        self.widgets.rightArrow:setY(arrowY)
      end
    elseif posCfg.alignPos.direction == infoCardMgr.def_direction.right then
      local arrowMinY = infoCardMgr.def_arrowLimitY.top
      local arrowMaxY = contentBgSize.height - infoCardMgr.def_arrowLimitY.bottom
      if arrowY >= arrowMinY and arrowY <= arrowMaxY then
        self.widgets.leftArrow:setVisible(true)
        self.widgets.leftArrow:setY(arrowY)
      end
    end
  end
end

function PlayerInfoCardView:SetHead(headInfo, uin)
  headInfo = headInfo or {
    frame = 0,
    model = 0,
    skinID = 0,
    hasAvatar = 0
  }
  HeadCtrl:SetPlayerHeadByUin(self.widgets.wholeInfoCompBtnHeadIcon, uin, headInfo.model, headInfo.skinID, headInfo.hasAvatar)
  self.widgets.wholeInfoCompBtnHeadFrame:setURL(HeadFrameCtrl:getTexPath(headInfo.frame) or "")
end

function PlayerInfoCardView:SetGender_OutTime(gender, able)
  self.controllers.wholeGenderAble:setSelectedPage(able and "enable" or "disable")
  if gender == 1 then
    self.controllers.wholeGender:setSelectedPage("male")
  elseif gender == 2 then
    self.controllers.wholeGender:setSelectedPage("female")
  else
    self.controllers.wholeGender:setSelectedPage("secret")
  end
end

function PlayerInfoCardView:SetIsWholeMode(isWhole)
  if isWhole then
    self.controllers.showMode:setSelectedPage("whole")
  else
    self.controllers.showMode:setSelectedPage("simple")
  end
end

function PlayerInfoCardView:SetNickName(nickName, uin, gender)
  local cutStr = GetInst("GameHallToolInterface"):CutStringByWord(nickName, 7)
  if if_show_gender and if_show_gender() then
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/common"
    })
    if gender == 1 then
      cutStr = "<img src='ui://common/common_icon2/icon_male'>" .. cutStr
    elseif gender == 2 then
      cutStr = "<img src='ui://common/common_icon2/icon_female'>" .. cutStr
    else
      cutStr = "<img src='ui://common/common_icon2/icon_sex'>" .. cutStr
    end
  end
  self.widgets.wholeInfoCompPlayerNameRichText:setText(cutStr)
  self.widgets.simpleInfoCompNameRichText:setText(cutStr)
end

function PlayerInfoCardView:SetRoleLabels(roleLabels)
  local infoCardMgr = GetInst("PlayerInfoCardMgr")
  self.widgets.wholeInfoCompLabelList:setNumItems(0)
  roleLabels = roleLabels or {}
  local showCnt = 0
  self.widgets.wholeInfoCompLabelList:setVisible(true)
  local cntLimit = infoCardMgr:GetLabelShowCntLimit() or 0
  for index, label in ipairs(roleLabels) do
    if showCnt >= cntLimit then
      break
    end
    if "table" == type(label) and "string" == type(label.label) and "" ~= label.label then
      local item = self.widgets.wholeInfoCompLabelList:addItemFromPool()
      local title = item:getChild("title")
      local typeCtrl = item:getController("typeCtrl")
      local colorCode = infoCardMgr:GetLabelGroupColorCode(label.label_group)
      typeCtrl:setSelectedPage("default")
      if "string" == type(colorCode) and typeCtrl:hasPage(colorCode) then
        typeCtrl:setSelectedPage(colorCode)
      end
      title:setText(label.label)
      showCnt = showCnt + 1
    end
  end
  if 0 < showCnt then
    local scroll = self.widgets.wholeInfoCompLabelList:getScrollPane()
    scroll:setPosY(0, false)
    self.widgets.wholeInfoCompLabelList:setBoundsChangedFlag()
    self.widgets.wholeInfoCompLabelList:ensureBoundsCorrect()
    local size = scroll:getContentSize()
    self.widgets.wholeInfoCompLabelList:setHeight(size.height)
    local percY = scroll:getPercY()
    if percY < 0.9999 then
      scroll:setPercY(1, false)
      local posy = scroll:getPosY()
      self.widgets.wholeInfoCompLabelList:setHeight(size.height + posy)
    end
  else
    self.widgets.wholeInfoCompLabelList:setVisible(false)
    self.widgets.wholeInfoCompLabelList:setHeight(0)
  end
end

function PlayerInfoCardView:SetRoleDesc(desc)
  if desc and desc ~= "" then
    self.widgets.wholeInfoCompDescRichText:setVisible(true)
    self.widgets.simpleInfoCompDescRichText:setVisible(true)
    self.widgets.wholeInfoCompDescRichText:setText(desc)
    self.widgets.simpleInfoCompDescRichText:setText(desc)
  else
    self.widgets.wholeInfoCompDescRichText:setVisible(false)
    self.widgets.simpleInfoCompDescRichText:setVisible(false)
    self.widgets.wholeInfoCompDescRichText:setText("")
    self.widgets.simpleInfoCompDescRichText:setText("")
  end
end

function PlayerInfoCardView:SetFuncBtns(funcBtnTypes, uin)
  for key, funcBtn in pairs(self.funcBtns) do
    funcBtn:setVisible(false)
    self:SetFuncBtnTouchable(funcBtn, true)
    self:SetFuncBtnGreyed(funcBtn, false)
  end
  local showCnt = 0
  for index, funcBtnType in ipairs(funcBtnTypes) do
    if self.funcBtns[funcBtnType] then
      self.funcBtns[funcBtnType]:setVisible(true)
      self:CheckFuncBtnShowState(funcBtnType, uin)
      showCnt = showCnt + 1
    end
  end
  local showedFuncBtnTypes = {}
  if showCnt == 0 then
    self.widgets.funcBtnsComp:setHeight(0)
    self.widgets.funcBtnsComp:setVisible(false)
  else
    local width = self.widgets.funcBtnsComp:getWidth()
    local topSeq = 10
    local lineSeq = 9
    local bottomSeq = 6
    local columnCnt = showCnt <= 4 and 4 or 3
    local firstX = 0
    local seqX = 0
    local curCnt = 0
    local curY = topSeq - lineSeq
    local lineH = 0
    for index, funcBtnType in ipairs(funcBtnTypes) do
      if self.funcBtns[funcBtnType] and self.funcBtns[funcBtnType]:isVisible() then
        table.insert(showedFuncBtnTypes, funcBtnType)
        local btnW = self.funcBtns[funcBtnType]:getWidth()
        if curCnt % columnCnt == 0 then
          curY = curY + lineSeq + lineH
          local newLineColumn = math.min(curCnt + columnCnt, showCnt) - curCnt
          firstX = (width - btnW * newLineColumn) / (newLineColumn + 1)
          seqX = firstX + btnW
          if newLineColumn == 2 then
            seqX = seqX * 0.8
            firstX = firstX + seqX * 0.1
          elseif seqX - btnW < 17 then
            seqX = btnW + 17
            firstX = (width - (seqX * newLineColumn - 17)) / 2
          end
        end
        lineH = math.max(lineH, self.funcBtns[funcBtnType]:getHeight())
        local x = firstX + seqX * (curCnt % columnCnt)
        self.funcBtns[funcBtnType]:setX(x)
        self.funcBtns[funcBtnType]:setY(curY)
        curCnt = curCnt + 1
      end
    end
    self.widgets.funcBtnsComp:setHeight(curY + bottomSeq + lineH)
  end
  self.widgets.funcBtnsComp:setBoundsChangedFlag()
  self.widgets.funcBtnsComp:ensureBoundsCorrect()
  return showedFuncBtnTypes
end

function PlayerInfoCardView:CheckFuncBtnShowState(funcBtnType, uin)
  if tolua.isnull(self.root) then
    return
  end
  local funcBtnObj = self.funcBtns[funcBtnType]
  if not tolua.isnull(funcBtnObj) and funcBtnObj:isVisible() then
    local showStateFunc = self.funcBtnShowState[funcBtnType]
    if "function" == type(showStateFunc) then
      return showStateFunc(self, funcBtnObj, uin)
    end
  end
  return false
end

function PlayerInfoCardView:CheckState_FuncBtn_SwitchTop(switchTopBtnObj, uin)
  local ctrl = switchTopBtnObj:getController("opSwitchTopCtrl")
  if ctrl then
    local curPage = ctrl:getSelectedPage()
    local isSticked = GetInst("PlayerInfoCardMgr"):IsFriendSticked(uin)
    if isSticked then
      ctrl:setSelectedPage("cancel")
    else
      ctrl:setSelectedPage("top")
    end
    return curPage == ctrl:getSelectedPage()
  end
  return false
end

function PlayerInfoCardView:CheckState_FuncBtn_FriendTrack(trackBtnObj, uin)
  local trackState, confirmStep, ingameExdata = FriendTraceMgr:GetFridTrackState(uin)
  local ctrl = trackBtnObj:getController("opTrackCtrl")
  local curPage = ctrl:getSelectedPage()
  if trackState == FriendTraceMgr.define.trackType.Direct then
    ctrl:setSelectedPage("track")
    self:SetFuncBtnTouchable(trackBtnObj, true)
    local btnTraceState = FriendMgr:CheckBtnTraceStateCondition(ingameExdata)
    if btnTraceState == FriendMgr.define.defineBtnTraceStateType.normal then
      self:SetFuncBtnGreyed(trackBtnObj, false)
    else
      self:SetFuncBtnGreyed(trackBtnObj, true)
    end
  elseif trackState == FriendTraceMgr.define.trackType.Confirm then
    self:SetFuncBtnTouchable(trackBtnObj, true)
    local btnTraceState = FriendMgr:CheckBtnTraceStateCondition(ingameExdata)
    if btnTraceState == FriendMgr.define.defineBtnTraceStateType.normal then
      self:SetFuncBtnGreyed(trackBtnObj, false)
    else
      self:SetFuncBtnGreyed(trackBtnObj, true)
    end
    if confirmStep == FriendTraceMgr.define.traceConfirmStep.Allow then
      ctrl:setSelectedPage("track")
    elseif confirmStep == FriendTraceMgr.define.traceConfirmStep.Reject then
      ctrl:setSelectedPage("rejected")
      self:SetFuncBtnGreyed(trackBtnObj, true)
    elseif confirmStep == FriendTraceMgr.define.traceConfirmStep.Req then
      ctrl:setSelectedPage("progressing")
      self:SetFuncBtnTouchable(trackBtnObj, false)
      self:SetFuncBtnGreyed(trackBtnObj, true)
    else
      ctrl:setSelectedPage("apply")
    end
  else
    ctrl:setSelectedPage("track")
    self:SetFuncBtnGreyed(trackBtnObj, true)
  end
  return curPage == ctrl:getSelectedPage()
end

function PlayerInfoCardView:CheckState_FuncBtn_NearbyTrack(trackBtnObj, uin)
  if IsMyFriend(uin) then
    return self:CheckState_FuncBtn_FriendTrack(trackBtnObj, uin)
  else
  end
end

function PlayerInfoCardView:CheckState_FuncBtn_TeamInvite(teamInviteBtnObj, uin)
  local leftTime = FriendMgr:GetFriendInviteCountDownTimeByUin(uin) or 0
  if 0 < leftTime then
    teamInviteBtnObj:getController("cst"):setSelectedPage("wait")
    teamInviteBtnObj:getChild("timeTitle"):setText(tostring(leftTime))
  else
    teamInviteBtnObj:getController("cst"):setSelectedPage("nor")
  end
end

function PlayerInfoCardView:CheckState_FuncBtn_Focus(focusBtnObj, uin)
  local c1 = focusBtnObj:getController("c1")
  local bCanFollow = CanFollowPlayer(uin)
  if bCanFollow then
    c1:setSelectedIndex(0)
  elseif GetFlowingPlayerData(uin) then
    c1:setSelectedIndex(1)
  end
end

function PlayerInfoCardView:SetFuncBtnTouchable(btnObj, value)
  btnObj:setTouchable(value and true or false)
end

function PlayerInfoCardView:SetFuncBtnGreyed(btnObj, value)
  local children = btnObj:getChildren()
  for index, child in ipairs(children) do
    if child.setGrayed then
      if value then
        child:setGrayed(true)
      else
        child:setGrayed(false)
      end
    end
  end
end

function PlayerInfoCardView:IsFuncBtnTouchable(btnObj, checkVisiable)
  if not tolua.isnull(btnObj) then
    if checkVisiable and not btnObj:isVisible() then
      return false
    end
    return btnObj:isTouchable()
  end
  return false
end

function PlayerInfoCardView:IsFuncBtnTouchableByType(funcBtnType, checkVisiable)
  return IsFuncBtnTouchable(self.funcBtns[funcBtnType], checkVisiable)
end

function PlayerInfoCardView:SetExBtns(exBtnTypes)
  for key, exBtn in pairs(self.exBtns) do
    exBtn:setVisible(false)
  end
  local showCnt = 0
  local showedBtnTyps = {}
  for index, exBtnType in ipairs(exBtnTypes) do
    if self.exBtns[exBtnType] then
      self.exBtns[exBtnType]:setVisible(true)
      showCnt = showCnt + 1
      table.insert(showedBtnTyps, exBtnType)
    end
  end
  return showedBtnTyps
end

function PlayerInfoCardView:SetAchieve(achieveData)
  self.widgets.wholeInfoCompAchievementIcon:setVisible(false)
  if "table" == type(achieveData) and achieveData.id and achieveData.level then
    UIAchievementMgr.t_data:InitAchieveResources()
    local icon_Res = UIAchievementMgr:GetIconResources(achieveData.id)
    local frame_Res = UIAchievementMgr:GetFrameResources(achieveData.level)
    local achieveIcon = self.widgets.wholeInfoCompAchievementIcon:getChild("iconLoader")
    local achieveFrame = self.widgets.wholeInfoCompAchievementIcon:getChild("frameLoader")
    achieveIcon:setIcon("")
    achieveFrame:setIcon("")
    if icon_Res then
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/IconSourceAchievement"
      })
      achieveIcon:setIcon("ui://IconSourceAchievement/" + icon_Res.icon_name)
      self.widgets.wholeInfoCompAchievementIcon:setVisible(true)
    end
    if frame_Res then
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/IconSourceAchievement"
      })
      achieveFrame:setIcon("ui://IconSourceAchievement/" + frame_Res)
      self.widgets.wholeInfoCompAchievementIcon:setVisible(true)
    end
  end
end

function PlayerInfoCardView:SetExpert(expert)
  self.widgets.wholeInfoCompExpertIconLoader:setVisible(false)
  if "table" == type(expert) then
    local stat = expert.stat or 0
    local level = expert.level or 0
    if stat == 2 then
      local index = level + 1
      local uvName = "cwjsj_huizhang0" .. index
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/IconSourceExpert"
      })
      self.widgets.wholeInfoCompExpertIconLoader:setIcon("ui://IconSourceExpert/" + uvName)
      self.widgets.wholeInfoCompExpertIconLoader:setVisible(true)
    end
  end
end

function PlayerInfoCardView:SetBattlePass(level)
  self.widgets.wholeInfoCompBattlePassIconLoader:setVisible(false)
  self.widgets.wholeInfoCompBattlePassIconLoader:setTouchable(false)
  if "number" == type(level) and 0 < level then
    local levelCfg = GetInst("NewBattlePassConfig"):GetLevelCfgByLevel(level)
    if levelCfg then
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/BattlePass"
      })
      local name = levelCfg.Icon or "level_1"
      self.widgets.wholeInfoCompBattlePassIconLoader:setURL(string.format("ui://BattlePass/%s", name .. "s"))
      self.widgets.wholeInfoCompBattlePassIconLoader:setVisible(true)
      self.widgets.wholeInfoCompBattlePassIconLoader:setTouchable(true)
    end
  end
end
