local BubbleSellModel = Class("BubbleSellModel", ClassList.UIBaseModel)

function BubbleSellModel:Create(param)
  return ClassList.BubbleSellModel.new(param)
end

function BubbleSellModel:Init(param)
  self.super:Init(param)
  self.curSelectIdx = 0
  self.curShowType = self.define.showType.ALL
  self.curSeqType = self.define.seqType[1].type
end

function BubbleSellModel:GetListCount()
  local count = GetInst("ChatBubbleMgr"):GetSellChatbubbleCount(self:GetShowType() == self.define.showType.ALL) - 1
  return count
end

function BubbleSellModel:GetDataList()
  local list = GetInst("ChatBubbleMgr"):GetSellChatBubbleCfg(self:GetShowType() == self.define.showType.ALL)
  local sortlist = self:SortDataBySeqType(list)
  return sortlist
end

function BubbleSellModel:SetCurrentSelect(idx)
  self.curSelectIdx = idx
end

function BubbleSellModel:GetCurrentSelect()
  if self.curSelectIdx > self:GetListCount() then
    self:SetCurrentSelect(0)
  end
  return self.curSelectIdx
end

function BubbleSellModel:GetCurrentSelectData(idx)
  local tab = self:GetDataList()
  return tab[idx]
end

function BubbleSellModel:ChangeShowType()
  self.curShowType = self.curShowType == self.define.showType.ALL and self.define.showType.HAS_BUY or self.define.showType.ALL
end

function BubbleSellModel:GetShowType()
  return self.curShowType
end

function BubbleSellModel:SetSeqType(type)
  self.curSeqType = type
end

function BubbleSellModel:GetSeqType()
  return self.curSeqType
end

function BubbleSellModel:SortDataBySeqType(list)
  local type = self:GetSeqType()
  local clonelist = deep_copy_table(list)
  table.remove(clonelist, 1)
  if type == 1 then
    table.sort(clonelist, function(a, b)
      return a.BubbleID < b.BubbleID
    end)
    return clonelist
  elseif type == 2 then
    table.sort(clonelist, function(a, b)
      return a.BubbleID > b.BubbleID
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
