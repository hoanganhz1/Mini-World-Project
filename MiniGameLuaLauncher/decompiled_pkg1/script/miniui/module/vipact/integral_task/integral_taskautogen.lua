local Integral_taskAutoGen = Class("Integral_taskAutoGen", ClassList.MiniUICommonNodeClass)
local Integral_taskCtrl, Integral_taskModel, Integral_taskView = GetInst("MiniUIManager"):GetMVC("Integral_taskAutoGen")

function Integral_taskAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("Integral_taskAutoGen", {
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

function Integral_taskAutoGen:onShow()
  self.ctrl:Refresh()
end

function Integral_taskAutoGen:onHide()
  self.ctrl:Reset()
end

function Integral_taskAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function Integral_taskCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close, UIEventType_Click, function(obj, context)
    if self.Btn_closeClick then
      self:Btn_closeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_blue, UIEventType_Click, function(obj, context)
    if self.Btn_Upgrade_Click then
      self:Btn_Upgrade_Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_yellow, UIEventType_Click, function(obj, context)
    if self.Btn_Get_Award_Click then
      self:Btn_Get_Award_Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.list_box01, UIEventType_ClickItem, function(obj, context)
    if self.List_box01ClickItem then
      self:List_box01ClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.list_box01, "GList.itemRenderer", function(comp, idx, obj)
    if self.List_box01ItemRenderer then
      self:List_box01ItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_by01, UIEventType_Click, function(obj, context)
    if self.Btn_Get_Award_Confirm_Click then
      self:Btn_Get_Award_Confirm_Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_blue02, UIEventType_Click, function(obj, context)
    if self.Btn_Upgrade_Confirm_Click then
      self:Btn_Upgrade_Confirm_Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close02, UIEventType_Click, function(obj, context)
    if self.Btn_close02Click then
      self:Btn_close02Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_share, UIEventType_Click, function(obj, context)
    if self.Btn_ShareClick then
      self:Btn_ShareClick(obj, context)
    end
  end)
end

function Integral_taskView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_close = self.root:getChild("btn_close")
  self.widgets.btn_blue = self.root:getChild("btn_blue")
  self.widgets.btn_yellow = self.root:getChild("btn_yellow")
  self.widgets.list_box01 = self.root:getChild("list_box01")
  self.widgets.btn_by01 = self.root:getChild("btn_by01")
  self.widgets.btn_blue02 = self.root:getChild("btn_blue02")
  self.widgets.btn_close02 = self.root:getChild("btn_close02")
  self.widgets.btn_share = self.root:getChild("btn_share")
end

return Integral_taskAutoGen
