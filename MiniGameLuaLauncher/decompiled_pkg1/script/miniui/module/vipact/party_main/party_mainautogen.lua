local Party_mainAutoGen = Class("Party_mainAutoGen", ClassList.MiniUICommonNodeClass)
local Party_mainCtrl, Party_mainModel, Party_mainView = GetInst("MiniUIManager"):GetMVC("Party_mainAutoGen")

function Party_mainAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("Party_mainAutoGen", {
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

function Party_mainAutoGen:onShow()
  self.ctrl:Refresh()
end

function Party_mainAutoGen:onHide()
  self.ctrl:Reset()
end

function Party_mainAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function Party_mainCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btb_back, UIEventType_Click, function(obj, context)
    if self.Btb_backClick then
      self:Btb_backClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_points, UIEventType_Click, function(obj, context)
    if self.Btn_pointsClick then
      self:Btn_pointsClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_group, UIEventType_Click, function(obj, context)
    if self.Btn_groupClick then
      self:Btn_groupClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_luckygift, UIEventType_Click, function(obj, context)
    if self.Btn_luckygiftClick then
      self:Btn_luckygiftClick(obj, context)
    end
  end)
end

function Party_mainView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btb_back = self.root:getChild("btb_back")
  self.widgets.btn_points = self.root:getChild("btn_points")
  self.widgets.btn_group = self.root:getChild("btn_group")
  self.widgets.btn_luckygift = self.root:getChild("btn_luckygift")
end

return Party_mainAutoGen
