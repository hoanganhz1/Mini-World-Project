local CreateCloudArchiveV2Ctrl = Class("CreateCloudArchiveV2Ctrl", ClassList.UIBaseCtrl)

local function handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function CreateCloudArchiveV2Ctrl:Create(param)
  return ClassList.CreateCloudArchiveV2Ctrl.new(param)
end

function CreateCloudArchiveV2Ctrl:Init(param)
  self.WORK_MODE = {CREATE = 1, MODIFY = 2}
  self.curMode = 0
  self.enableEscapeClose = true
  self.CloudArchiveService = GetInst("CloudArchiveService")
end

function CreateCloudArchiveV2Ctrl:Start()
  self.view:Start()
  self.view:SetDescCharMax(self.model:GetDescMaxInput())
  self.view:SetMaxPlayerItemNum(4)
  self.view:SetPlayAbleItemNum(2)
  self.view:SetDestroyAbleItemNum(2)
end

function CreateCloudArchiveV2Ctrl:Refresh()
  self.incomingParam = self.model:GetIncomingParam()
  local worldBaseInfo = self.incomingParam.worldBaseInfo
  self.worldBaseInfo = {
    worldname = worldBaseInfo.worldname,
    memo = worldBaseInfo.memo,
    worldid = worldBaseInfo.worldid,
    gameLabel = worldBaseInfo.gameLabel,
    worldtype = worldBaseInfo.worldtype
  }
  self.curRoomWorldInfo, _ = self.CloudArchiveService:GetMyCloudArchiveInfo(self.worldBaseInfo.worldid)
  if self.curRoomWorldInfo then
    local o_uin, roomid = getRoomUinAndRoomID(self.curRoomWorldInfo._k_)
    self.curRoomID = roomid
    self.curMode = self.WORK_MODE.MODIFY
    self:ResetModifyMode()
  else
    self.curMode = self.WORK_MODE.CREATE
    self:ResetCreateMode()
  end
  self.view:UpdateTranslateBtn()
  local b_status = self.curMode == self.WORK_MODE.MODIFY and 2 or 1
  standReportEvent("4", "Cloud_Archive_Setting", "Popup", "view", {
    cid = self.worldBaseInfo.worldid,
    standby2 = {button_state = b_status}
  })
end

function CreateCloudArchiveV2Ctrl:ResetToggles()
  self.model:ChangeDestroyTickState(1)
  self.view:UpdateDestroyTickBtn(1)
  self.model:SetBottomTickState(true)
  self.view:UpdateBottomTickBtn(self.model:GetBottomTickState())
  local friendIndex = 1
  local whiteListIndex = 2
  self.model:SetPlayableTickState(friendIndex, true)
  self.view:UpdatePlayableTickBtn(friendIndex, true)
  self.model:SetPlayableTickState(whiteListIndex, true)
  self.view:UpdatePlayableTickBtn(whiteListIndex, true)
  self.model:SetPasswordTickState(false)
  self.view:UpdatePasswordTickBtn(false)
  self.view:SetPassWord("")
  self.model:ChangeMaxPlayersTickState(1)
  self.view:UpdateMaxPlayersTickBtn(1)
end

function CreateCloudArchiveV2Ctrl:ResetCreateMode()
  self.view:SetMapName(self.worldBaseInfo.worldname)
  self.view:SetMapDescription(self.worldBaseInfo.memo)
  self.view:SetTitle(GetS(55157))
  self.view:SetOKBtnText(GetS(55167))
  self.view:SetAgreementShow(true)
  self:ResetToggles()
end

function CreateCloudArchiveV2Ctrl:ResetModifyMode()
  self.view:SetTitle(GetS(55173))
  self.view:SetOKBtnText(GetS(55174))
  self.view:SetAgreementShow(false)
  if self.curRoomWorldInfo then
    self.view:SetMapName(self.curRoomWorldInfo.room_name or self.curRoomWorldInfo.map_name)
    self.view:SetMapDescription(self.curRoomWorldInfo.room_memo)
    local friendIndex = 1
    local whiteListIndex = 2
    if self.curRoomWorldInfo.auth and self.curRoomWorldInfo.auth.af == 1 then
      self.model:SetPlayableTickState(friendIndex, true)
      self.view:UpdatePlayableTickBtn(friendIndex, true)
    else
      self.model:SetPlayableTickState(friendIndex, false)
      self.view:UpdatePlayableTickBtn(friendIndex, false)
    end
    if self.curRoomWorldInfo.auth and self.curRoomWorldInfo.auth.awl == 1 then
      self.model:SetPlayableTickState(whiteListIndex, true)
      self.view:UpdatePlayableTickBtn(whiteListIndex, true)
    else
      self.model:SetPlayableTickState(whiteListIndex, false)
      self.view:UpdatePlayableTickBtn(whiteListIndex, false)
    end
    if tonumber(self.curRoomWorldInfo.friend_interact) == 1 then
      self.model:ChangeDestroyTickState(2)
      self.view:UpdateDestroyTickBtn(2)
    else
      self.model:ChangeDestroyTickState(1)
      self.view:UpdateDestroyTickBtn(1)
    end
    if self.curRoomWorldInfo.password and string.len(self.curRoomWorldInfo.password) > 0 then
      self.model:SetPasswordTickState(true)
      self.view:UpdatePasswordTickBtn(true)
      self.view:SetPassWord(self.curRoomWorldInfo.password)
    else
      self.model:SetPasswordTickState(false)
      self.view:UpdatePasswordTickBtn(false)
      self.view:SetPassWord("")
    end
    local player_max_index = self.model:FindMaxPlayersNumIndex(self.curRoomWorldInfo.player_max)
    self.model:ChangeMaxPlayersTickState(player_max_index)
    self.view:UpdateMaxPlayersTickBtn(player_max_index)
  end
end

function CreateCloudArchiveV2Ctrl:UpdateMaxPlayerItem(comp, index, obj)
  local itemObj = tolua.cast(obj, "miniui.GComponent")
  index = index + 1
  itemObj:setCustomData(index)
  self.view:UpdatePlayersTickBtn(index, itemObj, self.model.maxPlayerAmountList[index])
end

function CreateCloudArchiveV2Ctrl:UpdatePlayAbleItem(comp, index, obj)
  local itemObj = tolua.cast(obj, "miniui.GComponent")
  index = index + 1
  itemObj:setCustomData(index)
  self.view:UpdatePlayAbleItem(index, itemObj, self.model:GetPlayableTickBtnCfg(index))
end

function CreateCloudArchiveV2Ctrl:UpdateDestroyAbleItem(comp, index, obj)
  local itemObj = tolua.cast(obj, "miniui.GComponent")
  index = index + 1
  itemObj:setCustomData(index)
  self.view:UpdateDestroyAbleItem(index, itemObj, self.model:GetDestroyTickBtnCfg(index))
end

function CreateCloudArchiveV2Ctrl:Reset()
end

function CreateCloudArchiveV2Ctrl:CloseBtnClicked(obj, context)
  DebugCloudArchiveLog("CreateCloudArchiveV2Ctrl:CloseBtnClicked start")
  GetInst("MiniUIManager"):CloseUI("CreateCloudArchiveV2AutoGen", true)
end

function CreateCloudArchiveV2Ctrl:NameEdit_OnFocusLost()
end

function CreateCloudArchiveV2Ctrl:NameEdit_OnClick()
end

function CreateCloudArchiveV2Ctrl:DescEdit_OnFocusLost()
  local originalStr = self.view:GetDescText()
  local text = ReplaceFilterString(originalStr)
  local locktime = 20
  local time = 0
  while string.find(text, [[


]]) do
    text = string.gsub(text, [[


]], "\n")
    time = time + 1
    if locktime < time then
      break
    end
  end
  while string.find(text, "\r\r") do
    text = string.gsub(text, "\r\r", "\r")
    time = time + 1
    if locktime < time then
      break
    end
  end
  while string.find(text, "\r\n\r\n") do
    text = string.gsub(text, "\r\n\r\n", "\r\n")
    time = time + 1
    if locktime < time then
      break
    end
  end
  local maxchar = self.model:GetDescMaxInput()
  local text_final, length = GetInst("ShareArchiveInterface"):GetStringLength(text, maxchar)
  self.view:SetDescText(text_final)
  self.view:ReFreshDescInputText(tostring(length) .. "/" .. tostring(maxchar))
end

function CreateCloudArchiveV2Ctrl:DescEdit_OnFocusGained()
  if FunctionLimitCtrl:IsNormalBtnClick(FunctionType.RSET_MAPNAME) then
    this:enableEdit(true)
    self.view:DisableSliderFrame()
    self.view:OnFocusDescEdit()
  else
    this:enableEdit(false)
    return
  end
end

function CreateCloudArchiveV2Ctrl:TickBottomCheckBtnOnClick(obj, context)
  self.model:ChangeBottomTickState()
  self.view:UpdateBottomTickBtn(self.model:GetBottomTickState())
end

function CreateCloudArchiveV2Ctrl:TickCheckBtnOnClick(obj, context)
  local itemNode = tolua.cast(context:getData(), "miniui.GButton")
  local index = itemNode:getCustomData()
  self.model:ChangePlayableTickState(index)
end

function CreateCloudArchiveV2Ctrl:PassWordCheckBtnOnClick(obj, context)
  self.model:ChangePasswordTickState()
end

function CreateCloudArchiveV2Ctrl:TickCircleBtnOnClick(obj, context)
  local itemNode = tolua.cast(context:getData(), "miniui.GButton")
  local index = itemNode:getCustomData()
  if self.model:GetDestroyTickState() == index then
    return
  end
  self.model:ChangeDestroyTickState(index)
  self.view:UpdateDestroyTickBtn(index)
end

function CreateCloudArchiveV2Ctrl:MaxPlayerBtnOnClick(obj, context)
  DebugCloudArchiveLog("CreateCloudArchiveV2Ctrl:MaxPlayerBtnOnClick start")
  local itemNode = tolua.cast(context:getData(), "miniui.GButton")
  local index = itemNode:getCustomData()
  if self.model:GetMaxPlayersTickState() == index then
    return
  end
  self.model:ChangeMaxPlayersTickState(index)
  DebugCloudArchiveLog("CreateCloudArchiveV2Ctrl:MaxPlayerBtnOnClick", index)
end

function CreateCloudArchiveV2Ctrl:ShowAgreement()
end

function CreateCloudArchiveV2Ctrl:OpenSafeTipFrame()
end

function CreateCloudArchiveV2Ctrl:OnEnterPressed(obj, context)
  local PwdEditName = self.view.BoxLeftPasswordEdit:GetName()
  SetCurEditBox(PwdEditName)
end

function CreateCloudArchiveV2Ctrl:OnTabPressed(obj, context)
  local PwdEditName = self.view.BoxLeftPasswordEdit:GetName()
  SetCurEditBox(PwdEditName)
end

function CreateCloudArchiveV2Ctrl:OKBtnOnClick(obj, context)
  if not CanUseNet() then
    DebugCloudArchiveLog("CanUseNet() == false")
    return
  end
  local tickState = self.model:GetBottomTickState()
  if not tickState then
    ShowGameTips(GetS(4523), 3)
    return
  end
  if not self.worldBaseInfo then
    DebugCloudArchiveLog("CreateCloudArchiveV2Ctrl:OKBtnOnClick worldBaseInfo = nil")
    return
  end
  local settingInfo = {}
  settingInfo.room_name = self.view:GetMapName()
  settingInfo.room_memo = self.view:GetDescText()
  settingInfo.auth_friend = self.model:GetPlayableCheckTickState(1) and "1" or "0"
  settingInfo.auth_white_list = self.model:GetPlayableCheckTickState(2) and "1" or "0"
  if self.model:GetDestroyTickState() == 1 then
    settingInfo.friend_interact = "0"
  else
    settingInfo.friend_interact = "1"
  end
  if self.model:GetPasswordTickState() then
    settingInfo.password = self.view:GetPassWord()
  else
    settingInfo.password = ""
  end
  settingInfo.player_max = self.model:GetMaxPlayersNum()
  local b_status = self.curMode == self.WORK_MODE.MODIFY and 2 or 1
  standReportEvent("4", "CLOUD_ARCHIVE_SETTING", "SetButton", "click", {
    cid = self.worldBaseInfo.worldid,
    standby1 = "",
    standby2 = {
      is_friend_play = settingInfo.auth_friend,
      is_allow_invite = settingInfo.auth_white_list,
      blocks_destroy = settingInfo.friend_interact,
      password = self.model:GetPasswordTickState() and 1 or 0,
      button_state = b_status,
      max_players = settingInfo.player_max
    }
  })
  if self.curMode == self.WORK_MODE.CREATE then
    self.curSettingInfo = settingInfo
    DebugCloudArchiveLog("OKBtnOnClick self.curSettingInfo", table.tostring(self.curSettingInfo))
    self:DoUploadCloudMap(settingInfo)
  else
    self:ModifyCloudArchiveSetting(settingInfo)
    DebugCloudArchiveLog("password", self.model:GetPasswordTickState())
    DebugCloudArchiveLog("password text", self.view:GetPassWord())
    DebugCloudArchiveLog("GetBottomTickState", self.model:GetBottomTickState())
    DebugCloudArchiveLog("GetPlayableCheckTickState 1", self.model:GetPlayableCheckTickState(1))
    DebugCloudArchiveLog("GetPlayableCheckTickState 2", self.model:GetPlayableCheckTickState(2))
    DebugCloudArchiveLog("GetDestroyTickState", self.model:GetDestroyTickState())
  end
end

function CreateCloudArchiveV2Ctrl:DoUploadCloudMap(settingInfo)
  MessageBox(28, GetS(3639), function(btn)
    if btn == "left" then
      self.CurSettingInfo = settingInfo
      local newMapInfo = self.CloudArchiveService:CreateNewArchive(self.worldBaseInfo, self.CurSettingInfo, handler(self, self.onUploadFinish))
      local newWorldInfo = deep_copy_table(self.worldBaseInfo)
      newWorldInfo.worldid = newMapInfo.newWorldId
      if self.curSettingInfo.room_name == nil or self.curSettingInfo.room_name == "" then
        self.curSettingInfo.room_name = self.worldBaseInfo.worldname
      end
      local addRoomData = self.CloudArchiveService:MakeAddCloudRoomReqData(newWorldInfo, self.curSettingInfo)
      if not addRoomData then
        DebugCloudArchiveLog("error!!! MakeAddCloudRoomReqData fail")
      end
      self.CloudArchiveService:SaveAddCloudRoomReqData(addRoomData)
      self:CloseBtnClicked()
    elseif btn == "right" then
    end
  end)
end

function CreateCloudArchiveV2Ctrl:onUploadFinish(_worldId, _status, _param)
  DebugCloudArchiveLog("CreateCloudArchiveV2Ctrl:onUploadFinish", _worldId, _param.rentRespStr)
  local retCode = ErrorCode.FAILED
  local retMsg = ""
  if _param.rentRespStr and string.len(_param.rentRespStr) > 0 then
    local retTable = loadstring("return" .. _param.rentRespStr)()
    if type(retTable) == "table" then
      retCode = retTable.ret
      retMsg = retTable.msg
    end
  else
    retCode = ErrorCode.OK
  end
  local settingInfo = self.CurSettingInfo
  local standby2Data = {
    is_friend_play = settingInfo.auth_friend,
    is_allow_invite = settingInfo.auth_white_list,
    blocks_destroy = settingInfo.friend_interact,
    password = self.model:GetPasswordTickState() and 1 or 0,
    max_players = settingInfo.player_max
  }
  if retCode == ErrorCode.OK then
    standReportEvent("4", "CLOUD_ARCHIVE_SETTING", "Create", "success", {
      cid = self.worldBaseInfo.worldid,
      standby1 = settingInfo.worldname,
      standby2 = standby2Data
    })
    self.CloudArchiveService:GetMyCloudArchiveList(function(params)
      local isActive = self.CloudArchiveService:GetArchiveStatus(_worldId)
      local reportKey = isActive == 1 and "success" or "failed"
      standReportEvent("4", "Cloud_Save", "Active", reportKey, {cid = _worldId, standby1 = 1})
      GetInst("UIManager"):GetCtrl("lobbyMapArchiveList"):MyMapList_Btn()
      self:CloseBtnClicked()
      GetInst("UIManager"):GetCtrl("lobbyMapArchiveList"):ArchiveItemSelectByIndex(1)
      GetInst("UIManager"):GetCtrl("lobbyMapArchiveList"):RefreshBuyArchiveCount()
    end, true)
  else
    standReportEvent("4", "Cloud_Archive_Setting", "Create", "failed", {
      cid = self.worldBaseInfo.worldid,
      standby1 = settingInfo.worldname,
      standby2 = standby2Data,
      standby3 = retCode
    })
  end
end

function CreateCloudArchiveV2Ctrl:DoAddCloudRoom(_worldId, _status, _param)
  local newWorldInfo = deep_copy_table(self.worldBaseInfo)
  newWorldInfo.worldid = _worldId
  self.CloudArchiveService:TryAddCloudRoom(newWorldInfo, self.curSettingInfo, function(retCode)
    settingInfo = self.CurSettingInfo
    local standby2Data = {
      is_friend_play = settingInfo.auth_friend,
      is_allow_invite = settingInfo.auth_white_list,
      blocks_destroy = settingInfo.friend_interact,
      password = self.model:GetPasswordTickState() and 1 or 0,
      max_players = settingInfo.player_max
    }
    if retCode == ErrorCode.OK then
      standReportEvent("4", "CLOUD_ARCHIVE_SETTING", "Create", "success", {
        cid = self.worldBaseInfo.worldid,
        standby1 = settingInfo.worldname,
        standby2 = standby2Data
      })
      self.CloudArchiveService:GetMyCloudArchiveList(function(params)
        local isActive = self.CloudArchiveService:GetArchiveStatus(_worldId)
        local reportKey = isActive == 1 and "success" or "failed"
        standReportEvent("4", "Cloud_Save", "Active", reportKey, {cid = _worldId, standby1 = 1})
        GetInst("UIManager"):GetCtrl("lobbyMapArchiveList"):MyMapList_Btn()
        self:CloseBtnClicked()
        GetInst("UIManager"):GetCtrl("MapDetailInfo"):refreshCloudArchiveUploadAndDownloadProgress()
        GetInst("UIManager"):Close("MapDetailInfo")
        GetInst("UIManager"):GetCtrl("lobbyMapArchiveList"):RefreshBuyArchiveCount()
      end, true)
    else
      self.CloudArchiveService:AddUploadArchiveRecord(newWorldInfo.worldid)
      DebugCloudArchiveLog("\228\186\145\229\173\152\230\161\163\230\136\191\233\151\180\229\136\155\229\187\186\229\164\177\232\180\165,\229\188\128\229\167\139\229\155\158\230\187\154\230\147\141\228\189\156")
      if AccountManager:requestOpenOWorld(newWorldInfo.worldid, 0) then
        ShowGameTips(GetS(515), 3)
        ShareArchive_MapUploadFailed()
        DebugCloudArchiveLog("\228\186\145\229\173\152\230\161\163\230\136\191\233\151\180\229\136\155\229\187\186\229\164\177\232\180\165,\229\136\160\233\153\164\229\156\176\229\155\190\230\156\141\229\156\176\229\155\190\230\136\144\229\138\159")
      end
      self.CloudArchiveService:DeleteLocalArchive(newWorldInfo.worldid, function()
        DebugCloudArchiveLog("\228\186\145\229\173\152\230\161\163\230\136\191\233\151\180\229\136\155\229\187\186\229\164\177\232\180\165,\229\136\160\233\153\164\230\156\172\229\156\176\230\149\176\230\141\174\229\174\140\230\136\144")
        self:CloseBtnClicked()
        GetInst("UIManager"):GetCtrl("lobbyMapArchiveList"):RefreshBuyArchiveCount()
      end)
      standReportEvent("4", "Cloud_Archive_Setting", "Create", "failed", {
        cid = self.worldBaseInfo.worldid,
        standby1 = settingInfo.worldname,
        standby2 = standby2Data,
        standby3 = retCode
      })
    end
  end)
  DebugCloudArchiveLog("DoAddCloudRoom self.curSettingInfo", self.curSettingInfo)
end

function CreateCloudArchiveV2Ctrl:FailBackDeal_RemoveLocalArchive(settingInfo)
end

function CreateCloudArchiveV2Ctrl:ModifyCloudArchiveSetting(settingInfo)
  settingInfo.room_id = self.curRoomID
  local inputUserData = {
    worldid = self.worldBaseInfo.worldid
  }
  GetInst("CloudArchiveInterface"):SettingRoom(settingInfo, inputUserData, function(callbackData, userData)
    if callbackData and callbackData.ret == ErrorCode.OK then
      DebugCloudArchiveToast("\228\191\174\230\148\185\232\174\190\231\189\174\230\136\144\229\138\159")
      self.CloudArchiveService:GetMyCloudArchiveList(function(params)
        GetInst("UIManager"):GetCtrl("lobbyMapArchiveList", "uiCtrlOpenList"):RefreshArchiveMapList()
        GetInst("UIManager"):GetCtrl("MapDetailInfo"):Refresh()
        self:CloseBtnClicked()
      end, true)
    elseif callbackData.msg == "room in backup" then
      ShowGameTips(GetS(55568))
    else
      self.CloudArchiveService:ShowCommonErrorTips(callbackData)
    end
    DebugCloudArchiveLog("SettingRoom callback callbackData =", callbackData)
    DebugCloudArchiveLog("SettingRoom callback userData =", userData)
  end)
end

function CreateCloudArchiveV2Ctrl:OpenHelpPanel(obj, context)
  standReportEvent("4", "Cloud_Archive_Setting", "Info", "click", {})
  local activevalue = self.CloudArchiveService:GetMaxActiveNum()
  local content = string.format(GetS(55169), activevalue)
  GetInst("UIManager"):Open("CommonHelp", {
    textTitle = GetS(55159),
    textContent = content,
    popupCallfn = function()
      standReportEvent("4", "Cloud_Archive_Setting", "InfoPopup", "view", {})
    end
  })
end

function CreateCloudArchiveV2Ctrl:ShowAgreement()
  getglobal("AgreementFrame"):SetClientUserData(1, 3838)
  getglobal("AgreementFrame"):SetClientUserData(2, 4076)
  ShareArchiveInfoFrameAgreementContent_OnClick()
end

local function string_insert(str, index, insertStr)
  local first = string.sub(str, 1, index - 1)
  local second = string.sub(str, index, -1)
  local newStr = string.format("%s%s%s", first, insertStr, second)
  return newStr
end

function CreateCloudArchiveV2Ctrl:Rich_Agreement_OnClick(obj, context)
  local idx = tonumber(context:getDataValue())
  DebugCloudArchiveLog("CreateCloudArchiveV2Ctrl:Rich_Agreement_OnClick", idx)
  if idx == 1 then
    self:ShowAgreement()
  else
    self:OpenSafeTipFrame()
  end
end

function CreateCloudArchiveV2Ctrl:OpenSafeTipFrame()
  OpenSafeTipsView()
end

function CreateCloudArchiveV2Ctrl:PassWordCoderBtn_OnClick()
  DebugCloudArchiveLog("PassWordCoderBtn_OnClick =")
  self.model:SetPassWordIsCoder(not self.model:GetPassWordIsCoder())
  self.view:ChangeCoderEditMethod(self.model:GetPassWordIsCoder())
end

function CreateCloudArchiveV2Ctrl:PassWordCoderBtn_OnShow()
  DebugCloudArchiveLog("PassWordCoderBtn_OnShow =")
end
