local PetExploreModel = Class("PetExploreModel", ClassList.UIBaseModel)

function PetExploreModel:Create(param)
  return ClassList.PetExploreModel.new(param)
end

function PetExploreModel:Init(param)
  self:Reset()
end

function PetExploreModel:Reset()
  self.data.exploreTabData = {}
  self.data.selectedPetData = {}
  self.data.explorePropsData = {}
  self.data.exploreAwardData = {}
  self.data.exploreFoodData = {}
  self.data.curMapMilePostAward = {}
  self:ResetFoodData()
end

function PetExploreModel:SetExploreTabData(data)
  if data and next(data) then
    self.data.exploreTabData = data
  end
end

function PetExploreModel:GetExploreTabCount()
  return #self.data.exploreTabData
end

function PetExploreModel:GetExploreTabData()
  if self.data.exploreTabData and next(self.data.exploreTabData) then
    return self.data.exploreTabData
  else
    return {}
  end
end

function PetExploreModel:GetCurExploreTabData(index)
  if index then
    return self.data.exploreTabData[index]
  end
end

function PetExploreModel:SetSelectedPetData(data)
  if data and next(data) then
    self.data.selectedPetData = data
  else
    self.data.selectedPetData = {}
  end
end

function PetExploreModel:GetSelectedPetData()
  if self.data.selectedPetData and next(self.data.selectedPetData) then
    return self.data.selectedPetData
  else
    return {}
  end
end

function PetExploreModel:SetExplorePropsData(data)
  if data and next(data) then
    self.data.explorePropsData = data
  else
    self.data.explorePropsData = {}
  end
end

function PetExploreModel:GetExplorePropsData()
  if self.data.explorePropsData and next(self.data.explorePropsData) then
    return self.data.explorePropsData
  else
    return {}
  end
end

function PetExploreModel:SetExploreAwardData(data)
  if data and next(data) then
    self.data.exploreAwardData = data
  else
    self.data.exploreAwardData = {}
  end
end

function PetExploreModel:GetExploreAwardData()
  if self.data.exploreAwardData and next(self.data.exploreAwardData) then
    return self.data.exploreAwardData
  else
    return {}
  end
end

function PetExploreModel:ResetFoodData()
  self.data.backpackFoodData = {}
  self.data.exploreFoodData = {}
end

function PetExploreModel:SetBackPackFoodData(data)
  self.data.backpackFoodData = data or {}
end

function PetExploreModel:GetBackPackFoodData()
  return self.data.backpackFoodData
end

function PetExploreModel:GetBackPackFoodDataById(sid)
  local data = self.data.backpackFoodData
  if data then
    for i = 1, #data do
      if (data[i].goods_id or data[i].sid) == sid then
        return data[i]
      end
    end
  end
  return nil
end

function PetExploreModel:AddExploreFoodData(data)
  if data then
    if not self.data.exploreFoodData then
      self.data.exploreFoodData = {}
    end
    for i = 1, #self.data.exploreFoodData do
      if self.data.exploreFoodData[i].sid == data.sid then
        self.data.exploreFoodData[i] = data
        return
      end
    end
    table.insert(self.data.exploreFoodData, data)
  end
end

function PetExploreModel:RemoveExploreFoodDataByindex(index)
  local data = self.data.exploreFoodData
  if data and 0 < index and index <= #data then
    table.remove(data, index)
  end
end

function PetExploreModel:SetExploreFoodData(data)
  self.data.exploreFoodData = data or {}
end

function PetExploreModel:GetExploreFoodData()
  return self.data.exploreFoodData
end

function PetExploreModel:GetExploreFoodDataById(sid)
  local data = self.data.exploreFoodData
  if data then
    for i = 1, #data do
      if data[i].sid == sid then
        return data[i]
      end
    end
  end
  return nil
end

function PetExploreModel:GetSelectedFoodTotalWeight(modifyFoodData)
  local totalWeight = 0
  local foodData
  local exploreFoodData = self.data.exploreFoodData
  if modifyFoodData then
    foodData = self:GetBackPackFoodDataById(modifyFoodData.sid)
    if foodData and foodData.goods_extend and foodData.goods_extend.weight then
      totalWeight = totalWeight + foodData.goods_extend.weight * modifyFoodData.num
    end
  end
  for i = 1, #exploreFoodData do
    foodData = self:GetBackPackFoodDataById(exploreFoodData[i].sid)
    if foodData and foodData.goods_extend and foodData.goods_extend.weight and (not modifyFoodData or modifyFoodData.sid ~= exploreFoodData[i].sid) then
      totalWeight = totalWeight + foodData.goods_extend.weight * exploreFoodData[i].num
    end
  end
  return totalWeight
end

function PetExploreModel:GetSelectedFoodTotalEnergy(modifyFoodData)
  local totalEnergy = 0
  local foodData
  local exploreFoodData = self.data.exploreFoodData
  if modifyFoodData then
    foodData = self:GetBackPackFoodDataById(modifyFoodData.sid)
    if foodData and foodData.goods_extend and foodData.goods_extend.power then
      totalEnergy = totalEnergy + foodData.goods_extend.power * modifyFoodData.num
    end
  end
  for i = 1, #exploreFoodData do
    foodData = self:GetBackPackFoodDataById(exploreFoodData[i].sid)
    if foodData and foodData.goods_extend and foodData.goods_extend.power and (not modifyFoodData or modifyFoodData.sid ~= exploreFoodData[i].sid) then
      totalEnergy = totalEnergy + foodData.goods_extend.power * exploreFoodData[i].num
    end
  end
  return totalEnergy
end

function PetExploreModel:SetCurMapMilePostAwardData(data)
  if data and next(data) then
    local rewardList = {}
    for i = 1, #data do
      local pointAward = {}
      if data[i].award_info and next(data[i].award_info) then
        for k, v in pairs(data[i].award_info or {}) do
          table.insert(pointAward, {
            id = v.id,
            num = v.num
          })
        end
      end
      table.insert(rewardList, pointAward)
    end
    self.data.curMapMilePostAward = rewardList
  end
end

function PetExploreModel:GetCurMapMilePostAwardData()
  return self.data.curMapMilePostAward
end

function PetExploreModel:isMapNeedOk()
  local mapSkill = 0
  local petExploreTabData = self:GetCurExploreTabData(self.define.CurTabIndex)
  if petExploreTabData then
    mapSkill = petExploreTabData.specialSkill or 0
  end
  if mapSkill == 0 then
    return true
  end
  if self:isExportStartOrEnd() then
    return true
  end
  local petData = self:GetSelectedPetData()
  for key, skillItem in pairs(petData.skill_list or {}) do
    if petData and skillItem.state and mapSkill == skillItem.id then
      return true
    end
  end
  local prop = self:GetExplorePropsData()
  if prop and prop.isHave and mapSkill == prop.skillid then
    return true
  end
  return false
end

function PetExploreModel:GetReveiewPointAwardData()
  local allAwarddata = self:GetCurMapMilePostAwardData()
  local reachData = GetInst("HomeLandDataManager"):GetExploreMilePostReachData()
  local reachPointData = GetInst("HomeLandDataManager"):GetExploreMilePointData()
  local pointAward = {}
  for i = 1, self.define.ExplorePointCount do
    if self.define.milePosReach[i] and reachData and reachData[i] then
      local awardData = allAwarddata[i]
      reachPointData[i].award_info = {}
      for j = 1, #awardData do
        local item = awardData[j]
        table.insert(pointAward, item)
        table.insert(reachPointData[i].award_info, {
          id = item.id,
          num = item.num
        })
      end
    end
  end
  return pointAward, reachPointData
end

function PetExploreModel:isExportStartOrEnd()
  local exploreMapData = GetInst("HomeLandDataManager"):GetAllExploreMapData()
  local curCtrlPetExploreTabData = self:GetCurExploreTabData(self.define.CurTabIndex)
  local isExploreEnd = false
  local isExploreStart = false
  local curExploreData = GetInst("HomeLandDataManager"):GetExploreMapDataByExploreid(curCtrlPetExploreTabData.explore_id)
  for k, v in pairs(exploreMapData) do
    if v.explore_id == curCtrlPetExploreTabData.explore_id then
      isExploreStart = true
      break
    end
  end
  if curExploreData then
    local curTime = AccountManager:getSvrTime()
    local leftTime = curExploreData.explore_time + curExploreData.total_explore_time - curTime
    if leftTime <= 0 then
      isExploreEnd = true
    end
  end
  return isExploreStart or isExploreEnd
end
