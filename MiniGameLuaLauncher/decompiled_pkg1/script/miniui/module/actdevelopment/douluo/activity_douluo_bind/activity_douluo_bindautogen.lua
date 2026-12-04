local activity_douluo_bindAutoGen = Class("activity_douluo_bindAutoGen", ClassList.MiniUICommonNodeClass)
local activity_douluo_bindCtrl, activity_douluo_bindModel, activity_douluo_bindView = GetInst("MiniUIManager"):GetMVC("activity_douluo_bindAutoGen")

function activity_douluo_bindAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("activity_douluo_bindAutoGen", {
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

function activity_douluo_bindAutoGen:onShow()
  self.ctrl:Refresh()
end

function activity_douluo_bindAutoGen:onHide()
  self.ctrl:Reset()
end

function activity_douluo_bindAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function activity_douluo_bindCtrl:RegisterUIEvents()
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
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_yellow02, UIEventType_Click, function(obj, context)
    if self.Btn_yellow02Click then
      self:Btn_yellow02Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_green01, UIEventType_Click, function(obj, context)
    if self.Btn_green01Click then
      self:Btn_green01Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_green03, UIEventType_Click, function(obj, context)
    if self.Btn_green03Click then
      self:Btn_green03Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_yellow03, UIEventType_Click, function(obj, context)
    if self.Btn_yellow03Click then
      self:Btn_yellow03Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_txt, UIEventType_Click, function(obj, context)
    if self.Btn_txtClick then
      self:Btn_txtClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_authCode, UIEventType_Click, function(obj, context)
    if self.Btn_authCodeClick then
      self:Btn_authCodeClick(obj, context)
    end
  end)
end

function activity_douluo_bindView:GetHandleNodes()
  self.widgets = {}
  self.widgets.frameClosebtn = self.root:getChildByPath("frame.closebtn")
  self.widgets.confirmBtn = self.root:getChild("confirmBtn")
  self.widgets.priceLoader = self.root:getChild("m1_priceLoader")
  self.widgets.count = self.root:getChild("m1_count")
  self.widgets.btn_yellow02 = self.root:getChild("btn_yellow02")
  self.widgets.btn_green01 = self.root:getChild("btn_green01")
  self.widgets.title_input01 = self.root:getChild("m1_title_input01")
  self.widgets.title_input03 = self.root:getChild("m1_title_input03")
  self.widgets.btn_green03 = self.root:getChild("btn_green03")
  self.widgets.title_input02 = self.root:getChild("m1_title_input02")
  self.widgets.btn_yellow03 = self.root:getChild("btn_yellow03")
  self.widgets.btn_txt = self.root:getChild("btn_txt")
  self.widgets.btn_authCode = self.root:getChild("btn_authCode")
end
