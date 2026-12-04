local SkinItemSetFrameCtrl = Class("SkinItemSetFrameCtrl", ClassList.UIBaseCtrl)

function SkinItemSetFrameCtrl:Create(param)
  return ClassList.SkinItemSetFrameCtrl.new(param)
end

function SkinItemSetFrameCtrl:Init(param)
  self.super:Init(param)
  self.modelInfo = param and param.modelInfo
  self.define.costTitles = {
    GetS(74),
    GetS(372)
  }
  self.define.saleTitles = {
    {
      title = GetS(21611),
      extend = nil
    },
    {
      title = GetS(21670),
      extend = nil
    },
    {
      title = GetS(21671),
      extend = nil
    },
    {
      title = GetS(21629),
      extend = nil
    },
    {
      title = GetS(21630),
      extend = nil
    },
    {
      title = GetS(21631),
      titlelimitLabel = GetS(170246),
      extend = {time = true, ctrl_idx = 1}
    },
    {
      title = GetS(21632),
      titlelimitLabel = GetS(23050),
      extend = {
        time = true,
        discount = true,
        ctrl_idx = 2
      }
    }
  }
  self.define.costType = {MINI_COIN = 1, MINI_BEAN = 2}
  self.define.saleType = GetInst("NewDeveloperStoreSkinDataHelper").define.SALE_TYPE
  self.define.selectState = {NO_SELECT = 0, SELECT = 1}
  self.define.UPLOAD_STATE = GetInst("NewDeveloperStoreSkinDataHelper").define.UPLOAD_STATE
  self.define.VIEW_STATE = GetInst("NewDeveloperStoreSkinDataHelper").define.VIEW_STATE
  self.define.TRY_SWITCH = {ON = 0, OFF = 1}
  self.define.PRICE_LIMIT = {MIN = 1, MAX = 9999}
  self.define.DAY_LIMIT = {MIN = 1, MAX = 90}
  self.define.EDIT_TYPE = {
    NONE = 0,
    ADD = 1,
    MODIFY = 2
  }
  self.define.CENSOR_STATE = GetInst("NewDeveloperStoreSkinDataHelper").define.CENSOR_STATE
end

function SkinItemSetFrameCtrl:Start()
  self.super:Start()
  self.view:InitView()
  g_LuaEvent:addEvent(ET.COPY_CUSTOM_MODEL_TO_MAP_SUCC, handler(self, self.OnRefreshModel))
end

function SkinItemSetFrameCtrl:Refresh()
  self.super:Refresh()
  local param = self.model:GetIncomingParam()
  self.view:RefreshView(param)
  standReportEvent("6002", "PROP_AVATAT_DETAIL", "-", "view", {
    cid = GetMapIdAndUin() or 0
  })
  local Acts_Icon = GetInst("NewDeveloperStoreSkinUIHelper").Acts_Icon
  self.view.widgets.listview_act:setNumItems(#Acts_Icon)
  self.view:ClickActItem(1)
end

function SkinItemSetFrameCtrl:Reset()
  self.super:Reset()
end

function SkinItemSetFrameCtrl:Remove()
  self.super:Reset()
  g_LuaEvent:removeEvent(ET.COPY_CUSTOM_MODEL_TO_MAP_SUCC)
end

function SkinItemSetFrameCtrl:FGUIHandleEvent(eventName)
end

function SkinItemSetFrameCtrl:Btn_closeClick()
  GetInst("MiniUIManager"):CloseUI("SkinItemSetFrameAutoGen")
end

function SkinItemSetFrameCtrl:Btn_helpClick()
  GetInst("UIManager"):Open("CommonHelp", {
    textTitle = GetS(23171),
    textContent = GetS(23221)
  })
  standReportEvent("6002", "PROP_AVATAT_DETAIL", "Help", "click", {
    cid = GetMapIdAndUin() or 0
  })
end

function SkinItemSetFrameCtrl:Btn_deleteClick()
  MessageBox(28, GetS(23229), function(btn)
    if btn == "left" then
      GetInst("NewDeveloperStoreSkinDataHelper"):RemoveCurSkinItem()
      g_LuaEvent:dispatchEvent(ET.DEVELOPER_STORE_SKIN_PROP_LIST_CHANGE)
      self:Btn_closeClick()
    elseif btn == "right" then
    end
  end)
  standReportEvent("6002", "PROP_AVATAT_DETAIL", "Delete", "click", {
    cid = GetMapIdAndUin() or 0
  })
end

function SkinItemSetFrameCtrl:Btn_okClick()
  if self.model:GetOnSaveProduct() then
    return
  end
  self.model:SetOnSaveProduct(true)
  standReportEvent("6002", "PROP_AVATAT_DETAIL", "Save", "click", {
    cid = GetMapIdAndUin() or 0
  })
  local itemCfg, editType = self.view:GetItemConfigData()
  if itemCfg.consor_data and type(itemCfg.consor_data) == "table" and next(itemCfg.consor_data) then
    GetInst("NewDeveloperStoreSkinDataHelper"):ReqCensorSkinNameDesc(itemCfg.consor_data, function(code, data)
      if code == ErrorCode.OK then
        self:SaveProduct(editType, itemCfg)
      else
        self.model:SetOnSaveProduct(false)
      end
    end)
  else
    self:SaveProduct(editType, itemCfg)
  end
end

function SkinItemSetFrameCtrl:SaveProduct(editType, itemCfg)
  if editType ~= self.define.EDIT_TYPE.NONE then
    local ok, msg = self.view:CheckInput()
    if not ok then
      ShowGameTips(msg or GetS(23226))
      self.model:SetOnSaveProduct()
      return
    end
    if editType == self.define.EDIT_TYPE.ADD and GetInst("NewDeveloperStoreSkinDataHelper"):IsSkinCfgExist(itemCfg) then
      ShowGameTipsWithoutFilter(GetS(23006))
      self.model:SetOnSaveProduct()
      return
    end
    if editType == self.define.EDIT_TYPE.MODIFY then
      GetInst("NewDeveloperStoreSkinDataHelper"):ModifyProduct(itemCfg)
    elseif editType == self.define.EDIT_TYPE.ADD then
      GetInst("NewDeveloperStoreSkinDataHelper"):AddSkinProducts(itemCfg)
    end
    g_LuaEvent:dispatchEvent(ET.DEVELOPER_STORE_SKIN_PROP_LIST_CHANGE)
  end
  self.model:SetOnSaveProduct(false)
  self:Btn_closeClick()
end

function SkinItemSetFrameCtrl:Btn_expand_costTypeClick()
  self.view:ShowOrHideCostTypeList()
end

function SkinItemSetFrameCtrl:List_costTypeClickItem(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local listview = self.view.widgets.list_costType
  local index = listview:getChildIndex(item) + 1
  standReportEvent("6002", "PROP_AVATAT_DETAIL", "ForeverCurrency", "click", {
    cid = GetMapIdAndUin() or 0,
    standby1 = index
  })
  self.view:SelectCostType(index)
end

function SkinItemSetFrameCtrl:List_costTypeRenderer(comp, idx, obj)
  local luaIdx = idx + 1
  self.view:OnList_costTypeRenderer(comp, luaIdx, obj)
end

function SkinItemSetFrameCtrl:Btn_check_tryPriceClick()
  self.view:OnBtnTryPriceSwitchClick()
end

function SkinItemSetFrameCtrl:NameInputCheck()
  self.view:NameInputCheck()
end

function SkinItemSetFrameCtrl:DescInputCheck()
  self.view:DescInputCheck()
end

function SkinItemSetFrameCtrl:PriceInputCheck()
  self.view:PriceInputCheck()
end

function SkinItemSetFrameCtrl:Price2InputCheck()
  self.view:Price2InputCheck()
end

function SkinItemSetFrameCtrl:DayInputCheck()
  self.view:DayInputCheck()
end

function SkinItemSetFrameCtrl:Btn_reelectClick()
  local incomingParam = self.model:GetIncomingParam()
  local curItemData = incomingParam.itemData
  GetInst("NewDeveloperStoreSkinUIHelper"):OpenLibModelSelector(curItemData)
  self:Btn_closeClick()
end

function SkinItemSetFrameCtrl:Btn_expand2Click()
  self.view:ShowOrHideExperienceCostTypeList()
end

function SkinItemSetFrameCtrl:List_costType2ClickItem(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local listview = self.view.widgets.list_costType2
  local index = listview:getChildIndex(item) + 1
  standReportEvent("6002", "PROP_AVATAT_DETAIL", "TrialCurrency", "click", {
    cid = GetMapIdAndUin() or 0,
    standby1 = index
  })
  self.view:SelectExperienceCostType(index)
end

function SkinItemSetFrameCtrl:List_costType2Renderer(comp, idx, obj)
  local luaIdx = idx + 1
  self.view:OnList_costType2Renderer(comp, luaIdx, obj)
end

function SkinItemSetFrameCtrl:Btn_expand_activityClick()
  self.view:ShowOrActivityTypeList()
  standReportEvent("6002", "PROP_AVATAT_DETAIL", "Activity", "click", {
    cid = GetMapIdAndUin() or 0
  })
end

function SkinItemSetFrameCtrl:List_activity_itemClickItem(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local listview = self.view.widgets.list_activity_item
  local index = listview:getChildIndex(item) + 1
  self.view:SelectSaleType(index)
  standReportEvent("6002", "PROP_AVATAT_DETAIL", "Activity", "click", {
    cid = GetMapIdAndUin() or 0,
    standby1 = index
  })
end

function SkinItemSetFrameCtrl:List_activity_itemItemRenderer(comp, idx, obj)
  local luaIdx = idx + 1
  self.view:OnList_activity_itemItemRenderer(comp, luaIdx, obj)
end

function SkinItemSetFrameCtrl:Btn_switch_hidePropClick()
  local isSelec = self.view.widgets.btn_switch_hideProp:isSelected()
  standReportEvent("6002", "PROP_AVATAT_DETAIL", "Hide", "click", {
    cid = GetMapIdAndUin() or 0,
    standby1 = isSelec and 2 or 1
  })
end

function SkinItemSetFrameCtrl:Btn_switch_upStoreClick()
  self.view:SwitchUpStoreClick()
end

function SkinItemSetFrameCtrl:Btn_scaleMaxClick()
  GetInst("NewDeveloperStoreSkinUIHelper"):ScaleMaxClick(self.view.widgets.modelview)
end

function SkinItemSetFrameCtrl:Btn_scaleMinClick()
  GetInst("NewDeveloperStoreSkinUIHelper"):ScaleMinClick(self.view.widgets.modelview)
end

function SkinItemSetFrameCtrl:Model3DTouchBegin(obj, context)
  GetInst("NewDeveloperStoreSkinUIHelper"):Model3DTouchBegin(context, self.view.widgets.modelview)
end

function SkinItemSetFrameCtrl:Model3DTouchMove(obj, context)
  GetInst("NewDeveloperStoreSkinUIHelper"):Model3DTouchMove(context, self.view.widgets.modelview)
end

function SkinItemSetFrameCtrl:OnRefreshModel()
  self.view:RefreshModel()
end

function SkinItemSetFrameCtrl:Listview_actClickItem(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local listview = tolua.cast(obj, "miniui.GList")
  local viewIndex = listview:getChildIndex(item) + 1
  local itemIndex = listview:childIndexToItemIndex(viewIndex)
  self.view:ClickActItem(itemIndex)
end

function SkinItemSetFrameCtrl:Listview_actItemRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GComponent")
  self.view:UpdateActItem(item, idx + 1)
end
