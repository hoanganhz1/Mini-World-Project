local MailTipsAutoGen = Class("MailTipsAutoGen", ClassList.MiniUICommonNodeClass)
local MailTipsCtrl, MailTipsModel, MailTipsView = GetInst("MiniUIManager"):GetMVC("MailTipsAutoGen")

function MailTipsAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("MailTipsAutoGen", {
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

function MailTipsAutoGen:onShow()
  self.ctrl:Refresh()
end

function MailTipsAutoGen:onHide()
  self.ctrl:Reset()
end

function MailTipsAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function MailTipsCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close, UIEventType_Click, function(obj, context)
    if self.Btn_closeClick then
      self:Btn_closeClick(obj, context)
    end
  end)
end

function MailTipsView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_close = self.root:getChild("btn_close")
end
