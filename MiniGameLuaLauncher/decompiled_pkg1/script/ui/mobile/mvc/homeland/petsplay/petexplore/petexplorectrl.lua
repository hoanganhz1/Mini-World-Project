local PetExploreCtrl = Class("PetExploreCtrl", ClassList.UIBaseCtrl)

function PetExploreCtrl:Create(param)
  return ClassList.PetExploreCtrl.new(param)
end

function PetExploreCtrl:Init(param)
  self.define.Title = GetS(41352)
  self.define.PetExploreTabs = {
    offsetY = 20,
    offsetRowY = 10,
    offsetX = 0,
    tabHeight = 85
  }
  self.define.CurTabIndex = 0
  self.define.LastTabIndex = 0
  self.define.ExplorePointCount = 5
  self.define.PetCount = 1
  self.define.PointEnum = {
    UnReach = 1,
    Fail = 2,
    Success = 3,
    Finish = 4
  }
  self.define.PointUV = {
    [self.define.PointEnum.UnReach] = {
      path = "ui/mobile/texture2/common.xml",
      name = "icon_tick_multi_gray",
      size = {w = 16, h = 16}
    },
    [self.define.PointEnum.Fail] = {
      path = "ui/mobile/texture0/common_icon.xml",
      name = "btn_quit",
      size = {w = 23, h = 27}
    },
    [self.define.PointEnum.Success] = {
      path = "ui/mobile/texture2/homechest.xml",
      name = "icon_medal_r",
      size = {w = 31, h = 38}
    },
    [self.define.PointEnum.Finish] = {
      path = "ui/mobile/texture2/homechest.xml",
      name = "icon_medal_r",
      size = {w = 50, h = 62}
    }
  }
  self.define.SkillDescColor = {
    255,
    255,
    255
  }
  self.define.CurPetIndex = 0
  self.define.ExplorePropsCount = 1
  self.define.ExploreState = 0
  self.define.AwardInfoCount = 0
  self.exploreTime = 0
  self.exploreDistance = 0
  self.define.ExploreMapState = {
    [1] = {
      name = GetS(41651),
      uvName = "label_information_green"
    },
    [2] = {
      name = GetS(41652),
      uvName = "label_information_share"
    }
  }
  self.define.milePos = {}
  self.define.milePostPosX = {}
  self.define.milePostAwardPosX = {}
  self.define.milePostTipsIndex = 0
  self.define.milePosReach = {
    false,
    false,
    false,
    false,
    false
  }
  self.define.reportTabName = {
    "Plain",
    "Forest",
    "Hills",
    "Coast",
    "MineCave",
    "Island"
  }
end

function PetExploreCtrl:Start()
end

function PetExploreCtrl:Refresh()
  self.view:Refresh()
  self:ShowUI()
end

function PetExploreCtrl:Reset()
  self.view:HideMilePostTips()
  self.view:DetachPetModelView()
  self.model:Reset()
  self:ResetData()
end

function PetExploreCtrl:ResetData()
  self.define.CurTabIndex = 0
  self.define.LastTabIndex = 0
  self.define.CurPetIndex = 0
  self.define.ExploreState = 0
  self.exploreTime = 0
  self.exploreDistance = 0
  self.define.milePos = {}
  self.define.milePostPosX = {}
  self.define.milePostAwardPosX = {}
  self.define.milePostTipsIndex = 0
  self.define.milePosReach = {
    false,
    false,
    false,
    false,
    false
  }
end

function PetExploreCtrl:ResqPetExploreStartInfo(data, petData)
  local petExploreTabData = self.model:GetCurExploreTabData(self.define.CurTabIndex)
  ShowGameTipsWithoutFilter(GetS(41358, GetS(petExploreTabData.mapNameID)), 3)
  self.view:ShowExploreBtn(1)
  if data then
    GetInst("HomeLandDataManager"):AddExploreMapData(data)
  end
  if petData then
    GetInst("HomeLandDataManager"):UpdateCurPetData(petData)
  end
  GetInst("PetPlayDataManager"):SetExploreTimeAndDistance(data.total_explore_time, data.total_distance)
  self.exploreStartTime = data.explore_time or 0
  self:ShowStartExploreInfo()
  self.view:RefreshList()
  NewBattlePassEventOnTrigger("petexplore")
end

function PetExploreCtrl:ResqPetExploreEndInfo(awardData, petData, explore_list, paramList)
  paramList = paramList or {}
  local petExploreTabData = self.model:GetCurExploreTabData(self.define.CurTabIndex)
  GetInst("HomeLandDataManager"):SetAllExploreMapPastState(explore_list)
  if petData then
    GetInst("HomeLandDataManager"):UpdateCurPetData(petData)
  end
  self:PackageExploreAwardData(awardData, paramList.exp, paramList.completely)
  local pointAward, reachPointData = self.model:GetReveiewPointAwardData()
  GetInst("PetPlayDataManager"):SetReviewData({
    explore_id = paramList.explore_id,
    mapnameId = petExploreTabData.mapNameID,
    startTime = self.exploreStartTime or 0,
    isPass = self:CheckExploreMapIsPass(paramList.explore_id),
    exp = paramList.exp,
    completely = paramList.completely,
    awardInfoList = pointAward
  })
  GetInst("HomeLandDataManager"):RemoveExploreMapDataByExploreid(petExploreTabData.explore_id)
  self:ShowStartExploreInfo()
  self.view:RefreshList()
  GetInst("UIManager"):Open("PetAward")
end

function PetExploreCtrl:PackageExploreAwardData(data, exp, completely)
  local rewardList = {}
  if data then
    if data.coin_items and next(data.coin_items) then
      for k, v in pairs(data.coin_items or {}) do
        table.insert(rewardList, {
          id = v.id,
          num = v.num,
          completely = completely
        })
      end
    end
    if data.playing_bag_items and next(data.playing_bag_items) then
      for k, v in pairs(data.playing_bag_items or {}) do
        table.insert(rewardList, {
          id = v.item_id,
          num = v.goods_num,
          completely = completely
        })
      end
    end
    if data.building_bag_items and next(data.building_bag_items) then
      for k, v in pairs(data.building_bag_items or {}) do
        table.insert(rewardList, {
          id = v.id,
          num = v.num,
          completely = completely
        })
      end
    end
    if exp then
      table.insert(rewardList, {id = 10001, num = exp})
    end
  end
  GetInst("HomeLandDataManager"):SetPetExploreAwardData(rewardList)
end

function PetExploreCtrl:ShowUI()
  self.view:DetachPetModelView()
  local count = DefMgr:getPetExploreDefNum() or 0
  local allMapInfo = {}
  for i = 1, count do
    local petExploreDef = DefMgr:getPetExploreDefByIndex(i - 1) or {}
    petExploreDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("PetExploreDef", petExploreDef.ExploreMapID)
    if petExploreDef then
      local milepostPower = {}
      local milepostAwardID = {}
      local milepostDistance = {}
      for j = 1, self.define.ExplorePointCount do
        local distanceKey = "Milepost" .. j .. "_Distance"
        local awardKey = "Milepost" .. j .. "_AwardPackID"
        local powerKey = "Milepost" .. j .. "_PowerValue"
        table.insert(milepostDistance, j, petExploreDef[distanceKey])
        table.insert(milepostAwardID, j, petExploreDef[awardKey])
        table.insert(milepostPower, j, petExploreDef[powerKey])
      end
      local info = {
        mapNameID = petExploreDef.MapName,
        explore_id = petExploreDef.ExploreMapID,
        homeLV = petExploreDef.NeedHomeLv,
        unlock_explore_id = petExploreDef.NeedMapID,
        milepostPower = milepostPower,
        milepostAwardID = milepostAwardID,
        milepostDistance = milepostDistance,
        specialSkill = petExploreDef.SpecialSkill,
        mapTexture = petExploreDef.MapIcon
      }
      table.insert(allMapInfo, i, info)
    end
  end
  table.sort(allMapInfo, function(a, b)
    return tonumber(a.explore_id) < tonumber(b.explore_id)
  end)
  self.model:SetExploreTabData(allMapInfo)
  local data = self.model:GetIncomingParam()
  if data and data.pet_server_id and data.pet_server_id ~= "" then
    local exploreMapdata = GetInst("HomeLandDataManager"):GetExploreMapDataByServerid(data.pet_server_id)
    if exploreMapdata then
      self.define.CurTabIndex = exploreMapdata.serial_num
    else
      self.define.CurTabIndex = 1
    end
  else
    self.define.CurTabIndex = 1
  end
  local petExploreTabData = self.model:GetCurExploreTabData(self.define.CurTabIndex)
  self.view:ShowExploreMapInfo(petExploreTabData, self.model:isMapNeedOk())
  self:ShowStartExploreInfo()
  self.view:RefreshList()
  standReportEvent("617", "MINI_MY_HOMELAND_EXPLORE", "-", "view")
  standReportEvent("617", "MINI_MY_HOMELAND_EXPLORE", "Close", "view")
end

function PetExploreCtrl:DoGuideTask()
  if not IsMyHomeMap() then
    return
  end
  if HomeLandGuideTaskCall("IsGuideTaskEnd") then
    return
  end
  local taskid = 11
  HomeLandGuideTaskCall("HideLightEffect", taskid)
  local task = HomeLandGuideTaskCall("getCurTaskInfo")
  if task and task:getTaskId() == taskid and task:isInExecution() then
    local ctrl = GetInst("UIManager"):GetCtrl("PetExplore")
    
    local function effectFunc1()
      HomeLandGuideTaskCall("HideLightEffect", taskid)
      if self.define.ExploreState ~= 0 or OtherHomeMapBanFun() then
        return
      end
      local parentName = "PetExploreContentSelectPetBtn"
      local effect = HomeLandGuideTaskCall("CreateLighgtEffect", parentName, parentName, function(effectObj)
        if effectObj then
          effectObj:Hide()
        end
        if ctrl then
          ctrl:PetBtn_OnClick(getglobal(parentName))
        end
      end, taskid)
      effect:SetSize(135, 135)
      self.taskEffect1 = effect
    end
    
    effectFunc1()
  end
end

function PetExploreCtrl:ShowCurAddPetInfo(selectPetData)
  self.model:SetSelectedPetData(selectPetData)
  self.view:UpdatePetData(selectPetData)
  self.model:ResetFoodData()
  self.view:RefreshFoodListView()
  self.view:ShowExploreMapInfo(self.model:GetCurExploreTabData(self.define.CurTabIndex), self.model:isMapNeedOk())
end

function PetExploreCtrl:UpdateExploreAddProps(data)
  self.model:SetExplorePropsData(data)
  self.view:UpdateExploreAddProps(data and data.item_id)
  self.view:ShowExploreMapInfo(self.model:GetCurExploreTabData(self.define.CurTabIndex), self.model:isMapNeedOk())
end

function PetExploreCtrl:MapBtn_OnClick()
  self:HieViewsWhenTouchContentMask(1)
  local isshow = self.view:GetMapInfo()
  if isshow then
    self.view:ShowMapInfo(false)
  else
    self.view:ShowMapInfo(true)
    self:ShowMapAwardInfo()
  end
end

function PetExploreCtrl:SkillTip_OnClick()
end

function PetExploreCtrl:CloseBtn_OnClick()
  self:HieViewsWhenTouchContentMask()
  self.view:DetachPetModelView()
  GetInst("UIManager"):Close(self.define.uiName)
  local data = self.model:GetIncomingParam()
  if data and data.enterUIName and data.enterUIName ~= "" then
    GetInst("UIManager"):Open(data.enterUIName)
  end
  standReportEvent("617", "MINI_MY_HOMELAND_EXPLORE", "Close", "click")
end

function PetExploreCtrl:PetBtn_OnClick(btnObj)
  if self.define.ExploreState ~= 0 or OtherHomeMapBanFun() then
    return
  end
  if self.view:getTabBtnDisableTip(self.define.CurTabIndex) then
    ShowGameTipsWithoutFilter(self.view:getTabBtnDisableTip(self.define.CurTabIndex))
    return
  end
  local btn = this or btnObj
  if not btn then
    if GetClientInfo():GetAppId() == 999 then
      ShowGameTips("btn is nil")
    end
    return
  end
  local id = btn:GetClientID()
  local index = id + 1
  self.define.CurPetIndex = index
  
  local function callback()
    GetInst("UIManager"):Open("PetSelect")
  end
  
  GetInst("HomeLandService"):ReqAllPetInfo(callback)
end

function PetExploreCtrl:StartExploreBtn_OnClick()
  if OtherHomeMapBanFun() then
    return
  end
  if self.view:getTabBtnDisableTip(self.define.CurTabIndex) then
    ShowGameTipsWithoutFilter(self.view:getTabBtnDisableTip(self.define.CurTabIndex))
    return
  end
  local petExploreTabData = self.model:GetCurExploreTabData(self.define.CurTabIndex)
  local explore_id = petExploreTabData.explore_id
  local pet_data = self.model:GetSelectedPetData()
  local pet_server_id
  if pet_data and next(pet_data) then
    pet_server_id = pet_data.pet_server_id
  else
    ShowGameTipsWithoutFilter(GetS(41676))
    return
  end
  self:HieViewsWhenTouchContentMask()
  local propsData = self.model:GetExplorePropsData()
  local explore_goods
  if propsData and propsData.goods_id then
    explore_goods = propsData.goods_id .. "_" .. self.define.ExplorePropsCount
  end
  local feed_goods_list
  local foodData = self.model:GetExploreFoodData()
  if 0 < #foodData then
    local food_data = self.model:GetBackPackFoodDataById(foodData[1].sid)
    feed_goods_list = food_data.goods_id .. "_" .. foodData[1].num
    local foodListStr = ""
    for i = 2, #foodData do
      food_data = self.model:GetBackPackFoodDataById(foodData[i].sid)
      foodListStr = food_data.goods_id .. "_" .. foodData[i].num
      feed_goods_list = string.format("%s,%s", feed_goods_list, foodListStr)
    end
  else
    ShowGameTipsWithoutFilter(GetS(41683))
    return
  end
  
  local function callback(data, pet_info)
    self:ResqPetExploreStartInfo(data, pet_info)
    RequestHomelandPetExploreInfo()
  end
  
  resetLogIdAndSceneId()
  GetInst("HomeLandService"):ReqPetExploreStartInfo(callback, self.define.CurTabIndex, explore_id, pet_server_id, explore_goods, feed_goods_list)
end

function PetExploreCtrl:HarvestBtn_OnClick()
  if OtherHomeMapBanFun() then
    return
  end
  local petExploreTabData = self.model:GetCurExploreTabData(self.define.CurTabIndex)
  local explore_id = petExploreTabData.explore_id
  
  local function ExploreEndcallback(awardData, pet_info, explore_list, exp, completely)
    self:ResqPetExploreEndInfo(awardData, pet_info, explore_list, {
      explore_id = explore_id,
      exp = exp,
      completely = completely
    })
    RequestHomelandPetExploreInfo()
  end
  
  resetLogIdAndSceneId()
  GetInst("HomeLandService"):ReqPetExploreEndInfo(explore_id, self.define.CurTabIndex, ExploreEndcallback)
end

function PetExploreCtrl:SelectFoodBtn_OnClick()
  if self.define.ExploreState ~= 0 or OtherHomeMapBanFun() then
    return
  end
  if self.view:getTabBtnDisableTip(self.define.CurTabIndex) then
    ShowGameTipsWithoutFilter(self.view:getTabBtnDisableTip(self.define.CurTabIndex))
    return
  end
  local petData = self.model:GetSelectedPetData()
  if petData and petData.like_explore_type and petData.pet_bear_load then
    local data = GetInst("HomeLandDataManager"):GetPetFoodDataList({
      petData.like_explore_type
    })
    if data then
      self.model:SetBackPackFoodData(data)
      local selectFoodData
      local isModify = false
      local index = this:GetClientID()
      if 0 < index then
        local selectedList = self.model:GetExploreFoodData()
        selectFoodData = selectedList[index]
        isModify = true
      end
      GetInst("UIManager"):Open("FoodSelect")
      GetInst("UIManager"):GetCtrl("FoodSelect"):ShowUI(petData.pet_bear_load, data, selectFoodData, isModify)
    else
      ShowGameTipsWithoutFilter(GetS(41647))
    end
  else
    ShowGameTipsWithoutFilter(GetS(41682))
  end
end

function PetExploreCtrl:RemoveFoodBtn_OnClick()
  local cell = this:GetParentFrame()
  local index = cell:GetClientID()
  self.model:RemoveExploreFoodDataByindex(index)
  self.view:RefreshFoodListView()
  self:UpdateFoodList(nil, true)
end

function PetExploreCtrl:TabBtn_OnClick()
  local id = this:GetClientID()
  local index = id + 1
  if index == self.define.CurTabIndex then
    return
  end
  self:ShowCurAddPetInfo(nil)
  self:UpdateExploreAddProps(nil)
  self.model:SetExploreFoodData(nil)
  local PetSelectCtrl = GetInst("UIManager"):GetCtrl("PetSelect")
  if PetSelectCtrl then
    PetSelectCtrl:ResetSelectIdx()
  end
  self:HieViewsWhenTouchContentMask()
  self.model:SetExplorePropsData()
  self.define.LastTabIndex = self.define.CurTabIndex
  self.define.CurTabIndex = index
  self.view:UpdateTabBtnState(this, index)
  self:ShowStartExploreInfo()
  local petExploreTabData = self.model:GetCurExploreTabData(self.define.CurTabIndex)
  self.view:ShowExploreMapInfo(petExploreTabData, self.model:isMapNeedOk())
  local isshow = self.view:GetMapInfo()
  if isshow then
    self:ShowMapAwardInfo()
  end
  standReportEvent("617", "MINI_MY_HOMELAND_EXPLORE", self.define.reportTabName[index], "click", {
    standby1 = (self.view:getTabBtnDisableTip(self.define.CurTabIndex) == nil and {"1"} or {"0"})[1]
  })
end

function PetExploreCtrl:AddPropsBtn_OnClick()
  if self.define.ExploreState ~= 0 or OtherHomeMapBanFun() then
    return
  end
  if self.view:getTabBtnDisableTip(self.define.CurTabIndex) then
    ShowGameTipsWithoutFilter(self.view:getTabBtnDisableTip(self.define.CurTabIndex))
    return
  end
  local petData = self.model:GetSelectedPetData()
  if petData and petData.like_explore_type and petData.pet_bear_load then
  else
    ShowGameTipsWithoutFilter(GetS(41682))
    return
  end
  local data = GetInst("PetPlayDataManager"):GetExploreProp()
  if data then
    GetInst("PetPlayDataManager"):SetMaterialsType(2)
    GetInst("UIManager"):Open("PetMaterials")
  else
    ShowGameTipsWithoutFilter(GetS(41646))
  end
end

function PetExploreCtrl:TableCellAtIndex(index)
  local data = self.model:GetExploreTabData()
  local exploreMapData = GetInst("HomeLandDataManager"):GetAllExploreMapData()
  return self.view:TableCellAtIndex(data, exploreMapData, index)
end

function PetExploreCtrl:NumberOfCellsInTableView()
  local count = self.model:GetExploreTabCount()
  return self.view:NumberOfCellsInTableView(count)
end

function PetExploreCtrl:TableCellSizeForIndex(index)
  return self.view:TableCellSizeForIndex(index)
end

function PetExploreCtrl:TableCellWillRecycle(cell)
  if cell then
    cell:Hide()
  end
end

function PetExploreCtrl:FoodTableCellAtIndex(index)
  local data = self.model:GetExploreFoodData()
  return self.view:FoodTableCellAtIndex(data, index)
end

function PetExploreCtrl:FoodNumberOfCellsInTableView()
  local foodData = self.model:GetExploreFoodData()
  if self.define.ExploreState == 0 then
    return #foodData + 1
  else
    return #foodData
  end
end

function PetExploreCtrl:FoodTableCellSizeForIndex(index)
  return 90 * index, 20, 78, 78
end

function PetExploreCtrl:UpdateFoodList(data, ignoreAddData)
  if not ignoreAddData then
    self.model:AddExploreFoodData(data)
  end
  local weight, energy = 0, 0
  weight = self.model:GetSelectedFoodTotalWeight()
  energy = self.model:GetSelectedFoodTotalEnergy()
  local petData = self.model:GetSelectedPetData()
  if petData and petData.pet_stamina then
    energy = energy * (1 + (petData.pet_stamina - 100) / (petData.pet_stamina + 100) * 0.5)
  end
  local progress = ""
  local petExploreTabData = self.model:GetCurExploreTabData(self.define.CurTabIndex)
  progress = math.floor(energy / petExploreTabData.milepostDistance[5] * 100)
  self.view:RefreshFoodListView(progress)
end

function PetExploreCtrl:ShowStartExploreInfo()
  self.view:ResetMilePointAward()
  local petExploreTabData = self.model:GetCurExploreTabData(self.define.CurTabIndex)
  local data = GetInst("HomeLandDataManager"):GetExploreMapDataByExploreid(petExploreTabData.explore_id)
  local ispass = self:CheckExploreMapIsPass(petExploreTabData.explore_id)
  self.view:ShowPassMapTips(ispass)
  if data and next(data) then
    self.view:ShowExploreBtn(1)
    local petData
    if IsMyHomeMap() then
      petData = GetInst("HomeLandDataManager"):FindPetByServerID(data.pet_server_id)
    else
      petData = GetInst("HomeLandDataManager"):GetFriendPetDataByServerID(data.pet_server_id)
    end
    self.view:UpdatePetData(petData)
    if data.explore_goods and next(data.explore_goods) then
      self.view:UpdateExploreAddProps(data.explore_goods.id)
    else
      self.view:UpdateExploreAddProps()
    end
    self.model:ResetFoodData()
    self.model:SetExploreFoodData(data.feed_goods_list)
    self.view:RefreshFoodListView()
    GetInst("HomeLandDataManager"):SetExploreMilePosatReachData(data.mile_event_list)
    self.model:SetCurMapMilePostAwardData(data.mile_event_list)
    local petExploreTabData = self.model:GetCurExploreTabData(self.define.CurTabIndex)
    local totalDistance = petExploreTabData.milepostDistance[5] or 0
    self.view:ShowProgressInfo(totalDistance, data)
    self.exploreTime = data.total_explore_time
    self.exploreStartTime = data.explore_time or 0
    self.exploreDistance = data.total_distance
  else
    self.exploreTime = 0
    self.exploreDistance = 0
    self.define.milePosReach = {
      false,
      false,
      false,
      false,
      false
    }
    self.view:ShowExploreBtn(0)
    GetInst("HomeLandDataManager"):SetExploreMilePosatReachData()
    self.view:UpdatePetData()
    self.view:UpdateExploreAddProps()
    self.view:HideProgressInfo()
    self.view:DetachPetModelView()
    self.model:ResetFoodData()
    self.view:RefreshFoodListView()
    self.view:ResetMilePointAward()
  end
end

function PetExploreCtrl:ExploreAwardTableCellAtIndex(index)
  local data = self.model:GetExploreAwardData()
  return self.view:ExploreAwardTableCellAtIndex(data, index)
end

function PetExploreCtrl:ExploreAwardNumberOfCellsInTableView()
  local count = self.define.AwardInfoCount
  return count
end

function PetExploreCtrl:ExploreAwardTableCellSizeForIndex()
  return self.view:ExploreAwardTableCellSizeForIndex()
end

function PetExploreCtrl:ExploreAwardTableCellWillRecycle(cell)
  if cell then
    cell:Hide()
  end
end

function PetExploreCtrl:ShowMapAwardInfo()
  local curMapConfigData = self.model:GetCurExploreTabData(self.define.CurTabIndex)
  local awardidTab = self:RemoveSameVal(curMapConfigData.milepostAwardID)
  local awardTab = {}
  for i = 1, #awardidTab do
    local awardid = curMapConfigData.milepostAwardID[i]
    local homePackCount = DefMgr:getHomePackDef(awardid)
    for i = 1, homePackCount do
      local awardPackDef = DefMgr:getHomePackAwardDefByIndex(tonumber(awardid), i)
      if awardPackDef then
        for j = 1, 20 do
          if awardPackDef.Item_ID[j - 1] > 0 then
            local itemid = awardPackDef.Item_ID[j - 1]
            table.insert(awardTab, itemid)
          end
        end
      end
    end
  end
  if awardTab and next(awardTab) then
    local newawardTab = self:RemoveSameVal(awardTab)
    self.define.AwardInfoCount = #newawardTab
    self.model:SetExploreAwardData(newawardTab)
  else
    self.define.AwardInfoCount = 0
    self.model:SetExploreAwardData()
  end
  self.view:RefreshExploreAwardList()
end

function PetExploreCtrl:HieViewsWhenTouchContentMask(ignoreIndx)
  if ignoreIndx ~= 2 then
    self.view:HideMilePostTips()
    self.view:HideMilePostAwardTips()
  end
  if ignoreIndx ~= 1 then
    self.view:ShowMapInfo(false)
  end
end

function PetExploreCtrl:Content_OnClick()
  self:HieViewsWhenTouchContentMask()
  self.define.milePostTipsIndex = 0
end

function PetExploreCtrl:MilePointBtn_OnClick()
  self:HieViewsWhenTouchContentMask(2)
  local id = this:GetClientID()
  if id == self.define.milePostTipsIndex then
    self.view:HideMilePostAwardTips()
    self.view:HideMilePostTips()
    self.define.milePostTipsIndex = 0
  else
    self.define.milePostTipsIndex = id
    if self.define.milePosReach[id] then
      local reachData = GetInst("HomeLandDataManager"):GetExploreMilePostReachData()
      if reachData then
        if reachData[id] then
          self.view:HideMilePostTips()
          self.view:ShowMilePostAwardTips(id)
        else
          local content = GetS(41641)
          local title = GetS(41640)
          self.view:HideMilePostAwardTips()
          self.view:ShowMilePostTips(title, content, id)
        end
      end
    else
      local data = self.model:GetCurExploreTabData(self.define.CurTabIndex)
      if data and next(data) then
        local content = GetS(41698, data.milepostPower[id])
        local title = GetS(41697)
        if id == self.define.ExplorePointCount then
          title = GetS(41632)
          content = GetS(41633) .. "\n" .. content
        end
        self.view:ShowMilePostTips(title, content, id)
        self.view:HideMilePostAwardTips()
      end
      self.view:HideMilePostAwardTips(id)
    end
  end
end

function PetExploreCtrl:RemoveSameVal(tab)
  local newTab = {}
  for k, v in pairs(tab) do
    newTab[v] = 0
  end
  local result = {}
  for k, v in pairs(newTab) do
    table.insert(result, k)
  end
  table.sort(result)
  return result
end

function PetExploreCtrl:ExploreRichAwardTableCellAtIndex(index)
  local allAwarddata = self.model:GetCurMapMilePostAwardData()
  local pointAward = allAwarddata[self.define.milePostTipsIndex]
  return self.view:ExploreRichAwardTableCellAtIndex(pointAward, index)
end

function PetExploreCtrl:ExploreRichAwardNumberOfCellsInTableView()
  local allAwarddata = self.model:GetCurMapMilePostAwardData()
  local pointAward = allAwarddata[self.define.milePostTipsIndex]
  local count = #pointAward or 0
  return count
end

function PetExploreCtrl:ExploreRichAwardTableCellSizeForIndex()
  return 0, 0, 290, 48
end

function PetExploreCtrl:ExploreRichAwardTableCellWillRecycle(cell)
  if cell then
    cell:Hide()
  end
end

function PetExploreCtrl:CallBackBtn_OnClick()
  if OtherHomeMapBanFun() then
    return
  end
  MessageBox(5, GetS(41673), function(btn)
    if btn == "left" then
      local petExploreTabData = self.model:GetCurExploreTabData(self.define.CurTabIndex)
      local explore_id = petExploreTabData.explore_id
      
      local function ExploreEndcallback(awwardData, pet_info, explore_list, exp, completely)
        self:ResqPetExploreEndInfo(awwardData, pet_info, explore_list, {
          explore_id = explore_id,
          exp = exp,
          completely = completely
        })
        RequestHomelandPetExploreInfo()
      end
      
      resetLogIdAndSceneId()
      GetInst("HomeLandService"):ReqPetExploreEndInfo(explore_id, self.define.CurTabIndex, ExploreEndcallback)
    end
  end)
  getglobal("MessageBoxFrameLeftBtnName"):SetText(GetS(41671))
  getglobal("MessageBoxFrameRightBtnName"):SetText(GetS(970))
end

function PetExploreCtrl:CheckJourneyBtn_OnClick()
  local pointAward, reachPointData = self.model:GetReveiewPointAwardData()
  local petExploreTabData = self.model:GetCurExploreTabData(self.define.CurTabIndex)
  GetInst("PetPlayDataManager"):SetReviewData({
    explore_id = petExploreTabData.explore_id,
    mapnameId = petExploreTabData.mapNameID,
    startTime = self.exploreStartTime or 0,
    isPass = false,
    isCheckJourney = true,
    exp = 0,
    completely = 0,
    awardInfoList = pointAward
  })
  GetInst("HomeLandDataManager"):SetPetExploreAwardData(pointAward)
  GetInst("UIManager"):Open("PetAward")
end

function PetExploreCtrl:CheckExploreMapIsPass(explore_id)
  local isPassExploreMap = false
  local passData = GetInst("HomeLandDataManager"):GetAllExploreMapPastState()
  for k, v in pairs(passData) do
    if v.explore_id == explore_id then
      isPassExploreMap = true
      break
    end
  end
  return isPassExploreMap
end

function PetExploreCtrl:RemovePropBtn_OnClick()
  self:UpdateExploreAddProps(nil)
end

function PetExploreCtrl:CheckCanAddStartBtnEffect()
  local taskid11 = 11
  local ctrl = GetInst("UIManager"):GetCtrl("PetExplore")
  if HomeLandGuideTaskCall("IsDoingGuidTask", taskid11) then
    local foodData = self.model:GetExploreFoodData()
    local parentName = "PetExploreContentExploreBtn"
    HomeLandGuideTaskCall("HideLightEffect", nil, parentName)
    if foodData and 0 < #foodData then
      local effect = HomeLandGuideTaskCall("CreateLighgtEffect", parentName, parentName, function()
        HomeLandGuideTaskCall("HideLightEffect", nil, parentName)
        ctrl:StartExploreBtn_OnClick()
      end, taskid11)
      effect:SetSize(260, 110)
    end
  end
end

function PetExploreCtrl:CheckCanAddFoodBtnEffect()
  local taskid = 11
  if HomeLandGuideTaskCall("IsDoingGuidTask", taskid) then
    local ctrl = GetInst("UIManager"):GetCtrl("PetExplore")
    
    local function effectFunc2(taskid)
      local parentName = "PetExploreContentFoodListViewItem1"
      HomeLandGuideTaskCall("HideLightEffect", nil, parentName)
      local effect = HomeLandGuideTaskCall("CreateLighgtEffect", parentName, parentName, function()
        HomeLandGuideTaskCall("HideLightEffect", nil, parentName)
        ctrl:SelectFoodBtn_OnClick()
      end, taskid)
      effect:SetSize(100, 100)
    end
    
    local petExploreTabData = self.model:GetCurExploreTabData(self.define.CurTabIndex)
    local explore_id = petExploreTabData.explore_id
    local pet_data = self.model:GetSelectedPetData()
    if pet_data and next(pet_data) then
      effectFunc2(taskid)
    end
  end
end
