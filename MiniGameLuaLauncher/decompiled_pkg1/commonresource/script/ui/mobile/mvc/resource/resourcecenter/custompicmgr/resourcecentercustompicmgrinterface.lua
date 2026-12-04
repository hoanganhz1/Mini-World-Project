local ResourceCenterCustomPicMgrInterface = Class("ResourceCenterCustomPicMgrInterface")
local instance

function ResourceCenterCustomPicMgrInterface:GetInst()
  if instance == nil then
    instance = ClassList.ResourceCenterCustomPicMgrInterface.instance()
    if instance and instance.Init then
      instance:Init()
    end
  end
  return instance
end

function ResourceCenterCustomPicMgrInterface:Init()
  self.data = {}
  self.data.transportMapRecodeTab = {}
  self.data.checkTransportInfoList = {}
end

function ResourceCenterPicListBox_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ResourceCenterCustomPicMgr"):ResourceListUpdateCellInfo(tableView, index)
end

function ResourceCenterPicListBox_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("ResourceCenterCustomPicMgr"):ResourceListGetCellCount(tableView)
end

function ResourceCenterPicListBox_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ResourceCenterCustomPicMgr"):ResourceListGetCellSize(tableView, index)
end

function ResourceCenterPicListBox_tableCellWillRecycle(tableView, cell)
  GetInst("UIManager"):GetCtrl("ResourceCenterCustomPicMgr"):ResourceListRecycleCell(tableView, cell)
end

function RC_CustomPicLibIsOpen()
  if not (ns_version and ns_version.Picture_Library_switch and ns_version.Picture_Library_switch.creator_limit) or ns_version.Picture_Library_switch.creator_limit == 0 then
    return true
  end
  return check_apiid_ver_conditions(ns_version.Picture_Library_switch, false)
end

function ResourceCenterCustomPicMgrInterface:GetFolderInfo()
  if not RC_CustomPicLibIsOpen() then
    return {}
  end
  local ctrl = GetInst("UIManager"):GetCtrl("ResourceCenterCustomPicMgr")
  if ctrl then
    return ctrl.model:GetAllResourcesTable()
  end
  return {}
end

function ResourceCenterCustomPicMgrInterface:HasCustomPic()
  if not RC_CustomPicLibIsOpen() then
    return 0
  end
  local ctrl = GetInst("UIManager"):GetCtrl("ResourceCenterCustomPicMgr")
  if ctrl then
    return ctrl.model:HasPicture()
  end
  return 0
end

function RC_CustomPicLibSetResIcon(type, iconUI, filename, resType)
  local ctrl = GetInst("UIManager"):GetCtrl("ResourceCenterCustomPicMgr")
  if ctrl then
    local picInfo = ctrl.model:GetPicInfoByName(filename)
    if picInfo then
      local iconSize = {width = 25, height = 25}
      GetInst("ResourceDataManager"):SetIconCustomPic(iconUI, picInfo.id, false, iconSize, false, true)
    end
  end
end

function ResourceCenterCustomPicMgrInterface:StandReportEventWithParam(oID, event)
  local sceneID = "34"
  local cID = "MINI_RESOURCECENTER_MAINLIBRARYCUSTOMPICTURE_CONTAINER"
  local eventTb = {cid = 0}
  local owid = G_GetFromMapid()
  eventTb.cid = tostring(owid)
  standReportEvent(sceneID, cID, oID, event, eventTb)
end

function ResourceCenterCustomPicMgrInterface:getFromOwidAndFromUin()
  local fromOwid = 0
  local uinFromOwid = 0
  if IsRoomOwner() or AccountManager:getMultiPlayer() == 0 then
    local wdesc = AccountManager:getCurWorldDesc()
    if wdesc == nil then
      return fromOwid, uinFromOwid
    end
    print("wdesc.fromowid wdesc.worldid", wdesc.worldid, wdesc.fromowid)
    fromOwid = wdesc.fromowid
    uinFromOwid = getFromOwid(wdesc.fromowid)
    if wdesc.fromowid == 0 then
      fromOwid = wdesc.worldid
      uinFromOwid = AccountManager:getUin()
    end
  else
    fromOwid = DeveloperFromOwid
    uinFromOwid = getFromOwid(fromOwid)
  end
  return fromOwid, uinFromOwid
end

function ResourceCenterCustomPicMgrInterface:checkTransport(uin, callBack)
  local fromOwid, uinFromOwid = self:getFromOwidAndFromUin()
  print("getFromOwidAndFromUin:fromOwid, uinFromOwid", fromOwid, uinFromOwid)
  
  local function func(transportFlg)
    local tmpUin = uin
    if transportFlg then
      tmpUin = uinFromOwid
      if uin == 6666 and tmpUin ~= 1231361936 then
        tmpUin = 1231361936
      end
    end
    return callBack(tmpUin, transportFlg)
  end
  
  if get_game_env() >= 10 and fromOwid ~= 0 and uinFromOwid ~= 0 then
    if self.data.transportMapRecodeTab[fromOwid] ~= nil then
      func(self.data.transportMapRecodeTab[fromOwid])
    else
      self:reqAuthorWidList(fromOwid, func)
    end
  else
    func(false)
  end
end

function ResourceCenterCustomPicMgrInterface:reqAuthorWidList(fromOwid, callBack)
  if self.data.checkTransportInfoList[fromOwid] then
    table.insert(self.data.checkTransportInfoList[fromOwid], callBack)
    return
  end
  self.data.checkTransportInfoList[fromOwid] = {callBack}
  self:reqAuthorWid(fromOwid)
end

function ResourceCenterCustomPicMgrInterface:rspAuthorWidList(fromOwid)
  local callBackList = self.data.checkTransportInfoList[fromOwid] or {}
  for _, callback in ipairs(callBackList) do
    callback(self.data.transportMapRecodeTab[fromOwid])
  end
  self.data.checkTransportInfoList[fromOwid] = nil
end

function ResourceCenterCustomPicMgrInterface:reqAuthorWid(fromOwid)
  local url = mapservice.getserver() .. "/miniw/map/?act=get_single_map_info&fn=" .. fromOwid
  url = UrlAddAuth(url)
  ns_http.func.rpc(url, function(ret)
    local source_map
    if CheckHttpRpcRet(ret, true) and ret._k_ == fromOwid then
      local servermap = ret.select or ret.normal
      if servermap then
        source_map = servermap.author_wid
      end
    end
    print("reqAuthorWid: fromOwid, source_map", fromOwid, source_map)
    self.data.transportMapRecodeTab[fromOwid] = source_map ~= nil
    self:rspAuthorWidList(fromOwid)
  end, nil, nil, true)
end
