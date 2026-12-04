local FeedBannerModel = Class("FeedBannerModel")
local instance

function FeedBannerModel:GetInst()
  if instance == nil then
    instance = ClassList.FeedBannerModel.instance()
  end
  return instance
end

function FeedBannerModel:InitModel(param)
  self.feedData = {}
end

function FeedBannerModel:MergeFeedPageData(data)
  if not data then
    return
  end
  local cur_feedVer = self.feedData.version
  local data_feedVer = data.version
  if cur_feedVer == data_feedVer then
    local curPage = self:GetFeedListPage()
    local data_curPage = data.page_curr
    if curPage + 1 == data_curPage then
      local feeds = data.feeds
      if 0 < #feeds then
        self.feedData.page_curr = data_curPage
        for i = 1, #feeds do
          table.insert(self.feedData.feeds, feeds[i])
        end
      end
    end
  else
    print("sundy----->>>MergeFeedPageData", data)
    self.feedData = data
    if self.feedData.page_curr and self.feedData.page_curr ~= 1 then
      self.feedData.page_curr = 1
    end
  end
  self:DealOrigData()
end

function FeedBannerModel:DealOrigData()
  local orig = self.feedData.feeds
  local canShows = {}
  for i = 1, #orig do
    local item = orig[i]
    local checkParam = {
      version_min = item.min_version,
      version_max = item.max_version,
      start_time = item.start_time,
      end_time = item.final_time,
      apiids_no = close_env
    }
    if check_apiid_ver_conditions(checkParam) then
      table.insert(canShows, item)
    end
  end
  self.feedData.canShowFeeds = canShows
end

function FeedBannerModel:GetFeedListVersion(key)
  return self:GetFeedListKeyData("version")
end

function FeedBannerModel:GetFeedListKeyData(key)
  return self.feedData[key]
end

function FeedBannerModel:GetFeedListData()
  return self:GetFeedListKeyData("canShowFeeds") or {}
end

function FeedBannerModel:GetFeedListCount()
  local list = self:GetFeedListData()
  return #list
end

function FeedBannerModel:GetFeedListDataByIdx(idx)
  local listdata = self:GetFeedListData()
  return listdata[idx]
end

function FeedBannerModel:GetFeedListPage()
  local page = self:GetFeedListKeyData("page_curr") or 1
  return page
end

function FeedBannerModel:GetFeedListTotlePage()
  local page = self:GetFeedListKeyData("page_total") or 1
  return page
end
