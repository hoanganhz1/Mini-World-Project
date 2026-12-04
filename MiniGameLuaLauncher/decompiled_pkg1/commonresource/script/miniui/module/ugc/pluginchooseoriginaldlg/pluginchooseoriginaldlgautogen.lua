local PluginChooseOriginalDlgAutoGen = Class("PluginChooseOriginalDlgAutoGen", ClassList.MiniUICommonNodeClass)
local PluginChooseOriginalDlgCtrl, PluginChooseOriginalDlgModel, PluginChooseOriginalDlgView = GetInst("MiniUIManager"):GetMVC("PluginChooseOriginalDlgAutoGen")

function PluginChooseOriginalDlgAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("PluginChooseOriginalDlgAutoGen", {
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

function PluginChooseOriginalDlgAutoGen:onShow()
  self.ctrl:Refresh()
end

function PluginChooseOriginalDlgAutoGen:onHide()
  self.ctrl:Reset()
end

function PluginChooseOriginalDlgAutoGen:onRemove()
  self.ctrl:Reset()
  self.ctrl:onRemove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function PluginChooseOriginalDlgCtrl:RegisterUIEvents()
end

function PluginChooseOriginalDlgView:GetHandleNodes()
end
