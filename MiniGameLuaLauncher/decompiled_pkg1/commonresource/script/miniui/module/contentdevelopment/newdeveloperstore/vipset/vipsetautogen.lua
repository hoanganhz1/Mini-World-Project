local VipSetAutoGen = Class("VipSetAutoGen", ClassList.MiniUICommonNodeClass)
local VipSetCtrl, VipSetModel, VipSetView = GetInst("MiniUIManager"):GetMVC("VipSetAutoGen")

function VipSetAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("VipSetAutoGen", {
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

function VipSetAutoGen:onShow()
  self.ctrl:Refresh()
end

function VipSetAutoGen:onHide()
  self.ctrl:Reset()
end

function VipSetAutoGen:onRemove()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function VipSetCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.close, UIEventType_Click, function(obj, context)
    if self.CloseClick then
      self:CloseClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n1Preview, UIEventType_Click, function(obj, context)
    if self.N1PreviewClick then
      self:N1PreviewClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.switch, UIEventType_Click, function(obj, context)
    if self.SwitchClick then
      self:SwitchClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n1Submit, UIEventType_Click, function(obj, context)
    if self.N1SubmitClick then
      self:N1SubmitClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n1N14, UIEventType_Click, function(obj, context)
    if self.N1N14Click then
      self:N1N14Click(obj, context)
    end
  end)
end

function VipSetView:GetHandleNodes()
  self.widgets = {}
  self.widgets.close = self.root:getChildByPath("n1.n0.m2_close")
  self.widgets.n1Preview = self.root:getChildByPath("n1.preview")
  self.widgets.n1N12DescInput = self.root:getChildByPath("n1.n12.m2_desc.m1_input")
  self.widgets.desc = self.root:getChildByPath("n1.n12.m2_desc")
  self.widgets.switch = self.root:getChildByPath("n1.n12.m2_switch")
  self.widgets.n1N12Input11Input = self.root:getChildByPath("n1.n12.m2_input11.m1_input")
  self.widgets.input11 = self.root:getChildByPath("n1.n12.m2_input11")
  self.widgets.n1N12Input22Input = self.root:getChildByPath("n1.n12.m2_input22.m1_input")
  self.widgets.input22 = self.root:getChildByPath("n1.n12.m2_input22")
  self.widgets.n1N12Input23Input = self.root:getChildByPath("n1.n12.m2_input23.m1_input")
  self.widgets.input23 = self.root:getChildByPath("n1.n12.m2_input23")
  self.widgets.n1N12Input31Input = self.root:getChildByPath("n1.n12.m2_input31.m1_input")
  self.widgets.input31 = self.root:getChildByPath("n1.n12.m2_input31")
  self.widgets.n1N12Input12Input = self.root:getChildByPath("n1.n12.m2_input12.m1_input")
  self.widgets.input12 = self.root:getChildByPath("n1.n12.m2_input12")
  self.widgets.n1N12Input33Input = self.root:getChildByPath("n1.n12.m2_input33.m1_input")
  self.widgets.input33 = self.root:getChildByPath("n1.n12.m2_input33")
  self.widgets.n1N12Input13Input = self.root:getChildByPath("n1.n12.m2_input13.m1_input")
  self.widgets.input13 = self.root:getChildByPath("n1.n12.m2_input13")
  self.widgets.n1N12Input21Input = self.root:getChildByPath("n1.n12.m2_input21.m1_input")
  self.widgets.input21 = self.root:getChildByPath("n1.n12.m2_input21")
  self.widgets.n1N12Input32Input = self.root:getChildByPath("n1.n12.m2_input32.m1_input")
  self.widgets.input32 = self.root:getChildByPath("n1.n12.m2_input32")
  self.widgets.n1Submit = self.root:getChildByPath("n1.submit")
  self.widgets.n1N14 = self.root:getChildByPath("n1.n14")
end
