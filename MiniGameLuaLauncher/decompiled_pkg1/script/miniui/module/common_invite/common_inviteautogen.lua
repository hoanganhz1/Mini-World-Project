local common_inviteAutoGen = Class("common_inviteAutoGen", ClassList.MiniUICommonNodeClass)
local common_inviteCtrl, common_inviteModel, common_inviteView = GetInst("MiniUIManager"):GetMVC("common_inviteAutoGen")

function common_inviteAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("common_inviteAutoGen", {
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

function common_inviteAutoGen:onShow()
  self.ctrl:Refresh()
end

function common_inviteAutoGen:onHide()
  self.ctrl:Reset()
end

function common_inviteAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function common_inviteCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_agree, UIEventType_Click, function(obj, context)
    if self.Btn_agreeClick then
      self:Btn_agreeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_cancel, UIEventType_Click, function(obj, context)
    if self.Btn_cancelClick then
      self:Btn_cancelClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.check, UIEventType_Click, function(obj, context)
    if self.CheckClick then
      self:CheckClick(obj, context)
    end
  end)
end

function common_inviteView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_agree = self.root:getChild("btn_agree")
  self.widgets.btn_cancel = self.root:getChild("btn_cancel")
  self.widgets.check = self.root:getChild("check")
end
