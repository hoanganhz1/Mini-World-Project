local DevToolsAutoGen = Class("DevToolsAutoGen", ClassList.MiniUICommonNodeClass)
local DevToolsCtrl, DevToolsModel, DevToolsView = GetInst("MiniUIManager"):GetMVC("DevToolsAutoGen")

function DevToolsAutoGen:init(param)
  if self.firstInit == nil then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("DevToolsAutoGen", {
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

function DevToolsAutoGen:onShow()
  self.ctrl:Refresh()
end

function DevToolsAutoGen:onHide()
  self.ctrl:Reset()
end

function DevToolsAutoGen:onRemove()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function DevToolsCtrl:RegisterUIEvents()
end

function DevToolsView:GetHandleNodes()
end
