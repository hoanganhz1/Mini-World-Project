local IceFieldHomePageInterface = ClassEx("IceFieldHomePageInterface")
local instance

function IceFieldHomePageInterface:GetInst()
  if instance == nil then
    instance = ClassList.IceFieldHomePageInterface.instance()
  end
  return instance
end

function IceFieldHomePageInterface:Init()
  self.eventType = {play_map = 11}
  self.taskRptStatus = {}
  self.reqCfgCount = 0
  self.actId = 66
  self.playTime = 0
  self.isCurMapOpen = false
  SandboxLua.eventDispatcher:CreateEvent(nil, "ENTER_WORLD")
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "ENTER_WORLD", function(context)
    if GetInst("MiniUIManager"):IsShown("IceFieldHomePage") then
      GetInst("MiniUIManager"):CloseUI("IceFieldAnchorPlayAutoGen")
      GetInst("MiniUIManager"):CloseUI("IceFieldHomePageAutoGen")
      GetInst("MiniUIManager"):CloseUI("IceFieldGetPageAutoGen", true)
      self.isCurMapOpen = true
    end
    if WorldMgr and WorldMgr.getFromWorldID then
      self.curMapId = WorldMgr:getFromWorldID()
    end
    local reportObj = GetInst("ReportGameDataManager"):GetGameJoinParam() or {}
    reportObj.ctype = 1
    reportObj.cid = self.curMapId
    if GetInst("IceFieldHomePageData"):GetEnterMapFrom() == 1 then
      standReportEvent("9837", "VOID_NIGHT_ADVENTURE_HOMEPAGE", "CreateNew", "game_start", reportObj)
    elseif GetInst("IceFieldHomePageData"):GetEnterMapFrom() == 2 then
      standReportEvent("9837", "VOID_NIGHT_ADVENTURE_HOMEPAGE", "MultiRoom", "game_start", reportObj)
    elseif GetInst("IceFieldHomePageData"):GetEnterMapFrom() == 3 then
      standReportEvent("9837", "VOID_NIGHT_ADVENTURE_HOMEPAGE", "InstantJoin", "game_start", reportObj)
    elseif GetInst("IceFieldHomePageData"):GetEnterMapFrom() == 4 then
      standReportEvent("9837", "ICE_SHEET_ADVENTURE_WITH_LIVE_STREAMER", "JoinIn", "game_start", reportObj)
    elseif GetInst("IceFieldHomePageData"):GetEnterMapFrom() == 5 then
      standReportEvent("9837", "VOID_NIGHT_ADVENTURE_TASK", "GoGame", "game_start", reportObj)
    end
    GetInst("IceFieldHomePageData"):SetEnterMapFrom(-1)
  end)
  SandboxLua.eventDispatcher:CreateEvent(nil, "LEAVE_WORLD")
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "LEAVE_WORLD", function(context)
    self:ClearHollowNigtStatus()
    if self.isCurMapOpen then
      GetInst("IceFieldHomePageInterface"):OpenMainUI()
      self.isCurMapOpen = false
    end
    if self.activityCfgs and self.activityCfgs.cfg and self.curMapId and self.curMapId > 0 then
      local worldDesc = GetInst("NewFrameworkInterface"):FindArchiveByFromowid(self.curMapId)
      if worldDesc and GetInst("IceFieldHomePageInterface"):CheckTerrainCode(worldDesc.createdata.seedstr) then
        local flag = self:ActivityTimeIsEnd()
        if flag ~= 0 then
          return
        end
        local useDatas = GetInst("IceFieldHomePageData"):GetUserDatas()
        if useDatas and self.playTime and 0 < self.playTime then
          for i, task in pairs(useDatas.task) do
            local taskCfg = self:GetTaskCfgById(task.task_id)
            if taskCfg and taskCfg.event == self.eventType.play_map and task.status == 0 then
              GetInst("IceFieldHomePageService"):ReqReportTask(self.eventType.play_map, self.playTime, function()
                self.playTime = 0
              end)
              break
            end
          end
          self.playTime = 0
        end
      end
    end
    self.curMapId = 0
  end)
end

function IceFieldHomePageInterface:SetBackUI(UI_ID)
  self.backUI_ID = UI_ID
end

function IceFieldHomePageInterface:ClickBtnRedTag()
  setkv("dinosbtnclick", true)
  if self.activtiyBtnName then
    self:RefreshBtnRedTag(self.activtiyBtnName)
  end
end

function IceFieldHomePageInterface:RefreshBtnRedTag(btnName)
  self.activtiyBtnName = btnName
  if self.activtiyBtnName then
    if not getkv("dinosbtnclick") then
      getglobal(btnName .. "RedTag"):Show()
    else
      getglobal(btnName .. "RedTag"):Hide()
    end
  end
end

function IceFieldHomePageInterface:ReqCfgs(callback, force)
  if self.activityCfgs and (not force or self.reqCfgCount > 10) then
    if callback then
      callback()
    end
  else
    self.reqCfgCount = self.reqCfgCount + 1
    GetInst("ActivityMgr"):ReqActCfgById(self.actId, function(code, ret)
      if code == 0 and ret then
        self:ClassifyTask(ret)
        self.activityCfgs = ret
        if callback then
          callback()
        end
      end
    end)
  end
end

function IceFieldHomePageInterface:ClassifyTask(activityCfgs)
  local taskCfg = activityCfgs.cfg and activityCfgs.cfg.task
  local newCfg = {}
  if taskCfg then
    for index, value in ipairs(taskCfg) do
      local tag_type = tonumber(value.tag_type)
      if tag_type then
        if not newCfg[tag_type] then
          newCfg[tag_type] = {}
        end
        table.insert(newCfg[tag_type], value)
      end
    end
    activityCfgs.cfg.classifyTask = newCfg
  end
end

function IceFieldHomePageInterface:GetActTime()
  if self.activityCfgs and self.activityCfgs.cfg then
    local timestamp1 = self.activityCfgs.cfg.startTime / 1000
    local date_str1 = os.date("%m/%d", timestamp1)
    local timestamp2 = self.activityCfgs.cfg.endTime / 1000
    local date_str2 = os.date("%m/%d", timestamp2)
    return string.format("%s-%s", date_str1, date_str2)
  end
  return ""
end

function IceFieldHomePageInterface:GetAnchorOnlineTime(sTime, eTime)
  local timestamp1 = sTime / 1000
  local date_str1 = os.date("%H:%M", timestamp1)
  date_str1 = os.date("%m", timestamp1) .. "\230\156\136" .. os.date("%d", timestamp1) .. "\230\151\165" .. date_str1
  local timestamp2 = eTime / 1000
  local date_str2 = os.date("%H:%M", timestamp2)
  return "\231\155\180\230\146\173\230\151\182\233\151\180\239\188\154" .. string.format("%s-%s", date_str1, date_str2)
end

function IceFieldHomePageInterface:GetCfgs()
  if self.activityCfgs then
    return self.activityCfgs.cfg
  end
end

function IceFieldHomePageInterface:GetTaskCfg()
  if self.activityCfgs then
    return self.activityCfgs.cfg and self.activityCfgs.cfg.classifyTask
  end
end

function IceFieldHomePageInterface:SortByTaskStatus()
  local IceFieldHomePageDataClass = GetInst("IceFieldHomePageData")
  local userData = IceFieldHomePageDataClass:GetUserDatas()
  local sortWeight = {
    [0] = 2,
    [1] = 3,
    [2] = 1
  }
  if self.activityCfgs and userData and next(userData) then
    local cfgtaskList = self.activityCfgs.cfg and self.activityCfgs.cfg.classifyTask
    local taskStatusMap = {}
    if cfgtaskList then
      for tagType, cfgtask in ipairs(cfgtaskList) do
        for index, oneTask in ipairs(cfgtask) do
          local task = IceFieldHomePageDataClass:GetTaskDataFromUserData(oneTask.task_id)
          if task.status then
            taskStatusMap[oneTask.task_id] = sortWeight[task.status]
          end
        end
      end
      for tagType, cfgtask in ipairs(cfgtaskList) do
        table.sort(cfgtask, function(a, b)
          local a_s = taskStatusMap[a.task_id]
          local b_s = taskStatusMap[b.task_id]
          if a_s ~= b_s then
            return a_s > b_s
          else
            return a.task_id < b.task_id
          end
        end)
      end
    end
  end
end

function IceFieldHomePageInterface:GetPlayGuideCfg()
  if self.activityCfgs then
    return self.activityCfgs.cfg and self.activityCfgs.cfg.playGuideList or {}
  end
end

function IceFieldHomePageInterface:GetAnchorList()
  if self.activityCfgs and self.activityCfgs.cfg then
    return self.activityCfgs.cfg.anchorList
  end
end

function IceFieldHomePageInterface:GetFastTasteMapId()
  local cfg = self:GetCfgs() or {}
  return cfg.fastTasteMapId
end

function IceFieldHomePageInterface:GetTerrainCodeRandomCfgs()
end

function IceFieldHomePageInterface:GetTerrainCodeCfgs()
end

function IceFieldHomePageInterface:GetMapList()
  if self.activityCfgs and self.activityCfgs.cfg then
    return self.activityCfgs.cfg.maplist
  end
end

function IceFieldHomePageInterface:CheckTerrainCode(code)
  return true
end

function IceFieldHomePageInterface:GetActTime()
  if self.activityCfgs and self.activityCfgs.cfg then
    local timestamp1 = self.activityCfgs.cfg.startTime / 1000
    local date_str1 = os.date("%m.%d", timestamp1)
    local timestamp2 = self.activityCfgs.cfg.endTime / 1000
    local date_str2 = os.date("%m.%d", timestamp2)
    return string.format("%s-%s", date_str1, date_str2)
  end
  return ""
end

function IceFieldHomePageInterface:GetTaskCfgById(taskId)
  if self.activityCfgs and self.activityCfgs.cfg and self.activityCfgs.cfg.task then
    for i, taskCfg in pairs(self.activityCfgs.cfg.task) do
      if taskId == taskCfg.task_id then
        return taskCfg
      end
    end
  end
end

function IceFieldHomePageInterface:GetExchangeCfgById(index)
  if self.activityCfgs and self.activityCfgs.cfg and self.activityCfgs.cfg.exchange_cfg then
    for i, exchange in pairs(self.activityCfgs.cfg.exchange_cfg) do
      if index == exchange.index then
        return exchange
      end
    end
  end
end

function IceFieldHomePageInterface:OpenMainUI()
  local function OpenUIFunc()
    local flag = self:ActivityTimeIsEnd()
    
    if flag == 0 then
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/common",
        "miniui/miniworld/common_comp",
        "miniui/miniworld/c_activity"
      })
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/act_66_IceField"
      })
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/GameHallCommon"
      })
      GetInst("MiniUIManager"):OpenUI("IceFieldHomePage", "miniui/miniworld/act_66_IceField", "IceFieldHomePageAutoGen")
    elseif flag == 1 then
      ShowGameTipsWithoutFilter("\231\137\136\230\156\172\229\164\170\228\189\142")
    elseif flag == 2 then
      ShowGameTipsWithoutFilter("\230\156\170\229\136\176\230\180\187\229\138\168\229\188\128\229\144\175\230\151\182\233\151\180")
    elseif flag == 3 then
      ShowGameTipsWithoutFilter("\230\180\187\229\138\168\229\183\178\229\133\179\233\151\173")
    end
  end
  
  if self.activityCfgs then
    OpenUIFunc()
  else
    self:ReqCfgs(function()
      OpenUIFunc()
    end)
  end
end

function IceFieldHomePageInterface:OpenAwardGetUI(param)
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common",
    "miniui/miniworld/common_comp",
    "miniui/miniworld/c_activity"
  })
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/act_66_IceField"
  })
  GetInst("MiniUIManager"):OpenUI("IceFieldGetPage", "miniui/miniworld/act_66_IceField", "IceFieldGetPageAutoGen", param)
end

function IceFieldHomePageInterface:OpenAnchorPlayUI(param)
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common",
    "miniui/miniworld/common_comp",
    "miniui/miniworld/c_activity"
  })
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/act_66_IceField"
  })
  GetInst("MiniUIManager"):OpenUI("IceFieldAnchorPlay", "miniui/miniworld/act_66_IceField", "IceFieldAnchorPlayAutoGen", param)
end

function IceFieldHomePageInterface:OpenPlayGuideUI(param)
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common",
    "miniui/miniworld/common_comp",
    "miniui/miniworld/c_activity"
  })
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/act_66_IceField"
  })
  GetInst("MiniUIManager"):OpenUI("IceFieldPlayGuide", "miniui/miniworld/act_66_IceField", "IceFieldPlayGuideAutoGen", param)
end

function IceFieldHomePageInterface:ActivityTimeIsEnd()
  if self.activityCfgs and self.activityCfgs.cfg then
    local int_curversion = ClientMgr:clientVersionFromStr(ClientMgr:clientVersion())
    local int_versionMin = ClientMgr:clientVersionFromStr(self.activityCfgs.cfg.version_min)
    local now = getServerTime()
    if self.activityCfgs.cfg.switch ~= 1 then
      return 3
    elseif int_curversion < int_versionMin then
      return 1
    elseif not (now >= self.activityCfgs.cfg.startTime / 1000) or not (now <= self.activityCfgs.cfg.endTime / 1000) then
      return 2
    end
  else
    return 4
  end
  return 0
end

function IceFieldHomePageInterface:IceFieldActivityReport(sType, val)
  MiniLog("IceFieldHomePageInterface:IceFieldActivityReport", tostring(sType), tostring(val))
  if not CurWorld then
    return
  end
  if not CurWorld:isSurviveMode() and not CurWorld:isExtremityMode() then
    return
  end
  local report_id = 0
  local report_num = 1
  if sType == "givefood" then
    report_id = 6
  elseif sType == 0 then
    local mobId = val
    if mobId == 3135 then
      report_id = 8
    elseif mobId == 3517 then
      report_id = 9
    end
  elseif sType == 5 then
    local itemId = val
    if itemId == 12509 then
      report_id = 2
    elseif itemId == 11824 then
      report_id = 4
    elseif itemId == 764 then
      report_id = 5
    elseif itemId == 12316 then
      report_id = 7
    end
  elseif sType == "savevillage" then
    report_id = 10
  elseif sType == "snowman" then
    report_id = 1
  elseif sTtype == "rabbittreasure" then
    report_id = 3
  end
  if 0 < report_id then
    GetInst("IceFieldHomePageService"):ReqReportTask(report_id, 1)
  end
end

function IceFieldHomePageInterface:HollowNightActivityReport(sType, targetId, ext)
  if not CurWorld then
    return
  end
  if not CurWorld:isSurviveMode() and not CurWorld:isExtremityMode() then
    return
  end
  local tasteMapId = self:GetFastTasteMapId()
  if WorldMgr and WorldMgr.getFromWorldID and tasteMapId == WorldMgr:getFromWorldID() then
    return
  end
  local report_id = 0
  local report_num = 1
  if sType == "produce" then
    local rptMap = {
      [12012] = 21,
      [200393] = 33,
      [200394] = 33,
      [200396] = 33
    }
    if rptMap[targetId] then
      report_id = rptMap[targetId]
    end
    if ext and tonumber(ext) then
      report_num = tonumber(ext)
    end
  elseif sType == "charge_attack" then
    local rptMap = {
      [12012] = 22
    }
    if rptMap[targetId] then
      report_id = rptMap[targetId]
    end
  elseif sType == "slay" then
    local rptMap = {
      [12012] = 23
    }
    if rptMap[targetId] then
      report_id = rptMap[targetId]
    end
  elseif sType == "defense" then
    report_id = 24
  elseif sType == "fusion" then
    report_id = 25
  elseif sType == "explore_on" then
    if self.taskRptStatus.explore_on ~= "explore_on" then
      self.taskRptStatus.explore_on = true
      report_id = 26
    end
  elseif sType == "collect" then
    local rptMap = {
      [200382] = 27,
      [200417] = 32
    }
    if rptMap[targetId] then
      report_id = rptMap[targetId]
    end
  elseif sType == "plant" then
    local rptMap = {
      [200393] = 28,
      [200396] = 29
    }
    if rptMap[targetId] then
      report_id = rptMap[targetId]
    end
  elseif sType == "tame" then
    local rptMap = {
      [3248] = 30,
      [3250] = 30,
      [3252] = 30,
      [3244] = 31
    }
    if rptMap[targetId] then
      report_id = rptMap[targetId]
    end
  elseif sType == "scene_event_trigger" then
    report_id = 34
  elseif sType == "slay_on_hollow_day" then
    local rptMap = {
      [3929] = 35,
      [3931] = 36,
      [3933] = 37,
      [3930] = 38,
      [3928] = 39,
      [3917] = 40,
      [3918] = 40,
      [3919] = 40
    }
    if rptMap[targetId] then
      report_id = rptMap[targetId]
    end
  end
  if 0 < report_id then
    GetInst("IceFieldHomePageService"):ReqReportTask(report_id, report_num)
  else
    MiniLog("IceFieldHomePageInterface:HollowNightActivityReport report data err")
  end
end

function HollowNightActivity_GameEventReport(sType, val, ext)
  GetInst("IceFieldHomePageInterface"):HollowNightActivityReport(sType, val, ext)
end

function HollowNightActivity_HollowNightStatusChange(isEnter)
  GetInst("IceFieldHomePageInterface"):HollowNightRecruitStatusReport(isEnter)
end

function IceFieldHomePageInterface:GetHollowNigtStatus()
  if not CurWorld then
    return
  end
  if not CurWorld:isSurviveMode() and not CurWorld:isExtremityMode() then
    return
  end
  local tasteMapId = self:GetFastTasteMapId()
  if WorldMgr and WorldMgr.getFromWorldID and tasteMapId == WorldMgr:getFromWorldID() then
    return
  end
  return self.inSideHollowNight
end

function IceFieldHomePageInterface:ClearHollowNigtStatus()
  self.inSideHollowNight = nil
end

function IceFieldHomePageInterface:HollowNightRecruitStatusReport(isEnter)
  if not CurWorld then
    return
  end
  if not CurWorld:isSurviveMode() and not CurWorld:isExtremityMode() then
    return
  end
  local tasteMapId = self:GetFastTasteMapId()
  if WorldMgr and WorldMgr.getFromWorldID and tasteMapId == WorldMgr:getFromWorldID() then
    return
  end
  if self.inSideHollowNight ~= isEnter then
    self.inSideHollowNight = isEnter
    MiniLog("HollowNightRecruitStatusReport dochange", tostring(isEnter))
    local code = isEnter and 1 or 0
    GetInst("RecruitDataService"):ReqChangeRecruit_HollowNightStatus(WorldMgr:getFromWorldID(), code)
  end
end

function IceFieldHomePageInterface:DownloadPicAndSet(icon, url)
  if "string" == type(url) and 0 < #url then
    local filePath = g_photo_root .. getHttpUrlLastPart(url) .. "_"
    
    local function downloadFinish()
      local fsize = gFunc_getStdioFileSize(filePath) / 1000
      if 0 < fsize then
        setkv(url, filePath)
        if not tolua.isnull(icon) and icon.setURL and gFunc_isStdioFileExist(filePath) then
          icon:setURL(filePath)
        end
      end
    end
    
    ns_http.func.downloadPng(url, filePath, nil, nil, downloadFinish)
  end
end

function IceFieldHomePageInterface:ReportMapTask(cur_map_owid, play_time)
  if not self.activityCfgs then
    return
  end
  if cur_map_owid and 0 < cur_map_owid then
    local worldDesc = GetInst("NewFrameworkInterface"):FindArchiveByFromowid(cur_map_owid)
    if not worldDesc or not GetInst("IceFieldHomePageInterface"):CheckTerrainCode(worldDesc.createdata.seedstr) then
      return
    end
  end
  
  local function reportTaskStatus(play_time)
    local useDatas = GetInst("IceFieldHomePageData"):GetUserDatas()
    if useDatas then
      for i, task in pairs(useDatas.task) do
        local taskCfg = self:GetTaskCfgById(task.task_id)
        if taskCfg and taskCfg.event == self.eventType.play_map and task.status == 0 then
          GetInst("IceFieldHomePageService"):ReqReportTask(self.eventType.play_map, play_time, function()
          end)
          return
        end
      end
    end
  end
  
  self.playTime = self.playTime or 0
  self.playTime = self.playTime + 1
  local play_time = self.playTime
  if 300 <= play_time then
    self.playTime = 0
    local flag = self:ActivityTimeIsEnd()
    if flag == 0 then
      local useDatas = GetInst("IceFieldHomePageData"):GetUserDatas()
      if not useDatas then
        GetInst("IceFieldHomePageService"):ReqUserInfo(function()
          reportTaskStatus(play_time)
        end)
      else
        reportTaskStatus(play_time)
      end
    else
      print("IceFieldHomePageInterface:ReportMapTask flag:", flag)
    end
  end
end

function IceFieldHomePageInterface:GetActReportParam()
  local param = {}
  if IsShowHomePage() then
    local actBtn = GetInst("ActivityMgr"):GetActBtnById(self.actId)
    if actBtn then
      local redPointIsShow = GetInst("ActivityMgr"):GetRedTagIsShown(actBtn)
      param.standby2 = redPointIsShow and 1 or 0
      return param
    end
  else
    local btnName = GetInst("ActivityMgr"):GetActBtnNameById(self.actId)
    if getglobal(btnName .. "RedTag"):IsShown() then
      param.standby2 = 1
    else
      param.standby2 = 0
    end
    return param
  end
end

function IceFieldHomePageInterface:ShowAct()
end

function IceFieldHomePageInterface:TestShowActivity()
  self:OpenMainUI()
end

function IceFieldHomePageInterface:TestShowActivity2222()
  if not self.activityCfgs then
    self:ReqCfgs(function()
      self:TestShowActivity()
    end)
  else
    if self.isCurMapOpen then
      self:OpenMainUI()
      self.isCurMapOpen = false
    end
    if self.activityCfgs and self.activityCfgs.cfg and self.curMapId and self.curMapId > 0 then
      local worldDesc = GetInst("NewFrameworkInterface"):FindArchiveByFromowid(self.curMapId)
      if worldDesc and GetInst("IceFieldHomePageInterface"):CheckTerrainCode(worldDesc.createdata.seedstr) then
        local flag = self:ActivityTimeIsEnd()
        if flag ~= 0 then
          return
        end
        local useDatas = GetInst("IceFieldHomePageData"):GetUserDatas()
        if useDatas and self.playTime and 0 < self.playTime then
          for i, task in pairs(useDatas.task) do
            local taskCfg = self:GetTaskCfgById(task.task_id)
            if taskCfg and taskCfg.event == self.eventType.play_map and task.status == 0 then
              GetInst("IceFieldHomePageService"):ReqReportTask(self.eventType.play_map, self.playTime, function()
                self.playTime = 0
              end)
              break
            end
          end
          self.playTime = 0
        end
      end
    end
    self.curMapId = 0
  end
end

function IceFieldHomePageInterface:CheckActRedPointCanShow(actId, force)
  local IceFieldHomePageRedPointCtrl = GetInst("IceFieldHomePageRedPointCtrl")
  local redCache = IceFieldHomePageRedPointCtrl:GetCacheAllActivityRed()
  if not force and redCache ~= nil then
    return redCache
  else
    local function respFn()
      local red = IceFieldHomePageRedPointCtrl:CheckAllActivityRed()
      
      SandboxLua.eventDispatcher:Emit(nil, "IceFieldActivity_RedPoint", MNSandbox.SandboxContext():SetData_Bool("redShow", red):SetData_Number("actId", 66))
    end
    
    if not self.activityCfgs then
      self:ReqCfgs(respFn)
    else
      respFn()
    end
    return nil
  end
end

function IceFieldHomePageInterface:GetGuideNodeCfgMD5(idx)
  local cfgList = self:GetPlayGuideCfg()
  if cfgList and cfgList[idx] then
    return gFunc_getmd5(table.tostring(cfgList[idx]))
  end
  return nil
end
