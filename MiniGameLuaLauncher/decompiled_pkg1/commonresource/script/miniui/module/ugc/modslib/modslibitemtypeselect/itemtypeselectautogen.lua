local ItemTypeSelectAutoGen = ClassEx("ItemTypeSelectAutoGen", ClassList.MiniUICommonNodeClass)

function ItemTypeSelectAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("ItemTypeSelectAutoGen", {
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

function ItemTypeSelectAutoGen:onShow()
  self.ctrl:Refresh()
end

function ItemTypeSelectAutoGen:onHide()
  self.ctrl:Reset()
end

function ItemTypeSelectAutoGen:onRemove()
  self.ctrl:Reset()
  self.ctrl:OnRemove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end
