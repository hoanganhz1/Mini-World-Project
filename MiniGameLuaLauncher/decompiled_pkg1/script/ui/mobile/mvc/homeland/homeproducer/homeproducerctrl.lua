F12_RELOAD("HomeProducer")
local HomeProducerCtrl = Class("HomeProducerCtrl", ClassList.UIBaseCtrl)

function HomeProducerCtrl:Create(param)
  return ClassList.HomeProducerCtrl.new(param)
end

function HomeProducerCtrl:Init(param)
  self.itemRefresh = true
  self.define.sortInfo = {
    {
      type = 1,
      name = GetS(41001)
    },
    {
      type = 2,
      name = GetS(41003)
    },
    {
      type = 3,
      name = GetS(41002)
    }
  }
  self.define.ProducerMaxNum = 99
  self.define.MaterialNum = 4
  self.define.VIEW_RADIUS = 5000
  self.selectCreateItemId = 0
  self.define.report = {
    {
      tabIndex = 1,
      subIndex = 1,
      reportName = "MINI_MY_HOMELAND_PRODUCTION_STAGE_BUILD",
      reportID = "Furniture"
    },
    {
      tabIndex = 1,
      subIndex = 2,
      reportName = "MINI_MY_HOMELAND_PRODUCTION_STAGE_BUILD",
      reportID = "BuildingMaterial"
    },
    {
      tabIndex = 2,
      subIndex = 1,
      reportName = "MINI_MY_HOMELAND_PRODUCTION_STAGE_RESOURCES",
      reportID = "Resources"
    },
    {
      tabIndex = 2,
      subIndex = 2,
      reportName = "MINI_MY_HOMELAND_PRODUCTION_STAGE_RESOURCES",
      reportID = "Tool"
    }
  }
end

function HomeProducerCtrl:Start()
  UITemplateBaseFuncMgr:registerFunc("HomeProducerBodyCloseBtn", function()
    self:HomeProducerClose_OnClick()
  end)
  local ret = GetInst("HomeLandConfig"):GetTabTypeLabelInfo(3)
  self.view:SetCreateTabtypeBtnState(ret)
  self:Register()
end

function HomeProducerCtrl:Reset()
  self.view:DetachView(self.view:GetModelView())
  self:HideCreateBoxItemBoxTexture()
end

function HomeProducerCtrl:Refresh()
  self.view:Refresh()
  self.model:Refresh()
  self.model:SetSelectTabIndex(1)
  self.view:UpdateCreateTabtypeBtnState(1)
  self.view:UpdateSortState(1)
  self:UpdateSubTypeBtnTemplate()
  local subIndex = self.model:GetSelectSubIndex()
  local ret = GetInst("HomeLandConfig"):GetSubTypeLabelInfo(GetInst("HomeLandConfig").define.interfaceIdCfg.GoodsProducer, self.model:GetSelectTabIndex())
  if 0 < #ret then
    GetInst("HomeLandService"):ReqProducerInfo(ret[subIndex].id)
  end
  self:DoGuideTask()
end

function HomeProducerCtrl:Register()
  self:AddGameEvent()
end

function HomeProducerCtrl:AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.MiniCoinChange, function(context)
    NewEventBridgeOldEvent(GameEventType.MiniCoinChange, context)
    arg1 = GameEventType.MiniCoinChange
    self:HandleEvent()
  end)
end

function HomeProducerCtrl:HandleEvent()
  local eventData = GameEventQue:getCurEvent()
  local eventName = arg1
  if eventName == "GIE_MINICOIN_CHANGE" then
    self.view:SetMiniCoinText(AccountManager:getAccountData():getMiniCoin())
  end
end

function HomeProducerCtrl:OnNotifyUnlockDataComplete(data, userdata)
  if not data or #data <= 0 then
  end
  self.model:SetLockDataCache(userdata.subType, data)
  local id = self:GetCurSubLableInfoID()
  if userdata.subType == id then
    self:ShowCreateListView()
  end
end

function HomeProducerCtrl:OnNotifyProducerError()
  self.view:StandReport(self.model:GetSelectTabIndex(), self.model:GetSelectSubIndex(), "Making", "click", {
    standby1 = self.selectCreateItemId,
    standby2 = 0,
    standby3 = self.view:UpdateEdit()
  })
end

function HomeProducerCtrl:OnNotifyProducerSucceed(data, userdata)
  local t_GetItems = {}
  for k, v in pairs(data.building_bag_items) do
    local def = DefMgr:getHomeItemDef(v.id)
    table.insert(t_GetItems, {
      id = v.id,
      num = v.num,
      color = self.view:GetQualityColor(def.Quality)
    })
    self.view:UpdateOwnNum(v.id)
  end
  for k, v in pairs(data.playing_bag_items) do
    local def = DefMgr:getHomeItemDef(v.item_id)
    table.insert(t_GetItems, {
      id = v.item_id,
      num = v.goods_num,
      color = self.view:GetQualityColor(def.Quality)
    })
    self.view:UpdateOwnNum(v.item_id)
  end
  local itemDef
  if 0 < #t_GetItems then
    itemDef = ItemDefCsv:get(t_GetItems[1].id)
    SetGameRewardFrameInfo(GetS(3403), t_GetItems, "")
  end
  if self:IsNeedInitList() then
    local clickId = self.selectCreateItemId
    self:ShowCreateListView(0)
    self:ListviewScrollTo(clickId)
  else
    self.view:UpdateProducerItems()
    self.view:UpdateCurShowMaterialNum(self.model:GetProducerNum())
  end
  if userdata.costType == GetInst("HomeLandConfig").define.costTypeCfg.ManorCoin then
    self.view:UpdateHomeCoin()
  end
  self.view:StandReport(self.model:GetSelectTabIndex(), self.model:GetSelectSubIndex(), "MakingSuccessfulTips", "view", {
    standby1 = self.selectCreateItemId
  })
  self.view:StandReport(self.model:GetSelectTabIndex(), self.model:GetSelectSubIndex(), "Making", "click", {
    standby1 = self.selectCreateItemId,
    standby2 = 1,
    standby3 = self.view:UpdateEdit()
  })
end

function HomeProducerCtrl:UpdateSubTypeBtnTemplate()
  local tabIndex = self.model:GetSelectTabIndex()
  local subIndex = self.model:GetSelectSubIndex()
  local ret = GetInst("HomeLandConfig"):GetSubTypeLabelInfo(GetInst("HomeLandConfig").define.interfaceIdCfg.GoodsProducer, tabIndex)
  self.view:SetCreateSubtypeBtnState(ret)
  self.view:UpdateCreateSubtypeBtnState(subIndex)
  self.view:StandReport(self.model:GetSelectTabIndex(), self.model:GetSelectSubIndex(), "", "click")
end

function HomeProducerCtrl:IsNeedInitList()
  local ret = self.model:GetBaseListData()
  local producerNum = 0
  for key, v in pairs(ret) do
    local isProducer = self.view:GetItemProducerState(v.ItemID)
    if isProducer then
      producerNum = producerNum + 1
    end
  end
  print("IsNeedInitListIsNeedInitList", producerNum, self.model:GetCurItemProducerNum())
  if producerNum == self.model:GetCurItemProducerNum() then
    return false
  end
  return true
end

function HomeProducerCtrl:ShowCreateListView(needReport)
  self.view:InitProducerView()
  local list = self.view:GetListView()
  list:Show()
  self.model:SetListData(self:GetItemDefTableInfo())
  self:UpdateCreateItem(needReport)
end

function HomeProducerCtrl:ProducerTemplateButton_OnClick()
  local id = this:GetClientUserData(0)
  self.model:SetProducerNum(1)
  self:HideCreateBoxItemBoxTexture(id)
  self.view:ShowListItemInfoDetail(id, self.model:GetProducerNum())
  local tabIndex = self.model:GetSelectTabIndex()
  local subIndex = self.model:GetSelectSubIndex()
  self.view:StandReport(tabIndex, subIndex, "Area", "click")
  if self.view:IsNeedCurMaterial() then
    self.view:StandReport(tabIndex, subIndex, "MaterialExhibition", "view")
  end
  if self.view:IsShowPriceBtn() then
    self.view:StandReport(tabIndex, subIndex, "Making", "view", {standby1 = id})
  end
end

function HomeProducerCtrl:ProducerEndBtn_OnClick()
  if self.selectCreateItemId <= 0 then
    MessageBox(4, "selectCreateItemId error")
    return
  end
  local producerDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeProducerDef", self.selectCreateItemId)
  if producerDef then
    if self.view:IsCurShowMaterialState() == 0 then
      ShowGameTips(GetS(41058), 3)
      self.view:StandReport(self.model:GetSelectTabIndex(), self.model:GetSelectSubIndex(), "MaterialShortageTips", "view", {
        standby1 = self.selectCreateItemId
      })
      self.view:StandReport(self.model:GetSelectTabIndex(), self.model:GetSelectSubIndex(), "Making", "click", {
        standby1 = self.selectCreateItemId,
        standby2 = 0,
        standby3 = self.view:UpdateEdit()
      })
      return
    end
    local costNum = producerDef.CostNum
    local costType = producerDef.CostType
    local isSatisfy = false
    local hasNum = 0
    local str = ""
    if costType == 0 then
    elseif costType == GetInst("HomeLandConfig").define.costTypeCfg.MiniCoin then
      hasNum = AccountManager:getAccountData():getMiniCoin()
      str = GetS(41011)
    elseif costType == GetInst("HomeLandConfig").define.costTypeCfg.ManorCoin then
      hasNum = GetInst("HomeLandDataManager"):GetMasterHomeCoin()
      str = GetS(41012)
    elseif costType == GetInst("HomeLandConfig").define.costTypeCfg.MiniBean then
      hasNum = AccountManager:getAccountData():getMiniBean()
      str = GetS(41013)
    elseif costType == GetInst("HomeLandConfig").define.costTypeCfg.MiniDian then
      hasNum = AccountManager:getAccountData():getADPoint()
      str = GetS(41014)
    end
    if costType ~= 0 then
      if costNum <= hasNum then
        isSatisfy = true
      else
        ShowGameTips(str, 3)
        self.view:StandReport(self.model:GetSelectTabIndex(), self.model:GetSelectSubIndex(), "Making", "click", {
          standby1 = self.selectCreateItemId,
          standby2 = 0,
          standby3 = self.view:UpdateEdit()
        })
        if costType == GetInst("HomeLandConfig").define.costTypeCfg.ManorCoin then
          self.view:StandReport(self.model:GetSelectTabIndex(), self.model:GetSelectSubIndex(), "HomelandCoinShortageTips", "view", {
            standby1 = self.selectCreateItemId
          })
        end
        return
      end
    else
      isSatisfy = true
    end
    if isSatisfy then
      local items = self.view:GetConsumeItems(self.model:GetProducerNum())
      local costitems_list = ""
      local removeItems = {}
      for k, v in pairs(items) do
        local ok, list = GetInst("HomeLandDataManager"):GetBackpackCostList(v.id, v.num)
        if 0 < #list then
          local backpackType = GetInst("HomeLandDataManager"):GetBackpackTypeInByItemId(v.id)
          for k, v in pairs(list or {}) do
            if backpackType == GetInst("HomeLandDataManager").define.backpackType.CreateType then
              table.insert(removeItems, {
                id = v.itemid,
                num = v.num,
                sid = v.sid
              })
            else
              table.insert(removeItems, {
                item_id = v.itemid,
                goods_num = v.num,
                goods_id = v.sid
              })
            end
            if costitems_list == "" then
              costitems_list = v.sid .. "," .. v.itemid .. "," .. v.num
            else
              costitems_list = costitems_list .. "," .. v.sid .. "," .. v.itemid .. "," .. v.num
            end
          end
        end
      end
      resetLogIdAndSceneId()
      GetInst("HomeLandService"):ReqProducerAsk(self.selectCreateItemId, costitems_list, removeItems, "producer", costType, costNum, self.model:GetProducerNum())
    end
  end
end

function HomeProducerCtrl:UnlockBtn_OnClick()
  local id = self.selectCreateItemId
  local isMiniBean = false
  local itemUnlockData = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemUnlockDef", id, true)
  if not itemUnlockData then
    ShowGameTips(GetS(4028))
    return
  end
  itemUnlockData = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemUnlockDef", id)
  if not itemUnlockData then
    return
  end
  local costId = itemUnlockData.CostItemID or 0
  local costNum = itemUnlockData.CostNum or 0
  local costType = itemUnlockData.CostType or 0
  local costItemList = {}
  local ok = true
  local lessNum = 0
  if itemUnlockData.CostPlace == 1 then
    if costType ~= 0 then
      if costType == 5 then
        local hasNum = AccountManager:getAccountData():getAccountItemNum(costId)
        if costNum <= hasNum then
          ok = true
          table.insert(costItemList, {
            itemId = costId,
            sid = 0,
            num = costNum,
            costType = 5
          })
        else
          ok = false
          lessNum = costNum - hasNum
          if 0 < hasNum then
            table.insert(costItemList, {
              itemId = costId,
              sid = 0,
              num = hasNum,
              costType = 5
            })
          end
        end
      else
        table.insert(costItemList, {
          itemId = costId,
          sid = 0,
          num = costNum,
          costType = costType
        })
      end
    end
  elseif itemUnlockData.CostPlace == 0 and costType ~= 0 then
    if costType == 5 then
      ok, costItemList, lessNum = GetInst("HomeLandDataManager"):GetBackpackCostList(costId, costNum)
    else
      table.insert(costItemList, {
        itemId = costId,
        sid = 0,
        num = costNum,
        costType = costType
      })
    end
  end
  
  local function callback(ret, userdata)
    local rewardList = GetInst("HomeLandDataManager"):GetRewardListFromRetData(ret.data)
    if next(rewardList) then
      SetGameRewardFrameInfo(GetS(3403), rewardList, "")
    end
    local itemid = userdata.id
    local def = DefMgr:getHomeProducerDef(itemid)
    if def then
      local lableId = self.model:GetItemByLableID(itemid)
      if 0 < lableId then
        local lockData = self.model:GetLockDataCache(lableId)
        if not lockData[def.ItemType] then
          lockData[def.ItemType] = {}
        end
        table.insert(lockData[def.ItemType], itemid)
        self.model:SetLockDataCache(lableId, lockData)
        self.view:UpdateLockData(lockData)
        if self:IsNeedInitList() then
          local clickId = self.selectCreateItemId
          self:ShowCreateListView(0)
          self:ListviewScrollTo(clickId)
        else
          self.view:UpdateProducerItems()
          self.view:ShowListItemInfoDetail(itemid, self.model:GetProducerNum())
        end
      end
    end
    self.view:UpdateHomeCoin()
  end
  
  if not ok then
    local lackNum = lessNum * itemUnlockData.ReplaceItemNum
    local needItemDef = ItemDefCsv:get(itemUnlockData.CostItemID)
    local replaceDef = ItemDefCsv:get(itemUnlockData.ReplaceItemID)
    if replaceDef ~= nil then
      local text = GetS(670, needItemDef.Name, lessNum, replaceDef.Name)
      StoreMsgBox(7, text, GetS(609), itemUnlockData.CostItemID, lackNum, costNum, itemUnlockData.ReplaceItemID)
      getglobal("StoreMsgboxFrame"):SetClientString("\230\150\176\229\174\182\229\155\173\233\129\147\229\133\183\228\184\141\232\182\179\232\167\163\233\148\129\230\150\185\229\157\151")
    end
  else
    resetLogIdAndSceneId()
    GetInst("HomeLandService"):ReqBuildingBagUnlock(id, isMiniBean, itemUnlockData.CostPlace, costItemList, callback)
  end
end

function HomeProducerCtrl:DoReplaceReqBuildingBagUnlock()
  local id = self.selectCreateItemId
  local isMiniBean = true
  local itemUnlockData = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemUnlockDef", id, true)
  if not itemUnlockData then
    ShowGameTips(GetS(4028))
    return
  end
  itemUnlockData = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemUnlockDef", id)
  if not itemUnlockData then
    return
  end
  local costId = itemUnlockData.CostItemID or 0
  local costNum = itemUnlockData.CostNum or 0
  local costType = itemUnlockData.CostType or 0
  local costItemList = {}
  local ok = true
  local lessNum = 0
  if itemUnlockData.CostPlace == 1 then
    if costType ~= 0 then
      if costType == 5 then
        local hasNum = AccountManager:getAccountData():getAccountItemNum(costId)
        if costNum <= hasNum then
          ok = true
          table.insert(costItemList, {
            itemId = costId,
            sid = 0,
            num = costNum,
            costType = 5
          })
        else
          ok = false
          lessNum = costNum - hasNum
          if 0 < hasNum then
            table.insert(costItemList, {
              itemId = costId,
              sid = 0,
              num = hasNum,
              costType = 5
            })
          end
        end
      else
        table.insert(costItemList, {
          itemId = costId,
          sid = 0,
          num = costNum,
          costType = costType
        })
      end
    end
  elseif itemUnlockData.CostPlace == 0 and costType ~= 0 then
    if costType == 5 then
      ok, costItemList, lessNum = GetInst("HomeLandDataManager"):GetBackpackCostList(costId, costNum)
    else
      table.insert(costItemList, {
        itemId = costId,
        sid = 0,
        num = costNum,
        costType = costType
      })
    end
  end
  if not ok then
    local costTypeCfg = GetInst("HomeLandConfig").define.costTypeCfg
    local costTypeIdCfg = GetInst("HomeLandConfig").define.costTypeIdCfg
    local lackNum = lessNum * itemUnlockData.ReplaceItemNum
    if costType == costTypeCfg.MiniBean then
      getglobal("BeanConvertFrame"):Show()
      return
    elseif costType == costTypeCfg.Tool and itemUnlockData.ReplaceItemID == costTypeIdCfg.MiniBeanId then
      local state = CheckMiniBean(lackNum)
      if state == 0 then
        getglobal("BeanConvertFrame"):Show()
        return
      elseif 1 < state then
        return
      end
    end
    table.insert(costItemList, {
      itemId = itemUnlockData.ReplaceItemID,
      sid = 0,
      num = lackNum,
      costType = GetInst("HomeLandConfig"):GetCostTypeByCostId(itemUnlockData.ReplaceItemID)
    })
  end
  
  local function callback(ret, userdata)
    local rewardList = GetInst("HomeLandDataManager"):GetRewardListFromRetData(ret.data)
    if next(rewardList) then
      SetGameRewardFrameInfo(GetS(3403), rewardList, "")
    end
    local itemid = userdata.id
    local def = DefMgr:getHomeProducerDef(itemid)
    if def then
      local lableId = self.model:GetItemByLableID(itemid)
      if 0 < lableId then
        local lockData = self.model:GetLockDataCache(lableId)
        if not lockData[def.ItemType] then
          lockData[def.ItemType] = {}
        end
        table.insert(lockData[def.ItemType], itemid)
        self.model:SetLockDataCache(lableId, lockData)
        self.view:UpdateLockData(lockData)
        if self:IsNeedInitList() then
          local clickId = self.selectCreateItemId
          self:ShowCreateListView(0)
          self:ListviewScrollTo(clickId)
        else
          self.view:UpdateProducerItems()
          self.view:ShowListItemInfoDetail(itemid, self.model:GetProducerNum())
        end
      end
    end
    self.view:UpdateHomeCoin()
  end
  
  resetLogIdAndSceneId()
  GetInst("HomeLandService"):ReqBuildingBagUnlock(id, isMiniBean, itemUnlockData.CostPlace, costItemList, callback)
end

function HomeProducerCtrl:OnSubNumClick()
  local nowNum = self.model:GetProducerNum()
  if 1 < nowNum then
    nowNum = nowNum - 1
    self.model:SetProducerNum(nowNum)
    self.view:UpdateBatchNum(self.selectCreateItemId, nowNum)
  end
end

function HomeProducerCtrl:OnAddNumClick()
  local nowNum = self.model:GetProducerNum()
  if nowNum < self.define.ProducerMaxNum then
    nowNum = nowNum + 1
    self.model:SetProducerNum(nowNum)
    self.view:UpdateBatchNum(self.selectCreateItemId, nowNum)
  end
end

function HomeProducerCtrl:OnMaxBtnClick()
  self:ShowEditMaterialNum(self.define.ProducerMaxNum)
end

function HomeProducerCtrl:ShowEditMaterialNum(editNum)
  local retInfo = self.view:GetConsumeItems()
  local maxNum = self.view:GetMaxMaterialNum(retInfo)
  if 0 < maxNum or #retInfo == 0 then
    if #retInfo == 0 then
      maxNum = self.define.ProducerMaxNum
    end
    if editNum <= maxNum then
      maxNum = editNum
    end
    if maxNum > self.define.ProducerMaxNum then
      maxNum = self.define.ProducerMaxNum
    end
  end
  self.model:SetProducerNum(math.max(1, maxNum))
  self.view:UpdateBatchNum(self.selectCreateItemId, math.max(1, maxNum))
end

function HomeProducerCtrl:Edit_OnFocusLost()
  local nowNum = self.view:UpdateEdit()
  self:ShowEditMaterialNum(nowNum)
end

function HomeProducerCtrl:SortBtn_OnClick()
  local sort = self.model:GetSortType()
  sort = sort + 1
  if 3 < sort then
    sort = 1
  end
  self.model:SetSortType(sort)
  self.view:UpdateSortState(sort)
  local id = self:GetCurSubLableInfoID()
  local lockData = self.model:GetLockDataCache(id)
  if lockData then
    self:ShowCreateListView()
    self.view:StandReport(self.model:GetSelectTabIndex(), self.model:GetSelectSubIndex(), "Sort", "click")
  end
end

function HomeProducerCtrl:ProducerTableBtn_OnClick()
  local idx = this:GetClientID()
  local index = self.model:GetSelectTabIndex()
  if index == idx then
    return
  end
  self.model:SetSelectTabIndex(idx)
  self.model:SetSelectSubIndex(1)
  self:UpdateSubTypeBtnTemplate()
  self.view:UpdateCreateTabtypeBtnState(idx)
  self:ReqItemInfo()
  self:DoGuideTask()
end

function HomeProducerCtrl:SubTypeBtnTemplate_OnClick()
  local idx = this:GetClientID()
  local index = self.model:GetSelectSubIndex()
  if index == idx then
    return
  end
  self.model:SetSelectSubIndex(idx)
  self.view:UpdateCreateSubtypeBtnState(idx)
  self:ReqItemInfo()
  self.view:StandReport(self.model:GetSelectTabIndex(), self.model:GetSelectSubIndex(), "", "click")
end

function HomeProducerCtrl:ReqItemInfo()
  self.view:InitProducerView()
  local id = self:GetCurSubLableInfoID()
  local lockData = self.model:GetLockDataCache(id)
  if not lockData then
    GetInst("HomeLandService"):ReqProducerInfo(id)
  else
    self:ShowCreateListView()
  end
end

function HomeProducerCtrl:UpdateCreateItem(needReport)
  needReport = needReport or 1
  self.itemRefresh = true
  self.selectCreateItemId = 0
  self.model:SetProducerNum(1)
  self:HideCreateBoxItemBoxTexture()
  local list = self.view:GetListView()
  local w, h = self.view:GetListRealSize()
  list:initData(w, h, 0, 1)
  list:setCurOffsetY(0)
  if needReport == 1 then
    self.view:StandReport(self.model:GetSelectTabIndex(), self.model:GetSelectSubIndex(), "Area", "view")
    self.view:StandReport(self.model:GetSelectTabIndex(), self.model:GetSelectSubIndex(), "Sort", "view")
  end
end

function HomeProducerCtrl:ListviewScrollTo(clickId)
  local infoData = self.model:GetListData()
  local index = -1
  for k, v in pairs(infoData) do
    if type(infoData[k]) ~= "table" then
    else
      for _, _val in pairs(v) do
        if _val.ItemID == clickId then
          index = k - 1
          break
        end
      end
    end
    if 0 <= index then
      break
    end
  end
  if index == -1 then
    return
  end
  local list = self.view:GetListView()
  local cell = list:cellAtIndex(index)
  if cell then
  else
    local infoData = self.model:GetListData()
    local endIdx = index + 8
    for i = index, math.min(endIdx, #infoData) do
      list:updateCellAtIndex(i)
    end
    cell = list:cellAtIndex(index)
  end
  if cell then
    local OffsetY = cell:GetAnchorOffsetY()
    list:scrollTo(-OffsetY + 10)
  end
  self:HideCreateBoxItemBoxTexture(clickId)
  self.view:ShowListItemInfoDetail(clickId, self.model:GetProducerNum())
end

function HomeProducerCtrl:GetItemDefTableInfo()
  local ret = {}
  local id = self:GetCurSubLableInfoID()
  local lockData = self.model:GetLockDataCache(id)
  self.view:UpdateLockData(lockData)
  if 0 < id then
    local data = GetInst("HomeLandConfig"):GetHomeProducerItemDef(id)
    for k, v in pairs(data) do
      self.model:SetItemByLableID(v.ItemID, id)
      if self.view:IsShowItemDataLockState(v.ItemID) then
        table.insert(ret, v)
      end
    end
  end
  local producerNum = 0
  for key, v in pairs(ret) do
    local isProducer = self.view:GetItemProducerState(v.ItemID)
    if isProducer then
      producerNum = producerNum + 1
    end
  end
  self.model:SetCurItemProducerNum(producerNum)
  table.sort(ret, function(a, b)
    local a_isProducer = self.view:GetItemProducerState(a.ItemID)
    local b_isProducer = self.view:GetItemProducerState(b.ItemID)
    if a_isProducer and not b_isProducer then
      return true
    elseif not a_isProducer and b_isProducer then
      return false
    end
    local adef = DefMgr:getHomeItemDef(a.ItemID)
    local bdef = DefMgr:getHomeItemDef(b.ItemID)
    if adef.Quality > bdef.Quality then
      return true
    elseif adef.Quality < bdef.Quality then
      return false
    end
    return adef.ItemID < bdef.ItemID
  end)
  return ret
end

function HomeProducerCtrl:GetCurSubLableInfoID()
  local tabIndex = self.model:GetSelectTabIndex()
  local subIndex = self.model:GetSelectSubIndex()
  local id, icon, nameid = GetInst("HomeLandConfig"):GetSubTypeItemInfo(GetInst("HomeLandConfig").define.interfaceIdCfg.GoodsProducer, tabIndex, subIndex)
  return id
end

function HomeProducerCtrl:MiniCoinBtnClicked()
  ShopJumpTabView(shoptabDta.recharge)
end

function HomeProducerCtrl:HomeProducerClose_OnClick()
  GetInst("UIManager"):Close("HomeProducer")
  standReportEvent("603", "MINI_MY_HOMELAND_PRODUCTION_STAGE_TOP", "Close", "click")
end

function HomeProducerCtrl:RotateBtnMouseDown()
  local modelViewData = self.model:GetModelViewData() or {}
  local viewUI = self.view:GetModelView()
  modelViewData.yawAngle = viewUI:getCameraYaw()
  modelViewData.pitchAngle = viewUI:getCameraPitch()
  modelViewData.cameraX, modelViewData.cameraY, modelViewData.cameraZ = viewUI:getCameraPosition(modelViewData.cameraX, modelViewData.cameraY, modelViewData.cameraZ)
  modelViewData.rotateDir = ""
  self.model:SetModelViewData(modelViewData)
end

function HomeProducerCtrl:RotateBtnMouseMove()
  local viewUI = self.view:GetModelView()
  if not viewUI then
    return
  end
  if arg5 == 0 then
    local viewData = self.model:GetModelViewData()
    if viewData.rotateDir == "" and math.abs(arg4 - arg2) < math.abs(arg3 - arg1) then
      viewData.rotateDir = "horizontal"
    end
    if viewData.rotateDir == "horizontal" then
      local angleX = viewData.yawAngle + (arg3 - arg1)
      viewUI:setCameraAngle(angleX, viewData.pitchAngle, 0)
      local r = self.define.VIEW_RADIUS
      local tmpR = math.cos(math.rad(viewData.pitchAngle)) * r
      local z = math.cos(math.rad(angleX)) * tmpR
      local x = math.sin(math.rad(angleX)) * tmpR
      viewUI:setCameraPosition(-x, viewData.cameraY, -z)
    end
  end
end

function HomeProducerCtrl:HideProducerItemBoxTexture(name)
  self.view:HideProducerItemBoxTexture_View(name)
  if self.view:IsNeedCurMaterial() then
    self.view:StandReport(self.model:GetSelectTabIndex(), self.model:GetSelectSubIndex(), "MaterialExhibition", "click")
  end
end

function HomeProducerCtrl:OwnNumLayer_OnClick()
  if self.selectCreateItemId and self.selectCreateItemId > 0 then
    local itemDef = ItemDefCsv:get(self.selectCreateItemId)
    local ownNum = GetInst("HomeLandDataManager"):GetBackpackItemTotalNum(self.selectCreateItemId)
    if itemDef then
      ShowGameTipsWithoutFilter(GetS(41574, itemDef.Name, ownNum))
    end
  end
end

function HomeProducerCtrl:tableCellAtIndex(tableView, idx)
  local index = idx + 1
  local infoData = self.model:GetListData()
  local templateName = ""
  local typeName = "Frame"
  if type(infoData[index]) ~= "table" then
    templateName = "ProducerGroupTitleTemplate"
  else
    templateName = "ProducerButtonGroupItemTemplate"
    typeName = "Button"
  end
  local cell, uiidx = tableView:dequeueCell(0, templateName)
  cell = cell or UIFrameMgr:CreateFrameByTemplate(typeName, "ProducerCreateBoxItem" .. uiidx, templateName, self.view:GetListView():GetName())
  cell:Show()
  if type(infoData[index]) ~= "table" then
    self.view:UpdateSkinGroupTitle(cell, infoData[index])
  else
    for i = 1, 5 do
      local node = getglobal(cell:GetName() .. "Btn" .. i)
      node:Hide()
      local info = infoData[index][i]
      if info then
        node:Show()
        node:SetClientUserData(0, info.ItemID)
        self.view:SetProducerListItemData(node:GetName(), info)
        if self.itemRefresh and i == 1 then
          self.itemRefresh = false
          self.selectCreateItemId = info.ItemID
          self.view:ShowListItemInfoDetail(info.ItemID, self.model:GetProducerNum())
          if self.view:IsNeedCurMaterial() then
            self.view:StandReport(self.model:GetSelectTabIndex(), self.model:GetSelectSubIndex(), "MaterialExhibition", "view")
          end
          if self.view:IsShowPriceBtn() then
            self.view:StandReport(self.model:GetSelectTabIndex(), self.model:GetSelectSubIndex(), "Making", "view", {
              standby1 = info.ItemID
            })
          end
        end
        if self.selectCreateItemId == info.ItemID then
          getglobal(node:GetName() .. "Check"):Show()
        else
          getglobal(node:GetName() .. "Check"):Hide()
        end
      end
    end
  end
  return cell
end

function HomeProducerCtrl:HideCreateBoxItemBoxTexture(id)
  self.selectCreateItemId = 0
  local cell
  local listview = self.view:GetListView()
  for i = 1, 300 do
    cell = listview:cellAtIndex(i - 1)
    if cell then
      for j = 1, 5 do
        local btn = getglobal(cell:GetName() .. "Btn" .. j)
        if btn and btn:IsShown() then
          local boxTexture = getglobal(btn:GetName() .. "Check")
          if boxTexture then
            boxTexture:Hide()
            if id and btn:GetClientUserData(0) == id then
              boxTexture:Show()
              self.selectCreateItemId = id
            end
          end
        end
      end
    end
  end
end

function HomeProducerCtrl:numberOfCellsInTableView(tableView)
  return #self.model:GetListData()
end

function HomeProducerCtrl:tableCellSizeForIndex(tableView, idx)
  local infoData = self.model:GetListData()
  idx = idx + 1
  if type(infoData[idx]) ~= "table" then
    return 0, 0, 430, 45
  else
    return 0, 2, 430, 80
  end
end

function HomeProducerCtrl:tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function HomeProducerCtrl:DoGuideTask()
  if not IsMyHomeMap() then
    return
  end
  if HomeLandGuideTaskCall("IsGuideTaskEnd") then
    return
  end
  local task = HomeLandGuideTaskCall("getCurTaskInfo")
  local taskid15 = 15
  HomeLandGuideTaskCall("HideLightEffect", taskid15)
  if self.model:GetSelectTabIndex() ~= 1 then
    return
  end
  if task and task:getTaskId() == taskid15 and task:isInExecution() then
    local parentName = "HomeProducerTabInfoWantPriceBtn"
    HomeLandGuideTaskCall("HideLightEffect", nil, parentName)
    local effect = HomeLandGuideTaskCall("CreateLighgtEffect", parentName, parentName, function()
      HomeLandGuideTaskCall("HideLightEffect", nil, parentName)
      local ctrl = GetInst("UIManager"):GetCtrl("HomeProducer")
      if ctrl then
        ctrl:ProducerEndBtn_OnClick()
      end
    end, taskid15)
    effect:SetSize(240, 80)
  end
end
