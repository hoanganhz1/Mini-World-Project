local CreatorFestivalService = Class("CreatorFestivalService")
local instance

function CreatorFestivalService:GetInst()
  if instance == nil then
    instance = ClassList.CreatorFestivalService.instance()
  end
  return instance
end

function CreatorFestivalService:Init()
  self.define = {}
  self.data = {}
  self.data.findOnlineRoomByOwid = 0
  self.data.findFailCallback = nil
  self.data.downloadCallback = nil
  self.data.configCallback = nil
  self.data.taskFinishList = {}
  if GetInst("UserTaskDataManager") then
    GetInst("UserTaskDataManager"):RegisterEventListener("MissionEventRes", self.OnNoviceMissionEventResListener, self, {labelId = 2})
    GetInst("UserTaskDataManager"):RegisterEventListener("MissionEventReq", self.OnNoviceMissionEventReqListener, self, {labelId = 2})
  end
end

function CreatorFestivalService:RequestMapInfo(owids, callback)
  local function resp(maps, userdata)
    if callback then
      callback(maps, userdata)
    end
  end
  
  ReqMapInfo(owids, resp)
end

function CreatorFestivalService:GetMapInfoByOwid(owid)
  if owid == nil then
    return nil
  end
  return mapservice.mapInfoCache[owid]
end

function CreatorFestivalService:IsFindOnlineRoomByOwid(owid)
  return owid == self.data.findOnlineRoomByOwid
end

function CreatorFestivalService:FindOnlineRoomByOwid(owid, failcallback)
  if owid == nil then
    return
  end
  local map = self:GetMapInfoByOwid(owid)
  if map == nil then
    return
  end
  self.data.findOnlineRoomByOwid = owid
  self.data.findFailCallback = failcallback
  if GetInst("CreatorFestivalService") and GetInst("CreatorFestivalService"):IsFindOnlineRoomByOwid(owid) then
    SetMiniWorksOneKeyEnterRoomState(1)
    SearchSelectRoomOWByUin(map.author_uin, owid, map)
  end
end

function CreatorFestivalService:FindOnlineRoomByOwidFailCallBack(...)
  if self.data.findFailCallback then
    self.data.findFailCallback(...)
  end
end

function CreatorFestivalService:DownloadActivityMap(map, options, downloadCallback)
  self.data.downloadCallback = downloadCallback
  if not DownloadMap(map, options) then
    return false
  end
  return true
end

function CreatorFestivalService:UpdateDownloadMapState(...)
  if self.data.downloadCallback then
    return self.data.downloadCallback(...)
  end
  return false
end

function CreatorFestivalService:ReqAddCollectMap(owid, callback)
  if not CheckUin() then
    return
  end
  if IsMapCollected(owid) then
    return
  end
  local url = mapservice.getserver() .. "/miniw/map/?act=addCollect&fn=w" .. tostring(owid)
  url = UrlAddAuth(url)
  ShowLoadLoopFrame(true, "file:CreatorFestivalService -- func:ReqAddCollectMap")
  ns_http.func.rpc_string(url, function(...)
    ShowLoadLoopFrame(false)
    if callback then
      callback(owid, ...)
    end
  end, nil, nil, true)
end

function CreatorFestivalService:ReqRemoveCollectMap(owid)
  if not CheckUin() then
    return
  end
  if not IsMapCollected(owid) then
    return
  end
end

function CreatorFestivalService:OnReLogin()
  self.data.taskFinishList = {}
  self:ReqRotateConfig(nil)
end

function CreatorFestivalService:ReqRotateConfig(callback)
  if self.data.rotateConfig and callback then
    callback(self.data.rotateConfig)
  end
  self.data.configCallback = callback
  local file_name_, download_ = getLuaConfigFileInfo("rotate_config")
  ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s.rotate_config, function(ret)
    self:RespRotateConfig(ret)
  end, "cdn")
end

function CreatorFestivalService:RespRotateConfig(ret)
  if ret then
    self.data.rotateConfig = ret
  end
  if self.data.configCallback then
    self.data.configCallback(ret)
  end
end

function CreatorFestivalService:GetCloseTime()
  if self.data.rotateConfig then
    return self.data.rotateConfig.closeTime
  end
  return nil
end

function CreatorFestivalService:GetMapIds()
  if self.data.rotateConfig then
    return self.data.rotateConfig.map
  end
  return nil
end

function CreatorFestivalService:GetJump()
  if self.data.rotateConfig then
    return self.data.rotateConfig.jump
  end
  return nil
end

function CreatorFestivalService:GetRotateConfig()
  return self.data.rotateConfig
end

function CreatorFestivalService:AddTaskFinish(taskId, value)
  self.data.taskFinishList[taskId] = value
end

function CreatorFestivalService:GetTaskFinishList()
  return self.data.taskFinishList
end

function CreatorFestivalService:GetTaskFinishListByTaskId(taskId)
  return self.data.taskFinishList[taskId]
end

function CreatorFestivalService:OnNoviceMissionEventResListener(labelid, value)
  if labelid ~= 2 or value == nil then
    return
  end
  
  local function callBack()
    global_jump_ui(45)
  end
  
  for kk, vv in pairs(value.task or {}) do
    self:AddTaskFinish(kk, vv)
    local task = GetInst("UserTaskDataManager"):GetTaskInfoById(labelid, kk)
    if task and vv.status and vv.status > 0 and vv.value and not GetClientInfo():isPC() then
      local param = {
        taskId = task.taskId,
        labelId = labelid,
        name = string.format(task.name, vv.value or 0, task.target or 1),
        bonus = "\230\138\189\229\165\150\229\136\184x1",
        click_callback = callBack,
        from = "CreatorFestival",
        rewardDesc = "\230\129\173\229\150\156\229\174\140\230\136\144\229\136\155\233\128\160\232\138\130\228\187\187\229\138\161",
        btnTitle = GetS(70558)
      }
      if not GetInst("UIManager"):GetCtrl("RewardTipsFrame") or not getglobal("RewardTipsFrame"):IsShown() then
        GetInst("UIManager"):Open("RewardTipsFrame")
      end
      GetInst("UIManager"):GetCtrl("RewardTipsFrame"):AddRewardTip1InfoQueue(param)
    end
  end
  if IsUIFrameShown("CreatorFestival") then
    local ctrl = GetInst("UIManager"):GetCtrl("CreatorFestivalLottery")
    if ctrl then
      ctrl:OnTaskFinish()
    end
  end
end

function CreatorFestivalService:OnNoviceMissionEventReqListener(param)
  if param == nil then
    return true
  end
  local NoviceMission = GetInst("UserTaskDataManager"):GetTasksInfoByLabelId(2)
  for kk, vv in pairs(NoviceMission or {}) do
    if vv.event == param.event and param.event == GetInst("UserTaskDataManager").define.EventType.MapPlayTime and param.value < vv.target then
      return false
    end
  end
  return true
end

function CreatorFestivalService:isCollectedMap(owid)
  if mapservice.collectMapAllOwids then
    for k, v in pairs(mapservice.collectMapAllOwids) do
      if v == owid then
        return true
      end
    end
  end
  return false
end

function CreatorFestivalService:AddCollectMapReq(map)
  if not CheckUin() then
    return
  end
  if self:isCollectedMap(map.owid) then
    return
  end
  if mapservice.addingCollectMap == nil then
    mapservice.addingCollectMap = map
    local url = mapservice.getserver() .. "/miniw/map/?act=addCollect&fn=w" .. tostring(map.owid)
    url = UrlAddAuth(url)
    Log("  url = " .. url)
    ShowLoadLoopFrame(true, "file:mapservice -- func:ReqAddCollectMap")
    ns_http.func.rpc_string(url, RespAddCollectMap, nil, nil, true)
    MapHandleReport("Collection", 0, map.owid)
  end
end

function CreatorFestivalService:RemoveCollectMapReq(map)
  if not CheckUin() then
    return
  end
  if mapservice.removingCollectMap == nil then
    mapservice.removingCollectMap = map
    local url = mapservice.getserver() .. "/miniw/map/?act=delCollect&fn=w" .. tostring(map.owid)
    url = UrlAddAuth(url)
    ShowLoadLoopFrame(true, "file:mapservice -- func:ReqRemoveCollectMap")
    ns_http.func.rpc_string(url, RespRemoveCollectMap, nil, nil, true)
    MapHandleReport("CancelCollection", 0, map.owid)
  end
end
