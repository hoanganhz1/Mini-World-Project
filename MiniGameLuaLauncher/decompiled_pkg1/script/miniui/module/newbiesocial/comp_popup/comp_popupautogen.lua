local Comp_PopupAutoGen = Class("Comp_PopupAutoGen", ClassList.MiniUICommonNodeClass)
local Comp_PopupCtrl, Comp_PopupModel, Comp_PopupView = GetInst("MiniUIManager"):GetMVC("Comp_PopupAutoGen")

function Comp_PopupAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("Comp_PopupAutoGen", {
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

function Comp_PopupAutoGen:onShow()
  self.ctrl:Refresh()
end

function Comp_PopupAutoGen:onHide()
  self.ctrl:Reset()
end

function Comp_PopupAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function Comp_PopupCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_middle_blue, UIEventType_Click, function(obj, context)
    if self.Btn_middle_blueClick then
      self:Btn_middle_blueClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_middle_yellow, UIEventType_Click, function(obj, context)
    if self.Btn_middle_yellowClick then
      self:Btn_middle_yellowClick(obj, context)
    end
  end)
end

function Comp_PopupView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_middle_blue = self.root:getChild("btn_middle_blue")
  self.widgets.btn_middle_yellow = self.root:getChild("btn_middle_yellow")
  self.widgets.title_info01 = self.root:getChild("m1_title_info01")
  self.widgets.title_info02 = self.root:getChild("m1_title_info02")
  self.widgets.title_info03 = self.root:getChild("m1_title_info03")
  self.widgets.title_info04 = self.root:getChild("m1_title_info04")
  self.widgets.loader_new = self.root:getChild("m1_loader_new")
  self.widgets.loader_head = self.root:getChild("m1_loader_head")
  self.widgets.loader_frame = self.root:getChild("m1_loader_frame")
end
