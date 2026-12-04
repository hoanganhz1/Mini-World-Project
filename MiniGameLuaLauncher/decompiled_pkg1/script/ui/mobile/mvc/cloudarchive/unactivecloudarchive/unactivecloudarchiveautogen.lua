local UnactiveCloudArchiveAutoGen = Class("UnactiveCloudArchiveAutoGen", ClassList.MiniUICommonNodeClass)

function UnactiveCloudArchiveAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("UnactiveCloudArchiveAutoGen", {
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
  self.enableEscapeClose = true
end

function UnactiveCloudArchiveAutoGen:onShow()
  self.ctrl:Refresh()
end

function UnactiveCloudArchiveAutoGen:onHide()
  if self.ctrl then
    self.ctrl:Reset()
  end
end

function UnactiveCloudArchiveAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end
