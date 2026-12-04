local CanvasMenuAutoGen = Class("CanvasMenuAutoGen", ClassList.MiniUICommonNodeClass)
local CanvasMenuCtrl, CanvasMenuModel, CanvasMenuView = GetInst("MiniUIManager"):GetMVC("CanvasMenuAutoGen")

function CanvasMenuAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("CanvasMenuAutoGen", {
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

function CanvasMenuAutoGen:onShow()
  self.ctrl:Refresh()
end

function CanvasMenuAutoGen:onHide()
  self.ctrl:Reset()
end

function CanvasMenuAutoGen:onRemove()
  self.ctrl:Reset()
  self.ctrl:OnRemove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function CanvasMenuCtrl:RegisterUIEvents()
end

function CanvasMenuView:GetHandleNodes()
  self.widgets = {}
  self.widgets.menusRename = self.root:getChildByPath("menus.rename")
  self.widgets.menusDelete = self.root:getChildByPath("menus.delete")
  self.widgets.menusCopy = self.root:getChildByPath("menus.copy")
  self.widgets.menuVisible = self.root:getChildByPath("menus.visible")
end
