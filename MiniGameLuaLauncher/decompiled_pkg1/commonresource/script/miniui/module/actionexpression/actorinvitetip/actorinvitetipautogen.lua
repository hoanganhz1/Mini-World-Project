local actorInviteTipAutoGen = Class("actorInviteTipAutoGen", ClassList.MiniUICommonNodeClass)
local actorInviteTipCtrl, actorInviteTipModel, actorInviteTipView = GetInst("MiniUIManager"):GetMVC("actorInviteTipAutoGen")

function actorInviteTipAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("actorInviteTipAutoGen", {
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

function actorInviteTipAutoGen:onShow()
  self.ctrl:Refresh()
end

function actorInviteTipAutoGen:onHide()
  self.ctrl:Reset()
end

function actorInviteTipAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function actorInviteTipCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_actorInviteTip, UIEventType_Click, function(obj, context)
    if self.ActorBeInviteBtn_OnClick then
      self:ActorBeInviteBtn_OnClick(obj, context)
    end
  end)
end

function actorInviteTipView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_actorInviteTip = self.root:getChild("btn_actorInviteTip")
end

return actorInviteTipAutoGen
