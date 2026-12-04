local NewMapDetailModel = Class("NewMapDetailModel", ClassList.UIBaseModel)

function NewMapDetailModel:Create(param)
  return ClassList.NewMapDetailModel.new(param)
end

function NewMapDetailModel:ctrl_Init(param)
  self.data = {}
  self.define.defaultText = "default"
  self.define.TAB_CLASSIFY = {
    TAB_INVALID = "INVALID",
    TAB_INTRODUCE = "Introduce",
    TAB_DATA = "Data",
    TAB_COMMENT = "Comment"
  }
  self.define.MAX_COMMENT_NUM = 150
  self.define.DelCommentIdx = -1
  self.define.CurCommentTime = 0
  self.define.t_GoodCommentList = {}
  self.define.t_ConnoisseurCommentList = {}
  self.define.t_DeleteCommentHistory = {}
  self.data.mapItemInfo = {}
  self.define.SettingContentEvent = {
    BACKUP_RECOVER = 1,
    MATERIAL = 2,
    DELETE = 3,
    EDIT_MODE_START = 4,
    APPEAL = 5,
    UNREVIEW = 6,
    CANCEL_UPLOAD = 7,
    VIDEO_EXPORT = 8,
    UNCOLLECT = 9,
    ResourceCenter = 10,
    Template = 11,
    UPLOAD = 12,
    TRANSLATE = 13,
    SHARE = 14
  }
  self.define.Report = {
    sID = 4,
    MapDetail = {
      MyCId = "MINI_MAPINFO_UPLOAD_DETAIL",
      OtherCId = "MINI_MAPINFO_NODOWMLOAD_DETAIL"
    },
    SetBtnList = {
      [self.define.SettingContentEvent.BACKUP_RECOVER] = "Backup",
      [self.define.SettingContentEvent.MATERIAL] = "Material",
      [self.define.SettingContentEvent.DELETE] = "Delete",
      [self.define.SettingContentEvent.EDIT_MODE_START] = "Edited",
      [self.define.SettingContentEvent.CANCEL_UPLOAD] = "Cancled",
      [self.define.SettingContentEvent.APPEAL] = "Appeal",
      [self.define.SettingContentEvent.UNREVIEW] = "CancelAudit",
      [self.define.SettingContentEvent.VIDEO_EXPORT] = "RadioExport",
      [self.define.SettingContentEvent.Template] = "Template"
    },
    Flag = {
      Mine = 1,
      Other = 2,
      Together = 3
    }
  }
  self.define.reportWorldID = nil
  self.define.isMyselfMap = true
  self.enableEscapeClose = true
end

function NewMapDetailModel:Init(param)
  self.mapData = {}
  self.dataManagerDefine = GetInst("lobbyDataManager"):GetDefauleEnum()
  self:ctrl_Init()
  self:SetControlListViewShow(false)
end

function NewMapDetailModel:SetCurArchiveMap(curArchiveMap)
  self.mapData = curArchiveMap
end

function NewMapDetailModel:GetCurArchiveMap()
  return self.mapData
end

function NewMapDetailModel:SetControlListViewShow(isShow)
  self.isControlListViewShow = isShow
end

function NewMapDetailModel:IsControlListViewShow()
  return self.isControlListViewShow
end

function NewMapDetailModel:SetCurRefreshData(data)
  self.curRefreshData = data
end

function NewMapDetailModel:GetCurRefreshData()
  return self.curRefreshData
end

function NewMapDetailModel:GetArchivePicTagBgStatus(owid)
  local mapStatusEnum = MapStatusEnum.UNUPLOAD
  local mapArchiveStatus = GetInst("lobbyDataManager"):GetMapArchiveStatus()
  return mapArchiveStatus
end

function NewMapDetailModel:MakeSettingPanelTypeData()
  local refreshData = self:GetCurRefreshData()
  local UIConfig = GetInst("lobbyDataManager"):GetMapDetailPanelUIConfigNewFrame()
  local mapArchiveStatus = GetInst("lobbyDataManager"):GetMapArchiveStatus()
  if not mapArchiveStatus then
    return
  end
  local vedioMode = mapArchiveStatus.videoMode
  local mapStatusEnum = mapArchiveStatus.tagStatusEnum
  local settingConfigTab = {}
  local worldid = GetInst("lobbyDataManager"):GetCurSelectedArchiveData()
  if worldid == AccountManager:getUin() then
    settingConfigTab = UIConfig.guide_map.setting
  else
    if mapStatusEnum == MapStatusEnum.UNUPLOAD then
      if vedioMode then
        settingConfigTab = UIConfig.unUploadMap.videosetting
      else
        settingConfigTab = UIConfig.unUploadMap.setting
      end
    elseif mapStatusEnum == MapStatusEnum.UPLOADED then
      if vedioMode then
        settingConfigTab = UIConfig.uploadedMap.videosetting
      else
        settingConfigTab = UIConfig.uploadedMap.setting
      end
    elseif mapStatusEnum == MapStatusEnum.SAVED then
      if vedioMode then
        settingConfigTab = UIConfig.savedMap.videosetting
      else
        settingConfigTab = UIConfig.savedMap.setting
      end
    elseif mapStatusEnum == MapStatusEnum.DOWNLOAD then
      if vedioMode then
        settingConfigTab = UIConfig.downloadMap.videosetting
      else
        local currOwid = refreshData.serverMapData and refreshData.serverMapData.owid or refreshData.localMapData
        if currOwid then
          if GetInst("TempMapInterface"):CanAsTempCreate(currOwid) then
            settingConfigTab = UIConfig.downloadMapTemplate.setting
          else
            settingConfigTab = UIConfig.downloadMap.setting
          end
        else
          settingConfigTab = UIConfig.downloadMap.setting
        end
        if currOwid then
        else
        end
      end
    elseif mapStatusEnum == MapStatusEnum.APPEAL then
      if vedioMode then
        settingConfigTab = UIConfig.appealMap.videosetting
      else
        settingConfigTab = UIConfig.appealMap.setting
      end
    elseif mapStatusEnum == MapStatusEnum.BAN then
      if vedioMode then
        settingConfigTab = UIConfig.banMap.videosetting
      else
        settingConfigTab = UIConfig.banMap.setting
      end
    elseif mapStatusEnum == MapStatusEnum.COLLECT then
      if vedioMode then
        settingConfigTab = UIConfig.collectMap.videosetting
      else
        settingConfigTab = UIConfig.collectMap.setting
      end
    elseif mapStatusEnum == MapStatusEnum.CANMODIFY then
      if vedioMode then
        settingConfigTab = UIConfig.canModify.videosetting
      else
        settingConfigTab = UIConfig.canModify.setting
      end
    elseif mapStatusEnum == MapStatusEnum.RE_EXAMINE then
      if vedioMode then
        settingConfigTab = UIConfig.re_examine.videosetting
      else
        settingConfigTab = UIConfig.re_examine.setting
      end
    elseif mapStatusEnum == MapStatusEnum.REVIEW then
      if vedioMode then
        settingConfigTab = UIConfig.reviewing.videosetting
      else
        settingConfigTab = UIConfig.reviewing.setting
      end
    end
    settingConfigTab = deep_copy_table(settingConfigTab)
    if (mapStatusEnum == MapStatusEnum.UPLOADED or mapStatusEnum == MapStatusEnum.SAVED) and self.uploadedMap_notDownload then
      for index, value in ipairs(settingConfigTab) do
        if value == self.dataManagerDefine.PANEL_UPDATE_BTN then
          table.remove(settingConfigTab, index)
          break
        end
      end
    end
  end
  local fliterTab = {}
  for index, value in ipairs(settingConfigTab) do
    if self:CheckIsOpenFunction(value) then
      table.insert(fliterTab, value)
    end
  end
  self:CheckIsOpenSpecFunction(fliterTab)
  DebugMapArchiveLog("RefreshSettingPanel fliterTab = ", unpack(fliterTab))
  return fliterTab
end

function NewMapDetailModel:CheckIsOpenFunction(functionName)
  if IsStandAloneMode() and (functionName == self.dataManagerDefine.SETTING_MATERIAL_BTN or functionName == self.dataManagerDefine.SETTING_BACKUP_BTN or functionName == self.dataManagerDefine.PANEL_UPLOAD_BTN or functionName == self.dataManagerDefine.PANEL_UPDATE_BTN) then
    return false
  end
  local openList = {
    self.dataManagerDefine.SETTING_BACKUP_BTN,
    self.dataManagerDefine.PANEL_UPLOAD_BTN,
    self.dataManagerDefine.PANEL_UPDATE_BTN,
    self.dataManagerDefine.SETTING_CANCEL_UPLOAD_BTN,
    self.dataManagerDefine.SETTING_DELETEMAP_BTN,
    self.dataManagerDefine.SETTING_MATERIAL_BTN,
    self.dataManagerDefine.SETTING_TRANSLATE,
    self.dataManagerDefine.PANEL_SHARE_BTN,
    self.dataManagerDefine.SETTING_VIDEOEXPORT
  }
  for index, value in ipairs(openList) do
    if value == functionName then
      return true
    end
  end
  return false
end

function NewMapDetailModel:CheckIsOpenSpecFunction(settingConfigTab)
  local translateShow = false
  local refreshData = self:GetCurRefreshData()
  local currOwid = refreshData.serverMapData and refreshData.serverMapData.owid or refreshData.localMapData
  if currOwid then
    local worldInfo = AccountManager:findWorldDesc(currOwid)
    if worldInfo and worldInfo.realowneruin ~= 0 and worldInfo.worldtype ~= 9 then
      if worldInfo.owneruin ~= worldInfo.realowneruin then
        translateShow = false
        local otherlang = worldInfo.translate_supportlang - math.pow(2, worldInfo.translate_sourcelang)
        if 0 < otherlang then
          translateShow = true
        else
          translateShow = false
        end
      elseif if_open_google_translate_author_self() then
        if not IsNewbieWorld(currOwid) then
          translateShow = true
        else
          translateShow = false
        end
      else
        translateShow = false
      end
    end
  end
  if translateShow == false then
    for index, value in ipairs(settingConfigTab) do
      if value == "translate" then
        DebugMapArchiveLog("CheckIsOpenSpecFunction do remove translate")
        table.remove(settingConfigTab, index)
        return
      end
    end
  end
end

function NewMapDetailModel:MakeSettingPanelContentItemData(settingConfig)
  local titleName = ""
  local iconTextureXml = ""
  local iconTextUV = ""
  local userData
  if settingConfig == "backupBtn" then
    titleName = GetS(4000)
    iconTextUV = "icon_backupandrestore_tips"
    userData = self.define.SettingContentEvent.BACKUP_RECOVER
  elseif settingConfig == "materialBtn" then
    titleName = GetS(4770)
    iconTextUV = "icon_material_tips"
    userData = self.define.SettingContentEvent.MATERIAL
  elseif settingConfig == "deleteMapBtn" then
    titleName = GetS(30000)
    iconTextUV = "icon_delete_tips"
    userData = self.define.SettingContentEvent.DELETE
  elseif settingConfig == "upload" then
    titleName = GetS(25801)
    iconTextUV = "icon_updown_tips"
    userData = self.define.SettingContentEvent.UPLOAD
  elseif settingConfig == "update" then
    titleName = GetS(30005)
    iconTextUV = "icon_updown_tips"
    userData = self.define.SettingContentEvent.UPLOAD
  elseif settingConfig == "translate" then
    titleName = GetS(2038)
    iconTextUV = "icon_language_tips"
    userData = self.define.SettingContentEvent.TRANSLATE
  elseif settingConfig == "share" then
    titleName = GetS(25261)
    iconTextUV = "icon_share_tips"
    userData = self.define.SettingContentEvent.SHARE
  elseif settingConfig == "editModeBtn" then
    titleName = GetS(34003)
    iconTextureXml = "ui/mobile/texture0/common_icon.xml"
    iconTextUV = "icon_material_tips.png"
    userData = self.define.SettingContentEvent.EDIT_MODE_START
  elseif settingConfig == "cancelUploadBtn" then
    titleName = GetS(16118)
    iconTextUV = "icon_cancelupload_tips"
    userData = self.define.SettingContentEvent.CANCEL_UPLOAD
  elseif settingConfig == "appealBtn" then
    titleName = GetS(10630)
    iconTextureXml = "ui/mobile/texture0/common_icon.xml"
    iconTextUV = "icon_material_tips.png"
    userData = self.define.SettingContentEvent.APPEAL
  elseif settingConfig == "unreview" then
    titleName = GetS(10651)
    iconTextureXml = "ui/mobile/texture0/common_icon.xml"
    iconTextUV = "icon_material_tips.png"
    userData = self.define.SettingContentEvent.UNREVIEW
  elseif settingConfig == "videoexport" then
    titleName = GetS(7590)
    iconTextUV = "icon_video_tips"
    userData = self.define.SettingContentEvent.VIDEO_EXPORT
  elseif settingConfig == "uncollect" then
    titleName = GetS(498)
    iconTextureXml = "ui/mobile/texture0/common_icon.xml"
    iconTextUV = "icon_material_tips.png"
    userData = self.define.SettingContentEvent.UNCOLLECT
  elseif settingConfig == "resourceCenter" then
    titleName = GetS(20117)
    iconTextureXml = "ui/mobile/texture2/operate.xml"
    iconTextUV = "icon_resource_library"
    userData = self.define.SettingContentEvent.ResourceCenter
  elseif settingConfig == "template" then
    titleName = GetS(25217)
    iconTextureXml = "ui/mobile/texture0/common_icon.xml"
    iconTextUV = "icon_material_tips"
    userData = self.define.SettingContentEvent.Template
  end
  return {
    titleName = titleName,
    iconTextureXml = iconTextureXml,
    iconTextUV = iconTextUV,
    userData = userData
  }
end

function NewMapDetailModel:onGetPlayerInfo(ret)
  DebugMapArchiveLog("\231\148\168\230\136\183\228\191\161\230\129\175\232\191\148\229\155\158[OnGetPlayerInfo]ret=", ret)
  if ret and ret and ret.ret == 0 then
    local t_exhibition = _G.t_exhibition
    t_exhibition.uin = ret.profile.uin
    t_exhibition.setRetToPool(ret)
    if ret.profile then
      return ret.profile
    end
  end
  return nil
end

function NewMapDetailModel:ReqPlayerProfile(uin, callback)
  t_exhibition:GetPlayerProfileByUin(uin, function(ret)
    local roleInfo = self:onGetPlayerInfo(ret)
    if callback then
      callback(roleInfo)
    end
  end)
end

function NewMapDetailModel:CheckIsMapUndowload(refreshData)
  local serverMapInfo = refreshData.serverMapData
  local worldInfo = AccountManager:findWorldDesc(refreshData.localMapData)
  self.uploadedMap_notDownload = false
  if not worldInfo and serverMapInfo then
    DebugMapArchiveToast("worldInfo is nil")
  elseif worldInfo then
    local isDownLoadMap = GetInst("lobbyDataManager"):IsDownLoadMapArchive(worldInfo)
    if isDownLoadMap then
      if worldInfo.openpushtype == OPENPUSH_DOWNLOADING then
        self.uploadedMap_notDownload = true
      elseif worldInfo.openpushtype == OPENPUSH_DOWNLOAD_PAUSED then
        self.uploadedMap_notDownload = true
      end
    end
    if worldInfo.open > 0 then
      if worldInfo.openpushtype == OPENPUSH_DOWNLOADING then
        self.uploadedMap_notDownload = true
      elseif worldInfo.openpushtype == OPENPUSH_EMPTYWORLD or worldInfo.openpushtype == OPENPUSH_DOWNLOAD_PAUSED then
        self.uploadedMap_notDownload = true
      end
    end
  end
  return self.uploadedMap_notDownload
end
