local CreateServer_StatusAutoGen = Class("CreateServer_StatusAutoGen", ClassList.MiniUICommonNodeClass)
local CreateServer_StatusCtrl, CreateServer_StatusModel, CreateServer_StatusView = GetInst("MiniUIManager"):GetMVC("CreateServer_StatusAutoGen")

function CreateServer_StatusAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("CreateServer_StatusAutoGen", {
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

function CreateServer_StatusAutoGen:onShow()
  self.ctrl:Refresh()
end

function CreateServer_StatusAutoGen:onHide()
  self.ctrl:Reset()
end

function CreateServer_StatusAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function CreateServer_StatusCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.check1, UIEventType_Click, function(obj, context)
    if self.Check1Click then
      self:Check1Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.check2, UIEventType_Click, function(obj, context)
    if self.Check2Click then
      self:Check2Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_switch, UIEventType_Click, function(obj, context)
    if self.Btn_switchClick then
      self:Btn_switchClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_modify, UIEventType_Click, function(obj, context)
    if self.Btn_modifyClick then
      self:Btn_modifyClick(obj, context)
    end
  end)
end

function CreateServer_StatusView:GetHandleNodes()
  self.widgets = {}
  self.widgets.check1 = self.root:getChild("check1")
  self.widgets.check2 = self.root:getChild("check2")
  self.widgets.btn_switch = self.root:getChild("btn_switch")
  self.widgets.btn_modify = self.root:getChild("btn_modify")
end
