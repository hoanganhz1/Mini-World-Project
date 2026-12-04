local CustomModelAutoGen = Class("CustomModelAutoGen", ClassList.MiniUICommonNodeClass)
local CustomModelCtrl, CustomModelModel, CustomModelView = GetInst("MiniUIManager"):GetMVC("CustomModelAutoGen")

function CustomModelAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("CustomModelAutoGen", {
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

function CustomModelAutoGen:onShow()
  self.ctrl:Refresh()
end

function CustomModelAutoGen:onHide()
  self.ctrl:Reset()
end

function CustomModelAutoGen:onRemove()
  self.ctrl:Reset()
  self.ctrl:onRemove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function CustomModelCtrl:RegisterUIEvents()
end

function CustomModelView:GetHandleNodes()
end
