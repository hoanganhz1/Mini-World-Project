local commonHelpMainAutoGen = Class("commonHelpMainAutoGen", ClassList.MiniUICommonNodeClass)
local commonHelpMainCtrl, commonHelpMainModel, commonHelpMainView = GetInst("MiniUIManager"):GetMVC("commonHelpMainAutoGen")

function commonHelpMainAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("commonHelpMainAutoGen", {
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

function commonHelpMainAutoGen:onShow()
  self.ctrl:Refresh()
end

function commonHelpMainAutoGen:onHide()
  self.ctrl:Reset()
end

function commonHelpMainAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function commonHelpMainCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close, UIEventType_Click, function(obj, context)
    if self.Btn_closeClick then
      self:Btn_closeClick(obj, context)
    end
  end)
end

function commonHelpMainView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_close = self.root:getChild("btn_close")
end

return commonHelpMainAutoGen
