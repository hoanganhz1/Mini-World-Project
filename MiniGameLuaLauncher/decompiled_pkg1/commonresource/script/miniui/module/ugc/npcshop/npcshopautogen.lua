local NpcShopAutoGen = ClassEx("NpcShopAutoGen", ClassList.MiniUICommonNodeClass)

function NpcShopAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("NpcShopAutoGen", {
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

function NpcShopAutoGen:onShow()
  self.ctrl:Refresh()
end

function NpcShopAutoGen:onHide()
  self.ctrl:Reset()
end

function NpcShopAutoGen:onRemove()
  self.ctrl:Reset()
  self.ctrl:OnRemove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end
