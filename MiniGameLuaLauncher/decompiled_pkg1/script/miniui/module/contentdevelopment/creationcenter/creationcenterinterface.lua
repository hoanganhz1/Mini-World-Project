local CreationCenterInterface = Class("CreationCenterInterface")
local instance

function isEnableNewCreationCenter()
  return GetInst("CreationCenterInterface").isNewCreationCenter
end

function CreationCenterInterface:GetInst()
  if instance == nil then
    instance = ClassList.CreationCenterInterface.instance()
  end
  return instance
end

function CreationCenterInterface:Init()
end

function CreationCenterInterface:GetABCfg(cb)
  self.isNewCreationCenter = false
  threadpool:delay(0.02, function()
    if cb then
      cb()
    end
  end)
end

function CreationCenterInterface:GetNewCreationCenterIsOpen()
  return self.isNewCreationCenter and GetInst("MiniUIManager"):IsShown("WorksManageAutoGen")
end

function CreationCenterInterface:SetMainUIIsClose(isClose)
  self.isMainClose = isClose
end

function CreationCenterInterface:GetMainUIIsClose()
  return self.isMainClose
end

function CreationCenterInterface:GetCreationCenter2IsOpen()
  return isEnableCreationCenter2() and GetInst("MiniUIManager"):IsShown("CreationCenterMain")
end

function CreationCenterInterface:SetCurLeftTabIndex(curTabIndex)
  self.curLeftTabIndex = curTabIndex
end

function CreationCenterInterface:GetCurLeftTabIndex()
  return self.curLeftTabIndex
end

function CreationCenterInterface:EnterGameCloseCreationCenterFrames()
  local creationCenterMainCtrl = GetInst("MiniUIManager"):GetCtrl("CreationCenterMain")
  if creationCenterMainCtrl and GetInst("MiniUIManager"):IsShown("CreationCenterMain") then
    creationCenterMainCtrl:ReturnBtnClick(nil, nil, true)
    SetEnterMainMenuBy("CreationCenter")
  end
end

function CreationCenterInterface:ExitGameJumpToCreationCenter()
  if self.curLeftTabIndex then
    self:OpenUI()
    SetEnterMainMenuBy("")
  end
end

function CreationCenterInterface:OpenUI()
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common_comp",
    "miniui/miniworld/common",
    "miniui/miniworld/c_hpm_common",
    "miniui/miniworld/c_hpm_commonicon",
    "miniui/miniworld/CreationCenter"
  })
  GetInst("CreatorTasksService"):ReqTaskLibData(function()
    GetInst("MiniUIManager"):OpenUI("CreationCenterMain", "miniui/miniworld/CreationCenter", "CreationCenterMainAutoGen")
    HideMiniLobby()
  end)
end

function CreationCenterInterface:OpenCreatorTemplateUI()
  local function GetRankTemplateListCb(maps, reqInfo)
    if maps == nil or reqInfo == nil or reqInfo.label == nil or reqInfo.buyType == nil or reqInfo.order == nil then
      return
    end
    if type(maps) ~= "table" or #maps == 0 then
      ShowGameTipsWithoutFilter(GetS(1000710))
      maps = {}
    end
    local gameTemplatePanelAutoGen = GetInst("MiniUIManager"):GetUI("CreatorTemplateAutoGen")
    if gameTemplatePanelAutoGen and gameTemplatePanelAutoGen.ctrl then
      gameTemplatePanelAutoGen.ctrl.model:SetIncomingParam(maps)
      gameTemplatePanelAutoGen.ctrl:RefreshList()
    else
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/common",
        "miniui/miniworld/common_comp",
        "miniui/miniworld/compose",
        "miniui/miniworld/c_miniwork"
      })
      GetInst("MiniUIManager"):OpenUI("CreatorTemplate", "miniui/miniworld/CreationCenter", "CreatorTemplateAutoGen", maps)
    end
  end
  
  GetInst("MiniWorksService"):ReqMapTemplateData(1, 1, 3, GetRankTemplateListCb)
end

function CreationCenterInterface:SetMyFrameId(frameId)
  self.myFrameId = frameId
end

function CreationCenterInterface:SetHeadIcon(icon, border, realowneruin)
  if realowneruin == AccountManager:getUin() then
    local function pcallFunction()
      if tolua.isnull(icon) or tolua.isnull(border) then
        return
      end
      HeadCtrl:SetPlayerHeadIcoByUin(icon, realowneruin)
      if self.myFrameId and border then
        local image = PEC_GetHeadFrameName(self.myFrameId)
        border:setURL(image)
      end
    end
    
    pcall(pcallFunction)
    return
  end
  
  local function callBack(ret)
    if self:GetMainUIIsClose() then
      return
    end
    if ret and ret.ret then
      if ret.ret == 1 then
        return
      elseif ret.ret == 404 then
      end
      
      local function pcallFunction()
        t_exhibition.setRetToPoolByUin(ret, realowneruin)
        local profile = ret.profile
        if profile then
          local playerInfo = {}
          if profile.RoleInfo then
            playerInfo.NickName = profile.RoleInfo.NickName or ""
            playerInfo.SkinID = profile.RoleInfo.SkinID or 0
            playerInfo.Model = profile.RoleInfo.Model or 0
            if 0 >= playerInfo.Model then
              playerInfo.Model = 2
            end
          end
          if tolua.isnull(icon) or tolua.isnull(border) then
            return
          end
          HeadCtrl:SetPlayerHeadIcoByUin(icon, realowneruin, playerInfo.Model, playerInfo.SkinID)
          if border then
            local image = PEC_GetHeadFrameName(profile.head_frame_id)
            border:setURL(image)
          end
        end
      end
      
      pcall(pcallFunction)
    end
  end
  
  t_exhibition:GetPlayerProfileByUin(realowneruin, callBack, nil)
end

function CreationCenterInterface:DownImgAndSet(obj, url)
  if obj == nil or url == nil or url == "" then
    return
  end
  local dirpath = "data/http/thumbs/"
  local cachepath = dirpath .. self:UrlToName(url)
  print("---wzlog---CreationCenterInterface:DownIcoSet cachepath:", cachepath)
  if gFunc_isStdioFileExist(cachepath) then
    obj:setIcon(cachepath)
  end
  
  local function downendCb()
    if self:GetMainUIIsClose() then
      return
    end
    if tolua.isnull(obj) then
      return
    end
    if gFunc_isStdioFileExist(cachepath) then
      obj:setIcon(cachepath)
    end
  end
  
  ns_http.func.downloadPng(url, cachepath, nil, nil, downendCb)
end

function CreationCenterInterface:OpenH5(url)
  open_http_link(url, "posting")
end

function CreationCenterInterface:UrlToName(url)
  local ret = url
  local index, pos = string.find(ret, "//", 1, true)
  if index and pos then
    ret = string.sub(ret, pos + 1, -1)
  end
  local strs = utils.split(ret, "/")
  local retStr = strs[#strs] .. "_"
  return retStr
end

function CreationCenterInterface:GotoMainTabPage(tabIdx)
  local mCtrl = GetInst("MiniUIManager"):GetCtrl("CreationCenterMain")
  if mCtrl then
    mCtrl:SetSelctTab(tabIdx)
  end
end

function CreationCenterInterface:JumpToTask(taskId)
  if taskId and g_jump_ui_switch[taskId] then
    g_jump_ui_switch[taskId]()
  end
end

function CreationCenterInterface:SetIsCreator(isCreator)
  self.isCreator = isCreator
end

function CreationCenterInterface:GetIsCreator()
  return self.isCreator
end

function CreationCenterInterface:SetCreatorInfo(creatorInfo)
  self.creatorInfo = creatorInfo
end

function CreationCenterInterface:GetCreatorInfo()
  return self.creatorInfo
end

function CreationCenterInterface:RefreshWorksInfo()
  threadpool:work(function()
    local mCtrl = GetInst("MiniUIManager"):GetCtrl("CreationCenterMain")
    if mCtrl and mCtrl.view then
      local worksCtrl = mCtrl.view:GetPageCodeCtrl(TabIndexEnum.CREATIVE_MANAGE)
      if worksCtrl then
        worksCtrl:RefreshCurMapList()
      end
    end
  end)
end

function CreationCenterInterface:FormatLenStr(str, len)
  local fStr = str
  local strLen = Utf8StringLen(fStr)
  if len < strLen then
    fStr = Utf8StringSub(fStr, len) .. "..."
  end
  return fStr
end

function CreationCenterInterface:FormatNumStr(num)
  if not num or not tonumber(num) then
    return
  end
  num = tonumber(num)
  if 10000 < num then
    local t = num / 10000
    t = string.format("%0.1f", t)
    return t .. GetS(3841)
  else
    return "" .. num
  end
end

function CreationCenterInterface:FormatSecToMS(time)
  if not time or not tonumber(time) then
    return ""
  end
  local min = math.floor(time / 60)
  local str = ""
  if 0 < min then
    str = str .. min .. "m"
  end
  local rs = time - min * 60
  if 0 < rs then
    str = str .. rs .. "s"
  end
  return str
end

function CreationCenterInterface:FormatTimeStr(time)
  local mapTime = time
  local curTime = getServerTime()
  local diff = curTime - mapTime
  local t = 86400
  local t2 = 172800
  if diff < 0 then
    return 0
  end
  if diff < t then
    local mapYMD = os.date("%Y%m%d", mapTime)
    local curYMD = os.date("%Y%m%d", curTime)
    if mapYMD == curYMD then
      local h = diff / 3600
      h = string.format("%0.0f", h)
      local nh = tonumber(h)
      if nh and nh < 1 then
        return GetS(41177)
      end
      return h .. GetS(20588)
    else
      return GetS(513)
    end
  elseif diff < t2 then
    return GetS(513)
  else
    local day = diff / t
    day = string.format("%0.0f", day)
    return "" .. day .. GetS(514)
  end
end

function CreationCenterInterface:FormatTimeStr2(time)
  local mapTime = time
  local curTime = getServerTime()
  local diff = curTime - mapTime
  local t1 = 60
  local t2 = 3600
  local t3 = 86400
  local t4 = t3 * 14
  if diff < 0 then
    return 0
  end
  if diff < t1 then
    return GetS(41177)
  elseif diff < t2 then
    local minute = diff / t1
    minute = string.format("%0.0f", minute)
    return "" .. minute .. GetS(20587)
  elseif diff < t3 then
    local hour = diff / t2
    hour = string.format("%0.0f", hour)
    return "" .. hour .. GetS(20588)
  elseif diff < t4 then
    local day = diff / t3
    day = string.format("%0.0f", day)
    return day .. GetS(514)
  else
    return os.date("%Y-%m-%d", time)
  end
end

function CreationCenterInterface:OpenTaskAward(awardInfo, isGetAward, isOpenUI, callback, actGiftType)
  local function openAwardUI(getType)
    GetInst("MiniUIManager"):OpenUI("TaskAward", "miniui/miniworld/CreationCenter", "TaskAwardAutoGen", {
      awardInfo = awardInfo.bonus,
      
      getType = getType,
      actGiftType = actGiftType
    })
  end
  
  if isGetAward then
    local taskId = awardInfo.id
    GetInst("CreatorTasksService"):ReqGetTaskAward(taskId, function(isSuc)
      if isSuc then
        if isOpenUI then
          if not awardInfo.isNew then
            openAwardUI(1)
          else
            openAwardUI(2)
          end
        end
        if callback then
          callback()
        end
      end
    end)
  else
    openAwardUI(0)
  end
end

TaskEventEnum = {
  Tsk10001 = 10101,
  Tsk10002 = 10102,
  Tsk10004 = 10103,
  Tsk10005 = 10104,
  Tsk10006 = 10105,
  Tsk10007 = 10106,
  Tsk10008 = 10107,
  Tsk10009 = 10108,
  Tsk10010 = 10109,
  Tsk10011 = 10110,
  Tsk10012 = 10111,
  Tsk10013 = 10001
}
TaskTypeEnum = {
  Type1 = 1,
  Type2 = 2,
  Type3 = 3
}

function CreationCenterInterface:EnterDvpModeTime(wdesc)
  if wdesc and wdesc.worldid then
    GetInst("lobbyDataManager"):AddLastEditTime(wdesc.worldid, os.time())
  end
  self.enterDvpTime = nil
  if wdesc and wdesc.realowneruin and wdesc.realowneruin ~= AccountManager:getUin() then
    if wdesc.worldtype == 4 then
      self.enterDvpTime = os.time()
    end
    return
  end
  if wdesc and (wdesc.worldtype == 4 or wdesc.worldtype == 5) then
    self.enterDvpTime = os.time()
  end
end

function CreationCenterInterface:SubmibTaskFinish(taskType, data)
  if not isEnableCreatorTask() then
    return
  end
  if taskType == TaskTypeEnum.Type1 then
    if self.enterDvpTime then
      local curtime = os.time()
      local difftime = os.difftime(curtime, self.enterDvpTime)
      if 0 < difftime then
        GetInst("CreatorTasksService"):SubmibTaskFinish(TaskEventEnum.Tsk10001, difftime)
      end
      self.enterDvpTime = nil
    end
  elseif taskType == TaskTypeEnum.Type2 then
    self:SubmibMapTask(data)
  elseif taskType == TaskTypeEnum.Type3 then
    local taskEvt = TaskEventEnum.Tsk10010
    if data.modType == 2 then
      taskEvt = TaskEventEnum.Tsk10011
    end
    GetInst("CreatorTasksService"):SubmibTaskFinish(taskEvt, 1)
  end
end

function CreationCenterInterface:SubmibMapTask(data)
  if not data or not data.owid then
    return
  end
  local owid = data.owid
  local mpInfs = GetInst("MapFileParseInterface")
  local ctInfs = GetInst("CreatorTasksService")
  if not mpInfs or not ctInfs then
    return
  end
  if data.isOpen then
    ctInfs:SubmibTaskFinish(TaskEventEnum.Tsk10002, 1)
    if data.isHasTopic then
      ctInfs:SubmibTaskFinish(TaskEventEnum.Tsk10004, 1)
    end
    if mpInfs:IsConverIco(owid) then
      ctInfs:SubmibTaskFinish(TaskEventEnum.Tsk10005, 1)
    end
    if mpInfs:IsTrigger(owid) then
      ctInfs:SubmibTaskFinish(TaskEventEnum.Tsk10006, 1)
    end
    if mpInfs:IsCustomui(owid) then
      ctInfs:SubmibTaskFinish(TaskEventEnum.Tsk10007, 1)
    end
    if mpInfs:IsDeveloperStoreCommodity(owid) then
      ctInfs:SubmibTaskFinish(TaskEventEnum.Tsk10008, 1)
    end
    if mpInfs:IsNpcShop(owid) then
      ctInfs:SubmibTaskFinish(TaskEventEnum.Tsk10009, 1)
    end
    if mpInfs:IsTemp(owid) then
      ctInfs:SubmibTaskFinish(TaskEventEnum.Tsk10012, 1)
    end
    if data.mapType == 4 or data.mapType == 5 then
      ctInfs:SubmibTaskFinish(TaskEventEnum.Tsk10013, 1)
    end
  end
end

function CreationCenterInterface:GetMapState(mapId)
  local worldDesc = AccountManager:findWorldDesc(mapId)
  if not worldDesc then
    return nil
  end
  local worldid = mapId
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
