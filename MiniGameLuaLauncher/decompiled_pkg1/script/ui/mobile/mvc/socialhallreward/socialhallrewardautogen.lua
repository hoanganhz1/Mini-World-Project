local SocialHallRewardAutoGen = Class("SocialHallRewardAutoGen", ClassList.MiniUICommonNodeClass)

function SocialHallRewardAutoGen:init(param)
  self.super:init(param)
  if not self.firstInit then
    self.firstInit = true
    self.ctrl = GetInst("MiniUIManager"):InstMVC(self.className, {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl:RegisterUIEvents()
    self.ctrl:Start()
  end
  if param then
    self.ctrl.model:SetIncomingParam(param)
  end
end

function SocialHallRewardAutoGen:onShow()
  self.super:onShow()
  self.ctrl:Refresh()
  self.ctrl:OnShow()
  HideNoTransparentLoadLoop()
end

function SocialHallRewardAutoGen:onHide()
  self.super:onHide()
  self.ctrl:Reset()
end

function SocialHallRewardAutoGen:onRemove()
  self.super:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end
