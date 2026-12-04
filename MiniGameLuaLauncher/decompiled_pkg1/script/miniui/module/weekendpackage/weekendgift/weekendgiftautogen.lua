local WeekendGiftAutoGen = Class("WeekendGiftAutoGen", ClassList.MiniUICommonNodeClass)
local WeekendGiftCtrl, WeekendGiftModel, WeekendGiftView = GetInst("MiniUIManager"):GetMVC("WeekendGiftAutoGen")

function WeekendGiftAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("WeekendGiftAutoGen", {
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

function WeekendGiftAutoGen:onShow()
  self.ctrl:Refresh()
end

function WeekendGiftAutoGen:onHide()
  self.ctrl:Reset()
end

function WeekendGiftAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function WeekendGiftCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnRule, UIEventType_Click, function(obj, context)
    if self.BtnRuleClick then
      self:BtnRuleClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnDraw, UIEventType_Click, function(obj, context)
    if self.BtnDrawClick then
      self:BtnDrawClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnGift1, UIEventType_Click, function(obj, context)
    if self.BtnGift1Click then
      self:BtnGift1Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnGift2, UIEventType_Click, function(obj, context)
    if self.BtnGift2Click then
      self:BtnGift2Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnGift3, UIEventType_Click, function(obj, context)
    if self.BtnGift3Click then
      self:BtnGift3Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnClose, UIEventType_Click, function(obj, context)
    if self.BtnCloseClick then
      self:BtnCloseClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnWeekGift, UIEventType_Click, function(obj, context)
    if self.BtnWeekGiftClick then
      self:BtnWeekGiftClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnRegister, UIEventType_Click, function(obj, context)
    if self.BtnRegisterClick then
      self:BtnRegisterClick(obj, context)
    end
  end)
end

function WeekendGiftView:GetHandleNodes()
  self.widgets = {}
  self.widgets.bgLoader = self.root:getChild("m1_bgLoader")
  self.widgets.timeText = self.root:getChild("m1_TimeText")
  self.widgets.btnRule = self.root:getChild("btnRule")
  self.widgets.btnDraw = self.root:getChild("btnDraw")
  self.widgets.btnGift1 = self.root:getChild("btnGift1")
  self.widgets.btnGift2 = self.root:getChild("btnGift2")
  self.widgets.btnGift3 = self.root:getChild("btnGift3")
  self.widgets.btnClose = self.root:getChild("btnClose")
  self.widgets.btnWeekGift = self.root:getChild("BtnWeekGift")
  self.widgets.btnRegister = self.root:getChild("btnRegister")
end
