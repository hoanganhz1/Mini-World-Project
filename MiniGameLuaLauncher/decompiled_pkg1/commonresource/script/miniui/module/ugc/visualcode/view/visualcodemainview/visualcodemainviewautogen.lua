local VisualCodeMainViewAutoGen = Class("VisualCodeMainViewAutoGen", ClassList.MiniUICommonNodeClass)
local VisualCodeMainViewCtrl, VisualCodeMainViewModel, VisualCodeMainViewView = GetInst("MiniUIManager"):GetMVC("VisualCodeMainViewAutoGen")

function VisualCodeMainViewAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("VisualCodeMainViewAutoGen", {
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

function VisualCodeMainViewAutoGen:onShow()
  self.ctrl:Refresh()
end

function VisualCodeMainViewAutoGen:onHide()
  self.ctrl:Reset()
end

function VisualCodeMainViewAutoGen:onRemove()
  self.ctrl:Reset()
  self.ctrl:OnRemove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function VisualCodeMainViewCtrl:RegisterUIEvents()
end

function VisualCodeMainViewView:GetHandleNodes()
  self.widgets = {}
end
