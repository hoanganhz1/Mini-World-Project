local SocialHallPuzzleAutoGen = Class("SocialHallPuzzleAutoGen", ClassList.MiniUICommonNodeClass)

function SocialHallPuzzleAutoGen:init(param)
  self.super:init(param)
  MiniLog("SocialHallPuzzleAutoGen:init")
  if not self.firstInit then
    self.firstInit = true
    self.ctrl = GetInst("MiniUIManager"):InstMVC(self.className, {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl:RegisterUIEvents()
    self.ctrl:Start()
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
end

function SocialHallPuzzleAutoGen:onShow()
  self.super:onShow()
  self.ctrl:Refresh()
  self.ctrl:OnShow()
end

function SocialHallPuzzleAutoGen:onHide()
  self.super:onHide()
  self.ctrl:Reset()
end

function SocialHallPuzzleAutoGen:onRemove()
  self.super:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end
