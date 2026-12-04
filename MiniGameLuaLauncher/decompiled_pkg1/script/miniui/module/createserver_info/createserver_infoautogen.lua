local CreateServer_InfoAutoGen = Class("CreateServer_InfoAutoGen", ClassList.MiniUICommonNodeClass)
local CreateServer_InfoCtrl, CreateServer_InfoModel, CreateServer_InfoView = GetInst("MiniUIManager"):GetMVC("CreateServer_InfoAutoGen")

function CreateServer_InfoAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("CreateServer_InfoAutoGen", {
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

function CreateServer_InfoAutoGen:onShow()
  self.ctrl:Refresh()
end

function CreateServer_InfoAutoGen:onHide()
  self.ctrl:Reset()
end

function CreateServer_InfoAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function CreateServer_InfoCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_changetemplete, UIEventType_Click, function(obj, context)
    if self.Btn_changetempleteClick then
      self:Btn_changetempleteClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_startgame, UIEventType_Click, function(obj, context)
    if self.Btn_startgameClick then
      self:Btn_startgameClick(obj, context)
    end
  end)
end

function CreateServer_InfoView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_changetemplete = self.root:getChild("btn_changetemplete")
  self.widgets.btn_startgame = self.root:getChild("btn_startgame")
end
