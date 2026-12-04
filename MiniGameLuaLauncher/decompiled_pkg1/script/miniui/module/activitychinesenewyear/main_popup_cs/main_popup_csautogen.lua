local main_popup_csAutoGen = Class("main_popup_csAutoGen", ClassList.MiniUICommonNodeClass)
local main_popup_csCtrl, main_popup_csModel, main_popup_csView = GetInst("MiniUIManager"):GetMVC("main_popup_csAutoGen")

function main_popup_csAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("main_popup_csAutoGen", {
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

function main_popup_csAutoGen:onShow()
  self.ctrl:Refresh()
end

function main_popup_csAutoGen:onHide()
  self.ctrl:Reset()
end

function main_popup_csAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function main_popup_csCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.frameClosebtn, UIEventType_Click, function(obj, context)
    if self.FrameClosebtnClick then
      self:FrameClosebtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.confirmBtn, UIEventType_Click, function(obj, context)
    if self.ConfirmBtnClick then
      self:ConfirmBtnClick(obj, context)
    end
  end)
end

function main_popup_csView:GetHandleNodes()
  self.widgets = {}
  self.widgets.frameClosebtn = self.root:getChildByPath("frame.closebtn")
  self.widgets.msgInput = self.root:getChild("m1_msgInput")
  self.widgets.confirmBtn = self.root:getChild("confirmBtn")
end
