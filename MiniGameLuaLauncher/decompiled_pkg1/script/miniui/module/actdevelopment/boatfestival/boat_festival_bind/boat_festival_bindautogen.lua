local boat_festival_bindAutoGen = Class("boat_festival_bindAutoGen", ClassList.MiniUICommonNodeClass)
local boat_festival_bindCtrl, boat_festival_bindModel, boat_festival_bindView = GetInst("MiniUIManager"):GetMVC("boat_festival_bindAutoGen")

function boat_festival_bindAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("boat_festival_bindAutoGen", {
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

function boat_festival_bindAutoGen:onShow()
  self.ctrl:Refresh()
end

function boat_festival_bindAutoGen:onHide()
  self.ctrl:Reset()
end

function boat_festival_bindAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function boat_festival_bindCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n0Btn_close, UIEventType_Click, function(obj, context)
    if self.Btn_closeClick then
      self:Btn_closeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n0Btn_cancel, UIEventType_Click, function(obj, context)
    if self.Btn_closeClick then
      self:Btn_closeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n0Btn_agree, UIEventType_Click, function(obj, context)
    if self.N0Btn_agreeClick then
      self:N0Btn_agreeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n1Btn_close, UIEventType_Click, function(obj, context)
    if self.Btn_closeClick then
      self:Btn_closeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n1Btn_submit, UIEventType_Click, function(obj, context)
    if self.N1Btn_submitClick then
      self:N1Btn_submitClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n1Btn_verificate, UIEventType_Click, function(obj, context)
    if self.N1Btn_verificateClick then
      self:N1Btn_verificateClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n1Btn_back, UIEventType_Click, function(obj, context)
    if self.N1Btn_backClick then
      self:N1Btn_backClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n2Btn_cancel, UIEventType_Click, function(obj, context)
    if self.Btn_closeClick then
      self:Btn_closeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n2Btn_goOn, UIEventType_Click, function(obj, context)
    if self.N2Btn_goOnClick then
      self:N2Btn_goOnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n2Btn_close, UIEventType_Click, function(obj, context)
    if self.Btn_closeClick then
      self:Btn_closeClick(obj, context)
    end
  end)
end

function boat_festival_bindView:GetHandleNodes()
  self.widgets = {}
  self.widgets.n0Btn_close = self.root:getChildByPath("n0.btn_close")
  self.widgets.n0Btn_cancel = self.root:getChildByPath("n0.btn_cancel")
  self.widgets.n0Btn_agree = self.root:getChildByPath("n0.btn_agree")
  self.widgets.n1Btn_close = self.root:getChildByPath("n1.btn_close")
  self.widgets.n1Btn_submit = self.root:getChildByPath("n1.btn_submit")
  self.widgets.n1Btn_verificate = self.root:getChildByPath("n1.btn_verificate")
  self.widgets.n1Btn_verificate_gray = self.root:getChildByPath("n1.btn_verificate_gray")
  self.widgets.n1Btn_back = self.root:getChildByPath("n1.btn_back")
  self.widgets.n2Btn_cancel = self.root:getChildByPath("n2.btn_cancel")
  self.widgets.n2Btn_goOn = self.root:getChildByPath("n2.btn_continue")
  self.widgets.n2Btn_close = self.root:getChildByPath("n2.btn_close")
  self.widgets.n0Edit_phone = self.root:getChildByPath("n0.edit_phone")
  self.widgets.n1Edit_phone = self.root:getChildByPath("n1.edit_phone")
  self.widgets.n1Edit_verification = self.root:getChildByPath("n1.edit_verification")
  self.widgets.n0label_count = self.root:getChildByPath("n0.label_count")
  self.widgets.n1label_count = self.root:getChildByPath("n1.label_count")
  self.controller_c1 = self.root:getController("c1")
  self.controller_n1c1 = self.root:getChild("n1"):getController("c1")
end
