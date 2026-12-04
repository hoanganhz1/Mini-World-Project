local ShopCustomSkinSaveModel = Class("ShopCustomSkinSaveModel", ClassList.UIBaseModel)

function ShopCustomSkinSaveModel:Create(param)
  return ClassList.ShopCustomSkinSaveModel.new(param)
end

function ShopCustomSkinSaveModel:Init()
  self.data.skinParts = {}
  self.data.curPartIndex = nil
  self.data.curGroupIndex = nil
end

function ShopCustomSkinSaveModel:SkinPartsGrouped()
  local avatarVIP = GetInst("ShopDataManager"):GetAvatarVIP()
  local tryOnSkinParts = self:GetIncomingParam().tryOnSkinParts
  self.data.skinParts = {}
  self.data.skinParts[1] = {}
  self.data.skinParts[2] = {}
  self.data.skinParts[3] = {}
  for k, v in pairs(tryOnSkinParts) do
    if not GetInst("ShopDataManager"):IsBasePart(v.ModelID) then
      if v.ownedTime == 0 then
        if avatarVIP and GetInst("ShopConfig"):IsAvatarVIPUse(v.Tag, v.ModelID, v.CostType) then
          table.insert(self.data.skinParts[1], v)
        else
          table.insert(self.data.skinParts[2], v)
        end
      elseif GetInst("ShopDataManager"):GetSkinPartIsPassLimitTime(v.ModelID) == 0 then
        table.insert(self.data.skinParts[3], v)
      elseif avatarVIP and GetInst("ShopConfig"):IsAvatarVIPUse(v.Tag, v.ModelID, v.CostType) then
        table.insert(self.data.skinParts[1], v)
      else
        table.insert(self.data.skinParts[2], v)
      end
    end
  end
end

function ShopCustomSkinSaveModel:GetSkinParts()
  return self.data.skinParts
end

function ShopCustomSkinSaveModel:GetUnOwnedSkinParts()
  local unOwnedSkinParts = {}
  if self.data.skinParts[1] and #self.data.skinParts[1] > 0 then
    for _, v in ipairs(self.data.skinParts[1]) do
      table.insert(unOwnedSkinParts, v)
    end
  end
  if self.data.skinParts[2] and 0 < #self.data.skinParts[2] then
    for _, v in ipairs(self.data.skinParts[2]) do
      table.insert(unOwnedSkinParts, v)
    end
  end
  return unOwnedSkinParts
end

function ShopCustomSkinSaveModel:ClearUnOwnedSkinParts()
  self.data.skinParts[1] = {}
  self.data.skinParts[2] = {}
end

function ShopCustomSkinSaveModel:SetCurPartIndex(curPartIndex, curGroupIndex)
  self.data.curPartIndex = curPartIndex
  self.data.curGroupIndex = curGroupIndex
end

function ShopCustomSkinSaveModel:GetCurPartIndex()
  return self.data.curPartIndex, self.data.curGroupIndex
end

function ShopCustomSkinSaveModel:DeleteSkinPart(partIndex, parentIndex)
  table.remove(self.data.skinParts[parentIndex], partIndex)
end

function ShopCustomSkinSaveModel:GetTotalSkinPartCost(define)
  local costData = {
    {name = "coin", value = 0},
    {name = "bean", value = 0},
    {name = "point", value = 0}
  }
  local skinParts = self:GetSkinParts()
  self.define = define
  for i = 1, #self.define.parts do
    local parts = skinParts[i]
    if 0 < #parts then
      for j = 1, self.define.maxItemNum do
        if j <= #parts then
          local partDef = GetInst("ShopDataManager"):GetSkinPartDefById(parts[j].ModelID)
          local canBuy = GetInst("ShopDataManager"):GetSkinPartIsPassLimitTime(partDef.ModelID) ~= 0
          if not canBuy or partDef.CostType == self.define.costType.advert then
          else
            local typeKey = 1
            if partDef.CostType == self.define.costType.bean then
              typeKey = 2
            elseif partDef.CostType == self.define.costType.point then
              typeKey = 3
            else
              typeKey = 1
            end
            costData[typeKey].value = costData[typeKey].value + partDef.Num
          end
        end
      end
    end
  end
  print("ShopCustomSkinSaveModel:GetTotalSkinPartCost", costData)
  return costData
end
