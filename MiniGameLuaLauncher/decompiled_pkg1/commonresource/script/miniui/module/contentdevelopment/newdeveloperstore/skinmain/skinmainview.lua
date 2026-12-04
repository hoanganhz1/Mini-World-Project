local SkinMainView = Class("SkinMainView", ClassList.UIBaseView)

function SkinMainView:Create(param)
  return ClassList.SkinMainView.new(param)
end

function SkinMainView:Init(param)
  self.super:Init(param)
  self.bShowSwapBtns = false
  self.curPropListNum = 0
end

function SkinMainView:RefreshPropList(skinItemNum)
  self.curPropListNum = skinItemNum
  self.widgets.listview_props:setNumItems(skinItemNum)
  if not self.widgets.lv_props_ctrl then
    self.widgets.skinListComp = self.root:getChildByPath("panel_prop.listview_props")
    self.widgets.lv_props_ctrl = self.widgets.skinListComp:getController("c1")
  end
  if skinItemNum == 0 then
    if IsDeveloperStoreModeEdit() then
      self.widgets.lv_props_ctrl:setSelectedIndex(self.define.STORE_SHOW_TYPE.EMPTY_EDIT)
    else
      self.widgets.lv_props_ctrl:setSelectedIndex(self.define.STORE_SHOW_TYPE.EMPTY_PLAY)
    end
  else
    self.widgets.lv_props_ctrl:setSelectedIndex(self.define.STORE_SHOW_TYPE.LIST)
  end
end

function SkinMainView:InitView()
  self.widgets.listview_propType:setVisible(false)
  self.widgets.listview_props:setVirtual()
  self.widgets.panel_prop = self.root:getChildByPath("panel_prop")
  self.widgets.panel_prop_ctrl = self.widgets.panel_prop:getController("listType")
  self:RefreshPropList(0)
end

function SkinMainView:RefreshView(param)
  self.bShowSwapBtns = false
  GetInst("NewDeveloperStoreSkinDataHelper"):SetCurClickSwapItem(nil)
  if IsDeveloperStoreModeEdit() then
    self.widgets.addButton:setVisible(true)
  elseif IsDeveloperStoreModePlay() then
    self.widgets.addButton:setVisible(false)
    self.widgets.panel_prop_ctrl:setSelectedIndex(self.define.STASH_LIST_TYPE.FULL_SCREEN)
  elseif IsDeveloperStoreModeStash() then
    self.widgets.addButton:setVisible(false)
    self.widgets.panel_prop_ctrl:setSelectedIndex(self.define.STASH_LIST_TYPE.HAS_TAB_MENU)
  end
end

function SkinMainView:UpdatePropsList()
  local props = GetSkinPropsList()
  local num = #props
  self.widgets.listview_props:setNumItems(num)
  self.widgets.lv_props_ctrl:setSelectedIndex(self.define.STORE_SHOW_TYPE.LIST)
end

function SkinMainView:RefreshSwapState(comp_ctrl, idx)
  local curSwapItemData = GetInst("NewDeveloperStoreSkinDataHelper"):GetCurClickSwapItem()
  if curSwapItemData then
    if curSwapItemData.real_pos == idx then
      comp_ctrl:setSelectedIndex(self.define.SWAP_STATE.CUR_CLICK_SWAP)
    else
      comp_ctrl:setSelectedIndex(self.define.SWAP_STATE.CAN_BE_SWAP)
    end
  elseif self.bShowSwapBtns then
    comp_ctrl:setSelectedIndex(self.define.SWAP_STATE.NO_SELECT)
  else
    comp_ctrl:setSelectedIndex(self.define.SWAP_STATE.NONE)
  end
end

function SkinMainView:RefreshButtonsState(comp, itemData, idx, consor_state)
  local btnBuy = comp:getChild("btn_buy")
  local btnSwap = comp:getChild("btn_swap")
  local btnStartSwap = comp:getChild("btn_start_swap")
  local btnUse = comp:getChild("btn_use")
  local btnUsing = comp:getChild("btn_using")
  btnBuy:setVisible(false)
  btnUse:setVisible(false)
  btnUsing:setVisible(false)
  if IsDeveloperStoreModeEdit() then
    btnBuy:setVisible(true)
    btnBuy:setTouchable(false)
  elseif GetInst("NewDeveloperStoreSkinDataHelper"):IsSkinOwned(itemData) then
    if GetInst("NewDeveloperStoreSkinDataHelper"):IsSkinUsing(itemData) then
      if consor_state == self.define.CENSOR_STATE.UNPASS then
        GetInst("NewDeveloperStoreSkinDataHelper"):UseSkin(AccountManager:getUin(), itemData)
      else
        btnUsing:setVisible(true)
      end
    else
      btnUse:setVisible(true)
    end
  else
    btnBuy:setVisible(true)
  end
  self:RegistClickEvent(btnUse, function(obj, context)
    if consor_state == self.define.CENSOR_STATE.UNPASS then
      ShowGameTipsWithoutFilter(GetS(23236))
      return
    end
    GetInst("NewDeveloperStoreSkinDataHelper"):UseSkin(AccountManager:getUin(), itemData)
    if IsDeveloperStoreModePlay() then
      standReportEvent("6001", "PROP_AVATAT", "UseButton", "click", {
        cid = GetMapIdAndUin() or 0,
        slot = idx,
        standby1 = itemData and itemData.product_id
      })
    elseif IsDeveloperStoreModeStash() then
      standReportEvent("6001", "PROP_WAREHOUSE", "UseButton", "click", {
        cid = GetMapIdAndUin() or 0,
        slot = idx,
        standby1 = itemData and itemData.product_id
      })
    end
  end)
  self:RegistClickEvent(btnUsing, function(obj, context)
    GetInst("NewDeveloperStoreSkinDataHelper"):UseSkin(AccountManager:getUin(), itemData)
  end)
  if btnBuy:isVisible() then
    self:RegistClickEvent(btnBuy, function(obj, context)
      local id = itemData.product_id or ""
      local name = itemData.name or ""
      local costType = itemData.currency_type2_client or ""
      local needNum = itemData.prize2_ or ""
      if GetInst("NewDeveloperStoreSkinDataHelper"):IsOnDiscount(itemData) then
        needNum = itemData.prize_discount or ""
      end
      local standby1 = id .. "-" .. name .. "-" .. costType .. "-" .. needNum
      local standby2 = GetInst("NewDeveloperStoreSkinDataHelper"):GetMyLeftMoneyReport(3)
      local reportParam = {
        cid = GetMapIdAndUin() or 0,
        slot = idx,
        standby1 = standby1,
        standby2 = standby2
      }
      GetInst("NewDeveloperStoreSkinDataHelper"):BuySkin(itemData, true, function(statusCode)
        local event = "purchase_succeed"
        if statusCode ~= ErrorCode.OK then
          event = "purchase_failed"
        end
        if reportParam.standby2 then
          reportParam.standby2 = GetInst("NewDeveloperStoreSkinDataHelper"):GetMyLeftMoneyReport(3)
        end
        standReportEvent("6001", "PROP_AVATAT", "StoreCardBuyButton", event, reportParam)
      end)
      if IsDeveloperStoreModePlay() then
        standReportEvent("6001", "PROP_AVATAT", "StoreCardBuyButton", "click", reportParam)
      end
    end)
    local btn_controller = btnBuy:getController("currency_type")
    btn_controller:setSelectedIndex(itemData.currency_type_client - 1)
    local lbl_cost = btnBuy:getChild("text")
    lbl_cost:setText(itemData.prize_)
    local discountLabel = btnBuy:getChild("discountText")
    local splitline = btnBuy:getChild("splitline")
    discountLabel:setVisible(false)
    splitline:setVisible(false)
    if GetInst("NewDeveloperStoreSkinDataHelper"):IsOnDiscount(itemData) then
      discountLabel:setVisible(true)
      splitline:setVisible(true)
      discountLabel:setText(itemData.prize_)
      lbl_cost:setText(itemData.prize_discount)
    end
  end
  if btnSwap:isVisible() then
    self:RegistClickEvent(btnSwap, function(obj, context)
      GetInst("NewDeveloperStoreSkinDataHelper"):SwapItemPos(itemData)
      self:RefreshPropList(self.curPropListNum)
    end)
  end
  if btnStartSwap:isVisible() then
    self:RegistClickEvent(btnStartSwap, function(obj, context)
      if GetInst("NewDeveloperStoreSkinDataHelper"):GetCurClickSwapItem() ~= itemData then
        GetInst("NewDeveloperStoreSkinDataHelper"):SetCurClickSwapItem(itemData)
      else
        GetInst("NewDeveloperStoreSkinDataHelper"):SetCurClickSwapItem(nil)
      end
      self:RefreshPropList(self.curPropListNum)
    end)
  end
end

function SkinMainView:OnSkinPropItemRenderer(comp, idx, itemData)
  comp = tolua.cast(comp, "miniui.GButton")
  if tolua.isnull(comp) then
    return
  end
  local originItemdata = itemData
  itemData = GetInst("NewDeveloperStoreSkinDataHelper"):GetMakeModeConsorData(itemData)
  local img_bg = comp:getChild("img_bg")
  local lbl_name = comp:getChild("lbl_name")
  local loader3D = comp:getChild("loader3D")
  local modelview = loader3D:getOrInitModelView()
  local img_sale_type = comp:getChild("img_sale_type")
  local lbl_downStore = comp:getChild("lbl_downStore")
  local rbl_downStore = comp:getChild("rbl_downStore")
  local comp_ctrl = comp:getController("swap")
  local ctrl_censor = comp:getController("censor")
  local consor_state = GetInst("NewDeveloperStoreSkinDataHelper"):GetItemCensorState(originItemdata)
  local strName = ""
  if GetInst("NewDeveloperStoreSkinUIHelper"):IsSkinResExist(itemData) then
    strName = itemData.name
  else
    strName = GetS(23228)
  end
  strName = ReplaceFilterString(strName)
  if not IsDeveloperStoreModeEdit() and consor_state == self.define.CENSOR_STATE.UNPASS then
    strName = GetS(23237)
  end
  lbl_name:setText(strName)
  self:RefreshButtonsState(comp, itemData, idx, consor_state)
  self:RefreshSwapState(comp_ctrl, idx)
  self:RefreshSaleLabel(img_sale_type, itemData)
  if not IsDeveloperStoreModeEdit() and consor_state == self.define.CENSOR_STATE.UNPASS then
  else
    self:RefreshModelView(modelview, itemData)
  end
  self:RefreshCensorLabel(ctrl_censor, originItemdata)
  if rbl_downStore and rbl_downStore:isVisible() and IsDeveloperStoreModeEdit() and consor_state == self.define.CENSOR_STATE.UNCENSOR then
    self:RegistClickEvent(rbl_downStore, function(obj, context)
      ShowGameTipsWithoutFilter(GetS(23234))
    end)
  end
end

function SkinMainView:RegistClickEvent(btn, callfunc)
  local keydata = btn:getCustomData() or nil
  if keydata then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btn, keydata.key)
  end
  local key = GetInst("MiniUIEventDispatcher"):addEventListener(btn, UIEventType_Click, function(obj, context)
    context:stopPropagation()
    if callfunc then
      callfunc(obj, context)
    end
  end)
  btn:setCustomData({
    key = tonumber(key)
  })
end

function SkinMainView:RefreshSaleLabel(saleLabelComp, itemData)
  saleLabelComp = tolua.cast(saleLabelComp, "miniui.GComponent")
  local title = saleLabelComp:getChild("title")
  local ctrl_tag = saleLabelComp:getController("tag")
  local sale_type, leftDay = GetInst("NewDeveloperStoreSkinDataHelper"):GetTimeLimitProductLeftTime(itemData)
  local string_id = self.define.SALE_STRING[sale_type]
  if string_id then
    local sTitle = ""
    if sale_type == self.define.SALE_TYPE.DISCOUNT or sale_type == self.define.SALE_TYPE.TIME_LIMIT then
      sTitle = GetS(string_id, leftDay)
      if leftDay <= 0 then
        sale_type = self.define.SALE_TYPE.NONE
      end
    else
      sTitle = GetS(string_id)
    end
    title:setText(sTitle)
  end
  ctrl_tag:setSelectedIndex(sale_type - 1)
end

function SkinMainView:RefreshCensorLabel(ctrl, itemData)
  local consor_state = GetInst("NewDeveloperStoreSkinDataHelper"):GetItemCensorState(itemData)
  local currentState = itemData.state
  local hideState = itemData.is_hide
  if consor_state == self.define.CENSOR_STATE.CENSOR then
    currentState = self.define.PRODUCT_STORE_STATE.CENSOR
  elseif consor_state == self.define.CENSOR_STATE.UNCENSOR then
    currentState = self.define.PRODUCT_STORE_STATE.UP_LOAD
  elseif consor_state == self.define.CENSOR_STATE.UNPASS then
    currentState = self.define.PRODUCT_STORE_STATE.UNPASS
  elseif consor_state == self.define.CENSOR_STATE.PASS then
    currentState = itemData.state
  end
  if hideState == self.define.VIEW_STATE.HIDE then
    currentState = self.define.PRODUCT_STORE_STATE.HIDDEN
  end
  if IsDeveloperStoreModeEdit() and consor_state == self.define.CENSOR_STATE.UNCENSOR then
    currentState = self.define.PRODUCT_STORE_STATE.PRECENSOR
  end
  if not IsDeveloperStoreModeEdit() and consor_state == self.define.CENSOR_STATE.UNPASS then
    currentState = self.define.PRODUCT_STORE_STATE.UP_LOAD
  end
  ctrl:setSelectedIndex(currentState - 1)
end

function SkinMainView:RefreshModelView(modelview, itemData)
  local modelInfo = itemData.modelInfo
  print("ShowModel:", modelInfo)
  if not modelInfo then
    return
  end
  self.modelInfo = modelInfo or {}
  self.skin_id = modelInfo and modelInfo.modelID or "0"
  GetInst("NewDeveloperStoreSkinUIHelper"):ShowSkinModel(modelview, modelInfo)
end

function SkinMainView:SwitchSortState()
  self.bShowSwapBtns = not self.bShowSwapBtns
  self:RefreshPropList(self.curPropListNum)
end
