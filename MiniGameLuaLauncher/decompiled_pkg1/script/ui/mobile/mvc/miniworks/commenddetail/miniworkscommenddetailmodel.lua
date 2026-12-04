local MiniWorksCommendDetailModel = Class("MiniWorksCommendDetailModel", ClassList.UIBaseModel)

function MiniWorksCommendDetailModel:Create(param)
  return ClassList.MiniWorksCommendDetailModel.new(param)
end

function MiniWorksCommendDetailModel:Init()
  self.data.curType = self.define.commendType.none
  self.data.isScrolling = false
  self.data.scrollTime = 1
  self.data.lastTime = 0
  self.data.commend = {
    {
      listdata = {},
      ids = {},
      offsetY = {},
      filterType = 1,
      sortType = 1,
      isAsc = false
    },
    {
      listdata = {},
      ids = {},
      offsetY = {},
      filterType = 1,
      sortType = 1,
      isAsc = false
    },
    {
      listdata = {},
      ids = {},
      offsetY = {},
      filterType = 1,
      sortType = 1,
      isAsc = false
    }
  }
end

function MiniWorksCommendDetailModel:GetCurrentCommendData()
  return self.data.commend[self.data.curType]
end

function MiniWorksCommendDetailModel:GetNeedRefreshData()
  local commendData = self:GetCurrentCommendData() or {}
  return commendData.listdata or {}
end

function MiniWorksCommendDetailModel:AddNeedRefreshData(name, idx)
  local commendData = self:GetCurrentCommendData()
  if not commendData then
    return
  end
  commendData.listdata[name] = idx
end

function MiniWorksCommendDetailModel:RemoveNeedRefreshData(name)
  local commendData = self:GetCurrentCommendData()
  if not commendData then
    return
  end
  commendData.listdata[name] = nil
end

function MiniWorksCommendDetailModel:GetLoadIds()
  local commendData = self:GetCurrentCommendData() or {}
  return commendData.ids or {}
end

function MiniWorksCommendDetailModel:AddLoadIds(wid)
  local commendData = self:GetCurrentCommendData()
  if not commendData then
    return
  end
  table.insert(commendData.ids, wid)
end

function MiniWorksCommendDetailModel:ClearIds()
  local commendData = self:GetCurrentCommendData()
  if not commendData then
    return
  end
  commendData.ids = {}
end

function MiniWorksCommendDetailModel:SetCommendType(curtype)
  self.data.curType = curtype
end

function MiniWorksCommendDetailModel:GetCommendType()
  return self.data.curType
end

function MiniWorksCommendDetailModel:SetFilterAndSortType(filterType, sortType)
  local commendData = self:GetCurrentCommendData()
  if not commendData then
    return
  end
  commendData.filterType = filterType
  commendData.sortType = sortType
end

function MiniWorksCommendDetailModel:GetFilterAndSortType()
  local commendData = self:GetCurrentCommendData()
  if not commendData then
    return 1, 1
  end
  return commendData.filterType, commendData.sortType
end

function MiniWorksCommendDetailModel:SetAsc(b)
  local commendData = self:GetCurrentCommendData()
  if not commendData then
    return
  end
  commendData.isAsc = b
end

function MiniWorksCommendDetailModel:IsAsc()
  local commendData = self:GetCurrentCommendData()
  if not commendData then
    return false
  end
  return commendData.isAsc
end

function MiniWorksCommendDetailModel:SetListOffset(offsetY)
  local commendData = self:GetCurrentCommendData()
  if not commendData then
    return
  end
  local filterType, sortType = commendData.filterType, commendData.sortType
  if not commendData.offsetY[filterType] then
    commendData.offsetY[filterType] = {}
  end
  commendData.offsetY[filterType][sortType] = offsetY
end

function MiniWorksCommendDetailModel:GetListOffset()
  local commendData = self:GetCurrentCommendData()
  if not commendData then
    return 0
  end
  if not commendData.offsetY[filterType] or commendData.offsetY[filterType][sortType] == nil then
    return 0
  end
  return commendData.offsetY[filterType][sortType]
end

function MiniWorksCommendDetailModel:SetScroll(b)
  self.data.isScrolling = b
  self.data.scrollTime = b and 1 or 0
end

function MiniWorksCommendDetailModel:IsScroll()
  return self.data.isScrolling
end

function MiniWorksCommendDetailModel:CheckTime(nowtime)
  if self.data.scrollTime > 0 then
    self.data.scrollTime = self.data.scrollTime - 1
  else
    self.data.isScrolling = false
  end
end
