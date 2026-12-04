local main_lotteryAutoGen = Class("main_lotteryAutoGen", ClassList.MiniUICommonNodeClass)
local main_lotteryCtrl, main_lotteryModel, main_lotteryView = GetInst("MiniUIManager"):GetMVC("main_lotteryAutoGen")

function main_lotteryAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("main_lotteryAutoGen", {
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

function main_lotteryAutoGen:onShow()
  self.ctrl:Refresh()
end

function main_lotteryAutoGen:onHide()
  self.ctrl:Reset()
end

function main_lotteryAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function main_lotteryCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n0, UIEventType_Click, function(obj, context)
    if self.N0Click then
      self:N0Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n1, UIEventType_Click, function(obj, context)
    if self.N1Click then
      self:N1Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n2, UIEventType_Click, function(obj, context)
    if self.N2Click then
      self:N2Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n3, UIEventType_Click, function(obj, context)
    if self.N3Click then
      self:N3Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n4, UIEventType_Click, function(obj, context)
    if self.N4Click then
      self:N4Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n5, UIEventType_Click, function(obj, context)
    if self.N5Click then
      self:N5Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n6, UIEventType_Click, function(obj, context)
    if self.N6Click then
      self:N6Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n7, UIEventType_Click, function(obj, context)
    if self.N7Click then
      self:N7Click(obj, context)
    end
  end)
end

function main_lotteryView:GetHandleNodes()
  self.widgets = {}
  self.widgets.n0 = self.root:getChild("n0")
  self.widgets.n1 = self.root:getChild("n1")
  self.widgets.n2 = self.root:getChild("n2")
  self.widgets.n3 = self.root:getChild("n3")
  self.widgets.n4 = self.root:getChild("n4")
  self.widgets.n5 = self.root:getChild("n5")
  self.widgets.n6 = self.root:getChild("n6")
  self.widgets.n7 = self.root:getChild("n7")
end
