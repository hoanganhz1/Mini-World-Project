local main_RechargeAutoGen = Class("main_RechargeAutoGen", ClassList.MiniUICommonNodeClass)
local main_RechargeCtrl, main_RechargeModel, main_RechargeView = GetInst("MiniUIManager"):GetMVC("main_RechargeAutoGen")

function main_RechargeAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("main_RechargeAutoGen", {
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

function main_RechargeAutoGen:onShow()
  self.ctrl:Refresh()
end

function main_RechargeAutoGen:onHide()
  self.ctrl:Reset()
end

function main_RechargeAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function main_RechargeCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.frame3TitleBtn, UIEventType_Click, function(obj, context)
    if self.Frame3TitleBtnClick then
      self:Frame3TitleBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.list_recharge, UIEventType_ClickItem, function(obj, context)
    if self.List_rechargeClickItem then
      self:List_rechargeClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.list_recharge, "GList.itemRenderer", function(comp, idx, obj)
    if self.List_rechargeItemRenderer then
      self:List_rechargeItemRenderer(comp, idx, obj)
    end
  end)
end

function main_RechargeView:GetHandleNodes()
  self.widgets = {}
  self.widgets.frame3TitleBtn = self.root:getChildByPath("frame3.title.btn")
  self.widgets.frame3Title = self.root:getChildByPath("frame3.title.title")
  self.widgets.list_recharge = self.root:getChild("list_recharge")
end
