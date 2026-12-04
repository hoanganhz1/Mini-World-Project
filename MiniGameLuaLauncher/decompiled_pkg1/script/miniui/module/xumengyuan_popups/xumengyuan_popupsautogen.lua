local xumengyuan_popupsAutoGen = Class("xumengyuan_popupsAutoGen", ClassList.MiniUICommonNodeClass)
local xumengyuan_popupsCtrl, xumengyuan_popupsModel, xumengyuan_popupsView = GetInst("MiniUIManager"):GetMVC("xumengyuan_popupsAutoGen")

function xumengyuan_popupsAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("xumengyuan_popupsAutoGen", {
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

function xumengyuan_popupsAutoGen:onShow()
  self.ctrl:Refresh()
end

function xumengyuan_popupsAutoGen:onHide()
  self.ctrl:Reset()
end

function xumengyuan_popupsAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function xumengyuan_popupsCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnClose, UIEventType_Click, function(obj, context)
    if self.BtnCloseClick then
      self:BtnCloseClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnJoin, UIEventType_Click, function(obj, context)
    if self.BtnJoinClick then
      self:BtnJoinClick(obj, context)
    end
  end)
end

function xumengyuan_popupsView:GetHandleNodes()
  self.widgets = {}
  self.widgets.bg_xumengyuan_popups = self.root:getChild("m1_bg_xumengyuan_popups")
  self.widgets.btnClose = self.root:getChild("btnClose")
  self.widgets.btnJoin = self.root:getChild("btnJoin")
end
