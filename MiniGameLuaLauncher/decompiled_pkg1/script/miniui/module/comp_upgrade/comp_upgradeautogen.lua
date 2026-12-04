local Comp_upgradeAutoGen = Class("Comp_upgradeAutoGen", ClassList.MiniUICommonNodeClass)
local Comp_upgradeCtrl, Comp_upgradeModel, Comp_upgradeView = GetInst("MiniUIManager"):GetMVC("Comp_upgradeAutoGen")

function Comp_upgradeAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("Comp_upgradeAutoGen", {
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

function Comp_upgradeAutoGen:onShow()
  self.ctrl:Refresh()
end

function Comp_upgradeAutoGen:onHide()
  self.ctrl:Reset()
end

function Comp_upgradeAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function Comp_upgradeCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.dragBtn, UIEventType_Click, function(obj, context)
    if self.DragBtnClick then
      self:DragBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n18, UIEventType_Click, function(obj, context)
    if self.N18Click then
      self:N18Click(obj, context)
    end
  end)
end

function Comp_upgradeView:GetHandleNodes()
  self.widgets = {}
  self.widgets.dragBtn = self.root:getChild("dragBtn")
  self.widgets.loader_bg = self.root:getChild("m1_loader_bg")
  self.widgets.title_info01 = self.root:getChild("m1_title_info01")
  self.widgets.title_info02 = self.root:getChild("m1_title_info02")
  self.widgets.title_info03 = self.root:getChild("m1_title_info03")
  self.widgets.loader_icon01 = self.root:getChild("m1_loader_icon01")
  self.widgets.loader_icon02 = self.root:getChild("m1_loader_icon02")
  self.widgets.loader_icon03 = self.root:getChild("m1_loader_icon03")
  self.widgets.loader_icon04 = self.root:getChild("m1_loader_icon04")
  self.widgets.loader_icon05 = self.root:getChild("m1_loader_icon05")
  self.widgets.n18 = self.root:getChild("n18")
end
