local MiniWorksFrameSearchModel = Class("MiniWorksFrameSearchModel", ClassList.UIBaseModel)

function MiniWorksFrameSearchModel:Create(param)
  return ClassList.MiniWorksFrameSearchModel.new(param)
end

function MiniWorksFrameSearchModel:Init()
  self.data.CurLabel = 1
  self.data.CurOrder = 1
  self.data.CurRoleMaxCount = 0
  self.data.CurMapMaxCount = 0
  self.data.CurAuthorUin = 0
  self.data.SearchCategoryType = 1
  self.data.CurResultShowType = 0
  self.data.curSearchKey = ""
  self.data.curIsRecord = false
  self.data.CanSwitchInfos = {}
  self.data.CurHotWordShowCount = 0
end

function MiniWorksFrameSearchModel:GetFilterAndSortType()
  return self.data.CurLabel, self.data.CurOrder
end

function MiniWorksFrameSearchModel:IsMapSearchType()
  return 1 == self.data.SearchCategoryType
end

function MiniWorksFrameSearchModel:SwitchSearchType()
  if self:IsMapSearchType() then
    local preMapSearchType = mapservice.searchType
    if 2 == preMapSearchType then
      self.data.SearchCategoryType = 2
    else
      if mapservice.searchType == 1 then
        mapservice.searchType = 2
      elseif mapservice.searchType == 2 then
        mapservice.searchType = 1
      end
      if preMapSearchType == mapservice.searchType then
        self.data.SearchCategoryType = 2
      end
    end
  else
    self.data.SearchCategoryType = 1
    mapservice.searchType = 1
  end
end

function MiniWorksFrameSearchModel:NewSwitchStandReport(catType, subType, evt)
  if 1 == catType then
    if 1 == subType then
      self:StandReport(self.define.ReportMain, "SEARCH_ENTRY", "PullDown", evt, {standby1 = 2})
    elseif 2 == subType then
      self:StandReport(self.define.ReportMain, "SEARCH_ENTRY", "PullDown", evt, {standby1 = 1})
    end
  else
    self:StandReport(self.define.ReportMain, "SEARCH_ENTRY", "PullDown", evt, {standby1 = 3})
  end
end

function MiniWorksFrameSearchModel:NewSwitchSearchType(id)
  if id and self.data.CanSwitchInfos[id] then
    self.data.SearchCategoryType = self.data.CanSwitchInfos[id].categoryType
    if self:IsMapSearchType() then
      mapservice.searchType = self.data.CanSwitchInfos[id].subType
    end
    self:NewSwitchStandReport(self.data.SearchCategoryType, mapservice.searchType, "click")
  end
end

function MiniWorksFrameSearchModel:RefreshCanSwitchInfos()
  local infos = {
    {
      categoryType = 1,
      subType = 1,
      txt = GetS(21818)
    },
    {
      categoryType = 1,
      subType = 2,
      txt = GetS(21817)
    },
    {
      categoryType = 2,
      subType = 1,
      txt = GetS(290)
    }
  }
  self.data.CanSwitchInfos = {}
  mapservice.searchType = mapservice.searchType
  for _, value in ipairs(infos) do
    if value.categoryType == 1 then
      if value.categoryType ~= self.data.SearchCategoryType or value.subType ~= mapservice.searchType then
        local preMapSearchType = mapservice.searchType
        mapservice.searchType = value.subType
        if value.subType == mapservice.searchType then
          table.insert(self.data.CanSwitchInfos, value)
        end
        mapservice.searchType = preMapSearchType
      end
    elseif value.categoryType == 2 and value.categoryType ~= self.data.SearchCategoryType then
      table.insert(self.data.CanSwitchInfos, value)
    end
  end
  return self.data.CanSwitchInfos
end

function MiniWorksFrameSearchModel:SetWorkSpaceInfos(infos)
  self.data.WorkSpaceInfo = infos
end

function MiniWorksFrameSearchModel:GetWorkSpaceInfos()
  return self.data.WorkSpaceInfo
end

function MiniWorksFrameSearchModel:StandReport(sID, cID, oID, event, eventTb)
  eventTb = eventTb or {}
  eventTb.trace_id = self.define.ReportAppendTraceid
  standReportEvent(sID, cID, oID, event, eventTb)
end
