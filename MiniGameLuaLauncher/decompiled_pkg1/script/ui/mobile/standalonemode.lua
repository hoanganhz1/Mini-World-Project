local HideBtnName = {
  "GongNengFrameRuleSetGNBtn",
  "GongNengFrameDeveloperStoreBtn",
  "GongNengFrameUILibBtn",
  "GongNengFrameOpenCommentBtn",
  "GongNengFrameMenuArrow",
  "GongNengFrameModelLibBtn"
}

function SingleModeRecordTechEvent(isReq, eventType, eventCode, params)
  if TechRecordUtils then
    local scene_id = "10000"
    if params and type(params) == "table" and params.scene_id then
      scene_id = tostring(params.scene_id)
    end
    if isReq then
      TechRecordUtils.RecordReq(scene_id, eventType, params)
    else
      TechRecordUtils.RecordResp(scene_id, eventType, eventCode, params)
    end
  end
end

function SaveCurrentData(uin, historyName, currentName)
  local history = AccountManager:load_from_file(historyName)
  if history then
    for i, v in ipairs(history) do
      if getLongUin(v.Uin) == getLongUin(uin) then
        AccountManager:save_to_file(currentName, v)
        print("SaveCurrentData true", uin, historyName, currentName)
        return true
      end
    end
  end
  print("SaveCurrentData false", uin, historyName, currentName)
  return false
end

function EnterStandAloneMode(stringID, bInitiative, reasonCode, reasonMsg, isNoTips)
  local ui = LoginManager:GetLoginUI(LoginManager.ELoginUIType.HomePage)
  ui = ui or GetInst("MiniUIManager"):GetUI("MiniUIHomepageMain")
  if ui and ui.model and ui.model.getCurrentUin then
    local uin = ui.model:getCurrentUin()
    if LoginService:UseLoginV2() then
      if not SaveCurrentData(uin, "historyv2", "currentv2") then
        SaveCurrentData(uin, "history", "currentv2")
      end
    else
      SaveCurrentData(uin, "history", "current")
    end
  end
  if reasonCode then
    local record_data
    if reasonMsg then
      record_data = {}
      if type(reasonMsg) == "table" then
        record_data.detail = JSON:encode(reasonMsg)
      elseif type(reasonMsg) == "string" then
        record_data.detail = reasonMsg
      elseif t_ErrorCodeToString[reasonCode] then
        record_data.detail = GetS(t_ErrorCodeToString[reasonCode])
        record_data.detail_code = reasonCode
      end
    end
    SingleModeRecordTechEvent(false, ETechRecordType.Single_Mode_Dlg_Show, reasonCode, record_data)
  end
  
  local function callback(type)
    if type == "left" then
      if SingleModeRecordTechEvent then
        SingleModeRecordTechEvent(true, ETechRecordType.Single_Mode_Page_Show)
      end
      local load_time = os.time()
      standReportEvent("10000", "OFFLINE_MODE_POPUP", "offlineconfirm", "click")
      standReportEvent("10000", "tech_login_page", "", "single_mode_start", {
        standby1 = {
          start_type = bInitiative and 1 or 2
        }
      })
      local standData = getkv("CreateRoleData", "standmode", 1)
      ChangeStandAloneMode(true)
      GetInst("ShopDataManager"):InitSkinPartDefs()
      ShowLoadLoopFrame2(true, "EnterStandAloneMode")
      if AccountManager:requestEnterGame2New() then
        getglobal("MiniLobbyFrameCenterMultiplayer"):SetFrameLevel(1000)
        local ret = AccountManager:requestEnterGame()
        GetInst("MiniUIManager"):CloseUI("MiniUIHomepageMain")
        print("\229\141\149\230\156\186\230\168\161\229\188\143 enter step1 ret=", ret)
        if ret == 0 then
          RefreshAccountData()
          local isOK = false
          threadpool:delay(1.5, function()
            GetInst("jumpMgr"):Reset()
            GetInst("UIManager"):Close("StrongPopup")
            if isOK then
              return
            end
            isOK = true
            ShowLoadLoopFrame2(false)
            getglobal("MiniLobbyFrame"):Hide()
            getglobal("LoginScreenFrame"):Hide()
            JumpToLocalMap()
            print("\229\141\149\230\156\186\230\168\161\229\188\143 enter step2")
            local archiveNum = AccountManager:getMyWorldList():getNumWorld()
            if archiveNum <= 0 then
              if not HasUIFrame("CreateWorldFrame") then
                GetUIFrame("CreateWorldFrame")
              end
              newlobby_LobbyFrameCreateNewWorldBtn_OnClick()
            end
            if _G.IsSmallPkg then
              ModuleResMgr:OnEnterLobby()
            end
          end)
        end
      end
      getglobal("StandModeFrame"):Show()
      print("\229\141\149\230\156\186\230\168\161\229\188\143 load_time=", os.time() - load_time)
      if SingleModeRecordTechEvent then
        SingleModeRecordTechEvent(false, ETechRecordType.Single_Mode_Page_Show, ETechRecordCode.OK, {
          detail = "load_itme=" .. os.time() - load_time
        })
      end
    else
      standReportEvent("10000", "OFFLINE_MODE_POPUP", "offlinecancel", "click")
    end
  end
  
  standReportEvent("10000", "OFFLINE_MODE_POPUP", "-", "view")
  standReportEvent("10000", "OFFLINE_MODE_POPUP", "offlineconfirm", "view")
  standReportEvent("10000", "OFFLINE_MODE_POPUP", "offlinecancel", "view")
  if not isNoTips then
    MessageBox(5, GetS(stringID), callback)
  end
end

function RefreshAccountData()
  local account = AccountManager.account
  if account then
    local Account = account.Account
    local leveldb = account.leveldb
    local RoleInfo = Account.RoleInfo
    local RoleSkinID = leveldb.RoleSkinID or RoleInfo.SkinID or 0
    if LuaInterface.setRoleInfoWithAvatarSkin and account.avatar_seat_current then
      local seatidData = account:getCurSeatIdData()
      LuaInterface:setRoleInfoWithAvatarSkin(RoleInfo.Model, RoleInfo.NickName, RoleSkinID, Account.Uin, seatidData)
    else
      LuaInterface:setRoleInfo(RoleInfo.Model, RoleInfo.NickName, RoleSkinID, Account.Uin)
    end
  end
end

function StandeModeCreateRoleEnterGame()
  GetInst("MiniUIManager"):CloseUI("CreateRoleWithSkinMain")
  JumpToLocalMap()
  newlobby_LobbyFrameCreateNewWorldBtn_OnClick()
end

function HideGameGongNengBtn()
  for i = 1, #HideBtnName do
    local btnName = HideBtnName[i]
    getglobal(btnName):Hide()
  end
end

function RecordAloneModeEvent(sID, cID, oID, event, eventTb)
  local eventData = {
    sID = sID,
    cID = cID,
    oID = oID,
    event = event,
    eventTb = JSON:encode(eventTb)
  }
  eventData = JSON:decode(eventData)
  local eventList = getkv("EventList", "standalone", 1)
  if eventList then
    eventList = JSON:decode(eventList)
  else
    eventList = {}
  end
  table.insert(eventList, eventData)
  eventList = JSON:encode(eventList)
  setkv("EventList", eventList, "standalone", 1)
end

function ReportAloneModeEvent()
  local eventList = getkv("EventList", "standalone", 1)
  eventList = JSON:decode(eventList)
  for i = 1, #eventList do
    local data = JSON:decode(eventList[i])
    standReportEvent(data.sID, data.cID, data.oID, data.event, data.eventTb)
  end
  setkv("EventList", nil, "standalone", 1)
end

function CreateRoleByStandData()
  local data = getkv("CreateRoleData", "standmode", 1)
  if not data then
    return false
  end
  data = JSON:decode(data)
  local name = data.name
  local user_birth = data.user_birth
  local dressUpData = data.dressUpData
  setkv("CreateRoleData", false, "standmode", 1)
  AccountManager:set_user_birthday(user_birth)
  if dressUpData then
    local freecode = ErrorCode.OK
    if type(dressUpData) == "table" then
      freecode = AccountManager:remote_call("shopsvr", "avatar_skin_role_free", dressUpData)
    elseif type(dressUpData) == "number" then
      freecode = AccountManager:remote_call("shopsvr", "skin_role_free", dressUpData, 1)
    end
    local code1, seatList = AccountManager:avatar_seat_list()
    if seatList then
      local seatid = seatList[1]
      AccountManager:avatar_seat_use(seatid)
    end
  end
end

function RecordStandCreateMap()
  if IsStandAloneMode() then
    local number = AccountManager:getMyWorldList():getNumWorld()
    local worldinfo = AccountManager:getMyWorldList():getWorldDesc(number - 1)
    if worldinfo then
      local file = "data/w" .. worldinfo.worldid .. "/wdesc.data"
      local deviceId = GetClientInfo():getDeviceID()
      gFunc_writeTxtFile(file, deviceId)
    end
  end
end

function CheckIsSameDeviceID(owid, isSame)
end
