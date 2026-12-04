local Comp_room02AutoGen = Class("Comp_room02AutoGen", ClassList.MiniUICommonNodeClass)
local Comp_room02Ctrl, Comp_room02Model, Comp_room02View = GetInst("MiniUIManager"):GetMVC("Comp_room02AutoGen")

function Comp_room02AutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("Comp_room02AutoGen", {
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

function Comp_room02AutoGen:onShow()
  self.ctrl:Refresh()
end

function Comp_room02AutoGen:onHide()
  self.ctrl:Reset()
end

function Comp_room02AutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function Comp_room02Ctrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.frameCloseButton, UIEventType_Click, function(obj, context)
    if self.FrameCloseButtonClick then
      self:FrameCloseButtonClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_vip, UIEventType_Click, function(obj, context)
    if self.Btn_vipClick then
      self:Btn_vipClick(obj, context)
    end
  end)
end

function Comp_room02View:GetHandleNodes()
  self.widgets = {}
  self.widgets.frameCloseButton = self.root:getChildByPath("frame.closeButton")
  self.widgets.btn_vip = self.root:getChild("btn_vip")
end
