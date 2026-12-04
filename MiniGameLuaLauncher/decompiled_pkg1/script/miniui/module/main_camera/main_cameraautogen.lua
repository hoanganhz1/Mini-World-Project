local main_cameraAutoGen = Class("main_cameraAutoGen", ClassList.MiniUICommonNodeClass)
local main_cameraCtrl, main_cameraModel, main_cameraView = GetInst("MiniUIManager"):GetMVC("main_cameraAutoGen")

function main_cameraAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("main_cameraAutoGen", {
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

function main_cameraAutoGen:onShow()
  self.ctrl:Refresh()
end

function main_cameraAutoGen:onHide()
  self.ctrl:Reset()
  self.ctrl:onHide()
end

function main_cameraAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function main_cameraCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close, UIEventType_Click, function(obj, context)
    if self.Btn_closeClick then
      self:Btn_closeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_photograph, UIEventType_Click, function(obj, context)
    if self.Btn_photographClick then
      self:Btn_photographClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_mainperspective_h, UIEventType_Click, function(obj, context)
    if self.Btn_mainperspective_hClick then
      self:Btn_mainperspective_hClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_backview_n, UIEventType_Click, function(obj, context)
    if self.Btn_backview_nClick then
      self:Btn_backview_nClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_lookdown_n, UIEventType_Click, function(obj, context)
    if self.Btn_lookdown_nClick then
      self:Btn_lookdown_nClick(obj, context)
    end
  end)
end

function main_cameraView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_close = self.root:getChild("btn_close")
  self.widgets.btn_photograph = self.root:getChild("btn_photograph")
  self.widgets.btn_mainperspective_h = self.root:getChild("btn_mainperspective_h")
  self.widgets.btn_backview_n = self.root:getChild("btn_backview_n")
  self.widgets.btn_lookdown_n = self.root:getChild("btn_lookdown_n")
end

return main_cameraAutoGen
