local TeamupMsgBoxAutoGen = Class("TeamupMsgBoxAutoGen", ClassList.MiniUICommonNodeClass)
local TeamupMsgBoxCtrl, TeamupMsgBoxModel, TeamupMsgBoxView = GetInst("MiniUIManager"):GetMVC("TeamupMsgBoxAutoGen")

function TeamupMsgBoxAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("TeamupMsgBoxAutoGen", {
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

function TeamupMsgBoxAutoGen:onShow()
  self.ctrl:Refresh()
end

function TeamupMsgBoxAutoGen:onHide()
  self.ctrl:Reset()
end

function TeamupMsgBoxAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function TeamupMsgBoxCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_cancel, UIEventType_Click, function(obj, context)
    if self.Btn_cancelClick then
      self:Btn_cancelClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_sure, UIEventType_Click, function(obj, context)
    if self.Btn_sureClick then
      self:Btn_sureClick(obj, context)
    end
  end)
end

function TeamupMsgBoxView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_cancel = self.root:getChild("btn_cancel")
  self.widgets.btn_sure = self.root:getChild("btn_sure")
end
