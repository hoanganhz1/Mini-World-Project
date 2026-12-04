local CommonTipsAutoGen = Class("CommonTipsAutoGen", ClassList.MiniUICommonNodeClass)
local CommonTipsCtrl, CommonTipsModel, CommonTipsView = GetInst("MiniUIManager"):GetMVC("CommonTipsAutoGen")

function CommonTipsAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("CommonTipsAutoGen", {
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

function CommonTipsAutoGen:onShow()
  self.ctrl:Refresh()
end

function CommonTipsAutoGen:onHide()
  self.ctrl:Reset()
end

function CommonTipsAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function CommonTipsCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn, UIEventType_Click, function(obj, context)
    if self.BtnClick then
      self:BtnClick(obj, context)
    end
  end)
end

function CommonTipsView:GetHandleNodes()
  self.widgets = {}
  self.widgets.title = self.root:getChild("m2_title")
  self.widgets.btn = self.root:getChild("m2_btn")
  self.widgets.tips = self.root:getChild("m2_Tips")
end
