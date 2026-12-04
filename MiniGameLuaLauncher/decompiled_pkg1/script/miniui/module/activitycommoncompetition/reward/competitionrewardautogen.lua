local autoGen = Class("CompetitionRewardAutoGen", ClassList.MiniUICommonNodeClass)

function autoGen:init(param)
  self.super:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC(self.className, {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl:Start()
    self.ctrl:RegisterUIEvent()
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
  self.firstInit = 0
end

function autoGen:onShow()
  self.ctrl:onShow()
  self.ctrl:refreshList()
end
