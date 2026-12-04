local flowAutoGen = Class("flowAutoGen", ClassList.MiniUICommonNodeClass)
local flowCtrl, flowModel, flowView = GetInst("MiniUIManager"):GetMVC("flowAutoGen")

function flowAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("flowAutoGen", {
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

function flowAutoGen:onShow()
  self.ctrl:Refresh()
end

function flowAutoGen:onHide()
  self.ctrl:Reset()
end

function flowAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function flowCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.frame2CloseButton, UIEventType_Click, function(obj, context)
    if self.Frame2CloseButtonClick then
      self:Frame2CloseButtonClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_flow_unicom, UIEventType_Click, function(obj, context)
    if self.Btn_flow_unicomClick then
      self:Btn_flow_unicomClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_flow_mobile, UIEventType_Click, function(obj, context)
    if self.Btn_flow_mobileClick then
      self:Btn_flow_mobileClick(obj, context)
    end
  end)
end

function flowView:GetHandleNodes()
  self.widgets = {}
  self.widgets.frame2CloseButton = self.root:getChildByPath("frame2.closeButton")
  self.widgets.btn_flow_unicom = self.root:getChild("btn_flow_unicom")
  self.widgets.btn_flow_mobile = self.root:getChild("btn_flow_mobile")
end

return flowAutoGen
