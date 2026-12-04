local zhongzhongyijiAutoGen = Class("zhongzhongyijiAutoGen", ClassList.MiniUICommonNodeClass)
local zhongzhongyijiCtrl, zhongzhongyijiModel, zhongzhongyijiView = GetInst("MiniUIManager"):GetMVC("zhongzhongyijiAutoGen")

function zhongzhongyijiAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("zhongzhongyijiAutoGen", {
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

function zhongzhongyijiAutoGen:onShow()
  self.ctrl:Refresh()
end

function zhongzhongyijiAutoGen:onHide()
  self.ctrl:Reset()
end

function zhongzhongyijiAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function zhongzhongyijiCtrl:RegisterUIEvents()
end

function zhongzhongyijiView:GetHandleNodes()
  self.widgets = {}
end
