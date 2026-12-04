local lobbyDataManager = Class("lobbyDataManager")
local instance

function lobbyDataManager:GetInst()
  if instance == nil then
    instance = ClassList.lobbyDataManager.instance()
  end
  return instance
end

function lobbyDataManager:Init()
  self.data = {}
  self.define = {}
  self.data.curSelectedArchiveIndex = 0
  self.data.curSelectedArchiveWorldId = 0
  self.data.curSelectedArchiveFromOwid = 0
  self.data.t_ArvhiveData = {}
  self.define.PANEL_MODE_BTN = "mod"
  self.define.PANEL_UPLOAD_BTN = "upload"
  self.define.PANEL_SHARE_BTN = "share"
  self.define.PANEL_BACKUP_TEXT = "backup"
  self.define.PANEL_UPDATE_BTN = "update"
  self.define.PANEL_CLOUD_SETTING_BTN = "cloud_setting"
  self.define.PANEL_CLOUD_ACTIVE = "cloud_active"
  self.define.SETTING_BACKUP_BTN = "backupBtn"
  self.define.SETTING_MATERIAL_BTN = "materialBtn"
  self.define.SETTING_DELETEMAP_BTN = "deleteMapBtn"
  self.define.SETTING_EDITMODE_BTN = "editModeBtn"
  self.define.SETTING_CANCEL_UPLOAD_BTN = "cancelUploadBtn"
  self.define.SETTING_CLOUD_DELETE = "cloudArchiveDeleteBtn"
  self.define.SETTING_APPEAL_BTN = "appealBtn"
  self.define.SETTING_UNREVIEW_BTN = "unreview"
  self.define.SETTING_VIDEOEXPORT = "videoexport"
  self.define.SETTING_VIDEOEDIT = "videoedit"
  self.define.SETTING_UNCOLLECT = "uncollect"
  self.define.SETTING_RESOURCECENTER = "resourceCenter"
  self.define.SETTING_TEMPLATE = "template"
  self.define.SETTING_TRANSLATE = "translate"
  self.define.SETTING_CHANGE_SCENEEDITOR = "changeSceneEditor"
  self.data.mapDetailPanelUIConfig = {
    newPlayerMap = {
      setting = {
        self.define.SETTING_DELETEMAP_BTN
      }
    },
    unUploadMap = {
      panel = {
        self.define.PANEL_MODE_BTN,
        self.define.PANEL_UPLOAD_BTN,
        self.define.PANEL_SHARE_BTN,
        self.define.PANEL_BACKUP_TEXT
      },
      setting = {
        self.define.SETTING_CHANGE_SCENEEDITOR,
        self.define.SETTING_RESOURCECENTER,
        self.define.SETTING_BACKUP_BTN,
        self.define.SETTING_MATERIAL_BTN,
        self.define.SETTING_DELETEMAP_BTN,
        self.define.SETTING_EDITMODE_BTN
      },
      videosetting = {
        self.define.SETTING_VIDEOEXPORT,
        self.define.SETTING_DELETEMAP_BTN
      }
    },
    uploadedMap = {
      panel = {
        self.define.PANEL_MODE_BTN,
        self.define.PANEL_UPDATE_BTN,
        self.define.PANEL_SHARE_BTN,
        self.define.PANEL_BACKUP_TEXT
      },
      setting = {
        self.define.SETTING_CHANGE_SCENEEDITOR,
        self.define.SETTING_RESOURCECENTER,
        self.define.SETTING_BACKUP_BTN,
        self.define.SETTING_MATERIAL_BTN,
        self.define.SETTING_CANCEL_UPLOAD_BTN,
        self.define.SETTING_EDITMODE_BTN
      },
      videosetting = {
        self.define.SETTING_VIDEOEXPORT,
        self.define.SETTING_CANCEL_UPLOAD_BTN
      }
    },
    cloudArchiveMap = {
      panel = {
        self.define.PANEL_CLOUD_SETTING_BTN,
        self.define.PANEL_CLOUD_ACTIVE
      },
      setting = {
        self.define.SETTING_BACKUP_BTN,
        self.define.SETTING_CLOUD_DELETE
      },
      videosetting = {
        self.define.SETTING_VIDEOEXPORT,
        self.define.SETTING_CLOUD_DELETE
      },
      ban = {
        self.define.SETTING_CLOUD_DELETE
      }
    },
    savedMap = {
      panel = {
        self.define.PANEL_MODE_BTN,
        self.define.PANEL_UPDATE_BTN,
        self.define.PANEL_SHARE_BTN,
        self.define.PANEL_BACKUP_TEXT
      },
      setting = {
        self.define.SETTING_CHANGE_SCENEEDITOR,
        self.define.SETTING_RESOURCECENTER,
        self.define.SETTING_BACKUP_BTN,
        self.define.SETTING_MATERIAL_BTN,
        self.define.SETTING_CANCEL_UPLOAD_BTN,
        self.define.SETTING_EDITMODE_BTN
      },
      videosetting = {
        self.define.SETTING_VIDEOEXPORT,
        self.define.SETTING_CANCEL_UPLOAD_BTN
      }
    },
    downloadMap = {
      panel = {
        self.define.PANEL_SHARE_BTN,
        self.define.PANEL_BACKUP_TEXT
      },
      setting = {
        self.define.SETTING_RESOURCECENTER,
        self.define.SETTING_BACKUP_BTN,
        self.define.SETTING_MATERIAL_BTN,
        self.define.SETTING_DELETEMAP_BTN
      },
      videosetting = {
        self.define.SETTING_VIDEOEXPORT,
        self.define.SETTING_DELETEMAP_BTN
      }
    },
    downloadMapTemplate = {
      panel = {
        self.define.PANEL_SHARE_BTN,
        self.define.PANEL_BACKUP_TEXT
      },
      setting = {
        self.define.SETTING_RESOURCECENTER,
        self.define.SETTING_BACKUP_BTN,
        self.define.SETTING_MATERIAL_BTN,
        self.define.SETTING_DELETEMAP_BTN,
        self.define.SETTING_TEMPLATE
      },
      videosetting = {
        self.define.SETTING_VIDEOEXPORT,
        self.define.SETTING_DELETEMAP_BTN
      }
    },
    collectMap = {
      panel = {
        self.define.PANEL_SHARE_BTN
      },
      setting = {
        self.define.SETTING_RESOURCECENTER,
        self.define.SETTING_UNCOLLECT
      },
      videosetting = {
        self.define.SETTING_VIDEOEXPORT,
        self.define.SETTING_UNREVIEW_BTN
      }
    },
    appealMap = {
      panel = {
        self.define.PANEL_MODE_BTN,
        self.define.PANEL_UPDATE_BTN,
        self.define.PANEL_SHARE_BTN,
        self.define.PANEL_BACKUP_TEXT
      },
      setting = {
        self.define.SETTING_RESOURCECENTER,
        self.define.SETTING_BACKUP_BTN,
        self.define.SETTING_MATERIAL_BTN,
        self.define.SETTING_CANCEL_UPLOAD_BTN,
        self.define.SETTING_EDITMODE_BTN
      },
      videosetting = {
        self.define.SETTING_VIDEOEXPORT,
        self.define.SETTING_APPEAL_BTN,
        self.define.SETTING_CANCEL_UPLOAD_BTN
      }
    },
    banMap = {
      panel = {
        self.define.PANEL_MODE_BTN,
        self.define.PANEL_UPDATE_BTN,
        self.define.PANEL_SHARE_BTN,
        self.define.PANEL_BACKUP_TEXT
      },
      setting = {
        self.define.SETTING_RESOURCECENTER,
        self.define.SETTING_BACKUP_BTN,
        self.define.SETTING_MATERIAL_BTN,
        self.define.SETTING_CANCEL_UPLOAD_BTN,
        self.define.SETTING_EDITMODE_BTN,
        self.define.SETTING_APPEAL_BTN
      },
      videosetting = {
        self.define.SETTING_VIDEOEXPORT,
        self.define.SETTING_APPEAL_BTN
      }
    },
    canModify = {
      panel = {
        self.define.PANEL_MODE_BTN,
        self.define.PANEL_UPDATE_BTN,
        self.define.PANEL_SHARE_BTN,
        self.define.PANEL_BACKUP_TEXT
      },
      setting = {
        self.define.SETTING_RESOURCECENTER,
        self.define.SETTING_BACKUP_BTN,
        self.define.SETTING_MATERIAL_BTN,
        self.define.SETTING_CANCEL_UPLOAD_BTN,
        self.define.SETTING_EDITMODE_BTN,
        self.define.SETTING_APPEAL_BTN
      },
      videosetting = {
        self.define.SETTING_VIDEOEXPORT,
        self.define.SETTING_UNREVIEW_BTN
      }
    },
    reviewing = {
      panel = {
        self.define.PANEL_MODE_BTN,
        self.define.PANEL_UPDATE_BTN,
        self.define.PANEL_SHARE_BTN,
        self.define.PANEL_BACKUP_TEXT
      },
      setting = {
        self.define.SETTING_CHANGE_SCENEEDITOR,
        self.define.SETTING_RESOURCECENTER,
        self.define.SETTING_BACKUP_BTN,
        self.define.SETTING_MATERIAL_BTN,
        self.define.SETTING_UNREVIEW_BTN,
        self.define.SETTING_EDITMODE_BTN
      },
      videosetting = {
        self.define.SETTING_VIDEOEXPORT,
        self.define.SETTING_UNREVIEW_BTN
      }
    },
    re_examine = {
      panel = {},
      setting = {
        self.define.SETTING_CHANGE_SCENEEDITOR,
        self.define.SETTING_RESOURCECENTER,
        self.define.SETTING_BACKUP_BTN,
        self.define.SETTING_MATERIAL_BTN,
        self.define.SETTING_UNREVIEW_BTN,
        self.define.SETTING_EDITMODE_BTN
      },
      videosetting = {
        self.define.SETTING_VIDEOEXPORT,
        self.define.SETTING_UNREVIEW_BTN
      }
    },
    history_special_undownload = {
      panel = {},
      setting = {
        self.define.SETTING_DELETEMAP_BTN
      },
      videosetting = {}
    },
    favorite_special_undownload = {
      panel = {},
      setting = {
        self.define.SETTING_UNCOLLECT
      },
      videosetting = {}
    },
    special_undownload = {
      panel = {},
      setting = {
        self.define.SETTING_CANCEL_UPLOAD_BTN
      },
      videosetting = {}
    }
  }
  self.data.mapDetailPanelUIConfig_NewFrame = {
    newPlayerMap = {
      setting = {
        self.define.SETTING_DELETEMAP_BTN
      }
    },
    unUploadMap = {
      setting = {
        self.define.SETTING_RESOURCECENTER,
        self.define.SETTING_BACKUP_BTN,
        self.define.PANEL_UPLOAD_BTN,
        self.define.SETTING_MATERIAL_BTN,
        self.define.SETTING_TRANSLATE,
        self.define.SETTING_DELETEMAP_BTN,
        self.define.SETTING_EDITMODE_BTN
      },
      videosetting = {
        self.define.SETTING_BACKUP_BTN,
        self.define.PANEL_UPLOAD_BTN,
        self.define.SETTING_VIDEOEXPORT,
        self.define.SETTING_DELETEMAP_BTN
      }
    },
    uploadedMap = {
      setting = {
        self.define.SETTING_RESOURCECENTER,
        self.define.SETTING_BACKUP_BTN,
        self.define.PANEL_SHARE_BTN,
        self.define.PANEL_UPDATE_BTN,
        self.define.SETTING_CANCEL_UPLOAD_BTN,
        self.define.SETTING_MATERIAL_BTN,
        self.define.SETTING_EDITMODE_BTN,
        self.define.SETTING_TRANSLATE
      },
      videosetting = {
        self.define.SETTING_BACKUP_BTN,
        self.define.PANEL_UPDATE_BTN,
        self.define.SETTING_VIDEOEXPORT,
        self.define.SETTING_CANCEL_UPLOAD_BTN
      }
    },
    cloudArchiveMap = {
      setting = {
        self.define.SETTING_BACKUP_BTN,
        self.define.SETTING_CLOUD_DELETE
      },
      videosetting = {
        self.define.SETTING_VIDEOEXPORT,
        self.define.SETTING_CLOUD_DELETE
      },
      ban = {
        self.define.SETTING_CLOUD_DELETE
      }
    },
    savedMap = {
      setting = {
        self.define.SETTING_RESOURCECENTER,
        self.define.SETTING_BACKUP_BTN,
        self.define.SETTING_MATERIAL_BTN,
        self.define.PANEL_UPDATE_BTN,
        self.define.SETTING_CANCEL_UPLOAD_BTN,
        self.define.SETTING_EDITMODE_BTN
      },
      videosetting = {
        self.define.SETTING_BACKUP_BTN,
        self.define.PANEL_UPDATE_BTN,
        self.define.SETTING_VIDEOEXPORT,
        self.define.SETTING_CANCEL_UPLOAD_BTN
      }
    },
    downloadMap = {
      setting = {
        self.define.SETTING_RESOURCECENTER,
        self.define.SETTING_BACKUP_BTN,
        self.define.PANEL_SHARE_BTN,
        self.define.SETTING_MATERIAL_BTN,
        self.define.SETTING_TRANSLATE,
        self.define.SETTING_DELETEMAP_BTN
      },
      videosetting = {
        self.define.SETTING_BACKUP_BTN,
        self.define.SETTING_VIDEOEXPORT,
        self.define.SETTING_DELETEMAP_BTN
      }
    },
    downloadMapTemplate = {
      panel = {
        self.define.PANEL_SHARE_BTN,
        self.define.PANEL_BACKUP_TEXT
      },
      setting = {
        self.define.SETTING_RESOURCECENTER,
        self.define.SETTING_BACKUP_BTN,
        self.define.SETTING_MATERIAL_BTN,
        self.define.SETTING_DELETEMAP_BTN,
        self.define.SETTING_TEMPLATE
      },
      videosetting = {
        self.define.SETTING_BACKUP_BTN,
        self.define.SETTING_VIDEOEXPORT,
        self.define.SETTING_DELETEMAP_BTN
      }
    },
    collectMap = {
      panel = {
        self.define.PANEL_SHARE_BTN
      },
      setting = {
        self.define.SETTING_RESOURCECENTER,
        self.define.SETTING_UNCOLLECT
      },
      videosetting = {
        self.define.SETTING_VIDEOEXPORT,
        self.define.SETTING_UNREVIEW_BTN
      }
    },
    appealMap = {
      panel = {
        self.define.PANEL_MODE_BTN,
        self.define.PANEL_UPDATE_BTN,
        self.define.PANEL_SHARE_BTN,
        self.define.PANEL_BACKUP_TEXT
      },
      setting = {
        self.define.SETTING_RESOURCECENTER,
        self.define.SETTING_BACKUP_BTN,
        self.define.SETTING_MATERIAL_BTN,
        self.define.SETTING_CANCEL_UPLOAD_BTN,
        self.define.SETTING_EDITMODE_BTN
      },
      videosetting = {
        self.define.SETTING_VIDEOEXPORT,
        self.define.SETTING_APPEAL_BTN,
        self.define.SETTING_CANCEL_UPLOAD_BTN
      }
    },
    banMap = {
      panel = {
        self.define.PANEL_MODE_BTN,
        self.define.PANEL_UPDATE_BTN,
        self.define.PANEL_SHARE_BTN,
        self.define.PANEL_BACKUP_TEXT
      },
      setting = {
        self.define.SETTING_RESOURCECENTER,
        self.define.SETTING_BACKUP_BTN,
        self.define.SETTING_MATERIAL_BTN,
        self.define.SETTING_CANCEL_UPLOAD_BTN,
        self.define.SETTING_EDITMODE_BTN,
        self.define.SETTING_APPEAL_BTN
      },
      videosetting = {
        self.define.SETTING_VIDEOEXPORT,
        self.define.SETTING_APPEAL_BTN
      }
    },
    canModify = {
      panel = {
        self.define.PANEL_MODE_BTN,
        self.define.PANEL_UPDATE_BTN,
        self.define.PANEL_SHARE_BTN,
        self.define.PANEL_BACKUP_TEXT
      },
      setting = {
        self.define.SETTING_RESOURCECENTER,
        self.define.SETTING_BACKUP_BTN,
        self.define.SETTING_MATERIAL_BTN,
        self.define.SETTING_CANCEL_UPLOAD_BTN,
        self.define.SETTING_EDITMODE_BTN,
        self.define.SETTING_APPEAL_BTN
      },
      videosetting = {
        self.define.SETTING_VIDEOEXPORT,
        self.define.SETTING_UNREVIEW_BTN
      }
    },
    reviewing = {
      panel = {
        self.define.PANEL_MODE_BTN,
        self.define.PANEL_UPDATE_BTN,
        self.define.PANEL_SHARE_BTN,
        self.define.PANEL_BACKUP_TEXT
      },
      setting = {
        self.define.SETTING_RESOURCECENTER,
        self.define.SETTING_BACKUP_BTN,
        self.define.SETTING_MATERIAL_BTN,
        self.define.SETTING_UNREVIEW_BTN,
        self.define.SETTING_EDITMODE_BTN
      },
      videosetting = {
        self.define.SETTING_VIDEOEXPORT,
        self.define.SETTING_UNREVIEW_BTN
      }
    },
    re_examine = {
      panel = {},
      setting = {
        self.define.SETTING_RESOURCECENTER,
        self.define.SETTING_BACKUP_BTN,
        self.define.SETTING_MATERIAL_BTN,
        self.define.SETTING_UNREVIEW_BTN,
        self.define.SETTING_EDITMODE_BTN
      },
      videosetting = {
        self.define.SETTING_VIDEOEXPORT,
        self.define.SETTING_UNREVIEW_BTN
      }
    },
    history_special_undownload = {
      panel = {},
      setting = {
        self.define.SETTING_DELETEMAP_BTN
      },
      videosetting = {}
    },
    favorite_special_undownload = {
      panel = {},
      setting = {
        self.define.SETTING_UNCOLLECT
      },
      videosetting = {}
    },
    special_undownload = {
      panel = {},
      setting = {
        self.define.SETTING_CANCEL_UPLOAD_BTN
      },
      videosetting = {}
    },
    guide_map = {
      setting = {
        self.define.SETTING_DELETEMAP_BTN
      }
    }
  }
  self.data.mapStatus = {}
  self.data.delete_archive_flag = false
  self.data.collect_tap_flag = false
end

function lobbyDataManager:SetCurSelectedArchiveIndex(index)
  self.data.curSelectedArchiveIndex = index
end

function lobbyDataManager:GetCurSelectedArchiveIndex()
  return self.data.curSelectedArchiveIndex
end

function lobbyDataManager:SetCurSelectedArchiveData(selectedArchiveWorldId)
  self.data.curSelectedArchiveWorldId = selectedArchiveWorldId
end

function lobbyDataManager:SetCurSelectedCloudArchiveData(data)
  self.data.curSelectedCloudArchiveData = data
end

function lobbyDataManager:GetCurSelectedCloudArchiveData()
  return self.data.curSelectedCloudArchiveData
end

function lobbyDataManager:GetCurSelectedArchiveData()
  return self.data.curSelectedArchiveWorldId
end

function lobbyDataManager:SetCurSelectedArchiveFromOwid(selectedArchiveFromOwid)
  self.data.curSelectedArchiveFromOwid = selectedArchiveFromOwid
end

function lobbyDataManager:GetCurSelectedArchiveFromOwid()
  return self.data.curSelectedArchiveFromOwid
end

function lobbyDataManager:GetArchiveListData(bForceRefresh)
  if bForceRefresh == nil or bForceRefresh == true then
    self.data.t_ArvhiveData = {}
    local num = AccountManager:getMyWorldList():getNumWorld()
    local map_record = {}
    for i = 1, NEW_LOBBY_ARCHIVE_MAX do
      if i <= num then
        local worldInfo = AccountManager:getMyWorldList():getWorldDesc(i - 1)
        if worldInfo and worldInfo._specialType ~= 1 and not map_record[worldInfo.worldid] then
          table.insert(self.data.t_ArvhiveData, {
            worldid = worldInfo.worldid
          })
          map_record[worldInfo.worldid] = 1
        end
      else
        break
      end
    end
  end
  return self.data.t_ArvhiveData
end

function lobbyDataManager:GetMapDetailPanelUIConfig()
  return self.data.mapDetailPanelUIConfig
end

function lobbyDataManager:GetMapDetailPanelUIConfigNewFrame()
  return self.data.mapDetailPanelUIConfig_NewFrame
end

function lobbyDataManager:IsDownLoadMapArchive(worldInfo)
  if worldInfo and worldInfo.realowneruin ~= 0 and worldInfo.realowneruin ~= 1 and worldInfo.owneruin ~= worldInfo.realowneruin then
    return true
  end
  return false
end

function lobbyDataManager:IsMyOwnMapArchive(worldInfo)
  if not IsNewbieWorld(worldInfo.worldid) and not self:IsDownLoadMapArchive(worldInfo) then
    return true
  end
  return false
end

function lobbyDataManager:IsMyOwnUnUploadMapArchive(worldInfo)
  if not IsNewbieWorld(worldInfo.worldid) and not self:IsDownLoadMapArchive(worldInfo) and worldInfo.open == 0 and worldInfo.openpushtype == 0 then
    return true
  end
  return false
end

function lobbyDataManager:IsMyOwnUnUploadAndNotHasLocalDataMapArchive(worldInfo)
  if not IsNewbieWorld(worldInfo.worldid) and not self:IsDownLoadMapArchive(worldInfo) and worldInfo.open == 0 and worldInfo.openpushtype == 3 then
    return true
  end
  return false
end

function lobbyDataManager:IsMyOwnUploadedMapArchive(worldInfo)
  if not IsNewbieWorld(worldInfo.worldid) and not self:IsDownLoadMapArchive(worldInfo) and (worldInfo.open == 1 or worldInfo.open == 2) then
    return true
  end
  return false
end

function lobbyDataManager:IsNeedUploadMapArchive(worldInfo)
  if self:IsMyOwnMapArchive(worldInfo) and worldInfo.openpushtype == 2 then
    return true
  end
  return false
end

function lobbyDataManager:IsSavedMapArchive(worldInfo)
  if not IsNewbieWorld(worldInfo.worldid) and not self:IsDownLoadMapArchive(worldInfo) and worldInfo.open == 2 and worldInfo.openpushtype ~= 3 then
    return true
  end
  return false
end

function lobbyDataManager:IsCanEditMapArchive(worldInfo)
  if self:IsMyOwnMapArchive(worldInfo) and (worldInfo.worldtype == 5 or worldInfo.worldtype == 4) then
    return true
  end
  return false
end

function lobbyDataManager:IsUploadedMapArchive(worldInfo)
  if worldInfo.open == 2 and (not if_open_mapupload_autonymcheck() or AccountSafetyCheck:MiniAutonymCheckState()) then
    return true
  end
  if worldInfo.open > 0 and worldInfo.openpushtype == 0 then
    return true
  end
  return false
end

function lobbyDataManager:IsUndoCheckMapArchive(worldInfo)
  local checkwid = worldInfo.fromowid
  if checkwid == 0 then
    checkwid = worldInfo.worldid
  end
  local mapIsBreakLaw = BreakLawMapControl:VerifyMapID(checkwid)
  local mapAppealStatus = MapAppealStatus(checkwid)
  if worldInfo.open ~= 0 and (mapIsBreakLaw == 1 or mapAppealStatus == 0) and worldInfo.openpushtype ~= 3 then
    return true
  end
  local env_ = get_game_env()
  if env_ < 10 and worldInfo.open == 1 and not IsDownloadMap(worldInfo) and (worldInfo.OpenSvr == 0 or worldInfo.OpenSvr == 9) and worldInfo.openpushtype == 0 then
    return true
  end
  return false
end

function lobbyDataManager:SetMapArchiveStatus(status)
  self.data.mapStatus = status
end

function lobbyDataManager:GetMapArchiveStatus()
  return self.data.mapStatus
end

function lobbyDataManager:IsDownloadFavouriteArchiveMap(worldInfo)
  local reqHistoryMapList = GetInst("lobbyService"):GetMyFavoritesMapLists()
  for index = 1, #reqHistoryMapList do
    if reqHistoryMapList[index] == worldInfo.fromowid or reqHistoryMapList[index] == worldInfo.owid then
      return true
    end
  end
  return false
end

function lobbyDataManager:SetDeleteMapArchiveFlag(flag)
  self.data.delete_archive_flag = flag
end

function lobbyDataManager:GetDeleteMapArchiveFlag()
  return self.data.delete_archive_flag
end

function lobbyDataManager:RequestMapArchiveInfo(callback)
  local owids = {}
  local myMapIds = self:GetArchiveListData()
  for i = 1, #myMapIds do
    local worldid = myMapIds[i].worldid
    local worldInfo = AccountManager:findWorldDesc(worldid)
    if worldInfo then
      if worldInfo.realowneruin == worldInfo.owneruin then
        owids[i] = worldInfo.worldid
      else
        owids[i] = worldInfo.fromowid
      end
    else
      owids[i] = worldid
    end
  end
  GetInst("lobbyService"):ReqMapsDataInfo(owids, callback)
end

function lobbyDataManager:SetCollectMapArchiveFlag(type)
  self.data.collect_tap_flag = type
end

function lobbyDataManager:GetCollectMapArchiveFlag()
  return self.data.collect_tap_flag
end

function lobbyDataManager:AddDownloadTime(mapid, time)
  if mapid and time then
    setkv(mapid .. "map_download_time", time)
  end
end

function lobbyDataManager:GetDownloadTime(mapid)
  if mapid then
    return getkv(mapid .. "map_download_time") or 0
  end
  return 0
end

function lobbyDataManager:AddLastEditTime(mapid, time)
  if mapid and time then
    setkv(mapid .. "last_edit_time", time)
  end
end

function lobbyDataManager:GetLastEditTime(mapid)
  if mapid then
    return getkv(mapid .. "last_edit_time") or 0
  end
  return 0
end

function lobbyDataManager:GetLabelString(label)
  if not label then
    return ""
  end
  return mapLabelText[label] or ""
end

function lobbyDataManager:isInCheck(worldInfo)
  if not worldInfo then
    return false
  end
  local worldid = worldInfo.worldid
  local fromowid = worldInfo.fromowid
  local checkid = fromowid
  local opensvr = worldInfo.OpenSvr
  local worldopen = worldInfo.open
  local env_ = get_game_env()
  if checkid == 0 then
    checkid = worldid
  end
  local mapIsBreakLaw = BreakLawMapControl:VerifyMapID(checkid)
  local mapAppealStatus = MapAppealStatus(checkid)
  if not (not (env_ < 10) or worldopen ~= 1 or self:IsDownLoadMapArchive(worldInfo)) and opensvr == 9 or worldopen ~= 0 and (mapIsBreakLaw == 1 or mapAppealStatus == 0) then
    return true
  end
  if env_ < 10 and worldopen == 1 and not self:IsDownLoadMapArchive(worldInfo) and opensvr == 0 then
    return true
  end
  return false
end

function lobbyDataManager:CanStartOnlineGame(worldInfo)
  if self:IsDownLoadMapArchive(worldInfo) then
    return true
  end
  if worldInfo.open ~= 1 then
    return false
  end
  local check = self:isInCheck(worldInfo)
  if check then
    return false
  end
  return true
end

function lobbyDataManager:GetMyAllArchiveMapListDataNew(isNotContainNewbieWorld)
  local ret_data = {}
  local data = self:GetArchiveListData()
  if data and next(data) then
    local archiveMapListNum = #data
    local r_index = 1
    for i = 1, archiveMapListNum do
      local mapid = data[i].worldid
      local worldInfo = AccountManager:findWorldDesc(mapid)
      local isAdd = true
      if isNotContainNewbieWorld and IsNewbieWorld(mapid) then
        isAdd = false
      end
      if isAdd and worldInfo and (worldInfo.iCloudArchive == nil or worldInfo.iCloudArchive == 0) and not self:IsDownLoadMapArchive(worldInfo) and worldInfo._specialType ~= 1 then
        local createtime = worldInfo.createtime or 0
        local edittime = self:GetLastEditTime(mapid)
        local canOnline = self:CanStartOnlineGame(worldInfo)
        local thumbData = {
          label = worldInfo.gameLabel,
          name = worldInfo.worldname,
          fromowid = mapid,
          canOnline = canOnline,
          lastLogin = worldInfo.logintime
        }
        thumbData.have = worldInfo.openpushtype ~= 3
        table.insert(ret_data, {
          createtime = createtime,
          edittime = edittime,
          index = r_index,
          worldid = mapid,
          thumbData = thumbData
        })
        r_index = r_index + 1
      end
    end
  end
  table.sort(ret_data, function(a, b)
    local timea = math.max(a.createtime, a.edittime)
    local timeb = math.max(b.createtime, b.edittime)
    if timea == timeb then
      return a.worldid > b.worldid
    end
    return timea > timeb
  end)
  self:DownloadMapImg(ret_data)
  return ret_data
end

function lobbyDataManager:DownloadMapImg(ret_data)
  local needDownLoadImg = {}
  for _, v in ipairs(ret_data) do
    local imgPath = string.format("data/w%s/thumb.png_", v.worldid)
    if not gFunc_isStdioFileExist(imgPath) then
      table.insert(needDownLoadImg, v.worldid)
    end
  end
  self.needDownLoadImg = needDownLoadImg
  MiniLog("Start Down img", table2json(needDownLoadImg))
  ReqMapInfo(needDownLoadImg, cc.handler(self, self.OnGetMapInfoSuccess))
end

function lobbyDataManager:OnGetMapInfoSuccess(maps)
  for i, worldid in ipairs(self.needDownLoadImg) do
    threadpool:delay(i, function()
      LoadSetMapThumbnail(mapservice.mapInfoCache[worldid], nil, nil, {worldid = worldid}, cc.handler(self, self.OnLoadImgSuccess, worldid))
    end)
  end
end

function lobbyDataManager:OnLoadImgSuccess(ret, path, userdatas)
  local eventMgr = GetInst("eventMgr")
  eventMgr:dispatch(EnumGameEvent.MpaArchive_MapImageDownLoadSuccess, userdatas and userdatas.worldid)
end

function lobbyDataManager:GetMyAllArchiveMapListData(need_sort, force)
  local data = self:GetArchiveListData(force)
  local ret_data = {}
  local archiveMapListNum = #data
  local r_index = 1
  for i = 1, archiveMapListNum do
    local mapid = data[i].worldid
    local worldInfo = AccountManager:findWorldDesc(mapid)
    if worldInfo and not IsNewbieWorld(mapid) and not self:IsDownLoadMapArchive(worldInfo) and worldInfo._specialType ~= 1 then
      local createtime = worldInfo.createtime or 0
      local canOnline = self:CanStartOnlineGame(worldInfo)
      local thumbData = {
        label = worldInfo.gameLabel,
        name = worldInfo.worldname,
        fromowid = mapid,
        canOnline = canOnline,
        lastLogin = worldInfo.logintime
      }
      thumbData.have = worldInfo.openpushtype ~= 3
      local edittime = GetInst("lobbyDataManager"):GetLastEditTime(mapid)
      local sortTime = math.max(createtime, edittime)
      table.insert(ret_data, {
        createtime = createtime,
        edittime = edittime,
        index = r_index,
        worldid = mapid,
        thumbData = thumbData,
        sortTime = sortTime
      })
      r_index = r_index + 1
    end
  end
  if need_sort then
    table.sort(ret_data, function(a, b)
      return a.sortTime > b.sortTime
    end)
  end
  return ret_data
end

function lobbyDataManager:GetMyAllArchiveMapListDataExceptCloudArchive(need_sort, force)
  local data = self:GetArchiveListData(force)
  local ret_data = {}
  local archiveMapListNum = #data
  local r_index = 1
  for i = 1, archiveMapListNum do
    local mapid = data[i].worldid
    if not GetInst("CloudArchiveService"):IsMyCloudArchive(mapid) then
      local worldInfo = AccountManager:findWorldDesc(mapid)
      if worldInfo and not IsNewbieWorld(mapid) and not self:IsDownLoadMapArchive(worldInfo) and worldInfo._specialType ~= 1 then
        local createtime = worldInfo.createtime or 0
        local canOnline = self:CanStartOnlineGame(worldInfo)
        local thumbData = {
          label = worldInfo.gameLabel,
          name = worldInfo.worldname,
          fromowid = mapid,
          canOnline = canOnline,
          lastLogin = worldInfo.logintime
        }
        thumbData.have = worldInfo.openpushtype ~= 3
        local edittime = GetInst("lobbyDataManager"):GetLastEditTime(mapid)
        table.insert(ret_data, {
          createtime = createtime,
          edittime = edittime,
          index = r_index,
          worldid = mapid,
          thumbData = thumbData
        })
        r_index = r_index + 1
      end
    else
      print("Harkey cloudArchive mapId: ", mapid)
    end
  end
  if need_sort then
    table.sort(ret_data, function(a, b)
      local timea = math.max(a.createtime, a.edittime)
      local timeb = math.max(b.createtime, b.edittime)
      return timea > timeb
    end)
  end
  return ret_data
end

function lobbyDataManager:GetNotUpLoadArchiveMapListData()
  local data = self:GetArchiveListData()
  local ret_data = {}
  local archiveMapListNum = #data
  local r_index = 1
  for i = 1, archiveMapListNum do
    local worldInfo = AccountManager:findWorldDesc(data[i].worldid)
    if worldInfo and not self:IsDownLoadMapArchive(worldInfo) and (worldInfo.open == 0 or worldInfo.open ~= 0 and self:isInCheck(worldInfo)) and worldInfo._specialType ~= 1 then
      local thumbData = {
        label = worldInfo.gameLabel,
        name = worldInfo.worldname,
        fromowid = worldInfo.worldid,
        canOnline = false
      }
      thumbData.have = worldInfo.openpushtype ~= 3
      table.insert(ret_data, {
        index = r_index,
        worldid = data[i].worldid,
        thumbData = thumbData,
        createtime = createtime,
        edittime = edittime
      })
      r_index = r_index + 1
    end
  end
  return ret_data
end

function lobbyDataManager:GetHistoryArchiveMapListData(userCallback, notRepeat)
  function callBack(noutUseData, noRefresh)
    local ret_data = {}
    
    local data = GetInst("lobbyService"):GetMyHistoryMapLists()
    if #data == 0 then
      if userCallback then
        userCallback(ret_data)
      end
      return ret_data
    end
    local archiveMapListNum = #data
    local r_index = 1
    local dataInfo
    for i = 1, archiveMapListNum do
      local isHome = false
      local wid = data[i]
      isHome = HomelandCallModuleScript("HomelandCommonModule", "IsHomeLandWorldById", wid)
      if not IsNewbieWorld(wid) and not isHome and not GetInst("SocialHallDataMgr"):IsSocialMap(wid) then
        local thumbData = {}
        dataInfo = mapservice.mapInfoCache[wid]
        if dataInfo then
          thumbData.name = dataInfo.name
          thumbData.label = dataInfo.label
        end
        thumbData.fromowid = wid
        thumbData.have = false
        table.insert(ret_data, {
          index = r_index,
          worldid = wid,
          thumbData = thumbData
        })
        r_index = r_index + 1
      end
    end
    if userCallback then
      userCallback(ret_data)
    end
  end
  
  GetInst("lobbyService"):ReqHistoryMapLists({callback = callBack, notRepeat = notRepeat})
end

function lobbyDataManager:GetDownLoadArchiveMapListDataNew()
  local ret_data = {}
  local data = self:GetArchiveListData()
  if data and next(data) then
    local archiveMapListNum = #data
    local r_index = 1
    for i = 1, archiveMapListNum do
      local mapid = data[i].worldid
      local worldInfo = AccountManager:findWorldDesc(mapid)
      if worldInfo and self:IsDownLoadMapArchive(worldInfo) and worldInfo._specialType ~= 1 then
        local downtime = self:GetDownloadTime(worldInfo.fromowid)
        local edittime = self:GetLastEditTime(mapid)
        local thumbData = {
          label = worldInfo.gameLabel,
          name = worldInfo.worldname,
          have = true,
          fromowid = worldInfo.fromowid,
          canOnline = true
        }
        table.insert(ret_data, {
          downtime = downtime,
          edittime = edittime,
          index = r_index,
          worldid = mapid,
          thumbData = thumbData
        })
        r_index = r_index + 1
      end
    end
  end
  table.sort(ret_data, function(a, b)
    local timea = math.max(a.downtime, a.edittime)
    local timeb = math.max(b.downtime, b.edittime)
    if timea == timeb then
      return a.worldid > b.worldid
    end
    return timea > timeb
  end)
  return ret_data
end

function lobbyDataManager:GetDownLoadArchiveMapListData()
  local ret_data = {}
  local data = self:GetArchiveListData()
  local archiveMapListNum = #data
  local r_index = 1
  for i = 1, archiveMapListNum do
    local mapid = data[i].worldid
    local worldInfo = AccountManager:findWorldDesc(mapid)
    if worldInfo and self:IsDownLoadMapArchive(worldInfo) and worldInfo._specialType ~= 1 and not IsNewbieWorld(mapid) then
      local downtime = self:GetDownloadTime(worldInfo.fromowid)
      local edittime = self:GetLastEditTime(mapid)
      local sortTime = math.max(downtime, edittime)
      local thumbData = {
        label = worldInfo.gameLabel,
        name = worldInfo.worldname,
        have = true,
        fromowid = worldInfo.fromowid,
        canOnline = true
      }
      table.insert(ret_data, {
        downtime = downtime,
        edittime = edittime,
        index = r_index,
        worldid = mapid,
        thumbData = thumbData,
        sortTime = sortTime
      })
      r_index = r_index + 1
    end
  end
  table.sort(ret_data, function(a, b)
    return a.sortTime > b.sortTime
  end)
  return ret_data
end

function lobbyDataManager:SortByHistory(originalList)
  if #originalList <= 1 then
    return originalList
  end
  local newList = {}
  local lastPlayTable = {}
  for index, value in ipairs(originalList) do
    local savedLastTime = getkv(G_V2MapArchiveConstants.LOCAL_KV_KEY.LAST_PLAY_TIME .. tostring(value.worldid))
    table.insert(lastPlayTable, {
      worldid = value.worldid,
      time = savedLastTime or 0
    })
  end
  table.sort(lastPlayTable, function(a, b)
    if a.time == b.time then
      return a.worldid > b.worldid
    end
    return a.time > b.time
  end)
  if lastPlayTable and next(lastPlayTable) then
    local archiveMapListNum = #lastPlayTable
    local r_index = 1
    for i = 1, archiveMapListNum do
      local sortWorldid = lastPlayTable[i].worldid
      local isHome = HomelandCallModuleScript("HomelandCommonModule", "IsHomeLandWorldById", sortWorldid)
      if not IsNewbieWorld(sortWorldid) and not isHome and lastPlayTable[i].time ~= 0 then
        for index, value in ipairs(originalList) do
          if value.worldid == sortWorldid then
            table.insert(newList, value)
            table.remove(originalList, index)
            break
          end
        end
        r_index = r_index + 1
      end
    end
  end
  TableListMerge(newList, originalList)
  return newList
end

function lobbyDataManager:MapUploadValidCheck(worldDesc)
  if IsStandAloneMode() then
    ShowGameTips(GetS(25832), 3)
    return false
  end
  print("====MapDetailInfoCtrl:UploadBtn_OnClick====")
  local archiveIndex = GetInst("lobbyDataManager"):GetCurSelectedArchiveIndex()
  if not archiveIndex then
    return false
  end
  if not worldDesc then
    return false
  end
  local env_ = get_game_env()
  if env_ < 10 and worldDesc.open == 1 and worldDesc.OpenSvr == 9 then
    ShowGameTips(GetS(10655), 3)
    return false
  end
  local isChecking = delegate(function()
    local owid = worldDesc.fromowid
    if owid == 0 then
      owid = worldDesc.worldid
    end
    local mapIsBreakLaw = BreakLawMapControl:VerifyMapID(owid)
    if mapIsBreakLaw == 1 then
      return true
    end
    local mapAppealStatus = MapAppealStatus(owid)
    if mapAppealStatus == 0 then
      return true
    end
    local env_ = get_game_env()
    if env_ < 10 and worldDesc.open == 1 and worldDesc.OpenSvr == 0 then
      return true
    end
    return false
  end)
  if isChecking then
    print("=====do uncheck operator=======")
    MessageBox(5, GetS(10654))
    getglobal("MessageBoxFrame"):SetClientString("\230\146\164\233\148\128\229\174\161\230\160\184")
    return false
  end
  if ns_data.IsGameFunctionProhibited("m", 10577, 10578) then
    return false
  end
  Translate_ArchiveIndex = archiveIndex
  print("worlddesclang", worldDesc.worldid)
  if GetChannelConfig():getVersionParamInt("ShareExsitMod", 1) ~= 1 and worldDesc ~= nil and AccountManager:isExistMod(worldDesc.worldid) then
    ShowGameTips(GetS(3809), 3)
    return false
  end
  local owid = worldDesc.fromowid
  if owid == 0 then
    owid = worldDesc.worldid
  end
  local mapIsBreakLaw = BreakLawMapControl:VerifyMapID(owid)
  if mapIsBreakLaw == 1 then
    ShowGameTips(GetS(25810), 3)
    return false
  elseif mapIsBreakLaw == 2 then
    ShowGameTips(GetS(3634), 3)
    return false
  end
  local mapAppealStatus = MapAppealStatus(owid)
  if mapAppealStatus == 2 then
    ShowGameTips(GetS(25814), 3)
    return false
  end
  return true
end

function lobbyDataManager:CheckMapIsBan(checkid)
  local mapIsBreakLaw = BreakLawMapControl:VerifyMapID(checkid)
  local mapAppealStatus = MapAppealStatus(checkid)
  local worldDesc = AccountManager:findWorldDesc(checkid)
  if worldDesc.open ~= 0 and mapIsBreakLaw == 2 then
    return true
  end
  return false
end

function lobbyDataManager:CheckMapIsAppeal(checkid)
  local mapIsBreakLaw = BreakLawMapControl:VerifyMapID(checkid)
  local mapAppealStatus = MapAppealStatus(checkid)
  local worldDesc = AccountManager:findWorldDesc(checkid)
  if worldDesc.open ~= 0 and (worldDesc.OpenSvr == 4 or worldDesc.OpenSvr == 14) then
    return true
  end
  return false
end

function lobbyDataManager:GetDefauleEnum()
  return self.define
end
