local ComeBackAutoGen = Class("ComeBackAutoGen", ClassList.MiniUICommonNodeClass)
local ComeBackCtrl, ComeBackModel, ComeBackView = GetInst("MiniUIManager"):GetMVC("ComeBackAutoGen")

function ComeBackAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("ComeBackAutoGen", {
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

function ComeBackAutoGen:onShow()
  self.ctrl:Refresh()
end

function ComeBackAutoGen:onHide()
  self.ctrl:Reset()
end

function ComeBackAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function ComeBackCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_go, UIEventType_Click, function(obj, context)
    if self.Btn_goClick then
      self:Btn_goClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close, UIEventType_Click, function(obj, context)
    if self.Btn_closeClick then
      self:Btn_closeClick(obj, context)
    end
  end)
end

function ComeBackView:GetHandleNodes()
  self.root:SetFrameStrata(FS_HIGH)
  self.root:SetFrameLevel(5002)
  self.widgets = {}
  self.widgets.btn_go = self.root:getChild("btn_go")
  self.widgets.btn_close = self.root:getChild("btn_close")
  self.widgets.loader_bg = self.root:getChild("loader_bg")
end
