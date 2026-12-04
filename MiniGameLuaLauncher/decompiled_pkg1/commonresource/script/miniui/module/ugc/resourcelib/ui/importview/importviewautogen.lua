local importViewAutoGen = Class("importViewAutoGen", ClassList.MiniUICommonNodeClass)
local importViewCtrl, importViewModel, importViewView = GetInst("MiniUIManager"):GetMVC("importViewAutoGen")

function importViewAutoGen:init(param)
  if self.firstInit == nil then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("importViewAutoGen", {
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

function importViewAutoGen:onShow()
  self.ctrl:Refresh()
end

function importViewAutoGen:onHide()
  self.ctrl:Reset()
end

function importViewAutoGen:onRemove()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function importViewCtrl:RegisterUIEvents()
end

function importViewView:GetHandleNodes()
  self.widgets = {}
end
