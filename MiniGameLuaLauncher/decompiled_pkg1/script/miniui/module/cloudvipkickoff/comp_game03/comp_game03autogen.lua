local Comp_Game03AutoGen = Class("Comp_Game03AutoGen", ClassList.MiniUICommonNodeClass)
local Comp_Game03Ctrl, Comp_Game03Model, Comp_Game03View = GetInst("MiniUIManager"):GetMVC("Comp_Game03AutoGen")

function Comp_Game03AutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("Comp_Game03AutoGen", {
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

function Comp_Game03AutoGen:onShow()
  self.ctrl:Refresh()
end

function Comp_Game03AutoGen:onHide()
  self.ctrl:Reset()
end

function Comp_Game03AutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function Comp_Game03Ctrl:RegisterUIEvents()
end

function Comp_Game03View:GetHandleNodes()
  self.widgets = {}
  self.widgets.title_info01 = self.root:getChild("m1_title_info01")
end
