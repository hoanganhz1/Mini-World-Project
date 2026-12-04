local ArchiveUseActionCtrl = Class("ArchiveUseActionCtrl", ClassList.UIBaseCtrl)

function ArchiveUseActionCtrl:Create(param)
  return ClassList.ArchiveUseActionCtrl.new(param)
end

function ArchiveUseActionCtrl:Init(param)
  self.define.listView = {
    width = 132,
    height = 182,
    row = 2,
    offsetX = 132
  }
  self.define.ItemType = {
    none = 0,
    add = 1,
    unlock = 2
  }
  self.define.seatCostType = {bean = 1, coin = 2}
  self.define.seatStatus = {
    none = 0,
    audit_wait = 1,
    audit_ing = 2,
    audit_ok = 3,
    audit_no = 4
  }
  self.enableEscapeClose = true
end

function ArchiveUseActionCtrl:Start()
  self.model:SetIncomingParam(self.param)
end

function ArchiveUseActionCtrl:Refresh()
  self.model:OrganizeActionSeatInfo()
  local curSeatInfo = self.model:GetCurUsedSeat()
  if (not CanCurUseRoleSupportARAction() or self:SeatIsBand(curSeatInfo)) and curSeatInfo then
    ARMotionCapture:UseMotionSeat(0, function()
      self.model:OrganizeActionSeatInfo()
      self.view:RefreshListView(false)
    end)
    return
  end
  self.view:RefreshListView(false)
  self.view:UpdateActionVerifyView()
end

function ArchiveUseActionCtrl:OnClickAnimationInArchive(...)
  local temp = {
    ...
  }
  local id = this:GetParentFrame():GetClientID() + 1
  temp[3].realId = id
  OnClickAnimation(unpack(temp))
end

function ArchiveUseActionCtrl:ActionUseBtnClicked()
  if not CanCurUseRoleSupportARAction() then
    ShowGameTipsWithoutFilter(GetS(20454))
    return
  end
  local index = this:GetParentFrame():GetClientID() + 1
  local seatInfos = self.model:GetActionSeatInfo()
  local curSeatInfo = seatInfos[index]
  if self:SeatIsBand(curSeatInfo) then
    ShowGameTipsWithoutFilter(GetS(20344))
    return
  end
  if curSeatInfo and curSeatInfo.itemType == self.define.ItemType.none then
    local seatID = curSeatInfo.seatid
    if curSeatInfo.isUsed then
      seatID = 0
    else
      statisticsGameEventNew(30046, seatID)
    end
    ARMotionCapture:UseMotionSeat(seatID, function()
      self:Refresh()
    end)
  end
end

function ArchiveUseActionCtrl:HelpBtnClicked()
  local contentText = self.model:GetHelpContentStr()
  getglobal("CommonHelpFrame1TitleName"):SetText(GetS(20375))
  getglobal("CommonHelpFrame1BoxContent"):SetText(contentText, 61, 69, 70)
  getglobal("CommonHelpFrame1"):Show()
  if GetInst("MiniUIManager") then
    GetInst("MiniUIManager"):PushNoMvcUIViewTemplateToHistory("CommonHelpFrame1")
  end
end

function ArchiveUseActionCtrl:ModeBtnClicked()
  self:CloseClicked()
  local index = this:GetParentFrame():GetClientID() + 1
  local seatInfos = self.model:GetActionSeatInfo()
  local param = {
    info = seatInfos[index]
  }
  GetInst("UIManager"):Open("ArchiveActionEdit", param)
  statisticsGameEventNew(30047, param.info.seatid)
end

function ArchiveUseActionCtrl:ActionCellUnlockClicked()
  local index = this:GetParentFrame():GetClientID() + 1
  local seatInfos = self.model:GetActionSeatInfo()
  local curseatInfo = seatInfos[index]
  
  local function callback(ret)
    if ret == "right" then
      ARMotionCapture:BuyMotionSeat(function()
        self:Refresh()
      end)
    end
  end
  
  if curseatInfo and curseatInfo.seatConfig then
    local costType = curseatInfo.seatConfig.CostType or 0
    local costNum = curseatInfo.seatConfig.Num or 999
    local boxDesc = ""
    if costType == self.define.seatCostType.bean then
      local state = CheckMiniBean(costNum)
      if state ~= 1 then
        ShowGameTipsWithoutFilter(GetS(385), 3)
        getglobal("BeanConvertFrame"):Show()
        return
      end
      boxDesc = GetS(20418, GetS(372), costNum, curseatInfo.seatConfig.ID or 0)
      StoreMsgBox(11, boxDesc, GetS(3802), -4, costNum, costNum, nil, callback)
    elseif costType == self.define.seatCostType.coin then
      if AccountGameModeClass:MiniCoinUseLimit() then
        ShowGameTipsWithoutFilter(GetS(22011))
        return
      end
      local hasNum = AccountManager:getAccountData():getMiniCoin()
      if costNum > hasNum then
        self:CloseClicked()
        ShowGameTipsWithoutFilter(GetS(456), 3)
        local shoptabDta = GetInst("ShopDataManager"):getTabData()
        ShopJumpTabView(shoptabDta.recharge, 3)
        return
      else
        boxDesc = GetS(20418, GetS(74), costNum, curseatInfo.seatConfig.ID or 0)
        StoreMsgBox(10, boxDesc, GetS(3802), -4, costNum, costNum, nil, callback)
      end
    end
  end
end

function ArchiveUseActionCtrl:ActionCellAddClicked()
  self:CloseClicked()
  local seatID = ARMotionCapture:GetNilSeq()
  local param = {
    info = {seatid = seatID}
  }
  GetInst("UIManager"):Open("ArchiveActionEdit", param)
end

function ArchiveUseActionCtrl:DeleteBtnClicked()
  local index = this:GetParentFrame():GetClientID() + 1
  local seatInfos = self.model:GetActionSeatInfo()
  local seatInfo = seatInfos[index]
  if seatInfo and seatInfo.seatid then
    MessageBox(5, GetS(20462), function(btn)
      if btn == "left" then
        ARMotionCapture:SaveSeatMotionData(seatInfo.seatid, nil, true)
      end
    end)
  end
end

function ArchiveUseActionCtrl:ActReviewSubmit(motionData)
  if not motionData then
    return
  end
  local id = motionData.MotionID or ""
  local act_name = motionData.Name or ""
  
  local function callback(ret, MotionID)
    if ret and ret.ret == 0 then
      ARMotionCapture:UpMotionFileData(MotionID, "check_state", MotionAudit_Status.ACT_CHECK_STATE.REVIEWING)
      GetInst("UIManager"):GetCtrl("ArchiveUseAction").view:RefreshListView(false)
    elseif ret and ret.ret == 6 then
      ARMotionCapture:UpMotionFileData(MotionID, "check_state", MotionAudit_Status.ACT_CHECK_STATE.PADON)
      GetInst("UIManager"):GetCtrl("ArchiveUseAction").view:RefreshListView(false)
    elseif ret and type(ret.msg) == "string" then
      if ret.ret == 2 then
        MessageBox(4, GetS(20469))
      else
        ShowGameTips(ret.msg)
      end
    end
  end
  
  local url = g_http_root_map .. "/miniw/skin/?act=act_review_submit" .. "&id=" .. id .. "&act_name=" .. gFunc_urlEscape(act_name) .. "&" .. http_getS1Map()
  ns_http.func.rpc(url, callback, id, nil, true)
end

function ArchiveUseActionCtrl:UploadBtnClicked()
  local index = this:GetParentFrame():GetClientID() + 1
  local seatInfos = self.model:GetActionSeatInfo()
  local seatInfo = seatInfos[index]
  MessageBox(5, GetS(20476), function(btn)
    if btn == "left" and seatInfo and seatInfo.seatid then
      ARMotionCapture:CallbackUpLoadMotionFile(seatInfo.seatid, self.ActReviewSubmit)
    end
  end, nil, nil, nil, nil, nil, GetS(20468))
end

function ArchiveUseActionCtrl:ActionVerifyClick()
  GetInst("UIManager"):Open("MotionVerify")
end

function ArchiveUseActionCtrl:CloseClicked()
  self.view:DetachAllActor()
  GetInst("UIManager"):Close(self.define.uiName)
end

function ArchiveUseActionCtrl:UpdateCell(index)
  local index = index + 1
  local seatInfos = self.model:GetActionSeatInfo()
  return self.view:UpdateCell(index, seatInfos[index])
end

function ArchiveUseActionCtrl:NumberOfCellsInListView()
  return self.model:GetItemCount()
end

function ArchiveUseActionCtrl:ListViewCellSizeForIndex(index)
  local cellIndex = math.mod(index, self.define.listView.row)
  local width = self.view:GetListView():GetRealWidth2()
  local offsetX = math.modf(width / self.define.listView.row)
  local startOffsetX = math.modf((offsetX - self.define.listView.width) / 2)
  return startOffsetX + offsetX * cellIndex, 10, self.define.listView.width, self.define.listView.height
end

function ArchiveUseActionCtrl:SeatIsBand(seatInfo)
  if type(seatInfo) == "table" and type(seatInfo.Motion) == "table" and next(seatInfo.Motion) then
    for k, v in pairsByKeys(seatInfo.Motion) do
      if type(v) == "table" and v.ID then
        local status = self.view:GetUploadMotionFileStatus(v.ID)
        if status == self.define.seatStatus.audit_no then
          return true
        end
      end
    end
  end
  return false
end
