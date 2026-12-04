local BotConversationsFrameAutoGen = Class("BotConversationsFrameAutoGen", ClassList.MiniUICommonNodeClass)

function BotConversationsFrameAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("BotConversationsFrameAutoGen", {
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

function BotConversationsFrameAutoGen:onShow()
  self.ctrl:Refresh()
end

function BotConversationsFrameAutoGen:onHide()
  self.ctrl:Reset()
  self:setOperateUI(false)
end

function BotConversationsFrameAutoGen:onRemove()
  self.ctrl:UnRegisterUIEvents()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
  self:setOperateUI(false)
end

return BotConversationsFrameAutoGen
