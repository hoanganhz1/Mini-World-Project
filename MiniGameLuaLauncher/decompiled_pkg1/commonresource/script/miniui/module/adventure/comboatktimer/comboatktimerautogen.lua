local ComboAtkTimerAutoGen = Class("ComboAtkTimerAutoGen", ClassList.MiniUICommonNodeClass)

function ComboAtkTimerAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("ComboAtkTimerAutoGen", {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl:Start()
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
  self.firstInit = 0
end

function ComboAtkTimerAutoGen:onShow()
  self.ctrl:Refresh()
end

function ComboAtkTimerAutoGen:onHide()
  self.ctrl:Reset()
end

function ComboAtkTimerAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function ComboAtkTimerAutoGen:onRenew()
  self.ctrl:onRenew()
end

return ComboAtkTimerAutoGen
