local CreateServer_RenameAutoGen = Class("CreateServer_RenameAutoGen", ClassList.MiniUICommonNodeClass)
local CreateServer_RenameCtrl, CreateServer_RenameModel, CreateServer_RenameView = GetInst("MiniUIManager"):GetMVC("CreateServer_RenameAutoGen")

function CreateServer_RenameAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("CreateServer_RenameAutoGen", {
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

function CreateServer_RenameAutoGen:onShow()
  self.ctrl:Refresh()
end

function CreateServer_RenameAutoGen:onHide()
  self.ctrl:Reset()
end

function CreateServer_RenameAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function CreateServer_RenameCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close, UIEventType_Click, function(obj, context)
    if self.Btn_closeClick then
      self:Btn_closeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_ok, UIEventType_Click, function(obj, context)
    if self.Btn_okClick then
      self:Btn_okClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.input_name, UIEventType_TextChange, function(obj, context)
    if self.InputName_TextChange then
      self:InputName_TextChange(obj, context)
    end
  end)
end

function CreateServer_RenameView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_close = self.root:getChild("btn_close")
  self.widgets.btn_ok = self.root:getChild("btn_ok")
  self.widgets.input_name = self.root:getChild("input_name")
end
