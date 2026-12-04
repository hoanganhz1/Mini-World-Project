local activity_revisitAutoGen = Class("activity_revisitAutoGen", ClassList.MiniUICommonNodeClass)
local activity_revisitCtrl, activity_revisitModel, activity_revisitView = GetInst("MiniUIManager"):GetMVC("activity_revisitAutoGen")

function activity_revisitAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("activity_revisitAutoGen", {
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

function activity_revisitAutoGen:onShow()
  print("invoke ctrl refresh ")
  self.ctrl:Refresh()
end

function activity_revisitAutoGen:onHide()
  self.ctrl:Reset()
end

function activity_revisitAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function activity_revisitView:GetHandleNodes()
  self.widgets = {}
  self.widgets.n1 = self.root:getChild("n1")
  self.widgets.n30 = self.root:getChild("n30")
  self.widgets.n31 = self.root:getChild("n31")
  self.widgets.langCtrl = self.root:getController("lang_ctrl")
end
