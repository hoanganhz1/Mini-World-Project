local SkinItemSetFrameView = Class("SkinItemSetFrameView", ClassList.UIBaseView)

function SkinItemSetFrameView:Create(param)
  return ClassList.SkinItemSetFrameView.new(param)
end

function SkinItemSetFrameView:Init(param)
  self.super:Init(param)
  self.curCostType = self.define.costType.MINI_COIN
  self.curExperienceCostType = self.define.costType.MINI_COIN
  self.curSaleType = self.define.saleType.NONE
end

function SkinItemSetFrameView:InitView()
  self.root:SetFrameLevel(2000)
  self.lbl_subTitle1 = self.widgets.panel_config:getChildByPath("subTitle1.subTitle")
  self.lbl_subTitle2 = self.widgets.panel_config:getChildByPath("subTitle2.subTitle")
  self.lbl_subTitle1:setText(GetS(23196))
  self.lbl_subTitle2:setText(GetS(23197))
  self.lbl_propName = self.widgets.panel_config:getChild("lbl_name")
  self.lbl_propDesc = self.widgets.panel_config:getChild("lbl_desc")
  self.lbl_propName:setText(GetS(23207))
  self.lbl_propDesc:setText(GetS(23208))
  self.lbl_price = self.widgets.panel_config:getChild("lbl_price")
  self.lbl_price:setText(GetS(23211))
  self.lbl_day = self.widgets.panel_config:getChild("lbl_day")
  self.widgets.btn_check_tryPrice:setTitle(GetS(23209))
  self.lbl_sale_detail = self.widgets.panel_config:getChild("label_sale_detail")
  self.lbl_sale_detail:setText(GetS(23210))
  self.lbl_day = self.widgets.panel_config:getChild("lbl_day")
  self.lbl_day:setText(GetS(23212))
  self.widgets.btn_reelect:setTitle(GetS(23213))
  self.control_try_switch = self.widgets.panel_config:getController("try_switch")
  self.control_extPos = self.widgets.panel_config:getController("extPos")
  self.widgets.listview_act_bg:setVisible(false)
end

function SkinItemSetFrameView:RefreshView(param)
  self.param = param
  self.widgets.list_costType:setNumItems(#self.define.costTitles)
  self.widgets.list_costType2:setNumItems(#self.define.costTitles)
  self.widgets.list_activity_item:setNumItems(#self.define.saleTitles)
  self.widgets.btn_expand_costType:setTitle(self.define.costTitles[self.curCostType])
  self.widgets.btn_expand_costType2:setTitle(self.define.costTitles[self.curExperienceCostType])
  self.widgets.btn_expand_activity:setTitle(self.define.saleTitles[self.curSaleType].title)
  self.widgets.btn_switch_upStore:setSelected(true)
  self:SetActivityItemVisible(nil)
  if param then
    self:ShowModel(param.modelInfo)
    self:SetItemInfo(param.itemData)
  end
  self:OnBtnTryPriceSwitchClick()
end

function SkinItemSetFrameView:ShowModel(modelInfo)
  print("ShowModel:", modelInfo)
  if not modelInfo then
    return
  end
  self.modelInfo = modelInfo or {}
  GetInst("NewDeveloperStoreSkinUIHelper"):ShowSkinModel(self.widgets.modelview, modelInfo)
end

function SkinItemSetFrameView:RefreshModel()
  if not self.modelInfo then
    return
  end
  GetInst("NewDeveloperStoreSkinUIHelper"):ShowSkinModel(self.widgets.modelview, self.modelInfo)
end

function SkinItemSetFrameView:SetItemInfo(itemData)
  if not itemData then
    return
  end
  self.curItemData = GetInst("NewDeveloperStoreSkinDataHelper"):GetMakeModeConsorData(itemData)
  self.curCostType = self.curItemData.currency_type_client
  self.curExperienceCostType = self.curItemData.currency_type2_client
  self.curSaleType = self.curItemData.sale_type
  self.curPos = self.curItemData.real_pos
  self.skinID = self.curItemData.skin_id
  self.productID = self.curItemData.product_id
  self.input_name:setText(self.curItemData.name)
  self.input_desc:setText(self.curItemData.desc)
  self.input_price:setText(self.curItemData.prize_)
  self.widgets.btn_check_tryPrice:setSelected(self.curItemData.valid_day > 0)
  self.input_day:setText(self.curItemData.valid_day)
  self.input_price2:setText(self.curItemData.prize2_)
  self.widgets.btn_switch_hideProp:setSelected(self.curItemData.is_hide == 1)
  self.widgets.btn_switch_upStore:setSelected(self.curItemData.state == 1)
  self.widgets.btn_expand_costType:setTitle(self.define.costTitles[self.curItemData.currency_type_client])
  self.widgets.btn_expand_costType2:setTitle(self.define.costTitles[self.curItemData.currency_type2_client])
  self.widgets.btn_expand_activity:setTitle(self.define.saleTitles[self.curItemData.sale_type].title)
  self.input_sellTime:setText(self.curItemData.discount_time_limit or self.curItemData.onsale_time_limit or "")
  self.input_disCount:setText(self.curItemData.prize_discount or "")
  self:SetActivityItemVisible(self.define.saleTitles[itemData.sale_type].extend)
end

function SkinItemSetFrameView:OnList_costTypeRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GComponent")
  local lbl_costType = item:getChild("label_desc")
  lbl_costType:setText(self.define.costTitles[idx])
  local control = item:getController("c1")
  if idx == self.curCostType then
    control:setSelectedIndex(self.define.selectState.SELECT)
  else
    control:setSelectedIndex(self.define.selectState.NO_SELECT)
  end
end

function SkinItemSetFrameView:OnList_costType2Renderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GComponent")
  local lbl_costType = item:getChild("label_desc")
  lbl_costType:setText(self.define.costTitles[idx])
  local control = item:getController("c1")
  if idx == self.curExperienceCostType then
    control:setSelectedIndex(self.define.selectState.SELECT)
  else
    control:setSelectedIndex(self.define.selectState.NO_SELECT)
  end
end

function SkinItemSetFrameView:OnList_activity_itemItemRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GComponent")
  local lbl_desc = item:getChild("label_desc")
  lbl_desc:setText(self.define.saleTitles[idx].title)
  local control = item:getController("c1")
  if idx == self.curSaleType then
    control:setSelectedIndex(self.define.selectState.SELECT)
  else
    control:setSelectedIndex(self.define.selectState.NO_SELECT)
  end
end

function SkinItemSetFrameView:IsStrEmpty(str)
  if string_trim(str) == "" then
    return true
  end
  return false
end

function SkinItemSetFrameView:CheckInput()
  local strName = self.input_name:getText()
  local strDesc = self.input_desc:getText()
  if self:IsStrEmpty(strName) or self:IsStrEmpty(strDesc) then
    return false
  end
  if self:IsStrEmpty(self.input_price:getText()) then
    return false
  end
  local price = tonumber(self.input_price:getText()) or 0
  if self.widgets.btn_check_tryPrice:isSelected() then
    if self:IsStrEmpty(self.input_price2:getText()) then
      return false
    end
    if self:IsStrEmpty(self.input_day:getText()) then
      return false
    end
    local price2 = tonumber(self.input_price2:getText()) or 0
    if self.curCostType == self.curExperienceCostType and price < price2 then
      return false, GetS(23224)
    end
  end
  if (self.curSaleType == self.define.saleType.DISCOUNT or self.curSaleType == self.define.saleType.TIME_LIMIT) and self:IsStrEmpty(self.input_sellTime:getText()) then
    return false
  end
  local prize_discount = tonumber(self.input_disCount:getText()) or 0
  if self.curSaleType == self.define.saleType.DISCOUNT and price <= prize_discount then
    return false, GetS(21607)
  end
  return true
end

function SkinItemSetFrameView:SelectCostType(idx)
  self.curCostType = idx
  self.widgets.btn_expand_costType:setTitle(self.define.costTitles[idx])
  self.widgets.list_costType:setNumItems(#self.define.costTitles)
  self.widgets.list_costType:setVisible(false)
end

function SkinItemSetFrameView:SelectExperienceCostType(idx)
  self.curExperienceCostType = idx
  self.widgets.btn_expand_costType2:setTitle(self.define.costTitles[idx])
  self.widgets.list_costType2:setNumItems(#self.define.costTitles)
  self.widgets.list_costType2:setVisible(false)
end

function SkinItemSetFrameView:SelectSaleType(idx)
  self.curSaleType = idx
  self.widgets.btn_expand_activity:setTitle(self.define.saleTitles[idx].title)
  self.widgets.list_activity_item:setNumItems(#self.define.saleTitles)
  self.widgets.list_activity_item:setVisible(false)
  self.lbl_activity_sellTime:setText(self.define.saleTitles[idx].titlelimitLabel or "")
  self:SetActivityItemVisible(self.define.saleTitles[idx].extend)
end

function SkinItemSetFrameView:GetItemConfigData()
  local PAYMENTS = {
    MINIBEAN = 0,
    MINIDIAN = 1,
    MINICOIN = 2,
    STARCOIN = 3,
    FREECOIN = 4,
    INVALID = 5
  }
  local serverPayType = {
    [1] = PAYMENTS.MINICOIN,
    [2] = PAYMENTS.MINIBEAN,
    [3] = PAYMENTS.MINIDIAN
  }
  local costType = serverPayType[self.curCostType]
  local experienceCostType = serverPayType[tonumber(self.curExperienceCostType)]
  local modelID = self.modelInfo and self.modelInfo.modelID or "0"
  local modelfilename = self.modelInfo and self.modelInfo.modelfilename or "0"
  local skinID = CustomModelMgr and CustomModelMgr:getCustomItemID(modelfilename) or "0"
  local data = {
    name = self.input_name:getText(),
    desc = self.input_desc:getText(),
    skin_id = skinID,
    product_id = self.productID,
    prize_ = tonumber(self.input_price:getText()),
    currency_type = costType,
    currency_type_client = self.curCostType,
    prize2_ = tonumber(self.input_price2:getText()),
    valid_day = self.widgets.btn_check_tryPrice:isSelected() and tonumber(self.input_day:getText()) or 0,
    currency_type2 = experienceCostType,
    currency_type2_client = tonumber(self.curExperienceCostType),
    sale_type = self.curSaleType,
    is_hide = self.widgets.btn_switch_hideProp:isSelected() and self.define.VIEW_STATE.HIDE or self.define.VIEW_STATE.SHOW,
    state = self.widgets.btn_switch_upStore:isSelected() and self.define.UPLOAD_STATE.ON or self.define.UPLOAD_STATE.OFF,
    modelInfo = self.modelInfo,
    real_pos = self.curPos,
    rely_map = GetMapIdAndUin(),
    authorUin = AccountManager:getUin()
  }
  if self.curSaleType == self.define.saleType.TIME_LIMIT then
    data.onsale_time_limit = tonumber(self.input_sellTime:getText())
  elseif self.curSaleType == self.define.saleType.DISCOUNT then
    data.discount_time_limit = tonumber(self.input_sellTime:getText())
    data.prize_discount = tonumber(self.input_disCount:getText())
  end
  local consordata = deep_copy_table(data)
  local editType = self.define.EDIT_TYPE.NONE
  if self.curItemData then
    consordata.consor_state = self.curItemData.consor_state
    editType = self.define.EDIT_TYPE.MODIFY
    if self:CheckParamEdit(data) or consordata.consor_state == 0 then
      if GetInst("NewDeveloperStoreSkinDataHelper"):IsCensorAccess() then
        consordata = deep_copy_table(self.curItemData)
      end
      consordata.consor_state = 0
      consordata.consor_data = data
    end
  else
    editType = self.define.EDIT_TYPE.ADD
    consordata.consor_state = 0
    consordata.consor_data = data
  end
  return consordata, editType
end

function SkinItemSetFrameView:ShowOrHideCostTypeList()
  self.widgets.list_costType:setVisible(not self.widgets.list_costType:isVisible())
end

function SkinItemSetFrameView:ShowOrHideExperienceCostTypeList()
  self.widgets.list_costType2:setVisible(not self.widgets.list_costType2:isVisible())
end

function SkinItemSetFrameView:ShowOrActivityTypeList()
  self.widgets.list_activity_item:setVisible(not self.widgets.list_activity_item:isVisible())
end

function SkinItemSetFrameView:SetActivityItemVisible(extendParam)
  self.group_activity_sellTime:setVisible(extendParam and extendParam.time or false)
  self.group_activity_disCount:setVisible(extendParam and extendParam.discount or false)
  self.control_extPos:setSelectedIndex(0)
  if extendParam then
    self.control_extPos:setSelectedIndex(extendParam.ctrl_idx)
  end
end

function SkinItemSetFrameView:SwitchUpStoreClick()
  if not self.widgets.btn_switch_upStore:isSelected() then
    MessageBox(28, GetS(23152), function(btn)
      if btn == "left" then
        self.widgets.btn_switch_upStore:setSelected(false)
      elseif btn == "right" then
        self.widgets.btn_switch_upStore:setSelected(true)
      end
      standReportEvent("6002", "PROP_AVATAT_DETAIL", "Sales", "click", {
        cid = GetMapIdAndUin() or 0,
        standby1 = self.widgets.btn_switch_upStore:isSelected() and 2 or 1
      })
    end)
  else
    standReportEvent("6002", "PROP_AVATAT_DETAIL", "Sales", "click", {
      cid = GetMapIdAndUin() or 0,
      standby1 = self.widgets.btn_switch_upStore:isSelected() and 2 or 1
    })
  end
end

function SkinItemSetFrameView:OnBtnTryPriceSwitchClick()
  if self.widgets.btn_check_tryPrice:isSelected() then
    self.control_try_switch:setSelectedIndex(self.define.TRY_SWITCH.ON)
  else
    self.input_day:setText("")
    self.input_price2:setText("")
    self.curExperienceCostType = self.define.costType.MINI_COIN
    self.widgets.btn_expand_costType2:setTitle(self.define.costTitles[self.curExperienceCostType])
    self.control_try_switch:setSelectedIndex(self.define.TRY_SWITCH.OFF)
  end
  standReportEvent("6002", "PROP_AVATAT_DETAIL", "Trial", "click", {
    cid = GetMapIdAndUin() or 0,
    standby1 = self.widgets.btn_check_tryPrice:isSelected() and 2 or 1
  })
end

function SkinItemSetFrameView:NameInputCheck()
  self.input_name:setText(ReplaceFilterString(self.input_name:getText()))
end

function SkinItemSetFrameView:DescInputCheck()
  self.input_desc:setText(ReplaceFilterString(self.input_desc:getText()))
end

function SkinItemSetFrameView:GetValidNum(num, min, max)
  if max < num then
    num = max
  elseif min > num then
    num = min
  end
  return num
end

function SkinItemSetFrameView:PriceInputCheck()
  local price = tonumber(self.input_price:getText()) or 1
  price = self:GetValidNum(price, self.define.PRICE_LIMIT.MIN, self.define.PRICE_LIMIT.MAX)
  self.input_price:setText(price)
end

function SkinItemSetFrameView:Price2InputCheck()
  local price = tonumber(self.input_price2:getText()) or 1
  price = self:GetValidNum(price, self.define.PRICE_LIMIT.MIN, self.define.PRICE_LIMIT.MAX)
  self.input_price2:setText(price)
end

function SkinItemSetFrameView:DayInputCheck()
  local day = tonumber(self.input_day:getText()) or 1
  day = self:GetValidNum(day, self.define.DAY_LIMIT.MIN, self.define.DAY_LIMIT.MAX)
  self.input_day:setText(day)
end

function SkinItemSetFrameView:CheckParamEdit(data)
  local checkKeys = {
    "name",
    "desc",
    "modelInfo"
  }
  for k, v in pairs(checkKeys) do
    if type(self.curItemData[v]) == "table" then
      for _k, _v in pairs(self.curItemData[v] or {}) do
        if _v ~= data[v][_k] then
          return true
        end
      end
    elseif data[v] ~= self.curItemData[v] then
      return true
    end
  end
  return false
end

function SkinItemSetFrameView:ClickActItem(index)
  GetInst("NewDeveloperStoreSkinUIHelper"):ClickActItem(self.widgets.listview_act, index, self.widgets.modelview, self.modelInfo)
  standReportEvent("6002", "PROP_AVATAT_DETAIL", "Action", "click", {
    cid = GetMapIdAndUin() or 0,
    standby1 = index
  })
end

function SkinItemSetFrameView:UpdateActItem(item, index)
  GetInst("NewDeveloperStoreSkinUIHelper"):UpdateActItem(item, index)
end
