local RoomDetailAutoGen = Class("RoomDetailAutoGen", ClassList.MiniUICommonNodeClass)
local RoomDetailCtrl, RoomDetailModel, RoomDetailView = GetInst("MiniUIManager"):GetMVC("RoomDetailAutoGen")

function RoomDetailAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("RoomDetailAutoGen", {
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

function RoomDetailAutoGen:onShow()
  self.ctrl:Refresh()
end

function RoomDetailAutoGen:onHide()
  self.ctrl:Reset()
end

function RoomDetailAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function RoomDetailCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close, UIEventType_Click, function(obj, context)
    if self.Btn_closeClick then
      self:Btn_closeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_joinRoom, UIEventType_Click, function(obj, context)
    if self.Btn_joinRoomClick then
      self:Btn_joinRoomClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.rtx_mapName, UIEventType_Click, function(obj, context)
    if self.Rtx_mapNameClick then
      self:Rtx_mapNameClick(obj, context)
    end
  end)
end

function RoomDetailView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_close = self.root:getChild("btn_close")
  self.widgets.btn_joinRoom = self.root:getChild("btn_joinRoom")
  self.widgets.rtx_mapName = self.root:getChild("rtx_mapName")
  self.widgets.loader_map = self.root:getChild("loader_map")
  self.widgets.lbl_roomName = self.root:getChild("lbl_roomName")
  self.widgets.loader_head = self.root:getChild("loader_head")
  self.widgets.loader_headframe = self.root:getChild("loader_headframe")
  self.widgets.lbl_hostName = self.root:getChild("lbl_hostName")
  self.widgets.key = self.root:getChild("key")
  self.widgets.lbl_playerNum = self.root:getChild("lbl_playerNum")
  self.widgets.lbl_mapName = self.root:getChild("lbl_mapName")
end
