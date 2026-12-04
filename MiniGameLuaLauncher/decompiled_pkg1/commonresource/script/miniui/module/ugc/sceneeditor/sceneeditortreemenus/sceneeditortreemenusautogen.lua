local SceneEditorTreeMenusAutoGen = Class("SceneEditorTreeMenusAutoGen", ClassList.MiniUICommonNodeClass)
local SceneEditorTreeMenusCtrl, SceneEditorTreeMenusModel, SceneEditorTreeMenusView = GetInst("MiniUIManager"):GetMVC("SceneEditorTreeMenusAutoGen")

function SceneEditorTreeMenusAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("SceneEditorTreeMenusAutoGen", {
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

function SceneEditorTreeMenusAutoGen:onShow()
  self.ctrl:Refresh()
end

function SceneEditorTreeMenusAutoGen:onHide()
  self.ctrl:Reset()
end

function SceneEditorTreeMenusAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function SceneEditorTreeMenusCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mask, UIEventType_Click, function(obj, context)
    if self.MaskClick then
      self:MaskClick(obj, context)
    end
  end)
end

function SceneEditorTreeMenusView:GetHandleNodes()
  self.widgets = {}
  self.widgets.mask = self.root:getChild("mask")
end
