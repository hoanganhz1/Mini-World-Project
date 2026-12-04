g_WorldType = {
  OWTYPE_SINGLE = 0,
  OWTYPE_CREATE = 1,
  OWTYPE_EXTREMITY = 2,
  OWTYPE_CREATE_RUNGAME = 3,
  OWTYPE_GAMEMAKER = 4,
  OWTYPE_GAMEMAKER_RUN = 5,
  OWTYPE_FREEMODE = 6,
  OWTYPE_RECORD = 9,
  OWTYPE_GAMEMAKER_STUDIO_EDIT = 10,
  OWTYPE_GAMEMAKER_SANDBOXNODE_RUN = 11,
  OWTYPE_GAMEMAKER_STUDIO_RUN = 12
}
local ShareArchiveInterface = Class("ShareArchiveInterface")
local instance
NewShareArchiveFrame = true

function IsUseNewShareArchiveFrame()
  return NewShareArchiveFrame
end

function ShareArchiveInterface:GetInst()
  if instance == nil then
    instance = ClassList.ShareArchiveInterface.instance()
  end
  return instance
end

function ShareArchiveInterface:Init()
  self.data = {}
  self.data.SwitchCfg = {
    map_templated_switch = 3,
    for_learning_only = {},
    buyout = {}
  }
  self.data.isSettingChange = false
end

function ShareArchiveInterface:LoadSwitchCfg(serverCfg)
  print("LoadSwitchCfg:")
  print(serverCfg)
  if serverCfg and serverCfg.map_templated_switch then
    self.data.SwitchCfg.map_templated_switch = serverCfg.map_templated_switch
    self.data.for_learning_only = {}
    if serverCfg.for_learning_only then
      for i = 1, #serverCfg.for_learning_only do
        table.insert(self.data.SwitchCfg.for_learning_only, serverCfg.for_learning_only[i])
      end
    end
    self.data.buyout = {}
    if serverCfg.buyout then
      for i = 1, #serverCfg.buyout do
        table.insert(self.data.SwitchCfg.buyout, serverCfg.buyout[i])
      end
    end
  end
end

function ShareArchiveInterface:GetUserShareTempType()
  local uin = AccountManager:getUin()
  if self.data.SwitchCfg.map_templated_switch == 1 then
    return 3
  end
  if self.data.SwitchCfg.map_templated_switch == 3 then
    return 1
  end
  if self.data.SwitchCfg.map_templated_switch == 2 then
    for i = 1, #self.data.SwitchCfg.buyout do
      if self.data.SwitchCfg.buyout[i] == uin then
        return 3
      end
    end
  end
  if self.data.SwitchCfg.map_templated_switch == 2 then
    for i = 1, #self.data.SwitchCfg.for_learning_only do
      if self.data.SwitchCfg.for_learning_only[i] == uin then
        return 2
      end
    end
  end
  return 1
end

function ShareArchiveInterface:GetArchiveTemplateType(owid)
  local isTemplate = false
  local templateType = 0
  if owid then
    local worlddesc = AccountManager:getMyWorldList():findWorldDesc(owid)
    if worlddesc then
      local uin = AccountManager:getUin()
      local realowneruin = worlddesc.realowneruin
      if uin == realowneruin then
        isTemplate = false
        templateType = worlddesc.TempType
      else
        if 0 < worlddesc.TempType then
          isTemplate = true
        end
        templateType = worlddesc.TempType
      end
    end
  end
  return isTemplate, templateType
end

function CanSharedForTemplate(worlddesc)
  if worlddesc then
    local curWorldType = worlddesc.worldtype
    if curWorldType == g_WorldType.OWTYPE_GAMEMAKER or curWorldType == g_WorldType.OWTYPE_GAMEMAKER_RUN then
      return true
    end
  end
  return false
end

function ShareArchiveInterface:NewShareMap(worldId, ShareParam)
  local worldInfo = AccountManager:findWorldDesc(worldId)
  if worldInfo and ShareParam then
    local worldName = ShareParam.name
    local text = ShareParam.desc
    local open = ShareParam.open
    local canrecord = ShareParam.canrecord
    local ShareArchiveType = ShareParam.label
    local templateType = ShareParam.templateType
    local priceType = ShareParam.priceType
    local price = ShareParam.price
    local verifyId = worldInfo.fromowid
    if not verifyId or verifyId == 0 then
      verifyId = worldInfo.worldid
    end
    if open == 1 then
      if 0 < worldInfo.pwid then
        if templateType ~= worldInfo.TempType then
          templateType = worldInfo.TempType
        end
      elseif 0 < templateType and not CanSharedForTemplate(worldInfo) then
        templateType = 0
      end
    else
      templateType = 0
    end
    local mapIsBreakLaw = BreakLawMapControl:VerifyMapID(verifyId)
    if mapIsBreakLaw == 1 then
      ShowGameTips(GetS(10564), 3)
      return
    elseif mapIsBreakLaw == 2 then
      ShowGameTips(GetS(3634), 3)
      return
    end
    if CheckFilterString(worldName .. " " .. text, false) or FilterMgr.GetFilterScore(worldName) or FilterMgr.GetFilterScore(text) then
      ShowGameTips(GetS(10546), 3)
      return
    end
    if ModMgr and ShareArchiveType ~= 9 then
      ModMgr:GetTxtDescInModsOfMapAndSave(verifyId, true, worldInfo._specialType)
    end
    self:UIEditorStringExamine(worldId)
    local activity = -1
    local supportlang = 0
    if worldInfo then
      supportlang = worldInfo.translate_supportlang
    end
    local other = supportlang - math.pow(2, get_game_lang())
    if supportlang == 0 then
      other = 0
    end
    if worldInfo then
      curShareMapInfo.worldid = worldInfo.worldid
      if 0 < other then
        curShareMapInfo.multilangname = worldInfo.multilangname
        curShareMapInfo.multilangdesc = worldInfo.multilangdesc
      else
        curShareMapInfo.multilangname = ""
        curShareMapInfo.multilangdesc = ""
      end
    end
    local MultiLangName = curShareMapInfo.multilangname
    local MultiLangDesc = curShareMapInfo.multilangdesc
    print("ShareMap:archiveIndex=", archiveIndex)
    print("ShareMap:multilangname=", MultiLangName)
    print("ShareMap:multilangdesc=", MultiLangDesc)
    if templateType and templateType == 2 and ArchiveMgr:IsUsedDownloadedCM(worldInfo.worldid) then
      ShowGameTips(GetS(34436), 3)
      return
    end
    local isSuccessful = false
    if ClientCurGame and ClientCurGame:isInGame() and WorldMgr then
      WorldMgr:SetAutoSaveFlag(false)
    end
    GetInst("UploadMapMgr"):CancelUploadMap(worldInfo.worldid)
    if self:NewUploadMap(worldInfo.worldid, open, ShareArchiveType, worldName, text, activity, canrecord, MultiLangName, MultiLangDesc, templateType, priceType, price) then
      isSuccessful = true
      IsNeedReset = false
      ShareingMapIndex = archiveIndex
      if ShareArchiveType == 9 then
        statisticsGameEvent(40003, "%lld", worldInfo.worldid)
      end
      PlayerArchiveUploadMapEvent(worldInfo, ShareParam.label)
      local supportlang = -1
      if worldInfo.translate_supportlang > math.pow(2, get_game_lang()) then
        supportlang = worldInfo.translate_supportlang
      end
      if AccountManager:findWorldDesc(worldInfo.worldid) then
        if getglobal("ShareArchiveInfoFrame"):GetClientUserData(1) == 1 then
          statisticsGameEvent(61500, "%s", tostring(supportlang), "%s", tostring(worldInfo.worldid))
        elseif getglobal("ShareArchiveInfoFrame"):GetClientUserData(1) == 2 then
          statisticsGameEvent(61501, "%s", tostring(supportlang), "%s", tostring(worldInfo.worldid))
        end
      end
      local data = MiniStandInData()
      local tenNum, singleNum = 0, 0
      local firstUpload = false
      local ctrl = GetInst("UIManager"):GetCtrl("ShareArchive")
      if ctrl and ctrl.model and ctrl.model.GetIsUpload then
        firstUpload = not ctrl.model:GetIsUpload()
      end
      if firstUpload then
        tenNum = 1
        data.eventinfo.comp_id = "Upload"
      else
        tenNum = 2
        data.eventinfo.comp_id = "UpdateShare"
      end
      if open == 1 then
        singleNum = 1
      elseif open == 2 then
        singleNum = 2
      end
      local cid = worldId
      if cid == 0 and worldInfo.fromowid ~= 0 then
        cid = worldInfo.fromowid
      end
      local standby1 = ""
      if self:WDescMusicValue(worldId) then
        standby1 = standby1 .. "1"
      end
      if self:WDescChatBubbleValue(worldId) then
        standby1 = standby1 .. "2"
      end
      local standby2 = tenNum * 10 + singleNum
      data.sceneInfo.scene_id = "49"
      data.sceneInfo.card_id = "MINI_MAP_UPLOAD"
      data.eventinfo.event_code = "map_upload"
      data.eventinfo.cid = tostring(cid)
      data.eventinfo.ctype = 1
      data.eventinfo.standby1 = standby1
      data.eventinfo.standby2 = tostring(standby2)
      ReportMgr:standReport(data)
      local k = tostring(worldInfo.worldid)
      local v = JSON:encode({open = open, activityid = activity})
      setkv(k, v, "sharemap_option")
      if GetInst("UIManager"):GetCtrl("ShareArchive") then
        GetInst("UIManager"):GetCtrl("ShareArchive").view:ShowBindingBtn(true)
      end
      if GetInst("UploadMapMgr") then
        GetInst("UploadMapMgr"):SetUploadStatus(worldInfo.worldid, EUploadMapStatus.Ready)
        GetInst("UploadMapMgr"):AddUploadMapInfo(worldInfo.worldid)
        GetInst("UploadMapMgr"):SetUploadStatus(worldInfo.worldid, EUploadMapStatus.Upload, {process = 0, isAdded = true})
      end
    end
    if ClientCurGame and ClientCurGame:isInGame() and WorldMgr then
      WorldMgr:SetAutoSaveFlag(true)
    end
    if not isSuccessful then
    else
      sa_ImagePackerManager:OnUploadMap(worldId)
      self:SetSocialIsChange(false)
    end
    if ShareParam.callback then
      ShareParam.callback(isSuccessful)
    end
  end
end

function ShareArchiveInterface:NewUploadMap(owid, open, archiveType, worldName, text, activity, canrecord, MultiLangName, MultiLangDesc, templateType, priceType, price, isForce)
  isForce = isForce or 0
  if not CheckUin() then
    return
  end
  Snapshot:saveCurSnapshot(owid)
  local MapMultilingual = GetInst("MapMultilingual")
  if MapMultilingual and MapMultilingual:CheckMpaNeedUpload(owid) then
    local nameList = {}
    local descList = {}
    if MultiLangName and multilangname ~= "" then
      local t = JSON:decode(MultiLangName)
      if t then
        nameList = t.textList
      end
    end
    if MultiLangDesc and MultiLangDesc ~= "" then
      local t = JSON:decode(MultiLangDesc)
      if t then
        descList = t.textList
      end
    end
    MapMultilingual:AddMpaMultilingual(owid, {
      Name = {textList = nameList},
      Desc = {textList = descList}
    })
  end
  return AccountManager:requestOpenOWorld(owid, open, archiveType, worldName, text, activity, canrecord, MultiLangName, MultiLangDesc, cancel_check or 0, templateType, priceType, price, isForce)
end

function ShareArchiveInterface:GetStringLength(inputstr, maxchar)
  if not inputstr or type(inputstr) ~= "string" or #inputstr <= 0 then
    return inputstr, 0
  end
  local length = 0
  local i = 1
  while true do
    local curByte = string.byte(inputstr, i)
    local byteCount = 1
    local b_flag = false
    if 239 < curByte then
      byteCount = 4
    elseif 223 < curByte then
      byteCount = 3
    elseif 128 < curByte then
      byteCount = 2
    else
      byteCount = 1
      if 32 == curByte or 10 == curByte then
        b_flag = true
      end
    end
    i = i + byteCount
    if not b_flag then
      length = length + 1
    end
    if i > #inputstr then
      break
    end
    if 0 < maxchar and maxchar <= length then
      inputstr = string.sub(inputstr, 0, i - 1)
      break
    end
  end
  return inputstr, length
end

function ShareArchiveInterface:StandReportEvent(cID, oID, event, eventTb)
  local sceneID = "49"
  standReportEvent(sceneID, cID, oID, event, eventTb)
end

local m_nTemplateIndex = 0

function TestUseMapTemplate()
  local owid
  if ArchiveWorldDesc then
    local worldInfo = ArchiveWorldDesc
    owid = worldInfo.worldid
  elseif CurWorld and CurWorld.getOWID then
    owid = CurWorld:getOWID()
  end
  if owid then
    local worlddesc = AccountManager:getMyWorldList():findWorldDesc(owid)
    if worlddesc then
      local TempType = worlddesc.TempType
      if m_nTemplateIndex == 0 then
        m_nTemplateIndex = os.time() % 1000
      else
        m_nTemplateIndex = m_nTemplateIndex + 1
      end
      local mapName = "TT" .. m_nTemplateIndex
      if AccountManager:createWorldTools(owid, mapName) == 0 then
        ShowGameTips("\229\156\176\229\155\190\232\191\129\231\167\187\230\136\144\229\138\159", 3)
      else
        ShowGameTips("\229\156\176\229\155\190\232\191\129\231\167\187\229\164\177\232\180\165", 3)
      end
    end
  end
end

function ShareArchiveInterface:UIEditorStringExamine(owid)
  WorldStringManager:removeFile(UIEDITOR_STRING)
  local _manager = GetInst("UIEditorModelManager")
  if _manager then
    if ClientCurGame and ClientCurGame:isInGame() then
    else
      _manager:initData(owid)
    end
    local datas = _manager:getMapModel()
    for key, value in pairs(datas) do
      WorldStringManager:insert(value.data.uiid, value.data.name, UIEDITOR_STRING)
      if value.data.notDepthLoop then
        value:depthLoopData()
      end
      local root = value:getUINodeData()
      if root and root.children then
        self:UIEditorInsertString(root.children)
      end
    end
  end
end

function ShareArchiveInterface:UIEditorInsertString(root)
  for i, value in pairs(root) do
    if value.uiType == UICOMPONENT_LABEL or value.uiType == UICOMPONENT_INPUT then
      WorldStringManager:insert(value.id, value.attrs.text, UIEDITOR_STRING)
    end
    if value.children then
      self:UIEditorInsertString(value.children)
    end
  end
end

function ShareArchiveInterface:IsTopicOpened()
  local b_open = check_apiid_ver_conditions(ns_version.active_hottopic, false)
  return b_open
end

function ShareArchiveInterface:IsMapTagOpened()
  local b_open = check_apiid_ver_conditions(ns_version.active_maptag, false)
  return b_open
end

function ShareArchiveInterface:GetTopicDate()
  local date = 1626969600
  if ns_version.active_hottopic and ns_version.active_hottopic.date then
    date = ns_version.active_hottopic.date
  end
  return date
end

function ShareArchiveInterface:GetWDescEx(owid, key)
  if CSOWorldMgr and owid then
    if not CSOWorldMgr:findWDescExt(owid) then
      CSOWorldMgr:loadDescExt(owid)
    end
    return CSOWorldMgr:GetWDescExtValue(owid, key)
  end
  return nil
end

function ShareArchiveInterface:SetWDescEx(owid, key, value)
  if CSOWorldMgr and owid then
    if not CSOWorldMgr:findWDescExt(owid) then
      CSOWorldMgr:loadDescExt(owid)
    end
    CSOWorldMgr:UpdateWDescExt(owid, key, value)
    CSOWorldMgr:saveWDescExtToFile(owid)
    self:SetSocialIsChange(true)
  end
end

function ShareArchiveInterface:WDescMusicValue(owid, val)
  if val == nil then
    return self:GetWDescEx(owid, "qplayerdef")
  else
    self:SetWDescEx(owid, "qplayerdef", val)
  end
end

function ShareArchiveInterface:WDescChatBubbleValue(owid, val)
  if val == nil then
    return self:GetWDescEx(owid, "chatbubbledef")
  else
    self:SetWDescEx(owid, "chatbubbledef", val)
  end
end

function ShareArchiveInterface:socialWDescReset()
  if CurWorld then
    local owId = CurWorld:getOWID()
    self:WDescChatBubbleValue(owId, false)
    self:WDescMusicValue(owId, false)
  end
end

function ShareArchiveInterface:GetSocialIsChange()
  return self.data.isSettingChange
end

function ShareArchiveInterface:SetSocialIsChange(val)
  self.data.isSettingChange = val
end
