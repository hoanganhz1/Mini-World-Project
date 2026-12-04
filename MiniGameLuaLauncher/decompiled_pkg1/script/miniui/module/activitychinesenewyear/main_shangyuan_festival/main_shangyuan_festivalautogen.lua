local main_shangyuan_festivalAutoGen = Class("main_shangyuan_festivalAutoGen", ClassList.MiniUICommonNodeClass)
local main_shangyuan_festivalCtrl, main_shangyuan_festivalModel, main_shangyuan_festivalView = GetInst("MiniUIManager"):GetMVC("main_shangyuan_festivalAutoGen")

function main_shangyuan_festivalAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("main_shangyuan_festivalAutoGen", {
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

function main_shangyuan_festivalAutoGen:onShow()
  self.ctrl:Refresh()
end

function main_shangyuan_festivalAutoGen:onHide()
  self.ctrl:Reset()
end

function main_shangyuan_festivalAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function main_shangyuan_festivalCtrl:RegisterUIEvents()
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
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_lantern1, UIEventType_Click, function(obj, context)
    if self.lantern_onClick then
      self:lantern_onClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_lantern2, UIEventType_Click, function(obj, context)
    if self.lantern_onClick then
      self:lantern_onClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_lantern3, UIEventType_Click, function(obj, context)
    if self.lantern_onClick then
      self:lantern_onClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_lantern4, UIEventType_Click, function(obj, context)
    if self.lantern_onClick then
      self:lantern_onClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_lantern5, UIEventType_Click, function(obj, context)
    if self.lantern_onClick then
      self:lantern_onClick(obj, context)
    end
  end)
end

function main_shangyuan_festivalView:GetHandleNodes()
  self.widgets = {}
  self.widgets.bg = self.root:getChildByPath("loader_bg")
  self.widgets.bg2 = self.root:getChildByPath("loader_bg2")
  self.widgets.btn_rules = self.root:getChild("btn_rules")
  self.widgets.btn_close = self.root:getChild("btn_close")
  self.widgets.btn_enter = self.root:getChild("btn_enter")
  self.widgets.btn_lantern1 = self.root:getChild("btn_lantern1")
  self.widgets.btn_lantern2 = self.root:getChild("btn_lantern2")
  self.widgets.btn_lantern3 = self.root:getChild("btn_lantern3")
  self.widgets.btn_lantern4 = self.root:getChild("btn_lantern4")
  self.widgets.btn_lantern5 = self.root:getChild("btn_lantern5")
  self.widgets.hongbao = self.root:getChildByPath("currency1")
  self.widgets.xiwangzhihuo = self.root:getChildByPath("currency2")
  self.widgets.hadGet = self.root:getChild("r_title_tips")
end
