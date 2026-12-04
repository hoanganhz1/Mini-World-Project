local StoreFromCommentModel = Class("StoreFromCommentModel", ClassList.UIBaseModel)

function StoreFromCommentModel:Create(param)
  return ClassList.StoreFromCommentModel.new(param)
end

function StoreFromCommentModel:Init(param)
  self.super:Init(param)
  self.mapId = 0
  self.authorUin = 0
  self.DeveloperPropList = {}
  self.StoreSkuList = {}
  self.StoreGroupTypeMap = {}
  self.ItemGroupID2Name = {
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
  self.OldItemGroupID2Name = {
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
end

function StoreFromCommentModel:InitStoreItem()
  local skus = self.data.incomingParam.para.skus
  for i = 1, #skus do
    skus[i].RealPos = i
  end
end

function StoreFromCommentModel:GetStoresItem(GroupID, resh)
  local skus = self.data.incomingParam.para.skus.skus
  self.DeveloperPropList = {}
  if #skus == 0 then
    return self.DeveloperPropList
  end
  self.DeveloperPropList = deep_copy_table(skus)
  for i = #self.DeveloperPropList, 1, -1 do
    local v = self.DeveloperPropList[i]
    if v.ItemID == nil then
      table.remove(self.DeveloperPropList, i)
    else
      if 1 < GroupID and v.ItemGroup ~= GroupID then
        table.remove(self.DeveloperPropList, i)
        bRemoved = true
      end
      if not bRemoved and CurWorld and self.data.incomingParam.DevelopStoreType == 2 and v.Tag == g_DeveloperConfig.Developer.TagType.Timelimit then
        v.PropCurTime = v.LimitEnd - utils.ts2day(getServerNow())
        if 0 >= v.PropCurTime then
          table.remove(self.DeveloperPropList, i)
        end
      end
    end
  end
  return self.DeveloperPropList
end

function StoreFromCommentModel:GetStoreItemByIndex(index)
  return self.DeveloperPropList[index]
end

function StoreFromCommentModel:GetPosGroupData(pos)
  local Groups = self.data.incomingParam.para.Groups.Groups
  if 0 < #Groups then
    for k, v in pairs(Groups) do
      if v.Pos == pos then
        return v
      end
    end
  end
  return nil
end

function StoreFromCommentModel:GetGroups()
  return self.data.incomingParam.para.Groups.Groups
end

function StoreFromCommentModel:InitDevelopData()
  local Groups = self.data.incomingParam.para.Groups.Groups
  if type(Groups) == "table" then
    local maxnum, baselist = #self.ItemGroupID2Name, {}
    local haveall = false
    for k, v in pairs(Groups) do
      if type(v) == "table" and v.GroupID and v.Pos then
        if 1 == v.GroupID then
          haveall = true
        end
        if maxnum >= v.GroupID then
          baselist[v.GroupID] = 1
        end
      end
    end
    if #baselist < 1 then
      if #Groups == 0 then
        maxnum = #self.OldItemGroupID2Name
        self:DealGroupData(self.OldItemGroupID2Name, maxnum, baselist, Groups)
      else
        self:DealGroupData(self.ItemGroupID2Name, 1, baselist, Groups)
      end
    elseif not haveall then
      self:DealGroupData(self.ItemGroupID2Name, 1, {}, Groups)
    end
  else
    local maxnum, baselist = #self.ItemGroupID2Name, {}
    self:DealGroupData(self.ItemGroupID2Name, 1, baselist, Groups)
  end
  self:InitStoreItem()
end

function StoreFromCommentModel:DealGroupData(names, maxnum, baselist, gruopsdata)
  for i = 1, maxnum do
    if not baselist[i] then
      local StoreGroupType = {}
      StoreGroupType.GroupID = i
      StoreGroupType.Pos = i
      StoreGroupType.GroupName = names[i]
      table.insert(gruopsdata, StoreGroupType)
    end
  end
end

function StoreFromCommentModel:GetIsUpLoad()
  return self.data.incomingParam.isUpload
end

function StoreFromCommentModel:GetStoreType()
  return self.data.incomingParam.Storetype
end
