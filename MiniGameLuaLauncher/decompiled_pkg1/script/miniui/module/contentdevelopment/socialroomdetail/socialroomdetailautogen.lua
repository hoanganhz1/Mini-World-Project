local SocialRoomDetailAutoGen = Class("SocialRoomDetailAutoGen", ClassList.MiniUICommonNodeClass)
local SocialRoomDetailCtrl, SocialRoomDetailModel, SocialRoomDetailView = GetInst("MiniUIManager"):GetMVC("SocialRoomDetailAutoGen")

function SocialRoomDetailAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("SocialRoomDetailAutoGen", {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl:GetHandleControllers()
    self.ctrl:RegisterUIEvents()
    if self.rootNode and param and tonumber(param.sortingOrder) then
      self.rootNode:setSortingOrder(tonumber(param.sortingOrder))
    end
    self.ctrl:Start()
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
  self.firstInit = 0
end

function SocialRoomDetailAutoGen:onShow()
  self.ctrl:Refresh()
end

function SocialRoomDetailAutoGen:onHide()
  setCanShowTips_PC(true)
  self.ctrl:Reset()
end

function SocialRoomDetailAutoGen:onRemove()
  setCanShowTips_PC(true)
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function SocialRoomDetailCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.root, UIEventType_Click, function(obj, context)
    self:CloseSelf()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.switchBtn, UIEventType_Click, function(obj, context)
    if self.SwitchBtnClick then
      self:SwitchBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.playerList, UIEventType_ClickItem, function(obj, context)
    if self.PlayerListClickItem then
      self:PlayerListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.detialView, UIEventType_Click, function(obj, context)
    context:stopPropagation()
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.playerList, "GList.itemRenderer", function(comp, idx, obj)
    if self.PlayerListItemRenderer then
      self:PlayerListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.controllers.detialFirstOpTab, UIEventType_Changed, function(obj, context)
    if self.OpTabControllerChanged then
      self:OpTabControllerChanged(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.tabMember, UIEventType_Click, function(obj, context)
    if self.TabMemberClick then
      self:TabMemberClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.tabTeam, UIEventType_Click, function(obj, context)
    if self.TabTeamClick then
      self:TabTeamClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.setTouchObj, UIEventType_Click, function(obj, context)
    if self.SetTouchObjClick then
      self:SetTouchObjClick(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.teamList, "GList.itemRenderer", function(comp, idx, obj)
    if self.TeamListItemRenderer then
      self:TeamListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.switchWidgets.friendSocialList, "GList.itemRenderer", function(comp, idx, obj)
    if self.FriendSocialListItemRenderer then
      self:FriendSocialListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.switchWidgets.recommendSocialList, "GList.itemRenderer", function(comp, idx, obj)
    if self.RecommendSocialListItemRenderer then
      self:RecommendSocialListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.switchWidgets.intraCitySocialList, "GList.itemRenderer", function(comp, idx, obj)
    if self.IntraCitySocialListItemRenderer then
      self:IntraCitySocialListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.switchWidgets.backBtn, UIEventType_Click, function(obj, context)
    if self.SwitchCompBackClick then
      self:SwitchCompBackClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.switchWidgets.otherSwitchRecommendBtn, UIEventType_Click, function(obj, context)
    if self.SwitchCompRecommendClick then
      self:SwitchCompRecommendClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.switchWidgets.otherSwitchIntraCityBtn, UIEventType_Click, function(obj, context)
    if self.SwitchCompIntraCityClick then
      self:SwitchCompIntraCityClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.switchWidgets.otherSwitchRandomBtn, UIEventType_Click, function(obj, context)
    if self.SwitchCompRandomClick then
      self:SwitchCompRandomClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.setWidgets.backBtn, UIEventType_Click, function(obj, context)
    if self.SetCompBackClick then
      self:SetCompBackClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.setWidgets.bubbleOpenBtn, UIEventType_Click, function(obj, context)
    if self.SetCompBubbleOpenClick then
      self:SetCompBubbleOpenClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.setWidgets.bubbleCloseBtn1, UIEventType_Click, function(obj, context)
    if self.SetCompBubbleClose1Click then
      self:SetCompBubbleClose1Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.setWidgets.bubbleCloseBtn2, UIEventType_Click, function(obj, context)
    if self.SetCompBubbleClose2Click then
      self:SetCompBubbleClose2Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.setWidgets.bubbleCloseBtn3, UIEventType_Click, function(obj, context)
    if self.SetCompBubbleClose3Click then
      self:SetCompBubbleClose3Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.setWidgets.straTeamIviteOpenBtn, UIEventType_Click, function(obj, context)
    if self.SetCompStraTeamIviteOpenClick then
      self:SetCompStraTeamIviteOpenClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.setWidgets.straTeamIviteCloseBtn, UIEventType_Click, function(obj, context)
    if self.SetCompStraTeamIviteCloseClick then
      self:SetCompStraTeamIviteCloseClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.setWidgets.miniChatPosLockBtn, UIEventType_Click, function(obj, context)
    if self.SetCompMiniChatPosLockClick then
      self:SetCompMiniChatPosLockClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.setWidgets.miniChatPosFreeBtn, UIEventType_Click, function(obj, context)
    if self.SetCompMiniChatPosFreeClick then
      self:SetCompMiniChatPosFreeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.setWidgets.locUploadOpenBtn, UIEventType_Click, function(obj, context)
    if self.SetCompLocUploadOpenClick then
      self:SetCompLocUploadOpenClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.setWidgets.locUploadCloseBtn, UIEventType_Click, function(obj, context)
    if self.SetCompLocUploadCloseClick then
      self:SetCompLocUploadCloseClick(obj, context)
    end
  end)
end

function SocialRoomDetailView:GetHandleNodes()
  self.widgets = {}
  self.widgets.edgeObj = self.root:getChild("m2_edgeObj")
  self.widgets.detialView = self.root:getChild("m2_detialView")
  self.widgets.detialFirstComp = self.widgets.detialView:getChild("m2_firstComp")
  self.widgets.switchTitle = self.widgets.detialFirstComp:getChild("m2_switchTitle")
  self.widgets.switchBtn = self.widgets.detialFirstComp:getChild("m2_switchBtn")
  self.widgets.playerList = self.widgets.detialFirstComp:getChild("m2_playerList")
  self.widgets.hallDesc = self.widgets.detialFirstComp:getChild("m2_hallDesc")
  self.widgets.teamsComp = self.widgets.detialFirstComp:getChild("m2_teamsComp")
  self.widgets.teamList = self.widgets.teamsComp:getChild("m2_teamList")
  self.widgets.tabMember = self.widgets.detialFirstComp:getChild("m2_tabMember")
  self.widgets.tabTeam = self.widgets.detialFirstComp:getChild("m2_tabTeam")
  self.widgets.setTouchObj = self.widgets.detialFirstComp:getChild("m2_setTouchObj")
  self.widgets.switchBtnGuide = self.widgets.detialFirstComp:getChild("m2_switchBtnGuide")
  self.widgets.switchBtnGuide:setVisible(false)
  self.widgets.switchDetailComp = self.widgets.detialView:getChild("m2_switchComp")
  self.widgets.switchWidgets = {}
  self.widgets.switchWidgets.title = self.widgets.switchDetailComp:getChild("m2_title")
  self.widgets.switchWidgets.backBtn = self.widgets.switchDetailComp:getChild("m2_backBtn")
  self.widgets.switchWidgets.friendSocialList = self.widgets.switchDetailComp:getChild("m2_friendSocialList")
  self.widgets.switchWidgets.otherSwitchComp = self.widgets.switchDetailComp:getChild("m2_otherSwitchComp")
  self.widgets.switchWidgets.otherSwitchRecommendBtn = self.widgets.switchDetailComp:getChildByPath("m2_otherSwitchComp.m2_recommend")
  self.widgets.switchWidgets.otherSwitchIntraCityBtn = self.widgets.switchDetailComp:getChildByPath("m2_otherSwitchComp.m2_intraCity")
  self.widgets.switchWidgets.otherSwitchRandomBtn = self.widgets.switchDetailComp:getChildByPath("m2_otherSwitchComp.m2_random")
  self.widgets.switchWidgets.recommendSocialList = self.widgets.switchDetailComp:getChild("m2_recommendSocialList")
  self.widgets.switchWidgets.intraCitySocialList = self.widgets.switchDetailComp:getChild("m2_intraCitySocialList")
  self.widgets.setDetailComp = self.widgets.detialView:getChild("m2_setComp")
  self.widgets.setWidgets = {}
  self.widgets.setWidgets.backBtn = self.widgets.setDetailComp:getChild("m2_backBtn")
  self.widgets.setWidgets.bubbleOpenBtn = self.widgets.setDetailComp:getChild("m2_bubbleOpenBtn")
  self.widgets.setWidgets.bubbleCloseBtn1 = self.widgets.setDetailComp:getChild("m2_bubbleCloseBtn1")
  self.widgets.setWidgets.bubbleCloseBtn2 = self.widgets.setDetailComp:getChild("m2_bubbleCloseBtn2")
  self.widgets.setWidgets.bubbleCloseBtn3 = self.widgets.setDetailComp:getChild("m2_bubbleCloseBtn3")
  self.widgets.setWidgets.straTeamIviteOpenBtn = self.widgets.setDetailComp:getChild("m2_straTeamIviteOpenBtn")
  self.widgets.setWidgets.straTeamIviteCloseBtn = self.widgets.setDetailComp:getChild("m2_straTeamIviteCloseBtn")
  self.widgets.setWidgets.miniChatPosLockBtn = self.widgets.setDetailComp:getChild("m2_miniChatPosLockBtn")
  self.widgets.setWidgets.miniChatPosFreeBtn = self.widgets.setDetailComp:getChild("m2_miniChatPosFreeBtn")
  self.widgets.setWidgets.locUploadOpenBtn = self.widgets.setDetailComp:getChild("m2_locUploadOpenBtn")
  self.widgets.setWidgets.locUploadCloseBtn = self.widgets.setDetailComp:getChild("m2_locUploadCloseBtn")
end

function SocialRoomDetailCtrl:GetHandleControllers()
  local controllers = {}
  local controllerPages = {}
  controllers.wifiSt = self.view.root:getController("c_wifiSt")
  controllers.detialPage = self.view.widgets.detialView:getController("c_page")
  controllers.detialFirstOpTab = self.view.widgets.detialFirstComp:getController("c_opTab")
  controllerPages.detialFirstOpTab = {member = "member", team = "team"}
  controllers.detialFirstHasTeam = self.view.widgets.teamsComp:getController("c_hasTeam")
  controllerPages.detialFirstHasTeam = {has = "has", none = "none"}
  controllers.detialSwitchShowType = self.view.widgets.switchDetailComp:getController("c_showType")
  controllerPages.detialSwitchShowType = {
    first = "first",
    recommend = "recommend",
    intraCity = "intraCity"
  }
  controllers.detialSwitchLoading = self.view.widgets.switchDetailComp:getController("c_loading")
  controllerPages.detialSwitchLoading = {working = "working", ended = "end"}
  controllers.detialSwitchHasData = self.view.widgets.switchDetailComp:getController("c_hasData")
  controllerPages.detialSwitchHasData = {has = "has", none = "none"}
  controllers.detialSetBubble = self.view.widgets.setDetailComp:getController("c_bubbleSw")
  controllerPages.detialSetBubble = {
    open = "open",
    close1 = "close1",
    close2 = "close2",
    close3 = "close3"
  }
  controllers.detialSetStrangeTeamInvite = self.view.widgets.setDetailComp:getController("c_strangeTeamInviteSw")
  controllerPages.detialSetStrangeTeamInvite = {open = "open", close = "close"}
  controllers.detialSetMiniChatPosLock = self.view.widgets.setDetailComp:getController("c_miniChatPosLockSw")
  controllerPages.detialSetMiniChatPosLock = {lock = "lock", unlock = "unlock"}
  controllers.detialSetLocUpload = self.view.widgets.setDetailComp:getController("c_locUploadSw")
  controllerPages.detialSetLocUpload = {open = "open", close = "close"}
  self.controllers = controllers
  self.controllerPages = controllerPages
  self.view.controllers = controllers
  self.view.controllerPages = controllerPages
end
