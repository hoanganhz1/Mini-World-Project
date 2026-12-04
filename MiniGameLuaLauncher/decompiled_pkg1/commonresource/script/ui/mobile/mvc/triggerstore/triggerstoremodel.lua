local TriggerStoreModel = Class("TriggerStoreModel", ClassList.UIBaseModel)

function TriggerStoreModel:Create(param)
  return ClassList.TriggerStoreModel.new(param)
end

function TriggerStoreModel:Init()
  self.data.curStoreSkuList = {}
  self.data.curStoreGroupTypList = {}
  self.data.curSelectPropType = 1
  self.data.curDeveloperPropList = {}
  self.data.curUserClickPropNumber = 0
  self.data.curStoreGroupTypeMap = {}
  print("TriggerStoreModel:Init")
end

function TriggerStoreModel:Reset()
  self.data.curUserClickPropNumber = 0
  self.data.curSelectPropType = 1
  print("TriggerStoreModel:Reset")
end

function TriggerStoreModel:SetStoreSkuList(StoreSkuList)
  self.data.curStoreSkuList = StoreSkuList
end

function TriggerStoreModel:GetStoreSkuList()
  return self.data.curStoreSkuList
end

function TriggerStoreModel:SetDeveloperPropList(DeveloperPropList)
  self.data.curDeveloperPropList = DeveloperPropList
end

function TriggerStoreModel:GetDeveloperPropList()
  return self.data.curDeveloperPropList
end

function TriggerStoreModel:SetUserClickPropNumber(UserClickPropNumber)
  self.data.curUserClickPropNumber = UserClickPropNumber
end

function TriggerStoreModel:GetUserClickPropNumber()
  return self.data.curUserClickPropNumber
end

function TriggerStoreModel:SetSelectPropType(SelectPropType)
  self.data.curSelectPropType = SelectPropType
end

function TriggerStoreModel:GetSelectPropType()
  return self.data.curSelectPropType
end

function TriggerStoreModel:SetStoreGroupTypList(StoreGroupTypList)
  self.data.curStoreGroupTypList = StoreGroupTypList
end

function TriggerStoreModel:GetStoreGroupTypList()
  return self.data.curStoreGroupTypList
end

function TriggerStoreModel:SetStoreGroupTypeMap(StoreGroupTypeMap)
  self.data.curStoreGroupTypeMap = StoreGroupTypeMap
end

function TriggerStoreModel:GetStoreGroupTypeMap()
  return self.data.curStoreGroupTypeMap
end
