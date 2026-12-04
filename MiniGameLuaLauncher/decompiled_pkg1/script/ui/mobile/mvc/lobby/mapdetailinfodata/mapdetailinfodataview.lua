local MapDetailInfoDataView = Class("MapDetailInfoDataView", ClassList.UIBaseView)

function MapDetailInfoDataView:Create(param)
  return ClassList.MapDetailInfoDataView.new(param)
end

function MapDetailInfoDataView:Init(param)
end

function MapDetailInfoDataView:Refresh(data)
  self:UpdateTabContent(data.incomingParam)
end

function MapDetailInfoDataView:UpdateTabContent(data)
  self.contentPanel = self:GetChild("ContentPanel")
  self:GetChild("DataInfoNewDownloadNum", self.contentPanel):SetText("" .. data.yesterday_download_count)
  self:GetChild("DataInfoScoreNum", self.contentPanel):SetText(data.star .. GetS(32073))
  local totalInfo = self:GetChild("TotalInfo", self.dataTab)
  self:GetChild("DataTotalInfoDownloadNum", self.contentPanel):SetText("" .. data.download_count)
  local commentNum = GetInst("CommentSystemService"):GetCommentTotal()
  self:GetChild("DataTotalInfoCommentNum", self.contentPanel):SetText("" .. commentNum)
  self:GetChild("DataTotalInfoConnoisseurRecommendNum", self.contentPanel):SetText(data.push_up3 .. GetS(32074))
  self:GetChild("DataTotalInfoCommonRecommendNum", self.contentPanel):SetText(data.push_up1 .. GetS(32074))
  self:GetChild("DataTotalInfoThrowBlockNum", self.contentPanel):SetText("" .. data.total)
  local curSvrTime = AccountManager:getSvrTime()
  local statisticInfo = self:GetChild("DataStatisticInfo", self.contentPanel)
  self:GetChild("Desc", statisticInfo):SetText(GetS(32056, os.date("%Y.%m.%d", curSvrTime)))
end
