local main_popup_hdjlAutoGen = Class("main_popup_hdjlAutoGen", ClassList.MiniUICommonNodeClass)
local main_popup_hdjlCtrl, main_popup_hdjlModel, main_popup_hdjlView = GetInst("MiniUIManager"):GetMVC("main_popup_hdjlAutoGen")

function main_popup_hdjlAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("main_popup_hdjlAutoGen", {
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

function main_popup_hdjlAutoGen:onShow()
  self.ctrl:Refresh()
end

function main_popup_hdjlAutoGen:onHide()
  self.ctrl:Reset()
end

function main_popup_hdjlAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function main_popup_hdjlCtrl:RegisterUIEvents()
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

function main_popup_hdjlView:GetHandleNodes()
  self.widgets = {}
  self.widgets.frameClosebtn = self.root:getChildByPath("frame.closebtn")
  self.widgets.itemNum = self.root:getChild("m1_itemNum")
  self.widgets.confirmBtn = self.root:getChild("confirmBtn")
  self.widgets.loader = self.root:getChild("m1_loader")
end
