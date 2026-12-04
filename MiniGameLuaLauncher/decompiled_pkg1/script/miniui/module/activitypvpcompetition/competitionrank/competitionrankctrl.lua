local CompetitionRankCtrl = Class("CompetitionRankCtrl", ClassList.UIBaseCtrl)

function CompetitionRankCtrl:Create(param)
  return ClassList.CompetitionRankCtrl.new(param)
end

function CompetitionRankCtrl:Init(param)
end

function CompetitionRankCtrl:Start()
  self.super:Start()
  self.view:Start()
end

function CompetitionRankCtrl:Refresh()
  local inCommingParam = self.model:getIncomingParam()
  local rank = inCommingParam.param and inCommingParam.param.rank or {}
  local count = self:getCustomTableSize(rank)
  self.view:refreshRankListItemCnt(count)
  if inCommingParam and inCommingParam.param and inCommingParam.param.self and type(inCommingParam.param.self) == "table" then
    self.view:updateRankOwnInfoView(inCommingParam.param.self)
  end
  self:updateRankDataEvyMinute()
end

function CompetitionRankCtrl:updateRankDataEvyMinute()
  self.sendActIdRuleScheduler = GetInst("MiniUIScheduler"):regPrivate(self.view.rootNode, function(dt)
    self:refreshRankInfo()
  end, 60, 100, 0, false)
end

function CompetitionRankCtrl:getCustomTableSize(data)
  local len = 0
  if data then
    for k, v in pairs(data) do
      len = len + 1
    end
  end
  return len
end

function CompetitionRankCtrl:Reset()
  GetInst("MiniUIScheduler"):unreg(self.sendActIdRuleScheduler)
end

function CompetitionRankCtrl:Btn_CloseRankUI(obj, context)
  GetInst("MiniUIManager"):CloseUI("CompetitionRankAutoGen")
end

function CompetitionRankCtrl:FGUIHandleEvent(eventName)
end

function CompetitionRankCtrl:RankListviewClickItem(obj, context)
  print("click rankItem")
end

function CompetitionRankCtrl:Rank_ListViewItemRenderer(comp, idx, cell)
  idx = idx + 1
  local info = self.model:getRankInfoById(idx)
  local item = tolua.cast(cell, "miniui.GButton")
  self.view:UpdateRankListCellAtIndex(cell, idx, info)
  local name_click = item:getChild("name_click")
  GetInst("MiniUIEventDispatcher"):addEventListener(name_click, UIEventType_Click, function(obj, context)
    GetInst("PvpCompetitionManager"):showPlayerCenterInfo(info.uin)
  end)
end

function CompetitionRankCtrl:refreshRankInfo()
  threadpool:work(function()
    local configUrls = GetInst("PvpCompetitionManager"):getPvpConfigUrl()
    local postStr = GetInst("PvpCompetitionManager"):generateActServerParam(2)
    if postStr == "" then
      return
    end
    
    local function callback(retStr)
      if retStr then
        print("resp: ", retStr)
        local ok, ret = pcall(JSON.decode, JSON, retStr)
        if ok and type(ret) == "table" and ret.code == ErrorCode.OK then
          local rankOwnInfoData = {}
          if ret.data.rank_get_self and ret.data.rank_get_self.code == ErrorCode.OK then
            rankOwnInfoData.self = ret.data.rank_get_self.data or {}
          end
          if ret.data.rank_get and ret.data.rank_get.code == ErrorCode.OK then
            rankOwnInfoData.rank = ret.data.rank_get.data or {}
          end
          local tmpData = GetInst("PvpCompetitionManager"):getRankOwnInfoData()
          if tmpData and tmpData.hasreward then
            rankOwnInfoData.hasreward = tmpData.hasreward
          end
          rankOwnInfoData = GetInst("PvpCompetitionManager"):sortCacheRankInfo(rankOwnInfoData)
          local incomingParam = {param = rankOwnInfoData}
          self.model:setIncomingParam(incomingParam)
          GetInst("PvpCompetitionManager"):setRankOwnInfoData(rankOwnInfoData)
          self.view:updateRankOwnInfoView(rankOwnInfoData.self)
          self.view:refreshRankListItemCnt(#rankOwnInfoData.rank)
        end
      end
    end
    
    GetInst("PvpCompetitionManager"):pullDataByPost(configUrls, postStr, callback, true)
  end)
end
