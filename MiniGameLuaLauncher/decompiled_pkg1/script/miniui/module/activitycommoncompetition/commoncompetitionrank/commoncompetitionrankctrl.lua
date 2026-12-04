local CommonCompetitionRankCtrl = Class("CommonCompetitionRankCtrl", ClassList.UIBaseCtrl)

function CommonCompetitionRankCtrl:Create(param)
  return ClassList.CommonCompetitionRankCtrl.new(param)
end

function CommonCompetitionRankCtrl:Init(param)
end

function CommonCompetitionRankCtrl:Start()
  self.super:Start()
  self.view:Start()
  if not self.schedulerKey then
    self.schedulerKey = GetInst("MiniUIScheduler"):regGloabel(function()
      self.view:DoUpdate()
    end, 60, nil, nil, false)
  end
end

function CommonCompetitionRankCtrl:Refresh()
  local inCommingParam = self.model:getIncomingParam()
  local rank = inCommingParam.param and inCommingParam.param.rank or {}
  local count = self:getCustomTableSize(rank)
  self.view:refresh(count)
  local pvpRankConfigs = GetInst("CommonCompetitionManager"):getCachePvpRankConfigData()
  if inCommingParam and inCommingParam.param and inCommingParam.param.self and type(inCommingParam.param.self) == "table" then
    self.view:updateRankOwnInfoView(inCommingParam.param.self)
  end
  self:refreshRankInfo()
end

function CommonCompetitionRankCtrl:getCustomTableSize(data)
  local len = 0
  if data then
    for k, v in pairs(data) do
      len = len + 1
    end
  end
  return len
end

function CommonCompetitionRankCtrl:rank_Control_Jump(obj, context, index)
  self.view.widgets.ctrl_mainUI:setSelectedIndex(index)
end

function CommonCompetitionRankCtrl:holly_Page_Refresh(obj, context, index)
end

function CommonCompetitionRankCtrl:Reset()
end

function CommonCompetitionRankCtrl:Btn_CloseRankUI(obj, context)
  GetInst("MiniUIManager"):CloseUI("CommonCompetitionRankAutoGen", false)
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    self.schedulerKey = nil
  end
end

function CommonCompetitionRankCtrl:FGUIHandleEvent(eventName)
end

function CommonCompetitionRankCtrl:Rank_ListViewItemRenderer(comp, idx, cell)
  idx = idx + 1
  local info = self.model:getRankInfoById(idx)
  local item = tolua.cast(cell, "miniui.GButton")
  self.view:UpdateRankListCellAtIndex(cell, idx, info)
  local name_click = item:getChild("name_click")
  GetInst("MiniUIEventDispatcher"):addEventListener(name_click, UIEventType_Click, function(obj, context)
    GetInst("CommonCompetitionManager"):showPlayerCenterInfo(info.uin)
    local cfg = CanViewActivity:GetCfgById(1082)
    local actId = CanViewActivity:GetCfgJumpUrl(cfg)
    standReportEvent("93", "RANK_PAGE", "RankInfo", "click", {
      act_id = actId,
      object_uin = info.uin,
      standby1 = idx
    })
    standReportEvent("93", "RankInfo_Popup", "-", "view", {
      act_id = actId,
      object_uin = info.uin,
      standby1 = idx
    })
  end)
end

function CommonCompetitionRankCtrl:refreshRankInfo()
  threadpool:work(function()
    local configUrls = GetInst("CommonCompetitionManager"):getPvpConfigUrl()
    local postStr = GetInst("CommonCompetitionManager"):generateActServerParam(1)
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
          if ret.data.reward_query and ret.data.reward_query.code == ErrorCode.OK then
            rankOwnInfoData.hasreward = ret.data.reward_query.data or {}
          end
          if ret.data.rank_get and ret.data.rank_get.code == ErrorCode.OK then
            rankOwnInfoData.rank = ret.data.rank_get.data or {}
          end
          if ret.data.get_limit and ret.data.get_limit.code == ErrorCode.OK then
            rankOwnInfoData.pvplimit = ret.data.get_limit.data or {}
          end
          local tmpData = GetInst("CommonCompetitionManager"):getRankOwnInfoData()
          if tmpData and tmpData.hasreward then
            rankOwnInfoData.hasreward = tmpData.hasreward
          end
          rankOwnInfoData = GetInst("CommonCompetitionManager"):sortCacheRankInfo(rankOwnInfoData)
          GetInst("CommonCompetitionManager"):setRankOwnInfoData(rankOwnInfoData)
          self.model:setIncomingParam({param = rankOwnInfoData})
          self.view:updateRankOwnInfoView(rankOwnInfoData.self)
          self.view:refresh(#rankOwnInfoData.rank)
        end
      end
    end
    
    GetInst("CommonCompetitionManager"):pullDataByPost(configUrls, postStr, callback, true)
  end)
end

function CommonCompetitionRankCtrl:RewardGroup_ListRewardItemRenderer(comp, idx, cell)
  idx = idx + 1
  local info = GetInst("CommonCompetitionManager"):getRewardDescList(idx) or {}
  self.view:UpdateRewardListCellAtIndex(cell, idx, info)
end

function CommonCompetitionRankCtrl:Rank_ListViewItemResource(idx)
  local luaidx = idx + 1
  if luaidx == 1 then
    return "ui://activity_commonCompetition_main/list_frame_first_comp"
  elseif luaidx == 2 then
    return "ui://activity_commonCompetition_main/list_frame_second_comp"
  elseif luaidx == 3 then
    return "ui://activity_commonCompetition_main/list_frame_third_comp"
  else
    return "ui://activity_commonCompetition_main/list_frame_other_comp"
  end
end

function CommonCompetitionRankCtrl:RewardGroup_ListRewardItemResource(idx)
  local luaidx = idx + 1
  return "ui://activity_commonCompetition_main/frame_proplist"
end
