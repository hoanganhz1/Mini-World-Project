local AIEditorMainAutoGen = Class("AIEditorMainAutoGen", ClassList.MiniUICommonNodeClass)
local AIEditorMainCtrl, AIEditorMainModel, AIEditorMainView = GetInst("MiniUIManager"):GetMVC("AIEditorMainAutoGen")

function AIEditorMainAutoGen:init(param)
  if self.firstInit == nil then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("AIEditorMainAutoGen", {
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

function AIEditorMainAutoGen:onShow()
  self.ctrl:Refresh()
end

function AIEditorMainAutoGen:onHide()
  self.ctrl:Reset()
end

function AIEditorMainAutoGen:onRemove()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function AIEditorMainCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.globalIcon, UIEventType_Click, function(obj, context)
    if self.GlobalIconClick then
      self:GlobalIconClick(obj, context)
    end
  end)
end

function AIEditorMainView:GetHandleNodes()
  self.widgets = {}
end
