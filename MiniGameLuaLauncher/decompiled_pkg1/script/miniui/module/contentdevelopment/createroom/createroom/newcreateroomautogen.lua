local NewCreateRoomAutoGen = Class("NewCreateRoomAutoGen", ClassList.MiniUICommonNodeClass)
local NewCreateRoomCtrl, NewCreateRoomModel, NewCreateRoomView = GetInst("MiniUIManager"):GetMVC("NewCreateRoomAutoGen")

function NewCreateRoomAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("NewCreateRoomAutoGen", {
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

function NewCreateRoomAutoGen:onShow()
  self.ctrl:Refresh()
end

function NewCreateRoomAutoGen:onHide()
  self.ctrl:Reset()
end

function NewCreateRoomAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function NewCreateRoomCtrl:RegisterUIEvents()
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

function NewCreateRoomView:GetHandleNodes()
  self.widgets = {}
  self.widgets.start = self.root:getChild("start")
  self.widgets.closeBtn = self.root:getChildByPath("frame.title.btn")
  self.widgets.shieldBtn = self.root:getChild("")
end
