local CloudArchiveInterface = Class("CloudArchiveInterface")
local instance

local function urlDecode(s)
  s = string.gsub(s, "%%(%x%x)", function(h)
    return string.char(tonumber(h, 16))
  end)
  return s
end

local function urlEncode(s)
  s = string.gsub(s, "([^%w%.%- _])", function(c)
    return string.format("%%%02X", string.byte(c))
  end)
  return string.gsub(s, " ", "+")
end

function CloudArchiveInterface:GetInst()
  if instance == nil then
    instance = ClassList.CloudArchiveInterface.instance()
  end
  return instance
end

function CloudArchiveInterface:Init()
  print("CloudArchiveInterface:Init", ns_version and ns_version.proxy_url)
  local rent_server = GetRentServerByCountryCode()
  if rent_server then
    self.serverUrl = rent_server
  end
  if not self.serverUrl then
    DebugCloudArchiveLog("CloudArchiveInterface  get ns_version.proxy_url error !!!!!!!!!!!")
  end
  self.interfaceName = {}
  self.interfaceName.buyRoom = "/miniw/rent_server?act=buy_room&"
  self.interfaceName.enterRoom = "/miniw/rent_server?act=enter_room&"
  self.interfaceName.getUinRoomList = "/miniw/rent_server?act=getUinCloudRoomList&"
  self.interfaceName.settingRoom = "/miniw/rent_server?act=setting_room&"
  self.interfaceName.resetRoom = "/miniw/rent_server?act=setting_room&"
  self.interfaceName.deleteRoomAndMap = "/miniw/map?act=map_rm_rent&"
  self.interfaceName.uploadRentRet = "/miniw/rent_server?act=upload_rent_ret&"
  self.interfaceName.addCloudRoom = "/miniw/rent_server?act=add_cloud_room&"
  self.interfaceName.setMultiRoom = "/miniw/rent_server?act=set_multi_room&"
  self.interfaceName.backupRoom = "/miniw/rent_server?act=setting_room&"
  self.interfaceName.saveCurrentCloudBackup = "/miniw/rent_server?act=save_current_cloud_backup&"
  self.urlEncode = urlEncode
  self.backupTimeOut = 30
  DebugCloudArchiveLog("CloudArchiveInterface init finish")
end

local function urlEncode(s)
  s = string.gsub(s, "([^%w%.%- _])", function(c)
    return string.format("%%%02X", string.byte(c))
  end)
  return string.gsub(s, " ", "+")
end

function CloudArchiveInterface:UrlEncodeParam(paramList, paramName)
  if paramList[paramName] then
    paramList[paramName] = urlEncode(paramList[paramName])
  end
end

function CloudArchiveInterface:LinkUrlParam(paramList)
  local paramStr = ""
  local index = 0
  for key, value in pairs(paramList) do
    if 1 <= index then
      paramStr = paramStr .. "&"
    end
    paramStr = paramStr .. key .. "=" .. tostring(value)
    index = index + 1
  end
  if index == 0 then
    return ""
  end
  return paramStr
end

function CloudArchiveInterface:CheckUrlParamIsEnough(needList, paramList)
  if #paramList == 0 then
    return true
  end
  for _, needKey in ipairs(needList) do
    local checkRet = false
    for gotKey, gotValue in pairs(paramList) do
      if string.len(gotValue) == 0 then
        print("warning! url param Value is empty, Key =", gotKey)
      end
      if needKey == gotKey then
        checkRet = true
        break
      end
    end
    if not checkRet then
      DebugCloudArchiveLog("error!!! url param is not enough, keyword ==", needValue)
      return false
    end
  end
  return true
end

function CloudArchiveInterface:BuyRoom(inputParamList, userdata, callback)
  if not self.serverUrl then
    DebugCloudArchiveLog("BuyRoom error!!! serverUrl is nil")
    return
  end
  if not self:CheckUrlParamIsEnough({"room_type"}, inputParamList) then
    return
  end
  local paramList = {}
  paramList.duration_day = "90"
  paramList.confirm = "135"
  paramList.reason = "box_pay"
  local paramStr = self:LinkUrlParam(paramList)
  local inputStr = self:LinkUrlParam(inputParamList)
  paramStr = paramStr .. "&" .. inputStr .. "&" .. http_getS1Map()
  local fullUrl = self.serverUrl .. self.interfaceName.buyRoom .. paramStr
  DebugCloudArchiveLog("RentServer fullUrl = ", fullUrl)
  ns_http.func.rpc(fullUrl, callback, userdata, nil, false)
end

function CloudArchiveInterface:UploadRentRet(inputParamList, userdata, callback)
  if not self.serverUrl then
    DebugCloudArchiveLog("UploadRentRet error!!! serverUrl is nil")
    return
  end
  if not self:CheckUrlParamIsEnough({
    "room_id",
    "worldid",
    "fromowid",
    "label",
    "worldtype",
    "room_name",
    "room_memo",
    "password",
    "auth_friend",
    "auth_white_list",
    "czb_uuid"
  }, inputParamList) then
    return
  end
  local paramList = {}
  local paramStr = self:LinkUrlParam(paramList)
  local inputStr = self:LinkUrlParam(inputParamList)
  paramStr = paramStr .. "&" .. inputStr .. "&" .. http_getS1Map()
  local fullUrl = self.serverUrl .. self.interfaceName.uploadRentRet .. paramStr
  DebugCloudArchiveLog("uploadRentRet fullUrl = ", fullUrl)
  ns_http.func.rpc(fullUrl, callback, userdata, nil, false)
end

function CloudArchiveInterface:AddCloudRoom(inputParamList, userdata, callback)
  if not self.serverUrl then
    DebugCloudArchiveLog("AddCloudRoom error!!! serverUrl is nil")
    return
  end
  if not self:CheckUrlParamIsEnough({
    "wid",
    "fromowid",
    "label",
    "worldtype",
    "room_name",
    "room_memo",
    "password",
    "auth_friend",
    "auth_white_list",
    "friend_interact",
    "czb_uuid"
  }, inputParamList) then
    return
  end
  self:UrlEncodeParam(inputParamList, "room_name")
  self:UrlEncodeParam(inputParamList, "room_memo")
  local paramList = {}
  paramList.rent_section = GetCloudServerZone()
  local paramStr = self:LinkUrlParam(paramList)
  local inputStr = self:LinkUrlParam(inputParamList)
  paramStr = paramStr .. "&" .. inputStr .. "&" .. http_getS1Map()
  local fullUrl = self.serverUrl .. self.interfaceName.addCloudRoom .. paramStr
  DebugCloudArchiveLog("AddCloudRoom fullUrl = ", fullUrl)
  ns_http.func.rpc(fullUrl, callback, userdata, nil, false)
end

function CloudArchiveInterface:SettingRoom(inputParamList, userdata, callback)
  if not self.serverUrl then
    DebugCloudArchiveLog("SettingRoom error!!! serverUrl is nil")
    return
  end
  if not self:CheckUrlParamIsEnough({"room_id"}, inputParamList) then
    return
  end
  self:UrlEncodeParam(inputParamList, "room_name")
  self:UrlEncodeParam(inputParamList, "room_memo")
  local paramList = {}
  paramList.mmsum = "3411f5f824f8cc1662090756"
  paramList.cthash = "9b3a92f2eb"
  paramList.op = "info"
  local paramStr = self:LinkUrlParam(paramList)
  local inputStr = self:LinkUrlParam(inputParamList)
  paramStr = paramStr .. "&" .. inputStr .. "&" .. http_getS1Map()
  local fullUrl = self.serverUrl .. self.interfaceName.settingRoom .. paramStr
  DebugCloudArchiveLog("settingRoom fullUrl = ", fullUrl)
  ns_http.func.rpc(fullUrl, callback, userdata, nil, false)
end

function CloudArchiveInterface:SetMultiRoom(inputParamList, userdata, callback)
  if not self.serverUrl then
    DebugCloudArchiveLog("SetMultiRoom error!!! serverUrl is nil")
    return
  end
  if not self:CheckUrlParamIsEnough({"room_id"}, inputParamList) then
    return
  end
  local paramList = {}
  paramList.mmsum = "3411f5f824f8cc1662090756"
  paramList.cthash = "9b3a92f2eb"
  paramList.op = "info"
  local paramStr = self:LinkUrlParam(paramList)
  local inputStr = self:LinkUrlParam(inputParamList)
  paramStr = paramStr .. "&" .. inputStr .. "&" .. http_getS1Map()
  local fullUrl = self.serverUrl .. self.interfaceName.setMultiRoom .. paramStr
  DebugCloudArchiveLog("SetMultiRoom fullUrl = ", fullUrl)
  ns_http.func.rpc(fullUrl, callback, userdata, nil, false)
end

function CloudArchiveInterface:GetUinRoomList(inputParamList, userdata, callback)
  if not self.serverUrl then
    DebugCloudArchiveLog("GetUinRoomList error!!! serverUrl is nil")
    return
  end
  if not self:CheckUrlParamIsEnough({"op_uin"}, inputParamList) then
    return
  end
  local paramList = {}
  local paramStr = self:LinkUrlParam(paramList)
  local inputStr = self:LinkUrlParam(inputParamList)
  paramStr = paramStr .. "&" .. inputStr .. "&" .. http_getS1Map()
  local fullUrl = self.serverUrl .. self.interfaceName.getUinRoomList .. paramStr
  DebugCloudArchiveLog("getUinRoomList fullUrl = ", fullUrl)
  ns_http.func.rpc(fullUrl, function(callbackData, userData)
    if callbackData and callback then
      callback(callbackData, userData)
    else
      DebugCloudArchiveLog("getUinRoomList server resp format error")
      callback({}, userData)
    end
  end, userdata, nil, false)
end

function CloudArchiveInterface:EnterRoom(inputParamList, userdata, callback)
  if not self.serverUrl then
    DebugCloudArchiveLog("EnterRoom error!!! serverUrl is nil")
    return
  end
  if not self:CheckUrlParamIsEnough({"room_id"}, inputParamList) then
    return
  end
  local paramList = {}
  local paramStr = self:LinkUrlParam(paramList)
  local inputStr = self:LinkUrlParam(inputParamList)
  paramStr = paramStr .. "&" .. inputStr .. "&" .. http_getS1Map()
  local fullUrl = self.serverUrl .. self.interfaceName.enterRoom .. paramStr
  DebugCloudArchiveLog("EnterRoom fullUrl = ", fullUrl)
  ns_http.func.rpc(fullUrl, callback, userdata, nil, false)
end

function CloudArchiveInterface:ResetRoom(inputParamList, userdata, callback)
  if not self.serverUrl then
    DebugCloudArchiveLog("ResetRoom error!!! serverUrl is nil")
    return
  end
  if not self:CheckUrlParamIsEnough({"room_id"}, inputParamList) then
    return
  end
  local paramList = {}
  paramList.op = "cleanup_room"
  local paramStr = self:LinkUrlParam(paramList)
  local inputStr = self:LinkUrlParam(inputParamList)
  paramStr = paramStr .. "&" .. inputStr .. "&" .. http_getS1Map()
  local fullUrl = self.serverUrl .. self.interfaceName.resetRoom .. paramStr
  DebugCloudArchiveLog("ResetRoom fullUrl = ", fullUrl)
  ns_http.func.rpc(fullUrl, callback, userdata, nil, false)
end

function CloudArchiveInterface:DeleteRoomAndMap(inputParamList, userdata, callback)
  if not mapservice.getserver() then
    DebugCloudArchiveLog("DeleteRoomAndMap error!!! mapservice.getserver() is nil")
    return
  end
  if not self:CheckUrlParamIsEnough({"fn"}, inputParamList) then
    return
  end
  local paramList = {}
  paramList.cancel_checking = 0
  local paramStr = self:LinkUrlParam(paramList)
  local inputStr = self:LinkUrlParam(inputParamList)
  paramStr = paramStr .. "&" .. inputStr .. "&" .. http_getS1Map()
  local fullUrl = mapservice.getserver() .. self.interfaceName.deleteRoomAndMap .. paramStr
  DebugCloudArchiveLog("DeleteRoomAndMap fullUrl = ", fullUrl)
  ns_http.func.rpc(fullUrl, callback, userdata, nil, false)
end

function CloudArchiveInterface:BackupOperation(opType, inputParamList, userdata, callback)
  if not self.serverUrl then
    DebugCloudArchiveLog("BackupOperation error!!! serverUrl is nil")
    return
  end
  local paramList = {}
  paramList.op = opType
  local paramStr = self:LinkUrlParam(paramList)
  local inputStr = self:LinkUrlParam(inputParamList)
  paramStr = paramStr .. "&" .. inputStr .. "&" .. http_getS1Map()
  local fullUrl = self.serverUrl .. self.interfaceName.backupRoom .. paramStr
  DebugCloudArchiveLog("BackupOperation [" .. opType .. "] fullUrl = ", fullUrl)
  ns_http.func.rpc(fullUrl, callback, userdata, nil, false, nil, self.backupTimeOut, self.backupTimeOut)
end

function CloudArchiveInterface:SaveCurrentCloudBackup(inputParamList, userdata, callback)
  if not self.serverUrl then
    DebugCloudArchiveLog("SaveCurrentCloudBackup error!!! serverUrl is nil")
    return
  end
  local paramList = {}
  local paramStr = self:LinkUrlParam(paramList)
  local inputStr = self:LinkUrlParam(inputParamList)
  paramStr = paramStr .. "&" .. inputStr .. "&" .. http_getS1Map()
  local fullUrl = self.serverUrl .. self.interfaceName.saveCurrentCloudBackup .. paramStr
  DebugCloudArchiveLog("SaveCurrentCloudBackup fullUrl = ", fullUrl)
  ns_http.func.rpc(fullUrl, callback, userdata, nil, false)
end

function CloudArchiveInterface:SaveCurrentCloudBackup_Post(inputParamList, userdata, callback)
  if not self.serverUrl then
    DebugCloudArchiveLog("SaveCurrentCloudBackup error!!! serverUrl is nil")
    return
  end
  local paramList = {}
  local paramStr = self:LinkUrlParam(paramList)
  local inputStr = self:LinkUrlParam(inputParamList)
  paramStr = paramStr .. "&" .. inputStr .. "&" .. http_getS1Map()
  local long_param = url_addParams(paramStr)
  local saveCurrentCloudBackup = "/miniw/rent_server?act=save_current_cloud_backup"
  local fullUrl = self.serverUrl .. saveCurrentCloudBackup
  DebugCloudArchiveLog("SaveCurrentCloudBackup Url = ", fullUrl)
  local long_url_ = url_addParams(fullUrl .. paramStr)
  DebugCloudArchiveLog("SaveCurrentCloudBackup paramStr = ", long_url_)
  local header = "Content-Type:application/x-www-form-urlencoded"
  local seatData = "aaa=111"
  ns_http.func.rpc_do_http_post(long_url_, callback, userdata, seatData, header, self.backupTimeOut, self.backupTimeOut)
end

function CloudArchiveInterface:TestEnter()
  local inputParamList = {get_cost = "1"}
end
