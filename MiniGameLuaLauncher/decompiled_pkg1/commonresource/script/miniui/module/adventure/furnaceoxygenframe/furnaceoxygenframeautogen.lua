local furnaceOxygenFrameAutoGen = Class("furnaceOxygenFrameAutoGen", ClassList.MiniUICommonNodeClass)
local furnaceOxygenFrameCtrl, furnaceOxygenFrameModel, furnaceOxygenFrameView = GetInst("MiniUIManager"):GetMVC("furnaceOxygenFrameAutoGen")

function NewFurnaceOxyFrame_OnShow(param)
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common",
    "miniui/miniworld/commonTexture",
    "miniui/miniworld/adventure"
  })
  GetInst("MiniUIManager"):OpenUI("furnaceOxygenFrame", "miniui/miniworld/adventure", "furnaceOxygenFrameAutoGen", {param})
end

function furnaceOxygenFrameAutoGen:init(param)
  if self.firstInit == nil then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("furnaceOxygenFrameAutoGen", {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl.UpObj = {}
    self.ctrl.DownObj = {}
    self.ctrl:RegisterUIEvents()
    self.ctrl:Start()
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
  self.firstInit = 0
end

function furnaceOxygenFrameAutoGen:onShow()
  self.ctrl:Refresh()
end

function furnaceOxygenFrameAutoGen:onHide()
  self.ctrl:Reset()
  self.ctrl:onClose()
end

function furnaceOxygenFrameAutoGen:onRemove()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function furnaceOxygenFrameCtrl:RegisterUIEvents()
  self:updateFurnaceOxyMaterial()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.Btn_close, UIEventType_Click, function(obj, context)
    self:onClose()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.item_box_up, UIEventType_Click, function(obj, context)
    self:BoxOnClick(obj, true)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.item_box_down, UIEventType_Click, function(obj, context)
    self:BoxOnClick(obj, false)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.List_up, UIEventType_ClickItem, function(obj, context)
    self:ListOnClick(obj, context, true)
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.List_up, "GList.itemRenderer", function(comp, idx, obj)
    table.insert(self.UpObj, obj)
    self:RenderList(idx, obj, true)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.List_down, UIEventType_ClickItem, function(obj, context)
    self:ListOnClick(obj, context, false)
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.List_down, "GList.itemRenderer", function(comp, idx, obj)
    table.insert(self.DownObj, obj)
    self:RenderList(idx, obj, false)
  end)
  self.BackPackChangeEvent = SubscribeGameEvent(nil, GameEventType.BackPackChange, function(context)
    NewEventBridgeOldEvent(GameEventType.BackPackChange, context)
    local arg1 = GameEventType.BackPackChange
    self:onGameEvent(arg1)
  end)
  self.BackPackAttribChangeEvent = SubscribeGameEvent(nil, GameEventType.BackPackAttribChange, function(context)
    NewEventBridgeOldEvent(GameEventType.BackPackAttribChange, context)
    local arg1 = GameEventType.BackPackAttribChange
    self:onGameEvent(arg1)
  end)
  self.view.widgets.List_up:setNumItems(12)
  self.view.widgets.List_down:setNumItems(12)
  self:onGameEvent()
end

function furnaceOxygenFrameView:GetHandleNodes()
  self.widgets = {}
  self.widgets.Btn_close = self.root:getChildByPath("mainFrame.btn_close")
  self.widgets.List_up = self.root:getChildByPath("mainFrame.list_up")
  self.widgets.List_down = self.root:getChildByPath("mainFrame.list_down")
  self.widgets.text_title = self.root:getChildByPath("mainFrame.text_title")
  self.widgets.img_arrow_orange = self.root:getChildByPath("mainFrame.img_arrow_orange")
  self.widgets.item_box_up = self.root:getChildByPath("mainFrame.item_box_up")
  self.widgets.item_box_down = self.root:getChildByPath("mainFrame.item_box_down")
  self.widgets.icon_fire_up = self.root:getChildByPath("mainFrame.icon_fire_up")
  self.widgets.text_bkg_right_up = self.root:getChildByPath("mainFrame.text_bkg_right_up")
  self.widgets.text_bkg_right_down = self.root:getChildByPath("mainFrame.text_bkg_right_down")
  self.widgets.text_oxy_num = self.root:getChildByPath("mainFrame.text_oxy_num")
  self.widgets.bar_right = self.root:getChildByPath("mainFrame.bar_right")
  self.widgets.text_bkg_down = self.root:getChildByPath("mainFrame.text_bkg_down")
  self.widgets.text_bkg_up = self.root:getChildByPath("mainFrame.text_bkg_up")
  self.widgets.bkg_blue_bar = self.root:getChildByPath("mainFrame.bar_right.bkg_blue_bar")
end
