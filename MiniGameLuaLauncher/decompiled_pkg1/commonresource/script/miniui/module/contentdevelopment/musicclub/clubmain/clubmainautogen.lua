local clubMainAutoGen = Class("clubMainAutoGen", ClassList.MiniUICommonNodeClass)
local clubMainCtrl, clubMainModel, clubMainView = GetInst("MiniUIManager"):GetMVC("clubMainAutoGen")

function clubMainAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("clubMainAutoGen", {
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

function clubMainAutoGen:onShow()
  self.ctrl:Refresh()
end

function clubMainAutoGen:onHide()
  self.ctrl:Reset()
end

function clubMainAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function clubMainCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n21N0N0, UIEventType_Click, function(obj, context)
    if self.N21N0N0Click then
      self:N21N0N0Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n21N1N0, UIEventType_Click, function(obj, context)
    if self.N21N1N0Click then
      self:N21N1N0Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n21N3N0, UIEventType_Click, function(obj, context)
    if self.N21N3N0Click then
      self:N21N3N0Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n21N2N0, UIEventType_Click, function(obj, context)
    if self.N21N2N0Click then
      self:N21N2N0Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n20, UIEventType_Click, function(obj, context)
    if self.N20Click then
      self:N20Click(obj, context)
    end
  end)
end

function clubMainView:GetHandleNodes()
  self.widgets = {}
  self.widgets.fraction = self.root:getChildByPath("n18.m2_Fraction")
  self.widgets.n21N0N0 = self.root:getChildByPath("n21.m1_n0.n0")
  self.widgets.n21N0 = self.root:getChildByPath("n21.m1_n0")
  self.widgets.n21N1N0 = self.root:getChildByPath("n21.m1_n1.n0")
  self.widgets.n21N1 = self.root:getChildByPath("n21.m1_n1")
  self.widgets.n21N3N0 = self.root:getChildByPath("n21.m1_n3.n0")
  self.widgets.n21N3 = self.root:getChildByPath("n21.m1_n3")
  self.widgets.n21N2N0 = self.root:getChildByPath("n21.m1_n2.n0")
  self.widgets.n21N2 = self.root:getChildByPath("n21.m1_n2")
  self.widgets.n20 = self.root:getChildByPath("n21.m2_n20")
  self.widgets.timerCount = self.root:getChildByPath("n21.m2_timerCount")
  self.widgets.crazy = self.root:getChildByPath("n21.m2_Crazy")
  self.widgets.combo = self.root:getChildByPath("n21.m2_Combo")
end
