local main_birthday_void_attackAutoGen = Class("main_birthday_void_attackAutoGen", ClassList.MiniUICommonNodeClass)
local main_birthday_void_attackCtrl, main_birthday_void_attackModel, main_birthday_void_attackView = GetInst("MiniUIManager"):GetMVC("main_birthday_void_attackAutoGen")

function main_birthday_void_attackAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("main_birthday_void_attackAutoGen", {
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

function main_birthday_void_attackAutoGen:onShow()
  self.ctrl:Refresh()
end

function main_birthday_void_attackAutoGen:onHide()
  self.ctrl:Reset()
end

function main_birthday_void_attackAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function main_birthday_void_attackCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_rules, UIEventType_Click, function(obj, context)
    if self.Btn_rulesClick then
      self:Btn_rulesClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close, UIEventType_Click, function(obj, context)
    if self.Btn_closeClick then
      self:Btn_closeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_enter, UIEventType_Click, function(obj, context)
    if self.Btn_enterClick then
      self:Btn_enterClick(obj, context)
    end
  end)
end

function main_birthday_void_attackView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_rules = self.root:getChild("btn_rules")
  self.widgets.btn_close = self.root:getChild("btn_close")
  self.widgets.btn_enter = self.root:getChild("btn_enter")
  self.widgets.bg = self.root:getChild("loader_bg")
  self.widgets.bg2 = self.root:getChild("loader_bg2")
  self.widgets.loader_boss = self.root:getChild("loader_boss")
  self.widgets.title_subtitle = self.root:getChild("title_subtitle")
  self.widgets.title_time = self.root:getChild("title_time")
  self.widgets.title_number = self.root:getChild("title_number")
  self.widgets.title_limit1 = self.root:getChild("title_limit2")
  self.widgets.title_limit2 = self.root:getChild("title_limit1")
  self.widgets.icon_money = self.root:getChild("icon_money")
  self.widgets.label_currency = self.root:getChildByPath("currency.r_title_number")
  self.widgets.iconTotalMoney = self.root:getChildByPath("currency.icon_money")
end
