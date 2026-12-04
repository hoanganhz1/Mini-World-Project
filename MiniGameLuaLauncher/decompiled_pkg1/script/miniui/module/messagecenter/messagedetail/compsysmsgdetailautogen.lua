local CompSysMsgDetailAutoGen = Class("CompSysMsgDetailAutoGen", ClassList.MiniUICommonNodeClass)
local CompSysMsgDetailCtrl, CompSysMsgDetailModel, CompSysMsgDetailView = GetInst("MiniUIManager"):GetMVC("CompSysMsgDetailAutoGen")

function CompSysMsgDetailAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("CompSysMsgDetailAutoGen", {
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

function CompSysMsgDetailAutoGen:onShow()
  self.ctrl:Refresh()
end

function CompSysMsgDetailAutoGen:onHide()
  self.ctrl:Reset()
end

function CompSysMsgDetailAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function CompSysMsgDetailCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnDel, UIEventType_Click, function(obj, context)
    if self.BtnDelClick then
      self:BtnDelClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnRefuse, UIEventType_Click, function(obj, context)
    if self.BtnRefuseClick then
      self:BtnRefuseClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnGoto, UIEventType_Click, function(obj, context)
    if self.BtnGotoClick then
      self:BtnGotoClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.loader, UIEventType_Click, function(obj, context)
    if self.BtnImageClick then
      self:BtnImageClick(obj, context)
    end
  end)
end

function CompSysMsgDetailCtrl:RigisterClickEvent(sender, event, call)
  if sender then
    event = event or UIEventType_Click
    local cData = sender:getCustomData() or {}
    if cData.eventKey then
      GetInst("MiniUIEventDispatcher"):removeEventListener(sender, cData.eventKey)
      cData.eventKey = nil
      sender:setCustomData(cData)
    end
    local key = GetInst("MiniUIEventDispatcher"):addEventListener(sender, event, function(obj, context)
      if call then
        call(obj, context)
      end
    end)
    cData.eventKey = key
    sender:setCustomData(cData)
  end
end

function CompSysMsgDetailView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btnDel = self.root:getChild("btnDel")
  self.widgets.btnRefuse = self.root:getChild("btnRefuse")
  self.widgets.btnGoto = self.root:getChild("btnGoto")
  self.widgets.contentText = self.root:getChildByPath("content.text")
  self.widgets.loader = self.root:getChildByPath("content.loader")
  self.widgets.imgCtl = self.root:getChild("content"):getController("withImage")
  self.widgets.gotoCtl = self.root:getController("withGoto")
  self.widgets.readStateCtl = self.root:getController("readState")
end
