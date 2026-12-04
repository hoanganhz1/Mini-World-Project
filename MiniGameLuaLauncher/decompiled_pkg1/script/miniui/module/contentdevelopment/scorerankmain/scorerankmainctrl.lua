local ScoreRankMainCtrl = Class("ScoreRankMainCtrl", ClassList.UIBaseCtrl)

function ScoreRankMainCtrl:Create(param)
  return ClassList.ScoreRankMainCtrl.new(param)
end

function ScoreRankMainCtrl:Init(param)
end

function ScoreRankMainCtrl:Start()
  local extra = {
    cid = tostring(G_GetFromMapid())
  }
  standReportEvent("411", "MINICLUB_LIST", "-", "view", extra)
end

function ScoreRankMainCtrl:Refresh()
  local dataList = self.model:getPlayScoreList()
  if dataList == nil or #dataList == 0 then
    return
  end
  self.view:RefreshRankList(dataList)
end

function ScoreRankMainCtrl:Reset()
end

function ScoreRankMainCtrl:FGUIHandleEvent(eventName)
end

function ScoreRankMainCtrl:M_closeBtnClick(obj, context)
  local extra = {
    cid = tostring(G_GetFromMapid())
  }
  standReportEvent("411", "MINICLUB_LIST", "Close", "click", extra)
  self.view:CloseRankUI()
end

function ScoreRankMainCtrl:M_rankListItemRenderer(comp, idx, obj)
  self.view:RankListItemRenderer(comp, idx, obj)
end
