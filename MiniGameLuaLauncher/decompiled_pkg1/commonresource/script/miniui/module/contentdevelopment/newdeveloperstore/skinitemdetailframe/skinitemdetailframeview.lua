local SkinItemDetailFrameView = Class("SkinItemDetailFrameView", ClassList.UIBaseView)

function SkinItemDetailFrameView:Create(param)
  return ClassList.SkinItemDetailFrameView.new(param)
end

function SkinItemDetailFrameView:Init(param)
  self.super:Init(param)
end

function SkinItemDetailFrameView:InitView()
  self.root:SetFrameLevel(2001)
  self.widgets = self.widgets or {}
  self.widgets.lbl_name = self.root:getChildByPath("n2.lbl_name")
  self.widgets.lbl_valid_time = self.root:getChildByPath("n2.lbl_valid_time")
  self.widgets.lbl_desc = self.root:getChildByPath("n2.lbl_desc")
  self.widgets.btn_using = self.root:getChildByPath("n2.btn_using")
  self.widgets.btn_using:setTouchable(false)
  self.widgets.lbl_titlename = self.root:getChildByPath("n2.titlename")
  self.widgets.lbl_titlename:setText(GetS(23225))
  self.detail_panel = self.root:getChildByPath("n2")
  self.button_owned_state = self.detail_panel:getController("owned")
end

function SkinItemDetailFrameView:RefreshView(itemData)
  self.curItemData = itemData
  if not itemData then
    return
  end
  self.widgets.lbl_name:setText(itemData.name)
  self.widgets.lbl_desc:setText(itemData.desc)
  local ownedSkinInfo = GetInst("NewDeveloperStoreSkinDataHelper"):GetOwnedSkinInfo(AccountManager:getUin(), itemData.product_id)
  self:RefreshButtonInfos(ownedSkinInfo, itemData)
  self:RefreshExpireTime(ownedSkinInfo)
  self:ShowModel(itemData.modelInfo)
  self:ShowSaleLabel(itemData)
end

function SkinItemDetailFrameView:RefreshButtonInfos(ownedSkinInfo, itemData)
  self.widgets.btn_use:setVisible(false)
  self.widgets.btn_using:setVisible(false)
  self.widgets.btn_buy_forever:setVisible(false)
  self.widgets.btn_buy_temp:setVisible(false)
  if not ownedSkinInfo or ownedSkinInfo == 0 then
    self.widgets.btn_buy_forever:setVisible(true)
    self.widgets.btn_buy_forever:setTitle(GetS(23215))
    local buy_ctrl1 = self.widgets.btn_buy_forever:getController("currency_type")
    buy_ctrl1:setSelectedIndex(itemData.currency_type_client - 1)
    local lbl_price = self.widgets.btn_buy_forever:getChildByPath("lbl_price")
    lbl_price:setText(itemData.prize_)
    local discountLabel = self.widgets.btn_buy_forever:getChild("discountText")
    local splitline = self.widgets.btn_buy_forever:getChild("splitline")
    discountLabel:setVisible(false)
    splitline:setVisible(false)
    if GetInst("NewDeveloperStoreSkinDataHelper"):IsOnDiscount(itemData) then
      discountLabel:setVisible(true)
      splitline:setVisible(true)
      discountLabel:setText(itemData.prize_)
      lbl_price:setText(itemData.prize_discount)
    end
    if 0 < itemData.valid_day then
      local lbl_price2 = self.widgets.btn_buy_temp:getChildByPath("lbl_price")
      lbl_price2:setText(itemData.prize2_)
      local buy_ctrl2 = self.widgets.btn_buy_temp:getController("currency_type")
      buy_ctrl2:setSelectedIndex(itemData.currency_type2_client - 1)
      self.widgets.btn_buy_temp:setVisible(true)
      self.widgets.btn_buy_temp:setTitle(GetS(23214, itemData.valid_day))
      standReportEvent("6001", "PROP_AVATAT_DETAILS", "ByTheDayButton", "view", {
        cid = GetMapIdAndUin() or 0
      })
    end
  else
    local isUsed = GetInst("NewDeveloperStoreSkinDataHelper"):IsSkinUsing(itemData)
    self.widgets.btn_using:setVisible(isUsed)
    self.widgets.btn_use:setVisible(not isUsed)
    if ownedSkinInfo then
      if 0 > ownedSkinInfo.expire_time then
        self.button_owned_state:setSelectedIndex(self.define.BUTTON_OWNED_STATE.FOREVER)
      else
        self.widgets.btn_buy_forever:setVisible(true)
        self.button_owned_state:setSelectedIndex(self.define.BUTTON_OWNED_STATE.TEMP)
        local lbl_price = self.widgets.btn_buy_forever:getChildByPath("lbl_price")
        lbl_price:setText(itemData.prize_)
      end
    end
  end
end

function SkinItemDetailFrameView:RefreshExpireTime(ownedSkinInfo)
  if ownedSkinInfo then
    if ownedSkinInfo.expire_time < 0 then
      self.widgets.lbl_valid_time:setText(GetS(23216))
    else
      local timestamp = ownedSkinInfo.expire_time - AccountManager:getSvrTime()
      self.widgets.lbl_valid_time:setText(GetS(23217, GetInst("TimerUtil"):GetDateFormatAutoFix3(timestamp)))
    end
    self.widgets.lbl_valid_time:setVisible(true)
  else
    self.widgets.lbl_valid_time:setVisible(false)
  end
end

function SkinItemDetailFrameView:ShowModel(modelInfo)
  if not modelInfo then
    return
  end
  GetInst("NewDeveloperStoreSkinUIHelper"):ShowSkinModel(self.widgets.modelview, modelInfo)
end

function SkinItemDetailFrameView:RefreshButtonState()
  if not self.curItemData then
    return
  end
  local itemData = self.curItemData
  local ownedSkinInfo = GetInst("NewDeveloperStoreSkinDataHelper"):GetOwnedSkinInfo(AccountManager:getUin(), itemData.product_id)
  self:RefreshButtonInfos(ownedSkinInfo, itemData)
  self:RefreshExpireTime(ownedSkinInfo)
end

function SkinItemDetailFrameView:SetUseSkinSucc()
  self:RefreshButtonState()
  g_LuaEvent:dispatchEvent(ET.DEVELOPER_STORE_SKIN_PROP_LIST_CHANGE)
end

function SkinItemDetailFrameView:SetBuySkinSucc()
  self:RefreshButtonState()
end

function SkinItemDetailFrameView:ClickActItem(index)
  GetInst("NewDeveloperStoreSkinUIHelper"):ClickActItem(self.widgets.listview_act, index, self.widgets.modelview, self.curItemData.modelInfo)
  standReportEvent("6001", "PROP_AVATAT_DETAILS", "Action", "click", {
    cid = GetMapIdAndUin() or 0,
    standby1 = index
  })
end

function SkinItemDetailFrameView:UpdateActItem(item, index)
  GetInst("NewDeveloperStoreSkinUIHelper"):UpdateActItem(item, index)
end

function SkinItemDetailFrameView:ShowSaleLabel(itemData)
  local title = self.widgets.sale_type:getChild("title")
  local ctrl_tag = self.widgets.sale_type:getController("tag")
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
