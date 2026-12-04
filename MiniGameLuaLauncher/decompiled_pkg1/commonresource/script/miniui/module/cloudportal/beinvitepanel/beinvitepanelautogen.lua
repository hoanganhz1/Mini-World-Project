local BeInvitePanelAutoGen = Class("BeInvitePanelAutoGen", ClassList.MiniUICommonNodeClass)
local BeInvitePanelCtrl, BeInvitePanelModel, BeInvitePanelView = GetInst("MiniUIManager"):GetMVC("BeInvitePanelAutoGen")

function BeInvitePanelAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("BeInvitePanelAutoGen", {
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

function BeInvitePanelAutoGen:onShow()
  self.ctrl:Refresh()
end

function BeInvitePanelAutoGen:onHide()
  self.ctrl:Reset()
end

function BeInvitePanelAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function BeInvitePanelCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_refuse, UIEventType_Click, function(obj, context)
    if self.M_refuseClick then
      self:M_refuseClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_confirm, UIEventType_Click, function(obj, context)
    if self.M_confirmClick then
      self:M_confirmClick(obj, context)
    end
  end)
end

function BeInvitePanelView:GetHandleNodes()
  self.widgets = {}
  self.widgets.m_refuse = self.root:getChild("m_refuse")
  self.widgets.m_confirm = self.root:getChild("m_confirm")
end
