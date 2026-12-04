local main_minimapAutoGen = ClassEx("main_minimapAutoGen", ClassList.MiniUICommonNodeClass)
local main_minimapCtrl, main_minimapModel, main_minimapView = GetInst("MiniUIManager"):GetMVC("main_minimapAutoGen")

function main_minimapAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("main_minimapAutoGen", {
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

function main_minimapAutoGen:onShow()
  self.ctrl:Refresh()
end

function main_minimapAutoGen:onHide()
end

function main_minimapAutoGen:onRemove()
  self.ctrl:OnRemove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function main_minimapCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_n, UIEventType_Click, function(obj, context)
    if self.Btn_nClick then
      self:Btn_nClick(obj, context)
    end
  end)
end

function main_minimapView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_n = self.root:getChild("btn_n")
end
