local InspectorMainAutoGen = Class("InspectorMainAutoGen", ClassList.MiniUICommonNodeClass)
local InspectorMainCtrl, InspectorMainModel, InspectorMainView = GetInst("MiniUIManager"):GetMVC("InspectorMainAutoGen")

function InspectorMainAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("InspectorMainAutoGen", {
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

function InspectorMainAutoGen:onShow()
  self.ctrl:Refresh()
end

function InspectorMainAutoGen:onHide()
  self.ctrl:Reset()
end

function InspectorMainAutoGen:onRemove()
  self.ctrl:Reset()
  self.ctrl:onRemove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function InspectorMainCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close, UIEventType_Click, function(obj, context)
    SceneEditorUIInterface:HideInspector()
  end)
end

function InspectorMainView:GetHandleNodes()
  self.widgets = {}
  self.widgets.text_name = self.root:getChild("text_name")
  self.widgets.node_active = self.root:getChild("node_active")
  self.widgets.list_component = self.root:getChild("list_component")
  self.widgets.btn_close = self.root:getChild("btn_close")
end
