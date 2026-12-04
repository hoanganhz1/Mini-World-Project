local LuckSquareGameCtrl = Class("LuckSquareGameCtrl", ClassList.UIBaseCtrl)
local nUpdateTime = 0.05

function LuckSquareGameCtrl:Create(param)
  return ClassList.LuckSquareGameCtrl.new(param)
end

function LuckSquareGameCtrl:Init(param)
  self.bShowTip = false
  self.define.buffID = {10053, 10057}
end

function LuckSquareGameCtrl:Start()
end

function LuckSquareGameCtrl:CheckTip()
  if self.bShowTip and self.nTipTime then
    self.nTipTime = self.nTipTime - nUpdateTime
    if self.nTipTime <= 0 then
      self.view:HideTip()
      self.bShowTip = false
    end
  end
end

function LuckSquareGameCtrl:MoveAction()
  local boxPosTbl = self.model.boxPosTbl
  local distance = 115
  local speed = 40
  local y = 0
  if self.curSelBoxY then
    self.curSelBoxY = self.curSelBoxY - speed
    y = math.max(self.curSelBoxY, boxPosTbl[self.curSelBoxIdx].y - distance)
    self.view:UpdateBoxPos(self.curSelBoxIdx, {
      x = boxPosTbl[self.curSelBoxIdx].x,
      y = y
    })
  end
  if self.curSelBoxY and y == boxPosTbl[self.curSelBoxIdx].y - distance then
    self.curSelBoxY = nil
  end
  if self.curSelBoxY then
    return true
  else
    return false
  end
end

function LuckSquareGameCtrl:DelayTimeAction()
  if self.delayTime then
    self.delayTime = self.delayTime - nUpdateTime
    if self.delayTime <= 0 then
      self.delayTime = nil
    end
  end
  if self.delayTime then
    return true
  else
    return false
  end
end

function LuckSquareGameCtrl:ShakeAction()
  local max = 10
  local min = -10
  local add = 200
  if self.curSelBoxAngleTbl and self.curSelBoxAngleTbl.shakeNum > 0 then
    if self.curSelBoxAngleTbl.shakeNum == 1 then
      max = 0
      min = 0
    end
    if self.curSelBoxAngleTbl.shakeNum % 2 == 0 then
      self.curSelBoxAngleTbl.angle = math.min(max, self.curSelBoxAngleTbl.angle + add * nUpdateTime)
    else
      self.curSelBoxAngleTbl.angle = math.max(min, self.curSelBoxAngleTbl.angle - add * nUpdateTime)
    end
    self.view:UpdateBoxAngle(self.curSelBoxIdx, self.curSelBoxAngleTbl.angle)
    if self.curSelBoxAngleTbl.angle == max or self.curSelBoxAngleTbl.angle == min then
      self.curSelBoxAngleTbl.shakeNum = self.curSelBoxAngleTbl.shakeNum - 1
    end
  else
    self.curSelBoxAngleTbl = nil
  end
  if self.curSelBoxAngleTbl then
    return true
  else
    return false
  end
end

function LuckSquareGameCtrl:CheckLottery()
  if self.bActionStart and not self:MoveAction() and not self:DelayTimeAction() and not self:ShakeAction() then
    self.bActionStart = false
    local ret = self.ret
    local data = ret.data
    local allRandomItemData = self.model:getAllRandomItemData(self.curSelBoxIdx, data.pick_type, data.item, self.model:getCurLayer())
    threadpool:work(function()
      self.view:ShowSelBoxOpenLight(self.curSelBoxIdx)
      threadpool:wait(0.5)
      self.view:ShowSelBox(allRandomItemData, self.curSelBoxIdx)
      threadpool:wait(0.2)
      self.view:ShowOtherBox(allRandomItemData, self.curSelBoxIdx)
      self.view:ShowDownLight(self.curSelBoxIdx)
      threadpool:wait(1)
      self:HandleLotteryRet()
      self.view:HideMask()
      self.view:ResetAllBox(self.model.boxPosTbl, self.model:getCurLayer())
    end)
  end
end

function LuckSquareGameCtrl_OnLoad()
  this:setUpdateTime(nUpdateTime)
end

function LuckSquareGameCtrl:OnUpdate()
  self:CheckTip()
  self:CheckLottery()
end

function LuckSquareGameCtrl:OnHide()
  self.view:HideMask()
  local getPrayCtrl = GetInst("UIManager"):GetCtrl("LuckSquareGetPray")
  if getPrayCtrl and getPrayCtrl.view.root:IsShown() then
    GetInst("UIManager"):Close("LuckSquareGetPray")
  end
end

function LuckSquareGameCtrl:UpdateRewardListview()
  local list = self.view:getRewardList()
  if #self.model:getItemDataTbl() > 0 then
    list:Show()
    list:setCurOffsetX(0)
    local listWidth = list:GetRealWidth2()
    local listHeight = list:GetRealHeight2()
    list:initData(listWidth, listHeight, 1, #self.model:getItemDataTbl())
  else
    list:Hide()
  end
end

function LuckSquareGameCtrl:UpdateLayer()
  self.view:UpdateLayer(self.model:getCurLayer())
  self.bShowTip = true
  self.nTipTime = 5
end

function LuckSquareGameCtrl:Refresh()
  local gameOverCtrl = GetInst("UIManager"):GetCtrl("LuckSquareGameOver")
  if gameOverCtrl and gameOverCtrl.view.root:IsShown() then
    GetInst("UIManager"):Close("LuckSquareGameOver")
  end
  local getRewardCtrl = GetInst("UIManager"):GetCtrl("LuckSquareGetReward")
  if getRewardCtrl and getRewardCtrl.view.root:IsShown() then
    GetInst("UIManager"):Close("LuckSquareGetReward")
  end
  self:UpdateRewardListview()
  self:UpdateLayer()
  self:UpdateRequestFinishGameBtn()
  self:CheckStatus()
  self.view:ResetAllBox(self.model.boxPosTbl, self.model:getCurLayer())
  self:addBuff()
  self.view:ShowBuff(self.model:getBuff())
end

function LuckSquareGameCtrl:CheckStatus()
  local data = self.model:GetIncomingParam()
  if data.last_pick_type == 1 then
    self:OpenRevive()
  end
end

function LuckSquareGameCtrl:OpenRevive()
  local data = self.model:GetIncomingParam()
  local useitem_revive_cnt = data.useitem_revive_cnt or 0
  local useitem_resurrection_times = ns_luck_square_config.useitem_resurrection_times or 0
  local minibean_resurrection_times = useitem_resurrection_times - useitem_revive_cnt
  local resurrection_times = data.resurrection_times or 0
  local watchad_resurrection_times = ns_luck_square_config.watchad_resurrection_times or 0
  local ad_resurrection_times = watchad_resurrection_times - resurrection_times
  if 0 < minibean_resurrection_times or 0 < ad_resurrection_times then
    GetInst("UIManager"):Open("LuckSquareRevive", {
      minibean_resurrection_times = minibean_resurrection_times,
      ad_resurrection_times = ad_resurrection_times,
      items = self.model:getItemDataTbl(),
      watchAdReviveCallBack = function(ret, ntype)
        self:WatchAdReviveCallBack(ret, ntype)
      end
    })
  else
    GetInst("UIManager"):Open("LuckSquareGameOver")
  end
end

function LuckSquareGameCtrl:CloseBtn_OnClick(isClick)
  if isClick and GetInst("MiniUIManager"):IsShown("activityCenterMainPage") then
    local reportInfo = {
      act_id = 4,
      slot = ClassList.DailyPageNodeModel:GetInst():GetPageIndex("LuckSquare")
    }
    standReportEvent("21", "NEW_ACTIVITY_CENTER_DAILY_ACT", "Close", "click", reportInfo)
  end
  GetInst("UIManager"):Close(self.define.uiName)
end

function LuckSquareGameCtrl:BoxBtn_OnClicked()
  if self.model:getCurLayer() > ns_luck_square_config.max_layer then
    return
  end
  if self.view.mask:IsShown() then
    return
  end
  local idx = this:GetClientID()
  self.curSelBoxIdx = idx
  self.curSelBoxY = self.model.boxPosTbl[idx].y
  self.curSelBoxAngleTbl = {angle = 0, shakeNum = 6}
  self.delayTime = 0.2
  self:RequestStartGame()
  self:StandbyBoxBtn()
end

function LuckSquareGameCtrl:IconBtn_OnClick()
  if arg1 < 0.6 then
    return
  end
  local itemId = this:GetClientUserData(0)
  if 0 < itemId then
    SetMTipsInfo(-1, this:GetName(), true, itemId)
  end
end

function LuckSquareGameCtrl:OnMouseEnter_PC()
  if getglobal("MItemTipsFrame"):IsShown() then
    return
  end
  local itemId = this:GetClientUserData(0)
  if 0 < itemId then
    SetMTipsInfo(-1, this:GetName(), true, itemId)
  end
end

function LuckSquareGameCtrl:OnMouseLeave_PC()
  HideMTipsInfo()
end

function LuckSquareGameRewardList_tableCellAtIndex(tableView, index)
  local ctrl = GetInst("UIManager"):GetCtrl("LuckSquareGame")
  local itemdata = ctrl.model:getItemDataTbl()[index + 1]
  local templateName = "LuckSquareGameItemTemplate"
  local cell, uiidx = tableView:dequeueCell(0, templateName)
  if not cell then
    local itemName = table.concat({
      "LuckSquareGameRewardList",
      "Item",
      uiidx
    })
    cell = UIFrameMgr:CreateFrameByTemplate("Frame", itemName, templateName, "LuckSquareGameRewardList")
    cell:SetPoint("center", "LuckSquareGameRewardList", "center", 0, 0)
  end
  ctrl.view:UpdateCell(cell, itemdata)
  cell:Show()
  return cell
end

function LuckSquareGameRewardList_numberOfCellsInTableView(tableView)
  local ctrl = GetInst("UIManager"):GetCtrl("LuckSquareGame")
  return #ctrl.model:getItemDataTbl()
end

function LuckSquareGameRewardList_tableCellSizeForIndex(tableView, index)
  local ctrl = GetInst("UIManager"):GetCtrl("LuckSquareGame")
  local list = ctrl.view:getRewardList()
  local listWidth = list:GetRealWidth2()
  local cellWidth = 90
  local cellHeight = 112
  local pox = listWidth / 2 + (index - #ctrl.model:getItemDataTbl() / 2 + 0.5) * cellWidth - cellWidth / 2
  return pox, 0, cellWidth, cellHeight
end

function LuckSquareGameRewardList_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function LuckSquareGameCtrl:UpdateRequestFinishGameBtn()
  local btn = getglobal("LuckSquareGameBottomLayerFinishGameBtn")
  local text = getglobal("LuckSquareGameBottomLayerFinishGameBtnText")
  local icon = getglobal("LuckSquareGameBottomLayerFinishGameBtnBtn")
  local lang = get_game_lang()
  local MultiLineLang = {
    GameEnum.eLang.eJPN,
    GameEnum.eLang.eKOR,
    GameEnum.eLang.ePTB,
    GameEnum.eLang.eRUS
  }
  for k, v in pairs(MultiLineLang) do
    if v == lang then
      text:SetPoint("center", "LuckSquareGameBottomLayerFinishGameBtnBtn", "center", 4, -13)
    end
  end
  if #self.model:getItemDataTbl() == 0 then
    icon:SetGray(true)
    btn:Disable()
  else
    icon:SetGray(false)
    btn:Enable()
  end
end

function LuckSquareGameCtrl:HandleLotteryRet()
  local ret = self.ret
  local data = ret.data
  local param = self.model:GetIncomingParam()
  param.last_pick_type = data.pick_type
  self.model:removeBuffID(self.define.buffID[1])
  self.model:setCurLayer(self.model:getCurLayer() + 1)
  self:UpdateLayer()
  if data.pick_type == 1 then
    self:OpenRevive()
    self:StandbyRevive()
  elseif data.pick_type == 2 then
    self.model:addItem(data.item)
    if data.buff then
      self:RemoveBuff(data.buff)
    end
    self.view:ShowBuff(self.model:getBuff())
    self:UpdateRewardListview()
  elseif data.pick_type == 3 then
    self.model:addBuffID(data.item.id)
    self.view:ShowBuff(self.model:getBuff())
    GetInst("UIManager"):Open("LuckSquareGetPray", {
      itemdata = data.item
    })
  elseif data.pick_type == 4 then
    self.model:addItem(data.item)
    self.view:ShowBuff(self.model:getBuff())
    self:UpdateRewardListview()
    GetInst("UIManager"):Open("LuckSquareGetPrayReward", {
      itemdata = data.item
    })
  end
  self:UpdateRequestFinishGameBtn()
  if self.model:getCurLayer() > ns_luck_square_config.max_layer then
    self:RequestFinishGame()
  end
  self.ret = nil
end

function LuckSquareGameCtrl:RequestStartGame()
  local function get_luck_square_start_game_CallBack(ret)
    ShowLoadLoopFrame(false)
    
    self.ret = ret
    if ret and ret.ret == 0 and ret.data then
      self.bActionStart = true
      self.view:ShowSelBoxLight(self.curSelBoxIdx)
    elseif ret then
      self.view:HideMask()
      self.bActionStart = false
      ShowGameTips(GetS(ret.ret))
    end
  end
  
  ShowLoadLoopFrame(true, "func:LuckSquareGameCtrl:RequestStartGame")
  self.view:ShowMask()
  local temp_url = g_http_root .. "miniw/welfare?"
  local reqParams = {
    act = "lucky_block_start"
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  temp_url = temp_url .. paramStr .. "&md5=" .. md5
  ns_http.func.rpc(temp_url, get_luck_square_start_game_CallBack, nil, nil, false, true)
end

function LuckSquareGameCtrl:RequestFinishGame(needshowload)
  local function get_luck_square_finish_game_CallBack(ret)
    if needshowload then
      ShowLoadLoopFrame(false)
    end
    if ret and ret.ret == 0 and ret.data then
      GetInst("UIManager"):Open("LuckSquareGetReward", {
        items = self.model:getItemDataTbl(),
        callback = function()
          self:CloseBtn_OnClick()
        end
      })
      self.model:removeAllBuff()
      self.view:ShowBuff(self.model:getBuff())
      if gIsDailyPageLuckySquareNodeValid() then
        GetInst("eventMgr"):dispatch(GameEnum.eEvent.eRefreshData, {
          pageName = "LuckSquareGame",
          data = ret.data
        })
      else
        LuckSquare_UpdateUI(ret.data)
      end
    elseif ret then
      ShowGameTips(GetS(ret.ret))
    end
  end
  
  if needshowload then
    ShowLoadLoopFrame(needshowload, "func:LuckSquareGameCtrl:RequestFinishGame")
  end
  local temp_url = g_http_root .. "miniw/welfare?"
  local reqParams = {
    act = "lucky_block_pick_rewards"
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  temp_url = temp_url .. paramStr .. "&md5=" .. md5
  ns_http.func.rpc(temp_url, get_luck_square_finish_game_CallBack, nil, nil, false, true)
end

function LuckSquareGameCtrl:RequestGiveUpGame(bAgain)
  local function get_luck_square_give_up_game_CallBack(ret)
    ShowLoadLoopFrame(false)
    
    if ret and ret.ret == 0 and ret.data then
      self.model:removeAllBuff()
      self.view:ShowBuff(self.model:getBuff())
      if gIsDailyPageLuckySquareNodeValid() then
        GetInst("eventMgr"):dispatch(GameEnum.eEvent.eRefreshData, {
          pageName = "LuckSquareGame",
          data = ret.data
        })
      else
        LuckSquare_UpdateUI(ret.data)
      end
      if bAgain then
        if gIsDailyPageLuckySquareNodeValid() then
          GetInst("eventMgr"):dispatch(GameEnum.eEvent.eStartGameLuckySquare)
        else
          LuckSquarePlayBtn_OnClick()
        end
      else
        self:CloseBtn_OnClick()
      end
    elseif ret then
      ShowGameTips(GetS(ret.ret))
    end
  end
  
  ShowLoadLoopFrame(true, "func:LuckSquareGameCtrl:RequestGiveUpGame")
  local temp_url = g_http_root .. "miniw/welfare?"
  local reqParams = {
    act = "lucky_block_destory_reward"
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  temp_url = temp_url .. paramStr .. "&md5=" .. md5
  ns_http.func.rpc(temp_url, get_luck_square_give_up_game_CallBack, nil, nil, false, true)
end

function LuckSquareGameCtrl:WatchAdReviveCallBack(ret, ntype)
  local param = self.model:GetIncomingParam()
  if ntype == 1 then
    param.resurrection_times = param.resurrection_times + 1
  elseif param.useitem_revive_cnt then
    param.useitem_revive_cnt = param.useitem_revive_cnt + 1
  end
  param.last_pick_type = 2
  local data = ret.data
  self.model:addItem(data.item)
  self:UpdateRewardListview()
  GetInst("UIManager"):Open("LuckSquareReviveReward", {
    itemdata = data.item
  })
end

function LuckSquareGameCtrl:FinishGame_OnClicked()
  local nLayer = self.model:getCurLayer()
  local curLayer = nLayer
  while true do
    if nLayer < curLayer and curLayer % 5 == 0 then
      break
    end
    curLayer = curLayer + 1
  end
  GetInst("UIManager"):Open("LuckSquareConfirmOver", {
    num = curLayer - nLayer,
    bLast = nLayer == ns_luck_square_config.max_layer
  })
end

function LuckSquareGameCtrl:GiveUpGame_OnClicked(bAgain)
  self:RequestGiveUpGame(bAgain)
end

function LuckSquareGameCtrl:PlayDesc_OnClicked()
  GetInst("UIManager"):Open("LuckSquarePlayDesc")
end

function LuckSquareGameCtrl:OnMouseEnter_Buff_PC()
  if getglobal("MItemTipsFrame"):IsShown() then
    return
  end
  local itemId = this:GetClientUserData(0)
  if 0 < itemId then
    SetMTipsInfo(-1, this:GetName(), true, itemId)
  end
end

function LuckSquareGameCtrl:OnMouseLeave_Buff_PC()
  HideMTipsInfo()
end

function LuckSquareGameCtrl:BuffBtn_OnClick()
  if arg1 < 0.6 then
    return
  end
  local itemId = this:GetClientUserData(0)
  if 0 < itemId then
    SetMTipsInfo(-1, this:GetName(), true, itemId)
  end
end

function LuckSquareGameCtrl:RemoveBuff(data)
  if data and table.num_pairs(data) > 0 then
    for _, val in pairs(data) do
      for _, value in pairs(ns_luck_square_config.item_buf) do
        if value.bufid == val and value.itemid then
          self.model:removeBuffID(value.itemid)
        end
      end
    end
  end
end

function LuckSquareGameCtrl:addBuff()
  local data = self.model:GetIncomingParam().buffs
  if data and table.num_pairs(data) > 0 then
    for _, val in pairs(data) do
      for _, value in pairs(ns_luck_square_config.item_buf) do
        if value.bufid == val and value.itemid then
          self.model:addBuffID(value.itemid)
        end
      end
    end
  end
  local is_alive = self.model:GetIncomingParam().is_alive
  if is_alive and is_alive == true then
    self.model:addBuffID(self.define.buffID[1])
  end
end

function LuckSquareGameCtrl:StandbyBoxBtn()
  if not GetInst("MiniUIManager"):IsShown("activityCenterMainPage") then
    return
  end
  local slot = ClassList.DailyPageNodeModel:GetInst():GetPageIndex("LuckSquare")
  local reportInfo = {act_id = 4, slot = slot}
  standReportEvent("21", "NEW_ACTIVITY_CENTER_DAILY_ACT", "OpenBox", "click", reportInfo)
end

function LuckSquareGameCtrl:StandbyRevive()
  if not GetInst("MiniUIManager"):IsShown("activityCenterMainPage") then
    return
  end
  local reportInfo = {act_id = 4}
  standReportEvent("21", "NEW_ACTIVITY_CENTER_DAILY_ACT", "MiniGameFailed", "active", reportInfo)
end

return LuckSquareGameCtrl
