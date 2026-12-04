local ResourceSidebarAutoGen = Class("ResourceSidebarAutoGen", ClassList.MiniUICommonNodeClass)
local ResourceSidebarCtrl, ResourceSidebarModel, ResourceSidebarView = GetInst("MiniUIManager"):GetMVC("ResourceSidebarAutoGen")

function ResourceSidebarAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("ResourceSidebarAutoGen", {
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

function ResourceSidebarAutoGen:onShow()
  self.ctrl:Refresh()
end

function ResourceSidebarAutoGen:onHide()
  self.ctrl:Reset()
  self.ctrl.model:SetIncomingParam({})
end

function ResourceSidebarAutoGen:onRemove()
  self.ctrl:Reset()
  self.ctrl:onRemove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function ResourceSidebarCtrl:RegisterUIEvents()
end

function ResourceSidebarView:GetHandleNodes()
end
