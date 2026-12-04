local VipContent2AutoGen = Class("VipContent2AutoGen", ClassList.MiniUICommonNodeClass)
local VipContent2Ctrl, VipContent2Model, VipContent2View = GetInst("MiniUIManager"):GetMVC("VipContent2AutoGen")

function VipContent2AutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("VipContent2AutoGen", {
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

function VipContent2AutoGen:onShow()
  self.ctrl:Refresh()
end

function VipContent2AutoGen:onHide()
  self.ctrl:Reset()
end

function VipContent2AutoGen:onRemove()
  self.ctrl.view:Reset()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function VipContent2Ctrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.closeBtn, UIEventType_Click, function(obj, context)
    if self.CloseBtnClick then
      self:CloseBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.list_privilige, "GList.itemRenderer", function(comp, idx, obj)
    if self.PriviligeItemRenderer then
      self:PriviligeItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_buy, UIEventType_Click, function(obj, context)
    if self.Btn_buyClick then
      self:Btn_buyClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_rule, UIEventType_Click, function(obj, context)
    if self.Btn_ruleClick then
      self:Btn_ruleClick(obj, context)
    end
  end)
end

function VipContent2View:GetHandleNodes()
  self.root:SetFrameLevel(1012)
  self.widgets = {}
  self.widgets.bg = self.root:getChild("backloader")
  self.widgets.closeBtn = self.root:getChild("closeBtn")
  self.widgets.list_privilige = self.root:getChild("list_privilige")
  self.widgets.btn_buy = self.root:getChild("btn_buy")
  self.widgets.btn_rule = self.root:getChild("btn_rule")
  self.widgets.text_time = self.root:getChild("text_time")
  self.widgets.text_privilege = self.root:getChild("text_privilege")
  self.widgets.text_privilege2 = self.root:getChild("text_privilege2")
  self.widgets.text_remain = self.root:getChild("text_remain")
  self.widgets.bg_remain = self.root:getChild("bg_remain")
end
