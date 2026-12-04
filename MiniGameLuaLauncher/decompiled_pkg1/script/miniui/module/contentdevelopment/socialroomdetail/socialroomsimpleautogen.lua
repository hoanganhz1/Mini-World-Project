local SocialRoomSimpleAutoGen = Class("SocialRoomSimpleAutoGen", ClassList.MiniUICommonNodeClass)
local SocialRoomSimpleCtrl, SocialRoomSimpleModel, SocialRoomSimpleView = GetInst("MiniUIManager"):GetMVC("SocialRoomSimpleAutoGen")

function SocialRoomSimpleAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("SocialRoomSimpleAutoGen", {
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

function SocialRoomSimpleAutoGen:onShow()
  self.ctrl:Refresh()
end

function SocialRoomSimpleAutoGen:onHide()
  self.ctrl:Reset()
end

function SocialRoomSimpleAutoGen:onRemove()
  self.ctrl:UnRegisterUIEvents()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function SocialRoomSimpleCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.simpleTouchObj, UIEventType_Click, function(obj, context)
    if self.SimpleTouchObjClick then
      self:SimpleTouchObjClick(obj, context)
    end
    context:stopPropagation()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.changeChanelBtn, UIEventType_Click, function(obj, context)
    local isTeam = YouMeVoiceMgr:GetIsTeam()
    local ret = YouMeVoiceMgr:QuitAllRoom()
    if ret == YOUME_SUCCESS then
      if isTeam then
        ShowGameTips(GetS(55587))
        YouMeVoiceMgr:JoinVoiceRoom(false)
      else
        ShowGameTips(GetS(55586))
        YouMeVoiceMgr:joinTeamVoiceRoom()
      end
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_cancelMatch, UIEventType_Click, function(obj, context)
    if SocialRoomMatchService then
      SocialRoomMatchService:ReqStopMatch()
    end
  end)
end

function SocialRoomSimpleCtrl:UnRegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.simpleTouchObj, UIEventType_Click)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.changeChanelBtn, UIEventType_Click)
end

function SocialRoomSimpleView:GetHandleNodes()
  self.root:SetFrameStrata(FS_LOW)
  self.root:SetFrameLevel(6)
  self.widgets = {}
  self.widgets.edgeObj = self.root:getChild("m2_edgeObj")
  self.widgets.simpleTouchObj = self.root:getChild("m2_simpleTouchObj")
  self.widgets.teamBubble = self.root:getChild("m2_teamBubble")
  self.widgets.teamBubbleContent = self.root:getChildByPath("m2_teamBubble.content")
  self.widgets.friendBubble = self.root:getChild("m2_friendBubble")
  self.widgets.friendBubbleContent = self.root:getChildByPath("m2_friendBubble.content")
  self.widgets.playerCnt = self.root:getChildByPath("m2_playerCnt")
  self.widgets.changeChanelBtn = self.root:getChildByPath("btn_changechanel")
  self.widgets.chanelBubble = self.root:getChild("m2_chanelBubble")
  self.widgets.chanelBubbleContent = self.root:getChildByPath("m2_chanelBubble.content")
  self.widgets.comp_match = self.root:getChild("n33")
  self.widgets.btn_cancelMatch = self.root:getChildByPath("n33.n7")
end

function SocialRoomSimpleCtrl:GetHandleControllers()
  local controllers = {}
  controllers.wifiSt = self.view.root:getController("c_wifiSt")
  self.controllers = controllers
  self.view.controllers = controllers
end
