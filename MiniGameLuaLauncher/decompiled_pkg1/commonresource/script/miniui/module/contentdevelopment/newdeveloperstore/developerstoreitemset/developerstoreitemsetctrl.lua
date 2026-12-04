local DeveloperStoreItemSetCtrl = Class("DeveloperStoreItemSetCtrl", ClassList.UIBaseCtrl)

function DeveloperStoreItemSetCtrl:Create(param)
  return ClassList.DeveloperStoreItemSetCtrl.new(param)
end

function DeveloperStoreItemSetCtrl:Init(param)
  self.super:Init(param)
  self.viewType = {main = 0, create_prop_type = 1}
  self.curType = nil
end

function DeveloperStoreItemSetCtrl:Start()
  self.super:Start()
  self.view:InitView()
  if self.view.widgets.input_create_prop then
    GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.input_create_prop, UIEventType_TextChange, function(obj, context)
      self:UpdateCreatePropTypeWidget()
    end)
  end
end

function DeveloperStoreItemSetCtrl:Refresh()
  threadpool:work(function()
    self.super:Refresh()
    self:initData()
    self:OpenView(self.viewType.main)
    standReportEvent("6002", "PROP_WARES_DETAIL", "-", "view", {
      cid = G_GetFromMapid()
    })
  end)
end

function DeveloperStoreItemSetCtrl:Reset()
  self.super:Reset()
  GetInst("DevelopStoreDataManager"):SetIsSelectAddPropBtn(false)
end

function DeveloperStoreItemSetCtrl:FGUIHandleEvent(eventName)
end

function DeveloperStoreItemSetCtrl:GetShowTypeTbl()
  self.showTypeTbl = self.showTypeTbl or {
    normal = 0,
    input_num = 1,
    switch = 2,
    list = 3,
    title = 4,
    input_condition = 5,
    input_num_unit = 6
  }
  return self.showTypeTbl
end

function DeveloperStoreItemSetCtrl:GetSubTitleTbl()
  self.subTitleTbl = self.subTitleTbl or {base_info = 0, extend_setting = 1}
  return self.subTitleTbl
end

function DeveloperStoreItemSetCtrl:initData()
  local CurrencyType = g_DeveloperConfig.Developer.CurrencyType
  local TagType = g_DeveloperConfig.Developer.TagType
  local DevStoreDataMgr = GetInst("DevelopStoreDataManager")
  self.setData = {}
  self.setData.curMoneyTypeSelectIdx = CurrencyType.Money
  self.setData.curTagTypeSelectIdx = TagType.None
  self.setData.curPropTypeSelectIdx = 2
  self.setData.curSetCoin = nil
  self.setData.curSetBean = nil
  self.setData.curSetPoint = nil
  self.setData.curTimeLimit = nil
  self.setData.curTimeLimitSale = nil
  self.setData.curTimeLimitSaleNum = nil
  self.setData.curDiscountPrice = nil
  self.setData.curWatchAd = false
  self.setData.curVisible = true
  self.setData.curUpdown = true
  self.setData.curBuyLimit = nil
  self.setData.curBuyLimitNum = nil
  self.curItemData = {}
  local propInfo = GetInst("DevelopStoreDataManager"):GetCurClickPropDef()
  if propInfo then
    local id = propInfo.ItemID
    local def = ModEditorMgr:getItemDefById(id) or ModEditorMgr:getBlockItemDefById(id) or ItemDefCsv:get(id)
    if def then
      self.curItemData = {id = id}
    end
    self.setData.curMoneyTypeSelectIdx = propInfo.CostType
    self.setData.curTagTypeSelectIdx = propInfo.Tag
    local StoreGroupTypeMap = DevStoreDataMgr:GetStoreGroupTypeMap()
    for k, v in pairs(StoreGroupTypeMap or {}) do
      if propInfo.ItemGroup == v.GroupID then
        self.setData.curPropTypeSelectIdx = v.Pos + 1
        break
      end
    end
    if self.setData.curMoneyTypeSelectIdx == CurrencyType.Money then
      self.setData.curSetCoin = propInfo.CostNum
    elseif self.setData.curMoneyTypeSelectIdx == CurrencyType.Coin then
      self.setData.curSetBean = propInfo.CostNum
    elseif self.setData.curMoneyTypeSelectIdx == CurrencyType.MiniPoint then
      self.setData.curSetPoint = propInfo.MiniPoint
    elseif self.setData.curMoneyTypeSelectIdx == CurrencyType.MiniPointAndMiniCoin then
      self.setData.curSetCoin = propInfo.CostNum
      self.setData.curSetPoint = propInfo.MiniPoint
    end
    if self.setData.curTagTypeSelectIdx == TagType.Timelimit then
      self.setData.curTimeLimit = propInfo.PropCurTime
      if propInfo.LimitTimeSaleNum == 0 then
        self.setData.curTimeLimitSale = false
        self.setData.curTimeLimitSaleNum = nil
      else
        self.setData.curTimeLimitSale = true
        self.setData.curTimeLimitSaleNum = propInfo.LimitTimeSaleNum
      end
    elseif self.setData.curTagTypeSelectIdx == TagType.Discount then
      self.setData.curTimeLimit = propInfo.PropCurTime
      self.setData.curDiscountPrice = propInfo.DiscountCostNum
    end
    self.setData.curWatchAd = propInfo.ADExchange == 1
    self.setData.curVisible = propInfo.Visible ~= 0
    self.setData.curUpdown = propInfo.Updown ~= 0
    if propInfo.LimitBuyNum == 0 then
      self.setData.curBuyLimit = false
      self.setData.curBuyLimitNum = nil
    else
      self.setData.curBuyLimit = true
      self.setData.curBuyLimitNum = propInfo.LimitBuyNum
    end
  else
    self.setData.curPropTypeSelectIdx = gSelectPropType + 1
  end
end

function DeveloperStoreItemSetCtrl:OpenView(toType, param)
  self.view.root:getChildByPath("n1"):getController("c1"):setSelectedIndex(toType)
  self.curType = toType
  param = param or {}
  if toType == self.viewType.main then
    self:OpenMainView(param)
  elseif toType == self.viewType.create_prop_type then
    self:OpenCreatePropTypeView(param)
  end
end

function DeveloperStoreItemSetCtrl:GetBaseInfoTbl()
  local tbl = {}
  tbl[#tbl + 1] = self:GetSubTitleData(self:GetSubTitleTbl().base_info)
  tbl[#tbl + 1] = self:GetMoneyTypeData()
  local CurrencyType = g_DeveloperConfig.Developer.CurrencyType
  local TagType = g_DeveloperConfig.Developer.TagType
  if self.setData.curMoneyTypeSelectIdx == CurrencyType.Money then
    if self.setData.curTagTypeSelectIdx == TagType.Discount then
      tbl[#tbl + 1] = self:GetCoinInputNumData({
        title = GetS(21627)
      })
    else
      tbl[#tbl + 1] = self:GetCoinInputNumData({
        title = GetS(21622)
      })
    end
  elseif self.setData.curMoneyTypeSelectIdx == CurrencyType.Coin then
    if self.setData.curTagTypeSelectIdx == TagType.Discount then
      tbl[#tbl + 1] = self:GetBeanInputNumData({
        title = GetS(21627)
      })
    else
      tbl[#tbl + 1] = self:GetBeanInputNumData({
        title = GetS(21622)
      })
    end
  elseif self.setData.curMoneyTypeSelectIdx == CurrencyType.MiniPoint then
    if self.setData.curTagTypeSelectIdx == TagType.Discount then
      tbl[#tbl + 1] = self:GetPointInputNumData({
        title = GetS(21627)
      })
    else
      tbl[#tbl + 1] = self:GetPointInputNumData({
        title = GetS(21622)
      })
    end
  elseif self.setData.curMoneyTypeSelectIdx == CurrencyType.MiniPointAndMiniCoin then
    tbl[#tbl + 1] = self:GetPointInputNumData({
      title = GetS(23044)
    })
    tbl[#tbl + 1] = self:GetCoinInputNumData({
      title = GetS(23043)
    })
  end
  tbl[#tbl + 1] = self:GetPropTypeDataForList()
  return tbl
end

function DeveloperStoreItemSetCtrl:GetExtendSettingTbl()
  local tbl = {}
  tbl[#tbl + 1] = self:GetSubTitleData(self:GetSubTitleTbl().extend_setting)
  tbl[#tbl + 1] = self:GetTagTypeData()
  local CurrencyType = g_DeveloperConfig.Developer.CurrencyType
  local TagType = g_DeveloperConfig.Developer.TagType
  if self.setData.curTagTypeSelectIdx == TagType.Timelimit then
    tbl[#tbl + 1] = self:GetSaleTimeLimitInputNumData({
      title = GetS(21902)
    })
    tbl[#tbl + 1] = self:GetLimitTimeLimitBuyData()
    standReportEvent("6002", "PROP_WARES_DETAIL", "ActivityLimited", "view", {
      cid = G_GetFromMapid()
    })
  elseif self.setData.curTagTypeSelectIdx == TagType.Discount and self.setData.curMoneyTypeSelectIdx ~= CurrencyType.MiniPointAndMiniCoin then
    tbl[#tbl + 1] = self:GetSaleTimeLimitInputNumData({
      title = GenerateUBBStr(GetS(21635))
    })
    tbl[#tbl + 1] = self:GetSaleDiscountInputNumData({
      title = GenerateUBBStr(GetS(21633))
    })
  end
  tbl[#tbl + 1] = self:GetLimitBuyData()
  tbl[#tbl + 1] = self:GetVisibleData()
  if self.setData.curTagTypeSelectIdx ~= TagType.Discount and self.setData.curMoneyTypeSelectIdx ~= CurrencyType.MiniPointAndMiniCoin then
    tbl[#tbl + 1] = self:GetAdData()
  end
  tbl[#tbl + 1] = self:GetUpdownData()
  return tbl
end

function DeveloperStoreItemSetCtrl:OpenMainView(param)
  self.curItemData = self.curItemData or {}
  self.view:RefreshCurSetItemView(self.curItemData)
  local listData = {}
  local baseInfoTbl = self:GetBaseInfoTbl()
  local extendSettingTbl = self:GetExtendSettingTbl()
  for i, data in ipairs(baseInfoTbl) do
    listData[i] = data
  end
  local idx = #listData
  for i, data in ipairs(extendSettingTbl) do
    listData[idx + i] = data
  end
  self.view:RefreshListRule(listData)
end

function DeveloperStoreItemSetCtrl:UpdateCreatePropTypeWidget()
  local text = self.view.widgets.input_create_prop:getText()
  local textLen = Utf8StringLen(text)
  local btnEnable = true
  if textLen <= 0 or 5 < textLen then
    btnEnable = false
  end
  self.view.widgets.btn_ok_create_prop:setTouchable(btnEnable)
  self.view.widgets.btn_ok_create_prop:setGrayed(not btnEnable)
end

function DeveloperStoreItemSetCtrl:OpenCreatePropTypeView(param)
  self.view.widgets.input_create_prop:setText("")
  self.view.widgets.btn_ok_create_prop:setTouchable(false)
  self.view.widgets.btn_ok_create_prop:setGrayed(true)
  self.view:RefreshInputPropName(function(obj, context, input)
    threadpool:work(function()
      local mapId, authorUin = GetMapIdAndUin()
      if mapId == 0 or authorUin == 0 then
        return
      end
      local name = input:getText()
      local lenth, aNum, hNum = EditUtf8Len(name)
      local len = string.len(name)
      if name == "" then
        ShowGameTips(GetS(23035))
        return
      elseif 15 < len or 10 < lenth then
        ShowGameTips(GetS(23031))
        return
      elseif DefMgr:checkFilterString(name) then
        input:setText("")
        ShowGameTips(GetS(23032))
        return
      end
      local StoreGroupType = {}
      StoreGroupType.GroupID = GenStoreGroupID()
      if StoreGroupType.GroupID == 0 then
        ShowGameTips(GetS(23037))
        return
      end
      if not uploadStoreGroupInfo() then
        return
      end
      StoreGroupType.GroupName = name
      StoreGroupType.Pos = #gStoreGroupTypList == 0 and 11 or #gStoreGroupTypList + 1
      if DeveloperStoreAdditemgroup(authorUin, mapId, StoreGroupType) then
        table.insert(gStoreGroupTypList, StoreGroupType.GroupID)
        local StoreGroupTypeMap = GetInst("DevelopStoreDataManager"):GetStoreGroupTypeMap()
        StoreGroupTypeMap[StoreGroupType.GroupID] = deep_copy_table(StoreGroupType)
        ShowGameTips(GetS(4079))
        buildPropTypeList(1, false, true)
        buildSelectPropTypeList()
        self.setData.curPropTypeSelectIdx = StoreGroupType.Pos + 1
        self:OpenView(self.viewType.main)
      end
    end)
  end)
end

function DeveloperStoreItemSetCtrl:Btn_closeClick()
  GetInst("MiniUIManager"):CloseUI("DeveloperStoreItemSetAutoGen")
  standReportEvent("6002", "PROP_WARES_DETAIL", "Close", "Click", {
    cid = G_GetFromMapid()
  })
end

function DeveloperStoreItemSetCtrl:BtnCreatePropTypeNodeCloseClick()
  self:OpenView(self.viewType.main)
end

function DeveloperStoreItemSetCtrl:GetMoneyTypeSelectListData()
  local function callback(obj, context, idx, data)
    self.setData.curMoneyTypeSelectIdx = idx
    
    self:OpenView(self.viewType.main)
  end
  
  local listData = {
    title = GetS(21668),
    sub_title = GetS(21614),
    itemData = {
      {
        controllType = 0,
        title = GetS(74)
      },
      {
        controllType = 0,
        title = GetS(372)
      },
      {
        controllType = 0,
        title = GetS(23042)
      },
      {
        controllType = 0,
        title = GetS(23042) .. "+" .. GetS(74)
      }
    },
    defaultSelect = self.setData.curMoneyTypeSelectIdx
  }
  for i, v in ipairs(listData.itemData or {}) do
    v.callback = callback
  end
  return listData
end

function DeveloperStoreItemSetCtrl:GetMoneyTypeData()
  local btnTitle = ""
  local listData = self:GetMoneyTypeSelectListData()
  if listData and listData.itemData and listData.itemData[listData.defaultSelect] then
    btnTitle = listData.itemData[listData.defaultSelect].title
  end
  
  local function callback(listBg, list)
    if listData and type(listData.itemData) == "table" and next(listData.itemData) and not listBg:isVisible() then
      listBg:setVisible(true)
      list:setVisible(true)
    else
      listBg:setVisible(false)
      list:setVisible(false)
    end
  end
  
  return {
    type = self:GetShowTypeTbl().normal,
    title = GetS(21626),
    btnTitle = btnTitle,
    listData = listData,
    defaultSelect = listData.defaultSelect or 1,
    callback = callback
  }
end

function DeveloperStoreItemSetCtrl:GetTagTypeSelectListData()
  local function callback(obj, context, idx, data)
    standReportEvent("6002", "PROP_WARES_DETAIL", "Activity", "click", {
      cid = G_GetFromMapid(),
      
      standby1 = idx
    })
    self.setData.curTagTypeSelectIdx = idx
    self:OpenView(self.viewType.main)
  end
  
  local listData = {
    title = GetS(21672),
    sub_title = GetS(21612),
    itemData = {
      {
        controllType = 0,
        title = GetS(21611)
      },
      {
        controllType = 0,
        title = GetS(21670)
      },
      {
        controllType = 0,
        title = GetS(21671)
      },
      {
        controllType = 0,
        title = GetS(21629)
      },
      {
        controllType = 0,
        title = GetS(21630)
      },
      {
        controllType = 0,
        title = GetS(21631)
      }
    },
    defaultSelect = self.setData.curTagTypeSelectIdx
  }
  if self.setData.curMoneyTypeSelectIdx == g_DeveloperConfig.Developer.CurrencyType.MiniPointAndMiniCoin then
    if self.setData.curTagTypeSelectIdx == g_DeveloperConfig.Developer.TagType.Discount then
      self.setData.curTagTypeSelectIdx = g_DeveloperConfig.Developer.TagType.None
      listData.itemData.defaultSelect = g_DeveloperConfig.Developer.TagType.None
    end
  else
    table.insert(listData.itemData, {
      controllType = 0,
      title = GetS(21632)
    })
  end
  for i, v in ipairs(listData.itemData or {}) do
    v.callback = callback
  end
  return listData
end

function DeveloperStoreItemSetCtrl:GetTagTypeData()
  local btnTitle = ""
  local listData = self:GetTagTypeSelectListData()
  if listData and listData.itemData and listData.itemData[listData.defaultSelect] then
    btnTitle = listData.itemData[listData.defaultSelect].title
  end
  
  local function callback(listBg, list)
    if listData and type(listData.itemData) == "table" and next(listData.itemData) and not listBg:isVisible() then
      listBg:setVisible(true)
      list:setVisible(true)
    else
      listBg:setVisible(false)
      list:setVisible(false)
    end
  end
  
  return {
    type = self:GetShowTypeTbl().normal,
    title = GetS(21901),
    btnTitle = btnTitle,
    listData = listData,
    defaultSelect = listData.defaultSelect or 1,
    callback = callback
  }
end

function DeveloperStoreItemSetCtrl:GetPropTypeSelectListData()
  local function callback(obj, context, idx, data)
    self.view.root:getChildByPath("n1.prop_type_select_node.list")
    
    self.setData.curPropTypeSelectIdx = idx
    self:OpenView(self.viewType.main)
  end
  
  local function addPropTypeCallback(obj, context, idx, data)
    local obj = tolua.cast(obj, "miniui.GButton")
    if obj and obj.setSelected then
      obj:setSelected(false)
    end
    self:OpenView(self.viewType.create_prop_type)
  end
  
  local listData = {
    title = GetS(23033),
    sub_title = GetS(23034),
    itemData = {},
    defaultSelect = self.setData.curPropTypeSelectIdx
  }
  local DevStoreDataMgr = GetInst("DevelopStoreDataManager")
  local maxPropTypeCount = DevStoreDataMgr:GetGroupTypeMaxNum()
  if maxPropTypeCount > #listData.itemData then
    listData.itemData[#listData.itemData + 1] = {
      controllType = 1,
      title = GetS(23036),
      callback = addPropTypeCallback
    }
  end
  local StoreGroupTypeMap = DevStoreDataMgr:GetStoreGroupTypeMap()
  for k, v in pairs(StoreGroupTypeMap) do
    listData.itemData[v.Pos + 1] = {
      controllType = 0,
      title = v.GroupName or "",
      callback = callback,
      GroupID = v.GroupID
    }
  end
  return listData
end

function DeveloperStoreItemSetCtrl:GetPropTypeDataForList()
  local listData = self:GetPropTypeSelectListData()
  return {
    type = self:GetShowTypeTbl().list,
    title = GetS(23011),
    listData = listData,
    defaultSelect = listData.defaultSelect,
    callback = function()
      self:OpenView(self.viewType.main)
    end
  }
end

function DeveloperStoreItemSetCtrl:GetCoinInputNumData(data)
  local code, cfg = GetInst("DevelopStoreDataManager"):GetDeveloperCfg()
  if code ~= ErrorCode.OK then
    cfg = {}
  end
  data = data or {}
  return self:GetInputNumData({
    min = 1,
    max = cfg.LimitMapStoreItemMiniCoinPrice or 1,
    default_value = self.setData.curSetCoin or 10,
    setDataKey = "curSetCoin",
    title = data.title or "",
    tips = data.tips
  })
end

function DeveloperStoreItemSetCtrl:GetBeanInputNumData(data)
  local code, cfg = GetInst("DevelopStoreDataManager"):GetDeveloperCfg()
  if code ~= ErrorCode.OK then
    cfg = {}
  end
  data = data or {}
  return self:GetInputNumData({
    min = 5,
    max = cfg.LimitMapStoreItemMiniBeanPrice or 5,
    default_value = self.setData.curSetBean or 10,
    setDataKey = "curSetBean",
    title = data.title or "",
    tips = data.tips
  })
end

function DeveloperStoreItemSetCtrl:GetPointInputNumData(data)
  local code, cfg = GetInst("DevelopStoreDataManager"):GetDeveloperCfg()
  if code ~= ErrorCode.OK then
    cfg = {}
  end
  data = data or {}
  return self:GetInputNumData({
    min = 5,
    max = cfg.LimitMapStoreItemMiniPointPrice or 5,
    default_value = self.setData.curSetPoint or 10,
    setDataKey = "curSetPoint",
    title = data.title or "",
    tips = data.tips
  })
end

function DeveloperStoreItemSetCtrl:GetSaleTimeLimitInputNumData(data)
  return self:GetInputNumData({
    type = self:GetShowTypeTbl().input_num_unit,
    min = 1,
    max = 90,
    default_value = self.setData.curTimeLimit or 7,
    setDataKey = "curTimeLimit",
    title = data.title or "",
    unit = GetS(23107),
    tips = data.tips
  })
end

function DeveloperStoreItemSetCtrl:GetSaleDiscountInputNumData(data)
  local curBasePrice
  local CurrencyType = g_DeveloperConfig.Developer.CurrencyType
  if self.setData.curMoneyTypeSelectIdx == CurrencyType.Money then
    curBasePrice = self:GetCoinInputNumData()
    curBasePrice.default_value = 8
  elseif self.setData.curMoneyTypeSelectIdx == CurrencyType.Coin then
    curBasePrice = self:GetBeanInputNumData()
    curBasePrice.default_value = 8
  elseif self.setData.curMoneyTypeSelectIdx == CurrencyType.MiniPoint then
    curBasePrice = self:GetPointInputNumData()
    curBasePrice.default_value = 9
  end
  curBasePrice = curBasePrice or {min = 1, max = 1}
  return self:GetInputNumData({
    min = math.max(1, curBasePrice.min - 1),
    max = curBasePrice.max - 1,
    default_value = self.setData.curDiscountPrice or curBasePrice.default_value,
    setDataKey = "curDiscountPrice",
    title = data.title or "",
    tips = data.tips
  })
end

function DeveloperStoreItemSetCtrl:GetInputNumData(data)
  data = data or {}
  if data.setDataKey then
    self.setData[data.setDataKey] = data.default_value or 1
  end
  local inputNumData = {
    type = data.type or self:GetShowTypeTbl().input_num,
    title = data.title or "",
    min = data.min or 1,
    max = data.max or 100,
    default_value = data.default_value or 1,
    unit = data.unit or "",
    callback = function(obj, context)
      self.setData[data.setDataKey] = tonumber(obj:getText())
    end
  }
  if data.tips then
    function inputNumData.title_callback(obj, context)
      self.view:ShowSafetyCheckTips(data.tips, obj:localToGlobal({0, 0}))
    end
  end
  return inputNumData
end

function DeveloperStoreItemSetCtrl:GetAdData()
  return {
    type = self:GetShowTypeTbl().switch,
    title = GetS(16374),
    default_open = self.setData.curWatchAd,
    callback = function(obj, context)
      self.setData.curWatchAd = obj:isSelected()
      local stb1 = obj:isSelected() and 2 or 1
      standReportEvent("6002", "PROP_WARES_DETAIL", "Ad", "click", {
        cid = G_GetFromMapid(),
        standby1 = stb1
      })
    end
  }
end

function DeveloperStoreItemSetCtrl:GetLimitTimeLimitBuyData(data)
  data = data or {}
  return {
    type = self:GetShowTypeTbl().input_condition,
    title = GetS(23198),
    title_condition = GetS(23199),
    unit = GetS(23190),
    min = data.min or 1,
    max = data.max or 100000,
    default_check = self.setData.curTimeLimitSale or false,
    default_value = self.setData.curTimeLimitSaleNum or 500,
    callback = function(obj, context)
      self.setData.curTimeLimitSaleNum = tonumber(obj:getText())
    end,
    callback2 = function(obj, context, btnSelected, input_num_node_condition)
      input_num_node_condition:setVisible(btnSelected)
      self.setData.curTimeLimitSale = obj:isSelected()
      self.setData.curTimeLimitSaleNum = self.setData.curTimeLimitSaleNum or 500
      local stb1 = obj:isSelected() and 2 or 1
      standReportEvent("6002", "PROP_WARES_DETAIL", "ActivityLimited", "click", {
        cid = G_GetFromMapid(),
        standby1 = stb1
      })
    end
  }
end

function DeveloperStoreItemSetCtrl:GetLimitBuyData(data)
  data = data or {}
  return {
    type = self:GetShowTypeTbl().input_condition,
    title = GetS(23189),
    title_condition = GetS(23192),
    unit = GetS(23190),
    min = data.min or 1,
    max = data.max or 1000,
    default_check = self.setData.curBuyLimit or false,
    default_value = self.setData.curBuyLimitNum or 10,
    callback = function(obj, context)
      self.setData.curBuyLimitNum = tonumber(obj:getText())
    end,
    callback2 = function(obj, context, btnSelected, input_num_node_condition)
      input_num_node_condition:setVisible(btnSelected)
      self.setData.curBuyLimit = obj:isSelected()
      self.setData.curBuyLimitNum = self.setData.curBuyLimitNum or 10
      local stb1 = obj:isSelected() and 2 or 1
      standReportEvent("6002", "PROP_WARES_DETAIL", "Quota", "click", {
        cid = G_GetFromMapid(),
        standby1 = stb1
      })
    end
  }
end

function DeveloperStoreItemSetCtrl:GetUpdownData()
  return {
    type = self:GetShowTypeTbl().switch,
    title = GetS(23193),
    default_open = self.setData.curUpdown,
    callback = function(obj, context)
      if not obj:isSelected() then
        local tips = GetS(23194)
        MessageBox(70, tips, function(btn)
          if btn == "left" then
            self.setData.curUpdown = true
            obj:setSelected(true)
            standReportEvent("6002", "PROP_WARES_DETAIL", "Sales", "click", {
              cid = G_GetFromMapid(),
              standby1 = 1
            })
          elseif btn == "right" then
            self.setData.curUpdown = false
            obj:setSelected(false)
            standReportEvent("6002", "PROP_WARES_DETAIL", "Sales", "click", {
              cid = G_GetFromMapid(),
              standby1 = 2
            })
          end
        end)
      else
        self.setData.curUpdown = true
        standReportEvent("6002", "PROP_WARES_DETAIL", "Sales", "click", {
          cid = G_GetFromMapid(),
          standby1 = 1
        })
      end
    end
  }
end

function DeveloperStoreItemSetCtrl:GetVisibleData()
  return {
    type = self:GetShowTypeTbl().switch,
    title = GetS(23195),
    default_open = not self.setData.curVisible,
    callback = function(obj, context)
      self.setData.curVisible = not obj:isSelected()
      local stb1 = obj:isSelected() and 2 or 1
      standReportEvent("6002", "PROP_WARES_DETAIL", "Hide", "click", {
        cid = G_GetFromMapid(),
        standby1 = stb1
      })
    end
  }
end

function DeveloperStoreItemSetCtrl:GetSubTitleData(titleType)
  local subTitle = ""
  local subTitleTbl = self:GetSubTitleTbl()
  if titleType == subTitleTbl.base_info then
    subTitle = GetS(23196)
  elseif titleType == subTitleTbl.extend_setting then
    subTitle = GetS(23197)
  end
  return {
    type = self:GetShowTypeTbl().title,
    title = subTitle
  }
end

function DeveloperStoreItemSetCtrl:RigisterClickEvent(sender, event, call)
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

function DeveloperStoreItemSetCtrl:Btn_Safety_Check_Tips_Click()
  self.view:HideSafetyCheckTips()
end

function DeveloperStoreItemSetCtrl:OpenSelectedItemView()
  ShowDeveloperChooseOriginalFrame()
end

function DeveloperStoreItemSetCtrl:SelectedItem(id)
  self.curItemData = {id = id}
  self.view:RefreshCurSetItemView(self.curItemData)
end

function DeveloperStoreItemSetCtrl:CheckSameId()
  local id = self.curItemData.id or 0
  local StoreSkuList = GetInst("DevelopStoreDataManager"):GetStoreSkuList()
  local skuinfo = GetInst("DevelopStoreDataManager"):GetCurClickPropDef()
  local IsSelectAddPropBtn = GetInst("DevelopStoreDataManager"):GetIsSelectAddPropBtn()
  local bSame = false
  for i = 1, #StoreSkuList do
    if IsSelectAddPropBtn then
      if StoreSkuList[i].ItemID == id then
        bSame = true
        break
      end
    elseif skuinfo and skuinfo.RealPos ~= StoreSkuList[i].RealPos and StoreSkuList[i].ItemID == id then
      bSame = true
      break
    end
  end
  return bSame
end

function DeveloperStoreItemSetCtrl:CheckDiscountVaild()
  local costNum = 0
  local CurrencyType = g_DeveloperConfig.Developer.CurrencyType
  if self.setData.curMoneyTypeSelectIdx == CurrencyType.Money then
    costNum = self.setData.curSetCoin
  elseif self.setData.curMoneyTypeSelectIdx == CurrencyType.Coin then
    costNum = self.setData.curSetBean
  elseif self.setData.curMoneyTypeSelectIdx == CurrencyType.MiniPoint then
    costNum = self.setData.curSetPoint
  end
  if self.setData.curTagTypeSelectIdx == g_DeveloperConfig.Developer.TagType.Discount and costNum <= self.setData.curDiscountPrice then
    return false
  end
  return true
end

function DeveloperStoreItemSetCtrl:AppendItemData(srcItemData)
  local id = self.curItemData.id or 0
  local name = ""
  local desc = ""
  local def = ModEditorMgr:getItemDefById(id) or ModEditorMgr:getBlockItemDefById(id) or ItemDefCsv:get(id)
  if def then
    srcItemData.ItemID = id
    srcItemData.Name = def.Name
    srcItemData.Desc = def.Desc
  end
  srcItemData.ADExchange = self.setData.curWatchAd and 1 or 0
  srcItemData.Visible = self.setData.curVisible and 1 or 0
  srcItemData.Updown = self.setData.curUpdown and 1 or 0
  if self.setData.curBuyLimit then
    srcItemData.LimitBuyNum = self.setData.curBuyLimitNum
  else
    srcItemData.LimitBuyNum = 0
  end
  local CurrencyType = g_DeveloperConfig.Developer.CurrencyType
  if self.setData.curMoneyTypeSelectIdx == CurrencyType.Money then
    srcItemData.CostNum = self.setData.curSetCoin
  elseif self.setData.curMoneyTypeSelectIdx == CurrencyType.Coin then
    srcItemData.CostNum = self.setData.curSetBean
  elseif self.setData.curMoneyTypeSelectIdx == CurrencyType.MiniPoint then
    srcItemData.CostNum = self.setData.curSetPoint
    srcItemData.MiniPoint = self.setData.curSetPoint
  elseif self.setData.curMoneyTypeSelectIdx == CurrencyType.MiniPointAndMiniCoin then
    srcItemData.CostNum = self.setData.curSetCoin
    srcItemData.MiniPoint = self.setData.curSetPoint
    srcItemData.ADExchange = 0
  end
  srcItemData.Tag = self.setData.curTagTypeSelectIdx
  srcItemData.CostType = self.setData.curMoneyTypeSelectIdx
  srcItemData.DiscountCostNum = self.setData.curDiscountPrice or 0
  if self.setData.curTimeLimit then
    srcItemData.LimitStart = utils.ts2day(getServerNow())
    srcItemData.LimitEnd = utils.ts2day(getServerNow() + (self.setData.curTimeLimit or 0) * 3600 * 24)
  end
  if self.setData.curTimeLimitSale then
    srcItemData.LimitTimeSaleNum = self.setData.curTimeLimitSaleNum
  else
    srcItemData.LimitTimeSaleNum = 0
  end
  if self.setData.curTagTypeSelectIdx == g_DeveloperConfig.Developer.TagType.Discount then
    srcItemData.ADExchange = 0
  end
  local listData = self:GetPropTypeSelectListData()
  if listData and listData.itemData and listData.itemData[self.setData.curPropTypeSelectIdx] then
    srcItemData.ItemGroup = listData.itemData[self.setData.curPropTypeSelectIdx].GroupID
  end
  return srcItemData
end

function DeveloperStoreItemSetCtrl:Btn_helpClick(obj, context)
  GetInst("UIManager"):Open("CommonHelp", {
    textTitle = GetS(23171),
    textContent = GetS(23172)
  })
  standReportEvent("6002", "PROP_WARES_DETAIL", "Help", "click", {
    cid = G_GetFromMapid()
  })
  standReportEvent("6002", "PROP_WARES_DETAIL_HELP", "-", "view", {
    cid = G_GetFromMapid()
  })
end

function DeveloperStoreItemSetCtrl:Btn_okClick(obj, context)
  if not self.curItemData or not self.curItemData.id then
    self:Btn_closeClick()
    return
  end
  if self:CheckSameId() then
    ShowGameTipsWithoutFilter(GetS(23006))
    return
  end
  if not self:CheckDiscountVaild() then
    ShowGameTipsWithoutFilter(GetS(21607))
    return
  end
  local StoreSkuList = GetInst("DevelopStoreDataManager"):GetStoreSkuList()
  local IsSelectAddPropBtn = GetInst("DevelopStoreDataManager"):GetIsSelectAddPropBtn()
  if IsSelectAddPropBtn then
    local newItem = GetInst("DevelopStoreDataManager"):GetDeveloperPropAttr()
    newItem = self:AppendItemData(newItem)
    newItem.RealPos = #StoreSkuList + 1
    table.insert(StoreSkuList, newItem)
  else
    local curItem = deep_copy_table(GetInst("DevelopStoreDataManager"):GetCurClickPropDef())
    if not curItem then
      ShowGameTipsWithoutFilter(GetS(23038))
      return
    end
    curItem = self:AppendItemData(curItem)
    StoreSkuList[curItem.RealPos] = curItem
  end
  DeveloperStoreDealSubmintButtonShow()
  LoadDeveloperPropList(true)
  self:ReportSetItemEvent()
  self:Btn_closeClick()
end

function DeveloperStoreItemSetCtrl:ReportSetItemEvent()
  local id = self.curItemData.id
  local mapId = 0
  local authorUin = 0
  if IsRoomOwner() or AccountManager:getMultiPlayer() == 0 then
    local wdesc = AccountManager:getCurWorldDesc()
    if wdesc then
      mapId = wdesc.fromowid
      authorUin = getFromOwid(wdesc.fromowid)
      if wdesc.fromowid == 0 then
        mapId = wdesc.worldid
        authorUin = AccountManager:getUin()
      end
    end
  else
    mapId = DeveloperFromOwid
    authorUin = getFromOwid(mapId)
  end
  local mini_money = 0
  local mini_coin = 0
  local mini_point = 0
  local CurrencyType = g_DeveloperConfig.Developer.CurrencyType
  if self.setData.curMoneyTypeSelectIdx == CurrencyType.Money then
    mini_money = self.setData.curSetCoin
  elseif self.setData.curMoneyTypeSelectIdx == CurrencyType.Coin then
    mini_coin = self.setData.curSetBean
  elseif self.setData.curMoneyTypeSelectIdx == CurrencyType.MiniPoint then
    mini_point = self.setData.curSetPoint
  elseif self.setData.curMoneyTypeSelectIdx == CurrencyType.MiniPointAndMiniCoin then
    mini_money = self.setData.curSetCoin
    mini_point = self.setData.curSetPoint
  end
  local curSelectADExchange = 0
  if self.setData.curWatchAd then
    curSelectADExchange = 1
  else
    curSelectADExchange = 0
  end
  statisticsGameEventNew(1350, mapId, id, self.setData.curMoneyTypeSelectIdx, mini_money, curSelectADExchange, mini_money, mini_coin, mini_point)
  standReportEvent("6002", "PROP_WARES_DETAIL", "Save", "click", {
    cid = G_GetFromMapid(),
    standby1 = self.setData.curMoneyTypeSelectIdx,
    standby2 = self.setData.curWatchAd and 1 or 2
  })
end

function DeveloperStoreItemSetCtrl:Btn_deleteClick(obj, context)
  standReportEvent("6002", "PROP_WARES_DETAIL", "Delete", "Click", {
    cid = G_GetFromMapid()
  })
  if not GetInst("DevelopStoreDataManager"):GetIsSelectAddPropBtn() then
    local data = GetInst("DevelopStoreDataManager"):GetCurClickPropDef()
    local StoreSkuList = GetInst("DevelopStoreDataManager"):GetStoreSkuList()
    if data and #StoreSkuList >= data.RealPos then
      local DeleteDeveloperPropListTemp = GetInst("DevelopStoreDataManager"):GetDeleteDeveloperPropListTemp()
      table.insert(DeleteDeveloperPropListTemp, data.ItemID)
      table.remove(StoreSkuList, data.RealPos)
      LoadDeveloperPropList(true)
    end
  end
  DeveloperStoreDealSubmintButtonShow()
  self:Btn_closeClick()
end

return DeveloperStoreItemSetCtrl
