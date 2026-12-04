local TeamupFriendlistAutoGen = Class("TeamupFriendlistAutoGen", ClassList.MiniUICommonNodeClass)
local TeamupFriendlistCtrl, TeamupFriendlistModel, TeamupFriendlistView = GetInst("MiniUIManager"):GetMVC("TeamupFriendlistAutoGen")

function TeamupFriendlistAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("TeamupFriendlistAutoGen", {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl:RegisterUIEvents()
    self.ctrl:Start()
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
  self.firstInit = 0
end

function TeamupFriendlistAutoGen:onShow()
  self.ctrl:Refresh()
end

function TeamupFriendlistAutoGen:onHide()
  self.ctrl:Reset()
end

function TeamupFriendlistAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function TeamupFriendlistCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_tab1, UIEventType_Click, function(obj, context)
    if self.Btn_tab1Click then
      self:Btn_tab1Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_tab2, UIEventType_Click, function(obj, context)
    if self.Btn_tab2Click then
      self:Btn_tab2Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_CopyInviteCode, UIEventType_Click, function(obj, context)
    if self.Btn_CopyInviteCodeClick then
      self:Btn_CopyInviteCodeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.list_friend, UIEventType_ClickItem, function(obj, context)
    if self.List_friendClickItem then
      self:List_friendClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.list_friend, "GList.itemRenderer", function(comp, idx, obj)
    if self.List_friendItemRenderer then
      self:List_friendItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_Expand, UIEventType_Click, function(obj, context)
    if self.Btn_ExpandClick then
      self:Btn_ExpandClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_GameReady, UIEventType_Click, function(obj, context)
    if self.Btn_GameReadyClick then
      self:Btn_GameReadyClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_GameStart, UIEventType_Click, function(obj, context)
    if self.Btn_GameStartClick then
      self:Btn_GameStartClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mapshowBtn, UIEventType_Click, function(obj, context)
    if self.MapshowBtnClick then
      self:MapshowBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mapshowMapRecommend, UIEventType_Click, function(obj, context)
    if self.MapshowMapRecommendClick then
      self:MapshowMapRecommendClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.emptyBtn_GotoOnline, UIEventType_Click, function(obj, context)
    if self.EmptyBtn_GotoOnlineClick then
      self:EmptyBtn_GotoOnlineClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnInvite_GuideStep, UIEventType_Click, function(obj, context)
    if self.btnInvite_GuideStepClick then
      self:btnInvite_GuideStepClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnMap_GuideStep, UIEventType_Click, function(obj, context)
    if self.btnMap_GuideStepClick then
      self:btnMap_GuideStepClick(obj, context)
    end
  end)
end

function TeamupFriendlistView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_tab1 = self.root:getChild("btn_tab1")
  self.widgets.btn_tab2 = self.root:getChild("btn_tab2")
  self.widgets.btn_CopyInviteCode = self.root:getChild("btn_CopyInviteCode")
  self.widgets.list_friend = self.root:getChild("list_friend")
  self.widgets.btn_Expand = self.root:getChild("btn_Expand")
  self.widgets.btn_GameReady = self.root:getChild("btn_GameReady")
  self.widgets.btn_GameStart = self.root:getChild("btn_GameStart")
  self.widgets.mapshowBtn = self.root:getChildByPath("mapshow.Btn")
  self.widgets.mapshowMapRecommend = self.root:getChildByPath("mapshow.MapRecommend")
  self.widgets.emptyBtn_GotoOnline = self.root:getChildByPath("Empty.btn_GotoOnline")
  self.widgets.guideStep2 = self.root:getChild("GuideStep2")
  self.widgets.guideStep3 = self.root:getChild("GuideStep3")
  self.widgets.btnInvite_GuideStep = self.root:getChildByPath("GuideStep2.root.btn_invite")
  self.widgets.InviteRoot = self.root:getChildByPath("GuideStep2.root")
  self.widgets.btnMap_GuideStep = self.root:getChildByPath("GuideStep3.root.btn_map")
  self.widgets.MapRoot = self.root:getChildByPath("GuideStep3.root")
end
