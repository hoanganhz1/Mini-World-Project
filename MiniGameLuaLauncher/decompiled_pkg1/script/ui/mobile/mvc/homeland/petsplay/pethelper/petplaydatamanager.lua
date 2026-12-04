local PetPlayDataManager = Class("PetPlayDataManager")
local instance

function PetPlayDataManager:GetInst()
  if instance == nil then
    instance = ClassList.PetPlayDataManager.instance()
  end
  return instance
end

function PetPlayDataManager:Init()
  self.data = {}
  self.data.groomItemData = {}
  self.data.curpetGroomData = {}
  self.data.materialsType = 0
  self.data.explorepropID = 8003
  self.data.explorefunctionID = 21
  self.data.exploreTime = 0
  self.data.exploreDistance = 0
  self.data.reviewData = {}
end

function PetPlayDataManager:SetMaterialsType(showtype)
  self.data.materialsType = showtype
end

function PetPlayDataManager:GetMaterialsType()
  return self.data.materialsType
end

function PetPlayDataManager:SetGroomItemData(data)
  self.data.groomItemData = data
end

function PetPlayDataManager:GetGroomItemData()
  return self.data.groomItemData
end

function PetPlayDataManager:GetFunctionInfo(item_id)
  local homeItemDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemDef", item_id)
  if homeItemDef and homeItemDef.FunctionNum > 0 then
    local pet_id = tonumber(homeItemDef.Function1_val1)
    local pet_stage = tonumber(homeItemDef.Function1_val2)
    local pet_num = tonumber(homeItemDef.Function1_val3)
    local pet_quality = tonumber(homeItemDef.Function1_val4)
    return pet_id, pet_stage, pet_quality, pet_num
  end
  return 0, 0, 0, 0
end

function PetPlayDataManager:SetCurPetGroomData(data)
  if data and next(data) then
    self.data.curpetGroomData = data
  end
end

function PetPlayDataManager:GetCurPetGroomData()
  return self.data.curpetGroomData
end

function PetPlayDataManager:GetExploreProp()
  local totalData = GetInst("HomeLandConfig"):GetTotalHomeItemDef()
  local exploreList = totalData[self.data.explorepropID] or {}
  local totalCount = table.num_pairs(exploreList)
  local exploreProp = GetInst("HomeLandDataManager"):GetBackpackDataBySubTypeIdList({
    self.data.explorepropID
  })
  local explorePropCount = #exploreProp or 0
  local list1 = {}
  local list2 = {}
  for key, item in pairs(exploreList) do
    local tmpItem = {}
    tmpItem.item_id = item.ItemID
    for key, prop in pairs(exploreProp) do
      if tmpItem.item_id == prop.item_id then
        tmpItem.goods_id = prop.goods_id
        break
      end
    end
    tmpItem.goods_num = 0
    local homeItemDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemDef", tmpItem.item_id)
    if homeItemDef then
      tmpItem.skillid = tonumber(homeItemDef.Function1_val1) or 0
      tmpItem.isHave = false
      if GetInst("HomeLandConfig"):findFunctionInfoByHomeItemData(homeItemDef, self.data.explorefunctionID) then
        local hasCount = GetInst("HomeLandDataManager"):GetBackpackItemTotalNum(tmpItem.item_id)
        if hasCount ~= 0 then
          table.insert(list1, tmpItem)
          tmpItem.isHave = true
          tmpItem.goods_num = hasCount
        end
      end
      if not tmpItem.isHave then
        table.insert(list2, tmpItem)
      end
    end
  end
  table.sort(list1, function(itemA, itemB)
    return itemA and itemB and itemA.item_id < itemB.item_id
  end)
  table.sort(list2, function(itemA, itemB)
    return itemA and itemB and itemA.item_id < itemB.item_id
  end)
  local hasExploreProp = {}
  for index, item in ipairs(list1) do
    table.insert(hasExploreProp, item)
  end
  for index, item in ipairs(list2) do
    table.insert(hasExploreProp, item)
  end
  return hasExploreProp
end

function PetPlayDataManager:SetExploreTimeAndDistance(time, distance)
  if time and distance then
    self.data.exploreTime = time
    self.data.exploreDistance = distance
  end
end

function PetPlayDataManager:GetExploreTimeAndDistance()
  return self.data.exploreTime, self.data.exploreDistance
end

function PetPlayDataManager:GetReviewData()
  return self.data.reviewData
end

function PetPlayDataManager:SetReviewData(data)
  if not data then
    return {}
  end
  local explore_id = tonumber(data.explore_id) or 0
  local exploreTime, exploreDistance, startTime = self:GetExploreTimeAndDistance()
  local startTime = data.startTime or 0
  local speed = exploreDistance / exploreTime
  local list = {}
  local item = {time = startTime, str = ""}
  local petExploreDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("PetExploreDef", explore_id)
  if petExploreDef and petExploreDef.MapName then
    item.str = GetS(41358, GetS(petExploreDef.MapName))
    table.insert(list, item)
  end
  local ispass = data.isPass == true
  local isCheckJourney = data.isCheckJourney == true
  local awardlist = {}
  local reachData = GetInst("HomeLandDataManager"):GetExploreMilePointData()
  if reachData then
    for index = 1, #reachData do
      if reachData[index].reach then
        local distance = reachData[index].Distance
        local str = GetS(41626, index) .. "\n"
        local awardInfoList = reachData[index].award_info or {}
        local item = {}
        item.time = startTime + math.floor(distance / speed)
        for _, award in ipairs(awardInfoList) do
          local itemDef = ItemDefCsv:get(award.id)
          if itemDef then
            str = str .. tostring(itemDef.Name) .. "x" .. tostring(award.num) .. "\n"
          end
          item.str = str
        end
        if (not ispass or ispass and index ~= #reachData) and item.str then
          table.insert(awardlist, item)
        end
      end
    end
  end
  local completely = data.completely
  local isNomalEnd = false
  if completely == 1 then
  elseif completely == 2 then
  elseif completely == 3 then
  else
    isNomalEnd = true
  end
  for index, item in ipairs(awardlist) do
    table.insert(list, item)
  end
  if isNomalEnd then
    if ispass then
      local item = {}
      item.time = os.time()
      local str = GetS(41622, GetS(petExploreDef.MapName))
      if ispass then
        local awardInfoList = data.awardInfoList or {}
        local award = awardInfoList[#awardInfoList] or {}
        local itemDef = ItemDefCsv:get(award.id)
        if itemDef then
          str = str .. "\n" .. tostring(itemDef.Name) .. "x" .. tostring(award.num)
          item.str = str
          table.insert(list, item)
        end
      end
    end
  else
    local endStr = {
      [1] = GetS(41625),
      [2] = GetS(41624, explore_id),
      [3] = GetS(41623)
    }
    if endStr[completely] then
      table.insert(list, {
        time = os.time(),
        str = endStr[completely]
      })
    end
  end
  self.data.reviewData = list
end
