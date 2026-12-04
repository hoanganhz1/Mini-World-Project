local CreateServer_DefaultAutoGen = Class("CreateServer_DefaultAutoGen", ClassList.MiniUICommonNodeClass)
local CreateServer_DefaultCtrl, CreateServer_DefaultModel, CreateServer_DefaultView = GetInst("MiniUIManager"):GetMVC("CreateServer_DefaultAutoGen")

function CreateServer_DefaultAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("CreateServer_DefaultAutoGen", {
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

function CreateServer_DefaultAutoGen:onShow()
  self.ctrl:Refresh()
end

function CreateServer_DefaultAutoGen:onHide()
  self.ctrl:Reset()
end

function CreateServer_DefaultAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function CreateServer_DefaultCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_createserver, UIEventType_Click, function(obj, context)
    if self.Btn_createserverClick then
      self:Btn_createserverClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close, UIEventType_Click, function(obj, context)
    if self.Btn_closeClick then
      self:Btn_closeClick(obj, context)
    end
  end)
end

function CreateServer_DefaultView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_createserver = self.root:getChild("btn_createserver")
  self.widgets.btn_close = self.root:getChild("btn_close")
end
