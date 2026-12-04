local BirthdayPartyGiftBoxCtrl = Class("BirthdayPartyGiftBoxCtrl", ClassList.UIBaseCtrl)

function BirthdayPartyGiftBoxCtrl:Create(params)
  return ClassList.BirthdayPartyGiftBoxCtrl.new(params)
end

function BirthdayPartyGiftBoxCtrl:Init(params)
  self.super:Init(params)
  print("=======BirthdayPartyGiftBoxCtrl:Init()=======")
  self.define.maxAwardNum = 3
  self.define.BIRTHDAY_POPUP = "BIRTHDAY_POPUP"
  self.define.BIRTHDAY_HAPPY = "BIRTHDAY_HAPPY"
end

function BirthdayPartyGiftBoxCtrl:Start()
  self.view:ShowGiftBoxView()
  local playerData = self.model:GetIncomingParam().result or {}
  local mon = string.format("%02d", playerData.birthMon or 1)
  local day = string.format("%02d", playerData.birthDay or 1)
  self.view:RefreshGiftBoxView(mon, day)
  self:ReportGiftBoxStandData(self.define.BIRTHDAY_POPUP, "-", "view")
end

function BirthdayPartyGiftBoxCtrl:Refresh()
  self.view:Refresh()
end

function BirthdayPartyGiftBoxCtrl:Reset()
  self.super:Reset()
end

function BirthdayPartyGiftBoxCtrl:CloseView_OnClick()
  local idx = this:GetClientID()
  if idx == 1 then
    self:CloseGiftBoxView()
    self:ReportGiftBoxStandData(self.define.BIRTHDAY_POPUP, "Close", "click")
  elseif idx == 2 then
    self.view:CloseGiftAwardView()
    self:HideView()
    self:ReportGiftBoxStandData(self.define.BIRTHDAY_HAPPY, "Close", "click")
  end
end

function BirthdayPartyGiftBoxCtrl:OpenGiftAwardView()
  self.view:ShowGiftAwardView()
  self:RefreshGiftAwardLeftView()
  local searchUin = self.model:GetCurSearchUin()
  self.view:SetSearchEditText(searchUin <= 0 and "" or tostring(searchUin))
  local openGiftAwardCallback = self.model:GetOpenGiftAwardCallback()
  if openGiftAwardCallback then
    openGiftAwardCallback()
  end
  self:ReportGiftBoxStandData(self.define.BIRTHDAY_HAPPY, "-", "view")
end

function BirthdayPartyGiftBoxCtrl:RefreshGiftAwardLeftView()
  local playerData = self.model:GetIncomingParam().result or {}
  self.view:RefreshTitleHint(playerData.constellation or "")
  local awardCfgs = self.model:GetCurAwardCfgs()
  self.view:RefreshAwardView(awardCfgs)
  self:RefreshCakeNum()
  self:RefreshAwardBtStatus()
end

function BirthdayPartyGiftBoxCtrl:RefreshCakeNum()
  local leftCakeNum, totalCakeNum = self.model:GetCakeNum()
  self.view:RefreshRightGivingHint(leftCakeNum, totalCakeNum)
end

function BirthdayPartyGiftBoxCtrl:RefreshFriend(datas)
  datas = datas or {}
  self.model:SetFriendsData(datas)
  self.view:RefreshListView(self:GetListViewItemNum())
end

function BirthdayPartyGiftBoxCtrl:GetListViewItemNum()
  local friendNum = 0
  local searchUin = self.model:GetCurSearchUin()
  if searchUin and 0 < searchUin then
    if self.model:GetPlayerData(searchUin) then
      friendNum = 1
    end
  else
    friendNum = #self.model:GetFriendsData()
  end
  return friendNum
end

function BirthdayPartyGiftBoxCtrl:ScreenShotBtn_OnClick()
  SetShareScene("GameScreenshot")
  getglobal("ShareOnOptionMenuFrameTop"):Hide()
  SnapshotForShare:requestSaveSnapshot()
  local i = 1
  while i < 10 do
    if SnapshotForShare:isSnapshotFinished() then
      local filepath = self:GetSnapShotFileName()
      local snapshotPath = GetClientInfo():getDataDir() .. filepath
      print("filepath", filepath)
      print("snapshotPath", snapshotPath)
      if SnapshotForShare:saveSnapshot(filepath) then
        ShareToDynamic:SetPicName(filepath)
        MiniwShare(filepath, "", "", GetS(110080))
        self:ReportGiftBoxStandData(self.define.BIRTHDAY_HAPPY, "Share", "click")
      else
        print("BirthdayPartyGiftBoxCtrl saveSnapshot failed!")
      end
      return
    end
    i = i + 1
    threadpool:wait(0.1)
  end
end

function BirthdayPartyGiftBoxCtrl:GetSnapShotFileName()
  local dir = GetClientInfo():getDataDir() .. "data/snapshot_tmp/"
  if not gFunc_isStdioDirExist(dir) then
    gFunc_makeStdioDir(dir)
  end
  return dir .. "BirthParty" .. tostring(AccountManager:getUin()) .. "_ScreenShot.png"
end

function BirthdayPartyGiftBoxCtrl:CheckNumber(content)
  local lenInByte = #tostring(content)
  local i = 1
  local numberCount = 0
  while lenInByte >= i do
    local curByte = string.byte(content, i)
    if 48 <= curByte and curByte <= 57 or curByte == 45 or curByte == 95 then
      numberCount = numberCount + 1
    end
    i = i + 1
  end
  if numberCount == lenInByte then
    return true
  else
    return false
  end
end

function BirthdayPartyGiftBoxCtrl:EditBox_OnInputFinish()
  local text = self.view:GetSearchEditText()
  if #text == 0 then
    self.model:SetCurSearchUin(0)
    self.view:RefreshListView(self:GetListViewItemNum())
  end
end

function BirthdayPartyGiftBoxCtrl:SearchPlayer_OnClick()
  local text = self.view:GetSearchEditText()
  if not self:CheckNumber(text) then
    ShowGameTips(GetS(4737))
    return
  end
  local uin = tonumber(text)
  self:StartSearchPlayer(uin)
end

function BirthdayPartyGiftBoxCtrl:StartSearchPlayer(uin)
  if not uin then
    return
  end
  uin = getLongUin(uin)
  self.model:SetCurSearchUin(uin)
  self:ReportGiftBoxStandData(self.define.BIRTHDAY_HAPPY, "Search", "click", {
    standby1 = tostring(uin)
  })
  local playerInfo = self.model:GetPlayerData(uin)
  print("StartSearchPlayer playerInfo", playerInfo)
  if playerInfo and type(playerInfo) == "table" then
    print("StartSearchPlayer: already cache", playerInfo)
    self.view:RefreshListView(self:GetListViewItemNum())
    return
  end
  ReqPlayerDatas({uin}, function(uin_datas, userdata)
    if uin_datas[uin] then
      self.model:SetSearchFriendData(uin, uin_datas[uin])
      self.view:RefreshListView(self:GetListViewItemNum())
    else
      ShowGameTips(GetS(525))
    end
  end)
end

function BirthdayPartyGiftBoxCtrl:SendFriendCake_OnClick()
  local uinStr = this:GetParentFrame():GetClientString()
  local uin = tonumber(uinStr)
  print("SendFriendCake_OnClick uin", uin)
  local leftCakeNum, _ = self.model:GetCakeNum()
  if leftCakeNum <= 0 then
    ShowGameTips(GetS(110079))
    return
  end
  if self.model:CheckHasSendCake(uin) then
    ShowGameTips(GetS(110078))
    return
  end
  local sendCallback = self.model:GetSendCakeCallback()
  if sendCallback then
    sendCallback(uin, 1)
  end
  self:ReportGiftBoxStandData(self.define.BIRTHDAY_HAPPY, "FreeCake", "click", {
    standby1 = tostring(uin)
  })
end

function BirthdayPartyGiftBoxCtrl:StartAwardGifgSure_OnClick()
  self.view:CloseGiftBoxView()
  self:OpenGiftAwardView()
  self:ReportGiftBoxStandData(self.define.BIRTHDAY_POPUP, "Receive", "click")
end

function BirthdayPartyGiftBoxCtrl:CloseGiftBoxView()
  self.view:CloseGiftBoxView()
  self:HideView()
end

function BirthdayPartyGiftBoxCtrl:AwardPrizeSure_OnClick()
  local awardCfgs = self.model:GetCurAwardCfgs()
  local awardGiftCallback = self.model:GetAwardGiftCallback()
  if awardGiftCallback then
    awardGiftCallback(awardCfgs)
  end
  local standData = ""
  for index = 1, #awardCfgs do
    standData = standData + tostring(awardCfgs[index].itemID or 0)
    if index ~= #awardCfgs then
      standData = standData + ","
    end
  end
  self:ReportGiftBoxStandData(self.define.BIRTHDAY_HAPPY, "Receive", "click", {standby1 = standData})
end

function BirthdayPartyGiftBoxCtrl:HideView()
  GetInst("UIManager"):Close("BirthdayPartyGiftBox")
end

function BirthdayPartyGiftBoxCtrl:RefreshPlayerData(datas)
  self.model:RefreshPlayerData(datas or {})
end

function BirthdayPartyGiftBoxCtrl:RefreshAwardBtStatus()
  local status = self.model:CheckHasGetAwardGift()
  self.view:SetAwardEnable(status)
end

function BirthdayPartyGiftBoxCtrl:TableCellAtIndex(tableView, idx)
  local friendsData = {}
  local searchUin = self.model:GetCurSearchUin()
  if searchUin and 0 < searchUin then
    friendsData = {
      self.model:GetPlayerData(searchUin)
    }
  else
    friendsData = self.model:GetFriendsData()
  end
  if #friendsData == 0 then
    return nil
  end
  local cell, index = tableView:dequeueCell(0)
  if not cell then
    local cell_name = self.view:GetListViewName() .. "Item" .. index
    cell = UIFrameMgr:CreateFrameByTemplate("Frame", cell_name, "BirthdayPartyFriendTemplate", self.view:GetListViewName())
  else
    cell:Show()
  end
  local bSend = false
  if self.model:CheckHasSendCake(friendsData[idx + 1].uin) then
    bSend = true
  end
  self.view:RefreshFriendItem(cell, friendsData[idx + 1], bSend)
  if cell then
    cell:SetClientString(tostring(friendsData[idx + 1].uin))
  end
  return cell
end

function BirthdayPartyGiftBoxCtrl:NumberOfCellsInTableView(tableView)
  return self:GetListViewItemNum()
end

function BirthdayPartyGiftBoxCtrl:TableCellSizeForIndex(tableView, idx)
  return 8, 5, 407, 68
end

function BirthdayPartyGiftBoxCtrl:TableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function BirthdayPartyGiftBoxCtrl:ReportGiftBoxStandData(cID, oID, evCode, evTb)
  standReportEvent("9801", cID, oID, evCode, evTb)
end
