local PlayerInfoCardAutoGen = ClassEx("PlayerInfoCardAutoGen", ClassList.MiniUICommonNodeClass)
local PlayerInfoCardCtrl, PlayerInfoCardModel, PlayerInfoCardView = GetInst("MiniUIManager"):GetMVC("PlayerInfoCardAutoGen")

function PlayerInfoCardAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("PlayerInfoCardAutoGen", {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl:GetHandleControllers()
    self.ctrl:RegisterUIEvents()
    self.ctrl:Start()
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
  self.firstInit = 0
end

function PlayerInfoCardAutoGen:onShow()
  self.ctrl:Refresh()
end

function PlayerInfoCardAutoGen:onHide()
  self.ctrl:Reset()
end

function PlayerInfoCardAutoGen:onRemove()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function PlayerInfoCardCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self:GetView().widgets.sizeGroup, UIEventType_SizeChange, function(obj, context)
    if self.SizeGroupSizeChange then
      self:SizeGroupSizeChange(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self:GetView().widgets.wholeInfoCompBtnHead, UIEventType_Click, function(obj, context)
    if self.wholeInfoCompBtnHead then
      self:wholeInfoCompBtnHead(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self:GetView().widgets.wholeInfoCompLabelList, UIEventType_ClickItem, function(obj, context)
    if self.WholeInfoCompLabelListClickItem then
      self:WholeInfoCompLabelListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self:GetView().widgets.wholeInfoCompLabelList, "GList.itemRenderer", function(comp, idx, obj)
    if self.WholeInfoCompLabelListItemRenderer then
      self:WholeInfoCompLabelListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self:GetView().widgets.exBtnDelFrid, UIEventType_Click, function(obj, context)
    if self.ExBtnDelFridClick then
      self:ExBtnDelFridClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self:GetView().widgets.exBtnReport, UIEventType_Click, function(obj, context)
    if self.ExBtnReportClick then
      self:ExBtnReportClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self:GetView().widgets.funcBtnPlayerCenter, UIEventType_Click, function(obj, context)
    if self.FuncBtnPlayerCenterClick then
      self:FuncBtnPlayerCenterClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self:GetView().widgets.funcBtnTrack, UIEventType_Click, function(obj, context)
    if self.FuncBtnTrackClick then
      self:FuncBtnTrackClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self:GetView().widgets.funcBtnSwitchTop, UIEventType_Click, function(obj, context)
    if self.FuncBtnSwitchTopClick then
      self:FuncBtnSwitchTopClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self:GetView().widgets.funcBtnRemark, UIEventType_Click, function(obj, context)
    if self.FuncBtnRemarkClick then
      self:FuncBtnRemarkClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self:GetView().widgets.funcBtnAddFriend, UIEventType_Click, function(obj, context)
    if self.FuncBtnAddFriendClick then
      self:FuncBtnAddFriendClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self:GetView().widgets.funcBtnPrivateChat, UIEventType_Click, function(obj, context)
    if self.FuncBtnPrivateChatClick then
      self:FuncBtnPrivateChatClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self:GetView().widgets.funcBtnTeamTransLeader, UIEventType_Click, function(obj, context)
    if self.FuncBtnTeamTransLeader then
      self:FuncBtnTeamTransLeader(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self:GetView().widgets.funcBtnTeamKickMember, UIEventType_Click, function(obj, context)
    if self.FuncBtnTeamKickMember then
      self:FuncBtnTeamKickMember(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self:GetView().widgets.funcBtnSendGift, UIEventType_Click, function(obj, context)
    if self.FuncBtnSendGift then
      self:FuncBtnSendGift(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self:GetView().widgets.funcBtnTeamInvite, UIEventType_Click, function(obj, context)
    if self.FuncBtnTeamInvite then
      self:FuncBtnTeamInvite(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self:GetView().widgets.funcBtnFocus, UIEventType_Click, function(obj, context)
    if self.FuncBtnFocus then
      self:FuncBtnFocus(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self:GetView().root, UIEventType_Click, function(obj, context)
    if self.RootOnClick then
      self:RootOnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self:GetView().root, UIEventType_MouseWheel, function(obj, context)
    context:stopPropagation()
    context:preventDefault()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self:GetView().widgets.cardBaseObj, UIEventType_Click, function(obj, context)
    context:stopPropagation()
    context:preventDefault()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self:GetView().widgets.wholeInfoCompBattlePassIconLoader, UIEventType_Click, function(obj, context)
    if self.BattlePassIconLoaderOnClick then
      self:BattlePassIconLoaderOnClick(obj, context)
    end
  end)
end

function PlayerInfoCardCtrl:GetHandleControllers()
  local controllers = {}
  local widgets = self:GetView().widgets
  controllers.showMode = widgets.cardBaseObj:getController("showModeCtrl")
  controllers.showArrow = widgets.cardBaseObj:getController("showArrowCtrl")
  controllers.wholeGender = widgets.wholeInfoComp:getController("genderCtrl")
  controllers.wholeGenderAble = widgets.wholeInfoComp:getController("genderAbleCtrl")
  self.controllers = controllers
  self:GetView().controllers = controllers
end
