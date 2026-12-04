local actionExpressionView = Class("actionExpressionView", ClassList.UIBaseView)

function actionExpressionView:Create(param)
  return ClassList.actionExpressionView.new(param)
end

function actionExpressionView:Init(param)
  self.super:Init(param)
  self.root:SetFrameStrata(FS_BACKGROUND)
  self.root:SetFrameLevel(1020)
end

function actionExpressionView:InitView()
  if GetInst("actionExpressionManager"):isPC() then
    self.main = UIPackage:createObject("actionExpression", "actionExpression_pc")
  else
    self.main = UIPackage:createObject("actionExpression", "actionExpression_mobile")
  end
  self.root:addChild(self.main)
  self.root:makeFullScreen()
  self.main:makeFullScreen()
  self.comp_characterAction = self.main:getChild("comp_characterAction")
  self.comp_phraseLibrary = self.main:getChild("comp_phraseLibrary")
  self.list_invite = self.comp_phraseLibrary:getChildByPath("comp_actorInvite.list_invite")
end

function actionExpressionView:Refresh()
  if IsUGCEditing() and UGCModeMgr:GetGameType() == UGCGAMETYPE_BUILD then
    self.main:getController("c1"):setSelectedIndex(1)
  else
    self.main:getController("c1"):setSelectedIndex(0)
  end
  self:BindFoldBtnEvent()
  self:BindEmptyBtnEvent()
  self:BindExpandActioBtnEvent()
end

function actionExpressionView:BindFoldBtnEvent()
  local btn_foldArrowMask = self.comp_phraseLibrary:getChildByPath("comp_fold.btn_foldArrowMask")
  if btn_foldArrowMask.bindKey then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btn_foldArrowMask, btn_foldArrowMask.bindKey)
  end
  btn_foldArrowMask.bindKey = GetInst("MiniUIEventDispatcher"):addEventListener(btn_foldArrowMask, UIEventType_Click, function(obj, context)
    local ctrl = GetInst("MiniUIManager"):GetCtrl("actionExpression")
    if ctrl and ctrl.PhraseLibraryFrameUnFold_OnClick then
      ctrl:PhraseLibraryFrameUnFold_OnClick()
    end
  end)
  local btn_unFoldArrowMask = self.comp_phraseLibrary:getChildByPath("comp_unFold.btn_unFoldArrowMask")
  if btn_unFoldArrowMask.bindKey then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btn_unFoldArrowMask, btn_unFoldArrowMask.bindKey)
  end
  btn_unFoldArrowMask.bindKey = GetInst("MiniUIEventDispatcher"):addEventListener(btn_unFoldArrowMask, UIEventType_Click, function(obj, context)
    local ctrl = GetInst("MiniUIManager"):GetCtrl("actionExpression")
    if ctrl and ctrl.PhraseLibraryFrameFoldArrow_OnClick then
      ctrl:PhraseLibraryFrameFoldArrow_OnClick()
    end
  end)
end

function actionExpressionView:BindEmptyBtnEvent()
  local btn_fold_empty = self.comp_phraseLibrary:getChild("btn_fold_empty")
  self.btn_fold_empty = btn_fold_empty
  if btn_fold_empty.bindKey then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btn_fold_empty, btn_fold_empty.bindKey)
  end
  btn_fold_empty.bindKey = GetInst("MiniUIEventDispatcher"):addEventListener(btn_fold_empty, UIEventType_Click, function(obj, context)
    local ctrl = GetInst("MiniUIManager"):GetCtrl("actionExpression")
    if ctrl and ctrl.Btn_emptyClick then
      ctrl:Btn_emptyClick()
    end
  end)
  local btn_actorInvite_empty = self.comp_phraseLibrary:getChild("btn_actorInvite_empty")
  self.btn_actorInvite_empty = btn_actorInvite_empty
  if btn_actorInvite_empty.bindKey then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btn_actorInvite_empty, btn_actorInvite_empty.bindKey)
  end
  btn_actorInvite_empty.bindKey = GetInst("MiniUIEventDispatcher"):addEventListener(btn_actorInvite_empty, UIEventType_Click, function(obj, context)
    local ctrl = GetInst("MiniUIManager"):GetCtrl("actionExpression")
    if ctrl and ctrl.Btn_emptyClick then
      ctrl:Btn_emptyClick()
    end
  end)
end

function actionExpressionView:BindExpandActioBtnEvent()
  local btn_expandAction = self.comp_characterAction:getChild("btn_expandAction")
  if btn_expandAction.bindKey then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btn_expandAction, btn_expandAction.bindKey)
  end
  btn_expandAction.bindKey = GetInst("MiniUIEventDispatcher"):addEventListener(btn_expandAction, UIEventType_Click, function(obj, context)
    local ctrl = GetInst("MiniUIManager"):GetCtrl("actionExpression")
    if ctrl and ctrl.ExpandActionBtn_OnClick then
      ctrl:ExpandActionBtn_OnClick()
    end
  end)
end

function actionExpressionView:BindActionBtnEvent()
  local MAX_ACTION_CUT_NUM = GetInst("actionExpressionManager"):GetMaxActionCutNum()
  for i = 1, MAX_ACTION_CUT_NUM do
    local btn = self.comp_characterAction:getChildByPath("btn_expressionShortcut" .. i)
    if btn.bindKey then
      GetInst("MiniUIEventDispatcher"):removeEventListener(btn, btn.bindKey)
    end
    btn.bindKey = GetInst("MiniUIEventDispatcher"):addEventListener(btn, UIEventType_Click, function(obj, context)
      local ctrl = GetInst("MiniUIManager"):GetCtrl("actionExpression")
      if ctrl and ctrl.ActionShortCutButton_OnClick then
        ctrl:ActionShortCutButton_OnClick(i)
      end
    end)
  end
end

function actionExpressionView:updataActionBarData()
  local MAX_ACTION_CUT_NUM = GetInst("actionExpressionManager"):GetMaxActionCutNum()
  local ActionShortCutTable = GetInst("actionExpressionManager"):GetActionShortCutTable()
  for i = 1, MAX_ACTION_CUT_NUM do
    local icon = self.comp_characterAction:getChildByPath("btn_expressionShortcut" .. i .. ".ld_icon")
    icon:setIcon("ui/animact/" .. ActionShortCutTable[i].icon .. ".png")
  end
  self:BindActionBtnEvent()
  self:ShowInviteCoolingTime()
end

function actionExpressionView:showActionBarReddot()
  local MAX_ACTION_CUT_NUM = GetInst("actionExpressionManager"):GetMaxActionCutNum()
  local ActionShortCutTable = GetInst("actionExpressionManager"):GetActionShortCutTable()
  local isShow = false
  local skinID = 0
  if CurMainPlayer ~= nil and CurMainPlayer.getSkinID then
    skinID = GetMyInMapCurSkinId()
  end
  for i = 1, MAX_ACTION_CUT_NUM do
    local redDot = self.comp_characterAction:getChildByPath("btn_expressionShortcut" .. i .. ".icon_redDot")
    redDot:setVisible(false)
    if 0 < ActionShortCutTable[i].SkinID2 and skinID == ActionShortCutTable[i].SkinID then
      if not GetInst("actionExpressionManager"):AccountIsFirstTimeUseSkinInGame(skinID) then
        redDot:setVisible(true)
      end
      standReportEvent(GetInst("actionExpressionManager"):getReportSceneID(), "MINI_QUICK_WORD", "interaction", "view", {
        standby1 = ActionShortCutTable[i].ID
      })
    end
  end
  GetInst("actionExpressionManager"):AccountSetUnFirstTimeUseSkinInGame(skinID)
end

function actionExpressionView:displayActionBarHideViewUI()
  GetInst("actionExpressionManager"):reportCharacteractionStandData("EditCharacterAction", "view")
  if getglobal("PcGuideKeySightMode") then
    getglobal("PcGuideKeySightMode"):Hide()
  end
end

function actionExpressionView:ShowBuyAvatarGuide()
  local comp_unFold = self.comp_phraseLibrary:getChild("comp_unFold")
  comp_unFold:getController("c1"):setSelectedIndex(1)
  local btn_gotoShop = comp_unFold:getChildByPath("comp_characterTips.btn_gotoShop")
  if btn_gotoShop.bindKey then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btn_gotoShop, btn_gotoShop.bindKey)
  end
  btn_gotoShop.bindKey = GetInst("MiniUIEventDispatcher"):addEventListener(btn_gotoShop, UIEventType_Click, function(obj, context)
    local ctrl = GetInst("MiniUIManager"):GetCtrl("actionExpression")
    if ctrl and ctrl.GotoShopBtn_OnClick then
      ctrl:GotoShopBtn_OnClick()
    end
  end)
end

function actionExpressionView:HideBuyAvatarGuide()
  local comp_unFold = self.comp_phraseLibrary:getChild("comp_unFold")
  comp_unFold:getController("c1"):setSelectedIndex(0)
end

function actionExpressionView:RefreshCharacterAction()
  GetInst("actionExpressionManager"):UpdataActionLibraryTable()
  GetInst("actionExpressionManager"):loadActionBarData(true)
  self:updataActionBarData()
  self:showActionBarReddot()
  self:displayActionBarHideViewUI()
  local riddlesUI = GetInst("MiniUIManager"):GetUI("MiniUIRiddlesMain")
  if not riddlesUI then
    self.comp_phraseLibrary:setVisible(true)
    self:RefreshPhraseLibrary()
    if GetInst("actionExpressionManager"):CheckBuyAvatarGuide() then
      self:ShowBuyAvatarGuide()
    else
      self:HideBuyAvatarGuide()
    end
  end
  Homeland_StandReportSingleEvent("PHRASE", "-", "view", {})
  Homeland_StandReportSingleEvent("PHRASE", "ExpressionArea", "view", {})
  Homeland_StandReportSingleEvent("PHRASE", "ExpressionSetting", "view", {})
  Homeland_StandReportSingleEvent("PHRASE", "ShortcutPhraseClose", "view", {})
  standReportEvent(GetInst("actionExpressionManager"):getReportSceneID(), "MINI_QUICK_WORD", "-", "view")
  standReportEvent(GetInst("actionExpressionManager"):getReportSceneID(), "MINI_TOOL_BAR", "-", "view")
  standReportEvent(GetInst("actionExpressionManager"):getReportSceneID(), "MINI_TOOL_BAR", "ExpressionButton", "view")
  GetInst("actionExpressionManager"):CharacteractionStartScedelerTransfer()
  GetInst("actionExpressionManager"):reportCharacteractionStandData("CharacterAction", "view")
end

function actionExpressionView:findMoodIconPath(mood)
  local moodIconStr
  for k, v in pairs(g_ChatConfig.emojis) do
    if moodIconStr then
      break
    end
    for m, n in pairs(v) do
      if type(n) == "table" and n.code == mood then
        moodIconStr = "ui://ChatEmoji/emoticon/" .. string.sub(n.icon, 0, -5)
        break
      end
    end
  end
  return moodIconStr
end

function actionExpressionView:BindSendPhraseBtnEvent()
  local maxPhraseNum = GetInst("actionExpressionManager"):GetMaxPhraseNum()
  for i = 1, maxPhraseNum do
    local comp_unFold = self.comp_phraseLibrary:getChild("comp_unFold")
    local aPhraseItem = comp_unFold:getChild("btn_unFoldPanelItem" .. i)
    if aPhraseItem.bindKey then
      GetInst("MiniUIEventDispatcher"):removeEventListener(aPhraseItem, aPhraseItem.bindKey)
    end
    aPhraseItem.bindKey = GetInst("MiniUIEventDispatcher"):addEventListener(aPhraseItem, UIEventType_Click, function(obj, context)
      local ctrl = GetInst("MiniUIManager"):GetCtrl("actionExpression")
      if ctrl and ctrl.SendPhraseBtnClicked then
        ctrl:SendPhraseBtnClicked(i)
      end
    end)
  end
end

function actionExpressionView:PhraseLibraryFrameUnFold_OnShow()
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/ChatEmoji"
  })
  local maxPhraseNum = GetInst("actionExpressionManager"):GetMaxPhraseNum()
  local showTenPhrase = 15282
  local iconWidth = 50
  local iconHeight = 50
  local useClientStr, phlist = GetInst("actionExpressionManager"):PhraseLibraryFrameUnFold_UseClientStr()
  for i = 1, maxPhraseNum do
    local comp_unFold = self.comp_phraseLibrary:getChild("comp_unFold")
    local aPhraseItem = comp_unFold:getChild("btn_unFoldPanelItem" .. i)
    local text = ""
    if i == maxPhraseNum then
      text = GetS(showTenPhrase)
    elseif useClientStr then
      text = phlist[i]
    else
      text = GetS(phlist[i])
    end
    local pos = string.find(text, "#A")
    local nameText, nameIcon
    local content = ""
    if pos == nil then
      nameText = text
      nameIcon = nil
      content = nameText
    elseif pos == 1 then
      local length = 0
      string.gsub(text, "^#A[1-9].-[^%d]", function(str)
        length = #str
        nameIcon = str
      end)
      length = length - 1
      length = 5 < length and 5 or length
      nameIcon = string.sub(nameIcon, 1, length)
      nameText = string.sub(text, length + 1, -1)
      nameIcon = self:findMoodIconPath(nameIcon)
      content = string.format("<img src='%s' width=\"%d\" height=\"%d\"/>%s", nameIcon, iconWidth, iconHeight, nameText)
    else
      nameText = string.sub(text, 1, pos - 1)
      nameIcon = string.sub(text, pos, -1)
      nameIcon = self:findMoodIconPath(nameIcon)
      content = string.format("%s<img src='%s' width=\"%d\" height=\"%d\"/>", nameText, nameIcon, iconWidth, iconHeight)
    end
    local lbl_text = aPhraseItem:getChild("lbl_text")
    lbl_text:setText(content)
    if GetInst("actionExpressionManager"):isPC() then
      aPhraseItem:getChild("lbl_acckeyTips"):setVisible(true)
      local altIndex = i
      if altIndex == maxPhraseNum then
        altIndex = 0
      end
      aPhraseItem:getChild("lbl_acckeyTips"):setText("alt+" .. altIndex)
    else
      aPhraseItem:getChild("lbl_acckeyTips"):setVisible(false)
    end
  end
  Homeland_StandReportSingleEvent("PHRASE", "ShortcutPhraseShow", "view", {})
  self:BindSendPhraseBtnEvent()
end

function actionExpressionView:PhraseLibraryFrameShowPharse(bShow)
  local comp_unFold = self.comp_phraseLibrary:getChild("comp_unFold")
  local comp_fold = self.comp_phraseLibrary:getChild("comp_fold")
  local comp_actorInvite = self.comp_phraseLibrary:getChild("comp_actorInvite")
  if bShow then
    comp_unFold:setVisible(true)
    self:PhraseLibraryFrameUnFold_OnShow()
    comp_fold:setVisible(false)
    self.btn_fold_empty:setVisible(false)
  else
    comp_unFold:setVisible(false)
    comp_fold:setVisible(true)
    self.btn_fold_empty:setVisible(true)
  end
  comp_actorInvite:setVisible(false)
  self.btn_actorInvite_empty:setVisible(false)
end

function actionExpressionView:RefreshPhraseLibrary()
  self:PhraseLibraryFrameShowPharse(true)
end

function actionExpressionView:RefreshBeInviteTime(index)
  local beInviteTable = GetInst("actionExpressionManager"):GetBeInviteTable()
  local items = self.list_invite:getChildren()
  for i, v in ipairs(items or {}) do
    local cell = tolua.cast(v, "miniui.GButton")
    local customData = cell:getCustomData()
    if customData.idx == index then
      local acceptInviteBtn = cell:getChild("btn_acceptInvite")
      local refuseTime = acceptInviteBtn:getChild("lbl_acceptInviteBtnTime")
      if beInviteTable and beInviteTable[index] then
        refuseTime:setText(beInviteTable[index].lastTime - os.time() .. "s")
      end
      break
    end
  end
end

function actionExpressionView:ActorInviteList_ResetCellItemData(cell, info, index)
  local head = cell:getChild("ld_icon")
  local headFrame = cell:getChild("ld_frame")
  local nickName = cell:getChild("lbl_nickName")
  local playerUin = cell:getChild("lbl_playerUin")
  local actorIcon = cell:getChild("ld_actorIcon")
  local inviteBtn = cell:getChild("btn_invite")
  local refuseinviteBtn = cell:getChild("btn_refuseinvite")
  local acceptInviteBtn = cell:getChild("btn_acceptInvite")
  local refuseTime = acceptInviteBtn:getChild("lbl_acceptInviteBtnTime")
  local ActionShortCutTable = GetInst("actionExpressionManager"):GetActionShortCutTable()
  for index, value in ipairs(ActionShortCutTable) do
    if value.ID == info.actId then
      actorIcon:setIcon("ui/animact/icon" .. value.ActID .. ".png")
      break
    end
  end
  local isBeInvite = GetInst("actionExpressionManager"):GetIsBeInvite()
  if isBeInvite then
    inviteBtn:setVisible(false)
    refuseinviteBtn:setVisible(true)
    acceptInviteBtn:setVisible(true)
    refuseTime:setText(info.lastTime - os.time() .. "s")
  else
    inviteBtn:setVisible(true)
    refuseinviteBtn:setVisible(false)
    acceptInviteBtn:setVisible(false)
  end
  local briefInfos = GetInst("actionExpressionManager"):GetBriefInfos()
  for i, briefInfo in ipairs(briefInfos) do
    if briefInfo.uin == info.targetUin then
      local isHeadAvt = 0
      if briefInfo.customjson ~= nil and 0 < #briefInfo.customjson then
        isHeadAvt = tonumber(briefInfo.customjson)
      end
      HeadCtrl:SetPlayerHeadByUin(head, briefInfo.uin, briefInfo.model, briefInfo.accountSkinID, isHeadAvt)
      local frameFile = PEC_GetHeadFrameName(briefInfo.frameid)
      headFrame:setIcon(frameFile)
      local filteredName = DefMgr:filterString(briefInfo.nickname)
      nickName:setText(filteredName)
    end
  end
  playerUin:setText(GetS(359) .. info.targetUin)
  if inviteBtn.bindKey then
    GetInst("MiniUIEventDispatcher"):removeEventListener(inviteBtn, inviteBtn.bindKey)
  end
  inviteBtn.bindKey = GetInst("MiniUIEventDispatcher"):addEventListener(inviteBtn, UIEventType_Click, function(obj, context)
    local ctrl = GetInst("MiniUIManager"):GetCtrl("actionExpression")
    if ctrl and ctrl.ActorInviteBtn_OnClick then
      ctrl:ActorInviteBtn_OnClick(index)
    end
  end)
  if refuseinviteBtn.bindKey then
    GetInst("MiniUIEventDispatcher"):removeEventListener(refuseinviteBtn, refuseinviteBtn.bindKey)
  end
  refuseinviteBtn.bindKey = GetInst("MiniUIEventDispatcher"):addEventListener(refuseinviteBtn, UIEventType_Click, function(obj, context)
    local ctrl = GetInst("MiniUIManager"):GetCtrl("actionExpression")
    if ctrl and ctrl.RefuseActorInviteBtn_OnClick then
      ctrl:RefuseActorInviteBtn_OnClick(index)
    end
  end)
  if acceptInviteBtn.bindKey then
    GetInst("MiniUIEventDispatcher"):removeEventListener(acceptInviteBtn, acceptInviteBtn.bindKey)
  end
  acceptInviteBtn.bindKey = GetInst("MiniUIEventDispatcher"):addEventListener(acceptInviteBtn, UIEventType_Click, function(obj, context)
    local ctrl = GetInst("MiniUIManager"):GetCtrl("actionExpression")
    if ctrl and ctrl.AcceptActorInviteBtn_OnClick then
      ctrl:AcceptActorInviteBtn_OnClick(index)
    end
  end)
end

function actionExpressionView:UpdataActorInviteData()
  local comp_actorInvite = self.comp_phraseLibrary:getChild("comp_actorInvite")
  local control = comp_actorInvite:getController("c1")
  local isBeInvite = GetInst("actionExpressionManager"):GetIsBeInvite()
  local beInviteTable = GetInst("actionExpressionManager"):GetBeInviteTable()
  local actorInviteTable = GetInst("actionExpressionManager"):GetActorInviteTable()
  local len = isBeInvite and #beInviteTable or #actorInviteTable
  if 1 < len then
    control:setSelectedIndex(1)
  else
    control:setSelectedIndex(0)
  end
  local list = self.list_invite
  GetInst("MiniUIComponents"):clearCallback(list, "GList.itemRenderer")
  GetInst("MiniUIComponents"):setCallback(list, "GList.itemRenderer", function(comp, idx, obj)
    idx = idx + 1
    local cell = tolua.cast(obj, "miniui.GButton")
    cell:setCustomData({
      idx = tonumber(idx)
    })
    local info = isBeInvite and beInviteTable[idx] or actorInviteTable[idx]
    self:ActorInviteList_ResetCellItemData(cell, info, idx)
  end)
  list:setVirtual()
  list:setNumItems(len)
end

function actionExpressionView:ShowActorInvite(isInvite)
  GetInst("actionExpressionManager"):SetIsBeInvite(isInvite)
  local isBeInvite = GetInst("actionExpressionManager"):GetIsBeInvite()
  local comp_actorInvite = self.comp_phraseLibrary:getChild("comp_actorInvite")
  local comp_unFold = self.comp_phraseLibrary:getChild("comp_unFold")
  local comp_fold = self.comp_phraseLibrary:getChild("comp_fold")
  comp_actorInvite:setVisible(true)
  comp_unFold:setVisible(false)
  comp_fold:setVisible(false)
  self.btn_actorInvite_empty:setVisible(true)
  local num = ClientCurGame:getNumPlayerBriefInfo()
  local briefInfos = {}
  for i = 0, num - 1 do
    table.insert(briefInfos, ClientCurGame:getPlayerBriefInfo(i))
  end
  GetInst("actionExpressionManager"):SetBriefInfos(briefInfos)
  local inviteTitle = comp_actorInvite:getChild("lbl_actorInviteTitle")
  local inviteTitleShadow = comp_actorInvite:getChild("lbl_actorInviteTitleShadow")
  local comp_actorInviteRefuseTips = comp_actorInvite:getChild("comp_actorInviteRefuseTips")
  if isBeInvite then
    inviteTitle:setText(GetS(15292))
    inviteTitleShadow:setText(GetS(15292))
    comp_actorInviteRefuseTips:setVisible(true)
    local btn_actorInviteRefuseTipsCheck = comp_actorInviteRefuseTips:getChild("btn_actorInviteRefuseTipsCheck")
    btn_actorInviteRefuseTipsCheck:setSelected(GetInst("actionExpressionManager"):GetIsRefuseCurPlayer())
    if btn_actorInviteRefuseTipsCheck.bindKey then
      GetInst("MiniUIEventDispatcher"):removeEventListener(btn_actorInviteRefuseTipsCheck, btn_actorInviteRefuseTipsCheck.bindKey)
    end
    btn_actorInviteRefuseTipsCheck.bindKey = GetInst("MiniUIEventDispatcher"):addEventListener(btn_actorInviteRefuseTipsCheck, UIEventType_Click, function(obj, context)
      GetInst("actionExpressionManager"):SetIsRefuseCurPlayer(not GetInst("actionExpressionManager"):GetIsRefuseCurPlayer())
    end)
    standReportEvent(GetInst("actionExpressionManager"):getReportSceneID(), "MINI_INVITE_START", "-", "view")
    standReportEvent(GetInst("actionExpressionManager"):getReportSceneID(), "MINI_INVITE_START", "InviteButton", "view")
  else
    inviteTitle:setText(GetS(15293))
    inviteTitleShadow:setText(GetS(15293))
    comp_actorInviteRefuseTips:setVisible(false)
    standReportEvent(GetInst("actionExpressionManager"):getReportSceneID(), "MINI_INVITE_RECEIVE", "-", "view")
    standReportEvent(GetInst("actionExpressionManager"):getReportSceneID(), "MINI_INVITE_RECEIVE", "Receive", "view")
    standReportEvent(GetInst("actionExpressionManager"):getReportSceneID(), "MINI_INVITE_RECEIVE", "Reject", "view")
  end
  self:UpdataActorInviteData()
end

function actionExpressionView:ShowInviteCoolingTime()
  local MAX_ACTION_CUT_NUM = GetInst("actionExpressionManager"):GetMaxActionCutNum()
  local ActionShortCutTable = GetInst("actionExpressionManager"):GetActionShortCutTable()
  local barVal = GetInst("actionExpressionManager"):GetInviteCoolingTimeRate()
  for i = 1, MAX_ACTION_CUT_NUM do
    local btn_expressionShortcut = self.comp_characterAction:getChildByPath("btn_expressionShortcut" .. i)
    local bg_coolingBkg = btn_expressionShortcut:getChild("bg_coolingBkg")
    local bg_coolingTime = btn_expressionShortcut:getChild("bg_coolingTime")
    if ActionShortCutTable[i].SkinID2 and ActionShortCutTable[i].SkinID2 > 0 then
      bg_coolingBkg:setVisible(true)
      bg_coolingTime:setVisible(true)
      local width = bg_coolingBkg:getWidth()
      bg_coolingTime:setWidth(width * barVal)
      if barVal == 0 then
        bg_coolingBkg:setVisible(false)
        bg_coolingTime:setVisible(false)
      end
    end
  end
end

return actionExpressionView
