local ToolsBarAutoGen = Class("ToolsBarAutoGen", ClassList.MiniUICommonNodeClass)
local ToolsBarCtrl, MaskModel, ToolsBarView = GetInst("MiniUIManager"):GetMVC("ToolsBarAutoGen")

function ToolsBarAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("ToolsBarAutoGen", {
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

function ToolsBarAutoGen:onShow()
  self.ctrl:Refresh()
end

function ToolsBarAutoGen:onHide()
  self.ctrl:Reset()
end

function ToolsBarAutoGen:onRemove()
  self.ctrl:Reset()
  self.ctrl:OnRemove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function ToolsBarCtrl:RegisterUIEvents()
end

function ToolsBarView:GetHandleNodes()
  self.widgets = {}
end
