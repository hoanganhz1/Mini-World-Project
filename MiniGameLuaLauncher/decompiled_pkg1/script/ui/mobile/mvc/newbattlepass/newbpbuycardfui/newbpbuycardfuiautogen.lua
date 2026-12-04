local NewBPBuyCardFuiAutogen = Class("NewBPBuyCardFuiAutoGen", ClassList.MiniUICommonNodeClass)

function NewBPBuyCardFuiAutogen:init(param)
  param = param or {}
  MiniLog("NewBPBuyCardFuiAutogen init start")
  self.super:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("NewBPBuyCardFuiAutoGen", {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    MiniLog("NewBPBuyCardFuiAutogen InstMVC complete")
    self.ctrl:Start()
    MiniLog("NewBPBuyCardFuiAutogen self.ctrl:Start() complete")
    self.ctrl:RegisterUIEvents()
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
  self.firstInit = 0
  self.enableEscapeClose = true
end

function NewBPBuyCardFuiAutogen:onShow()
  self.super:onShow()
  self.ctrl:onShow()
  self.ctrl:Refresh()
end

function NewBPBuyCardFuiAutogen:onHide()
  self.super:onHide()
  self.ctrl:Reset()
end

function NewBPBuyCardFuiAutogen:onRemove()
  self.super:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end
