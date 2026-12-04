local autoGen = Class("CompetitionLotteryAutoGen", ClassList.MiniUICommonNodeClass)

function autoGen:init(param)
  self.super:init(param)
  print("autoGen init")
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC(self.className, {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl:Start()
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
  print("autoGen init complete", param)
  self.firstInit = 0
end

function autoGen:onShow()
  self.super:onShow()
  self.ctrl:Refresh()
  self.ctrl:OnShow()
end

function autoGen:onHide()
  self.super:onHide()
end

function autoGen:onRemove()
  self.super:onRemove()
  self.ctrl:OnRemove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end
