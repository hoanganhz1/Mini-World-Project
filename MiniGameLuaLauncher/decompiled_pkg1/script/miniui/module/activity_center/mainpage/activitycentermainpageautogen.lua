local activityCenterMainPageAutoGen = Class("activityCenterMainPageAutoGen", ClassList.MiniUICommonNodeClass)

function activityCenterMainPageAutoGen:init(param)
  self.super:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("activityCenterMainPageAutoGen", {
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

function activityCenterMainPageAutoGen:onShow()
  self.super:onShow()
  self.ctrl:OnShow()
  self.ctrl:Refresh()
end

function activityCenterMainPageAutoGen:onHide()
  self.super:onHide()
  self.ctrl:Reset()
end

function activityCenterMainPageAutoGen:onRemove()
  self.super:onRemove()
  self.ctrl:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end
