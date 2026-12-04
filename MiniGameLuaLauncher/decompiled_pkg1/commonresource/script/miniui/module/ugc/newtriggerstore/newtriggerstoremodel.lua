local NewTriggerStoreModel = Class("NewTriggerStoreModel", ClassList.UIBaseModel)

function NewTriggerStoreModel:Create(param)
  return ClassList.NewTriggerStoreModel.new(param)
end

function NewTriggerStoreModel:Init(param)
  self.super:Init(param)
  self:InitData()
end

function NewTriggerStoreModel:InitData()
  self.define.defaultText = "default"
  self.define.ItemGroupID2Name = {
    [1] = GetS(23047),
    [2] = GetS(23012),
    [3] = GetS(23013),
    [4] = GetS(23014),
    [5] = GetS(23015),
    [6] = GetS(23016),
    [7] = GetS(23017),
    [8] = GetS(23018),
    [9] = GetS(23019),
    [10] = GetS(23020)
  }
  self.define.OldItemGroupID2Name = {
    [1] = GetS(427),
    [2] = GetS(23012),
    [3] = GetS(23013),
    [4] = GetS(23014),
    [5] = GetS(23015),
    [6] = GetS(23016),
    [7] = GetS(23017),
    [8] = GetS(23018),
    [9] = GetS(23019),
    [10] = GetS(23020)
  }
  self.define.PassPortInfo = {
    [1] = 7,
    [2] = 7,
    [3] = 7,
    [4] = 7
  }
  self.data.curStoreSkuList = {}
  self.data.curStoreGroupTypList = {}
  self.data.curSelectPropType = 1
  self.data.curDeveloperPropList = {}
  self.data.curUserClickPropNumber = 1
  self.data.curStoreGroupTypeMap = {}
  self.g_DeveloperConfig = _G.g_enum_comm
end

function NewTriggerStoreModel:ResetData()
  self.data.curUserClickPropNumber = 1
  self.data.curSelectPropType = 1
end

function NewTriggerStoreModel:SetStoreSkuList(StoreSkuList)
  self.data.curStoreSkuList = StoreSkuList
end

function NewTriggerStoreModel:GetStoreSkuList()
  return self.data.curStoreSkuList
end

function NewTriggerStoreModel:SetDeveloperPropList(DeveloperPropList)
  self.data.curDeveloperPropList = DeveloperPropList
end

function NewTriggerStoreModel:GetDeveloperPropList()
  return self.data.curDeveloperPropList
end

function NewTriggerStoreModel:SetUserClickPropNumber(UserClickPropNumber)
  self.data.curUserClickPropNumber = UserClickPropNumber
end

function NewTriggerStoreModel:GetUserClickPropNumber()
  return self.data.curUserClickPropNumber
end

function NewTriggerStoreModel:SetSelectPropType(SelectPropType)
  self.data.curSelectPropType = SelectPropType
end

function NewTriggerStoreModel:GetSelectPropType()
  return self.data.curSelectPropType
end

function NewTriggerStoreModel:SetStoreGroupTypList(StoreGroupTypList)
  self.data.curStoreGroupTypList = StoreGroupTypList
end

function NewTriggerStoreModel:GetStoreGroupTypList()
  return self.data.curStoreGroupTypList
end

function NewTriggerStoreModel:SetStoreGroupTypeMap(StoreGroupTypeMap)
  self.data.curStoreGroupTypeMap = StoreGroupTypeMap
end

function NewTriggerStoreModel:GetStoreGroupTypeMap()
  return self.data.curStoreGroupTypeMap
end
