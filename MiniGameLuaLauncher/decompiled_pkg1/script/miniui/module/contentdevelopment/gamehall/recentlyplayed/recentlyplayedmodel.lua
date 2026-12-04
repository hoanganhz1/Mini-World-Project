local RecentlyPlayedModel = Class("RecentlyPlayedModel", ClassList.UIBaseModel)

function RecentlyPlayedModel:Create(param)
  return ClassList.RecentlyPlayedModel.new(param)
end

function RecentlyPlayedModel:Init(param)
  self.super:Init(param)
  self.showTabData = {}
  self.curPage = 0
end

function RecentlyPlayedModel:GetShowTabDataByIdx(idx)
  return self.showTabData[idx]
end

function RecentlyPlayedModel:GetShowTabData()
  return self.showTabData
end

function RecentlyPlayedModel:GetShowTabDataSize()
  return #self.showTabData
end

function RecentlyPlayedModel:ClearShowTabData()
  self.showTabData = {}
end

function RecentlyPlayedModel:SetShowTabData(data)
  self.curPage = self.curPage + 1
  for i, v in ipairs(data) do
    table.insert(self.showTabData, v)
  end
end

function RecentlyPlayedModel:GetPage()
  return self.curPage
end

function RecentlyPlayedModel:SetPage(page)
  self.curPage = page
end

function RecentlyPlayedModel:GetDataIsFinished(pageMode)
  if pageMode == self.define.page_mode.recently then
    return #self.showTabData >= #GetInst("RecentlyDataManager").allTabHistoryData
  elseif pageMode == self.define.page_mode.server then
    return #self.showTabData >= #GetInst("RecentlyDataManager").allTabServerData
  elseif pageMode == self.define.page_mode.littleGame then
    return #self.showTabData >= #GetInst("RecentlyDataManager").allTabLittleGameData
  end
  return true
end
