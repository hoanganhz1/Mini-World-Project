local mnw = _G.mnw_my_global
local PetExploreView = Class("PetExploreView", ClassList.UIBaseView)

function PetExploreView:Create(param)
  return ClassList.PetExploreView.new(param)
end

function PetExploreView:Init()
  self.tabBtnDisableTip = {}
  self.tabBtnUnloackStr = {}
  self.title = getglobal("PetExploreTitleFrameTitle")
  self.listview = getglobal("PetExploreListView")
  self.listWidth = self.listview:GetRealWidth2()
  self.listHeight = self.listview:GetRealHeight2()
  self.foodListView = getglobal("PetExploreContentFoodListView")
  self.foodListViewPlane = self:GetChild("Plane", self.foodListView)
  self.awardlistview = getglobal("PetExploreContentMapInfoListView")
  self.awardlistWidth = self.awardlistview:GetRealWidth2()
  self.awardlistHeight = self.awardlistview:GetRealHeight2()
  self:InitExploreInfo()
  self.mileAwardlistview = getglobal("PetExploreContentJourneyAwardDescAwardList")
  self.mileAwardlistWidth = self.mileAwardlistview:GetRealWidth2()
  self.mileAwardlistHeight = self.mileAwardlistview:GetRealHeight2()
end

function PetExploreView:Refresh()
  local friendProfile = GetInst("HomeLandDataManager"):GetCurVisiteHomeMapUinProfile()
  self:SetTitle(self.define.Title)
  if friendProfile then
    local RoleInfo = friendProfile.RoleInfo
    if RoleInfo and RoleInfo.NickName then
      self:SetTitle(GetS(42003, RoleInfo.NickName, self.define.Title))
    end
  end
end

function PetExploreView:InitExploreInfo()
  self.mapInfo = getglobal("PetExploreContentMapInfo")
  self.mapName = getglobal("PetExploreContentName")
  self.exploreDistance = getglobal("PetExploreContentDistanceName")
  self.exploreMap = getglobal("PetExploreContentExploreBg")
  self.exploreBtn = getglobal("PetExploreContentExploreBtn")
  self.exploreBtnUnlockText = getglobal("PetExploreContentExploreBtnUnlockText")
  self.exploreBtnName = getglobal("PetExploreContentExploreBtnName")
  self.explorePointArrivalTab = {}
  self.explorePointTab = {}
  self.explorePointFinishTab = {}
  for i = 1, self.define.ExplorePointCount do
    local point1 = getglobal("PetExploreContentJourneyPoint" .. i)
    local point2 = getglobal("PetExploreContentJourneyPoint" .. i .. "Tick")
    local point3 = getglobal("PetExploreContentJourneyPoint" .. i .. "FinishPoint")
    point3:Hide()
    table.insert(self.explorePointTab, point1)
    table.insert(self.explorePointArrivalTab, point2)
    table.insert(self.explorePointFinishTab, point3)
  end
  self.petModelView = getglobal("PetExploreContentPetModel")
  self.exploreProgress = getglobal("PetExploreContentJourneyJourneyProgress")
  self.exploreProgressArrow = getglobal("PetExploreContentJourneyJourneyProgressArrow")
  self.exploreTime = getglobal("PetExploreContentCallBackInfoTime")
  self.skillImg = getglobal("PetExploreContentSkillImg")
  self.skillTip = getglobal("PetExploreContentSkillTip")
  self.skillTip:SetText("#L" .. GetS(41681), 224, 220, 202)
  self.skillTip:SetText("#L" .. GetS(41681), 224, 220, 202)
  self.skillTip:SetText("#L" .. GetS(41681), 224, 220, 202)
  self.skillText = getglobal("PetExploreContentSkillName")
  self.skillText:Show()
  self.exploreProgressArrow:Hide()
  self.petModelView:SetPoint("bottom", "PetExploreContentExploreBg", "top", 0, 270)
  self.exploreProgress:SetValue(0)
  self.AddPropsBtn = getglobal("PetExploreContentSelectPropsBtn")
  self.AddPropsIcon = self:GetChild("Icon", self.AddPropsBtn)
  self.AddPropsAddIcon = self:GetChild("AddIcon", self.AddPropsBtn)
  self.RemovePropsBtn = self:GetChild("RemovePropBtn", self.AddPropsBtn)
  self.SelectPetBtn = getglobal("PetExploreContentSelectPetBtn")
  self.milePostTips = getglobal("PetExploreContentJourneyChallengeDesc")
  self.milePostTipsContent = getglobal("PetExploreContentJourneyChallengeDescDesc")
  self.milePostTipsTitle = getglobal("PetExploreContentJourneyChallengeDescName")
  self.milePostTipsArrow = getglobal("PetExploreContentJourneyChallengeDescArrow")
  self.milePostTipsBkg = getglobal("PetExploreContentJourneyChallengeDescBkg")
  self.milePostTipsContentBkg = getglobal("PetExploreContentJourneyChallengeDescContentBkg")
  self.exploreTips = getglobal("PetExploreContentTipsName")
  self.exploreTips:SetText("#L#cffffff" .. GetS(41663))
  self.SelectFoodTip = getglobal("PetExploreContentSelectFoodTip")
  getglobal("PetExploreContentCallBackInfoCheckJourney"):SetText("#L#c333737" .. GetS(41645))
  self.callBackFrame = getglobal("PetExploreContentCallBackInfo")
  self.callBackBtn = getglobal("PetExploreContentCallBackInfoCallBackBtn")
  self.harvestBtn = getglobal("PetExploreContentHarvestBtn")
  self.exploreNotStartTipsBg = getglobal("PetExploreContentProgressTipBg")
  self.exploreNotStartTips = getglobal("PetExploreContentProgressTip")
  self.milePostAwardTips = getglobal("PetExploreContentJourneyAwardDesc")
  self.milePostAwardArrow = getglobal("PetExploreContentJourneyAwardDescArrow")
end

function PetExploreView:SetTitle(text)
  self.title:SetText(text)
end

function PetExploreView:UpdateTabBtnState(cell, index)
  local lastcell = self.listview:cellAtIndex(self.define.LastTabIndex - 1)
  if lastcell and self.define.LastTabIndex ~= self.define.CurTabIndex then
    local check = self:GetChild("CheckBkg", lastcell)
    check:Hide()
  end
  if cell then
    local check = self:GetChild("CheckBkg", cell)
    if index == self.define.CurTabIndex then
      check:Show()
    else
      check:Hide()
    end
  end
end

function PetExploreView:ResetCellData(cell, data, exploreMapData, index)
  self:UpdateMapState(cell, data, exploreMapData, index)
  self:UpdateTabBtnState(cell, index)
  standReportEvent("617", "MINI_MY_HOMELAND_EXPLORE", self.define.reportTabName[index], "view")
end

function PetExploreView:TableCellAtIndex(data, exploreMapData, index)
  local templateName = "PetExploreTabBtnTemplate"
  local tableViewName = "PetExploreListView"
  local typeName = "Button"
  local cell, uiidx = self.listview:dequeueCell(0, templateName)
  if not cell then
    local itemName = table.concat({
      tableViewName,
      "Item",
      uiidx
    })
    cell = UIFrameMgr:CreateFrameByTemplate(typeName, itemName, templateName, tableViewName)
  end
  cell:Show()
  local t_index = index + 1
  self:ResetCellData(cell, data[t_index], exploreMapData, t_index)
  return cell
end

function PetExploreView:NumberOfCellsInTableView(count)
  return count
end

function PetExploreView:TableCellSizeForIndex(index)
  return 8, 8, 177, 74
end

function PetExploreView:RefreshList()
  self.listview:initData(self.listWidth, self.listHeight, 1, 1, false)
end

function PetExploreView:UpdateExploreAddProps(item_id)
  if item_id and 0 < item_id then
    self.AddPropsAddIcon:Hide()
    if self.define.ExploreState ~= 0 then
      self.RemovePropsBtn:Hide()
    else
      self.RemovePropsBtn:Show()
    end
    self.AddPropsIcon:Show()
    SetItemIcon(self.AddPropsIcon, item_id)
  else
    if self.define.ExploreState ~= 0 then
      self.AddPropsAddIcon:Hide()
    else
      self.AddPropsAddIcon:Show()
    end
    self.RemovePropsBtn:Hide()
    self.AddPropsIcon:Hide()
  end
end

function PetExploreView:RefreshFoodListView(progress)
  if progress and 0 < progress then
    self.SelectFoodTip:SetText(GetS(41675, progress))
  else
    self.SelectFoodTip:SetText(GetS(41668))
  end
  if self.define.ExploreState == 0 then
    self.SelectFoodTip:Show()
  else
    self.SelectFoodTip:Hide()
  end
  self.foodListViewPlane:SetWidth(300)
  self.foodListView:initData(300, 120, 1, 10, true)
  self.foodListViewPlane:SetPoint("topleft", self.foodListView:GetName(), "topleft", 0, 0)
end

function PetExploreView:FoodTableCellAtIndex(data, index)
  if self.define.ExploreState ~= 0 then
    index = index + 1
  end
  local templateName = "FoodBtnTemplate"
  local tableViewName = "PetExploreContentFoodListView"
  local cell, uiidx = self.foodListView:dequeueCell(0, templateName)
  if not cell then
    local itemName = tableViewName .. "Item" .. uiidx
    cell = UIFrameMgr:CreateFrameByTemplate("Frame", itemName, templateName, tableViewName)
  end
  cell:Show()
  cell:SetClientID(index)
  local width = self.foodListViewPlane:GetWidth()
  self.foodListViewPlane:SetWidth(width + 90)
  self:ResetFoodCell(cell, data[index])
  return cell
end

function PetExploreView:ResetFoodCell(cell, data)
  local icon = self:GetChild("Icon", cell)
  local score = self:GetChild("Score", cell)
  local addIcon = self:GetChild("AddIcon", cell)
  local removeFoodBtn = self:GetChild("RemoveFoodBtn", cell)
  if data then
    local itemDef = ItemDefCsv:get(data.id or data.item_id)
    icon:SetTexture("items/" .. itemDef.Icon .. ".png")
    score:SetText(data.num)
    icon:Show()
    score:Show()
    if self.define.ExploreState ~= 0 then
      removeFoodBtn:Hide()
    else
      removeFoodBtn:Show()
    end
    addIcon:Hide()
  else
    icon:Hide()
    score:Hide()
    removeFoodBtn:Hide()
    addIcon:Show()
  end
end

function PetExploreView:UpdatePetData(data)
  local cell = self.SelectPetBtn
  local icon = self:GetChild("Icon", cell)
  local score = self:GetChild("Score", cell)
  local name = self:GetChild("Name", cell)
  local scoreBg = self:GetChild("TitleBkg", cell)
  local addIcon = self:GetChild("AddIcon", cell)
  if data and next(data) then
    icon:Show()
    score:Show()
    scoreBg:Show()
    addIcon:Hide()
    name:Show()
    local petDef = DefMgr:getPetDef(data.pet_id, data.pet_state, data.pet_quality)
    local monsterDef = MonsterCsv:get(petDef.MonsterID)
    if petDef and monsterDef then
      score:SetText(table.concat({
        GetS(41650),
        data.pet_power
      }))
      local path = split(petDef.HeadIcon, ".")
      if path and 0 < #path and path[1] and path[2] then
        icon:SetTexture("ui/" .. path[1] .. "/" .. path[2] .. ".png")
      end
      name:SetText(data.examine_state and data.pet_name or monsterDef.Name)
    else
      name:Hide()
    end
  else
    icon:Hide()
    score:Hide()
    scoreBg:Hide()
    addIcon:Show()
    name:SetText(GetS(41643))
  end
end

function PetExploreView:ShowExploreBtn(state)
  self.define.ExploreState = state
  self.callBackBtn:SetGray(false)
  self.harvestBtn:SetGray(false)
  self.exploreBtn:SetGray(false)
  local curShowBtn
  if state == 0 then
    curShowBtn = self.exploreBtn
    self.exploreBtn:Show()
    self.callBackFrame:Hide()
    self.harvestBtn:Hide()
  elseif state == 1 then
    curShowBtn = self.callBackBtn
    self.harvestBtn:Hide()
    self.exploreBtn:Hide()
    self.callBackFrame:Show()
  elseif state == 2 then
    curShowBtn = self.harvestBtn
    self.exploreBtn:Hide()
    self.callBackFrame:Hide()
    self.harvestBtn:Show()
  end
  local isGray = self:getTabBtnDisableTip(self.define.CurTabIndex) ~= nil
  if isGray then
    self.exploreBtnUnlockText:Show()
  else
    self.exploreBtnUnlockText:Hide()
  end
  self.exploreBtnName:SetPoint("center", self.exploreBtn:GetName(), "center", 0, isGray and -10 or 0)
  self.exploreBtnUnlockText:SetPoint("top", self.exploreBtn:GetName(), "bottom", 0, isGray and -35 or 0)
  self.exploreBtnUnlockText:SetText(self.tabBtnUnloackStr[self.define.CurTabIndex] or "")
  self.exploreBtn:SetGray(isGray)
  if curShowBtn and not IsMyHomeMap() then
    curShowBtn:SetGray(true)
  end
end

function PetExploreView:ShowPetModel(pet_server_id)
  local petData
  if IsMyHomeMap() then
    petData = GetInst("HomeLandDataManager"):FindPetByServerID(pet_server_id)
  else
    petData = GetInst("HomeLandDataManager"):GetFriendPetDataByServerID(pet_server_id)
  end
  if petData and next(petData) then
    local petDef = DefMgr:getPetDef(petData.pet_id, petData.pet_state, petData.pet_quality)
    if petDef then
      local monsterDef = MonsterCsv:get(petDef.MonsterID)
      if monsterDef then
        local actor = self.petModelView:getActorBody()
        actor = tolua.cast(actor, "ActorBody")
        if actor then
          if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
            self.petModelView:detachActorBody(actor)
          else
            actor:detachUIModelView(self.petModelView)
          end
          actor = nil
        end
        actor = UIActorBodyManager:getMonsterBody(monsterDef.ID)
        if actor then
          if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
            self.petModelView:attachActorBody(actor)
          else
            actor:attachUIModelView(self.petModelView)
          end
          self.petModelView:setRotateAngle(0)
        end
      end
    end
  end
end

function PetExploreView:ShowProgressInfo(totalDistance, data)
  local realityDistance = data.total_distance
  if totalDistance < realityDistance then
    realityDistance = totalDistance
  end
  local realityTime = data.total_explore_time
  local totalTime = 0 < realityDistance and math.ceil(totalDistance * realityTime / realityDistance) or 1
  local startTime = data.explore_time
  local endTime = startTime + realityTime
  local speed = totalTime ~= 0 and totalDistance / totalTime or 1
  local refreshTime = 1
  local day = 0
  local HOUR24 = 86400
  local HOUR8 = 28800
  self.define.milePosReach = {
    false,
    false,
    false,
    false,
    false
  }
  self.exploreTime:SetText("")
  self:ShowPetModel(data.pet_server_id)
  if self.exploreProgressThread then
    threadpool:kick(self.exploreProgressThread)
    self.exploreProgressThread = nil
  end
  if not self.exploreProgressThread then
    local function func()
      local curTime = AccountManager:getSvrTime()
      
      local costTime = curTime - startTime
      local leftTime = endTime - curTime
      if leftTime <= 0 then
        self.exploreProgressArrow:Show()
        self:ShowExploreBtn(2)
        local lastval = realityDistance / totalDistance
        self:ShowProgressPos(math.ceil(840 * lastval), lastval)
        self:ShowExploreMapMilePointState(math.ceil(840 * lastval))
        GetInst("PetPlayDataManager"):SetExploreTimeAndDistance(data.total_explore_time, data.total_distance)
        self:RefreshList()
        if self.exploreProgressThread then
          threadpool:kick(self.exploreProgressThread)
          self.exploreProgressThread = nil
        end
        return
      end
      if leftTime > HOUR24 then
        day = math.floor(leftTime / HOUR24)
      end
      leftTime = leftTime - day * HOUR24
      leftTime = leftTime - HOUR8
      if leftTime < 0 then
        leftTime = leftTime + HOUR24
      end
      local formatTime = os.date("%H:%M:%S", leftTime)
      self.exploreTime:SetText(formatTime)
      local curDistance = speed * costTime
      local val = totalDistance ~= 0 and curDistance / totalDistance or 0
      self.exploreProgressArrow:Show()
      local curPointPos = math.ceil(840 * val)
      self:ShowProgressPos(curPointPos, val)
      GetInst("PetPlayDataManager"):SetExploreTimeAndDistance(costTime, math.ceil(curDistance))
      self:ShowExploreMapMilePointState(curPointPos)
    end
    
    self.exploreProgressThread = threadpool:timer(realityTime + 100, refreshTime, func, nil)
  end
end

function PetExploreView:ShowProgressPos(curPointPos, val)
  local offfsetX = curPointPos - 16
  if offfsetX < 0 then
    offfsetX = 0
  elseif 790 < offfsetX then
    offfsetX = 790
  end
  self.exploreProgressArrow:SetPoint("bottomleft", self.exploreProgress:GetName(), "bottomleft", offfsetX, -18)
  self.petModelView:SetPoint("bottom", self.exploreProgressArrow:GetName(), "top", 0, 5)
  self.exploreProgress:SetValue(val)
end

function PetExploreView:DetachPetModelView()
  local actor = self.petModelView:getActorBody()
  actor = tolua.cast(actor, "ActorBody")
  if actor then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      self.petModelView:detachActorBody(actor)
    else
      actor:detachUIModelView(self.petModelView)
    end
    actor = nil
  end
end

function PetExploreView:HideProgressInfo()
  if self.exploreProgressThread then
    threadpool:kick(self.exploreProgressThread)
    self.exploreProgressThread = nil
  end
  self.exploreProgress:SetValue(0)
  self.exploreProgressArrow:Hide()
end

function PetExploreView:ShowMapInfo(isshow)
  if isshow then
    self.mapInfo:Show()
  else
    self.mapInfo:Hide()
  end
end

function PetExploreView:GetMapInfo()
  return self.mapInfo:IsShown()
end

function PetExploreView:ShowExploreMapInfo(petExploreTabData, isMapNeedOk)
  local mapPath = split(petExploreTabData.mapTexture, ".")
  if 0 < #mapPath and mapPath[1] and mapPath[2] then
    self.exploreMap:SetTexture("ui/" .. mapPath[1] .. "/" .. mapPath[2] .. ".png")
  end
  self.exploreDistance:SetText(GetS(41662, petExploreTabData.milepostDistance[5]))
  self.mapName:SetText(GetS(petExploreTabData.mapNameID))
  local petSkillsDef = DefMgr:getPetSkillsDef(petExploreTabData.specialSkill)
  self.skillText:SetText(GetS(petSkillsDef and petSkillsDef.SkillName or 58))
  self:UpdateSkillImg(isMapNeedOk and self.tabBtnDisableTip[self.define.CurTabIndex] == nil)
  local ratio = 0
  self.define.milePos = {}
  self.define.milePostPosX = {}
  self.define.milePostAwardPosX = {}
  for i = 1, self.define.ExplorePointCount do
    if 0 < petExploreTabData.milepostDistance[5] then
      ratio = petExploreTabData.milepostDistance[i] / petExploreTabData.milepostDistance[5]
    end
    local pointPos = math.ceil(840 * ratio) - 20
    if self.define.ExplorePointCount == i then
      pointPos = pointPos - 15
    end
    self.explorePointTab[i]:SetPoint("left", "PetExploreContentJourneyJourneyProgress", "left", pointPos, 0)
    local posX = pointPos - 35
    local awardPosX = 840 * ratio
    table.insert(self.define.milePostPosX, posX)
    table.insert(self.define.milePostAwardPosX, awardPosX)
    table.insert(self.define.milePos, math.ceil(840 * ratio))
  end
end

function PetExploreView:ExploreAwardTableCellAtIndex(data, index)
  local templateName = "PetExploreMapAwardItemTemplate"
  local tableViewName = "PetExploreContentMapInfoListView"
  local typeName = "Frame"
  local cell, uiidx = self.awardlistview:dequeueCell(0, templateName)
  if not cell then
    local itemName = table.concat({
      tableViewName,
      "Item",
      uiidx
    })
    cell = UIFrameMgr:CreateFrameByTemplate(typeName, itemName, templateName, tableViewName)
  end
  cell:Show()
  local t_index = index + 1
  self:UpdateAwardInfoData(cell, data[t_index], t_index)
  return cell
end

function PetExploreView:ExploreAwardTableCellSizeForIndex()
  return 0, 2, 256, 48
end

function PetExploreView:RefreshExploreAwardList()
  self.awardlistview:initData(self.awardlistWidth, self.awardlistHeight, 1, 1, false)
end

function PetExploreView:UpdateAwardInfoData(cell, data, index)
  local itemBg = self:GetChild("Bkg", cell)
  local itemIcon = self:GetChild("ItemIcon", cell)
  local itemID = self:GetChild("ItemID", cell)
  local itemDef = ItemDefCsv:get(data)
  if itemDef then
    if index % 2 == 0 then
      itemBg:Show()
    else
      itemBg:Hide()
    end
    SetItemIcon(itemIcon, data)
    itemID:SetText(itemDef.Name)
  end
end

function PetExploreView:getTabBtnDisableTip(idx)
  return self.tabBtnDisableTip[idx]
end

function PetExploreView:setTabBtnDisableTip(idx, tip)
  self.tabBtnDisableTip[idx] = tip
end

function PetExploreView:UpdateMapState(cell, data, exploreMapData, index)
  if cell and data then
    self.tabBtnDisableTip[index] = nil
    local cellstate = self:GetChild("State", cell)
    local cellName = self:GetChild("Name", cell)
    local cellstateBg = self:GetChild("StateBg", cell)
    local cellunlockBg = self:GetChild("UnlockBg", cell)
    local cellunlockText = self:GetChild("UnlockText", cell)
    cellstateBg:Hide()
    cellstate:Hide()
    cellunlockBg:Hide()
    cellunlockText:Hide()
    cellName:SetText(GetS(data.mapNameID))
    cellName:SetPoint("center", cell:GetName(), "center", 0, 4)
    local isExploreEnd = false
    local isExploreStart = false
    local isReachHomelv = false
    local isUnlockMap = false
    for k, v in pairs(exploreMapData) do
      if v.explore_id == data.explore_id then
        isExploreStart = true
        break
      end
    end
    local myLevel
    if IsMyHomeMap() then
      myLevel = GetInst("HomeLandDataManager"):GetMasterHomeLevel()
    else
      myLevel = GetInst("HomeLandDataManager"):GetFriendHomeLevel()
    end
    if myLevel >= data.homeLV then
      isReachHomelv = true
      local passData = GetInst("HomeLandDataManager"):GetAllExploreMapPastState()
      if data.unlock_explore_id ~= 0 then
        for k, v in pairs(passData) do
          if v.explore_id == data.unlock_explore_id then
            isUnlockMap = true
            break
          end
        end
      else
        isUnlockMap = true
      end
    end
    if isReachHomelv then
      if isUnlockMap then
        cellstateBg:Hide()
        cellstate:Hide()
        if isExploreStart then
          cellstateBg:Show()
          cellstate:Show()
          cellstateBg:SetTexUV(self.define.ExploreMapState[1].uvName)
          cellstate:SetText(self.define.ExploreMapState[1].name)
        end
        local curExploreData = GetInst("HomeLandDataManager"):GetExploreMapDataByExploreid(data.explore_id)
        if curExploreData then
          local curTime = AccountManager:getSvrTime()
          local leftTime = curExploreData.explore_time + curExploreData.total_explore_time - curTime
          if leftTime <= 0 then
            isExploreEnd = true
          end
        end
        if isExploreEnd then
          cellstateBg:Show()
          cellstate:Show()
          cellstateBg:SetTexUV(self.define.ExploreMapState[2].uvName)
          cellstate:SetText(self.define.ExploreMapState[2].name)
        end
        cellName:SetTextColor(55, 54, 49)
      else
        self.tabBtnDisableTip[index] = GetS(41690)
        cellName:SetTextColor(55, 54, 50)
        local petExploreDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("PetExploreDef", data.unlock_explore_id)
        if petExploreDef then
          self.tabBtnUnloackStr[index] = GetS(41648, GetS(petExploreDef.MapName))
        end
      end
    else
      self.tabBtnDisableTip[index] = GetS(41689)
      cellName:SetTextColor(55, 54, 50)
      self.tabBtnUnloackStr[index] = GetS(41658, data.homeLV)
    end
  end
end

function PetExploreView:ShowMilePostTips(title, content, index)
  self.milePostTips:Show()
  self.milePostTipsTitle:SetText(title)
  self.milePostTipsContent:SetText(content, 224, 220, 202)
  local ajustH = 0
  local textHeight = self.milePostTipsContent:GetTotalHeight()
  if textHeight == 0 then
    textHeight = 18
  end
  local screenScaleY = UIFrameMgr:GetScreenScaleY()
  if 0 < screenScaleY then
    textHeight = textHeight / screenScaleY
  end
  if 60 < textHeight then
    ajustH = textHeight - 60
    ajustH = math.max(ajustH, 0)
  end
  self.milePostTipsContent:SetSize(270, textHeight)
  self.milePostTipsBkg:SetSize(304, 134 + ajustH)
  self.milePostTipsContentBkg:SetSize(290, 78 + ajustH)
  if 3 < index then
    self.milePostTips:SetPoint("left", "PetExploreContentJourneyJourneyProgress", "left", self.define.milePostPosX[index] - 190, -96 - ajustH)
    self.milePostTipsArrow:SetPoint("topleft", "PetExploreContentJourneyChallengeDescBkg", "bottomleft", 238, -6)
  else
    self.milePostTips:SetPoint("left", "PetExploreContentJourneyJourneyProgress", "left", self.define.milePostPosX[index], -96 - ajustH)
    self.milePostTipsArrow:SetPoint("topleft", "PetExploreContentJourneyChallengeDescBkg", "bottomleft", 50, -6)
  end
end

function PetExploreView:HideMilePostTips()
  self.milePostTips:Hide()
end

function PetExploreView:ShowMilePostAwardTips(index)
  self.milePostAwardTips:Show()
  if 3 < index then
    self.milePostAwardTips:SetPoint("left", "PetExploreContentJourneyJourneyProgress", "left", self.define.milePostPosX[index] - 190, -144)
    self.milePostAwardArrow:SetPoint("topleft", "PetExploreContentJourneyAwardDescBkg", "bottomleft", 238, -6)
  else
    self.milePostAwardTips:SetPoint("left", "PetExploreContentJourneyJourneyProgress", "left", self.define.milePostPosX[index], -144)
    self.milePostAwardArrow:SetPoint("topleft", "PetExploreContentJourneyAwardDescBkg", "bottomleft", 50, -6)
  end
  self:RefreshMilePostAwardList()
end

function PetExploreView:HideMilePostAwardTips()
  self.milePostAwardTips:Hide()
end

function PetExploreView:ExploreRichAwardTableCellAtIndex(data, index)
  local templateName = "PetExploreChallengeAwardItemTemplate"
  local tableViewName = "PetExploreContentJourneyAwardDescAwardList"
  local typeName = "Frame"
  local cell, uiidx = self.mileAwardlistview:dequeueCell(0, templateName)
  if not cell then
    local itemName = table.concat({
      tableViewName,
      "Item",
      uiidx
    })
    cell = UIFrameMgr:CreateFrameByTemplate(typeName, itemName, templateName, tableViewName)
  end
  cell:Show()
  local t_index = index + 1
  self:UpdateExploreRichAwardCellData(cell, data[t_index], t_index)
  return cell
end

function PetExploreView:UpdateExploreRichAwardCellData(cell, data, index)
  local itemBg = self:GetChild("Bkg", cell)
  local itemIcon = self:GetChild("Icon", cell)
  local itemName = self:GetChild("Name", cell)
  local itemNum = self:GetChild("Num", cell)
  local itemDef = ItemDefCsv:get(data.id)
  if itemDef then
    if index % 2 == 0 then
      itemBg:Show()
    else
      itemBg:Hide()
    end
    SetItemIcon(itemIcon, data.id)
    itemName:SetText(itemDef.Name)
    local numStr = "x" .. data.num
    itemNum:SetText(numStr)
  end
end

function PetExploreView:RefreshMilePostAwardList()
  self.mileAwardlistview:initData(self.mileAwardlistWidth, self.mileAwardlistHeight, 1, 1, false)
end

function PetExploreView:ResetMilePointAward()
  for i = 1, self.define.ExplorePointCount do
    local uv = self.define.PointUV[self.define.PointEnum.UnReach]
    self.explorePointArrivalTab[i]:SetSize(uv.size.w, uv.size.h)
    mnw.util:SetUvByPathAndName(self.explorePointArrivalTab[i], uv.path, uv.name)
  end
end

function PetExploreView:ShowPassMapTips(isPass)
  if isPass then
    self.exploreNotStartTipsBg:Hide()
    self.exploreNotStartTips:Hide()
  else
    self.exploreNotStartTipsBg:Show()
    self.exploreNotStartTips:Show()
  end
end

function PetExploreView:ShowExploreMapMilePointState(pointPos)
  for i = 1, self.define.ExplorePointCount do
    local isReach = pointPos >= self.define.milePos[i]
    self.define.milePosReach[i] = isReach
    local uv = self.define.PointUV[self.define.PointEnum.UnReach]
    if isReach then
      local reachData = GetInst("HomeLandDataManager"):GetExploreMilePostReachData()
      if reachData then
        uv = self.define.PointUV[reachData[i] and self.define.PointEnum.Success or self.define.PointEnum.Fail]
        if reachData[i] and self.define.ExplorePointCount == i then
          uv = self.define.PointUV[self.define.PointEnum.Finish]
        end
      end
    end
    if uv then
      self.explorePointArrivalTab[i]:SetSize(uv.size.w, uv.size.h)
      mnw.util:SetUvByPathAndName(self.explorePointArrivalTab[i], uv.path, uv.name)
    end
  end
end

function PetExploreView:UpdateSkillImg(isOk)
  local tPath = "ui/mobile/texture2/common_icon.xml"
  local texture = isOk and "icon_tick" or "btn_quit"
  mnw.util:SetUvByPathAndName(self.skillImg, tPath, texture)
end
