local MessageCenterAutoGen = Class("MessageCenterAutoGen", ClassList.MiniUICommonNodeClass)
local MessageCenterCtrl, MessageCenterModel, MessageCenterView = GetInst("MiniUIManager"):GetMVC("MessageCenterAutoGen")

function MessageCenterAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("MessageCenterAutoGen", {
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

function MessageCenterAutoGen:onShow()
  self.ctrl:Refresh()
end

function MessageCenterAutoGen:onHide()
  self.ctrl:Reset()
end

function MessageCenterAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function MessageCenterCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.settingBtn, UIEventType_Click, function(obj, context)
    if self.SettingBtnClick then
      self:SettingBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.closeBtn, UIEventType_Click, function(obj, context)
    if self.CloseBtnClick then
      self:CloseBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.tabList, UIEventType_ClickItem, function(obj, context)
    local item = tolua.cast(context:getData(), "miniui.GComponent")
    local list = tolua.cast(obj, "miniui.GList")
    local luaIdx = list:getChildIndex(item) + 1
    if self.ChangeSubPage then
      self:ChangeSubPage(luaIdx)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.tabList, "GList.itemRenderer", function(comp, idx, obj)
    if self.TabListItemRenderer then
      self:TabListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_tips, UIEventType_Click, function(obj, context)
    if self.BtnTipsClick then
      self:BtnTipsClick(obj, context)
    end
  end)
end

function MessageCenterCtrl:RigisterClickEvent(sender, event, call)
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

function MessageCenterCtrl:CreateCtrl(class, node, param)
  local nodecode = ClassList[class].new(param)
  nodecode:setRoot(node)
  nodecode:onLoad()
  nodecode:init(param)
  return nodecode.ctrl
end

function MessageCenterView:GetHandleNodes()
  self.widgets = {}
  self.widgets.settingBtn = self.root:getChild("settingBtn")
  self.widgets.closeBtn = self.root:getChild("closeBtn")
  self.widgets.tabList = self.root:getChild("tabList")
  self.widgets.mailGroup = self.root:getChild("mailGroup")
  self.widgets.msgGroup = self.root:getChild("msgGroup")
  self.widgets.noneGroup = self.root:getChild("noneGroup")
  self.widgets.noneTitle = self.widgets.noneGroup:getChild("title")
  self.widgets.noneLoader = self.widgets.noneGroup:getChild("loader")
  self.widgets.groupSelCtrl = self.root:getController("groupSel")
  self.widgets.noMsgCtrl = self.root:getController("noMsg")
  self.widgets.btn_tips = self.root:getChild("btn_tips")
  self.widgets.tabBack = self.root:getChild("tabBack")
  self.widgets.centerAligNode = self.root:getChild("centerAligNode")
  self.widgets.adaptGroup = {
    leftback = self.root:getChild("img_titlebg1"),
    rightback = self.root:getChild("n23")
  }
end
