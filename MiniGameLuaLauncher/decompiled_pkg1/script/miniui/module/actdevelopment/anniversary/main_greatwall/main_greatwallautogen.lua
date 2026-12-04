local main_greatwallAutoGen = Class("main_greatwallAutoGen", ClassList.MiniUICommonNodeClass)
local main_greatwallCtrl, main_greatwallModel, main_greatwallView = GetInst("MiniUIManager"):GetMVC("main_greatwallAutoGen")

function main_greatwallAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("main_greatwallAutoGen", {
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

function main_greatwallAutoGen:onShow()
  self.ctrl:Refresh()
end

function main_greatwallAutoGen:onHide()
  self.ctrl:Reset()
end

function main_greatwallAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function main_greatwallCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.closeButton, UIEventType_Click, function(obj, context)
    if self.CloseButtonClick then
      self:CloseButtonClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n9CartoonBtn1, UIEventType_Click, function(obj, context)
    if self.N9CartoonBtn1Click then
      self:N9CartoonBtn1Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n9CartoonBtn2, UIEventType_Click, function(obj, context)
    if self.N9CartoonBtn2Click then
      self:N9CartoonBtn2Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n9CartoonBtn3, UIEventType_Click, function(obj, context)
    if self.N9CartoonBtn3Click then
      self:N9CartoonBtn3Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n9GoBuildBtn, UIEventType_Click, function(obj, context)
    if self.N9GoBuildBtnClick then
      self:N9GoBuildBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.tipsBtn, UIEventType_Click, function(obj, context)
    if self.TipsBtnClick then
      self:TipsBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.taskList, UIEventType_ClickItem, function(obj, context)
    if self.TaskListClickItem then
      self:TaskListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.taskList, "GList.itemRenderer", function(comp, idx, obj)
    if self.TaskListItemRenderer then
      self:TaskListItemRenderer(comp, idx, obj)
    end
  end)
end

function main_greatwallView:GetHandleNodes()
  self.widgets = {}
  self.widgets.closeButton = self.root:getChild("closeButton")
  self.widgets.n9CartoonBtn1 = self.root:getChildByPath("n9.cartoonBtn1")
  self.widgets.n9CartoonBtn2 = self.root:getChildByPath("n9.cartoonBtn2")
  self.widgets.n9CartoonBtn3 = self.root:getChildByPath("n9.cartoonBtn3")
  self.widgets.n9GoBuildBtn = self.root:getChildByPath("n9.goBuildBtn")
  self.widgets.tipsBtn = self.root:getChild("tipsBtn")
  self.widgets.taskList = self.root:getChild("taskList")
end
