local NationalCreateFestivalMgr = ClassEx("NationalCreateFestivalMgr")
local instance

function NationalCreateFestivalMgr:GetInst()
  if instance == nil then
    instance = ClassList.NationalCreateFestivalMgr.instance()
  end
  return instance
end

function NationalCreateFestivalMgr:Init()
  self.def_cfgKey = "NationalCreateFestival"
  self.activityTime = {
    os.time({
      year = 2022,
      month = 7,
      day = 13,
      hour = 0,
      min = 0,
      sec = 0
    }),
    os.time({
      year = 2022,
      month = 7,
      day = 20,
      hour = 0,
      min = 0,
      sec = 0
    }),
    os.time({
      year = 2022,
      month = 8,
      day = 14,
      hour = 0,
      min = 0,
      sec = 0
    }),
    os.time({
      year = 2022,
      month = 8,
      day = 25,
      hour = 0,
      min = 0,
      sec = 0
    }),
    os.time({
      year = 2022,
      month = 8,
      day = 27,
      hour = 0,
      min = 0,
      sec = 0
    }),
    os.time({
      year = 2022,
      month = 9,
      day = 2,
      hour = 0,
      min = 0,
      sec = 0
    })
  }
  self.showRangeTime = {
    startTime = os.time({
      year = 2022,
      month = 7,
      day = 13,
      hour = 0,
      min = 0,
      sec = 0
    }),
    endTime = os.time({
      year = 2022,
      month = 8,
      day = 26,
      hour = 0,
      min = 0,
      sec = 0
    })
  }
  self.setCreateTime = os.time({
    year = 2022,
    month = 7,
    day = 1,
    hour = 0,
    min = 0,
    sec = 0
  })
  self.picList = nil
  self.isOverTime = os.time({
    year = 2022,
    month = 8,
    day = 31,
    hour = 23,
    min = 59,
    sec = 59
  })
  self.enterDvpTime = nil
  self.isGainVisualConfig = false
  self.testNowTime = getServerTime()
end

function NationalCreateFestivalMgr:InitMissionConfg(config_parse)
  if not config_parse or not config_parse[23] then
    return
  end
  self.config_parse = config_parse[23]
  print("--NationalCreateFestivalMgr:InitMissionConfg--config_parse = ", self.config_parse)
  if self.config_parse.taskList and self.config_parse.taskList[1] and self.config_parse.taskList[1].mission then
    self.config_task = {}
    for key, value in ipairs(self.config_parse.taskList[1].mission) do
      value.taskId = key
      self.config_task[key] = value
    end
  end
  if self.config_parse.store then
    self.config_store = {}
    for k, v in pairs(self.config_parse.store.goods) do
      self.config_store[k] = {
        id = v.items[1].id,
        num = v.items[1].num,
        price = v.price,
        limit = v.limit
      }
    end
  end
  self.Task_Event = {
    Task018 = 18,
    Task031 = 31,
    Task007 = 7,
    Task040 = 40
  }
end

function NationalCreateFestivalMgr:ReqCreateFestivalCfg(callback)
  GetInst("VisualCfgMgr"):ReqCfg(self.def_cfgKey, function(code, ret)
    if code == 0 then
      self:InitCfg()
      if callback then
        callback()
      end
    end
  end)
end

function NationalCreateFestivalMgr:InitCfg()
  local tb = GetInst("VisualCfgMgr"):GetCfg(self.def_cfgKey) or {}
  print("--NationalCreateFestivalMgr:InitCfg--tb: ", tb)
  if not tb[self.def_cfgKey] then
    return
  end
  tb = copy_table(tb[self.def_cfgKey])
  local isOverTime = tb.IsOverTime
  if isOverTime and isOverTime.time and isOverTime.time ~= "" then
    local strTable = string.split(isOverTime.time, "-")
    if #strTable == 3 then
      self.isOverTime = os.time({
        year = tonumber(strTable[1]),
        month = tonumber(strTable[2]),
        day = tonumber(strTable[3]),
        hour = 23,
        min = 59,
        sec = 59
      })
    end
  end
  if tb.StagePicList and tb.StagePicList.picsList then
    self.picList = tb.StagePicList.picsList
  end
  if tb.StageUrl and tb.StageUrl.stageUrl then
    self.stageUrl = tb.StageUrl.stageUrl
  end
  if tb.JumpParam and tb.JumpParam.jumpInfo then
    self.jumpInfo = tb.JumpParam.jumpInfo
  end
  if tb.NationalCreateFestivalSwitch then
    self.activityIsOpen = tb.NationalCreateFestivalSwitch.activityIsOpen
    self.btnIsOpen = tb.NationalCreateFestivalSwitch.btnIsOpen
  end
  if tb.createFesvitalTagId and tb.createFesvitalTagId.id then
    self.createFesvitalTagId = tonumber(tb.createFesvitalTagId.id) or -666
  end
  self.isGainVisualConfig = true
end

function NationalCreateFestivalMgr:isShowFestivalCheck()
  local isShow = false
  local showRangeTime = self.showRangeTime
  if showRangeTime and showRangeTime.startTime and showRangeTime.endTime then
    local now = self:GetTimeNow()
    isShow = now >= showRangeTime.startTime and now < showRangeTime.endTime
  end
  return isShow
end

function NationalCreateFestivalMgr:OpenMainView(param)
  local function cb()
    if not self.activityIsOpen then
      return
    end
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/common_comp",
      "miniui/miniworld/common",
      "miniui/miniworld/NationalCreateFestival"
    })
    GetInst("MiniUIManager"):OpenUI("NationalCreateFestival", "miniui/miniworld/NationalCreateFestival", "NationalCreateFestivalAutoGen", param)
    HideMiniLobby()
    if self:IsOverActivity() then
      ShowGameTips("\230\180\187\229\138\168\229\183\178\231\187\143\231\187\147\230\157\159")
    end
  end
  
  if not self.isGainVisualConfig then
    self:ReqCreateFestivalCfg(cb)
  else
    cb()
  end
end

function NationalCreateFestivalMgr:CloseUI()
  local ctrl = GetInst("MiniUIManager"):GetCtrl("NationalCreateFestival")
  if ctrl and GetInst("MiniUIManager"):IsShown("NationalCreateFestival") then
    ctrl:BtnCloseClick()
  end
end

function NationalCreateFestivalMgr:SetTimeNow(index)
  self.testNowTime = self.activityTime[index] + 100
end

function NationalCreateFestivalMgr:GetTimeNow()
  return getServerTime()
end

function NationalCreateFestivalMgr:IsOverActivity()
  local now = self:GetTimeNow()
  return now > self.isOverTime
end

function NationalCreateFestivalMgr:GetStageInfo()
  local param = {stage = 1}
  if not self.activityTime or type(self.activityTime) ~= "table" then
    return param
  end
  local now = self:GetTimeNow()
  local len = #self.activityTime
  if now < self.activityTime[1] then
    if self.picList and self.picList[1] then
      param.pic = self.picList[1]
    end
  elseif now >= self.activityTime[len - 1] then
    param.stage = len - 1
    if self.picList and self.picList[len - 1] then
      param.pic = self.picList[len - 1]
    end
  else
    for i = 1, len do
      local j = i + 1
      if len >= j then
        local m = self.activityTime[i]
        local n = self.activityTime[j]
        if now >= m and now < n then
          param.stage = i
          if self.picList and self.picList[i] then
            param.pic = self.picList[i]
          end
          break
        end
      end
    end
  end
  return param
end

function NationalCreateFestivalMgr:EnterWorldRecordTime(worldInfo)
  if self:IsOverActivity() then
    return
  end
  if not self.Task_Event then
    return
  end
  if worldInfo then
    local isMyOwnUnUploadMap = GetInst("lobbyDataManager"):IsMyOwnUnUploadMapArchive(worldInfo)
    local isEditMap = worldInfo.worldtype == 1 or worldInfo.worldtype == 3 or worldInfo.worldtype == 4 or worldInfo.worldtype == 5
    if isMyOwnUnUploadMap and isEditMap then
      if worldInfo.worldid then
        GetInst("lobbyDataManager"):AddLastEditTime(worldInfo.worldid, os.time())
      end
      self.enterDvpTime = os.time()
    end
  end
end

function NationalCreateFestivalMgr:SubmibEditTaskFinish()
  if not self.Task_Event then
    return
  end
  if self.enterDvpTime then
    local curtime = os.time()
    local difftime = os.difftime(curtime, self.enterDvpTime)
    if 0 < difftime then
      GetInst("NationalCreateFestivalService"):SendTaskFinish(self.Task_Event.Task031, difftime)
    end
    self.enterDvpTime = nil
  end
end

function NationalCreateFestivalMgr:SubmibInviteFriendTaskFinish()
  if self:IsOverActivity() then
    return
  end
  if not self.Task_Event then
    return
  end
  GetInst("NationalCreateFestivalService"):SendTaskFinish(self.Task_Event.Task007, 1)
end

function NationalCreateFestivalMgr:checkSubmibUpdateMapTask()
  if self:IsOverActivity() then
    return
  end
  if not self.Task_Event then
    return
  end
  GetInst("lobbyDataManager"):RequestMapArchiveInfo(function(maps)
    local uin = AccountManager:getUin() or get_default_uin()
    local count = 0
    local haveMap = getkv("__haveReport_TaskMapId__") or {}
    if not haveMap[uin] then
      haveMap[uin] = {}
    end
    for index, map in ipairs(maps) do
      local owid = map.owid
      local worldDesc = AccountManager:findWorldDesc(owid)
      local state = self:GetMapState(worldDesc)
      if state and state == 0 and map.tags and 0 < #map.tags then
        for i, tagId in ipairs(map.tags) do
          if tagId == self.createFesvitalTagId then
            local isHave = false
            for index, t in ipairs(haveMap[uin]) do
              if t == owid then
                isHave = true
              end
            end
            if not isHave then
              count = count + 1
              haveMap[uin][#haveMap[uin] + 1] = owid
            end
            break
          end
        end
      end
    end
    if count ~= 0 then
      GetInst("NationalCreateFestivalService"):SendTaskFinish(self.Task_Event.Task040, 1, function(data)
        local nCtrl = GetInst("MiniUIManager"):GetCtrl("NationalCreateFestival")
        if nCtrl and GetInst("MiniUIManager"):IsShown("NationalCreateFestival") then
          nCtrl:UpdateTaskData(data)
        end
      end)
    end
    setkv("__haveReport_TaskMapId__", haveMap)
  end)
end

function NationalCreateFestivalMgr:GetMapState(worldDesc)
  if not worldDesc then
    return nil
  end
  if worldDesc.realowneruin ~= worldDesc.owneruin or worldDesc.open ~= 1 then
    return nil
  end
  local worldid = worldDesc.worldid
  local mapowneruin = worldDesc.owneruin
  local maprealowneruin = worldDesc.realowneruin
  local fromowid = worldDesc.fromowid
  local worldopen = worldDesc.open
  local opensvr = worldDesc.OpenSvr
  local env_ = get_game_env()
  local isDownLoadMap = maprealowneruin ~= 0 and maprealowneruin ~= 1 and mapowneruin ~= maprealowneruin
  local tagStatusIdx
  if not isDownLoadMap then
    if 0 < worldopen then
      if worldopen == 1 then
        tagStatusIdx = 0
      elseif worldopen == 2 then
        tagStatusIdx = 1
      end
    end
    local checkid = fromowid
    if checkid == 0 then
      checkid = worldid
    end
    local mapIsBreakLaw = BreakLawMapControl:VerifyMapID(checkid)
    local mapAppealStatus = MapAppealStatus(checkid)
    if worldopen ~= 0 then
      if mapIsBreakLaw == 2 then
        tagStatusIdx = 2
      elseif opensvr == 4 or opensvr == 14 then
        tagStatusIdx = 3
      end
    end
    if env_ < 10 and worldopen == 1 and not isDownLoadMap and opensvr == 2 then
      tagStatusIdx = 4
    end
    if not (not (env_ < 10) or worldopen ~= 1 or isDownLoadMap) and opensvr == 9 or worldopen ~= 0 and (mapIsBreakLaw == 1 or mapAppealStatus == 0) then
      tagStatusIdx = 5
    end
    if env_ < 10 and worldopen == 1 and not isDownLoadMap and opensvr == 0 then
      tagStatusIdx = 6
    end
  end
  return tagStatusIdx
end
