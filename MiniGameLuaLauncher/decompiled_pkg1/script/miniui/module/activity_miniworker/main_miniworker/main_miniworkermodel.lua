local main_miniWorkerModel = Class("main_miniWorkerModel", ClassList.UIBaseModel)

function main_miniWorkerModel:Create(param)
  return ClassList.main_miniWorkerModel.new(param)
end

function main_miniWorkerModel:Init(param)
  self.super:Init(param)
end

function main_miniWorkerModel:OrganizeSkinPartDefs()
  self.data.skinPartDefs = {}
  local srcSkinPartDefs = GetInst("ShopDataManager"):GetSkinPartDefs()
  for i = 1, #srcSkinPartDefs do
    if not GetInst("ShopDataManager"):IsBasePart(srcSkinPartDefs[i].ModelID) then
      table.insert(self.data.skinPartDefs, srcSkinPartDefs[i])
    end
  end
end

function main_miniWorkerModel:GetSkinParttatus(itemId)
  local isUnlock = false
  local itemDef = ItemDefCsv:get(itemId)
  if not itemDef or itemDef.ShowType ~= 3 then
    return isUnlock
  end
  for index, value in ipairs(self.data.skinPartDefs) do
    if value.AstringID == itemId and value.ownedTime == -1 then
      isUnlock = true
      break
    end
  end
  return isUnlock
end
