local Comp_Game02AutoGen = Class("Comp_Game02AutoGen", ClassList.MiniUICommonNodeClass)
local Comp_Game02Ctrl, Comp_Game02Model, Comp_Game02View = GetInst("MiniUIManager"):GetMVC("Comp_Game02AutoGen")

function Comp_Game02AutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("Comp_Game02AutoGen", {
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

function Comp_Game02AutoGen:onShow()
  self.ctrl:Refresh()
end

function Comp_Game02AutoGen:onHide()
  self.ctrl:Reset()
end

function Comp_Game02AutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function Comp_Game02Ctrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_sy, UIEventType_Click, function(obj, context)
    if self.Btn_syClick then
      self:Btn_syClick(obj, context)
    end
  end)
end

function Comp_Game02View:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_sy = self.root:getChild("btn_sy")
  self.widgets.title_info01 = self.root:getChild("m1_title_info01")
end
