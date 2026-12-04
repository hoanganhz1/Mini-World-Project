local NewCreateRoomNewAutoGen = Class("NewCreateRoomNewAutoGen", ClassList.MiniUICommonNodeClass)
local NewCreateRoomNewCtrl, NewCreateRoomNewModel, NewCreateRoomNewView = GetInst("MiniUIManager"):GetMVC("NewCreateRoomNewAutoGen")

function NewCreateRoomNewAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("NewCreateRoomNewAutoGen", {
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

function NewCreateRoomNewAutoGen:onShow()
  self.ctrl:Refresh()
end

function NewCreateRoomNewAutoGen:onHide()
  self.ctrl:Reset()
end

function NewCreateRoomNewAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function NewCreateRoomNewCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.start, UIEventType_Click, function(obj, context)
    if self.StartClick then
      self:StartClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.closeBtn, UIEventType_Click, function(obj, context)
    if self.CloseClick then
      self:CloseClick(obj, context)
    end
  end)
end

function NewCreateRoomNewView:GetHandleNodes()
  self.widgets = {}
  self.widgets.start = self.root:getChild("start")
  self.widgets.closeBtn = self.root:getChild("closeTouchObj")
end
