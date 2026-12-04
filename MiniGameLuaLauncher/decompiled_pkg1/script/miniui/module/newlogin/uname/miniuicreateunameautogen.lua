local MiniUICreateUnameAutoGen = Class("MiniUICreateUnameAutoGen", ClassList.MiniUICommonNodeClass)

function MiniUICreateUnameAutoGen:init(param)
  self.super.init(self, param)
  if not self.firstInit then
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
  self.firstInit = true
  self.enableEscapeClose = true
end

function MiniUICreateUnameAutoGen:ShowDelay(delay)
  local _delay = delay or 0
  self.ctrl:ShowNode(false)
  threadpool:work(function()
    threadpool:wait(0)
    threadpool:wait(_delay)
    self.ctrl:ShowNode(true)
  end)
end

function MiniUICreateUnameAutoGen:onShow()
  self.super:onShow()
  self.ctrl:Refresh()
  self.ctrl:OnShow()
end

function MiniUICreateUnameAutoGen:onHide()
  self.super:onHide()
  self.ctrl:Reset()
end

function MiniUICreateUnameAutoGen:onRemove()
  self.super:onRemove()
  self.ctrl:OnRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end
