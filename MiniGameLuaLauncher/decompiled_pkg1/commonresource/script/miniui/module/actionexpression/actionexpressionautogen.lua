local actionExpressionAutoGen = Class("actionExpressionAutoGen", ClassList.MiniUICommonNodeClass)
local actionExpressionCtrl, actionExpressionModel, actionExpressionView = GetInst("MiniUIManager"):GetMVC("actionExpressionAutoGen")

function actionExpressionAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("actionExpressionAutoGen", {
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

function actionExpressionAutoGen:onShow()
  self.ctrl:Refresh()
end

function actionExpressionAutoGen:onHide()
  self.ctrl:Reset()
end

function actionExpressionAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function actionExpressionCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_empty, UIEventType_Click, function(obj, context)
    if self.Btn_emptyClick then
      self:Btn_emptyClick(obj, context)
    end
  end)
end

function actionExpressionView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_empty = self.root:getChild("btn_empty")
end

return actionExpressionAutoGen
