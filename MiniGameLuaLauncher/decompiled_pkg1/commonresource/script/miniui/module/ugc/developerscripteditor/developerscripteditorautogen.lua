local DeveloperScriptEditorAutoGen = Class("DeveloperScriptEditorAutoGen", ClassList.MiniUICommonNodeClass)
local DeveloperScriptEditorCtrl, DeveloperScriptEditorModel, DeveloperScriptEditorView = GetInst("MiniUIManager"):GetMVC("DeveloperScriptEditorAutoGen")

function DeveloperScriptEditorAutoGen:init(param)
  if self.firstInit == nil then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("DeveloperScriptEditorAutoGen", {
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

function DeveloperScriptEditorAutoGen:onShow()
  self.ctrl:Refresh()
end

function DeveloperScriptEditorAutoGen:onHide()
  self.ctrl:Reset()
end

function DeveloperScriptEditorAutoGen:onRemove()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function DeveloperScriptEditorCtrl:RegisterUIEvents()
end

function DeveloperScriptEditorView:GetHandleNodes()
end
