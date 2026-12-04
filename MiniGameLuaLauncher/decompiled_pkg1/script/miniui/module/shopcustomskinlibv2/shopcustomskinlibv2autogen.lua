local ShopCustomSkinLibv2AutoGen = Class("ShopCustomSkinLibv2AutoGen", ClassList.MiniUICommonNodeClass)
local ShopCustomSkinLibv2Ctrl, ShopCustomSkinLibv2Model, ShopCustomSkinLibv2View = GetInst("MiniUIManager"):GetMVC("ShopCustomSkinLibv2AutoGen")

function ShopCustomSkinLibv2AutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("ShopCustomSkinLibv2AutoGen", {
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

function ShopCustomSkinLibv2AutoGen:onShow()
  self.ctrl:Refresh(true)
end

function ShopCustomSkinLibv2AutoGen:onHide()
  print("ShopCustomSkinLibv2AutoGen:onHide")
  self.ctrl:onHide()
end

function ShopCustomSkinLibv2AutoGen:onRemove()
  print("ShopCustomSkinLibv2AutoGen:onRemove")
  self.ctrl:onHide()
  self.ctrl:onRemove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function ShopCustomSkinLibv2Ctrl:RegisterUIEvents()
  DebugRechargeActivityPrint("ShopCustomSkinLibv2Ctrl:RegisterUIEvents")
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  local MiniUIComponents = GetInst("MiniUIComponents")
  if self.RegisterUIEventsOnce then
    return
  end
  self.RegisterUIEventsOnce = true
  MiniUIEventDispatcher:addEventListener(self.view.widgets.btn_gift, UIEventType_Click, cc.handler(self, self.onGiftBtnClick))
  MiniUIEventDispatcher:addEventListener(self.view.widgets.btn_save, UIEventType_Click, cc.handler(self, self.onSaveBtnClick))
  MiniUIEventDispatcher:addEventListener(self.view.widgets.btn_wish, UIEventType_Click, cc.handler(self, self.onWishBtnClick))
  MiniUIEventDispatcher:addEventListener(self.view.widgets.btn_clear, UIEventType_Click, cc.handler(self, self.onClearBtnClick))
  MiniUIEventDispatcher:addEventListener(self.view.widgets.btn_dice, UIEventType_Click, cc.handler(self, self.onDiceBtnClick))
  MiniUIEventDispatcher:addEventListener(self.view.widgets.btn_search, UIEventType_Click, cc.handler(self, self.onSearchBtnClick))
  MiniUIEventDispatcher:addEventListener(self.view.widgets.btn_reset, UIEventType_Click, cc.handler(self, self.onResetBtnClick))
  MiniUIEventDispatcher:addEventListener(self.view.widgets.eb_SearchName.btn_hide, UIEventType_Click, cc.handler(self, self.onHideSearchBoxBtnClick))
  MiniUIEventDispatcher:addEventListener(self.view.widgets.list_partSelect, UIEventType_Scroll, cc.handler(self, self.onSkinPartListScrollEnd))
  MiniUIEventDispatcher:addEventListener(self.view.widgets.list_partType, UIEventType_ClickItem, function(obj, context)
    if self.onSkinPartTypeClick then
      self:onSkinPartTypeClick(obj, context)
    end
  end)
  MiniUIEventDispatcher:addEventListener(self.view.widgets.list_partType, UIEventType_Enter, function(obj, context)
    print("loader_avatar list_partType, UIEventType_Enter")
  end)
  MiniUIComponents:setCallback(self.view.widgets.list_partSelect, "GList.itemRenderer", function(comp, idx, obj)
    self:RefreshSkinPartSelectButton(idx, obj)
  end)
  MiniUIComponents:setCallback(self.view.widgets.list_partType, "GList.itemRenderer", function(comp, idx, obj)
    self:RefreshSkinPartTypeButton(idx, obj)
  end)
  MiniUIEventDispatcher:addEventListener(self.view.widgets.cb_skinPartSel, UIEventType_Click, function(obj, context)
    if self.SkinPartSelClick then
      self:SkinPartSelClick(obj, context)
    end
  end)
  MiniUIEventDispatcher:addEventListener(self.view.widgets.cb_skinPartSel, UIEventType_Changed, function(obj, context)
    if self.SkinPartSelChanged then
      self:SkinPartSelChanged(obj, context)
    end
  end)
  MiniUIEventDispatcher:addEventListener(self.view.widgets.btn_bean, UIEventType_Click, function(obj, context)
    self:SkinPartSelChanged_Bean()
  end)
  MiniUIEventDispatcher:addEventListener(self.view.widgets.btn_video, UIEventType_Click, function(obj, context)
    self:SkinPartSelChanged_Video()
  end)
  self.view.widgets.btn_color = {}
  self.view.widgets.btn_color_bg = {}
  for index = 1, self.coloBlockNum do
    local btn = self.view.root:getChild("color" .. index)
    btn:setCustomData(index)
    self.view.widgets.btn_color[index] = btn
    self.view.widgets.btn_color_bg[index] = btn:getChild("bg")
    MiniUIEventDispatcher:addEventListener(btn, UIEventType_Click, function(obj, context)
      self:BtnColorClicked(obj, context)
    end)
  end
  MiniUIEventDispatcher:addEventListener(self.view.widgets.slider_hue, UIEventType_Changed, function(obj, context)
    self:ChangePartColor(self.colorType.hue, obj, context)
  end)
  MiniUIEventDispatcher:addEventListener(self.view.widgets.slider_saturation, UIEventType_Changed, function(obj, context)
    self:ChangePartColor(self.colorType.saturability, obj, context)
  end)
  MiniUIEventDispatcher:addEventListener(self.view.widgets.slider_lightness, UIEventType_Changed, function(obj, context)
    self:ChangePartColor(self.colorType.luminance, obj, context)
  end)
  MiniUIEventDispatcher:addEventListener(self.view.widgets.eb_SearchName.eb_skinName, UIEventType_KeyReturn, function(obj, context, text)
    local tobj = tolua.cast(obj, "miniui.GTextInput")
    if obj.getText then
      local t = obj:getText()
      self:SearchNameInputOK(t)
    end
  end)
  MiniUIEventDispatcher:addEventListener(self.view.widgets.eb_SearchName.eb_skinName, UIEventType_LostFocus, function(obj, context, text)
    local tobj = tolua.cast(obj, "miniui.GTextInput")
    if obj.getText then
      local t = obj:getText()
      self:SearchNameInputOK(t)
    end
  end)
  MiniUIEventDispatcher:addEventListener(self.view.widgets.eb_SearchName.eb_skinName, UIEventType_GainFocus, function(obj, context)
  end)
  MiniUIEventDispatcher:addEventListener(self.view.widgets.eb_SearchName.eb_skinName, UIEventType_TextChange, function(obj, context)
  end)
  MiniUIEventDispatcher:addEventListener(self.view.widgets.btn_skin_detail, UIEventType_Click, function(obj, context)
    if self.BindSkinDetailBtnClicked then
      self:BindSkinDetailBtnClicked(obj, context)
    end
  end)
end

function ShopCustomSkinLibv2View:GetHandleNodes()
  DebugRechargeActivityPrint("ShopCustomSkinLibv2View:GetHandleNodes start")
  self.widgets = {}
  self.widgets.avatarArea = self.root:getChild("avatarArea")
  self.widgets.node_skinPartSelect = self.root:getChild("node_skinPartSelect")
  self.widgets.list_partSelect = self.widgets.node_skinPartSelect:getChild("list_partSelect")
  self.widgets.list_partType = self.widgets.node_skinPartSelect:getChild("list_partType")
  self.widgets.btn_gift = self.root:getChild("btn_gift")
  self.widgets.btn_save = self.root:getChild("btn_save")
  self.widgets.btn_wish = self.root:getChild("btn_wish")
  self.widgets.btn_clear = self.root:getChild("btn_clear")
  self.widgets.btn_dice = self.root:getChild("btn_dice")
  self.widgets.btn_reset = self.root:getChild("btn_reset")
  self.widgets.btn_search = self.widgets.node_skinPartSelect:getChild("btn_search")
  self.widgets.cb_skinPartSel = self.widgets.node_skinPartSelect:getChild("cb_skinPartSel")
  self.widgets.img_redpoint = self.widgets.node_skinPartSelect:getChild("img_redpoint")
  self.widgets.btn_bean = self.widgets.node_skinPartSelect:getChild("btn_bean")
  self.widgets.btn_video = self.widgets.node_skinPartSelect:getChild("btn_video")
  self.widgets.eb_SearchName = self.widgets.node_skinPartSelect:getChild("eb_SearchName")
  self.widgets.eb_SearchName.btn_hide = self.widgets.eb_SearchName:getChild("btn_hide")
  self.widgets.eb_SearchName.eb_skinName = self.widgets.eb_SearchName:getChild("eb_skinName")
  self.widgets.lbl_partPageNum = self.widgets.node_skinPartSelect:getChild("lbl_partPageNum")
  self.widgets.color_state_controler = self.root:getController("colorstate")
  self.widgets.color_panel_controler = self.root:getController("colorpanel")
  self.widgets.slider_hue = self.root:getChildByPath("colorpanel.n7")
  self.widgets.slider_saturation = self.root:getChildByPath("colorpanel.n8")
  self.widgets.slider_lightness = self.root:getChildByPath("colorpanel.n9")
  for name, value in pairs(self.widgets) do
    DebugRechargeActivityPrint("ShopCustomSkinLibv2View:GetHandleNodes self.widgets name = ", name)
  end
  self.widgets.btn_skin_detail = self.root:getChild("btn_skin_detail")
  self.widgets.avatar_bg = self.root:getChild("avatar_bg")
  self.widgets.bind_skin_ani = self.root:getChild("bindSkinUVAnimation")
  self.widgets.bind_skin_name = self.root:getChild("bindSkinName")
  self.widgets.lbl_watchADTimes = self.root:getChild("lbl_watchADTimes")
end
