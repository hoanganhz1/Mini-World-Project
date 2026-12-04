local VarlibPreviewAutoGen = Class("VarlibPreviewAutoGen", ClassList.MiniUICommonNodeClass)

function VarlibPreviewAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("VarlibPreviewAutoGen", {
      incomingParam = param,
      root = self.rootNode
    })
    self.ctrl:Start()
    self.ctrl:RegisterEvent()
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
  self.firstInit = 0
end

function VarlibPreviewAutoGen:onShow()
  self.ctrl:Refresh()
end

function VarlibPreviewAutoGen:onHide()
  self.ctrl:Reset()
end

function VarlibPreviewAutoGen:onRemove()
  self.ctrl:Reset()
  self.ctrl:OnRemove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end
