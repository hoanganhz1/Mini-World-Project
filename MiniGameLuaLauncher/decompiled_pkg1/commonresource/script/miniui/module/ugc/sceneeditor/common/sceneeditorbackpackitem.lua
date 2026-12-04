local SceneEditorBackpackItem = ClassEx("SceneEditorBackpackItem", ClassList.SceneEditorItem)
local RefishConfig = {
  [1] = {
    {
      refishicon = "RefreshOfficialItemIcon"
    },
    {
      refishicon = "RefreshOfficialItemIcon"
    }
  },
  [2] = {
    {
      refishicon = "RefreshOfficialItemIcon"
    },
    {
      refishicon = "RefreshCustomActorIcon"
    }
  },
  [3] = {
    {
      refishicon = "RefreshOfficialItemIcon"
    },
    {
      refishicon = "RefreshOfficialItemIcon"
    }
  },
  [4] = {
    {
      refishicon = "RefreshOfficialItemIcon"
    },
    {
      refishicon = "RefreshOfficialItemIcon"
    }
  },
  [5] = {
    {},
    {
      refishicon = "RefreshCustomUIInfo"
    }
  },
  [6] = {
    {
      refishicon = "RefreshOfficialBuffIcon"
    },
    {
      refishicon = "RefreshOfficialBuffIcon"
    }
  },
  [7] = {
    {},
    {
      refishicon = "RefreshNpcIcon"
    }
  },
  [8] = {
    {
      refishicon = "RefreshOfficialCraftIcon"
    },
    {
      refishicon = "RefreshOfficialCraftIcon"
    }
  },
  [9] = {
    {
      refishicon = "RefreshOfficialFurnaceIcon"
    },
    {
      refishicon = "RefreshOfficialFurnaceIcon"
    }
  },
  [10] = {
    {},
    {
      refishicon = "RefreshModPkgInfo",
      refishstatus = "RefreshCustomModPlgStatus"
    }
  },
  [11] = {
    {},
    {
      refishicon = "RefreshCustomModelIcon"
    }
  },
  [12] = {
    {},
    {
      refishicon = "RefreshCustomActionIcon"
    }
  },
  [13] = {
    {},
    {
      refishicon = "RefreshCustomPictureIcon"
    }
  },
  [14] = {
    {},
    {
      refishicon = "RefreshCustomAudioIcon"
    }
  },
  [15] = {
    {},
    {
      refishicon = "RefreshBluePrintIcon"
    }
  },
  [16] = {
    {},
    {
      refishicon = "RefreshOfficialPrefabIcon"
    }
  }
}
local EditType = {
  [1] = "block",
  [2] = "actor",
  [3] = "item",
  [4] = "",
  [5] = "customui",
  [6] = "status",
  [7] = "plot",
  [8] = "craft",
  [9] = "furnace",
  [10] = "modpkg",
  [16] = "object"
}
local ItemDownloadState = {
  NOT_DOWNLOADED = 0,
  DOWNLOADED = 1,
  DOWNLOADING = 2
}
local ResourceCurStatus = {
  UNDOWNLOAD = 1,
  DOWNLOADING = 2,
  ILLEGAL = 3,
  VERIFYING = 4,
  VERIFALL = 5
}
local ItemSourceState = {
  CREATED_BY_ME = 1,
  DOWNLOADED = 2,
  OFFICAL = 3,
  MODIFY_OFFICAL = 4
}

function SceneEditorBackpackItem:Init(param)
  self.touchBeginX = nil
  self.touchBeginY = nil
  self.moveLongDist = false
  self.touchMoveDeltaMax = 10
  self.listScrolling = false
  self._callFuncTab = self:EventTab()
  GetInst("SceneEditorMsgHandler"):regByEventTab(self._callFuncTab)
  if GetClientInfo():isPC() and self.fuiNode then
    local editableTagBtn = self.fuiNode:getChild("EditableTag")
    if editableTagBtn then
      GetInst("MiniUIEventDispatcher"):addEventListener(editableTagBtn, UIEventType_Click, function()
        self:OnEditableTagClick()
      end)
    end
  end
  if not self.schedulerKey then
    self.schedulerKey = GetInst("MiniUIScheduler"):regGloabel(function()
      self:DealScrollText()
    end, 0.1, 864000000, nil, false)
  end
  self.scrollTextSpeed = 0.8
  self.scrollTextDirection = 0
  self.scrollTextTime = 0
end

function SceneEditorBackpackItem:SetCustomData(data)
  self.super.SetCustomData(self, data)
  self:UpdateManageOption()
end

function SceneEditorBackpackItem:OnExit()
  self.super.OnExit(self)
  GetInst("SceneEditorMsgHandler"):unregByEventTab(self._callFuncTab)
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
  end
end

function SceneEditorBackpackItem:Refresh(item)
  if item then
    self.fuiNode = item
    if not self.widget then
      self.widget = {}
    end
    if not self.widget.scrollText then
      self.widget.scrollText = self.fuiNode:getChild("name2")
      if self.widget.scrollText then
        self.widget.scrollList = self.widget.scrollText:getChild("list")
        if self.widget.scrollList then
          self.widget.scrollListItem = self.widget.scrollList:getChildAt(0)
          self.widget.name = self.widget.scrollListItem:getChild("title")
        end
      end
    end
  end
  self:CleanItemUIState()
  local itemData = self._customData.itemData
  local firstClassify = itemData.firstClassify
  local secondClassify = itemData.secondClassify
  if RefishConfig[firstClassify] and secondClassify then
    local function refishfunc(funcname)
      if self[funcname] then
        local ret, res = pcall(self[funcname], self)
        
        if not ret then
          print("ERROR pcall  ", firstClassify, secondClassify, res)
        end
      else
        print("ERROR no func name = ", funcname, firstClassify, secondClassify)
      end
    end
    
    local scend = math.mod(secondClassify, 10)
    self:RefreshSourceName(firstClassify)
    self:RefreshSourceForbidden()
    local funcname = ""
    if scend == 9 or scend == 0 or 10 < firstClassify then
      funcname = RefishConfig[firstClassify][2].refishicon
      if funcname then
        refishfunc(funcname)
      end
      funcname = RefishConfig[firstClassify][2].refishstatus
      if funcname then
        refishfunc(funcname)
      end
    else
      funcname = RefishConfig[firstClassify][1].refishicon
      if funcname then
        refishfunc(funcname)
      end
    end
  else
    print("ERROR firstClassify is fail value =  ", firstClassify, secondClassify)
  end
  if type(itemData.isSingleSelect) == "boolean" and itemData.isSingleSelect then
    self:DownloadResource(itemData)
  end
end

function SceneEditorBackpackItem:RefreshItemIcon(gloaderComponent, itemData)
  if not gloaderComponent or tolua.type(gloaderComponent) ~= "miniui.GLoader" or type(itemData) ~= "table" then
    return
  end
  if not itemData.firstClassify or not itemData.secondClassify then
    return
  end
  local firstClassifyID = itemData.firstClassify
  local secondClassifyID = itemData.secondClassify
  local colorId = itemData.colorId or 1
  local notOfficial = colorId ~= SceneEditorResourceDef.resourceSource.OFFICIAL
  gloaderComponent:setCustomData("")
  if itemData.isMapResData and firstClassifyID == SceneEditorResourceDef.firstClassType.pic then
    self:RefreshMapDataIcon(gloaderComponent, itemData)
    return
  end
  if firstClassifyID == SceneEditorResourceDef.firstClassType.block or firstClassifyID == SceneEditorResourceDef.firstClassType.item or firstClassifyID == SceneEditorResourceDef.firstClassType.play or firstClassifyID == SceneEditorResourceDef.firstClassType.actor then
    if not itemData.resourceID then
      return
    end
    if itemData.uuid and itemData.InvolvedID and firstClassifyID == SceneEditorResourceDef.firstClassType.actor then
      MiniuiSetActorIcon(gloaderComponent, itemData.InvolvedID)
    else
      local infoDef = ItemDefCsv:get(itemData.resourceID)
      if infoDef == nil then
        return
      end
      MiniuiSetItemIcon(infoDef.ID, gloaderComponent, true)
    end
  elseif firstClassifyID == SceneEditorResourceDef.firstClassType.buff then
    if not itemData.resourceIcon then
      return
    end
    local iconLibDef = DefMgr:getIconLibDef(itemData.resourceIcon)
    if iconLibDef then
      local bufIconPath = ""
      local buffFilePath = SceneEditorResourceDef.statusIconFilePath[iconLibDef.Type]
      if buffFilePath then
        bufIconPath = "ui/" .. buffFilePath .. "/" .. iconLibDef.IconName .. ".png"
      end
      if bufIconPath ~= "" then
        gloaderComponent:setIcon(bufIconPath)
      end
    end
  elseif firstClassifyID == SceneEditorResourceDef.firstClassType.craft or firstClassifyID == SceneEditorResourceDef.firstClassType.furnace then
    if not itemData.resourceIcon then
      return
    end
    local furnaceIconName = itemData.resourceIcon
    if furnaceIconName then
      MiniuiSetItemIcon(furnaceIconName, gloaderComponent, true)
    end
  elseif firstClassifyID == SceneEditorResourceDef.firstClassType.npcPlot then
    if not itemData.resourceIcon then
      return
    end
    local plotIconName = itemData.resourceIcon
    local delimiterIndex = string.find(plotIconName, "_")
    if delimiterIndex == nil then
      MiniuiSetItemIcon(200, gloaderComponent)
      return
    end
    local plotId = string.sub(plotIconName, delimiterIndex + 1, -1)
    if plotId == nil then
      return
    end
    if string.find(plotIconName, "mob") then
      gloaderComponent:setIcon(SceneEditorResourceDef.defaultResPath.PLOT_ACTOR_ICON_PATH .. plotId .. SceneEditorResourceDef.defaultResPath.PICTURE_SUFFIX)
    else
      MiniuiSetItemIcon(plotId, gloaderComponent, true)
    end
  elseif firstClassifyID == SceneEditorResourceDef.firstClassType.UI then
    if itemData.resourceIcon and gFunc_isStdioFileExist(itemData.resourceIcon) then
      gloaderComponent:setIcon(itemData.resourceIcon)
    else
      gloaderComponent:setIcon(SceneEditorResourceDef.defaultResPath.PLUGIN_DEFAULT_PIC)
    end
  elseif firstClassifyID == SceneEditorResourceDef.firstClassType.music then
    if not itemData.resType then
      return
    end
    local audioType = itemData.resType
    if itemData.assetType == UgcAssetType.AUDIO then
      gloaderComponent:setIcon(SceneEditorResourceDef.defaultResPath.AUDIO_COMMON_DEFAULT_PIC)
    elseif itemData.assetType == UgcAssetType.MIDI then
      gloaderComponent:setIcon(SceneEditorResourceDef.defaultResPath.AUDIO_MIDI_DEFAULT_PIC)
    elseif audioType == CUSTOM_SOUND_TYPE then
      gloaderComponent:setIcon(SceneEditorResourceDef.defaultResPath.AUDIO_COMMON_DEFAULT_PIC)
    elseif audioType == CUSTOM_MIDI_TYPE then
      gloaderComponent:setIcon(SceneEditorResourceDef.defaultResPath.AUDIO_MIDI_DEFAULT_PIC)
    end
  elseif firstClassifyID == SceneEditorResourceDef.firstClassType.model then
    if not itemData.fileName or not itemData.fileType then
      return
    end
    local modelTexture = MiniuiGetModelIconTexture(itemData.fileNameEx or itemData.fileName, itemData.fileType)
    if modelTexture then
      gloaderComponent:setTexture(modelTexture)
    else
      gloaderComponent:setIcon(SceneEditorResourceDef.defaultResPath.UNKOWN_DEFAULT_PIC)
    end
  elseif firstClassifyID == SceneEditorResourceDef.firstClassType.modPackage then
    if itemData.resourceIcon and gFunc_isStdioFileExist(itemData.resourceIcon) then
      gloaderComponent:setIcon(itemData.resourceIcon)
    elseif itemData.resourceIcon and gFunc_isFileExist(itemData.resourceIcon) then
      gloaderComponent:setIcon(itemData.resourceIcon)
    else
      gloaderComponent:setIcon(SceneEditorResourceDef.defaultResPath.PLUGIN_DEFAULT_PIC)
    end
  elseif firstClassifyID == SceneEditorResourceDef.firstClassType.motion then
    if not (itemData.fileName and ARMotionCapture) or not ARMotionCapture.GetSingleMotionData then
      return
    end
    local motionData = ARMotionCapture:GetSingleMotionData(itemData.fileName)
    if motionData and motionData.DataType == MotionDataType.GROUP then
      gloaderComponent:setIcon(SceneEditorResourceDef.defaultResPath.MODEL_MOTION_GROUP_DEFAULT_PIC)
    else
      gloaderComponent:setIcon(SceneEditorResourceDef.defaultResPath.MODEL_MOTION_SINGLE_DEFAULT_PIC)
    end
  elseif firstClassifyID == SceneEditorResourceDef.firstClassType.pic then
    if not itemData.resId then
      return
    end
    local customPictureId = itemData.resId
    if customPictureId then
      MiniuiSetCustomPicIcon(gloaderComponent, customPictureId)
    else
      gloaderComponent:setIcon(SceneEditorResourceDef.defaultResPath.UNKOWN_DEFAULT_PIC)
    end
  elseif firstClassifyID == SceneEditorResourceDef.firstClassType.blueprint then
    local bluPrintLib = CustomBluePrint
    local curLib = GetInst("ResourceLibDataManager"):GetLibrary()
    if curLib == 2 then
      bluPrintLib = ResBluePrint
    end
    GetInst("UgcBluePrintDataManager"):SetGloaderShowBluePrint(gloaderComponent, bluPrintLib, itemData.resourceID)
  elseif firstClassifyID == SceneEditorResourceDef.firstClassType.object then
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/ugc_icon"
    })
    if GetInst("SceneTreeInterface"):IsOfficialPrefabClassify(secondClassifyID) then
      if itemData.resourceIcon then
        local prefabIconPath = "ui://ugc_icon/" .. itemData.resourceIcon
        gloaderComponent:setIcon(prefabIconPath)
      end
    else
      local info = UGCGetInst("UGCMapResourceMgr"):GetResourceInfo(itemData.resourceID)
      if info then
        info:SetGloderIcon(gloaderComponent)
      else
        gloaderComponent:setIcon("ui://ugc_icon/prefabCommon")
      end
    end
  end
end

function SceneEditorBackpackItem:RefreshMapDataIcon(gloaderComp, itemData)
  if itemData.resType == SceneEditorResourceDef.firstClassType.pic then
    gloaderComp:setCustomData(itemData.resId)
    local temploader = tolua.cast(gloaderComp, "fairygui::GLoader")
    if temploader then
      UgcAssetMgr:LoadTextureAsync(itemData.resId, temploader)
    end
  end
end

function SceneEditorBackpackItem:RefreshItemState()
end

function SceneEditorBackpackItem:RefreshOfficialItemIcon()
  self:RefreshSelectStatus()
  local createItem = self.fuiNode
  local itemIcon = createItem:getChild("icon_item")
  local itemId = self:GetItemID()
  local info = ItemDefCsv:get(itemId)
  if info and info.resType then
    ResourceCenterSetResIcon(info.resClass, itemIcon, info.itemName, info.resType)
  else
    local itemData = self._customData.itemData
    if not itemData then
      return
    end
    self:RefreshItemIcon(itemIcon, itemData)
    self:UpdateUiBkg(itemData)
    if itemData.needUnlock and info then
      self:UpdateNeedUnLockUI(info)
    end
    if itemData and itemData.isSingleSelect then
      self:RefreshSingleCheckStatus(itemData.isSingleSelect)
    end
    self:RefreshSourceColorState()
    local isNew = itemData.isNew and GetInst("ResourceLibDataManager"):IsResourceNew(itemId, info.Version)
    self:UpdateNewFlagVisible(isNew)
  end
end

function SceneEditorBackpackItem:RefreshCustomActorIcon()
  local createItem = self.fuiNode
  local data = self._customData.itemData
  local itemIcon = createItem:getChild("icon_item")
  self:RefreshItemIcon(itemIcon, data)
  self:RefreshSourceColorState()
  self:UpdateUiBkg(data)
  if data and data.isSingleSelect then
    self:RefreshSingleCheckStatus(data.isSingleSelect)
  end
end

function SceneEditorBackpackItem:RefreshCustomUIInfo()
  local item = self.fuiNode
  local data = self._customData.itemData
  local icon = item:getChild("image")
  self:RefreshItemIcon(icon, data)
  self:UpdateLabelBgVisible(false)
  self:UpdateLabelTextStr()
  self:UpdateAuthorNameStr()
  self:UpdateResourceSizeStr()
  self:UpdateImportUIVisible(data.import)
end

function SceneEditorBackpackItem:GetPictureStatus()
  if not self._customData.itemData or not self._customData.itemData.resId then
    return
  end
  if self._customData.itemData.isMapResData then
    local resourceInfo = UGCGetInst("UGCMapResourceMgr"):GetResourceInfo(self._customData.itemData.resId)
    if not resourceInfo or not resourceInfo.GetOpenStatus then
      return nil
    end
    return resourceInfo:GetOpenStatus()
  end
  local customPicData = GetInst("ResourceCenterDataManager"):GetCustomPicDataByResId(self._customData.itemData.resId)
  if not customPicData then
    return
  end
  local pictureStatus = customPicData.open_svr
  if "number" ~= type(pictureStatus) then
    pictureStatus = tonumber(pictureStatus)
  end
  local code, stateStr = GetInst("ResourceDataManager"):GetServerCheckResult(customPicData.open_svr, customPicData.open_svr_msg)
  stateStr = stateStr or GetS(16264)
  return pictureStatus, stateStr
end

function SceneEditorBackpackItem:UpdatePictureStatus()
  local pictureStatus = self:GetPictureStatus()
  if 0 == pictureStatus then
    self:UpdateResourceItemStatusTip(ResourceCurStatus.VERIFYING)
  elseif 92 <= pictureStatus then
    self:UpdateResourceItemStatusTip(ResourceCurStatus.ILLEGAL)
  end
end

function SceneEditorBackpackItem:RefreshModPkgInfo()
  local item = self.fuiNode
  local data = self._customData.itemData
  local icon = item:getChild("image")
  icon:setVisible(true)
  self:UpdateIncludeDownloadFlagVisible(data.redExFlag)
  self:RefreshItemIcon(icon, data)
  local curlib = self:GetLibrary()
  local redDot = self.fuiNode:getChild("red_dot")
  if curlib == 1 then
    redDot:setVisible(data.redFlag or false)
  else
    redDot:setVisible(false)
  end
  if curlib == 2 then
    local skuInfoCache = GetInst("ResourceService"):GetData("shop", "skuInfoCache")
    local itemStateDef = GetInst("ResourceDataManager").define.itemState
    local uploadedInfo = GetInst("ResourceService"):getOnePluginPackageUploadedInfo(data.resourceID)
    local skuId
    if uploadedInfo and uploadedInfo.use and data.resourceAuthor then
      skuId = string.format("%d_%d", data.resourceAuthor, uploadedInfo.use)
    end
    local skuInfo
    if skuId then
      skuInfo = skuInfoCache[skuId]
    end
    if skuInfo and skuInfo.open == itemStateDef.hide then
      self:UpdateLabelTextStr(GetS(16268))
    elseif data.resourceStatus then
      self:UpdateLabelTextStr(GetInst("SceneEditorResourceUIHelp"):GetPluginStatusStrDef()[data.resourceStatus] or "")
    else
      self:UpdateLabelTextStr()
    end
    local labelBgUrl = "ui://common/label_information_green"
    if type(data.resourceStatus) == "number" and data.resourceStatus > PluginPackageFlag.LOCAL then
      if data.resourceStatus == PluginPackageFlag.DOWNLOAD then
        labelBgUrl = "ui://common/label_information_download"
      else
        labelBgUrl = "ui://common/label_information_share"
      end
    end
    local labelBgVisible = data.resourceStatus ~= PluginPackageFlag.LOCAL
    self:UpdateLabelBgVisible(labelBgVisible, labelBgUrl)
    self:UpdateResourceSizeStr()
    self:UpdateImportUIVisible(data.import)
  else
    self:UpdateLabelTextStr("")
    self:UpdateLabelBgVisible(false, "")
    self:UpdateResourceSizeStr()
    self:UpdateImportUIVisible(false)
  end
  self:UpdateAuthorNameStr()
end

function SceneEditorBackpackItem:RefreshCustomModPlgStatus()
  local data = self._customData.itemData
  if self.fuiNode == nil or not data then
    return
  end
  local pkgTips = self.fuiNode:getChild("tip_text")
  if pkgTips then
    pkgTips:setVisible(false)
    if data.isDowing then
      pkgTips:setVisible(true)
      pkgTips:setText(GetS(16224))
    elseif data.isUploading then
      pkgTips:setVisible(true)
      pkgTips:setText(GetS(33199))
    end
  end
end

function SceneEditorBackpackItem:RefreshOfficialBuffIcon()
  local createItem = self.fuiNode
  local data = self._customData.itemData
  local itemIcon = createItem:getChild("icon_item")
  self:RefreshItemIcon(itemIcon, data)
  self:RefreshSourceColorState()
  self:UpdateUiBkg(data)
  if data and data.isSingleSelect then
    self:RefreshSingleCheckStatus(data.isSingleSelect)
  end
end

function SceneEditorBackpackItem:RefreshOfficialFurnaceIcon()
  local createItem = self.fuiNode
  local data = self._customData.itemData
  self:UpdateIconStatusVisible(false)
  local itemIcon = createItem:getChild("icon_item")
  self:RefreshItemIcon(itemIcon, data)
  self:RefreshSourceColorState()
  self:UpdateUiBkg(data)
  if data and data.isSingleSelect then
    self:RefreshSingleCheckStatus(data.isSingleSelect)
  end
end

function SceneEditorBackpackItem:RefreshOfficialCraftIcon()
  local createItem = self.fuiNode
  local data = self._customData.itemData
  self:UpdateIconStatusVisible(false)
  local itemIcon = createItem:getChild("icon_item")
  self:RefreshItemIcon(itemIcon, data)
  self:RefreshSourceColorState()
  self:UpdateUiBkg(data)
  if data and data.isSingleSelect then
    self:RefreshSingleCheckStatus(data.isSingleSelect)
  end
end

function SceneEditorBackpackItem:RefreshNpcIcon()
  local createItem = self.fuiNode
  local data = self._customData.itemData
  self:UpdateIconStatusVisible(false)
  local itemIcon = createItem:getChild("icon_item")
  self:RefreshItemIcon(itemIcon, data)
  self:RefreshSourceColorState()
  self:UpdateUiBkg(data)
  if data and data.isSingleSelect then
    self:RefreshSingleCheckStatus(data.isSingleSelect)
  end
end

function SceneEditorBackpackItem:RefreshCustomModelIcon()
  local createItem = self.fuiNode
  local data = self._customData.itemData
  if data.needDownload then
    self:UpdateResourceItemStatusTip(ResourceCurStatus.UNDOWNLOAD)
  else
    local itemIcon = createItem:getChild("icon_item")
    self:RefreshItemIcon(itemIcon, data)
  end
  if GetInst("ResourceCenterDataManager"):IsResourceInBanResList(data.resId) then
    self:UpdateResourceItemStatusTip(ResourceCurStatus.ILLEGAL)
  end
  self:UpdateIncludeDownloadFlagVisible(data.resourceStatus == CANNOT_UPLOAD_STATUS)
  self:UpdateIconStatusVisible(true)
  self:RefreshSourceColorState()
  if data and data.isSingleSelect then
    self:RefreshSingleCheckStatus(data.isSingleSelect)
  end
end

function SceneEditorBackpackItem:RefreshCustomActionIcon()
  local item = self.fuiNode
  local data = self._customData.itemData
  if data.needDownload then
    self:UpdateResourceItemStatusTip(ResourceCurStatus.UNDOWNLOAD)
  else
    local itemIcon = item:getChild("icon_item")
    self:RefreshItemIcon(itemIcon, data)
  end
  local isUploaded = GetInst("SceneEditorResourceUIHelp"):IsSelfMotionUpload(data.resType, data.fileName)
  local iconStatus = item:getChild("icon_status")
  if not iconStatus then
    return
  end
  if isUploaded then
    iconStatus:setVisible(true)
    iconStatus:setURL("ui://common/icon_onshelves")
  else
    iconStatus:setVisible(false)
  end
  self:RefreshSourceColorState()
  if GetInst("ResourceLibDataManager"):IsMotionViolation(data.fileName) then
    self:UpdateResourceItemStatusTip(ResourceCurStatus.ILLEGAL)
  end
  if data and data.isSingleSelect then
    self:RefreshSingleCheckStatus(data.isSingleSelect)
  end
end

function SceneEditorBackpackItem:RefreshCustomPictureIcon()
  local item = self.fuiNode
  local data = self._customData.itemData
  local icon = item:getChild("icon_item")
  self:UpdateIconStatusVisible(false)
  self:RefreshItemIcon(icon, data)
  self:RefreshSourceColorState()
  self:UpdatePictureStatus()
  if data and data.isSingleSelect then
    self:RefreshSingleCheckStatus(data.isSingleSelect)
  end
end

function SceneEditorBackpackItem:RefreshCustomAudioIcon()
  local item = self.fuiNode
  local data = self._customData.itemData
  local icon = item:getChild("icon_item")
  self:RefreshItemIcon(icon, data)
  self:RefreshSourceColorState()
  if data.needDownload then
    self:UpdateResourceItemStatusTip(ResourceCurStatus.UNDOWNLOAD)
  end
  if data and data.isSingleSelect then
    self:RefreshSingleCheckStatus(data.isSingleSelect)
  end
  if data.needDownload then
    return
  end
  local code = 0
  if data.resType == CUSTOM_MIDI_TYPE then
    local midiAudioInfo = GetInst("ResourceDataManager"):GetMidiItemById(data.resourceID)
    if midiAudioInfo == nil then
      return
    end
    code = GetInst("ResourceDataManager"):GetServerCheckResult(midiAudioInfo.open_svr, midiAudioInfo.open_svr_msg)
  else
    local soundAudioInfo = GetInst("ResourceDataManager"):GetCustomAudioItemById(data.resourceID)
    if not soundAudioInfo then
      return
    end
    if soundAudioInfo.open_svr then
      code = GetInst("ResourceDataManager"):GetServerCheckResult(soundAudioInfo.open_svr, soundAudioInfo.open_svr_msg)
    else
      code = 1
    end
  end
  if code == 0 then
    self:UpdateResourceItemStatusTip(ResourceCurStatus.VERIFYING)
  elseif code == 2 then
    self:UpdateResourceItemStatusTip(ResourceCurStatus.ILLEGAL)
  elseif code == 3 then
    self:UpdateResourceItemStatusTip(ResourceCurStatus.VERIFALL)
  end
end

function SceneEditorBackpackItem:RefreshBluePrintIcon()
  local item = self.fuiNode
  local data = self._customData.itemData
  local icon = item:getChild("icon_item")
  local isUploaded = data.canCancelUpload
  local iconStatus = item:getChild("icon_status")
  if not iconStatus then
    return
  end
  if isUploaded then
    iconStatus:setVisible(true)
    iconStatus:setURL("ui://common/icon_onshelves")
  else
    iconStatus:setVisible(false)
  end
  self:RefreshItemIcon(icon, data)
end

function SceneEditorBackpackItem:IsShowNewUITips()
  local itemData = self._customData.itemData
  if itemData == nil or itemData.firstClassify == nil then
    return false
  end
  if itemData.firstClassify >= 5 then
    return true
  end
  local curLibType = GetInst("ResourceLibDataManager"):GetLibrary()
  local libraryType = GetInst("ResourceLibDataManager"):GetLibraryTypeConfig()
  return curLibType == libraryType.RES
end

function SceneEditorBackpackItem:SetMTipsInfo(grid_index, itemId)
  if self:IsShowNewUITips() then
    local itemData = self._customData.itemData
    self:HideMTipsInfo()
    local resourceName = itemData.resourceName
    if CUSTOM_PIC_TYPE ~= itemData.resType and itemData.needDownload == true then
      resourceName = GetS(300052)
    end
    local params = {
      name = resourceName,
      type = itemData.firstClassifyString,
      desc = itemData.resourceDesc,
      node = self.fuiNode
    }
    if itemData.firstClassify == SceneEditorResourceDef.firstClassType.object then
      params.desc = GetS(300284)
    end
    GetInst("MiniUIManager"):OpenUI("ResItemTips", "miniui/miniworld/ugc_sceneeditor", "ResItemTipsAutoGen", params)
    local ctrl = GetInst("MiniUIManager"):GetCtrl("ResItemTips")
    if ctrl then
      local icon = ctrl:GetTipsIcon()
      self:RefreshItemIcon(icon, itemData)
    end
  else
    self.super.SetMTipsInfo(self, grid_index, itemId)
  end
end

function SceneEditorBackpackItem:OnTouchBegin_PC(obj, context)
  self.touchBeginX = context:getInput():getX()
  self.touchBeginY = context:getInput():getY()
  self.moveLongDist = false
  self.editOpProcessed = false
  self.touchHold = false
  self:RegisterTouchBeginUpdate()
end

function SceneEditorBackpackItem:OnTouchMove_PC(obj, context)
  local deltaY = math.abs(context:getInput():getY() - self.touchBeginY)
  if deltaY > self.touchMoveDeltaMax then
    self:ProcessMouseLeave_PC()
    self.moveLongDist = true
    context:uncaptureTouch()
  elseif not self.moveLongDist and self:IsMTipsInfoShown() then
    local clientId = self:GetItemID()
    if clientId < 0 then
      return
    end
    self:MoveMTips(deltaY)
  end
end

function SceneEditorBackpackItem:OnTouchEnd_PC(obj, context, notPick)
  self.touchBeginX = nil
  self.touchBeginY = nil
  if self.moveLongDist then
    self.moveLongDist = false
    return
  end
  if self.touchHold then
    return
  else
    self:UnRegisterTouchBeginUpdate()
  end
  local itemData = self._customData.itemData
  if itemData == nil then
    return
  end
  if self._customData.justShow then
    return
  end
  local itemId = self:GetItemID(true)
  if self:SelectThisItem() then
    if GetInst("UGCCommon") then
      GetInst("UGCCommon"):StandReportEventUGCResourcePool("RESOURCE_BACKPACK_ITEMOPERATION", "Tick", "click", {standby1 = itemId})
    end
    return
  end
  local isRightButtonDown = self:GetMouseButton(context) == 1
  local pcCtrl = CurMainPlayer:getPCControl()
  local shiftpressed = false
  if pcCtrl then
    shiftpressed = pcCtrl:GetKey(InputKeyCode.SDLK_SHIFT)
  end
  self:RefreshSingleCheckStatus(true)
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.single_check_item_data, {
    item = self.fuiNode,
    data = self._customData.itemData
  })
  if GetInst("UGCCommon") then
    GetInst("UGCCommon"):StandReportEventUGCResourcePool("RESOURCE_BACKPACK_ITEMOPERATION", "Selected", "click", {standby1 = itemId})
  end
  if self.listScrolling then
    return
  end
  self:DownloadResource(itemData)
  if itemData.className == "ResourceCenterDataManager" then
    if GetInst("ResourceCenterDataManager"):IsResourceInBanResList(itemData.resId) then
      ShowGameTips(GetS(16359), 3)
      return
    end
    if self:IsMultiPlayer() then
      ShowGameTips(GetS(16149), 3)
      return
    end
  end
  if itemData.firstClassify == 13 then
    local pictureStatus, str = self:GetPictureStatus()
    if pictureStatus and str and 92 <= pictureStatus then
      ShowGameTips(str, 3)
      return
    end
  end
  if itemData.isNew and GetInst("ResourceLibDataManager"):IsResourceNew(itemId) then
    self:UpdateNewFlagVisible(false)
    GetInst("ResourceLibDataManager"):RemoveNewResourceTag(itemData.page, itemData.firstClassify, itemData.secondClassify, itemId)
  end
  if not notPick then
    if itemData.iconClick == 0 then
      if isRightButtonDown then
        if 0 < itemData.editAble then
          self:HideTips(true)
          self:EditSelectItem()
          self.editOpProcessed = true
        else
          if itemData.firstClassify == 4 then
            ShowGameTips(GetS(300050), 3)
          else
          end
        end
      end
    elseif itemData.iconClick == 1 and 0 < itemData.editAble then
      self:HideTips(true)
      self:EditSelectItem()
      self.editOpProcessed = true
    end
  end
end

function SceneEditorBackpackItem:OnMouseEnter_PC(obj, context)
  self:RegisterEnterUpdate()
  if GetInst("MiniUIManager"):IsShown("newItemTipsFrameAutoGen") and GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame").altKeyDown then
    return
  end
  local itemData = self._customData.itemData
  if itemData and itemData.shortcutBars == 1 and not GetInst("ResourceCenterDataManager"):IsResourceInBanResList(itemData.resId) then
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.mouse_enter_item, {
      itemID = self:GetItemID()
    })
  else
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.mouse_enter_item, {itemID = nil})
  end
end

function SceneEditorBackpackItem:OnMouseLeave_PC(obj, context)
  self:ProcessMouseLeave_PC()
end

function SceneEditorBackpackItem:OnEnterUdpate_PC(dtime)
  if 0.4 < dtime then
    if GetInst("MiniUIManager"):IsShown("newItemTipsFrameAutoGen") and GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame").altKeyDown then
      return
    end
    self:SetMTipsInfo(0, self:GetItemID())
    self:UnRegisterEnterUpdate()
  end
end

function SceneEditorBackpackItem:OnTouchBegin_Mobile(obj, context)
  self.touchHold = false
  self:RegisterTouchBeginUpdate()
  self.touchBeginX = context:getInput():getX()
  self.touchBeginY = context:getInput():getY()
  self.moveLongDist = false
end

function SceneEditorBackpackItem:OnTouchMove_Mobile(obj, context)
  local deltaY = math.abs(context:getInput():getY() - self.touchBeginY)
  if deltaY > self.touchMoveDeltaMax then
    self.touchHold = false
    self:UnRegisterTouchBeginUpdate()
    self.moveLongDist = true
  end
end

function SceneEditorBackpackItem:OnTouchEnd_Mobile(obj, context)
end

function SceneEditorBackpackItem:OnTouchUpdate_Mobile(dtime)
  if 0.6 < dtime then
    self.touchHold = true
    self:UnRegisterTouchBeginUpdate()
    if not self:IsMousePickItem() and self.touchHold then
      GetInst("SceneEditorResourceUIHelp"):StartManage()
      self:SelectThisItem()
      GetClientInfo():vibrate(10)
      if GetInst("UGCCommon") then
        GetInst("UGCCommon"):StandReportEventUGCResourcePool("RESOURCE_BACKPACK_ITEMOPERATION", "-", "view")
      end
    end
  end
end

function SceneEditorBackpackItem:OnClick_Mobile(obj, context, notPick)
  local itemData = self._customData.itemData
  if itemData == nil then
    return
  end
  if self.moveLongDist then
    self.moveLongDist = false
    return
  end
  if self.touchHold then
    return
  else
    self:UnRegisterTouchBeginUpdate()
  end
  if self._customData.justShow then
    return
  end
  local itemId = self:GetItemID(true)
  if self:SelectThisItem() then
    if GetInst("UGCCommon") then
      GetInst("UGCCommon"):StandReportEventUGCResourcePool("RESOURCE_BACKPACK_ITEMOPERATION", "Tick", "click", {standby1 = itemId})
    end
    return
  end
  local isPrevSingleSelect = itemData.isSingleSelect
  self:RefreshSingleCheckStatus(true)
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.single_check_item_data, {
    item = self.fuiNode,
    data = self._customData.itemData
  })
  if GetInst("UGCCommon") then
    GetInst("UGCCommon"):StandReportEventUGCResourcePool("RESOURCE_BACKPACK_ITEMOPERATION", "Selected", "click", {standby1 = itemId})
  end
  if itemData.needDownload then
    GetInst("ResourceCenterDataManager"):DownModelAndMotions({itemData})
  end
  if itemData.firstClassify == 13 then
    local pictureStatus, str = self:GetPictureStatus()
    if pictureStatus and str and 92 <= pictureStatus then
      ShowGameTips(str, 3)
      return
    end
  end
  if not notPick then
    if itemData.iconClick == 0 then
      if 0 < itemData.editAble and isPrevSingleSelect then
        self:HideTips()
        self:EditSelectItem()
      end
    elseif itemData.iconClick == 1 and 0 < itemData.editAble then
      self:HideTips(true)
      self:EditSelectItem()
    end
  end
  if self:IsShowNewUITips() then
    GetInst("MiniUIManager"):GetCtrl("SceneEditorResourceMainFrame"):ShowCenterTips(itemData.resourceName, function()
      GetInst("MiniUIManager"):OpenUI("ResItemTipsMobile", "miniui/miniworld/ugc_sceneeditor", "ResItemTipsMobileAutoGen", {
        name = itemData.resourceName,
        type = itemData.firstClassifyString,
        desc = itemData.resourceDesc
      })
      local ctrl = GetInst("MiniUIManager"):GetCtrl("ResItemTipsMobile")
      if ctrl then
        local icon = ctrl:GetTipsIcon()
        self:RefreshItemIcon(icon, itemData)
      end
    end)
  elseif type(itemId) == "number" then
    local itemDef = ItemDefCsv:get(itemId)
    UpdateTipsFrame(itemDef.Name, 1, itemId, -1, "OldUITipsHackItem")
    if itemData.isNew and GetInst("ResourceLibDataManager"):IsResourceNew(itemId) then
      self:UpdateNewFlagVisible(false)
      GetInst("ResourceLibDataManager"):RemoveNewResourceTag(itemData.page, itemData.firstClassify, itemData.secondClassify, itemId)
    end
  end
end

function SceneEditorBackpackItem:GetItemID(isCopy)
  if self.fuiNode == nil then
    print("error", self._nodeNum, debug.traceback())
  end
  local itemData = self._customData.itemData
  if itemData and itemData.firstClassify == 11 and itemData.fileName and itemData.resType and itemData.resId then
    local id = GetInst("ResourceCenterDataManager"):GetResourceItemId(itemData.fileName, itemData.resType, itemData.resId, itemData.secondClassify, isCopy)
    if 0 < id then
      return id
    end
  end
  local cData = self.fuiNode:getCustomData()
  if type(cData) == "table" then
    return cData.itemId
  end
  return 1
end

function SceneEditorBackpackItem:ProcessMouseLeave_PC()
  self:UnRegisterTouchBeginUpdate()
  self:UnRegisterEnterUpdate()
  if GetInst("MiniUIManager"):IsShown("newItemTipsFrameAutoGen") and GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame").altKeyDown then
    return
  end
  CurSelectGridIndex = -1
  self:HideTips(true)
  local itemData = self._customData.itemData
  if itemData then
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.mouse_enter_item, {itemID = nil})
  end
end

function SceneEditorBackpackItem:UpdateManageOption()
  local lib = GetInst("ResourceLibDataManager"):GetLibrary()
  local itemData = self._customData.itemData
  itemData.manage = SceneEditorResourceDef:GetManage(itemData, GetInst("ResourceLibDataManager"):GetLibrary())
end

function SceneEditorBackpackItem:CanBeManage()
  local itemData = self._customData.itemData
  if not itemData then
    return false
  end
  return itemData.manage and #itemData.manage > 0
end

function SceneEditorBackpackItem:SelectThisItem()
  local itemData = self._customData.itemData
  if not (itemData and itemData.mainListIdx) or self._customData.justShow then
    return false
  end
  local openStatus = GetInst("SceneEditorResourceUIHelp"):GetManageModelStatus()
  itemData.manage = SceneEditorResourceDef:GetManage(itemData, GetInst("ResourceLibDataManager"):GetLibrary())
  if openStatus and self:CanBeManage() then
    if self:IsMultiPlayer() then
      ShowGameTips(GetS(300013), 3)
      return true
    end
    if self:IsSinglePlayerOthersMap() then
      ShowGameTips(GetS(300015), 3)
      return true
    end
    itemData.beMultiSelect = not itemData.beMultiSelect
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.manage_select_data, {
      data = self._customData.itemData
    })
    self:RefreshSelectStatus()
    return true
  end
end

function SceneEditorBackpackItem:RefreshSelectStatus()
  local itemData = self._customData.itemData
  if self._customData.justShow then
    return
  end
  local createItem = self.fuiNode
  local bg = createItem:getChild("selectBg")
  local dot = createItem:getChild("selectDot")
  local openStatus = GetInst("SceneEditorResourceUIHelp"):GetManageModelStatus()
  if bg and dot then
    bg:setVisible(false)
    dot:setVisible(false)
    if self._customData.importFromMap or openStatus and self:CanBeManage() then
      bg:setVisible(true)
      if itemData.beMultiSelect then
        dot:setVisible(true)
      end
    end
  end
end

function SceneEditorBackpackItem:GetLibrary()
  return self._customData.libID
end

function SceneEditorBackpackItem:CleanItemUIState()
  if self.fuiNode == nil then
    return
  end
  local ui_bkg = self.fuiNode:getChild("img_bkg")
  local unlockProg = self.fuiNode:getChild("progb_Unlock")
  local ban = self.fuiNode:getChild("Ban")
  local grayBg = self.fuiNode:getChild("img_grayMark")
  local redTag = self.fuiNode:getChild("RedTag")
  local check = self.fuiNode:getChild("img_check")
  local lock = self.fuiNode:getChild("Lock")
  local color = self.fuiNode:getChild("img_color")
  local editableIcon = self.fuiNode:getChild("EditableTag")
  local notDownloadedFlag = self.fuiNode:getChild("img_notDownloaded")
  local notDownloadedMask = self.fuiNode:getChild("img_notDownloadedMark")
  local pkgTips = self.fuiNode:getChild("tip_text")
  self:UpdateIconStatusVisible(false)
  if unlockProg then
    unlockProg:setVisible(false)
  end
  if ban then
    ban:setVisible(false)
  end
  self:UpdateNewFlagVisible(false)
  if redTag then
    redTag:setVisible(false)
  end
  if check then
    check:setVisible(false)
  end
  if color then
    color:setVisible(false)
  end
  if grayBg then
    grayBg:setVisible(false)
  end
  if editableIcon then
    editableIcon:setVisible(false)
  end
  if lock then
    lock:setVisible(false)
  end
  if notDownloadedFlag then
    notDownloadedFlag:setVisible(false)
  end
  if notDownloadedMask then
    notDownloadedMask:setVisible(false)
  end
  if pkgTips then
    pkgTips:setVisible(false)
  end
  self:UpdateUiBkg()
  self:UpdateIncludeDownloadFlagVisible(false)
  self:UpdateIconItemVisible(true)
  self:RefreshSelectStatus()
end

function SceneEditorBackpackItem:RefreshSingleCheckStatus(checkState)
  local itemData = self._customData.itemData
  if itemData == nil then
    return
  end
  if self._customData.justShow then
    return
  end
  if self._customData.importFromMap then
    return
  end
  itemData.isSingleSelect = checkState
  local createItem = self.fuiNode
  local check = createItem:getChild("img_check")
  if check then
    check:setVisible(checkState)
  end
  local editableIcon = createItem:getChild("EditableTag")
  if editableIcon then
    if checkState and itemData.editAble > 0 and itemData.editType and 0 < itemData.editType then
      editableIcon:setVisible(true)
    else
      editableIcon:setVisible(false)
    end
  end
  if not itemData.isSingleSelect then
    self:DealScrollTextAlign()
  end
end

local COLOREDEF = {
  [1] = {
    r = 72,
    g = 180,
    b = 59
  },
  [2] = {
    r = 224,
    g = 99,
    b = 255
  },
  [3] = {
    r = 255,
    g = 151,
    b = 39
  },
  [4] = {
    r = 65,
    g = 179,
    b = 222
  }
}

function SceneEditorBackpackItem:RefreshSourceColorState()
  local itemData = self._customData.itemData
  if not itemData then
    return
  end
  local color = self.fuiNode:getChild("img_color")
  if color then
    color:setVisible(true)
    local tempIsBan = itemData.isBan
    if itemData.uuid == nil and type(itemData.resourceID) == "number" then
      tempIsBan = CheckAllServerBan(itemData.resourceID) and AccountManager:getMultiPlayer() > 0
    end
    if not (not self:IsMultiPlayer() and not self:IsSinglePlayerOthersMap() and itemData.editType) or 0 >= itemData.editType or tempIsBan then
      color:setColor({
        r = 128,
        g = 128,
        b = 128
      })
    else
      color:setColor(COLOREDEF[itemData.colorId or 1])
    end
  end
end

function SceneEditorBackpackItem:RefreshSourceName(firstClassify)
  local itemData = self._customData.itemData
  if not itemData then
    return
  end
  local name = self.fuiNode:getChild("name") or self.fuiNode:getChild("bottom_text")
  local nameTxt = itemData.resourceName or ""
  if itemData.colorId ~= 1 then
    local isDisableNumber = true
    if firstClassify then
      isDisableNumber = firstClassify ~= 10 and firstClassify ~= 5
    end
    nameTxt = DefMgr:filterString(nameTxt, isDisableNumber)
  end
  if name then
    name:setText(nameTxt)
  end
  if self.widget.name then
    self.widget.name:setText(nameTxt)
    self:DealScrollTextAlign()
  end
end

function SceneEditorBackpackItem:DealScrollText()
  if not self._customData or not self._customData.itemData then
    return
  end
  if self._customData.itemData.isSingleSelect and self.widget.scrollListItem then
    local width = self.widget.scrollListItem:getWidth()
    local listwidth = self.widget.scrollList:getWidth()
    if width < listwidth then
      return
    end
    if self.scrollTextTime > 0 then
      self.scrollTextTime = self.scrollTextTime - 1
      return
    end
    local pos = self.widget.scrollListItem:getPosition()
    local x = pos.x
    if self.scrollTextDirection == 0 then
      x = pos.x - self.scrollTextSpeed
    else
      x = pos.x + self.scrollTextSpeed
    end
    if x <= listwidth - width then
      self.scrollTextDirection = 1
      self.scrollTextTime = 15
      x = listwidth - width
    elseif 0 <= x then
      self.scrollTextDirection = 0
      self.scrollTextTime = 15
      x = 0
    end
    self.widget.scrollListItem:setPosition(x, pos.y)
  end
end

function SceneEditorBackpackItem:DealScrollTextAlign()
  if self.widget.scrollListItem then
    self.widget.scrollListItem:setPosition(0, 0)
    local width = self.widget.scrollListItem:getWidth()
    local listwidth = self.widget.scrollList:getWidth()
    if width < listwidth then
      if 1 ~= self.widget.scrollList:getAlign() then
        self.widget.scrollList:setAlign(1)
      end
    else
      if 0 ~= self.widget.scrollList:getAlign() then
        self.widget.scrollList:setAlign(0)
      end
      self.scrollTextSpeed = 1 * width / listwidth
    end
  end
end

function SceneEditorBackpackItem:RefreshSourceForbidden()
  local itemData = self._customData.itemData
  if not itemData then
    return
  end
  local tempIsBan = itemData.isBan
  if itemData.uuid == nil and type(itemData.resourceID) == "number" then
    tempIsBan = CheckAllServerBan(itemData.resourceID) and AccountManager:getMultiPlayer() > 0
  end
  local istrue = tempIsBan or false
  local ban = self.fuiNode:getChild("Ban")
  if ban then
    ban:setVisible(istrue)
  end
  local curLib = GetInst("ResourceLibDataManager"):GetLibrary()
  local libTypeConfig = GetInst("ResourceLibDataManager"):GetLibraryTypeConfig()
  if not istrue and itemData.page == 1 and curLib == libTypeConfig.MAP then
    istrue = itemData.needUnlock
  end
  local grayMarkfg = self.fuiNode:getChild("img_grayMark")
  if grayMarkfg then
    grayMarkfg:setVisible(istrue)
  end
  local forbiddenbkg = self.fuiNode:getChild("forbidden_bkg")
  local forbiddenicon = self.fuiNode:getChild("forbidden_icon")
  if forbiddenbkg and forbiddenicon then
    forbiddenbkg:setVisible(istrue)
    forbiddenicon:setVisible(istrue)
  end
end

function SceneEditorBackpackItem:EditSelectItem()
  if self:IsMultiPlayer() then
    ShowGameTips(GetS(300012), 3)
    return
  end
  local forcesingle = false
  if UGCLuaMgr then
    forcesingle = UGCLuaMgr:IsInternalUgcTest()
  end
  if self:IsSinglePlayerOthersMap() and not forcesingle then
    ShowGameTips(GetS(300014), 3)
    return
  end
  local itemData = self._customData.itemData
  if not itemData then
    return
  end
  local tempIsBan = itemData.isBan
  if itemData.uuid == nil and type(itemData.resourceID) == "number" then
    tempIsBan = CheckAllServerBan(itemData.resourceID) and AccountManager:getMultiPlayer() > 0
  end
  if itemData.editType and 0 >= itemData.editType or tempIsBan then
    ShowGameTips(GetS(300050), 3)
    return
  end
  local param = {
    type = EditType[itemData.firstClassify],
    id = itemData.resourceID,
    library = self:GetLibrary(),
    uuid = itemData.uuid or ""
  }
  if param.type == "actor" then
    if itemData.InvolvedID then
      param.id = itemData.InvolvedID
    else
      param.id = math.floor(itemData.resourceID % 10000)
    end
  elseif param.type == "modpkg" then
    param.status = itemData.resourceStatus
    param.color = itemData.colorId
  end
  GetInst("PluginDataManager"):SetEditorFlag(1)
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.objectOperate.obj_operate_edit, param)
  local itemId = self:GetItemID(true)
  if GetInst("UGCCommon") then
    GetInst("UGCCommon"):StandReportEventUGCResourcePool("RESOURCE_BACKPACK_ITEMOPERATION", "Edit", "click", {standby1 = itemId})
  end
end

function SceneEditorBackpackItem:UpdateUiBkg(itemData)
  if self.fuiNode == nil then
    return
  end
  local imgBkg = self.fuiNode:getChild("img_bkg")
  if not imgBkg then
    return
  end
  if not itemData then
    imgBkg:setURL("ui://ugc_sceneeditor/img_icon_lignt")
    return
  end
  local copyid = itemData.CopyID or itemData.copyID
  if 0 < copyid then
    imgBkg:setURL("ui://common/img_icon_lignt_y")
  elseif itemData.uuid then
    imgBkg:setURL("ui://common/img_icon_lignt_dark")
  else
    imgBkg:setURL("ui://ugc_sceneeditor/img_icon_lignt")
  end
end

function SceneEditorBackpackItem:UpdateNeedUnLockUI(itemCsvInfo)
  local itemData = self._customData.itemData
  if not (self.fuiNode ~= nil and itemData) or not itemCsvInfo then
    return
  end
  if not itemCsvInfo.InvolvedID or not itemData.chipNum then
    return
  end
  local unlockProg = self.fuiNode:getChild("progb_Unlock")
  local grayMark = self.fuiNode:getChild("img_grayMark")
  local lock = self.fuiNode:getChild("Lock")
  if not (unlockProg and grayMark) or not lock then
    return
  end
  unlockProg:setVisible(true)
  grayMark:setVisible(true)
  if not AccountManager or not AccountManager.getAccountData then
    return
  end
  local accountData = AccountManager:getAccountData()
  if not accountData or not accountData.getAccountItemNum then
    return
  end
  local hasNum = accountData:getAccountItemNum(itemCsvInfo.InvolvedID)
  if hasNum <= 0 then
    lock:setVisible(false)
    unlockProg:setVisible(false)
    return
  end
  local needNum = itemData.chipNum
  unlockProg:setMax(needNum)
  unlockProg:setValue(hasNum)
  lock:setVisible(false)
end

function SceneEditorBackpackItem:UpdateNewFlagVisible(visible)
  if type(visible) ~= "boolean" then
    return
  end
  if self.fuiNode == nil then
    return
  end
  local newTag = self.fuiNode:getChild("NewTagText")
  local newTagBG = self.fuiNode:getChild("NewTagBG")
  if not newTag or not newTagBG then
    return
  end
  if visible then
    newTag:setVisible(true)
    newTagBG:setVisible(true)
  else
    newTag:setVisible(false)
    newTagBG:setVisible(false)
  end
end

function SceneEditorBackpackItem:UpdateImportUIVisible(visible)
  if self.fuiNode == nil then
    return
  end
  local useBkg = self.fuiNode:getChild("use_bkg")
  local useIcon = self.fuiNode:getChild("use_icon")
  if not useBkg or not useIcon then
    return
  end
  useBkg:setVisible(visible or false)
  useIcon:setVisible(visible or false)
end

function SceneEditorBackpackItem:UpdateLabelBgVisible(visible, url)
  if self.fuiNode == nil then
    return
  end
  if type(visible) ~= "boolean" then
    return
  end
  local labelBg = self.fuiNode:getChild("label_bg")
  if not labelBg then
    return
  end
  labelBg:setVisible(visible)
  if url then
    labelBg:setURL(url)
  end
end

function SceneEditorBackpackItem:UpdateLabelTextStr(str)
  if self.fuiNode == nil then
    return
  end
  local labelStatus = self.fuiNode:getChild("label_text")
  if not labelStatus then
    return
  end
  if str == nil then
    labelStatus:setText("")
    return
  end
  labelStatus:setText(str)
end

function SceneEditorBackpackItem:UpdateAuthorNameStr()
  local itemData = self._customData.itemData
  if self.fuiNode == nil or not itemData then
    return
  end
  local authorName = self.fuiNode:getChild("message_author")
  if not authorName then
    return
  end
  authorName:setText(itemData.resourceAuthorName or "")
end

function SceneEditorBackpackItem:UpdateResourceSizeStr()
  local itemData = self._customData.itemData
  if self.fuiNode == nil or not itemData then
    return
  end
  local pkgSize = self.fuiNode:getChild("message_size")
  if not pkgSize then
    return
  end
  local resourceSize = itemData.resourceSize or 0
  local sizeStr = GetInst("SceneEditorResourceUIHelp"):GetFileSizeString(resourceSize)
  pkgSize:setText(sizeStr)
end

function SceneEditorBackpackItem:UpdateIconStatusVisible(visible)
  local itemData = self._customData.itemData
  if not (self.fuiNode ~= nil and itemData) or type(visible) ~= "boolean" then
    return
  end
  if self._customData.justShow then
    return
  end
  local iconStatus = self.fuiNode:getChild("icon_status")
  if not iconStatus then
    return
  end
  iconStatus:setVisible(visible)
  if visible == false then
    return
  end
  if itemData.resourceStatus == PUBLISHED_STATUS then
    iconStatus:setURL("ui://common/icon_onshelves")
  elseif itemData.resourceStatus == UPLOADED_STATUS then
    iconStatus:setURL("ui://common/icon_pcserver_black")
  elseif itemData.resourceStatus == DOWNLOAD_STATUS then
    iconStatus:setURL("ui://common/icon_download_black")
  elseif itemData.resourceStatus == UPLOADING_STATUS then
    iconStatus:setURL("ui://common/icon_uploading")
  else
    iconStatus:setVisible(false)
  end
end

function SceneEditorBackpackItem:UpdateIncludeDownloadFlagVisible(visible)
  if self.fuiNode == nil or self._customData.justShow then
    return
  end
  if visible == nil then
    visible = false
  end
  if type(visible) ~= "boolean" then
    return
  end
  local includeDownloadFlag = self.fuiNode:getChild("rtag")
  if not includeDownloadFlag then
    return
  end
  includeDownloadFlag:setVisible(visible)
end

function SceneEditorBackpackItem:UpdateResourceItemStatusTip(status)
  if self.fuiNode == nil then
    return
  end
  if not self._customData.itemData or self._customData.justShow then
    return
  end
  local grayBg = self.fuiNode:getChild("img_grayMark")
  local name = self.fuiNode:getChild("name")
  local statusIcon = self.fuiNode:getChild("Ban")
  if not (grayBg and name) or not statusIcon then
    return
  end
  local undownloadStr = GetS(33139)
  local downloadingStr = GetS(16224)
  local illegalStr = GetS(16266)
  local verifyingStr = GetS(16264)
  grayBg:setVisible(true)
  if status == ResourceCurStatus.DOWNLOADING then
    name:setText(downloadingStr)
    self:UpdateIconItemVisible(false)
    if self.widget.name then
      self.widget.name:setText(downloadingStr)
      self:DealScrollTextAlign()
    end
  elseif status == ResourceCurStatus.UNDOWNLOAD then
    name:setText(undownloadStr)
    self:UpdateIconItemVisible(false)
    self:UpdateUnKownFlagVisible(true)
    statusIcon:setVisible(false)
    if self.widget.name then
      self.widget.name:setText(undownloadStr)
      self:DealScrollTextAlign()
    end
  elseif status == ResourceCurStatus.ILLEGAL or status == ResourceCurStatus.VERIFALL then
    local illegalIconPath = "ui://ugc_sceneeditor/image/pic_warning"
    statusIcon:setVisible(true)
    statusIcon:setIcon(illegalIconPath)
  elseif status == ResourceCurStatus.VERIFYING then
    local verifyingIconPath = "ui://ugc_sceneeditor/image/icon_examine"
    statusIcon:setVisible(true)
    statusIcon:setIcon(verifyingIconPath)
  end
end

function SceneEditorBackpackItem:UpdateIconItemVisible(visible)
  if self.fuiNode == nil then
    return
  end
  if visible == nil then
    visible = false
  end
  if type(visible) ~= "boolean" then
    return
  end
  local iconItem = self.fuiNode:getChild("icon_item")
  if not iconItem then
    return
  end
  iconItem:setVisible(visible)
end

function SceneEditorBackpackItem:UpdateUnKownFlagVisible(visible)
  if self.fuiNode == nil then
    return
  end
  if visible == nil then
    visible = false
  end
  if type(visible) ~= "boolean" then
    return
  end
  local unkownFlag = self.fuiNode:getChild("img_notDownloadedMark")
  if not unkownFlag then
    return
  end
  unkownFlag:setVisible(visible)
end

function SceneEditorBackpackItem:IsTheSameData(data)
  local itemData = self._customData.itemData
  if not itemData or not data then
    return false
  end
  return data.firstClassify == itemData.firstClassify and data.secondClassify == itemData.secondClassify and data.resourceID == itemData.resourceID
end

function SceneEditorBackpackItem:EventTab()
  local switch = {
    [SceneEditorResourceDef.event.open_manager_model] = function(eventName, param)
      self:RefreshSelectStatus()
    end,
    [SceneEditorResourceDef.event.close_manager_model] = function(eventName, param)
      local itemData = self._customData.itemData
      if itemData then
        itemData.beMultiSelect = false
        self:RefreshSelectStatus()
      end
    end,
    [SceneEditorResourceDef.event.manage_select_all] = function(eventName, param)
      local itemData = self._customData.itemData
      if itemData and itemData.resourceID and not self._customData.justShow then
        if self.fuiNode:isVisible() and not itemData.beMultiSelect then
          self:SelectThisItem()
        elseif not self.fuiNode:isVisible() and itemData.beMultiSelect then
          self:SelectThisItem()
        end
      end
    end,
    [SceneEditorResourceDef.event.single_check_item] = function(eventName, param)
      if self:IsSearch() ~= param.isSearch then
        return
      end
      local itemData = self._customData.itemData
      if itemData and not self:IsTheSameData(param and param.data) then
        self:RefreshSingleCheckStatus(false)
      end
    end,
    [SceneEditorResourceDef.event.resource_list_scroll_start] = function()
      if GetClientInfo():isPC() then
        self:ProcessMouseLeave_PC()
      end
      self.listScrolling = true
    end,
    [SceneEditorResourceDef.event.resource_list_scroll_end] = function()
      self.listScrolling = false
    end,
    [SceneEditorResourceDef.event.refish_single_itemview] = function(eventName, data)
      if self:IsTheSameData(data) then
        for key, value in pairs(self._customData.itemData) do
          if data[key] == nil then
            data[key] = value
          end
        end
        self._customData.itemData = data
        self:UpdateManageOption()
        self:Refresh()
      end
    end,
    [SceneEditorResourceDef.event.down_upload_doing_refresh] = function(eventName, data)
      if self:IsTheSameData(data) then
        self:RefreshCustomModPlgStatus()
      end
    end,
    [SceneEditorResourceDef.event.refresh_itemview_banstate] = function(eventName, data)
      if not (self._customData and self._customData.itemData) or self._customData.itemData.resourceID == nil then
        return
      end
      local itemId = self._customData.itemData.resourceID
      if data == itemId then
        self._customData.itemData.isBan = CheckAllServerBan(itemId) and AccountManager:getMultiPlayer() > 0
        self:RefreshSourceForbidden()
      end
    end,
    [SceneEditorResourceDef.event.refresh_modpkg_state] = function(eventName, data)
      if not (self._customData and self._customData.itemData) or self._customData.itemData.firstClassify == nil then
        return
      end
      if self._customData.itemData.firstClassify == 10 then
        self:RefreshModPkgInfo()
      end
    end
  }
  return switch
end

function SceneEditorBackpackItem:OnTouchUpdate_PC(dtime)
  if 0.5 < dtime and not self.listScrolling then
    self.touchHold = true
    self:UnRegisterTouchBeginUpdate()
    if not self:IsMousePickItem() and self.touchHold then
      GetInst("SceneEditorResourceUIHelp"):StartManage()
      self:SelectThisItem()
      if GetInst("UGCCommon") then
        GetInst("UGCCommon"):StandReportEventUGCResourcePool("RESOURCE_BACKPACK_ITEMOPERATION", "-", "view")
      end
    end
  end
end

function SceneEditorBackpackItem:IsMousePickItem()
  return ClientBackpack:getGridItem(MOUSE_PICKITEM_INDEX) > 0
end

function SceneEditorBackpackItem:HideTips(dispatchCloseEvent)
  self:UnRegisterEnterUpdate()
  CurSelectGridIndex = -1
  self:HideMTipsInfo()
  if dispatchCloseEvent then
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.resource_item_tips_close)
  end
end

function SceneEditorBackpackItem:IsMultiPlayer()
  if AccountManager and AccountManager:getMultiPlayer() > 0 then
    return true
  end
  return false
end

function SceneEditorBackpackItem:IsSinglePlayerOthersMap()
  if AccountManager then
    local worldDesc = AccountManager:getCurWorldDesc()
    if AccountManager:getMultiPlayer() == 0 and worldDesc and worldDesc.realowneruin ~= AccountManager:getUin() then
      return true
    end
  end
  return false
end

function SceneEditorBackpackItem:IsSearch()
  return self._customData.isSearch
end

function SceneEditorBackpackItem:DownloadResource(itemData)
  if not itemData then
    return
  end
  if CUSTOM_PIC_TYPE == itemData.resType then
    return
  end
  if itemData.needDownload then
    if itemData.resType == CUSTOM_MODEL_TYPE or itemData.resType == ANIMATION_TYPE then
      GetInst("ResourceCenterDataManager"):DownModelAndMotions({itemData})
    elseif itemData.resType == CUSTOM_SOUND_TYPE or itemData.resType == CUSTOM_MIDI_TYPE then
      GetInst("ResourceLibDataManager"):DownloadCustomMusic(itemData)
    end
  end
end

function SceneEditorBackpackItem:OnEditableTagClick(context)
  local itemData = self._customData.itemData
  if itemData == nil then
    return
  end
  if self._customData.justShow then
    return
  end
  if self.listScrolling then
    return
  end
  if self.editOpProcessed then
    self.editOpProcessed = false
    return
  end
  local openStatus = GetInst("SceneEditorResourceUIHelp"):GetManageModelStatus()
  if openStatus and self:CanBeManage() then
    return
  end
  if itemData.iconClick == 0 then
    if 0 < itemData.editAble then
      if self:IsMousePickItem() then
        CurMainPlayer:setItem(0, MOUSE_PICKITEM_INDEX, 0)
      end
      self:HideTips(true)
      self:EditSelectItem()
    end
  elseif itemData.iconClick == 1 and 0 < itemData.editAble then
    self:HideTips(true)
    self:EditSelectItem()
  end
end

function SceneEditorBackpackItem:RefreshOfficialPrefabIcon()
  local item = self.fuiNode
  local itemData = self._customData.itemData
  local icon = item:getChild("icon_item")
  local model = item:getChild("model")
  local bg = item:getChild("img_bkg")
  bg:setColor({
    r = 224,
    g = 233,
    b = 242
  })
  local firstClassify = itemData.firstClassify
  local secondClassify = itemData.secondClassify
  if firstClassify == SceneEditorResourceDef.firstClassType.object then
    if type(itemData.resourceIcon) == "string" and string.startswith(itemData.resourceIcon, "_effects") then
      if icon then
        icon:setVisible(false)
      end
      local effectid = string.sub(itemData.resourceIcon, 9)
      local modelDef = DefMgr:getParticleDef(tonumber(effectid))
      if model and modelDef then
        model:setVisible(true)
        bg:setColor({
          r = 0,
          g = 0,
          b = 0
        })
        local fullPath = GetValidEffectPath(modelDef.EffectName)
        if gFunc_isFileExist(fullPath) then
          model:setLoop(true)
          local modelView = model:getOrInitModelView()
          if modelView then
            local lastname = model:getCustomData()
            if type(lastname) == "string" and lastname ~= "" then
              modelView:deleteBackgroundEffect(lastname)
            end
            model:setCustomData(fullPath)
            modelView:addBackgroundEffect(fullPath, 0, 20, 50)
            item.EffectFullPath = fullPath
            if modelDef.PlayMode ~= 1 and modelDef.Playtime then
              if item.schedulerKey then
                GetInst("MiniUIScheduler"):unreg(item.schedulerKey)
                item.schedulerKey = nil
              end
              item.EffectName = modelDef.EffectName
              item.schedulerKey = GetInst("MiniUIScheduler"):regGloabel(function()
                local model = item:getChild("model")
                if model then
                  local modelView = model:getOrInitModelView()
                  if modelView and item.EffectName then
                    modelView:playBackgroundEffect(fullPath, item.EffectName)
                  end
                end
              end, modelDef.Playtime / 10 + 1, 10000, 0, false)
            elseif item.schedulerKey then
              GetInst("MiniUIScheduler"):unreg(item.schedulerKey)
              item.schedulerKey = nil
            end
            GetInst("MiniUIEventDispatcher"):addEventListener(item, UIEventType_Exit, function()
              if item.schedulerKey then
                GetInst("MiniUIScheduler"):unreg(item.schedulerKey)
                item.schedulerKey = nil
              end
              if item.EffectFullPath then
                local model = item:getChild("model")
                if model then
                  local modelView = model:getOrInitModelView()
                  if modelView then
                    modelView:deleteBackgroundEffect(item.EffectFullPath)
                    item.EffectFullPath = nil
                  end
                end
                local bg = item:getChild("img_bkg")
                if bg then
                  bg:setColor({
                    r = 224,
                    g = 233,
                    b = 242
                  })
                end
              end
            end)
          end
        end
      end
      return
    end
    model:setVisible(false)
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/ugc_icon"
    })
    if GetInst("SceneTreeInterface"):IsOfficialPrefabClassify(secondClassify) then
      if itemData.resourceIcon then
        local prefabIconPath = "ui://ugc_icon/" .. itemData.resourceIcon
        icon:setIcon(prefabIconPath)
      end
    else
      icon:setIcon("ui://ugc_icon/prefabCommon")
      if itemData.owid then
        local mapRes = UGCGetInst("UGCMapResourceMgr"):GetMapResource(itemData.owid)
        if mapRes then
          local info = mapRes:GetResourceInfo(itemData.resourceID)
          if info then
            info:SetGloderIcon(icon)
          end
        end
      else
        local info = UGCGetInst("UGCMapResourceMgr"):GetResourceInfo(itemData.resourceID)
        if info then
          info:SetGloderIcon(icon)
        end
      end
    end
  end
  self:UpdateUiBkg(itemData)
  self:RefreshSourceColorState()
end
