local actionExpressionCtrl = Class("actionExpressionCtrl", ClassList.UIBaseCtrl)

function actionExpressionCtrl:Create(param)
  return ClassList.actionExpressionCtrl.new(param)
end

function actionExpressionCtrl:Init(param)
  self.super:Init(param)
end

function actionExpressionCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self:RegisterEvents()
end

function actionExpressionCtrl:RegisterEvents()
  self:UnregisterEvents()
  local eventsTab = {
    {
      name = "actionExpression_updataActionBarData",
      callback = cc.handler(self, self.updataActionBarData)
    },
    {
      name = "actionExpression_ShowInviteCoolingTime",
      callback = cc.handler(self, self.ShowInviteCoolingTime)
    },
    {
      name = "actionExpression_ShowActorInvite",
      callback = cc.handler(self, self.ShowActorInvite)
    },
    {
      name = "actionExpression_RefreshActorBeInvite",
      callback = cc.handler(self, self.RefreshActorBeInvite)
    },
    {
      name = "actionExpression_RefreshBeInviteTime",
      callback = cc.handler(self, self.RefreshBeInviteTime)
    },
    {
      name = "actionExpression_PhraseLibraryFrameShowPharse",
      callback = cc.handler(self, self.PhraseLibraryFrameShowPharse)
    },
    {
      name = "actionExpression_UpdataActorInviteData",
      callback = cc.handler(self, self.UpdataActorInviteData)
    },
    {
      name = "actionExpression_SetBuyAvatarGuideVisible",
      callback = cc.handler(self, self.SetBuyAvatarGuideVisible)
    }
  }
  self.eventHandlers = {}
  for _, eventInfo in pairs(eventsTab) do
    local eventName = eventInfo.name
    local callback = eventInfo.callback
    if not eventName or not callback then
      return
    end
    SandboxLua.eventDispatcher:CreateEvent(nil, eventName)
    local handler = SandboxLua.eventDispatcher:SubscribeEvent(nil, eventName, function(context)
      local param = context:GetParamData() or {}
      if not GetInst("MiniUIManager"):IsShown("actionExpression") then
        return
      end
      return callback(param)
    end)
    self.eventHandlers[eventName] = handler
  end
end

function actionExpressionCtrl:UnregisterEvents()
  for eventName, handler in pairs(self.eventHandlers or {}) do
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, eventName, handler)
  end
  self.eventHandlers = {}
end

function actionExpressionCtrl:Refresh()
  self.super:Refresh()
  setCanShowTips_PC(false)
  self.view:Refresh()
  self.view:RefreshCharacterAction()
end

function actionExpressionCtrl:Reset()
  self.super:Reset()
  setCanShowTips_PC(true)
  self:UnregisterEvents()
  self:CharacterActionFrame_OnHide()
  self:PhraseLibraryFrame_OnHide()
end

function actionExpressionCtrl:FGUIHandleEvent(eventName)
end

function actionExpressionCtrl:SendPhraseBtnClicked(curIndex)
  GetInst("actionExpressionManager"):SendPhrase(curIndex)
end

function actionExpressionCtrl:checkAndShowInviteList(actIndex)
  if GetInst("actionExpressionManager"):GetIsActorInviteBtnCoolingTime() then
    return
  end
  if not CurMainPlayer then
    return
  end
  CurMainPlayer:scanSkinActActorList()
  local playerNum = CurMainPlayer:getSkinActPlayerNum() or 0
  local actorInviteTable = GetInst("actionExpressionManager"):GetActorInviteTable()
  local ActionShortCutTable = GetInst("actionExpressionManager"):GetActionShortCutTable()
  for k in pairs(actorInviteTable) do
    actorInviteTable[k] = nil
  end
  for i = 1, playerNum do
    local targetUin = CurMainPlayer:getSkinActPlayerUinByIndex(i - 1)
    local actId = ActionShortCutTable[actIndex].ID
    if GetInst("actionExpressionManager"):CheckOtherSkinIdByActId(targetUin, actId) then
      local temArr = {}
      temArr.targetUin = targetUin
      temArr.actId = actId
      table.insert(actorInviteTable, temArr)
    end
  end
  if 0 < #actorInviteTable then
    self.view:ShowActorInvite(false)
  else
    self.view:PhraseLibraryFrameShowPharse(false)
    ShowGameTips(GetS(15283), 3)
  end
  standReportEvent(GetInst("actionExpressionManager"):getReportSceneID(), "MINI_QUICK_WORD", "interaction", "click", {
    standby1 = ActionShortCutTable[actIndex].ID
  })
end

function actionExpressionCtrl:ActionShortCutButton_OnClick(num)
  local MAX_ACTION_CUT_NUM = GetInst("actionExpressionManager"):GetMaxActionCutNum()
  for i = 1, MAX_ACTION_CUT_NUM do
    local icon_check = self.view.comp_characterAction:getChildByPath("btn_expressionShortcut" .. i .. ".icon_check")
    icon_check:setVisible(false)
  end
  local uin = CurMainPlayer and CurMainPlayer:getUin() or 0
  if getkv("user_action_transfer" .. uin) == nil then
    setkv("user_action_transfer" .. uin, 1)
  end
  local icon_redDot = self.view.comp_characterAction:getChildByPath("btn_expressionShortcut" .. num .. ".icon_redDot")
  icon_redDot:setVisible(false)
  local cur_icon_check = self.view.comp_characterAction:getChildByPath("btn_expressionShortcut" .. num .. ".icon_check")
  cur_icon_check:setVisible(true)
  local comp = self.view.comp_characterAction
  if comp then
    if self.schedulerKey then
      GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    end
    self.schedulerKey = GetInst("MiniUIScheduler"):regPrivate(comp, function()
      cur_icon_check:setVisible(false)
    end, 0.1, -1, nil, false)
  end
  if CurMainPlayer ~= nil then
    local ActionShortCutTable = GetInst("actionExpressionManager"):GetActionShortCutTable()
    if ActionShortCutTable[num].SkinID2 and 0 < ActionShortCutTable[num].SkinID2 then
      self:checkAndShowInviteList(num)
    else
      if ActionShortCutTable[num].ID == 25 then
        GetInst("actionExpressionManager"):CharacteractionPlayTransferAct(ActionShortCutTable[num])
      else
        CurMainPlayer:playAct(ActionShortCutTable[num].ID)
      end
      self.view:PhraseLibraryFrameShowPharse(false)
    end
    if CurWorld:isGameMakerRunMode() and ClientCurGame:getRuleOptionVal(9) == 3 then
      ShowGameTips(GetS(4897), 3)
    end
    if GetInst("actionExpressionManager"):GetBolReportSpecial() == false then
      NewBattlePassEventOnTrigger("playact", ActionShortCutTable[num].ID)
    end
    standReportEvent(GetInst("actionExpressionManager"):getReportSceneID(), "MINI_TOOL_BAR", "CharacterAction", "click", {
      standby1 = ActionShortCutTable[num].ID
    })
  end
  Homeland_StandReportSingleEvent("PHRASE", "ExpressionArea", "click", {})
end

function actionExpressionCtrl:updataActionBarData()
  self.view:updataActionBarData()
end

function actionExpressionCtrl:PhraseLibraryFrameFoldArrow_OnClick()
  self.view:PhraseLibraryFrameShowPharse(false)
  Homeland_StandReportSingleEvent("PHRASE", "ShortcutPhraseClose", "click", {})
end

function actionExpressionCtrl:PhraseLibraryFrameUnFold_OnClick()
  self.view:PhraseLibraryFrameShowPharse(true)
  Homeland_StandReportSingleEvent("PHRASE", "ShortcutPhraseClose", "click", {})
end

function actionExpressionCtrl:CharacterActionFrame_OnHide()
  if not CurMainPlayer then
    return
  end
  if CurMainPlayer:getCurToolID() == ITEM_COLORED_GUN or CurMainPlayer:getCurToolID() == ITEM_COLORED_EGG or CurMainPlayer:getCurToolID() == ITEM_COLORED_EGG_SMALL then
    getglobal("GunMagazine"):Show()
  end
  for i = 1, 7 do
    if CurMainPlayer:getCurToolID() == 14999 + i or CurMainPlayer:getCurToolID() == 12587 then
      getglobal("GunMagazine"):Show()
    end
  end
end

function actionExpressionCtrl:PhraseLibraryFrame_OnHide()
  if GetInst("actionExpressionManager"):GetIsPlayingactorInviteAni() then
    GetInst("actionExpressionManager"):OpenActorInviteTip()
  end
end

function actionExpressionCtrl:OnClose()
  GetInst("actionExpressionManager"):CloseActionExpression()
end

function actionExpressionCtrl:Btn_emptyClick()
  self:OnClose()
end

function actionExpressionCtrl:ActorInviteBtn_OnClick(index)
  local actorInviteTable = GetInst("actionExpressionManager"):GetActorInviteTable()
  local info = actorInviteTable[index]
  if info and CurMainPlayer and CurMainPlayer.sendActorInvite then
    standReportEvent(GetInst("actionExpressionManager"):getReportSceneID(), "MINI_INVITE_START", "InviteButton", "click")
    standReportEvent(GetInst("actionExpressionManager"):getReportSceneID(), "MINI_INVITE_START", "InviteButton", "invite")
    local canInvite = GetInst("actionExpressionManager"):checkActorInviteState(info)
    if not canInvite then
      standReportEvent(GetInst("actionExpressionManager"):getReportSceneID(), "MINI_INVITE_START", "InviteButton", "invite_failed")
      return
    end
    standReportEvent(GetInst("actionExpressionManager"):getReportSceneID(), "MINI_INVITE_START", "InviteButton", "invite_successed")
    CurMainPlayer:sendActorInvite(0, info.targetUin, info.actId)
    GetInst("actionExpressionManager"):SetIsActorInviteBtnCoolingTime(true)
    ShowGameTips(GetS(15284))
  else
    ShowGameTips(GetS(15283))
  end
  self:OnClose()
end

function actionExpressionCtrl:AcceptActorInviteBtn_OnClick(index)
  local beInviteTable = GetInst("actionExpressionManager"):GetBeInviteTable()
  local info = beInviteTable[index]
  if info and CurMainPlayer and CurMainPlayer.sendActorInvite then
    standReportEvent(GetInst("actionExpressionManager"):getReportSceneID(), "MINI_INVITE_RECEIVE", "Receive", "click")
    local canInvite = GetInst("actionExpressionManager"):checkActorInviteState(info)
    if not canInvite then
      return
    end
    CurMainPlayer:sendActorInvite(1, info.targetUin, info.actId)
    table.remove(beInviteTable, index)
    if #beInviteTable == 0 then
      GetInst("actionExpressionManager"):SetIsPlayingactorInviteAni(false)
    end
  else
    ShowGameTips(GetS(15285))
  end
  self:OnClose()
end

function actionExpressionCtrl:RefuseActorInviteBtn_OnClick(index)
  local beInviteTable = GetInst("actionExpressionManager"):GetBeInviteTable()
  local info = beInviteTable[index]
  if info and CurMainPlayer and CurMainPlayer.sendActorInvite then
    standReportEvent(GetInst("actionExpressionManager"):getReportSceneID(), "MINI_INVITE_RECEIVE", "Reject", "click")
    CurMainPlayer:sendActorInvite(2, info.targetUin, info.actId)
    if GetInst("actionExpressionManager"):GetIsRefuseCurPlayer() then
      local time = getServerTime()
      local uin = info.targetUin
      setkv("ActorInviteRefuseTime" .. uin, time)
    end
  else
    ShowGameTips(GetS(15285))
  end
  GetInst("actionExpressionManager"):removeActorInviteInfo(info)
end

function actionExpressionCtrl:ShowInviteCoolingTime()
  self.view:ShowInviteCoolingTime()
end

function actionExpressionCtrl:ShowActorInvite(param)
  self.view:ShowActorInvite(param.isBeInvite)
end

function actionExpressionCtrl:RefreshActorBeInvite()
  local comp_actorInvite = self.view.comp_phraseLibrary:getChild("comp_actorInvite")
  local comp_actorInviteRefuseTips = comp_actorInvite:getChild("comp_actorInviteRefuseTips")
  if comp_actorInvite:isVisible() and comp_actorInviteRefuseTips:isVisible() then
    self.view:ShowActorInvite(true)
  end
end

function actionExpressionCtrl:RefreshBeInviteTime(param)
  self.view:RefreshBeInviteTime(param.index)
end

function actionExpressionCtrl:PhraseLibraryFrameShowPharse(param)
  self.view:PhraseLibraryFrameShowPharse(param.bShow)
end

function actionExpressionCtrl:UpdataActorInviteData()
  self.view:UpdataActorInviteData()
end

function actionExpressionCtrl:GotoShopBtn_OnClick()
  GetInst("actionExpressionManager"):reportCharacteractionStandData("AvatarButton", "click")
  ShopJumpTabView(3)
end

function actionExpressionCtrl:SetBuyAvatarGuideVisible(param)
  if param.isVisible then
    self.view:ShowBuyAvatarGuide()
  else
    self.view:HideBuyAvatarGuide()
  end
end

function actionExpressionCtrl:ExpandActionBtn_OnClick()
  GetInst("actionExpressionManager"):reportCharacteractionStandData("EditCharacterAction", "click")
  self:OnClose()
  GetInst("actionExpressionManager"):OpenActionLibrary()
  Homeland_StandReportSingleEvent("PHRASE", "ExpressionSetting", "click", {})
  local isFirst = getkv("ExpressionButton_click") and 1 or 0
  standReportEvent(getReportSceneID(), "MINI_TOOL_BAR", "ExpressionButton", "click", {standby1 = isFirst})
  setkv("ExpressionButton_click", true)
end

return actionExpressionCtrl
