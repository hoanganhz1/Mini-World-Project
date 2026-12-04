MiniLog("load TechRecordUtils")
TechRecordUtils = {}
ETechRecordCode = {
  OK = 0,
  Request = 1,
  Load_XML_Failed = 2,
  Bad_Network = 3,
  Bad_HTTP = 4,
  Data_Code_Empty = 10,
  Data_Empty = 11,
  Data_ERROR = 12,
  Private_Policy_Interrupt = 13,
  Param_Error = 14,
  Param_Miss = 15,
  No_Method = 16,
  Cancel = 17,
  SDK_ERROR = 18,
  GOOGLE_SUPPLEMENT = 19,
  Data_Code_Error = 51,
  Undifined_Error = 52,
  LuaError = 53,
  TimeOut = 1000,
  Bad_RequestUin = 54
}
ERpcHttpCode = {
  Http_Init = 0,
  Http_OK = 200,
  Http_Bad = 400,
  Http_NoPremission = 401,
  Http_NoService = 404,
  Http_NoMethod = 405,
  Http_Timeout = 408,
  Http_ServiceError = 500,
  Http_GateError = 502,
  Http_ServiceUnavailable = 503,
  Http_GateTimeout = 504
}
ETechRecordType = {
  App_Init = "App_Init",
  App_Loading = "App_Loading",
  Hot_Update = "Hot_Update",
  Login_Page_Show = "Login_Page_Show",
  Reg_Quicker = "Reg_Quicker",
  Reg_Question = "Reg_Question",
  Reg_FB = "Reg_FB",
  Reg_Google = "Reg_Google",
  Reg_Uname = "Reg_Uname",
  Reg_Uname_Auth = "Reg_Uname_Auth",
  Reg_Quicker_Auth = "Reg_Quicker_Auth",
  Reg_Question_Auth = "Reg_Question_Auth",
  Login_Prefix = "Login_",
  Login_After_Reg_Question = "Login_After_Reg_Question",
  Login_Question = "Login_Question",
  Login_PWD = "Login_PWD",
  Login_Quicker = "Login_Quicker",
  Login_Histroy_PWD = "Login_Histroy_PWD",
  Login_Histroy_Question = "Login_Histroy_Question",
  Login_Histroy_Token_Auth = "Login_Histroy_Token_Auth",
  Login_Histroy_UnClassify = "Login_Histroy_UnClassify",
  Login_Mobile = "Login_Mobile",
  Login_FB = "Login_FB",
  Login_Email = "Login_Email",
  Login_Uname = "Login_Uname",
  Login_Uname_Auth = "Login_Uname_Auth",
  Login_PWD_Auth = "Login_PWD_Auth",
  Login_Email_Auth = "Login_Email_Auth",
  Login_Question_Auth = "Login_Question_Auth",
  Login_FB_Auth = "Login_FB_Auth",
  Login_Honor_Auth = "Login_Honor_Auth",
  LoginHttp = "LoginHttp",
  LoginAuth = "LoginAuth",
  Login_ReqNewToken = "Login_ReqNewToken",
  Account_Switch = "Account_Switch",
  Single_Mode_Dlg_Show = "Single_Mode_Dlg_Show",
  Single_Mode_Dlg_Show_Click = "Single_Mode_Dlg_Show_Click",
  Single_Mode_Page_Show = "Single_Mode_Page_Show",
  CreateRole_Enter = "CreateRole_Enter",
  CreateRole_Page_Show = "CreateRole_Page_Show",
  CreateRole_Finish = "CreateRole_Finish",
  CreateRole_Req = "CreateRole_Req",
  Lobby_Enter = "Lobby_Enter",
  Lobby_Load_Over = "Lobby_Load_Over",
  Lobby_Page_Show = "Lobby_Page_Show",
  ABTest = "ABTest",
  WebSocket_GetLocalUrl = "WebSocket_GetLocalUrl",
  WebSocket_GetRomoteUrl = "WebSocket_GetRomoteUrl",
  Multi_Lobby_Enter = "Multi_Lobby_Enter",
  Multi_Lobby_Show = "Multi_Lobby_Show",
  Multi_Lobby_ServerConfig = "Multi_Lobby_ServerConfig",
  Multi_Lobby_RoomList_Data = "Multi_Lobby_RoomList_Data",
  Multi_Lobby_RoomList_Display = "Multi_Lobby_RoomList_Display",
  Multi_Lobby_MapList_Data = "Multi_Lobby_MapList_Data",
  Multi_Lobby_MapList_Display = "Multi_Lobby_MapList_Display",
  Multi_Lobby_Display = "Multi_Lobby_Display",
  Unknow_Request = "Unknow_Request",
  Query_Friend_List = "Query_Friend_List",
  Query_Mission_List = "Query_Mission_List",
  Query_Activity_List = "Query_Activity_List",
  Query_Visual_Announcement_All = "Query_Visual_Announcement_All",
  Query_Visual_Announcement_Act = "Query_Visual_Announcement_Act",
  Download_cfg_zip_file = "Download_cfg_zip_file",
  App_Pay_Launch = "App_Pay_Launch",
  App_Pay_Create_Internal_OrderID = "App_Pay_Create_Internal_OrderID",
  App_Pay_SDK_Process = "App_Pay_SDK_Process",
  App_Pay_Notify_Deliver_Goods = "App_Pay_Notify_Deliver_Goods"
}
ETechRegisterType = {
  Reg_Quicker = "Reg_Quicker",
  Reg_Question = "Reg_Question",
  Reg_FB = "Reg_FB",
  Reg_Google = "Reg_Google",
  Reg_Uname = "Reg_Uname",
  Reg_Uname_Auth = "Reg_Uname_Auth",
  Reg_Quicker_Auth = "Reg_Quicker_Auth",
  Reg_Question_Auth = "Reg_Question_Auth"
}
ETechLoginType = {
  Login_After_Reg_Question = "Login_After_Reg_Question",
  Login_Question = "Login_Question",
  Login_PWD = "Login_PWD",
  Login_Uname = "Login_Uname",
  Login_Quicker = "Login_Quicker",
  Login_Histroy_PWD = "Login_Histroy_PWD",
  Login_Histroy_Question = "Login_Histroy_Question",
  Login_Histroy_Token_Auth = "Login_Histroy_Token_Auth",
  Login_Histroy_UnClassify = "Login_Histroy_UnClassify",
  Login_Mobile = "Login_Mobile",
  Login_FB = "Login_FB",
  Login_Email = "Login_Email",
  Login_Honor = "Login_Honor",
  Login_Apple = "Login_Apple",
  Login_Google = "Login_Google",
  Login_Uname_Auth = "Login_Uname_Auth",
  Login_PWD_Auth = "Login_PWD_Auth",
  Login_Email_Auth = "Login_Email_Auth",
  Login_Question_Auth = "Login_Question_Auth",
  Login_FB_Auth = "Login_FB_Auth",
  Login_Honor_Auth = "Login_Honor_Auth"
}
TechRecordSceneIDs = {Login = "10000", Lobby = "9999"}

local function _debugPrint(...)
  local a = {
    ...
  }
  local paramCount = select("#", ...)
  do
    local info = debug.getinfo(2)
    if info then
      table.insert(a, 1, string.format("[%s:%d]", info.short_src or "", info.currentline or 0))
    end
  end
  local m = ""
  for i = 1, paramCount do
    local v = select(i, ...)
    if type(v) == "table" then
      local ss = table.tostring and table.tostring(v) or tostring(v)
      if 8000 < #ss then
        ss = string.sub(ss, 1, 8000)
      end
      m = m .. ss .. " "
    else
      local ss = tostring(v)
      if 8000 < #ss then
        ss = string.sub(ss, 1, 8000)
      end
      m = m .. ss .. " "
    end
  end
  if 8192 <= #m then
    m = string.sub(m, 1, 8191)
  end
  if paramCount <= 0 then
    m = "nil"
  end
  MiniLog(m)
end

function DebugTechRecordPrint(text, ...)
  if GetClientInfo():isPC() then
    _debugPrint("MNW\230\138\128\230\156\175\229\159\139\231\130\185>> " .. text, ...)
  elseif GetClientInfo():isAndroid() then
    _debugPrint("MNW\230\138\128\230\156\175\229\159\139\231\130\185>> " .. text, ...)
  end
end

function DebugCostTimePrint(text, ...)
  if GetClientInfo():isPC() then
    print("MNW\231\187\159\232\174\161\232\128\151\230\151\182>> " .. text, ...)
  elseif GetClientInfo():isAndroid() then
    print("MNW\231\187\159\232\174\161\232\128\151\230\151\182>> " .. text, ...)
  end
end

TechRecordUtils.Request_List = {}

local function AddRequest(request_id, extra_data)
  if not request_id then
    return
  end
  local data = {request_id = request_id, extra_data = extra_data}
  if extra_data then
    data.event_type = extra_data.event_type
  end
  if socket and socket.gettime then
    data.create_time = socket.gettime()
  end
  TechRecordUtils.Request_List[request_id] = data
end

local function RemoveRequest(request_id)
  TechRecordUtils.Request_List[request_id] = nil
end

local function RespRequest(request_id)
  local data = TechRecordUtils.Request_List[request_id]
  if not data then
    return nil
  end
  if socket and socket.gettime and data.create_time then
    data.cost_time = socket.gettime() - data.create_time
  end
  return data
end

local function RecordTechEvent(sceneId, eventType, code, msgTb, user_data)
  sceneId = sceneId and tostring(sceneId) or ""
  eventType = eventType and tostring(eventType) or "INVALID_EVENTTYPE"
  msgTb = msgTb or {}
  local standby2 = JSON:encode(msgTb)
  if standby2 then
    standby2 = string.gsub(standby2, "%&", "AND")
    if 300 < #standby2 then
      standby2 = string.sub(standby2, 1, 300)
    end
  end
  local scene_id = sceneId
  local card_id = "TECH_MARK"
  local comp_id = eventType
  local event_code = ""
  if code == ETechRecordCode.Request then
    event_code = "Request"
  elseif code == ETechRecordCode.OK then
    event_code = "Success"
  else
    event_code = "Failed"
  end
  local event_data = {
    standby1 = code,
    standby2 = standby2,
    standby3 = user_data and user_data.standby3,
    standby4 = user_data and user_data.standby4,
    standby5 = user_data and user_data.standby5,
    standby6 = user_data and user_data.standby6,
    standby7 = user_data and user_data.standby7
  }
  local login_flag, login_type
  if ETechRegisterType[eventType] then
    login_type = eventType
    login_flag = 1
    if string.find(eventType, "_Auth") then
      comp_id = ETechRecordType.LoginAuth
    else
      comp_id = ETechRecordType.LoginHttp
    end
    if code == ETechRecordCode.Request then
      DebugTechRecordPrint("reg_or_login request register_type=", login_type)
    else
      DebugTechRecordPrint("reg_or_login response register_type=", login_type)
    end
  elseif ETechLoginType[eventType] then
    login_type = eventType
    login_flag = 2
    if string.find(eventType, "_Auth") then
      comp_id = ETechRecordType.LoginAuth
    else
      comp_id = ETechRecordType.LoginHttp
    end
    if code == ETechRecordCode.Request then
      DebugTechRecordPrint("reg_or_login request login_type=", login_type)
    else
      DebugTechRecordPrint("reg_or_login response login_type=", login_type)
    end
  elseif eventType == ETechRecordType.Login_ReqNewToken then
    login_type = eventType
    login_flag = 3
    comp_id = ETechRecordType.LoginHttp
    if code == ETechRecordCode.Request then
      DebugTechRecordPrint("reg_or_login request replace token=", login_type)
    else
      DebugTechRecordPrint("reg_or_login response replace token=", login_type)
    end
  end
  if login_type then
    event_data.standby3 = tostring(login_type)
  end
  if msgTb.curl_code then
    event_data.standby4 = tostring(msgTb.curl_code)
  end
  if msgTb.cmd then
    event_data.standby5 = tostring(msgTb.cmd)
  end
  if login_flag then
    event_data.standby6 = tostring(login_flag)
  end
  if msgTb.object_uin then
    event_data.object_uin = tostring(msgTb.object_uin)
  end
  if user_data then
    if type(user_data) == "table" then
      if user_data.request_id then
        event_data.cid = user_data.request_id
      end
      if user_data.cost_time then
        DebugCostTimePrint("Event=", comp_id, ",Cost_Time=", user_data.cost_time)
      end
    else
      DebugTechRecordPrint("[RecordTechEvent]user_data is not table=", user_data, gDebugTraceback())
    end
  end
  local device_id = type(GetClientInfo().getDeviceID) == "function" and GetClientInfo():getDeviceID() or "cantget"
  DebugTechRecordPrint("scene_id=", scene_id, ",card_id=", card_id, ",comp_id=", comp_id, ",event_code=", event_code, ",event_data=", event_data, ",device_id=", device_id)
  for k, v in pairs(event_data) do
    if type(v) ~= "table" and type(v) ~= "string" then
      event_data[k] = tostring(v)
    end
  end
  standReportEvent(scene_id, card_id, comp_id, event_code, event_data)
end

local function RecordUrl(url)
  local cmd = GetHttpCmdFromUrl(url)
  local domain = GetDomainNameFromUrl(url)
  return domain, cmd
end

function TechRecordUtils.RecordReq(sceneId, eventType, params, user_data)
  params = params or {}
  if type(params) == "table" then
    if params.url then
      params.domain, params.cmd = RecordUrl(params.url)
      params.url = nil
    end
  elseif type(params) == "string" or type(params) == "number" then
    local detail = params
    params = {}
    params.detail = tostring(detail)
  else
    params = {}
  end
  if user_data and user_data.request_id then
    user_data.request_id = tostring(user_data.request_id)
    AddRequest(user_data.request_id, {
      scene_id = sceneId,
      event_type = eventType,
      params = params,
      user_data = user_data
    })
  end
  local ws_state = -1
  if AccountManager and AccountManager.conn then
    ws_state = AccountManager.conn.state
  end
  params.ws_state = ws_state
  local network_state = -1
  if GetClientInfo() and GetClientInfo().getNetworkState then
    network_state = GetClientInfo():getNetworkState(true)
  end
  params.network_state = network_state
  RecordTechEvent(sceneId, eventType, ETechRecordCode.Request, params, user_data)
end

function TechRecordUtils.RecordResp(sceneId, eventType, code, params, webData, user_data)
  code = code or ETechRecordCode.Data_Code_Empty
  if type(code) == "string" then
    local error_str = ""
    local find_idx = string.find(code, "attempt to")
    if find_idx and 0 <= find_idx then
      error_str = code
      code = ETechRecordCode.LuaError
      params = params or {}
      params.luaError = error_str
    end
  end
  local msg = {}
  msg.timesamp = os.time()
  if params then
    if type(params) == "table" then
      local detail = params.detail
      if detail then
        if type(detail) == "table" then
          msg.detail = JSON:encode(detail)
        elseif type(detail) == "string" then
          msg.detail = detail
        elseif type(detail) == "number" then
          msg.detail = tostring(detail)
        else
          msg.detail = "Invalid Detail"
        end
      end
    elseif type(params) == "string" then
      msg.detail = params
    end
  end
  if webData and type(webData) == "table" then
    if webData.http_code then
      msg.http_code = webData.http_code
    end
    if webData.curl_code then
      msg.curl_code = webData.curl_code
    end
    if webData.http_url then
      msg.url = tostring(webData.http_url)
    elseif webData.url then
      msg.url = tostring(webData.url)
    end
    if webData.http_url then
      msg.domain, msg.cmd = RecordUrl(webData.http_url)
      webData.http_url = nil
    elseif webData.url then
      msg.domain, msg.cmd = RecordUrl(webData.url)
      webData.url = nil
    end
  end
  if user_data and type(user_data) == "table" and user_data.request_id then
    user_data.request_id = tostring(user_data.request_id)
    local data = RespRequest(user_data.request_id)
    if data then
      if nil == sceneId then
        sceneId = data.extra_data.scene_id
        eventType = data.extra_data.event_type
        user_data = data.extra_data.user_data
      end
      data.cost_time = data.cost_time or 0
      msg.cost_time = math.ceil(data.cost_time * 1000)
      user_data.cost_time = msg.cost_time
    end
    RemoveRequest(user_data.request_id)
  end
  local ws_state = -1
  if AccountManager and AccountManager.conn then
    ws_state = AccountManager.conn.state
  end
  msg.ws_state = ws_state
  local network_state = -1
  if GetClientInfo() and GetClientInfo().getNetworkState then
    network_state = GetClientInfo():getNetworkState(true)
  end
  if msg then
    msg.url = nil
  end
  if user_data then
    user_data.url = nil
  end
  msg.network_state = network_state
  RecordTechEvent(sceneId, eventType, code, msg, user_data)
end
