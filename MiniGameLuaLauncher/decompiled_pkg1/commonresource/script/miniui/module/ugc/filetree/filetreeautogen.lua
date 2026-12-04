local FileTreeAutoGen = Class("FileTreeAutoGen", ClassList.MiniUICommonNodeClass)
local FileTreeCtrl, FileTreeModel, FileTreeView = GetInst("MiniUIManager"):GetMVC("FileTreeAutoGen")

function FileTreeAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("FileTreeAutoGen", {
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

function FileTreeAutoGen:onShow()
  self.ctrl:Refresh()
end

function FileTreeAutoGen:onHide()
  self.ctrl:Reset()
end

function FileTreeAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end
