local activityTreasureMainAutoGen = Class("activityTreasureMainAutoGen", ClassList.MiniUICommonNodeClass)

function activityTreasureMainAutoGen:init(param)
  self.super:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("activityTreasureMainAutoGen", {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl:Start()
    self.ctrl:RegisterUIEvents()
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
  self.firstInit = 0
end

function activityTreasureMainAutoGen:onShow()
  self.super:onShow()
  self.ctrl:Refresh()
  self.ctrl:OnShow()
end

function activityTreasureMainAutoGen:onHide()
  self.super:onHide()
  self.ctrl:Reset()
end

function activityTreasureMainAutoGen:onRemove()
  self.super:onRemove()
  self.ctrl:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end
