local NationalCreateFestivalCtrl = Class("NationalCreateFestivalCtrl", ClassList.UIBaseCtrl)

function NationalCreateFestivalCtrl:Create(param)
  return ClassList.NationalCreateFestivalCtrl.new(param)
end

function NationalCreateFestivalCtrl:Init(param)
  self.super:Init(param)
  self.comeFrom = 1
  if param and param.comeFrom and tonumber(param.comeFrom) then
    self.comeFrom = tonumber(param.comeFrom)
  end
  self.activityTitle = {
    GetS(800521),
    GetS(800522),
    GetS(800523),
    GetS(800524),
    GetS(800525),
    GetS(800526)
  }
  self.define.config_task = {}
  self.define.config_store = {}
  local config_task = GetInst("NationalCreateFestivalMgr").config_task
  if config_task and type(config_task) == "table" then
    self.define.config_task = config_task
  end
  local config_store = GetInst("NationalCreateFestivalMgr").config_store
  if config_store and type(config_store) == "table" then
    self.define.config_store = config_store
  end
  self.needShowRewards = {}
  self.define.CurUiStage = nil
end

function NationalCreateFestivalCtrl:Start()
  self.super:Start()
  self.view:InitView()
  local stageInfo = GetInst("NationalCreateFestivalMgr"):GetStageInfo()
  local stage = 1
  stage = stageInfo.stage == 4 and 2 or 3
  local comeFrom = self.comeFrom
  local exData = {standby1 = stage, standby2 = comeFrom}
  standReportEvent(9813, "MINI_COMPETION_ANNUAL", "-", "view", exData)
  exData = {standby1 = stage}
  standReportEvent(9813, "MINI_COMPETION_ANNUAL", "GameCenter", "view", exData)
  GetInst("NationalCreateFestivalMgr"):checkSubmibUpdateMapTask()
  self:ReqData()
end

function NationalCreateFestivalCtrl:Refresh()
  self.super:Refresh()
end

function NationalCreateFestivalCtrl:Reset()
  self.super:Reset()
end

function NationalCreateFestivalCtrl:FGUIHandleEvent(eventName)
end

function NationalCreateFestivalCtrl:CheckUiStage()
  if self.define.CurUiStage then
    local curStageUi = self.define.CurUiStage
    local param = GetInst("NationalCreateFestivalMgr"):GetStageInfo()
    if param.stage ~= curStageUi then
      local txt = "\227\128\144" .. self.activityTitle[curStageUi] .. "\227\128\145" .. GetS(800541)
      ShowGameTips(txt)
    end
    return param.stage == curStageUi
  end
  return
end

function NationalCreateFestivalCtrl:ReqData()
  GetInst("NationalCreateFestivalService"):ReqTaskInfo(function(data)
    self:UpdateTaskData(data)
  end)
  GetInst("NationalCreateFestivalService"):ReqGoodsInfo(function(data)
    self:UpdateGoodsData(data)
  end)
end

function NationalCreateFestivalCtrl:BtnCloseClick(obj, context, noOpenMiniLobby)
  GetInst("MiniUIManager"):CloseUI("NationalCreateFestivalAutoGen")
  if self.comeFrom == 2 then
    noOpenMiniLobby = true
  end
  if not noOpenMiniLobby then
    ShowMiniLobby()
  end
end

function NationalCreateFestivalCtrl:BtnChannel1Click(obj, context)
  if not self:CheckUiStage() then
    self.view:ChangeStage()
    return
  end
  local stageUrl = GetInst("NationalCreateFestivalMgr").stageUrl
  if stageUrl and stageUrl.url_2 then
    open_http_link(stageUrl.url_2)
  end
  standReportEvent(9813, "MINI_COMPETION_ANNUAL", "GeneralCreator", "click")
end

function NationalCreateFestivalCtrl:BtnChannel2Click(obj, context)
  if not self:CheckUiStage() then
    self.view:ChangeStage()
    return
  end
  local stageUrl = GetInst("NationalCreateFestivalMgr").stageUrl
  if stageUrl and stageUrl.url_1 then
    open_http_link(stageUrl.url_1)
  end
  standReportEvent(9813, "MINI_COMPETION_ANNUAL", "TopCreator", "click")
end

function NationalCreateFestivalCtrl:BtnContributeClick(obj, context)
  if not self:CheckUiStage() then
    self.view:ChangeStage()
    return
  end
  if self.comeFrom == 2 then
    ShowGameTips(GetS(800545))
    return
  end
  self:GotoContribute()
  standReportEvent(9813, "MINI_COMPETION_ANNUAL", "Apply", "click")
end

function NationalCreateFestivalCtrl:BtnToHallClick(obj, context)
  if not self:CheckUiStage() then
    self.view:ChangeStage()
    return
  end
  if self.comeFrom == 2 then
    ShowGameTips(GetS(800545))
    return
  end
  self:BtnCloseClick()
  local jumpInfo = GetInst("NationalCreateFestivalMgr").jumpInfo
  if jumpInfo.action then
    g_jump_ui_switch[jumpInfo.action](jumpInfo.params)
  end
  local exData = {standby1 = 1}
  standReportEvent(9813, "MINI_COMPETION_ANNUAL", "GameCenter", "click", exData)
end

function NationalCreateFestivalCtrl:BtnGoToHallClick(obj, context)
  if not self:CheckUiStage() then
    self.view:ChangeStage()
    return
  end
  if self.comeFrom == 2 then
    ShowGameTips(GetS(800545))
    return
  end
  self:BtnCloseClick()
  local jumpInfo = GetInst("NationalCreateFestivalMgr").jumpInfo
  if jumpInfo.action then
    g_jump_ui_switch[jumpInfo.action](jumpInfo.params)
  end
  local stageInfo = GetInst("NationalCreateFestivalMgr"):GetStageInfo()
  local stage = stageInfo.stage == 4 and 2 or 3
  local exData = {standby1 = stage}
  standReportEvent(9813, "MINI_COMPETION_ANNUAL", "GameCenter", "click", exData)
end

function NationalCreateFestivalCtrl:BtnEnterClick(obj, context)
  if not self:CheckUiStage() then
    self.view:ChangeStage()
    return
  end
  local stageUrl = GetInst("NationalCreateFestivalMgr").stageUrl
  if stageUrl and stageUrl.url_3 then
    open_http_link(stageUrl.url_3)
  end
  standReportEvent(9813, "MINI_COMPETION_ANNUAL", "Result", "click")
end

function NationalCreateFestivalCtrl:BtnBroadClick(obj, context)
  if not self:CheckUiStage() then
    self.view:ChangeStage()
    return
  end
  local stageUrl = GetInst("NationalCreateFestivalMgr").stageUrl
  if stageUrl then
    if stageUrl.url_5 then
      open_http_link(stageUrl.url_5)
    elseif stageUrl.url_4 then
      open_http_link(stageUrl.url_4)
    end
    standReportEvent(9813, "MINI_COMPETION_ANNUAL", "Live", "click")
  end
end

function NationalCreateFestivalCtrl:SpreadBtnClick(obj, context)
  if not self:CheckUiStage() then
    self.view:ChangeStage()
    return
  end
  if self.view.widgets.spreadPanel:isVisible() then
    self.view.widgets.spreadBtn:getController("c1"):setSelectedIndex(0)
    self.view:showSpreadPanel(false)
    standReportEvent(9813, "MINI_COMPETION_TASK", "Competition", "click")
  else
    self.view.widgets.spreadBtn:getController("c1"):setSelectedIndex(1)
    self.view:showSpreadPanel(true)
    standReportEvent(9813, "MINI_COMPETION_ANNUAL", "Task", "click")
    standReportEvent(9813, "MINI_COMPETION_TASK", "-", "view")
  end
end

function NationalCreateFestivalCtrl:TabTaskClick(obj, context)
  if not self:CheckUiStage() then
    self.view:ChangeStage()
    return
  end
  self.view.widgets.spreadTabCtrl:setSelectedIndex(0)
end

function NationalCreateFestivalCtrl:TabShopClick(obj, context)
  if not self:CheckUiStage() then
    self.view:ChangeStage()
    return
  end
  self.view.widgets.spreadTabCtrl:setSelectedIndex(1)
end

function NationalCreateFestivalCtrl:TaskListClickItem(obj, context)
end

function NationalCreateFestivalCtrl:TaskListItemRenderer(comp, idx, obj)
  local objItem = tolua.cast(obj, "miniui.GComponent")
  local configTask = self.define.config_task[idx + 1]
  local itemData = self.model:GetTaskDataByByTaskId(configTask.taskId)
  self.view:UpdateTaskItem(objItem, itemData, idx + 1)
end

function NationalCreateFestivalCtrl:GoodsListClickItem(obj, context)
end

function NationalCreateFestivalCtrl:GoodsListItemRenderer(comp, idx, obj)
  local objItem = tolua.cast(obj, "miniui.GComponent")
  local itemData = self.model:GetGoodDataByIndex(idx + 1)
  self.view:UpdateGoodItem(objItem, itemData, idx + 1)
end

function NationalCreateFestivalCtrl:BtnRuleClick(obj, context)
  if not self:CheckUiStage() then
    self.view:ChangeStage()
    return
  end
  self.view:showRulePanel(true)
  local stageInfo = GetInst("NationalCreateFestivalMgr"):GetStageInfo()
  local stage = 1
  stage = stageInfo.stage == 4 and 2 or 3
  local exData = {standby1 = stage}
  standReportEvent(9813, "MINI_COMPETION_ANNUAL", "Rule", "click", exData)
end

function NationalCreateFestivalCtrl:BtnRuleCloseClick(obj, context)
  if not self:CheckUiStage() then
    self.view:ChangeStage()
    return
  end
  self.view:showRulePanel(false)
end

function NationalCreateFestivalCtrl:Btn_confirmClick(obj, context)
  if not self:CheckUiStage() then
    self.view:ChangeStage()
    return
  end
  self:checkContinueShowReward()
end

function NationalCreateFestivalCtrl:Btn_CloseGainAwardClick(obj, context)
  if not self:CheckUiStage() then
    self.view:ChangeStage()
    return
  end
  self:checkContinueShowReward()
end

function NationalCreateFestivalCtrl:SortList(serverData)
  table.sort(self.define.config_task, function(a, b)
    local statusA = 0
    local statusB = 0
    for key, value in pairs(serverData.tasks) do
      if key == a.taskId then
        statusA = value.status
      elseif key == b.taskId then
        statusB = value.status
      end
    end
    if statusA == statusB then
      return a.taskId < b.taskId
    elseif statusA == 1 then
      return true
    elseif statusB == 1 then
      return false
    elseif statusA == 2 then
      return false
    elseif statusB == 2 then
      return true
    end
    return false
  end)
end

function NationalCreateFestivalCtrl:UpdateTaskData(data)
  if tolua.isnull(self.view.root) then
    return
  end
  self.view:SetMyExchangeNum(tonumber(data.exchange_num))
  self:SortList(data)
  self.model:SetTaskData(data)
  self.view.widgets.taskList:setNumItems(#self.define.config_task)
end

function NationalCreateFestivalCtrl:UpdateGoodsData(data)
  self.view:SetMyExchangeNum(tonumber(data.exchange_num))
  self.model:SetGoodsData(data)
  self.view.widgets.goodsList:setNumItems(#self.define.config_store)
end

function NationalCreateFestivalCtrl:ClickBtnGain(status, idx)
  if not self:CheckUiStage() then
    self.view:ChangeStage()
    return
  end
  local configTask = self.define.config_task[idx]
  local itemData = self.model:GetTaskDataByIndex(idx)
  local exData = {
    standby1 = configTask.taskId,
    standby2 = configTask.daily and 1 or 2
  }
  if status == 1 then
    GetInst("NationalCreateFestivalService"):SendClickGainAward(configTask.taskId, function(ret)
      if ret then
        local data = {}
        data.award_num = ret.award_num
        data.exchange_num = ret.exchange_num
        data.tasks = ret.tasks
        self:UpdateTaskData(data)
        if ret.bonus then
          local rewardItems = ret.bonus.items or {}
          if ret.bonus.share and #ret.bonus.share > 0 then
            for key, value in pairs(ret.bonus.share) do
              table.insert(rewardItems, value)
            end
          end
          if 0 < #rewardItems then
            self.view:SetGainAwardPanelData(rewardId, rewardItems[1].num)
            self.view:showGainAwardPanel(true)
          end
        end
      end
    end)
    standReportEvent(9813, "MINI_COMPETION_TASK", "Accept", "click", exData)
  else
    if self.comeFrom == 2 then
      ShowGameTips(GetS(800545))
      return
    end
    local taskEvent = GetInst("NationalCreateFestivalMgr").Task_Event
    local itemConfig = configTask
    if itemConfig.event == taskEvent.Task031 or itemConfig.event == taskEvent.Task007 then
      self:BtnCloseClick()
      JumpToLocalMap()
    elseif itemConfig.event == taskEvent.Task040 then
      self:GotoContribute()
    end
    standReportEvent(9813, "MINI_COMPETION_TASK", "Goto", "click", exData)
  end
end

function NationalCreateFestivalCtrl:ClickBtnExchange(param)
  if not self:CheckUiStage() then
    self.view:ChangeStage()
    return
  end
  GetInst("NationalCreateFestivalService"):SendClickExchange(param, function(ret)
    if ret then
      self.view:SetMyExchangeNum(tonumber(ret.num))
      self.needShowRewards = ret.t_goods or {}
      self:checkContinueShowReward()
      GetInst("NationalCreateFestivalService"):ReqGoodsInfo(function(data)
        self:UpdateGoodsData(data)
      end)
    end
  end)
end

function NationalCreateFestivalCtrl:checkContinueShowReward()
  if #self.needShowRewards > 0 then
    local v = self.needShowRewards[1]
    self.view:SetGainAwardPanelData(v.id, v.num, true)
    self.view:showGainAwardPanel(true)
    table.remove(self.needShowRewards, 1)
  else
    self.view:showGainAwardPanel(false)
  end
end

function NationalCreateFestivalCtrl:GotoContribute()
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common_comp",
    "miniui/miniworld/c_miniwork",
    "miniui/miniworld/common"
  })
  GetInst("MiniUIManager"):OpenUI("MapUploadDetails", "miniui/miniworld/newMapUpload", "MapUploadDetailsAutoGen", {selectFestival = true, filterType = "NOT_UPLOAD"})
end
