local VipEntrySellModel = Class("VipEntrySellModel", ClassList.UIBaseModel)

function VipEntrySellModel:Create(param)
  return ClassList.VipEntrySellModel.new(param)
end

function VipEntrySellModel:Init(param)
  self.super:Init(param)
  self.curSelectIdx = 0
  self.curShowType = self.define.showType.ALL
  self.curSeqType = self.define.seqType[1].type
  self.captainInfo = nil
end

function VipEntrySellModel:OrganizeData()
end

function VipEntrySellModel:GetListCount()
  return #self:GetDataList()
end

function VipEntrySellModel:GetDataList()
  local list = {}
  if self:GetShowType() == self.define.showType.ALL then
    list = GetInst("BroadcastMgr"):GetSortBroadcastCfg()
  else
    list = GetInst("BroadcastMgr"):GetSortBuyBroadcastCfg()
  end
  local sortlist = self:SortDataBySeqType(list)
  return sortlist
end

function VipEntrySellModel:SetCurrentSelect(idx)
  self.curSelectIdx = idx
end

function VipEntrySellModel:GetCurrentSelect()
  if self.curSelectIdx > self:GetListCount() then
    self:SetCurrentSelect(0)
  end
  return self.curSelectIdx
end

function VipEntrySellModel:GetCurrentSelectData(idx)
  local tab = self:GetDataList()
  return tab[idx]
end

function VipEntrySellModel:ChangeShowType()
  self.curShowType = self.curShowType == self.define.showType.ALL and self.define.showType.HAS_BUY or self.define.showType.ALL
end

function VipEntrySellModel:GetShowType()
  return self.curShowType
end

function VipEntrySellModel:SetSeqType(type)
  self.curSeqType = type
end

function VipEntrySellModel:GetSeqType()
  return self.curSeqType
end

function VipEntrySellModel:SortDataBySeqType(list)
  local type = self:GetSeqType()
  local clonelist = deep_copy_table(list)
  if type == 1 then
    table.sort(clonelist, function(a, b)
      return a.BroadcastID < b.BroadcastID
    end)
    return clonelist
  elseif type == 2 then
    table.sort(clonelist, function(a, b)
      return a.BroadcastID > b.BroadcastID
    end)
    return clonelist
  else
    local coinslist = {}
    local beanslist = {}
    local otherlist = {}
    
    local function mergeTab(tab, source)
      for i, v in ipairs(source) do
        table.insert(tab, v)
      end
    end
    
    for i, v in ipairs(clonelist) do
      if v.Type == 2 then
        local CostType = v.Items[1].CostType
        if CostType == 0 then
          table.insert(beanslist, v)
        elseif CostType == 2 then
          table.insert(coinslist, v)
        end
      else
        table.insert(otherlist, v)
      end
    end
    if type == 3 then
      mergeTab(coinslist, beanslist)
      mergeTab(coinslist, otherlist)
      return coinslist
    elseif type == 4 then
      mergeTab(beanslist, coinslist)
      mergeTab(beanslist, otherlist)
      return beanslist
    end
  end
end
