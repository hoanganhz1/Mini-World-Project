local CreateServer_noticeAutoGen = Class("CreateServer_noticeAutoGen", ClassList.MiniUICommonNodeClass)
local CreateServer_noticeCtrl, CreateServer_noticeModel, CreateServer_noticeView = GetInst("MiniUIManager"):GetMVC("CreateServer_noticeAutoGen")

function CreateServer_noticeAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("CreateServer_noticeAutoGen", {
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

function CreateServer_noticeAutoGen:onShow()
  self.ctrl:Refresh()
end

function CreateServer_noticeAutoGen:onHide()
  self.ctrl:Reset()
end

function CreateServer_noticeAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function CreateServer_noticeCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close, UIEventType_Click, function(obj, context)
    if self.Btn_closeClick then
      self:Btn_closeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.check, UIEventType_Click, function(obj, context)
    if self.CheckClick then
      self:CheckClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_publish, UIEventType_Click, function(obj, context)
    if self.Btn_publishClick then
      self:Btn_publishClick(obj, context)
    end
  end)
end

function CreateServer_noticeView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_close = self.root:getChild("btn_close")
  self.widgets.check = self.root:getChild("check")
  self.widgets.btn_publish = self.root:getChild("btn_publish")
end
