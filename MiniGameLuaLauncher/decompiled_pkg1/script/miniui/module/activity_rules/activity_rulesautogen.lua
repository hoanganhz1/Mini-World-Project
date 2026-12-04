local activity_rulesAutoGen = Class("activity_rulesAutoGen", ClassList.MiniUICommonNodeClass)
local activity_rulesCtrl, activity_rulesModel, activity_rulesView = GetInst("MiniUIManager"):GetMVC("activity_rulesAutoGen")

function activity_rulesAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("activity_rulesAutoGen", {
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

function activity_rulesAutoGen:onShow()
  self.ctrl:Refresh()
end

function activity_rulesAutoGen:onHide()
  self.ctrl:Reset()
end

function activity_rulesAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function activity_rulesCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n1, UIEventType_Click, function(obj, context)
    if self.N1Click then
      self:N1Click(obj, context)
    end
  end)
end

function activity_rulesView:GetHandleNodes()
  self.widgets = {}
  self.widgets.n1 = self.root:getChild("n1")
  self.widgets.langCtrl = self.root:getController("lang_ctrl")
end
