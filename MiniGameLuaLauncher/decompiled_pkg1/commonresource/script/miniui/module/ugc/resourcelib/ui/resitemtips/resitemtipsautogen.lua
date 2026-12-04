local ResItemTipsAutoGen = ClassEx("ResItemTipsAutoGen", ClassList.MiniUICommonNodeClass)
local ResItemTipsCtrl, ResItemTipsModel, ResItemTipsView = GetInst("MiniUIManager"):GetMVC("ResItemTipsAutoGen")

function ResItemTipsAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("ResItemTipsAutoGen", {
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

function ResItemTipsAutoGen:onShow()
  self.ctrl:Refresh()
end

function ResItemTipsAutoGen:onHide()
  self.ctrl:Reset()
end

function ResItemTipsAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function ResItemTipsCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.close, UIEventType_Click, function(obj, context)
    if self.BtnCloseClick then
      self:BtnCloseClick(obj, context)
    end
  end)
end

function ResItemTipsView:GetHandleNodes()
  self.widgets = {}
  self.widgets.icon = self.root:getChildByPath("icon")
  self.widgets.name = self.root:getChildByPath("name")
  self.widgets.type = self.root:getChildByPath("type")
  self.widgets.desc = self.root:getChildByPath("desc")
  self.widgets.close = self.root:getChildByPath("btnClose")
end
