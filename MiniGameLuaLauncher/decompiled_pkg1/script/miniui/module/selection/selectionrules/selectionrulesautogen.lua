local selectionRulesAutoGen = Class("selectionRulesAutoGen", ClassList.MiniUICommonNodeClass)
local selectionRulesCtrl, selectionRulesModel, selectionRulesView = GetInst("MiniUIManager"):GetMVC("selectionRulesAutoGen")

function selectionRulesAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("selectionRulesAutoGen", {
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

function selectionRulesAutoGen:onShow()
  self.ctrl:Refresh()
end

function selectionRulesAutoGen:onHide()
  self.ctrl:Reset()
end

function selectionRulesAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function selectionRulesCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnClose, UIEventType_Click, function(obj, context)
    if self.BtnCloseClick then
      self:BtnCloseClick(obj, context)
    end
  end)
end

function selectionRulesView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btnClose = self.root:getChild("btnClose")
  self.widgets.txtTitle = self.root:getChild("txtTitle")
  self.widgets.txtRule1 = self.root:getChild("txtRule1")
  self.widgets.txtRule2 = self.root:getChild("txtRule2")
  self.widgets.txtRule3 = self.root:getChild("txtRule3")
  self.widgets.txtRule4 = self.root:getChild("txtRule4")
  self.widgets.txtRule5 = self.root:getChild("txtRule5")
  self.widgets.txtRule6 = self.root:getChild("txtRule6")
  self.widgets.txtRule7 = self.root:getChild("txtRule7")
  self.widgets.imgRule7 = self.root:getChild("imgRule7")
end
