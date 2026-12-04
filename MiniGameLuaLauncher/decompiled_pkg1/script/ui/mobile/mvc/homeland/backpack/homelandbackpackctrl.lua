local HomelandBackpackCtrl = Class("HomelandBackpackCtrl", ClassList.UIBaseCtrl)

function HomelandBackpackCtrl:Create(param)
  return ClassList.HomelandBackpackCtrl.new(param)
end

function HomelandBackpackCtrl:Init(param)
  self.define.maxShortcutNum = 8
  self.define.NormalBoxColumn = 9
  self.define.BlueprintBoxColumn = 5
  self.define.MaterialBoxColumn = 3
  self.define.typeMaxNum = 5
  self.define.subTypeMaxNum = 6
  self.define.MineralType = 1
  self.define.BlockType = 2
  self.define.ShowSellBtnTypeIndex = {
    self.define.MineralType,
    self.define.BlockType
  }
  self.define.BlueprintMaterialMaxNum = 30
  self.define.BackpackCreateTypeInfo = {}
  self.define.BackpackPlayTypeInfo = {}
  self.define.useBtnDeltaTime = 3
  self.useBtnClickTime = 0
  self.define.reportName = {
    "Build_Block",
    "Build_Furniture",
    "Build_Blueprint"
  }
end

function HomelandBackpackCtrl:Start()
  print("\231\172\172\228\184\128\230\172\161\230\137\147\229\188\128\231\149\140\233\157\162\233\156\128\232\166\129\229\164\132\231\144\134\231\154\132\229\183\165\228\189\156")
  self:AddGameEvent()
  self:InitTabData()
  self.view:InitViewShow()
end

function HomelandBackpackCtrl:AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.BackPackChange, function(context)
    NewEventBridgeOldEvent(GameEventType.BackPackChange, context)
    arg1 = GameEventType.BackPackChange
    self:HandleEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.LeaveWorld, function(context)
    NewEventBridgeOldEvent(GameEventType.LeaveWorld, context)
    arg1 = GameEventType.LeaveWorld
    self:HandleEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.MiniCoinChange, function(context)
    NewEventBridgeOldEvent(GameEventType.MiniCoinChange, context)
    arg1 = GameEventType.MiniCoinChange
    self:HandleEvent()
  end)
end

function HomelandBackpackCtrl:InitTabData()
  self.define.BackpackCreateTypeInfo = {
    typeBtnNameList = {},
    typeIdList = {},
    subTypeBtnNameList = {},
    subTypeIdList = {}
  }
  self.define.BackpackPlayTypeInfo = {
    typeBtnNameList = {},
    typeIdList = {},
    subTypeBtnNameList = {},
    subTypeIdList = {}
  }
  
  local function initInfo(typeInfo, type)
    local info = GetInst("HomeLandConfig"):GetHomeItemTab(type)
    for k, v in ipairs(info or {}) do
      table.insert(typeInfo.typeBtnNameList, GetS(v.firstTabName))
      table.insert(typeInfo.typeIdList, v.firstTab)
      if v.secondTabType == 0 then
        local allText = GetS(3820)
        local allSubTypeIdList = {}
        local tmpSubNameList = {}
        local tmpSubIdList = {}
        for kk, vv in ipairs(v.subTab) do
          table.insert(allSubTypeIdList, vv.id)
          table.insert(tmpSubNameList, GetS(vv.nameid))
          table.insert(tmpSubIdList, {
            vv.id
          })
        end
        table.insert(tmpSubNameList, 1, allText)
        table.insert(tmpSubIdList, 1, allSubTypeIdList)
        table.insert(typeInfo.subTypeBtnNameList, tmpSubNameList)
        table.insert(typeInfo.subTypeIdList, tmpSubIdList)
      elseif v.secondTabType == 1 then
        local tmpSubNameList = {}
        local tmpSubIdList = {}
        for kk, vv in ipairs(v.subTab) do
          table.insert(tmpSubNameList, GetS(vv.nameid))
          table.insert(tmpSubIdList, {
            vv.id
          })
        end
        table.insert(typeInfo.subTypeBtnNameList, tmpSubNameList)
        table.insert(typeInfo.subTypeIdList, tmpSubIdList)
      elseif v.secondTabType == 2 then
        local allIdList = {}
        for kk, vv in ipairs(v.subTab) do
          table.insert(allIdList, vv.id)
        end
        table.insert(typeInfo.subTypeIdList, {allIdList})
        table.insert(typeInfo.subTypeBtnNameList, {})
      end
    end
  end
  
  initInfo(self.define.BackpackCreateTypeInfo, GetInst("HomeLandConfig").define.interfaceIdCfg.CreateBackpack)
  initInfo(self.define.BackpackPlayTypeInfo, GetInst("HomeLandConfig").define.interfaceIdCfg.PlayBackpack)
end

function HomelandBackpackCtrl:Refresh()
  self.model:Reset()
  self.view:InitViewShow()
  local bpType = GetHomeLandMode()
  local oldBackpackType = self.model:GetByKey("curBackpackType")
  if bpType ~= oldBackpackType then
    self.model:SetByKey("curBackpackType", bpType)
    self.model:SetByKey("curSelectType", 1)
    self.model:SetByKey("curSelectSubType", 1)
  end
  self.view:UpdateShortcuts()
  self.view:SetMiniCoinText(AccountManager:getAccountData():getMiniCoin())
  self.view:SetManorCoinText(GetInst("HomeLandDataManager"):GetMasterHomeCoin())
  self.view:ChangeViewShow(self.model:GetCurBackpackType(), self.model:GetByKey("curSelectType"), self.model:GetByKey("curSelectSubType"))
  self:DoTypeSelect()
  self:ShowOldHomelandUnlockItemReward()
  self:DoGuideTask()
  if self.model:GetByKey("curBackpackType") == GetInst("HomeLandDataManager").define.backpackType.CreateType then
    standReportEvent("622", "MINI_MY_HOMELAND_EDIT_BAG_FRAME", "-", "view")
    for k, v in pairs(self.define.reportName) do
      standReportEvent("622", "MINI_MY_HOMELAND_EDIT_BAG_FRAME", v, "view")
    end
  end
end

function HomelandBackpackCtrl:Reset()
  UIEndDrag("MousePickItem")
end

function HomelandBackpackCtrl:HandleEvent()
  if arg1 == "GIE_LEAVE_WORLD" then
    UIEndDrag("MousePickItem")
  elseif arg1 == "GIE_MINICOIN_CHANGE" then
    self.view:ShowMiniCoinAnim()
    self.view:SetMiniCoinText(AccountManager:getAccountData():getMiniCoin())
  elseif arg1 == "GE_BACKPACK_CHANGE" then
    local ge = GameEventQue:getCurEvent()
    if GetInst("UIManager"):GetCtrl("HomelandBackpack", "uiCtrlOpenList") then
      local grid_index = ge.body.backpack.grid_index
      if grid_index >= BACKPACK_START_INDEX and grid_index < BACKPACK_START_INDEX + 1000 then
        local itemid = ClientBackpack:getGridItem(grid_index)
        local itemNum = ClientBackpack:getGridNum(grid_index)
      elseif grid_index < 0 then
      end
    end
  end
end

function HomelandBackpackCtrl:OnHide()
  UIEndDrag("MousePickItem")
  selectCreateItemId = -1
  selectItemSid = ""
  LongPressGridIndex = -1
  IsLongPressGrid = false
end

function HomelandBackpackCtrl:SetCurDataListDirtyFlag(flag)
  self.model:SetByKey("isCurListDataDirty", flag)
end

function HomelandBackpackCtrl:SetCurBpMaterialDataDirtyFlag(flag)
  self.model:SetByKey("isCurBpMaterialDataDirty", flag)
end

function HomelandBackpackCtrl:UpdateManorCoin()
  self.view:ShowManorCoinAnim()
  self.view:SetManorCoinText(GetInst("HomeLandDataManager"):GetMasterHomeCoin())
end

function HomelandBackpackCtrl:ChangePackbackType(backpackType)
  if self.model:GetCurBackpackType() == backpackType then
    return
  end
  self.view:InitViewShow()
end

function HomelandBackpackCtrl:ShowOldHomelandUnlockItemReward()
  local backpackTypeEnum = GetInst("HomeLandDataManager").define.backpackType
  local backpackType = self.model:GetByKey("curBackpackType")
  if backpackType ~= backpackTypeEnum.CreateType then
    return
  end
  local firstShow = getItemUnlockedDataFirstShow()
  if not firstShow then
    local function callback()
      setItemUnlockedDataFirstShow(true)
      
      local firstReward = getItemUnlockedDataFirstReward()
      if not firstReward then
        return
      end
      local rewardList = GetInst("HomeLandDataManager"):GetRewardListFromRetData(firstReward)
      if next(rewardList) then
        SetGameRewardFrameInfo(GetS(3403), rewardList, "")
      end
    end
    
    GetInst("HomeLandService"):ReqBuildingBagUnlockCleanFirstShow(callback)
  end
end

function HomelandBackpackCtrl:HomelandBackpackCloseBtn_OnClick()
  GetInst("UIManager"):Close("HomelandBackpack")
end

function HomelandBackpackCtrl:DoTypeSelect()
  local backpackType = self.model:GetCurBackpackType()
  local type = self.model:GetByKey("curSelectType")
  local subType = self.model:GetByKey("curSelectSubType")
  local itemIdx = self.model:GetByKey("curSelectItemIdx")
  self.view:UpdateTypeSelectState(backpackType, type)
  self.view:ShowContentType(backpackType, type)
  self.view:UpdateSubTypeSelectState(backpackType, type, subType)
  local data = self.model:GetCurShowData()
  self.view:UpdateTypeSelectInfo(backpackType, type, subType, itemIdx, data, self.model:GetCurBlueprintMaterialData())
  self.model:SetByKey("curShowDetailData", data[itemIdx])
  if data[itemIdx] then
    selectCreateItemId = data[itemIdx].id
    selectItemSid = data[itemIdx].sid or data[itemIdx].goods_id
  end
end

function HomelandBackpackCtrl:BackpackTypeTabBtnTemplate_OnClick()
  local typeIndex = this:GetClientID()
  print("HomelandBackpackCtrl:BackpackTypeTabBtnTemplate_OnClick() typeIndex = " .. typeIndex .. "   curSelectType = " .. self.model:GetByKey("curSelectType"))
  if typeIndex == self.model:GetByKey("curSelectType") then
    return
  end
  self.model:SetByKey("isCurListDataDirty", true)
  self.model:SetByKey("isCurBpMaterialDataDirty", true)
  UIEndDrag("MousePickItem")
  self.model:SetByKey("curSelectType", typeIndex)
  self.model:SetByKey("curSelectSubType", 1)
  self.model:SetByKey("curSelectItemIdx", 1)
  selectCreateItemId = -1
  selectItemSid = ""
  LongPressGridIndex = -1
  IsLongPressGrid = false
  self:DoTypeSelect()
  if self:IsDoingGuidTask() then
    if typeIndex == 1 then
      self:DoGuideTask()
    else
      HomeLandGuideTaskCall("HideLightEffect", taskid4)
      HomeLandGuideTaskCall("HideLightEffect", taskid7)
    end
  end
  if self.model:GetByKey("curBackpackType") == GetInst("HomeLandDataManager").define.backpackType.CreateType and self.define.reportName[typeIndex] then
    standReportEvent("622", "MINI_MY_HOMELAND_EDIT_BAG_FRAME", self.define.reportName[typeIndex], "click")
    local cID = ""
    if self.define.reportName[typeIndex] == "Build_Block" then
      cID = "MINI_MY_HOMELAND_EDIT_BAG_BLOCK"
      standReportEvent("622", cID, "Build_Block_Tab", "view", {
        standby1 = tostring(self.model:GetByKey("curSelectSubType"))
      })
    elseif self.define.reportName[typeIndex] == "Build_Furniture" then
      cID = "MINI_MY_HOMELAND_EDIT_BAG_FURNITURE"
      standReportEvent("622", cID, "Build_Furniture_Tab", "view", {
        standby1 = tostring(self.model:GetByKey("curSelectSubType"))
      })
    elseif self.define.reportName[typeIndex] == "Build_Blueprint" then
      standReportEvent("622", "MINI_MY_HOMELAND_EDIT_BAG_BLUEPRINT", "More_Blueprint", "view")
    end
    if cID ~= "" then
      standReportEvent("622", cID, "Go_To_Sell", "view", {
        standby1 = tostring(self.model:GetByKey("curSelectSubType"))
      })
    end
  end
end

function HomelandBackpackCtrl:DoSubTypeSelect()
  local backpackType = self.model:GetCurBackpackType()
  local type = self.model:GetByKey("curSelectType")
  local subType = self.model:GetByKey("curSelectSubType")
  local itemIdx = self.model:GetByKey("curSelectItemIdx")
  self.view:UpdateSubTypeSelectState(backpackType, type, subType)
  local data = self.model:GetCurShowData()
  if not data or not data[itemIdx] then
    self.model:SetByKey("curSelectItemIdx", 1)
    itemIdx = 1
  end
  self.view:UpdateSubTypeSelectInfo(backpackType, type, subType, itemIdx, data, self.model:GetCurBlueprintMaterialData())
  self.model:SetByKey("curShowDetailData", data[itemIdx])
  if data[itemIdx] then
    selectCreateItemId = data[itemIdx].id
    selectItemSid = data[itemIdx].sid or data[itemIdx].goods_id
  end
end

function HomelandBackpackCtrl:FocusBuyOrUnLockItemId(buyOrUnLockItemId)
  local curShowData = self.model:GetCurShowData()
  local itemIdx = -1
  if buyOrUnLockItemId then
    for i = 1, #curShowData do
      if curShowData[i].id == buyOrUnLockItemId then
        itemIdx = i
        break
      end
    end
  end
  if itemIdx ~= -1 then
    local data = curShowData[itemIdx]
    local oldItemIdx = self.model:GetByKey("curSelectItemIdx")
    if data then
      self.model:SetByKey("curSelectItemIdx", itemIdx)
    end
    local backpackType = self.model:GetCurBackpackType()
    local type = self.model:GetByKey("curSelectType")
    local subType = self.model:GetByKey("curSelectSubType")
    self.view:ShowSelectItem(backpackType, type, oldItemIdx, false)
    self.view:UpdateSelectItem(backpackType, type, subType, itemIdx, data)
    self.model:SetByKey("curShowDetailData", data)
    selectCreateItemId = data.id
    selectItemSid = data.sid or data.goods_id
    self.view:ListviewscrollTo(itemIdx)
  end
end

function HomelandBackpackCtrl:BackpackSubTypeTabBtnTemplate_OnClick(obj)
  if obj then
    this = obj
  end
  local subTypeIndex = this:GetClientID()
  if subTypeIndex == self.model:GetByKey("curSelectSubType") then
    return
  end
  self.model:SetByKey("isCurListDataDirty", true)
  self.model:SetByKey("isCurBpMaterialDataDirty", true)
  UIEndDrag("MousePickItem")
  self.model:SetByKey("curSelectSubType", subTypeIndex)
  self.model:SetByKey("curSelectItemIdx", 1)
  selectCreateItemId = -1
  selectItemSid = ""
  LongPressGridIndex = -1
  IsLongPressGrid = false
  self:DoSubTypeSelect()
end

function HomelandBackpackCtrl:StashBtn_OnClick()
  local shoptabDta = GetInst("ShopDataManager"):getTabData()
  ShopJumpTabView(shoptabDta.warehouse)
  GetInst("UIManager"):Close("HomelandBackpack")
end

function HomelandBackpackCtrl:ShopBtn_OnClick()
  local function cb()
  end
  
  GetInst("UIManager"):Open("HomelandShop", {callbackFunc = cb})
  GetInst("UIManager"):Close("HomelandBackpack")
end

function HomelandBackpackCtrl:SellBtn_OnClick()
  UIEndDrag("MousePickItem")
  local typeIndex = self.model:GetByKey("curSelectType")
  local subTypeIndex = self.model:GetByKey("curSelectSubType")
  if self.model:GetByKey("curBackpackType") == GetInst("HomeLandDataManager").define.backpackType.CreateType and self.define.reportName[typeIndex] then
    local cId = ""
    if self.define.reportName[typeIndex] == "Build_Block" then
      cId = "MINI_MY_HOMELAND_EDIT_BAG_BLOCK"
    elseif self.define.reportName[typeIndex] == "Build_Furniture" then
      cId = "MINI_MY_HOMELAND_EDIT_BAG_FURNITURE"
    end
    if cId ~= "" then
      standReportEvent("622", cId, "Go_To_Sell", "click", {
        standby1 = tostring(subTypeIndex)
      })
    end
  end
  GetInst("UIManager"):Open("HomelandSell", {
    goods = self.model:GetSellGoods(),
    typeIndex = typeIndex,
    subTypeIndex = subTypeIndex
  })
end

function HomelandBackpackCtrl:GetSellGoods()
  return self.model:GetSellGoods()
end

function HomelandBackpackCtrl:GetBtn_OnClick()
  local function cb()
  end
  
  local shopType = 4
  local data = self.model:GetByKey("curShowDetailData")
  if data and next(data) then
    local id = data.id or data.item_id
    local functionIdCfgEnum = GetInst("HomeLandConfig").define.functionIdCfg
    local find, v1, _, _, _ = GetInst("HomeLandConfig"):findHomeItemFunctionInfo(id, functionIdCfgEnum.Jump)
    if find and tonumber(v1) == 2 then
      shopType = 6
    end
  end
  GetInst("UIManager"):Open("HomelandShop", {selectType = shopType, callbackFunc = cb})
  GetInst("UIManager"):Close("HomelandBackpack")
  data = data or {}
  standReportEvent("622", "MINI_MY_HOMELAND_EDIT_BAG_BLOCK", "Go_To_Obtain", "click", {
    standby1 = tostring(self.model:GetByKey("curSelectSubType")),
    standby2 = tostring(data.id or 0)
  })
end

function HomelandBackpackCtrl:UnlockBtn_OnClick()
  local data = self.model:GetByKey("curShowDetailData")
  if not data or not next(data) then
    return
  end
  local id = data.id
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
    local t_GetItems = {
      {id = id}
    }
    SetGameRewardFrameInfo(GetS(4892), t_GetItems, "")
    if getglobal("MItemTipsFrame"):IsShown() then
      getglobal("MItemTipsFrame"):Hide()
    end
    GetMusicManager():PlaySound2D("sounds/ui/info/book_unlock.ogg", 1)
    self:DoSubTypeSelect()
    self:FocusBuyOrUnLockItemId(id)
    self:UpdateManorCoin()
  end
  
  standReportEvent("622", "MINI_MY_HOMELAND_EDIT_BAG_BLOCK", "Go_To_Unlock", "click", {
    standby1 = tostring(self.model:GetByKey("curSelectSubType")),
    standby2 = tostring(id)
  })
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
    GetInst("HomeLandService"):ReqBuildingBagUnlock(id, isMiniBean, itemUnlockData.CostPlace, costItemList, callback)
  end
end

function HomelandBackpackCtrl:DoReplaceReqBuildingBagUnlock(unlockId)
  local id = unlockId
  if not id then
    local data = self.model:GetByKey("curShowDetailData")
    if not data or not next(data) then
      return
    end
    id = data.id
  end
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
    local t_GetItems = {
      {id = id}
    }
    SetGameRewardFrameInfo(GetS(4892), t_GetItems, "")
    if getglobal("MItemTipsFrame"):IsShown() then
      getglobal("MItemTipsFrame"):Hide()
    end
    GetMusicManager():PlaySound2D("sounds/ui/info/book_unlock.ogg", 1)
    self:DoSubTypeSelect()
    self:FocusBuyOrUnLockItemId(id)
    self:UpdateManorCoin()
  end
  
  GetInst("HomeLandService"):ReqBuildingBagUnlock(id, isMiniBean, itemUnlockData.CostPlace, costItemList, callback)
end

function HomelandBackpackCtrl:BuyBtn_OnClick()
  local data = self.model:GetByKey("curShowDetailData")
  if not data or not next(data) then
    return
  end
  local itemId = data.id
  local num = tonumber(self.view:GetCreateTypeDetailBuyFrameBuyNum())
  num = num or 1
  local costId, costNum, costType = GetInst("HomeLandConfig"):getHomelandCostInfoByIdAndNum(itemId, num)
  local costItemList = {}
  if costType ~= 0 then
    if costType == 5 then
      local itemList = GetInst("HomeLandDataManager"):GetBackpackItemData(costId)
      local tmpNum = costNum
      for k, v in pairs(itemList or {}) do
        if tmpNum <= v.num then
          table.insert(costItemList, {
            itemId = costId,
            sid = v.sid,
            num = tmpNum,
            costType = costType
          })
          tmpNum = 0
          break
        else
          tmpNum = tmpNum - v.num
          table.insert(costItemList, {
            itemId = costId,
            sid = v.sid,
            num = v.num,
            costType = costType
          })
        end
      end
      if 0 < tmpNum then
        ShowGameTips(GetS(609))
        return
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
  
  local function callback(ret, userdata)
    local rewardList = GetInst("HomeLandDataManager"):GetRewardListFromRetData(ret.data)
    if rewardList and next(rewardList) then
      SetGameRewardFrameInfo(GetS(3403), rewardList, "")
    end
    self:DoSubTypeSelect()
    self:FocusBuyOrUnLockItemId(itemId)
    self:UpdateManorCoin()
  end
  
  if GetClientInfo():getNetworkState() == 0 then
    ShowGameTips(GetS(9287))
    return
  end
  standReportEvent("622", "MINI_MY_HOMELAND_EDIT_BAG_BLOCK", "Go_To_Buy", "click", {
    standby1 = tostring(self.model:GetByKey("curSelectSubType")),
    standby2 = tostring(itemId)
  })
  GetInst("HomeLandService"):ReqBuyGoods(itemId, num, costItemList, callback)
end

function HomelandBackpackCtrl:BuyNumEidt_OnFocusLost()
  local data = self.model:GetByKey("curShowDetailData") or {}
  local functionIdCfgEnum = GetInst("HomeLandConfig").define.functionIdCfg
  local find, v1, v2, v3, v4 = GetInst("HomeLandConfig"):findHomeItemFunctionInfo(data.id, functionIdCfgEnum.Buy)
  if not find then
    return
  end
  local num = tonumber(self.view:GetCreateTypeDetailBuyFrameBuyNum())
  if not num then
    self.view:SetCreateTypeDetailBuyFrameBuyNum(1)
    self.view:SetCreateTypeDetailBuyPriceNum(v3)
    return
  end
  if num < 1 then
    self.view:SetCreateTypeDetailBuyFrameBuyNum(1)
  elseif 100 < num then
    self.view:SetCreateTypeDetailBuyFrameBuyNum(100)
  end
  local buyNum = tonumber(self.view:GetCreateTypeDetailBuyFrameBuyNum())
  self.view:SetCreateTypeDetailBuyPriceNum(tonumber(v3) * buyNum)
end

function HomelandBackpackCtrl:DelBtn_OnClick()
  local num = tonumber(self.view:GetCreateTypeDetailBuyFrameBuyNum())
  if num <= 1 then
    self.view:SetCreateTypeDetailBuyFrameBuyNum(1)
  else
    self.view:SetCreateTypeDetailBuyFrameBuyNum(num - 1)
  end
  local data = self.model:GetByKey("curShowDetailData") or {}
  local functionIdCfgEnum = GetInst("HomeLandConfig").define.functionIdCfg
  local find, v1, v2, v3, v4 = GetInst("HomeLandConfig"):findHomeItemFunctionInfo(data.id, functionIdCfgEnum.Buy)
  if not find then
    return
  end
  local buyNum = tonumber(self.view:GetCreateTypeDetailBuyFrameBuyNum())
  self.view:SetCreateTypeDetailBuyPriceNum(tonumber(v3) * buyNum)
end

function HomelandBackpackCtrl:AddBtn_OnClick()
  local num = tonumber(self.view:GetCreateTypeDetailBuyFrameBuyNum())
  if 100 <= num then
    self.view:SetCreateTypeDetailBuyFrameBuyNum(100)
  else
    self.view:SetCreateTypeDetailBuyFrameBuyNum(num + 1)
  end
  local data = self.model:GetByKey("curShowDetailData") or {}
  local functionIdCfgEnum = GetInst("HomeLandConfig").define.functionIdCfg
  local find, v1, v2, v3, v4 = GetInst("HomeLandConfig"):findHomeItemFunctionInfo(data.id, functionIdCfgEnum.Buy)
  if not find then
    return
  end
  local buyNum = tonumber(self.view:GetCreateTypeDetailBuyFrameBuyNum())
  self.view:SetCreateTypeDetailBuyPriceNum(tonumber(v3) * buyNum)
end

function HomelandBackpackCtrl:PlayBagUseBtn_OnClick()
  local data = self.model:GetByKey("curShowDetailData") or {}
  if not data then
    return
  end
  if self.useBtnClickTime + self.define.useBtnDeltaTime > os.time() then
    ShowGameTips(GetS(41500))
    return
  end
  self.useBtnClickTime = os.time()
  local functionIdCfgEnum = GetInst("HomeLandConfig").define.functionIdCfg
  local findUnlockRecipe = GetInst("HomeLandConfig"):findHomeItemFunctionInfo(data.item_id, functionIdCfgEnum.UnlockRecipe)
  local findGetPet = GetInst("HomeLandConfig"):findHomeItemFunctionInfo(data.item_id, functionIdCfgEnum.GetPet)
  local findGetItem = GetInst("HomeLandConfig"):findHomeItemFunctionInfo(data.item_id, functionIdCfgEnum.GetItem)
  if findUnlockRecipe or findGetPet or findGetItem then
    local sid = data.goods_id
    local num = 1
    local itemId = data.item_id
    
    local function callback(ret, userdata)
      if ret and ret.data then
        for k, v in pairs(ret.data or {}) do
          if v.ret == 0 then
            if findUnlockRecipe then
              local homeitemDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemDef", data.item_id)
              if homeitemDef and homeitemDef.ItemType == 9001 then
                local itemDef = ItemDefCsv:get(data.id)
                if itemDef then
                  ShowGameTips(GetS(41585, itemDef.Name))
                else
                  ShowGameTips(GetS(4773))
                end
              else
                ShowGameTips(GetS(4773))
              end
            elseif findGetPet then
              if v.data and v.data.petData and next(v.data.petData) then
                local petName = ""
                local petDef = DefMgr:getPetDef(v.data.petData.pet_id, v.data.petData.pet_state, v.data.petData.pet_quality)
                if petDef then
                  local monsterDef = MonsterCsv:get(petDef.MonsterID)
                  if monsterDef then
                    petName = monsterDef.Name
                  end
                end
                ShowGameTips(GetS(41490, petName))
              end
            elseif findGetItem then
              local rewardList = GetInst("HomeLandDataManager"):GetRewardListFromRetData(v.data)
              if rewardList and next(rewardList) then
                SetGameRewardFrameInfo(GetS(3403), rewardList, "")
              end
            end
            if IsMyHomeMap and IsMyHomeMap() and CurWorld and CurWorld:isGameMakerRunMode() and v.data and v.data.petData and next(v.data.petData) then
              local petDef = DefMgr:getPetDef(v.data.petData.pet_id, v.data.petData.pet_state, v.data.petData.pet_quality)
              if petDef then
                local monsterDef = MonsterCsv:get(petDef.MonsterID)
                if monsterDef then
                  if CurMainPlayer then
                    HomelandCallModuleScript("HomelandPetModule", "spawnPet", monsterDef.ID, v.data.petData.pet_server_id, v.data.petData.pet_name or monsterDef.Name, false, petDef.PetID, petDef.Stage, petDef.PetQuality, CurMainPlayer:getBlockX() + 2, CurMainPlayer:getBlockY(), CurMainPlayer:getBlockZ() + 2)
                    HomelandCallModuleScript("HomelandPetModule", "updateHomelandPetData", v.data.petData.pet_server_id, v.data.petData.pet_name or monsterDef.Name, monsterDef.ID, petDef.PetID, petDef.Stage, petDef.PetQuality, CurMainPlayer:getBlockX() + 2, CurMainPlayer:getBlockY(), CurMainPlayer:getBlockZ() + 2, false)
                  else
                    HomelandCallModuleScript("HomelandPetModule", "spawnPet", monsterDef.ID, v.data.petData.pet_server_id, v.data.petData.pet_name or monsterDef.Name, false, petDef.PetID, petDef.Stage, petDef.PetQuality, -8, 30, -24)
                    HomelandCallModuleScript("HomelandPetModule", "updateHomelandPetData", v.data.petData.pet_server_id, v.data.petData.pet_name or monsterDef.Name, monsterDef.ID, petDef.PetID, petDef.Stage, petDef.PetQuality, -8, 30, -24, false)
                  end
                  HomelandCallModuleScript("HomelandCommonModule", "saveHomeLandFBS")
                end
              end
            end
          end
        end
      end
      self:DoSubTypeSelect()
      self:UpdateManorCoin()
    end
    
    resetLogIdAndSceneId()
    GetInst("HomeLandService"):ReqUsePlayingItem(itemId, sid, num, callback)
  end
end

function HomelandBackpackCtrl:OnClick()
  UIEndDrag("MousePickItem")
end

function HomelandBackpackCtrl:UpdateShortcuts()
  self.view:UpdateShortcuts()
end

function HomelandBackpackCtrl:GetShortcutItemName(itemId, btnName)
  for i = 1, self.define.maxShortcutNum do
    local grid_index = ClientBackpack:getShortcutStartIndex() + i - 1
    local shortcutItemId = ClientBackpack:getGridItem(grid_index)
    if shortcutItemId == ITEM_BLUEPRINT then
      shortcutItemId = ClientBackpack:getGridUserdata(grid_index)
    end
    if itemId == shortcutItemId then
      CurMainPlayer:setCurShortcut(i - 1)
      return self.view:GetShortcutItemName(i)
    end
  end
  return nil
end

function HomelandBackpackCtrl:SetShortcutGridCheck(i)
  self.view:SetShortcutGridCheck(i)
end

function HomelandBackpackCtrl:UpdateOneShortcut(grid_index)
  local pickid = ClientBackpack:getGridItem(grid_index)
  for i = 1, self.define.maxShortcutNum do
    local index = ClientBackpack:getShortcutStartIndex() + i - 1
    if grid_index ~= index then
      local id = ClientBackpack:getGridItem(index)
      if id == pickid and id ~= 0 then
        if id == ITEM_BLUEPRINT then
          local configIdForId = ClientBackpack:getGridUserdata(index)
          local configIdForPickId = ClientBackpack:getGridUserdata(grid_index)
          if configIdForId == configIdForPickId then
            CurMainPlayer:setItem(0, index, 0)
            self.view:UpdateOneShortcut(index)
          end
        else
          CurMainPlayer:setItem(0, index, 0)
          self.view:UpdateOneShortcut(index)
        end
      end
    end
  end
  local hasNum = GetInst("HomeLandDataManager"):GetBackpackItemTotalNum(pickid)
  if pickid == ITEM_BLUEPRINT then
    local configId = ClientBackpack:getGridUserdata(grid_index)
    if 0 < configId then
      hasNum = GetInst("HomeLandDataManager"):GetBackpackItemTotalNum(configId)
    end
    if 0 < hasNum then
      hasNum = 1
    end
  end
  if hasNum <= 0 then
    local isUnlimit = GetInst("HomeLandConfig"):findHomeItemFunctionInfo(pickid, GetInst("HomeLandConfig").define.functionIdCfg.UnLimitUse)
    if isUnlimit then
      hasNum = 1
    end
  end
  local putNum = ClientBackpack:getGridNum(grid_index)
  if hasNum < putNum then
    local sid = ClientBackpack:getGridSidStr(grid_index) or ""
    CurMainPlayer:setItem(pickid, grid_index, hasNum, sid)
  end
  self.view:UpdateOneShortcut(grid_index)
end

function HomelandBackpackCtrl:HomelandBackpackNormalBox_tableCellAtIndex(tableView, index)
  local showData = self.model:GetCurShowData() or {}
  local data = showData[index + 1]
  local itemIdx = self.model:GetByKey("curSelectItemIdx")
  local cell = self.view:UpdateNormalBoxPartCell_UI(index, itemIdx, data)
  if self:IsDoingGuidTask() then
    if not data.ItemID then
      data.ItemID = data.id
    end
    local firstType = self.model:GetByKey("curSelectType")
    local subType = self.model:GetByKey("curSelectSubType")
    if firstType == 1 and subType == self.curTaskCurSubType and not self.isCurSelectTouch then
      HomeLandGuideTaskCall("AddSelectEffect", cell, data, self.curTaskId, self.curSelectItemId, self.curTaskItemId, 100, 100, true)
    else
      HomeLandGuideTaskCall("HideLightEffect", nil, cell:GetName())
    end
  end
  return cell
end

function HomelandBackpackCtrl:HomelandBackpackNormalBox_numberOfCellsInTableView(tableView)
  return #(self.model:GetCurShowData() or {})
end

function HomelandBackpackCtrl:HomelandBackpackNormalBox_tableCellSizeForIndex(tableView, index)
  local colidx = math.mod(index, self.define.NormalBoxColumn)
  return 7 + colidx * 84, 10, 78, 78
end

function HomelandBackpackCtrl:HomelandBackpackNormalBox_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function HomelandBackpackCtrl:HomelandBackpackBlueprintBox_tableCellAtIndex(tableView, index)
  local showData = self.model:GetCurShowData() or {}
  local data = showData[index + 1]
  local itemIdx = self.model:GetByKey("curSelectItemIdx")
  return self.view:UpdateBlueprintBoxPartCell_UI(index, itemIdx, data)
end

function HomelandBackpackCtrl:HomelandBackpackBlueprintBox_numberOfCellsInTableView(tableView)
  return #(self.model:GetCurShowData() or {})
end

function HomelandBackpackCtrl:HomelandBackpackBlueprintBox_tableCellSizeForIndex(tableView, index)
  local colidx = math.mod(index, self.define.BlueprintBoxColumn)
  return 0 + colidx * 152, 10, 146, 174
end

function HomelandBackpackCtrl:HomelandBackpackBlueprintBox_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function HomelandBackpackCtrl:HomelandBackpackBlueprintContentDetailMaterialBox_tableCellAtIndex(tableView, index)
  local showData = self.model:GetCurBlueprintMaterialData() or {}
  local data = showData[index + 1]
  return self.view:UpdateMaterialBoxPartCell_UI(index, data)
end

function HomelandBackpackCtrl:HomelandBackpackBlueprintContentDetailMaterialBox_numberOfCellsInTableView(tableView)
  local num = #(self.model:GetCurBlueprintMaterialData() or {})
  return math.min(num, 30)
end

function HomelandBackpackCtrl:HomelandBackpackBlueprintContentDetailMaterialBox_tableCellSizeForIndex(tableView, index)
  local colidx = math.mod(index, self.define.MaterialBoxColumn)
  return 5 + colidx * 82, 5, 78, 78
end

function HomelandBackpackCtrl:HomelandBackpackBlueprintContentDetailMaterialBox_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function HomelandBackpackCtrl:HomelandNormalGridButtonTemplate_OnClick()
  local itemIdx = this:GetClientID()
  local curShowData = self.model:GetCurShowData()
  local data = curShowData[itemIdx + 1]
  local oldItemIdx = self.model:GetByKey("curSelectItemIdx")
  if data then
    self.model:SetByKey("curSelectItemIdx", itemIdx + 1)
    if self:IsDoingGuidTask() then
      self.isCurSelectTouch = data.id == self.curTaskItemId
      self.curSelectItemId = not self.isCurSelectTouch and data.id or self.curTaskItemId
      if not self.isCurSelectTouch then
        HomeLandGuideTaskCall("AddSelectEffect", this, data, self.curTaskId, self.curSelectItemId, self.curTaskItemId, 100, 100, true)
      else
        HomeLandGuideTaskCall("HideLightEffect", nil, this:GetName())
      end
    end
  end
  local backpackType = self.model:GetCurBackpackType()
  local type = self.model:GetByKey("curSelectType")
  local subType = self.model:GetByKey("curSelectSubType")
  self.view:ShowSelectItem(backpackType, type, oldItemIdx, false)
  self.view:UpdateSelectItem(backpackType, type, subType, itemIdx + 1, data)
  self.model:SetByKey("curShowDetailData", data)
  if backpackType == GetInst("HomeLandDataManager").define.backpackType.CreateType and self.define.reportName[typeIndex] then
    local cID = ""
    local oID = ""
    if self.define.reportName[typeIndex] == "Build_Block" then
      cID = "MINI_MY_HOMELAND_EDIT_BAG_BLOCK"
    elseif self.define.reportName[typeIndex] == "Build_Furniture" then
      cID = "MINI_MY_HOMELAND_EDIT_BAG_FURNITURE"
    end
    if getglobal("HomelandBackpackNormalContentCreateTypeDetailLotteryFrameGetBtn"):IsShown() then
      oID = "Go_To_Obtain"
    elseif getglobal("HomelandBackpackNormalContentCreateTypeDetailBuyFrameBuyBtn"):IsShown() then
      oID = "Go_To_Buy"
    elseif getglobal("HomelandBackpackNormalContentCreateTypeDetailUnlockFrameUnlockBtn"):IsShown() then
      oID = "Go_To_Unlock"
    end
    if cID ~= "" and oID ~= "" then
      local data = self.model:GetByKey("curShowDetailData") or {}
      standReportEvent("622", cID, oID, "view", {
        standby1 = tostring(self.model:GetByKey("curSelectSubType")),
        standby2 = tostring(data.id or 0)
      })
    end
  end
  local homeItemDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemDef", data.id, true)
  if not homeItemDef then
    ShowGameTips(GetS(4028))
    return
  end
  local itemDef = ItemDefCsv:get(data.id)
  if itemDef then
    UpdateTipsFrame(itemDef.Name, 1, data.id, data.id, this:GetName())
  end
  selectCreateItemId = data.id
  selectItemSid = data.sid or data.goods_id
end

function HomelandBackpackCtrl:HomelandNormalGridButtonTemplate_OnMouseDown()
  LongPressGridIndex = -1
  IsLongPressGrid = false
end

function HomelandBackpackCtrl:HomelandNormalGridButtonTemplate_OnMouseUp()
  LongPressGridIndex = -1
  IsLongPressGrid = false
end

function HomelandBackpackCtrl:HomelandNormalGridButtonTemplate_OnMouseDownUpdate()
  LongPressGridIndex = -1
  IsLongPressGrid = false
end

function HomelandBackpackCtrl:HomelandNormalGridButtonTemplate_OnClick_PC()
  local itemIdx = this:GetClientID()
  local curShowData = self.model:GetCurShowData()
  local data = curShowData[itemIdx + 1]
  local oldItemIdx = self.model:GetByKey("curSelectItemIdx")
  if data then
    self.model:SetByKey("curSelectItemIdx", itemIdx + 1)
    if self:IsDoingGuidTask() then
      self.isCurSelectTouch = data.id == self.curTaskItemId
      self.curSelectItemId = not self.isCurSelectTouch and data.id or self.curTaskItemId
      if not self.isCurSelectTouch then
        HomeLandGuideTaskCall("AddSelectEffect", this, data, self.curTaskId, self.curSelectItemId, self.curTaskItemId, 100, 100, true)
      else
        HomeLandGuideTaskCall("HideLightEffect", nil, this:GetName())
      end
    end
  end
  local backpackType = self.model:GetCurBackpackType()
  local type = self.model:GetByKey("curSelectType")
  local subType = self.model:GetByKey("curSelectSubType")
  self.view:ShowSelectItem(backpackType, type, oldItemIdx, false)
  self.view:UpdateSelectItem(backpackType, type, subType, itemIdx + 1, data)
  self.model:SetByKey("curShowDetailData", data)
  if backpackType == GetInst("HomeLandDataManager").define.backpackType.CreateType and self.define.reportName[typeIndex] then
    local cID = ""
    local oID = ""
    if self.define.reportName[typeIndex] == "Build_Block" then
      cID = "MINI_MY_HOMELAND_EDIT_BAG_BLOCK"
    elseif self.define.reportName[typeIndex] == "Build_Furniture" then
      cID = "MINI_MY_HOMELAND_EDIT_BAG_FURNITURE"
    end
    if getglobal("HomelandBackpackNormalContentCreateTypeDetailLotteryFrameGetBtn"):IsShown() then
      oID = "Go_To_Obtain"
    elseif getglobal("HomelandBackpackNormalContentCreateTypeDetailBuyFrameBuyBtn"):IsShown() then
      oID = "Go_To_Buy"
    elseif getglobal("HomelandBackpackNormalContentCreateTypeDetailUnlockFrameUnlockBtn"):IsShown() then
      oID = "Go_To_Unlock"
    end
    if cID ~= "" and oID ~= "" then
      local data = self.model:GetByKey("curShowDetailData") or {}
      standReportEvent("622", cID, oID, "view", {
        standby1 = tostring(self.model:GetByKey("curSelectSubType")),
        standby2 = tostring(data.id or 0)
      })
    end
  end
end

function HomelandBackpackCtrl:HomelandNormalGridButtonTemplate_OnMouseDown_PC()
  local itemIdx = this:GetClientID()
  local curShowData = self.model:GetCurShowData()
  local data = curShowData[itemIdx + 1]
  local clientId = data.id
  local sid = data.sid or data.goods_id
  local isUnlimit = GetInst("HomeLandConfig"):findHomeItemFunctionInfo(clientId, GetInst("HomeLandConfig").define.functionIdCfg.UnLimitUse)
  local hasNum = GetInst("HomeLandDataManager"):GetBackpackItemTotalNum(clientId)
  if not isUnlimit and hasNum <= 0 then
    return
  end
  PickGridItemHomeland(clientId, arg1 == VK_RBUTTON, sid, hasNum)
  IsMapModelLibGrid = false
end

function HomelandBackpackCtrl:HomelandNormalGridButtonTemplate_OnMouseUp_PC()
end

function HomelandBackpackCtrl:HomelandNormalGridButtonTemplate_OnMouseEnter_PC()
  local itemIdx = this:GetClientID()
  local curShowData = self.model:GetCurShowData()
  local data = curShowData[itemIdx + 1]
  if not data then
    return
  end
  local isUnlimit = GetInst("HomeLandConfig"):findHomeItemFunctionInfo(data.id, GetInst("HomeLandConfig").define.functionIdCfg.UnLimitUse)
  local hasNum = GetInst("HomeLandDataManager"):GetBackpackItemTotalNum(data.id)
  if not isUnlimit and hasNum <= 0 then
    return
  end
  CurSelectGridIndex = data.id - 1
  curSelectGridSid = data.sid or data.goods_id or ""
end

function HomelandBackpackCtrl:HomelandNormalGridButtonTemplate_OnEnterUpdate_PC()
  if arg1 > 0.4 then
    local itemIdx = this:GetClientID()
    local curShowData = self.model:GetCurShowData()
    if curShowData[itemIdx + 1] then
      local btnName = this:GetName()
      SetMTipsInfo(-1, btnName, true, curShowData[itemIdx + 1].id)
      getglobal(btnName):setMouseInTime(-1)
    end
  end
end

function HomelandBackpackCtrl:HomelandNormalGridButtonTemplate_OnMouseLeave_PC()
  CurSelectGridIndex = -1
  curSelectGridSid = ""
  HideMTipsInfo()
end

function HomelandBackpackCtrl:HomelandBlueprintGridButtonTemplate_OnClick()
  local itemIdx = this:GetClientID()
  local curShowData = self.model:GetCurShowData()
  local data = curShowData[itemIdx + 1]
  local oldItemIdx = self.model:GetByKey("curSelectItemIdx")
  if data and not data.showAddFlag then
    if itemIdx and itemIdx + 1 == oldItemIdx then
      return
    end
    self.model:SetByKey("isCurBpMaterialDataDirty", true)
    self.model:SetByKey("curSelectItemIdx", itemIdx + 1)
  else
    local function cb()
    end
    
    GetInst("UIManager"):Open("HomelandShop", {selectType = 2, callbackFunc = cb})
    GetInst("UIManager"):Close("HomelandBackpack")
    return
  end
  local backpackType = self.model:GetCurBackpackType()
  local type = self.model:GetByKey("curSelectType")
  local subType = self.model:GetByKey("curSelectSubType")
  self.view:ShowSelectItem(backpackType, type, oldItemIdx, false)
  self.view:UpdateSelectItem(backpackType, type, subType, itemIdx + 1, data, self.model:GetCurBlueprintMaterialData())
  self.model:SetByKey("curShowDetailData", data)
  local homeItemDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemDef", data.id, true)
  if not homeItemDef then
    ShowGameTips(GetS(4028))
    return
  end
  selectCreateItemId = data.id
  selectItemSid = data.sid or data.goods_id
end

function HomelandBackpackCtrl:HomelandBlueprintGridButtonTemplate_OnMouseDown()
  LongPressGridIndex = -1
  IsLongPressGrid = false
end

function HomelandBackpackCtrl:HomelandBlueprintGridButtonTemplate_OnMouseUp()
  LongPressGridIndex = -1
  IsLongPressGrid = false
end

function HomelandBackpackCtrl:HomelandBlueprintGridButtonTemplate_OnMouseDownUpdate()
  LongPressGridIndex = -1
  IsLongPressGrid = false
end

function HomelandBackpackCtrl:HomelandBlueprintGridButtonTemplate_OnClick_PC()
  local itemIdx = this:GetClientID()
  local curShowData = self.model:GetCurShowData()
  local data = curShowData[itemIdx + 1]
  local oldItemIdx = self.model:GetByKey("curSelectItemIdx")
  if data and not data.showAddFlag then
    if itemIdx and itemIdx + 1 == oldItemIdx then
      return
    end
    self.model:SetByKey("isCurBpMaterialDataDirty", true)
    self.model:SetByKey("curSelectItemIdx", itemIdx + 1)
  else
    local function cb()
    end
    
    GetInst("UIManager"):Open("HomelandShop", {selectType = 2, callbackFunc = cb})
    GetInst("UIManager"):Close("HomelandBackpack")
    standReportEvent("622", "MINI_MY_HOMELAND_EDIT_BAG_BLUEPRINT", "More_Blueprint", "click")
    return
  end
  local backpackType = self.model:GetCurBackpackType()
  local type = self.model:GetByKey("curSelectType")
  local subType = self.model:GetByKey("curSelectSubType")
  self.view:ShowSelectItem(backpackType, type, oldItemIdx, false)
  self.view:UpdateSelectItem(backpackType, type, subType, itemIdx + 1, data, self.model:GetCurBlueprintMaterialData())
  self.model:SetByKey("curShowDetailData", data)
end

function HomelandBackpackCtrl:HomelandBlueprintGridButtonTemplate_OnMouseDown_PC()
  local itemIdx = this:GetClientID()
  local curShowData = self.model:GetCurShowData()
  local data = curShowData[itemIdx + 1]
  local clientId = data.id
  local sid = data.sid or data.goods_id
  local num = data.num or data.goods_num
  if not clientId then
    return
  end
  PickGridItemHomeland(clientId, arg1 == VK_RBUTTON, sid, num)
end

function HomelandBackpackCtrl:HomelandBlueprintGridButtonTemplate_OnMouseUp_PC()
end

function HomelandBackpackCtrl:HomelandBlueprintGridButtonTemplate_OnMouseEnter_PC()
end

function HomelandBackpackCtrl:HomelandBlueprintGridButtonTemplate_OnMouseLeave_PC()
end

function HomelandBackpackCtrl:HomelandMaterialGridButtonTemplate_OnClick()
  local itemIdx = this:GetClientID()
  local curShowData = self.model:GetCurBlueprintMaterialData()
  local data = curShowData[itemIdx + 1]
  if not data then
    return
  end
  local itemDef = ItemDefCsv:get(data.id)
  if itemDef then
    UpdateTipsFrame(itemDef.Name, 1, data.id, data.id, this:GetName())
  end
  selectCreateItemId = data.id
  selectItemSid = data.sid or data.goods_id
end

function HomelandBackpackCtrl:HomelandMaterialGridButtonTemplate_OnMouseDown()
  LongPressGridIndex = -1
  IsLongPressGrid = false
end

function HomelandBackpackCtrl:HomelandMaterialGridButtonTemplate_OnMouseUp()
  LongPressGridIndex = -1
  IsLongPressGrid = false
end

function HomelandBackpackCtrl:HomelandMaterialGridButtonTemplate_OnMouseDownUpdate()
  LongPressGridIndex = -1
  IsLongPressGrid = false
end

function HomelandBackpackCtrl:HomelandMaterialGridButtonTemplate_OnClick_PC()
end

function HomelandBackpackCtrl:HomelandMaterialGridButtonTemplate_OnMouseDown_PC()
end

function HomelandBackpackCtrl:HomelandMaterialGridButtonTemplate_OnMouseUp_PC()
end

function HomelandBackpackCtrl:HomelandMaterialGridButtonTemplate_OnMouseEnter_PC()
end

function HomelandBackpackCtrl:HomelandMaterialGridButtonTemplate_OnEnterUpdate_PC()
  if arg1 > 0.4 then
    local itemIdx = this:GetClientID()
    local curShowData = self.model:GetCurBlueprintMaterialData()
    if curShowData[itemIdx + 1] then
      local btnName = this:GetName()
      SetMTipsInfo(-1, btnName, true, curShowData[itemIdx + 1].id)
      getglobal(btnName):setMouseInTime(-1)
    end
  end
end

function HomelandBackpackCtrl:HomelandMaterialGridButtonTemplate_OnMouseLeave_PC()
  HideMTipsInfo()
end

function HomelandBackpackCtrl:MiniCoinBtnClicked()
  local bpType = GetHomeLandMode()
  local shoptabDta = GetInst("ShopDataManager"):getTabData()
  ShopJumpTabView(shoptabDta.recharge, 8, nil, bpType)
end

function HomelandBackpackCtrl:PlayBagFreePetBtn_OnClick()
  local data = self.model:GetByKey("curShowDetailData") or {}
  if not data then
    return
  end
  if self.useBtnClickTime + self.define.useBtnDeltaTime > os.time() then
    ShowGameTips(GetS(41500))
    return
  end
  self.useBtnClickTime = os.time()
  local functionIdCfgEnum = GetInst("HomeLandConfig").define.functionIdCfg
  local findGetPet = GetInst("HomeLandConfig"):findHomeItemFunctionInfo(data.item_id, functionIdCfgEnum.GetPet)
  if findGetPet then
    local homeitemDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemDef", data.item_id)
    local petDef = DefMgr:getPetDef(tonumber(homeitemDef.Function1_val1), tonumber(homeitemDef.Function1_val2), tonumber(homeitemDef.Function1_val3))
    local monsterDef = MonsterCsv:get(petDef.MonsterID)
    MessageBox(5, GetS(41635, monsterDef.Name), function(btn)
      if btn == "right" then
        local sid = data.goods_id
        local num = 1
        
        local function petCallBack(data)
          self:ShowReleasePetReturnData(data)
          self:DoSubTypeSelect()
          self:UpdateManorCoin()
        end
        
        GetInst("HomeLandService"):ReqPetReleaseByBag(sid, num, petCallBack)
      end
    end)
    getglobal("MessageBoxFrameLeftBtnName"):SetText(GetS(970))
    getglobal("MessageBoxFrameRightBtnName"):SetText(GetS(41283))
  end
end

function HomelandBackpackCtrl:ShowReleasePetReturnData(data)
  local rewardList = {}
  if data then
    if data.coin_items and next(data.coin_items) then
      for k, v in pairs(data.coin_items or {}) do
        table.insert(rewardList, {
          id = v.id,
          num = v.num
        })
      end
    end
    if data.playing_bag_items and next(data.playing_bag_items) then
      for k, v in pairs(data.playing_bag_items or {}) do
        table.insert(rewardList, {
          id = v.item_id,
          num = v.goods_num
        })
      end
    end
    if data.building_bag_items and next(data.building_bag_items) then
      for k, v in pairs(data.building_bag_items or {}) do
        table.insert(rewardList, {
          id = v.id,
          num = v.num
        })
      end
    end
  end
  SetGameRewardFrameInfo(GetS(41693), rewardList, "")
end

function HomelandBackpackCtrl:DoGuideTask()
  do return end
  if not CurWorld or not IsMyHomeMap() then
    return
  end
  if HomeLandGuideTaskCall("IsGuideTaskEnd") then
    return
  end
  self.curSelectItemId = nil
  self.isCurSelectTouch = nil
  self.curTaskId = nil
  self.curTaskItemId = nil
  self.curTaskCurSubType = nil
  local ctrl = GetInst("UIManager"):GetCtrl("HomelandBackpack")
  local taskid4 = 4
  local taskid7 = 7
  HomeLandGuideTaskCall("HideLightEffect", taskid4)
  HomeLandGuideTaskCall("HideLightEffect", taskid7)
  local task = HomeLandGuideTaskCall("getCurTaskInfo")
  if task then
    if task:getTaskId() == taskid4 and task:isInExecution() then
      self:Task4Func()
    elseif task:getTaskId() == taskid7 and task:isInExecution() then
      self:Task7Func()
    end
  end
end

function HomelandBackpackCtrl:IsDoingGuidTask()
  if HomeLandGuideTaskCall("IsDoingGuidTask", 4) or HomeLandGuideTaskCall("IsDoingGuidTask", 7) then
    return true
  end
  return false
end

function HomelandBackpackCtrl:Task4Func()
  local taskid4 = 4
  self.curTaskId = taskid4
  local ctrl = GetInst("UIManager"):GetCtrl("HomelandBackpack")
  local backpackType = self.model:GetCurBackpackType()
  local type = self.model:GetByKey("curSelectType")
  local subType = self.model:GetByKey("curSelectSubType")
  
  local function effectSubTypeFunc()
    local tab, tabId = self.view:getSubTypeBtn(1, 3, backpackType)
    if tab and tonumber(tabId) == 5001 then
      local parentName = tab:GetName()
      local effect = HomeLandGuideTaskCall("CreateLighgtEffect", parentName, parentName, function()
        HomeLandGuideTaskCall("HideLightEffect", nil, parentName)
        self.curTaskItemId = 62014
        self.curTaskCurSubType = 3
        ctrl:BackpackSubTypeTabBtnTemplate_OnClick(tab)
      end, taskid4)
      effect:SetSize(160, 60)
    end
  end
  
  if backpackType == 2 and 1 == type then
    effectSubTypeFunc()
  end
end

function HomelandBackpackCtrl:Task7Func()
  local taskid7 = 7
  self.curTaskId = taskid7
  local ctrl = GetInst("UIManager"):GetCtrl("HomelandBackpack")
  local backpackType = self.model:GetCurBackpackType()
  local type = self.model:GetByKey("curSelectType")
  local subType = self.model:GetByKey("curSelectSubType")
  
  local function effectSubTypeFunc()
    local tab, tabId = self.view:getSubTypeBtn(1, 4, backpackType)
    if tab and tonumber(tabId) == 5002 then
      local parentName = tab:GetName()
      local effect = HomeLandGuideTaskCall("CreateLighgtEffect", parentName, parentName, function()
        HomeLandGuideTaskCall("HideLightEffect", nil, parentName)
        self.curTaskItemId = 62101
        self.curTaskCurSubType = 4
        ctrl:BackpackSubTypeTabBtnTemplate_OnClick(tab)
      end, taskid7)
      effect:SetSize(160, 60)
    end
  end
  
  if backpackType == 2 and 1 == type then
    effectSubTypeFunc()
  end
end
