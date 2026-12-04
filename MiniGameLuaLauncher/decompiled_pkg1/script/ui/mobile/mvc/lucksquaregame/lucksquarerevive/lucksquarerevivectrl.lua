local LuckSquareReviveCtrl = Class("LuckSquareReviveCtrl", ClassList.UIBaseCtrl)
local LuckSquare_adposition2 = 33

function LuckSquareReviveCtrl:Create(param)
  return ClassList.LuckSquareReviveCtrl.new(param)
end

function LuckSquareReviveCtrl:Init(param)
  self.itemSize = {width = 110, height = 110}
  self.fScale = 1
  self.bAdd = true
end

function LuckSquareReviveCtrl:Start()
end

function LuckSquareReviveCtrl_OnLoad()
  this:setUpdateTime(0.05)
end

function LuckSquareReviveCtrl:OnUpdate()
  local width = 160
  local height = 75
  local lang = get_game_lang()
  if lang == GameEnum.eLang.eTW or lang == GameEnum.eLang.eJPN then
    width = 86
  end
  local costReviveBtn = getglobal("LuckSquareReviveLayer1CostReviveBtnRestIcon")
  local adReviveBtn = getglobal("LuckSquareReviveLayer1WatchAdReviveBtnRestIcon")
  local max = 1.05
  local min = 1
  if self.bAdd then
    self.fScale = math.min(max, self.fScale + 0.005)
    if max == self.fScale then
      self.bAdd = false
    end
  else
    self.fScale = math.max(min, self.fScale - 0.005)
    if min == self.fScale then
      self.bAdd = true
    end
  end
  if costReviveBtn:IsShown() then
    costReviveBtn:SetSize(self.fScale * width, self.fScale * height)
  end
  if adReviveBtn:IsShown() then
    adReviveBtn:SetSize(self.fScale * width, self.fScale * height)
  end
end

function LuckSquareReviveCtrl:Refresh()
  self:UpdateRewardListview()
  LuckSquare_ReportEvent("LUCK_BOX_REVIVE", "-", "view")
  local position_id = LuckSquare_adposition2
  if IsAdUseNewLogic(position_id) then
    GetInst("AdService"):IsAdCanShow(position_id, function(result, ad_info)
      if result then
        StatisticsADNew("show", position_id)
        GetInst("AdService"):Ad_Show(position_id)
        LuckSquare_ReportEvent("LUCK_BOX_REVIVE", "ad_revive_button", "view")
        local ctrl = GetInst("UIManager"):GetCtrl("LuckSquareRevive")
        if ctrl then
          ctrl.view:UpdateView(ctrl.model:GetIncomingParam(), true)
          AD_StandReportEventShow(0, position_id)
        end
      else
        local ctrl = GetInst("UIManager"):GetCtrl("LuckSquareRevive")
        if ctrl then
          ctrl.view:UpdateView(ctrl.model:GetIncomingParam(), false)
        end
      end
    end)
  elseif t_ad_data.canShow(position_id, nil, true) then
    local curWatchADType, id = t_ad_data.getWatchADIDAndType(position_id)
    statisticsGameEventNew(1300, id or "", position_id, "", "", "", GetCurrentCSRoomId())
    LuckSquare_ReportEvent("LUCK_BOX_REVIVE", "ad_revive_button", "view")
    self.view:UpdateView(self.model:GetIncomingParam(), true)
    AD_StandReportEventShow(0, position_id)
  else
    self.view:UpdateView(self.model:GetIncomingParam(), false)
  end
end

function LuckSquareReviveCtrl:CloseBtn_OnClick()
  GetInst("UIManager"):Close(self.define.uiName)
  GetInst("UIManager"):Close("LuckSquareGame")
  LuckSquare_ReportEvent("LUCK_BOX_REVIVE", "give_up_revive", "click")
end

function LuckSquareReviveCtrl:UpdateRewardListview()
  local list = self.view:getRewardList()
  if #self.model:getItemDataTbl() > 0 then
    list:Show()
    list:setCurOffsetX(0)
    local listWidth = list:GetRealWidth2()
    local listHeight = list:GetRealHeight2()
    list:initData(math.max(listWidth, self.itemSize.width * #self.model:getItemDataTbl()), listHeight, 1, #self.model:getItemDataTbl())
  else
    list:Hide()
  end
end

function LuckSquareReviveRewardList_tableCellAtIndex(tableView, index)
  local ctrl = GetInst("UIManager"):GetCtrl("LuckSquareRevive")
  local itemdata = ctrl.model:getItemDataTbl()[index + 1]
  local templateName = "LuckSquareGetItemTemplate"
  local cell, uiidx = tableView:dequeueCell(0, templateName)
  if not cell then
    local itemName = table.concat({
      "LuckSquareReviveRewardList",
      "Item",
      uiidx
    })
    cell = UIFrameMgr:CreateFrameByTemplate("Frame", itemName, templateName, "LuckSquareReviveRewardList")
    cell:SetSize(ctrl.itemSize.width, ctrl.itemSize.height)
  end
  ctrl.view:UpdateCell(cell, itemdata)
  cell:Show()
  return cell
end

function LuckSquareReviveRewardList_numberOfCellsInTableView(tableView)
  local ctrl = GetInst("UIManager"):GetCtrl("LuckSquareRevive")
  return #ctrl.model:getItemDataTbl()
end

function LuckSquareReviveRewardList_tableCellSizeForIndex(tableView, index)
  local ctrl = GetInst("UIManager"):GetCtrl("LuckSquareRevive")
  local list = ctrl.view:getRewardList()
  local listWidth = math.max(list:GetRealWidth2(), ctrl.itemSize.width * #ctrl.model:getItemDataTbl())
  local cellWidth = ctrl.itemSize.width
  local cellHeight = ctrl.itemSize.height
  local pox = listWidth / 2 + (index - #ctrl.model:getItemDataTbl() / 2 + 0.5) * cellWidth - cellWidth / 2
  return pox, 0, cellWidth, cellHeight
end

function LuckSquareReviveRewardList_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function LuckSquareReviveCtrl:CostRevive_OnClicked()
  local data = self.model:GetIncomingParam()
  LuckSquare_ReportEvent("LUCK_BOX_REVIVE", "currency_button", "click", {
    standby1 = data.minibean_resurrection_times
  })
  local cost = ns_luck_square_config.resurrection_item_num
  local state = CheckMiniBean(cost)
  if state == 0 then
    ShowGameTips(GetS(4775))
    LuckSquare_ReportEvent("LUCK_BOX_REVIVE", "currency_button", "purchase_failed", {
      standby1 = data.minibean_resurrection_times
    })
    return
  elseif 1 < state then
    LuckSquare_ReportEvent("LUCK_BOX_REVIVE", "currency_button", "purchase_failed", {
      standby1 = data.minibean_resurrection_times
    })
    return
  end
  self:RequestWatchAdRevive(2)
end

function LuckSquareReviveCtrl:RequestGiveUpGame()
  local function get_luck_square_give_up_game_CallBack(ret)
    ShowLoadLoopFrame(false)
    
    if ret and ret.ret == 0 and ret.data then
      GetInst("UIManager"):Close(self.define.uiName)
      GetInst("UIManager"):Open("LuckSquareGameOver")
    elseif ret then
      ShowGameTips(GetS(ret.ret))
    end
  end
  
  ShowLoadLoopFrame(true, "func:LuckSquareReviveCtrl:RequestGiveUpGame")
  local temp_url = g_http_root .. "miniw/welfare?"
  local reqParams = {
    act = "lucky_block_destory_reward"
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  temp_url = temp_url .. paramStr .. "&md5=" .. md5
  ns_http.func.rpc(temp_url, get_luck_square_give_up_game_CallBack, nil, nil, false, true)
end

function LuckSquareReviveCtrl:GiveUpGame_OnClicked()
  self:RequestGiveUpGame()
  self:StandbyGiveUp()
end

function LuckSquareReviveCtrl:RequestWatchAdReviveCB(ret, nType)
  print("LuckSquareReviveCtrl:RequestWatchAdReviveCB ret", ret)
  ShowLoadLoopFrame(false)
  if ret and ret.ret == 0 and ret.data then
    local data = self.model:GetIncomingParam()
    LuckSquare_ReportEvent("LUCK_BOX_REVIVE", "currency_button", "purchase_succeed", {
      standby1 = nType == 1 and data.ad_resurrection_times or data.minibean_resurrection_times
    })
    if data.watchAdReviveCallBack then
      data.watchAdReviveCallBack(ret, nType)
    end
    GetInst("UIManager"):Close(self.define.uiName)
  elseif ret then
    ShowGameTips(GetS(ret.ret))
  end
end

function LuckSquareReviveCtrl:RequestWatchAdRevive(nType)
  self:StandbyRetry(nType)
  ShowLoadLoopFrame(true, "func:LuckSquareReviveCtrl:RequestWatchAdRevive")
  local temp_url = g_http_root .. "miniw/welfare?"
  local reqParams = {
    act = "lucky_block_delete_monkey",
    type = nType
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  temp_url = temp_url .. paramStr .. "&md5=" .. md5
  ns_http.func.rpc(temp_url, function(ret)
    self:RequestWatchAdReviveCB(ret, nType)
  end, nil, nil, false, true)
end

function LuckSquareReviveCtrl:WatchAdRevive_OnClicked()
  local data = self.model:GetIncomingParam()
  if data.ad_resurrection_times > 0 then
    local position_id, isLoaded = LuckSquare_adposition2
    if IsAdUseNewLogic(position_id) then
      isLoaded = ad_data_new.getAdLoadStatus(position_id)
    else
      isLoaded = t_ad_data.getAdLoadStatus(position_id)
    end
    if isLoaded then
      OnReqWatchADLuckSquarePlayAd(position_id, nil, {
        click = function()
          AD_StandReportEventShow(0, position_id, true)
          LuckSquare_ReportEvent("LUCK_BOX_REVIVE", "ad_revive_button", "click", {
            standby1 = data.ad_resurrection_times
          })
        end,
        ad_play = function()
          LuckSquare_ReportEvent("LUCK_BOX_REVIVE", "ad_revive_button", "ad_play", {
            standby1 = data.ad_resurrection_times
          })
        end,
        ad_complete = function()
          LuckSquare_ReportEvent("LUCK_BOX_REVIVE", "ad_revive_button", "ad_complete", {
            standby1 = data.ad_resurrection_times
          })
        end
      })
    else
      ShowGameTips(GetS(4977))
    end
  end
end

function LuckSquareReviveCtrl:StandbyRetry(costType)
  if not GetInst("MiniUIManager"):IsShown("activityCenterMainPage") then
    return
  end
  local reportInfo = {act_id = 4, standby1 = costType}
  standReportEvent("21", "NEW_ACTIVITY_CENTER_DAILY_ACT", "MiniGameRetry", "click", reportInfo)
end

function LuckSquareReviveCtrl:StandbyGiveUp()
  if not GetInst("MiniUIManager"):IsShown("activityCenterMainPage") then
    return
  end
  local reportInfo = {act_id = 4}
  standReportEvent("21", "NEW_ACTIVITY_CENTER_DAILY_ACT", "MiniGameGiveUp", "click", reportInfo)
end

return LuckSquareReviveCtrl
