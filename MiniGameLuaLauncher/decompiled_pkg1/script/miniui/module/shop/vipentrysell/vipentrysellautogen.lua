local VipEntrySellAutoGen = Class("VipEntrySellAutoGen", ClassList.MiniUICommonNodeClass)
local VipEntrySellCtrl, VipEntrySellModel, VipEntrySellView = GetInst("MiniUIManager"):GetMVC("VipEntrySellAutoGen")

function VipEntrySellAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("VipEntrySellAutoGen", {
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

function VipEntrySellAutoGen:onShow()
  self.ctrl:Refresh()
end

function VipEntrySellAutoGen:onHide()
  self.ctrl:Reset()
end

function VipEntrySellAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function VipEntrySellCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.titleBtn, UIEventType_Click, function(obj, context)
    if self.TitleBtnClick then
      self:TitleBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.titleN16, UIEventType_Click, function(obj, context)
    if self.TitleN16Click then
      self:TitleN16Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.list_custom, UIEventType_ClickItem, function(obj, context)
    if self.List_customClickItem then
      self:List_customClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.list_custom, "GList.itemRenderer", function(comp, idx, obj)
    if self.ListItemRender then
      self:ListItemRender(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.checkbox01, UIEventType_Click, function(obj, context)
    if self.OnChangeShowType then
      self:OnChangeShowType(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.comboBox.selectBtn, UIEventType_Click, function(obj, context)
    if self.ComboBoxClick then
      self:ComboBoxClick(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.comboBox.menulist, "GList.itemRenderer", function(comp, idx, obj)
    if self.MenulistItemRender then
      self:MenulistItemRender(comp, idx, obj)
    end
  end)
end

function VipEntrySellCtrl:RegisterUIEventOnce(sender, event, call)
  if tolua.isnull(sender) then
    return
  end
  local keydata = sender:getCustomData() or nil
  if keydata then
    GetInst("MiniUIEventDispatcher"):removeEventListener(sender, keydata.eventKey)
    sender:setCustomData({eventKey = nil})
  end
  if call then
    local key = GetInst("MiniUIEventDispatcher"):addEventListener(sender, event, function(obj, context)
      if call then
        call(obj, context)
      end
    end)
    sender:setCustomData({
      eventKey = tonumber(key)
    })
  end
end

function VipEntrySellView:GetHandleNodes()
  self.root:SetFrameLevel(1011)
  self.widgets = {}
  self.widgets.node = self.root:getChildByPath("node")
  GetInst("MiniUIManager"):AdaptSpecialShapedScreen(self.root, {
    fullScreen = {Type = "Normal"}
  })
  GetInst("MiniUIManager"):AdaptSpecialShapedScreen(self.widgets.node, {
    fullScreen = {Type = "Normal"}
  })
  self.widgets.n2 = self.widgets.node:getChildByPath("n2")
  self.widgets.n2:setSize(self.root:getWidth() - 175, self.root:getHeight() - 55)
  self.widgets.titleBtn = self.widgets.node:getChildByPath("title.btn")
  self.widgets.titleN16 = self.widgets.node:getChildByPath("title.n16")
  self.widgets.list_custom = self.widgets.node:getChild("list_custom")
  self.widgets.checkbox01 = self.widgets.node:getChild("checkbox01")
  self.widgets.exhibitions = {
    name = self.widgets.node:getChild("title_info01"),
    timeIcon = self.widgets.node:getChild("img_icon_time"),
    lefttime = self.widgets.node:getChild("title_info02"),
    showIcon = self.widgets.node:getChild("loader"),
    showBack = self.widgets.node:getChild("loaderBack"),
    showText = self.widgets.node:getChild("content"),
    buyChannle = self.widgets.node:getChild("title_info03"),
    entryItem = self.widgets.node:getChild("entryItem")
  }
  self.widgets.comboBox = self.widgets.node:getChild("comboBox")
  self.widgets.comboBox.ctrl = self.widgets.comboBox:getController("selStatus")
  self.widgets.comboBox.selectBtn = self.widgets.comboBox:getChild("ClickBtn")
  self.widgets.comboBox.menulist = self.widgets.comboBox:getChild("list")
end
