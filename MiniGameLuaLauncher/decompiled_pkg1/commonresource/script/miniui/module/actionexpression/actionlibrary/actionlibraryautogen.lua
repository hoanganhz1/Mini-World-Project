local actionLibraryAutoGen = Class("actionLibraryAutoGen", ClassList.MiniUICommonNodeClass)
local actionLibraryCtrl, actionLibraryModel, actionLibraryView = GetInst("MiniUIManager"):GetMVC("actionLibraryAutoGen")

function actionLibraryAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("actionLibraryAutoGen", {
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

function actionLibraryAutoGen:onShow()
  self.ctrl:Refresh()
end

function actionLibraryAutoGen:onHide()
  self.ctrl:Reset()
end

function actionLibraryAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function actionLibraryCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close, UIEventType_Click, function(obj, context)
    if self.Btn_closeClick then
      self:Btn_closeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_empty, UIEventType_Click, function(obj, context)
    if self.Btn_emptyClick then
      self:Btn_emptyClick(obj, context)
    end
  end)
end

function actionLibraryView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_close = self.root:getChild("btn_close")
  self.widgets.list_select = self.root:getChild("list_select")
  self.widgets.btn_empty = self.root:getChild("btn_empty")
end

return actionLibraryAutoGen
