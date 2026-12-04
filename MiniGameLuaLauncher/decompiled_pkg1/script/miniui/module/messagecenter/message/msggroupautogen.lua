local MsgGroupAutoGen = Class("MsgGroupAutoGen", ClassList.MiniUICommonNodeClass)
local MsgGroupCtrl, MsgGroupModel, MsgGroupView = GetInst("MiniUIManager"):GetMVC("MsgGroupAutoGen")

function MsgGroupAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("MsgGroupAutoGen", {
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

function MsgGroupAutoGen:onShow()
  self.ctrl:Refresh()
end

function MsgGroupAutoGen:onHide()
  self.ctrl:Reset()
end

function MsgGroupAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function MsgGroupCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.tabList, UIEventType_ClickItem, function(obj, context)
    local item = tolua.cast(context:getData(), "miniui.GComponent")
    local list = tolua.cast(obj, "miniui.GList")
    local luaIdx = item:getCustomData().idx
    if self.MsgGroupTabListItemClickEvent then
      self:MsgGroupTabListItemClickEvent(luaIdx)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.tabList, "GList.itemRenderer", function(comp, idx, obj)
    if self.MsgGroupTabListItemRenderer then
      self:MsgGroupTabListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.delReadBtn, UIEventType_Click, function(obj, context)
    if self.DelReadBtnClick then
      self:DelReadBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.readAllBtn, UIEventType_Click, function(obj, context)
    if self.ReadAllBtnClick then
      self:ReadAllBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.msgList, "GList.itemRenderer", function(comp, idx, obj)
    if self.MsgListItemRenderer then
      self:MsgListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.msgList, UIEventType_PullUpRelease, function(obj, context)
    if self.MsgListPullUpRelease then
      self:MsgListPullUpRelease(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.msgList, UIEventType_PullDownRelease, function(obj, context)
    if self.MsgListPullDownRelease then
      self:MsgListPullDownRelease(obj, context)
    end
  end)
end

function MsgGroupCtrl:RigisterClickEvent(sender, event, call)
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

function MsgGroupView:GetHandleNodes()
  self.widgets = {}
  self.widgets.tabList = self.root:getChild("tabList")
  self.widgets.delReadBtn = self.root:getChild("delReadBtn")
  self.widgets.readAllBtn = self.root:getChild("readAllBtn")
  self.widgets.msgList = self.root:getChild("msgList")
end
