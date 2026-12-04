local MessageOptionAutoGen = Class("MessageOptionAutoGen", ClassList.MiniUICommonNodeClass)
local MessageOptionCtrl, MessageOptionModel, MessageOptionView = GetInst("MiniUIManager"):GetMVC("MessageOptionAutoGen")

function MessageOptionAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("MessageOptionAutoGen", {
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

function MessageOptionAutoGen:onShow()
  self.ctrl:Refresh()
end

function MessageOptionAutoGen:onHide()
  self.ctrl:Reset()
end

function MessageOptionAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function MessageOptionCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.closeBtn, UIEventType_Click, function(obj, context)
    if self.CloseBtnClick then
      self:CloseBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.contentSysItem.list, "GList.itemRenderer", function(comp, idx, obj)
    if self.ContentItemRenderer then
      self:ContentItemRenderer(comp, idx, obj, self.define.pageType.SYS_MSG)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.contentInterItem.list, "GList.itemRenderer", function(comp, idx, obj)
    if self.ContentItemRenderer then
      self:ContentItemRenderer(comp, idx, obj, self.define.pageType.INTER_MSG)
    end
  end)
end

function MessageOptionView:GetHandleNodes()
  self.widgets = {}
  self.widgets.closeBtn = self.root:getChild("closeBtn")
  self.widgets.contentSysItem = {
    root = self.root:getChildByPath("content.sysItem"),
    list = self.root:getChildByPath("content.sysItem.list"),
    title = self.root:getChildByPath("content.sysItem.title"),
    tips = self.root:getChildByPath("content.sysItem.tips")
  }
  self.widgets.contentInterItem = {
    root = self.root:getChildByPath("content.interItem"),
    list = self.root:getChildByPath("content.interItem.list"),
    title = self.root:getChildByPath("content.interItem.title"),
    tips = self.root:getChildByPath("content.interItem.tips")
  }
end

function MessageOptionCtrl:RigisterClickEvent(sender, call)
  if sender then
    local cData = sender:getCustomData()
    cData = cData or {}
    if cData.eventKey then
      GetInst("MiniUIEventDispatcher"):removeEventListener(sender, cData.eventKey)
      cData.eventKey = nil
      sender:setCustomData(cData)
    end
    local key = GetInst("MiniUIEventDispatcher"):addEventListener(sender, UIEventType_Click, function(obj, context)
      if call then
        call(obj, context)
      end
    end)
    cData.eventKey = key
    sender:setCustomData(cData)
  end
end
