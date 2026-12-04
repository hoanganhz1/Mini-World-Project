local EditScriptAutoGen = ClassEx("EditScriptAutoGen", ClassList.MiniUICommonNodeClass)

function EditScriptAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("EditScriptAutoGen", {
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

function EditScriptAutoGen:onShow()
  self.ctrl:Refresh()
end

function EditScriptAutoGen:onHide()
  self.ctrl:Reset()
end

function EditScriptAutoGen:onRemove()
  self.ctrl:Reset()
  self.ctrl:OnRemove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end
