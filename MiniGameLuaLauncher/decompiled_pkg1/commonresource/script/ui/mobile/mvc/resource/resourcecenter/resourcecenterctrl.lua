local ResourceCenterCtrl = Class("ResourceCenterCtrl", ClassList.UIBaseCtrl)
local AllResourceStrIds = {
  16102,
  16108,
  4058,
  101000,
  16159,
  111800,
  16103,
  16104,
  16105,
  16106,
  16107,
  16109
}

function ResourceCenterCtrl:Create(param)
  return ClassList.ResourceCenterCtrl.new(param)
end

function ResourceCenterCtrl:Init(param)
  CheckLoadingResCenterToc()
  self.define.menuTypes = {MAP_MODEL_CLASS, RES_MODEL_CLASS}
  self.define.current_menu = 1
  self.define.default_tab = 1
  if not PLUGIN_PACKAGE_TYPE then
    PLUGIN_PACKAGE_TYPE = 8
  end
  CUSTOM_UI_TYPE = 9
  CUSTOM_SOUND_TYPE = 10
  CUSTOM_PIC_TYPE = 11
  CUSTOM_MIDI_TYPE = 12
  CUSTOM_TRIGGER_TYPE = 14
  self.define.ResourceTypes = {
    CUSTOM_MODEL_TYPE,
    ANIMATION_TYPE,
    PLUGIN_PACKAGE_TYPE,
    CUSTOM_UI_TYPE,
    CUSTOM_SOUND_TYPE,
    CUSTOM_PIC_TYPE,
    BLUE_PRINT_TYPE,
    MECHANICAL_TYPE,
    TEXTURE_TYPE,
    EFFECT_TYPE,
    SOUND_TYPE,
    PROGRAM_TYPE
  }
  self.define.showLabelIndexs = {
    1,
    2,
    3,
    4
  }
  self.define.totalLabelsNum = 6
  self.define.tabStrIds = AllResourceStrIds
  self.define.ResourceTabTitles = {
    {
      20410,
      20413,
      20415,
      20416,
      20417,
      20414
    },
    {
      20410,
      20412,
      20411
    },
    {20410},
    {20410},
    {20410},
    {20410},
    {20410},
    {20410},
    {20410},
    {20410}
  }
  self.define.current_tab = 1
  self.define.CustomResourceTypes = {
    FULLY_CUSTOM_MODEL = 1,
    ACTOR_CUSTOM_MODEL = 2,
    SINGLE_CUSTOM_MODEL = 3,
    PACKING_FULLY_CUSTOM_MODEL = 4,
    IMPORT_CUSTOM_MODEL = 5
  }
  self.define.current_labels = {1, 1}
  self.define.current_folder = 1
  self.define.foldersTable = {}
  self.define.current_show_resources = {}
  self.define.manageState = 0
  self.define.selected_resources = {}
  self.define.show_detail_resource_index = 0
  self.define.detail_child_index = 0
  self.define.can_move_resources = {}
  self.define.can_delete_resources = {}
  self.define.can_upload_resources = {}
  self.define.can_cancel_upload_resources = {}
  self.define.can_download_resources = {}
  self.define.mapNewAddModel = {}
  self.define.upload_queue = {}
  self.define.current_upload_file = ""
  self.define.download_queue = {}
  self.define.current_download_file = ""
  self.define.cancel_upload_queue = {}
  self.define.current_cancel_upload_file = ""
  self.define.single_animation_cfg = {
    [g_enum_comm.MotionType.CUSTOM] = {
      nameID = 12583,
      icon = "icon_act_default"
    },
    [g_enum_comm.MotionType.STAND] = {
      nameID = 12515,
      icon = "icon_act_walk"
    },
    [g_enum_comm.MotionType.RUN] = {
      nameID = 12516,
      icon = "icon_act_run"
    },
    [g_enum_comm.MotionType.LIE_DOWN] = {
      nameID = 12517,
      icon = "icon_act_lie"
    },
    [g_enum_comm.MotionType.SIT_DOWN] = {
      nameID = 12518,
      icon = "icon_act_set"
    },
    [g_enum_comm.MotionType.SWIMMING] = {
      nameID = 12519,
      icon = "icon_act_swim"
    },
    [g_enum_comm.MotionType.ATTACK] = {
      nameID = 12520,
      icon = "icon_act_atk"
    },
    [g_enum_comm.MotionType.DIE] = {
      nameID = 12521,
      icon = "icon_act_dead"
    },
    [g_enum_comm.MotionType.BEAR_ATTACK] = {
      nameID = 12522,
      icon = "icon_act_strike"
    },
    [g_enum_comm.MotionType.SAY_HELLO] = {
      nameID = 15250,
      iconPath = "ui/animact/icon100140.png"
    },
    [g_enum_comm.MotionType.THINK_DOWN] = {
      nameID = 15251,
      iconPath = "ui/animact/icon100162.png"
    },
    [g_enum_comm.MotionType.WEEP] = {
      nameID = 15252,
      iconPath = "ui/animact/icon100159.png"
    },
    [g_enum_comm.MotionType.GET_ANGRY] = {
      nameID = 15253,
      iconPath = "ui/animact/icon100158.png"
    },
    [g_enum_comm.MotionType.STRETCH_ONESELF] = {
      nameID = 15254,
      iconPath = "ui/animact/icon100163.png"
    },
    [g_enum_comm.MotionType.VICTORY] = {
      nameID = 15255,
      iconPath = "ui/animact/icon100155.png"
    },
    [g_enum_comm.MotionType.THANKS] = {
      nameID = 15256,
      iconPath = "ui/animact/icon100131.png"
    },
    [g_enum_comm.MotionType.LEISURE_ACTION] = {
      nameID = 15257,
      iconPath = "ui/animact/icon100130.png"
    },
    [g_enum_comm.MotionType.FALL_GROUND] = {
      nameID = 15258,
      iconPath = "ui/animact/icon100157.png"
    },
    [g_enum_comm.MotionType.POSE] = {
      nameID = 15259,
      iconPath = "ui/animact/icon100133.png"
    }
  }
  self.define.group_animation_child_type = {
    g_enum_comm.MotionType.STAND,
    g_enum_comm.MotionType.RUN,
    g_enum_comm.MotionType.LIE_DOWN,
    g_enum_comm.MotionType.SIT_DOWN,
    g_enum_comm.MotionType.SWIMMING,
    g_enum_comm.MotionType.ATTACK,
    g_enum_comm.MotionType.DIE,
    g_enum_comm.MotionType.BEAR_ATTACK
  }
  self.define.VIEW_RADIUS = 5000
  self.define.isInModelMap = false
  self.define.showLabelIndexsPart = {}
  self.define.isLockMidiPage = false
  self.define.isLockUpPicPage = false
end

function ResourceCenterCtrl:Start()
  self.view:InitShortcutLayout()
  self:SetManageState(0)
  getglobal("ResourceCenter"):setUpdateTime(1)
  self:AddGameEvent()
end

function ResourceCenterCtrl:AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.AddCustomModel, function(context)
    NewEventBridgeOldEvent(GameEventType.AddCustomModel, context)
    arg1 = GameEventType.AddCustomModel
    self:HandleEvent()
  end)
end

function ResourceCenterCtrl:Refresh()
  self.define.current_menu = 1
  self.define.current_labels = {1, 1}
  self.define.selectOwid, self.define.realuin = GetInst("ResourceDataManager"):GetSelectMapInfo()
  self.define.reportCid = self.define.selectOwid and tostring(self.define.selectOwid)
  ResourceCenterInitResLib()
  self.view:ShowCustomPicPage()
  self.view:HideCustomPicPage()
  local bforce = GetInst("ResourceDataManager"):HasStateRes(0)
  threadpool:work(function()
    GetInst("ResourceService"):reqDownloadBanRes()
    GetInst("ResourceService"):reqPullUploadedResList(bforce)
  end)
  local param = self.model:GetIncomingParam()
  if param and param.UpdateView == false then
    return
  end
  local openType = GetInst("ResourceDataManager"):GetIsFromLobby()
  if openType == ResourceCenterOpenFrom.FromLobby then
    self.define.menuTypes = {RES_MODEL_CLASS}
    self.default_tab = 3
    self.define.current_labels = {3, 3}
    self.define.reportCid = nil
  elseif openType == ResourceCenterOpenFrom.FromArchive then
    self.define.menuTypes = {MAP_MODEL_CLASS, RES_MODEL_CLASS}
    ResourceCenterCurrentSelectMapInitRes(self.define.selectOwid)
    ResourceCenterCurrentSelectMapInitMods(self.define.selectOwid)
    self.default_tab = 3
    self.define.current_labels = {3, 3}
  else
    self.define.menuTypes = {MAP_MODEL_CLASS, RES_MODEL_CLASS}
    self.default_tab = 1
    self.define.current_labels = {1, 1}
    self.define.reportCid = tostring(G_GetFromMapid())
  end
  self.view:RefershMenuList(openType)
  HideAllFrame("ResourceCenter", true)
  if ResourceCenterShouldShieldPluginPackage() then
    self.define.current_labels = {1, 1}
    if not UIEditorDef or not UIEditorDef:gongNengBtnSwitch() then
      self.define.showLabelIndexs = {1, 2}
    else
      self.define.showLabelIndexs = {
        1,
        2,
        4
      }
    end
  elseif not UIEditorDef or not UIEditorDef:gongNengBtnSwitch() then
    self.define.showLabelIndexs = {
      1,
      2,
      3
    }
  else
    self.define.showLabelIndexs = {
      1,
      2,
      3,
      4
    }
  end
  self.define.showLabelIndexsPart = {}
  for k, v in ipairs(self.define.showLabelIndexs) do
    table.insert(self.define.showLabelIndexsPart, v)
  end
  if UIEditorDef and UIEditorDef:gongNengBtnSwitch() and param and param.SelectUILib == true then
    self.define.current_labels = {4, 4}
  end
  self.define.unlockids = {}
  if self:isLockMidi() then
    self.define.current_menu = 2
    self.define.current_labels = {5, 5}
    self.define.isLockMidiPage = true
    table.insert(self.define.unlockids, CUSTOM_SOUND_TYPE)
  else
    self.define.isLockMidiPage = false
  end
  if self:isLockUpPic() then
    self.define.current_menu = 2
    self.define.current_labels = {6, 6}
    self.define.isLockUpPicPage = true
    table.insert(self.define.unlockids, CUSTOM_PIC_TYPE)
  else
    self.define.isLockUpPicPage = false
  end
  self.view:InitMenuLabLabelsTable()
  self.view:InitMenuListLabelsLayout()
  self:SelectMenu(self.define.current_menu)
  self.view:ResetSearchEdit()
  self.view:UpdateShortCut()
  self:RefreshUploadResourceTips()
  self.view:UpdateResourceShopBtn()
  local lastTime = getkv("statistics_modelclass_time")
  local curTime = AccountManager:getSvrTime()
  if not lastTime or lastTime < curTime and not AccountManager:isSameDay(lastTime, curTime) then
    setkv("statistics_modelclass_time", curTime)
  end
  if ClientCurGame and ClientCurGame.setOperateUI then
    ClientCurGame:setOperateUI(true)
  end
  self.view:UpdateUI_WaterMark_UI()
  standReportEvent("34", "MINI_RESOURCECENTER_TOP_1", "-", "view")
  standReportEvent("34", "MINI_RESOURCECENTER_TOP_1", "Close", "view")
  standReportEvent("34", "MINI_RESOURCECENTER_CONTAINER", "-", "view", {
    cid = self.define.reportCid
  })
end

function ResourceCenterCtrl:isLockMidi()
  local param = self.model:GetIncomingParam()
  if param and param.lockMidi == true then
    return true
  end
  return false
end

function ResourceCenterCtrl:isLockUpPic()
  local param = self.model:GetIncomingParam()
  if param and param.lockUpPic == true then
    return true
  end
  return false
end

function ResourceCenterCtrl:getStatisticsClassNumType()
  local resClass = PUBLIC_LIB
  local resType = CUSTOM_MODEL_TYPE
  local num = ResourceCenter:getResClassNum(resClass, resType)
  if 40 < num then
    return 6
  elseif 20 < num then
    return 5
  elseif 10 < num then
    return 4
  elseif 5 < num then
    return 3
  elseif 1 < num then
    return 2
  elseif num == 1 then
    return 1
  end
  return 0
end

function ResourceCenterCtrl:UpdateShortCut()
  self.view:UpdateShortCut()
end

function ResourceCenterCtrl:Reset()
  local param = self.model:GetIncomingParam()
  if param and param.UpdateView == false then
    return
  end
  self:clearMapNewAddModel()
  UIEndDrag("MousePickItem")
  if ClientCurGame and ClientCurGame.setOperateUI then
    ClientCurGame:setOperateUI(false)
  end
  self.view:DetachModelActor()
  self.view:HidePlugin()
  self.view:HideUIPackage()
  self.view:HideCustomAudioPage()
  self.view:HideCustomPicPage()
  local opentype = GetInst("ResourceDataManager"):GetIsFromLobby()
  if opentype == ResourceCenterOpenFrom.FromMap then
    ShowMainFrame()
  elseif opentype == ResourceCenterOpenFrom.FromArchive then
    ResourceCenterLeaveCurrentSelectMap(self.define.selectOwid)
    ResourceCenterCurrentClearMods(self.define.selectOwid)
    ShowLobby()
  elseif opentype == ResourceCenterOpenFrom.IceField then
    ShowMiniLobby()
  end
end

function ResourceCenterCtrl:HandleEvent()
  local eventData = GameEventQue:getCurEvent()
  local eventName = arg1
  if eventName == "GE_ADD_CUSTOMMODEL" then
    self.define.mapNewAddModel[eventData.body.addCustomModel.id] = true
    if not getglobal("GongNengFrameModelLibBtnRedTag"):IsShown() then
      getglobal("GongNengFrameModelLibBtnRedTag"):Show()
    end
  end
end

function ResourceCenterCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
  local uiid = self.model:GetIncomingParam().OpenUIID
  if uiid then
    if UIEditorDef and UIEditorDef.ui_editor_open_ui_project then
      UIEditorDef:ui_editor_open_ui_project({uiid = uiid})
    end
  elseif GetInst("QQMusicPlayerManager") then
    GetInst("QQMusicPlayerManager"):OpenUI()
  end
  standReportEvent("34", "MINI_RESOURCECENTER_TOP_1", "Close", "click")
  local isWMGRBtnShow = getglobal("MiniWorksFrameWorksManageBtnChecked") and getglobal("MiniWorksFrameWorksManageBtnChecked"):IsShown()
  if GetInst("MiniUIManager"):GetCtrl("WorksManage") and getglobal("MiniWorksFrame"):IsShown() and isWMGRBtnShow then
    WorksManageBtn_OnClick()
    local mCtrl = GetInst("UIManager"):GetCtrl("lobbyMapArchiveList", "uiCtrlOpenList")
    if mCtrl then
      mCtrl:CloseBtnClicked()
      GetInst("UIManager"):Close("lobbyMapArchiveList")
    end
  end
  if isAbroadEvn() and not ClientCurGame:isInGame() and not IsLobbyShown() then
    ShowMiniLobby()
  end
  if GetInst("MiniUIManager"):GetCtrl("mainWorksFrame") then
    GetInst("MiniUIManager"):ShowUI("mainWorksFrameAutoGen")
  end
end

function ResourceCenterCtrl:OnClick()
  UIEndDrag("MousePickItem")
end

function ResourceCenterCtrl:LabBtnClicked(id)
  print("ResourceCenterCtrl:LabBtnClicked", id, this:GetName())
  local id = id or this:GetClientID()
  local opentype = GetInst("ResourceDataManager"):GetIsFromLobby()
  if opentype == ResourceCenterOpenFrom.FromLobby and 2 <= id then
    id = 1
  end
  if id == 1 then
    standReportEvent("34", "MINI_RESOURCECENTER_CONTAINER", "CurrentMap", "click", {
      cid = self.define.reportCid
    })
  elseif id == 2 then
    standReportEvent("34", "MINI_RESOURCECENTER_CONTAINER", "MainLibrary", "click", {
      cid = self.define.reportCid
    })
  end
  if id == self.define.current_menu then
    self.view.foldLabels = not self.view.foldLabels
    self.view:UpdateMenuListLayout()
    return
  end
  self:SelectMenu(id)
end

function ResourceCenterCtrl:AddOrRemoveLabelIndexs(idx)
  self.define.showLabelIndexs = {}
  for k, v in ipairs(self.define.showLabelIndexsPart) do
    table.insert(self.define.showLabelIndexs, v)
  end
  if ResourceCenterIsShowSoundLib and ResourceCenterIsShowSoundLib() and self.define.menuTypes[idx] == RES_MODEL_CLASS then
    table.insert(self.define.showLabelIndexs, 5)
  end
  if RC_CustomPicLibIsOpen() then
    table.insert(self.define.showLabelIndexs, 6)
  end
  local curLabelIdx = self.define.current_labels[idx]
  local isFind = false
  for k, v in ipairs(self.define.showLabelIndexs) do
    if curLabelIdx == v then
      isFind = true
    end
  end
  if not isFind then
    self.define.current_labels[idx] = 1
  end
  self.view:InitMenuLabLabelsTable()
  self.view:InitMenuListLabelsLayout()
end

function ResourceCenterCtrl:LabLabelBtnCLicked(id)
  print("ResourceCenterCtrl:LabLabelBtnCLicked", id, this:GetName())
  local id = id or this:GetClientID()
  id = self.define.showLabelIndexs[id]
  local menuIndex = self.define.current_menu or 1
  local resType = self.define.ResourceTypes[id]
  local curMapID = {
    [1] = "CurrentModel",
    [2] = "CurrentAction",
    [3] = "CurrentPluginPack",
    [4] = "CurrentMapUiManage"
  }
  local mainLibID = {
    [1] = "MainLibraryModel",
    [2] = "MainLibraryAction",
    [3] = "MainLibraryPluginPack",
    [4] = "MainLibraryUiManage"
  }
  if menuIndex == 1 then
    if curMapID[id] then
      standReportEvent("34", "MINI_RESOURCECENTER_CONTAINER", curMapID[id], "click", {
        cid = self.define.reportCid
      })
    end
  elseif menuIndex == 2 and mainLibID[id] then
    standReportEvent("34", "MINI_RESOURCECENTER_CONTAINER", mainLibID[id], "click", {
      cid = self.define.reportCid
    })
  end
  if id == self.define.current_labels[menuIndex] and resType ~= PLUGIN_PACKAGE_TYPE and resType ~= CUSTOM_UI_TYPE and resType ~= CUSTOM_SOUND_TYPE then
    self.view.foldFolders = not self.view.foldFolders
    self.view:UpdateMenuListLayout()
    return
  end
  self:SelectLabel(id)
  if not isAbroadEvn() and resType == 9 then
    threadpool:work(function()
      GetInst("CreationCenterHomeService"):GetMyCreatorInfo()
    end)
  end
end

function ResourceCenterCtrl:OnResourceShopClick()
  if IsStandAloneMode() then
    return
  end
  self:SetManageState(0)
  self:CloseBtnClicked()
  local openfrom = GetInst("ResourceDataManager"):GetIsFromLobby()
  if openfrom == ResourceCenterOpenFrom.FromLobby then
  elseif openfrom == ResourceCenterOpenFrom.FromArchive then
  elseif openfrom == ResourceCenterOpenFrom.FromMap then
  end
  standReportEvent("34", "MINI_RESOURCECENTER_CONTAINER", "ResourceShop", "click", {
    cid = self.define.reportCid
  })
  local param = self.model:GetIncomingParam()
  if param and param.isClickFromMaterialLib == true then
    GetInst("CreationCenterInterface"):OpenUI(nil, TabIndexEnum.MATERIAL_LIB)
    return
  end
  OpenResShop()
end

function ResourceCenterCtrl:SearchBtnClicked()
  if "" == self.view:GetSearchEditString() then
    return
  end
  self.view:ShowSearchResult()
  self:SetManageState(0)
end

function ResourceCenterCtrl:SearchResetBtnClicked()
  self.view:ResetSearchEdit()
  self:SetManageState(0)
end

function ResourceCenterCtrl:ModifyBtnClicked()
  if ResourceCenterInputDisabled("") then
    return
  end
  if self.define.current_folder <= 1 then
    ShowGameTips(GetS(3913), 3)
    return
  end
  self:SetManageState(0)
  GetInst("UIManager"):Open("ResourceCenterAddFolder", {
    opType = "modify",
    name = "",
    callback = function(name)
      self:ModifyFolderName(name)
    end
  })
end

function ResourceCenterCtrl:ModifyFolderName(className)
  if className == "" then
    ShowGameTips(GetS(3949), 3)
    return
  end
  if CheckFilterString(className) then
    return
  end
  if FilterMgr.GetFilterScore(className) then
    ShowGameTips(GetS(121), 3)
    return
  end
  local ntype = self.define.menuTypes[self.define.current_menu]
  local nlabel = self.define.ResourceTypes[self.define.current_labels[self.define.current_menu]]
  local data = self.define.foldersTable[self.define.current_folder]
  if not data then
    return
  end
  if ResourceCenter:modifyClassName(ntype, data.classindex, className, nlabel) then
    self:RefreshResources()
  end
  if nlabel == CUSTOM_PIC_TYPE then
    GetInst("ResourceCenterCustomPicMgrInterface"):StandReportEventWithParam("Rename", "click")
  end
end

function ResourceCenterCtrl:RefreshResources(resetBoxPos)
  if not self.view:IsShown() then
    return
  end
  local resType = self.define.ResourceTypes[self.define.current_labels[self.define.current_menu]]
  if resType == PLUGIN_PACKAGE_TYPE or resType == CUSTOM_UI_TYPE then
    return
  end
  self.model:ReloadFoldersTable()
  self.view:ReloadFolderList()
  self:SelectFolder(self.define.current_folder, resetBoxPos)
end

function ResourceCenterCtrl:DelBtnClicked()
  self:SetManageState(0)
  local ntype = self.define.menuTypes[self.define.current_menu]
  local nlabel = self.define.ResourceTypes[self.define.current_labels[self.define.current_menu]]
  local data = self.define.foldersTable[self.define.current_folder]
  if not data then
    return
  end
  if 0 < AccountManager:getMultiPlayer() then
    ShowGameTips(GetS(3945), 3)
    return
  end
  if 1 == self.define.current_folder then
    ShowGameTips(GetS(3913), 3)
    return
  end
  local stringId = 3916
  if 0 < data:getModelNum() then
    stringId = 3943
  end
  MessageBox(5, GetS(stringId), function(btn)
    if btn == "left" and ResourceCenter:delClass(ntype, data.classindex, nlabel) then
      self.model:ReloadFoldersTable()
      self.view:ReloadFolderList()
      self:SelectFolder(1)
    end
  end)
end

function ResourceCenterCtrl:ResourceCenterFolderBtnClicked()
  local idx = this:GetClientID()
  print("ResourceCenterCtrl:ResourceCenterFolderBtnClicked():", idx, #self.define.foldersTable)
  if idx > #self.define.foldersTable then
    if AccountManager:getMultiPlayer() > 0 then
      ShowGameTips(GetS(3945, 3))
      return
    end
    GetInst("UIManager"):Open("ResourceCenterAddFolder", {
      opType = "add",
      callback = function(name)
        self:AddFolder(name)
      end,
      name = ""
    })
  elseif idx == self.define.current_folder then
    return
  else
    self:SelectFolder(idx)
  end
end

function ResourceCenterCtrl:AddFolder(className)
  print("ResourceCenterCtrl:AddFolder( className ) -- ", className)
  if className == "" then
    ShowGameTips(GetS(3949), 3)
    return
  end
  if CheckFilterString(className) then
    return
  end
  if FilterMgr.GetFilterScore(className) then
    ShowGameTips(GetS(121), 3)
    return
  end
  local ntype = self.define.menuTypes[self.define.current_menu]
  local nlabel = self.define.ResourceTypes[self.define.current_labels[self.define.current_menu]]
  if ResourceCenter:addClass(ntype, className, nlabel) then
    self.model:ReloadFoldersTable()
    self.view:ReloadFolderList()
    self:SelectFolder(#self.define.foldersTable)
    if nlabel == CUSTOM_PIC_TYPE then
      self.view:MenuListScrollToBottom()
      GetInst("ResourceCenterCustomPicMgrInterface"):StandReportEventWithParam("CreatFolder", "click")
    end
  end
end

function ResourceCenterCtrl:ResourceCenterGridSelectClicked()
  if self.define.manageState == 0 then
    return
  end
  local idx = getglobal(this:GetParent()):GetClientID() + 1
  if self.define.selected_resources[idx] then
    self:UnSelectGrid(idx)
  else
    self:SelectGrid(idx)
  end
  self.view:UpdateResourceListManageState()
  self.view:UpdateOperateFrameManageState()
end

function ResourceCenterCtrl:SelectGrid(index)
  self.define.selected_resources[index] = 1
  local folderData = self.define.foldersTable[self.define.current_folder]
  local menuType = self.define.menuTypes[self.define.current_menu]
  local resType = self.define.ResourceTypes[self.define.current_labels[self.define.current_menu]]
  local fileIndex = self.define.current_show_resources[index]
  local status = folderData:getResourceLocalStatus(fileIndex)
  local fileName = folderData:getModelName(fileIndex)
  local resId = folderData:getNetIdentifier(fileIndex)
  local isInBanResList = self:IsInBanResList(resId)
  if resType == ANIMATION_TYPE then
    if self:canMoveAnimation(fileName, menuType) then
      self.define.can_move_resources[index] = 1
    end
    if self:canDeleteAnimation(fileName, menuType) then
      self.define.can_delete_resources[index] = 1
    end
    if self:canUploadAnimation(fileName, menuType) then
      self.define.can_upload_resources[index] = 1
    end
    if self:canCancelUploadAnimation(fileName, menuType) then
      self.define.can_cancel_upload_resources[index] = 1
    end
    if self:canDownloadAnimation(fileName, menuType) then
      self.define.can_download_resources[index] = 1
    end
    return
  end
  if isInBanResList then
  elseif self:IsResourceInUploadQueue(fileName) then
  elseif (status == UPLOADED_STATUS or status == PUBLISHED_STATUS) and (fileName == "" or not ResourceCenter:checkUploadedResLocalStatus(menuType, fileName, resType)) then
  else
    self.define.can_move_resources[index] = 1
  end
  if menuType == RES_MODEL_CLASS then
    if not (status ~= CAN_UPLOAD_STATUS or self:IsResourceInUploadQueue(fileName)) or status == CANNOT_UPLOAD_STATUS or status == DOWNLOAD_STATUS then
      self.define.can_delete_resources[index] = 1
    end
  else
    self.define.can_delete_resources[index] = 1
  end
  if menuType == RES_MODEL_CLASS and not isInBanResList and status == CAN_UPLOAD_STATUS and fileName ~= "" and not self:IsResourceInUploadQueue(fileName) and ResourceCenter:checkUploadedResLocalStatus(menuType, fileName, resType) then
    self.define.can_upload_resources[index] = 1
  end
  if menuType == RES_MODEL_CLASS then
    if status == UPLOADED_STATUS and fileName ~= "" and ResourceCenter:checkUploadedResLocalStatus(menuType, fileName, resType) then
      self.define.can_cancel_upload_resources[index] = 1
    elseif isInBanResList and status == PUBLISHED_STATUS then
      self.define.can_cancel_upload_resources[index] = 1
    end
  end
  if menuType == RES_MODEL_CLASS and not isInBanResList and (status == UPLOADED_STATUS or status == PUBLISHED_STATUS) and (fileName == "" or not ResourceCenter:checkUploadedResLocalStatus(menuType, fileName, resType)) and not IsResourceInDownloadQueue(resId) then
    self.define.can_download_resources[index] = 1
  end
end

function ResourceCenterCtrl:UnSelectGrid(index)
  self.define.selected_resources[index] = nil
  self.define.can_move_resources[index] = nil
  self.define.can_delete_resources[index] = nil
  self.define.can_upload_resources[index] = nil
  self.define.can_cancel_upload_resources[index] = nil
  self.define.can_download_resources[index] = nil
end

function ResourceCenterCtrl:GetResourceGridId(idx, copyToMap)
  local menuType = self.define.menuTypes[self.define.current_menu]
  local resType = self.define.ResourceTypes[self.define.current_labels[self.define.current_menu]]
  local folderData = self.define.foldersTable[self.define.current_folder]
  local folderIndex = self.define.current_folder - 1
  local fileIndex = self.define.current_show_resources[idx + 1]
  local modelfilename = folderData:getModelName(fileIndex)
  local resId = folderData:getNetIdentifier(fileIndex)
  local isInBanResList = self:IsInBanResList(resId)
  local id = 0
  local canOperate = true
  if AccountManager:getMultiPlayer() ~= 0 or isInBanResList then
    canOperate = false
  end
  if canOperate and menuType == RES_MODEL_CLASS and copyToMap and modelfilename ~= "" and ResourceCenter:checkUploadedResLocalStatus(RES_MODEL_CLASS, modelfilename, resType) and 0 > self:FindFolderIndexByType(MAP_MODEL_CLASS, resType, modelfilename) then
    ResourceCenter:moveResToClass(RES_MODEL_CLASS, MAP_MODEL_CLASS, folderIndex, 0, modelfilename, resType)
    local curCustomItemNum = CustomModelMgr:getCustomItemNum()
    local curCostomActorNum = CustomModelMgr:getCustomActorModelNum(MAP_MODEL_CLASS)
    if IsRoomOwner() then
      CustomModelMgr:checkSyncCustomModelData(curCustomItemNum, curCostomActorNum)
      ResourceCenter:syncClassInfoToClient(0)
    end
  end
  if isInBanResList then
  elseif resType == CUSTOM_MODEL_TYPE then
    local customModel
    local customItem = CustomModelMgr:getCustomItem(modelfilename)
    if customItem then
      if customItem.type >= FULLY_BLOCK_MODEL then
        if customItem.type == FULLY_ACTOR_MODEL then
          id = customItem.involvedid
        else
          id = customItem.itemid
        end
      elseif customItem.type <= IMPORT_MODEL_MAX and customItem.type >= IMPORT_BLOCK_MODEL then
        if customItem.type == IMPORT_ACTOR_MODEL then
          id = customItem.involvedid
        else
          id = customItem.itemid
        end
      elseif customItem.type == ACTOR_MODEL then
        local actorModelData = CustomModelMgr:findCustomActorModelData(MAP_MODEL_CLASS, modelfilename)
        if IsRoomClient() or actorModelData then
          id = customItem.involvedid
        end
      else
        customModel = CustomModelMgr:getCustomModel(MAP_MODEL_CLASS, modelfilename)
        if IsRoomClient() then
          id = customItem.itemid
        elseif customModel and 0 < customModel:getItemID() then
          id = customItem.itemid
        end
      end
    end
  end
  return id
end

function ResourceCenterCtrl:ResourceCenterGridTemplate_OnClick()
  if self.define.manageState == 1 then
    local idx = this:GetClientID() + 1
    if self.define.selected_resources[idx] then
      self:UnSelectGrid(idx)
    else
      self:SelectGrid(idx)
    end
    self.view:UpdateResourceListManageState()
    self.view:UpdateOperateFrameManageState()
  else
    if LongPressGridIndex >= 0 then
      return
    end
    if IsLongPressGrid then
      return
    end
    local btnName = this:GetName()
    local idx = this:GetClientID()
    local clientId = self:GetResourceGridId(idx)
    if not clientId or clientId == 0 then
      return
    end
    local grid_index = clientId - 1
    SetOnclikItemBoxTexture(this:GetName())
    local itemDef = ItemDefCsv:get(clientId)
    selectCreateItemId = clientId
    UpdateTipsFrame(itemDef.Name, 1, clientId, grid_index, btnName)
  end
end

function ResourceCenterCtrl:ResourceCenterGridTemplate_OnMouseDown()
  if 1 == self.define.manageState then
    return
  end
  local idx = this:GetClientID()
  local clientId = self:GetResourceGridId(idx, true)
  if clientId then
    LongPressGridIndex = clientId - 1
    IsLongPressGrid = false
  end
  self:ShowResourceDetail(idx + 1)
end

function ResourceCenterCtrl:ResourceCenterGridTemplate_OnMouseUp()
  local idx = this:GetClientID()
  local clientId = self:GetResourceGridId(idx)
  local tmp = clientId - 1
  if LongPressGridIndex >= 0 and LongPressGridIndex == tmp then
    LongPressGridIndex = -1
  end
end

function ResourceCenterCtrl:ResourceCenterGridTemplate_OnMouseDownUpdate()
end

function ResourceCenterCtrl:ResourceCenterGridTemplate_OnClick_PC()
  if self.define.manageState == 0 then
    return
  end
  local idx = this:GetClientID() + 1
  if self.define.selected_resources[idx] then
    self:UnSelectGrid(idx)
  else
    self:SelectGrid(idx)
  end
  self.view:UpdateResourceListManageState()
  self.view:UpdateOperateFrameManageState()
end

function ResourceCenterCtrl:ResourceCenterGridTemplate_OnMouseDown_PC()
  if 1 == self.define.manageState then
    return
  end
  UIEndDrag("MousePickItem")
  local idx = this:GetClientID()
  self:ShowResourceDetail(idx + 1)
  if not ClientCurGame or not ClientCurGame:isInGame() then
    return
  end
  local menuType = self.define.menuTypes[self.define.current_menu]
  local resType = self.define.ResourceTypes[self.define.current_labels[self.define.current_menu]]
  local folderData = self.define.foldersTable[self.define.current_folder]
  local folderIndex = self.define.current_folder - 1
  local modelfilename = folderData:getModelName(idx)
  local status = folderData:getResourceLocalStatus(idx)
  local resId = folderData:getNetIdentifier(idx)
  local clientId = self:GetResourceGridId(idx, true)
  if clientId <= 0 then
    if self:IsInBanResList(resId) then
      ShowGameTips(GetS(16359), 3)
      return
    end
    if menuType == RES_MODEL_CLASS then
      if (status == UPLOADED_STATUS or status == PUBLISHED_STATUS) and (modelfilename == "" or not ResourceCenter:checkUploadedResLocalStatus(menuType, modelfilename, resType)) and not IsResourceInDownloadQueue(resId) then
        local transData = {}
        table.insert(transData, {
          menuType = menuType,
          folderIndex = folderIndex,
          fileName = modelfilename,
          resType = resType,
          resStatus = status,
          resId = resId
        })
        self:DownloadCloudResources(transData)
      elseif 0 < AccountManager:getMultiPlayer() then
        ShowGameTips(GetS(16149), 3)
      end
    end
    return
  end
  local btnName = this:GetName()
  local shiftpressed = string.find(arg2, "S") ~= nil
  local controlpressed = string.find(arg2, "C") ~= nil
  PickGridItemCreate(clientId, arg1 == VK_RBUTTON, shiftpressed)
  IsMapModelLibGrid = true
end

function ResourceCenterCtrl:ResourceCenterGridTemplate_OnMouseUp_PC()
end

function ResourceCenterCtrl:ResourceCenterGridTemplate_OnMouseEnter_PC()
  if getglobal("MItemTipsFrame"):GetClientID() > 0 then
    return
  end
  local idx = this:GetClientID()
  local clientId = self:GetResourceGridId(idx)
  local btnName = this:GetName()
  if not clientId then
    return
  end
  CurSelectGridIndex = clientId - 1
  local itemDef = ItemDefCsv:get(clientId)
  SetMTipsInfo(-1, btnName, true, clientId)
end

function ResourceCenterCtrl:ResourceCenterGridTemplate_OnMouseLeave_PC()
  if getglobal("MItemTipsFrame"):GetClientID() > 0 then
    return
  end
  CurSelectGridIndex = -1
  HideMTipsInfo()
end

function ResourceCenterCtrl:ManageBtnClicked()
  if AccountManager:getMultiPlayer() ~= 0 and ClientCurGame and ClientCurGame:isInGame() then
    ShowGameTips(GetS(3738), 3)
    return
  end
  local menuType = self.define.menuTypes[self.define.current_menu]
  local wdesc
  if ClientCurGame and ClientCurGame:isInGame() then
    wdesc = AccountManager:getCurWorldDesc()
  else
    local owid = ResourceCenterArchiveSelectOwid()
    wdesc = AccountManager:findWorldDesc(owid)
  end
  if wdesc and wdesc.realowneruin ~= AccountManager:getUin() and MAP_MODEL_CLASS == menuType then
    ShowGameTips(GetS(3738), 3)
    return
  end
  if self.define.manageState ~= 1 then
    self:SetManageState(1)
  end
end

function ResourceCenterCtrl:AllBtnClicked()
  for i = 1, #self.define.current_show_resources do
    self:SelectGrid(i)
  end
  self.view:UpdateResourceListManageState()
  self.view:UpdateOperateFrameManageState()
end

function ResourceCenterCtrl:CancelBtnClicked()
  self:SetManageState(0)
end

function ResourceCenterCtrl:MoveBtnClicked()
  local targetMenu = self.define.current_menu
  if not self:IsTemplateMap() then
    targetMenu = self.define.current_menu % #self.define.menuTypes + 1
  end
  local targetType = self.define.menuTypes[targetMenu]
  GetInst("UIManager"):Open("ResourceCenterSelectFolder", {
    textTitle = GetS(3799),
    restype = self.define.ResourceTypes[self.define.current_labels[self.define.current_menu]],
    uitype = ResourceCenterSelectFolderUIType.SelectFolder,
    targetType = targetType,
    callback = function(data)
      self:OnResourceCenterSelectFolderCallBack(data)
    end
  })
end

function ResourceCenterCtrl:IsTemplateMap()
  local owid
  if WorldMgr and WorldMgr.getFromWorldID then
    owid = WorldMgr:getFromWorldID()
  end
  if owid then
    local wdesc = AccountManager:findWorldDesc(owid)
    if wdesc and (wdesc.gwid > 0 or 0 < wdesc.pwid) and wdesc.TempType == 1 then
      return true
    end
  end
  return false
end

function ResourceCenterCtrl:FindFolderIndexByType(resClass, resType, fileName)
  local index = -1
  local foldersNum = ResourceCenter:getResClassNum(resClass, resType)
  for i = 1, foldersNum do
    local folderData = ResourceCenter:getClassInfo(resClass, i - 1, resType)
    for j = 1, folderData:getModelNum() do
      if fileName == folderData:getModelName(j - 1) then
        return i - 1, j - 1
      end
    end
  end
  return index
end

function ResourceCenterCtrl:OnResourceCenterSelectFolderCallBack(data)
  local transData = {}
  local filterData = {}
  local fromType = self.define.menuTypes[self.define.current_menu]
  local fromIndex = self.define.current_folder - 1
  if fromType == data.targetType and fromIndex == data.targetIndex then
    self:SetManageState(0)
    return
  end
  local restype = self.define.ResourceTypes[self.define.current_labels[self.define.current_menu]]
  local folderData = self.define.foldersTable[self.define.current_folder]
  for i = 1, #self.define.current_show_resources do
    if self.define.selected_resources[i] then
      local fileIndex = self.define.current_show_resources[i]
      local status = folderData:getResourceLocalStatus(fileIndex)
      local filename = folderData:getModelName(fileIndex)
      local resid = folderData:getNetIdentifier(fileIndex)
      local downuin = folderData:getDownloadUin(fileIndex)
      if self:IsResourceInUploadQueue(filename) then
      elseif (status == UPLOADED_STATUS or status == PUBLISHED_STATUS) and (filename == "" or not ResourceCenter:checkUploadedResLocalStatus(fromType, filename, restype)) then
      else
        local tempFolderIndex, tempFileIndex = self:FindFolderIndexByType(data.targetType, restype, filename)
        if 0 <= tempFolderIndex and tempFolderIndex ~= data.targetIndex then
          local t_data = {
            menuType = data.targetType,
            folderIndex = tempFolderIndex,
            fileIndex = tempFileIndex,
            fileName = filename,
            resType = restype,
            resStatus = status,
            resId = resid,
            resdownuin = downuin
          }
          table.insert(transData, t_data)
          table.insert(filterData, t_data)
        else
          table.insert(transData, {
            menuType = fromType,
            folderIndex = fromIndex,
            fileIndex = fileIndex,
            fileName = filename,
            resType = restype,
            resStatus = status,
            resdownuin = downuin,
            resId = resid
          })
        end
      end
    end
  end
  if #transData < 1 then
    self:SetManageState(0)
    return
  end
  
  local function move_attention_callback()
    self:OnResourceCenterMoveFileCallBack({
      resType = restype,
      resourceData = transData,
      targetType = data.targetType,
      targetIndex = data.targetIndex
    })
  end
  
  if 0 < #filterData then
    local targetFolderData = ResourceCenter:getClassInfo(data.targetType, data.targetIndex, restype)
    GetInst("UIManager"):Open("ResourceCenterMoveFile", {
      uitype = ResourceCenterMoveFileUIType.MoveFile,
      resType = restype,
      resourceData = filterData,
      targetType = data.targetType,
      targetIndex = data.targetIndex,
      targetName = targetFolderData.classname,
      callback = function()
        move_attention_callback()
      end
    })
    self:SetManageState(0)
  else
    move_attention_callback()
  end
end

function ResourceCenterCtrl:OnResourceCenterMoveFileCallBack(data)
  local resourceData = data.resourceData
  local targetType = data.targetType
  local targetIndex = data.targetIndex
  local resType = data.resType
  if targetType == RES_MODEL_CLASS and 0 < #resourceData and resourceData[1].menuType == MAP_MODEL_CLASS then
    if resType == CUSTOM_MODEL_TYPE and not GetInst("ResourceDataManager"):CanAddResIntoPublicRes(#resourceData) then
      ShowGameTips(GetS(16153), 3)
      return
    elseif resType == ANIMATION_TYPE then
      local currentCount, totalCount = ARMotionCapture:GetMotionFileCount(), GetInst("ResourceDataManager"):GetAnimationLocalFileLimit()
      if totalCount < currentCount + #resourceData then
        ShowGameTips(GetS(16153), 3)
        return
      end
    end
  end
  local tabtmp = {}
  for i, v in ipairs(resourceData) do
    print("ResourceCenterCtrl:OnResourceCenterMoveFileCallBack( data ) -- ", v)
    if not self.define.isInModelMap or targetType ~= RES_MODEL_CLASS or not IsResourceInOriginal(v.menuType, v.resType, v.fileName, v.resdownuin or 0) then
      local result = ResourceCenter:moveResToClass(v.menuType, targetType, v.folderIndex, targetIndex, v.fileName, resType)
    else
      v.resStatus = MAPORIGINAL_STATUS
      table.insert(tabtmp, v)
    end
    if resType == ANIMATION_TYPE then
      self:MoveAnimationFolder(v.menuType, targetType, v.fileName)
    end
  end
  self:RefreshResources(true)
  self:RefreshUploadResourceTips()
  local curCustomItemNum = CustomModelMgr:getCustomItemNum()
  local curCostomActorNum = CustomModelMgr:getCustomActorModelNum(MAP_MODEL_CLASS)
  if IsRoomOwner() then
    CustomModelMgr:checkSyncCustomModelData(curCustomItemNum, curCostomActorNum)
    ResourceCenter:syncClassInfoToClient(0)
  end
  if #tabtmp ~= 0 then
    print("\230\156\137\230\151\160\230\179\149\229\144\140\230\173\165\229\136\176\230\128\187\229\186\147\231\154\132\232\181\132\230\186\144")
    GetInst("UIManager"):Open("ResourceCenterMoveFile", {
      uitype = ResourceCenterMoveFileUIType.LimitMove,
      resourceData = tabtmp,
      callback = function()
      end
    })
  end
end

function ResourceCenterCtrl:DelResourceBtnClicked()
  local transData = {}
  local invalidData = {}
  local fromType = self.define.menuTypes[self.define.current_menu]
  local fromIndex = self.define.current_folder - 1
  local restype = self.define.ResourceTypes[self.define.current_labels[self.define.current_menu]]
  local folderData = self.define.foldersTable[self.define.current_folder]
  for i = 1, #self.define.current_show_resources do
    if self.define.selected_resources[i] then
      local fileIndex = self.define.current_show_resources[i]
      local status = folderData:getResourceLocalStatus(fileIndex)
      local resid = folderData:getNetIdentifier(fileIndex)
      local fileName = folderData:getModelName(fileIndex)
      if fromType == MAP_MODEL_CLASS then
        table.insert(transData, {
          menuType = fromType,
          folderIndex = fromIndex,
          fileIndex = fileIndex,
          fileName = fileName,
          resType = restype,
          resStatus = status,
          resId = resid
        })
      elseif status == CAN_UPLOAD_STATUS or status == CANNOT_UPLOAD_STATUS or status == DOWNLOAD_STATUS then
        if not IsResourceInUploadQueue(fileName) then
          table.insert(transData, {
            menuType = fromType,
            folderIndex = fromIndex,
            fileIndex = fileIndex,
            fileName = fileName,
            resType = restype,
            resStatus = status,
            resId = resid
          })
        end
      elseif status == UPLOADED_STATUS or status == PUBLISHED_STATUS then
        table.insert(invalidData, {
          menuType = fromType,
          folderIndex = fromIndex,
          fileIndex = fileIndex,
          fileName = fileName,
          resType = restype,
          resStatus = status,
          resId = resid
        })
      end
    end
  end
  
  local function delete_callback()
    self:ConfirmDeleteResources(transData)
    if 0 < #invalidData then
      GetInst("UIManager"):Open("ResourceCenterMoveFile", {
        uitype = ResourceCenterMoveFileUIType.DeleteAttention,
        resourceData = invalidData,
        callback = function()
        end
      })
    end
    if fromType == MAP_MODEL_CLASS and restype == CUSTOM_MODEL_TYPE then
      GetInst("ResourceLibDataManager"):DelNoQuoteFilesInMap()
    end
  end
  
  if 0 < #transData then
    GetInst("UIManager"):Open("ResourceCenterMoveFile", {
      uitype = ResourceCenterMoveFileUIType.DeleteFile,
      resourceData = transData,
      callback = function()
        delete_callback()
      end
    })
    self:SetManageState(0)
  else
    delete_callback()
  end
end

function ResourceCenterCtrl:ConfirmDeleteResources(data)
  print("ResourceCenterCtrl:ConfirmDeleteResources( data ) -- ", data)
  threadpool:work(function()
    if type(data) == "table" and next(data) then
      for i, v in ipairs(data) do
        ResourceCenter:removeResource(v.menuType, v.folderIndex, v.fileName, v.resType)
        if v.resType == ANIMATION_TYPE then
          self:RemoveAnimation(v.menuType, v.fileName)
        end
      end
    end
    self:RefreshResources(true)
    self:RefreshUploadResourceTips()
  end)
end

function ResourceCenterCtrl:UploadBtnClicked()
  local transData = {}
  local invalidData = {}
  local oldVersionData = {}
  local fromType = self.define.menuTypes[self.define.current_menu]
  local fromIndex = self.define.current_folder - 1
  local restype = self.define.ResourceTypes[self.define.current_labels[self.define.current_menu]]
  local folderData = self.define.foldersTable[self.define.current_folder]
  for i = 1, #self.define.current_show_resources do
    if self.define.selected_resources[i] then
      local fileIndex = self.define.current_show_resources[i]
      local status = folderData:getResourceLocalStatus(fileIndex)
      local filename = folderData:getModelName(fileIndex)
      if restype == ANIMATION_TYPE then
        if self:canUploadAnimation(filename, fromType) then
          table.insert(transData, {
            menuType = fromType,
            folderIndex = fromIndex,
            fileIndex = fileIndex,
            fileName = filename,
            resType = restype,
            resStatus = status
          })
        end
      elseif status == CAN_UPLOAD_STATUS and filename ~= "" and not IsResourceInUploadQueue(filename) and ResourceCenter:checkUploadedResLocalStatus(fromType, filename, restype) then
        if ResourceCenter:hasCustFlag(PUBLIC_LIB, filename) then
          table.insert(transData, {
            menuType = fromType,
            folderIndex = fromIndex,
            fileIndex = fileIndex,
            fileName = filename,
            resType = restype,
            resStatus = status
          })
        else
          table.insert(oldVersionData, {
            menuType = fromType,
            folderIndex = fromIndex,
            fileIndex = fileIndex,
            fileName = filename,
            resType = restype,
            resStatus = status
          })
        end
      elseif status == CANNOT_UPLOAD_STATUS then
        table.insert(invalidData, {
          menuType = fromType,
          folderIndex = fromIndex,
          fileIndex = fileIndex,
          fileName = filename,
          resType = restype,
          resStatus = status
        })
      end
    end
  end
  
  local function upload_attention_callback(...)
    if 0 < #oldVersionData then
      GetInst("UIManager"):Open("ResourceCenterMoveFile", {
        uitype = ResourceCenterMoveFileUIType.OldVersionFile,
        resourceData = oldVersionData,
        callback = function()
        end
      })
    end
  end
  
  local function upload_callback()
    if restype == ANIMATION_TYPE then
      self:UploadAnimations(transData)
      return
    end
    self:ConfirmUploadResources(transData)
    if 0 < #invalidData then
      GetInst("UIManager"):Open("ResourceCenterMoveFile", {
        uitype = ResourceCenterMoveFileUIType.UploadAttention,
        resourceData = invalidData,
        callback = function()
          upload_attention_callback()
        end
      })
    else
      upload_attention_callback()
    end
  end
  
  if 0 < #transData then
    GetInst("UIManager"):Open("ResourceCenterMoveFile", {
      uitype = ResourceCenterMoveFileUIType.UploadFile,
      resourceData = transData,
      callback = function(data)
        upload_callback()
      end
    })
    self:SetManageState(0)
  else
    upload_callback()
  end
end

function ResourceCenterCtrl:ConfirmUploadResources(transData)
  for i, v in ipairs(transData) do
    table.insert(self.define.upload_queue, v)
  end
  self:StartUploadTask()
  self:SelectFolder(self.define.current_folder)
end

function ResourceCenterCtrl:CancelUploadBtnClicked()
  local transData = {}
  local invalidData = {}
  local fromType = self.define.menuTypes[self.define.current_menu]
  local fromIndex = self.define.current_folder - 1
  local restype = self.define.ResourceTypes[self.define.current_labels[self.define.current_menu]]
  local folderData = self.define.foldersTable[self.define.current_folder]
  for i = 1, #self.define.current_show_resources do
    if self.define.selected_resources[i] then
      local fileIndex = self.define.current_show_resources[i]
      local filename = folderData:getModelName(fileIndex)
      local status = folderData:getResourceLocalStatus(fileIndex)
      local resid = folderData:getNetIdentifier(fileIndex)
      if restype == ANIMATION_TYPE then
        if self:canCancelUploadAnimation(filename, fromType) then
          table.insert(transData, {
            menuType = fromType,
            folderIndex = fromIndex,
            fileIndex = fileIndex,
            fileName = filename,
            resType = restype,
            resStatus = status,
            resId = resid
          })
        end
      elseif status == UPLOADED_STATUS and filename ~= "" and ResourceCenter:checkUploadedResLocalStatus(fromType, filename, restype) then
        table.insert(transData, {
          menuType = fromType,
          folderIndex = fromIndex,
          fileIndex = fileIndex,
          fileName = filename,
          resType = restype,
          resStatus = status,
          resId = resid
        })
      elseif status == PUBLISHED_STATUS and filename ~= "" and ResourceCenter:checkUploadedResLocalStatus(fromType, filename, restype) then
        table.insert(invalidData, {
          menuType = fromType,
          folderIndex = fromIndex,
          fileIndex = fileIndex,
          fileName = filename,
          resType = restype,
          resStatus = status,
          resId = resid
        })
      end
    end
  end
  
  local function cancel_upload_callback()
    if restype == ANIMATION_TYPE then
      self:CancelUploadAnimations(transData)
      return
    end
    self:ConfirmCancelUploadResources(transData)
    if 0 < #invalidData then
      GetInst("UIManager"):Open("ResourceCenterMoveFile", {
        uitype = ResourceCenterMoveFileUIType.CancelUploadAttention,
        resourceData = invalidData,
        callback = function()
        end
      })
    end
  end
  
  if 0 < #transData then
    GetInst("UIManager"):Open("ResourceCenterMoveFile", {
      uitype = ResourceCenterMoveFileUIType.CancelUploadFile,
      resourceData = transData,
      callback = function()
        cancel_upload_callback()
      end
    })
    self:SetManageState(0)
  else
    cancel_upload_callback()
  end
end

function ResourceCenterCtrl:ConfirmCancelUploadResources(data)
  for i, v in ipairs(data) do
    table.insert(self.define.cancel_upload_queue, v)
  end
  self:StartCancelUploadTask()
  self:SetManageState(0)
end

function ResourceCenterCtrl:DownloadBtnClicked(...)
  local transData = {}
  local fromType = self.define.menuTypes[self.define.current_menu]
  local fromIndex = self.define.current_folder - 1
  local restype = self.define.ResourceTypes[self.define.current_labels[self.define.current_menu]]
  local folderData = self.define.foldersTable[self.define.current_folder]
  for i = 1, folderData:getModelNum() do
    if self.define.selected_resources[i] then
      local fileIndex = self.define.current_show_resources[i]
      local status = folderData:getResourceLocalStatus(fileIndex)
      local filename = folderData:getModelName(fileIndex)
      local resid = folderData:getNetIdentifier(fileIndex)
      local downuin = folderData:getNetIdentifier(fileIndex)
      if restype == ANIMATION_TYPE then
        if self:canDownloadAnimation(filename, fromType) then
          table.insert(transData, {
            menuType = fromType,
            folderIndex = fromIndex,
            fileIndex = fileIndex,
            fileName = filename,
            resType = restype,
            resStatus = status,
            resId = resid
          })
        end
      elseif (status == UPLOADED_STATUS or status == PUBLISHED_STATUS) and (filename == "" or not ResourceCenter:checkUploadedResLocalStatus(fromType, filename, restype)) and not self:IsResourceInDownloadQueue(resid) then
        table.insert(transData, {
          menuType = fromType,
          folderIndex = fromIndex,
          fileIndex = fileIndex,
          fileName = filename,
          resType = restype,
          resStatus = status,
          resId = resid
        })
      end
    end
  end
  if 0 < #transData then
    if restype == ANIMATION_TYPE then
      self:DownloadAnimations(transData)
    else
      self:DownloadCloudResources(transData)
    end
  end
  self:SetManageState(0)
  reLoadBackPackDevDef = true
  OnChangeResourceData()
end

function ResourceCenterCtrl:DownloadCloudResources(resourceData)
  for i, v in ipairs(resourceData) do
    table.insert(self.define.download_queue, v)
  end
  self:StartDownloadTask()
  self:SelectFolder(self.define.current_folder)
end

function ResourceCenterCtrl:DownloadCloudResourcesForResourcePool(resourceData)
  for i, v in ipairs(resourceData) do
    table.insert(self.define.download_queue, v)
  end
  self:StartDownloadTask()
end

function ResourceCenterCtrl:SelectMenu(index)
  self.define.current_menu = index or 1
  self:AddOrRemoveLabelIndexs(self.define.current_menu)
  self:SelectLabel(self.define.current_labels[self.define.current_menu])
  if self.define.current_menu == 1 then
    standReportEvent("34", "MINI_RESOURCECENTER_CURRENTMAPUIMANAGE_CONTAINER", "-", "view", {
      cid = self.define.reportCid
    })
  elseif self.define.current_menu == 2 then
    standReportEvent("34", "MINI_RESOURCECENTER_MAINLIBRARYUIMANAGE_CONTAINER", "-", "view", {
      cid = self.define.reportCid
    })
  end
end

function ResourceCenterCtrl:SelectLabel(idxLabel)
  local menuIndex = self.define.current_menu or 1
  if menuIndex == 0 then
    menuIndex = 1
  end
  idxLabel = idxLabel or self.default_tab
  self.define.current_labels[menuIndex] = idxLabel
  local resType = self.define.ResourceTypes[idxLabel]
  self.view:HideModelPage()
  self.view:HideUIPackage()
  self.view:HidePlugin()
  self.view:HideCustomAudioPage()
  self.view:HideCustomPicPage()
  if resType == PLUGIN_PACKAGE_TYPE then
    self.view:ShowPlugin(menuIndex)
    self.view.foldLabels = false
    self.view.foldFolders = true
    self.model:ReloadFoldersTable()
    self.view:UpdateMenuListLayout()
    self:RefreshUploadResourceTips()
  elseif resType == CUSTOM_UI_TYPE then
    self.view:ShowUIPackage(menuIndex)
    self.view.foldLabels = false
    self.view.foldFolders = true
    self.model:ReloadFoldersTable()
    self.view:UpdateMenuListLayout()
  elseif resType == CUSTOM_SOUND_TYPE then
    self.view:ShowCustomAudioPage()
    self.view.foldLabels = false
    self.view.foldFolders = true
    self.model:ReloadFoldersTable()
    self.view:UpdateMenuListLayout()
  elseif resType == CUSTOM_PIC_TYPE then
    self.view:ShowCustomPicPage()
    self.model:ReloadFoldersTable()
    self.view:ReloadFolderList(true)
    self:SelectFolder(1, true)
    self.view:MenuListScrollToBottom()
  else
    self.view:ShowModelPage()
    self.model:ReloadFoldersTable()
    self.view:ReloadFolderList(true)
    self.view:UpdateClassifyTabTitle(self.define.ResourceTabTitles[self.define.current_labels[menuIndex]])
    self:SelectFolder(1, true)
  end
end

function ResourceCenterCtrl:SelectFolder(idxFolder, resetBoxPos)
  local resetPos = false
  if idxFolder ~= self.define.current_folder or resetBoxPos then
    resetPos = true
  end
  self.define.current_folder = idxFolder or 1
  if self.define.current_folder > #self.define.foldersTable then
    self.define.current_folder = 1
  end
  self.view:UpdateFolderBtnChecked()
  self.view:UpdateFolderTitle()
  self:SelectTab(1, resetPos)
  self:RefreshUploadResourceTips()
  local resType = self.define.ResourceTypes[self.define.current_labels[self.define.current_menu]]
  if resType == CUSTOM_PIC_TYPE then
    GetInst("UIManager"):GetCtrl("ResourceCenterCustomPicMgr"):SelectFolder(idxFolder)
  end
end

function ResourceCenterCtrl:SelectTab(idxTab, resetBoxPos)
  self.define.current_tab = idxTab
  self.model:ReloadCurrentReourcesTable()
  self.view:ReloadResourceList(resetBoxPos)
  self:SetManageState(0)
  self.view:UpdateClassifyTabSelect()
  self:ShowResourceDetail(1, true)
end

function ResourceCenterCtrl:ShowResourceDetail(index, defSelect)
  self.define.show_detail_resource_index = index
  if self.define.show_detail_resource_index > #self.define.current_show_resources then
    self.view:UpdateResourceDetailShow()
    return
  end
  self.view:UpdateResourceDetailShow()
  local menuIndex = self.define.current_menu
  local menuType = self.define.menuTypes[menuIndex]
  local resType = self.define.ResourceTypes[self.define.current_labels[menuIndex]]
  local folderData = self.define.foldersTable[self.define.current_folder]
  local fileIndex = self.define.current_show_resources[self.define.show_detail_resource_index]
  local filename = folderData:getModelName(fileIndex)
  if resType == ANIMATION_TYPE then
    local motionData = ARMotionCapture:GetSingleMotionData(filename)
    if motionData then
      local isViolations = ARMotionCapture:MotionIsViolations(motionData)
      if isViolations then
        if not defSelect then
          ShowGameTipsWithoutFilter(GetS(16359))
        end
        return
      end
      if motionData.DataType == MotionDataType.SINGLE then
        self.view:PlayAnimation()
      elseif motionData.DataType == MotionDataType.GROUP then
        local hasAnimation = false
        for index, value in ipairs(self.define.group_animation_child_type) do
          if motionData.Motion[value] then
            hasAnimation = true
            self:SelectAnimationGroupChild(index)
            break
          end
        end
        if not hasAnimation then
          self:SelectAnimationGroupChild(0)
        end
      end
    end
  elseif resType == CUSTOM_MODEL_TYPE then
    local ftype = ResourceCenterGetModelType(menuType, filename)
    if ftype == ACTOR_MODEL or ftype >= FULLY_BLOCK_MODEL and ftype <= FULLY_ACTOR_MODEL or ftype >= IMPORT_BLOCK_MODEL and ftype <= IMPORT_MODEL_MAX then
      self:SelectAnimationGroupChild(1)
    end
  end
end

function ResourceCenterCtrl:SelectAnimationGroupChild(index)
  self.define.detail_child_index = index
  self.view:UpdateAnimationIndexSelect()
  self.view:PlayAnimation()
  self.view:FoldAnimationIndex()
end

function ResourceCenterCtrl:ResourceCenterSubAnimationClicked()
  local index = this:GetClientID()
  if index > #self.define.group_animation_child_type then
    return
  end
  local menuIndex = self.define.current_menu
  local menuType = self.define.menuTypes[menuIndex]
  local resType = self.define.ResourceTypes[self.define.current_labels[menuIndex]]
  local folderData = self.define.foldersTable[self.define.current_folder]
  local fileIndex = self.define.current_show_resources[self.define.show_detail_resource_index]
  local filename = folderData:getModelName(fileIndex)
  if resType == ANIMATION_TYPE then
    local motionData = ARMotionCapture:GetSingleMotionData(filename)
    if motionData and motionData.DataType == MotionDataType.GROUP and motionData.Motion[self.define.group_animation_child_type[index]] then
      self:SelectAnimationGroupChild(index)
    end
  elseif resType == CUSTOM_MODEL_TYPE then
    local ftype = ResourceCenterGetModelType(menuType, filename)
    if ftype == ACTOR_MODEL or ftype >= FULLY_BLOCK_MODEL and ftype <= FULLY_ACTOR_MODEL or ftype >= IMPORT_BLOCK_MODEL and ftype <= IMPORT_MODEL_MAX then
      self:SelectAnimationGroupChild(index)
    end
  end
end

function ResourceCenterCtrl:ResourceCenterSubIndexFoldClick()
  if self.view.DetailFrameSubIndexFold then
    self.view:UnfoldAnimationIndex()
  else
    self.view:FoldAnimationIndex()
  end
end

function ResourceCenterCtrl:ResourceCenterTabBtnClicked()
  local idx = this:GetClientID()
  self:SelectTab(idx, true)
end

function ResourceCenterCtrl:ResourceListUpdateCellInfo(tableView, index)
  local cell, uiidx = tableView:dequeueCell(0)
  if not cell then
    cell = UIFrameMgr:CreateFrameByTemplate("Frame", "ResourceCenterResource" .. uiidx, "ResourceCenterGridTemplate", "ResourceCenterResourceListBox")
    cell:Show()
  else
    cell:Show()
  end
  self.view:UpdateResourceGrid(cell, index + 1)
  return cell
end

function ResourceCenterCtrl:ResourceListGetCellCount(tableView)
  local gridNum = #self.define.current_show_resources
  return gridNum
end

function ResourceCenterCtrl:ResourceListGetCellSize(tableView, index)
  local colidx = index % 8
  return 12 + colidx * 90, 12, 78, 78
end

function ResourceCenterCtrl:ResourceListRecycleCell(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function ResourceCenterCtrl:SetManageState(state)
  self.define.manageState = state or 0
  self.define.selected_resources = {}
  self.define.can_move_resources = {}
  self.define.can_delete_resources = {}
  self.define.can_upload_resources = {}
  self.define.can_cancel_upload_resources = {}
  self.define.can_download_resources = {}
  self.view:UpdateManageState()
  self:HideResourceListBoxItemTexture()
  UIEndDrag("MousePickItem")
end

function ResourceCenterCtrl:UpdateUploadProgressBar(ret, transData)
end

function ResourceCenterCtrl:UploadComplete(ret, transData, info)
  if not ret or type(ret) ~= "table" or ret.ret ~= 0 then
  else
    local resId = tostring(AccountManager:getUin()) .. "_" .. ret.id
    local res_size = ret.size
    info.size = res_size or 0
    print("----UploadComplete ret,transData-----", ret, transData)
    local folderData = ResourceCenter:getClassInfo(transData.menuType, transData.folderIndex, transData.resType)
    if folderData then
      folderData:setResourceLocalStatus(transData.fileIndex, UPLOADED_STATUS)
      GetInst("ResourceDataManager"):SetResourceStatus(transData.folderIndex, transData.fileName, UPLOADED_STATUS, transData.resType)
      GetInst("ResourceDataManager"):SetResourceID(transData.folderIndex, transData.fileName, resId, transData.resType)
      self.model:RemoveTmpFolderByFileName(transData.fileName)
      self.model:AddUploadedResCount()
      self.model:AddUploadedResToList(info)
      self.model:AddToStorageSpace(info.size)
      local data = MiniStandInData()
      data.sceneInfo.scene_id = "34"
      data.sceneInfo.card_id = ""
      data.eventinfo.comp_id = ""
      data.eventinfo.event_code = "resource_upload"
      data.eventinfo.cid = ""
      data.eventinfo.standby1 = ""
      ReportMgr:standReport(data)
    end
  end
  self:OnProcessUploadError(true)
end

function ResourceCenterCtrl:CancelUploadComplete(ret, transData)
  print("----CancelUploadComplete ret,transData-----", ret, transData)
  if type(ret) == "table" and ret.ret == 0 then
    local resId = ret.id or 0
    if resId ~= 0 then
      resId = tostring(AccountManager:getUin()) .. "_" .. resId
    end
    local resSize = ret.size or 0
    local folderData = ResourceCenter:getClassInfo(transData.menuType, transData.folderIndex, transData.resType)
    if folderData then
      folderData:setResourceLocalStatus(transData.fileIndex, CAN_UPLOAD_STATUS)
      GetInst("ResourceDataManager"):SetResourceStatusEx(resId, CAN_UPLOAD_STATUS)
      GetInst("ResourceDataManager"):SetResourceID(transData.folderIndex, transData.fileName, "", transData.resType)
      self.model:RemoveUploadedResCount()
      self.model:RemoveUploadedResToList(resId)
      self.model:SubtractFromStorageSpace(resSize)
    end
  end
  self:RefreshResources()
  self:RefreshUploadResourceTips()
  self:FinishCurrentCancelUploadTask()
end

function ResourceCenterCtrl:CreateCustomResImage(resId, imageName)
  local type = RES_MODEL_CLASS
  local subType = CUSTOM_MODEL_TYPE
  return ResourceCenter:createResourceImage(type, resId, imageName, subType)
end

function ResourceCenterCtrl:NetPulledUploadedResList(totalUploadedCount, totalStorageSpace, pulledUploadedList)
  print("=======NetPulledUploadedResList pulledUploadedList======", pulledUploadedList)
  if not totalUploadedCount then
    Log("totalUploadedCount is nil")
  end
  if not totalStorageSpace then
    Log("totalStorageSpace is nil")
  end
  if not pulledUploadedList then
    Log("pulledUploadedList is nil")
    return
  end
  self.model:ParseNetUploadedResListData(pulledUploadedList)
  self.model:SetTotalStorageSpace(totalStorageSpace)
  self.model:SetTotalUploadedResCount(totalUploadedCount)
  self:RefreshResources()
  self:RefreshUploadResourceTips()
end

function ResourceCenterCtrl:AddToStorageSpace(size)
  self.model:AddToStorageSpace(size)
end

function ResourceCenterCtrl:GetCurUserStorageSpace(resType)
  if resType == CUSTOM_MODEL_TYPE then
    return self.model:GetCurUserStorageSpace()
  elseif resType == ANIMATION_TYPE then
    return ARMotionCapture:GetMotionFileSizeCount()
  elseif resType == PLUGIN_PACKAGE_TYPE then
    return GetInst("ResourceService"):getPluginPackageUploadedSize()
  elseif resType == CUSTOM_UI_TYPE then
    return GetInst("ResourceService"):getUIPackageUploadedSize()
  elseif resType == CUSTOM_SOUND_TYPE then
    return GetInst("ResourceService"):getCustomAudioUploadedSize()
  end
  return 0
end

function ResourceCenterCtrl:GetTotalStorageSpace(resType)
  if resType == CUSTOM_MODEL_TYPE then
    return self.model:GetTotalStorageSpace()
  elseif resType == ANIMATION_TYPE then
    return GetInst("ResourceDataManager"):GetAnimationUploadSizeLimit()
  elseif resType == PLUGIN_PACKAGE_TYPE then
    return GetInst("ResourceService"):getPluginPackageUploadSizeLimit()
  elseif resType == CUSTOM_UI_TYPE then
    return GetInst("ResourceService"):getUIPackageUploadSizeLimit()
  elseif resType == CUSTOM_SOUND_TYPE then
    return GetInst("ResourceService"):getCustomAudioUploadSizeLimit()
  end
  return 0
end

function ResourceCenterCtrl:GetCurUploadResourceCount(resType)
  if resType == CUSTOM_MODEL_TYPE then
    return self.model:GetUploadedResCount()
  elseif resType == ANIMATION_TYPE then
    return ARMotionCapture:GetMotionFileUploadCount()
  elseif resType == PLUGIN_PACKAGE_TYPE then
    return #GetInst("ResourceService"):getPluginPackageUploadedList()
  elseif resType == CUSTOM_UI_TYPE then
    return #GetInst("ResourceService"):getUIPackageUploadedList()
  elseif resType == CUSTOM_SOUND_TYPE then
    return #GetInst("ResourceService"):getCustomAudioUploadedList()
  end
  return 0
end

function ResourceCenterCtrl:GetUploadResourceLimitCount(resType)
  if resType == CUSTOM_MODEL_TYPE then
    return self.model:GetTotalUploadedResCount()
  elseif resType == ANIMATION_TYPE then
    return GetInst("ResourceDataManager"):GetAnimationUploadCountLimit()
  elseif resType == PLUGIN_PACKAGE_TYPE then
    return GetInst("ResourceService"):getPluginPackageUploadMaxLimit()
  elseif resType == CUSTOM_UI_TYPE then
    return GetInst("ResourceService"):getUIPackageUploadMaxLimit()
  elseif resType == CUSTOM_SOUND_TYPE then
    return GetInst("ResourceService"):getCustomAudioUploadMaxLimit()
  end
  return 0
end

function ResourceCenterCtrl:GetCurUseSlotNum(resType)
  if resType == CUSTOM_MODEL_TYPE then
    return GetInst("ResourceDataManager"):GetPublicCurSlotNum()
  elseif resType == ANIMATION_TYPE then
    return ARMotionCapture:GetMotionFileCount()
  elseif resType == PLUGIN_PACKAGE_TYPE then
    return #GetInst("ResourceDataManager"):GetPluginPackageListFromLibrary()
  elseif resType == CUSTOM_UI_TYPE then
    return #GetInst("ResourceDataManager"):GetUIPackageListFromLibrary()
  elseif resType == CUSTOM_SOUND_TYPE then
    return #GetInst("ResourceDataManager"):GetCustomAudioList()
  end
  return 0
end

function ResourceCenterCtrl:GetTotalSlotNum(resType)
  if resType == CUSTOM_MODEL_TYPE then
    return GetInst("ResourceDataManager"):GetPublicTotalSlotNum()
  elseif resType == ANIMATION_TYPE then
    return GetInst("ResourceDataManager"):GetAnimationLocalFileLimit()
  elseif resType == PLUGIN_PACKAGE_TYPE then
    return GetInst("ResourceDataManager"):GetPluginPackageTotalSlotNum()
  elseif resType == CUSTOM_UI_TYPE then
    return GetInst("ResourceDataManager"):GetUIPackageTotalSlotNum()
  elseif resType == CUSTOM_SOUND_TYPE then
    return GetInst("ResourceDataManager"):GetCustomAudioTotalSlotNum()
  end
  return 0
end

function ResourceCenterCtrl:RefreshUploadResourceTips()
  local resType = self.define.ResourceTypes[self.define.current_labels[self.define.current_menu]]
  if CUSTOM_PIC_TYPE == resType then
    local curUseSpace, totalSpace, curResources, totalResources, curSlot, totalSlot = GetInst("UIManager"):GetCtrl("ResourceCenterCustomPicMgr"):PublicGetUploadTipsData()
    self.view:UpdateUploadTips(curUseSpace, totalSpace, curResources, totalResources, curSlot, totalSlot)
  else
    local curUseSpace, totalSpace, curResources, totalResources, curSlot, totalSlot = self:GetCurUserStorageSpace(resType), self:GetTotalStorageSpace(resType), self:GetCurUploadResourceCount(resType), self:GetUploadResourceLimitCount(resType), self:GetCurUseSlotNum(resType), self:GetTotalSlotNum(resType)
    self.view:UpdateUploadTips(curUseSpace, totalSpace, curResources, totalResources, curSlot, totalSlot)
  end
end

function ResourceCenterCtrl:SetResDetailsInfo(iconUI, resId)
  local filename = ResourceCenter:getResNameByResId(PUBLIC_LIB, resId)
  if not filename or type(filename) == "string" and filename == "" then
    print("=====SetResDetailsInfo can not get filename,resid:", resId)
    return
  end
  local custoModel = CustomModelMgr:getCustomModel(RES_MODEL_CLASS, filename)
  local modelType = ResourceCenterGetModelType(RES_MODEL_CLASS, filename)
  SetModelIcon(iconUI, filename, modelType)
end

function ResourceCenterCtrl:SetPublishedStatus(resIds)
  local num = #resIds
  for i = 1, num do
    GetInst("ResourceDataManager"):SetResourceStatusEx(resIds[i], PUBLISHED_STATUS)
  end
end

function ResourceCenterCtrl:DownLoadProgressCallBack(ret, progress)
  print("--ResourceCenterCtrl:DownLoadProgressCallBack(ret,progress)---", ret, progress)
end

function ResourceCenterCtrl:DownLoadCompleteCallBack(ret, usrdata)
  print("ResourceCenterCtrl:DownLoadCompleteCallBack(ret) -- ", ret)
  if ret == nil then
    if usrdata and usrdata.resStatus then
      self:FinishCurrentDownloadTask()
    end
    return
  end
  if type(ret.resId_) ~= "string" or ret.resId_ == "" then
    if ret.userdata_.resStatus then
      self:FinishCurrentDownloadTask()
    end
    return
  end
  if CSOWorld.unzipFile2StdioDir then
    local ret_ = CSOWorld:unzipFile2StdioDir(ret.des_file_, ret.dir_)
    if ret_ ~= 0 then
      if ret.userdata_.resStatus then
        self:FinishCurrentDownloadTask()
      end
      return ret_
    else
      if gFunc_isStdioFileExist(ret.des_file_) then
        gFunc_deleteStdioFile(ret.des_file_)
      end
      local filenum = ResourceCenter:getDownloadResNum(ret.tmp_dir_)
      local file_type = self.define.CustomResourceTypes.SINGLE_CUSTOM_MODEL
      local ret_v = true
      local filesinfo = {}
      for i = 1, filenum do
        local filename = ResourceCenter:getDownloadResFileName(i - 1)
        local nosufixxfilename = ""
        filename, nosufixxfilename = self.model:GetNoPathFileName(filename)
        local ftype = self.model:GetResFileType(filename)
        local srcFilePath = ret.dir_ .. filename
        local srcFilePathSub = ""
        local destFilePath = ""
        local destFilePathSub = ""
        if ftype == self.define.CustomResourceTypes.FULLY_CUSTOM_MODEL then
          destFilePath = "data/custommodel/fully/" .. filename
          file_type = ftype
        elseif ftype == self.define.CustomResourceTypes.ACTOR_CUSTOM_MODEL then
          destFilePath = "data/custommodel/actormodelmf/" .. filename
          file_type = ftype
        elseif ftype == self.define.CustomResourceTypes.SINGLE_CUSTOM_MODEL then
          destFilePath = "data/custommodel/" .. filename
        elseif ftype == self.define.CustomResourceTypes.PACKING_FULLY_CUSTOM_MODEL then
          destFilePath = "data/custommodel/fully/packing/" .. filename
          file_type = ftype
        elseif ftype == self.define.CustomResourceTypes.IMPORT_CUSTOM_MODEL then
          destFilePath = "data/custommodel/import/" .. filename
          destFilePathSub = "data/custommodel/import/" .. nosufixxfilename .. ".zip"
          srcFilePathSub = ret.dir_ .. nosufixxfilename .. ".zip"
          file_type = ftype
        end
        ret_v = ResourceCenter:copyNeededUploadFileToTempFolder(srcFilePath, destFilePath)
        if ret_v then
          if gFunc_isStdioFileExist(srcFilePath) then
            gFunc_deleteStdioFile(srcFilePath)
          end
          local fileentry = {fnosufixxname = nosufixxfilename, ft = ftype}
          table.insert(filesinfo, fileentry)
        else
          Log("Cpoy Download Files Failed!!!")
          break
        end
        if destFilePathSub ~= "" then
          ret_v = ResourceCenter:copyNeededUploadFileToTempFolder(srcFilePathSub, destFilePathSub)
          if ret_v then
            if gFunc_isStdioFileExist(srcFilePathSub) then
              gFunc_deleteStdioFile(srcFilePathSub)
            end
          else
            Log("Cpoy Download Files Failed!!!")
            break
          end
        end
      end
      for k = 1, filenum do
        local fileEntry = filesinfo[k]
        local nosufixxfilename = fileEntry.fnosufixxname
        local ftype = fileEntry.ft
        if file_type ~= self.define.CustomResourceTypes.SINGLE_CUSTOM_MODEL and ftype == self.define.CustomResourceTypes.SINGLE_CUSTOM_MODEL then
        else
          ResourceCenter:AddDownLoadResource(ret.userdata_.menuType, ret.resId_, nosufixxfilename)
          ResourceCenter:AddResToLibs(ret.userdata_.menuType, nosufixxfilename, ftype)
          if ret.userdata_.resStatus then
            GetInst("ResourceDataManager"):SetResourceStatusEx(ret.resId_, ret.userdata_.resStatus)
            break
          end
          GetInst("ResourceDataManager"):SetResourceStatusEx(ret.resId_, DOWNLOAD_STATUS)
          break
        end
      end
    end
  end
  self:RefreshResources()
  if ret.userdata_.resStatus then
    self:FinishCurrentDownloadTask()
  end
end

function ResourceCenterCtrl:PreviewResCompleteCallBack(ret)
  print("ResourceCenterCtrl:PreviewResCompleteCallBack(ret) -- ", ret)
  if ret == nil or type(ret.resId_) ~= "string" or ret.resId_ == "" then
    return
  end
  if CSOWorld.unzipFile2StdioDir then
    local ret_ = CSOWorld:unzipFile2StdioDir(ret.des_file_, ret.dir_)
    if ret_ ~= 0 then
      return ret_
    else
      if gFunc_isStdioFileExist(ret.des_file_) then
        gFunc_deleteStdioFile(ret.des_file_)
      end
      local filenum = ResourceCenter:getDownloadResNum(ret.tmp_dir_)
      local file_type = self.define.CustomResourceTypes.SINGLE_CUSTOM_MODEL
      local ret_v = true
      local filesinfo = {}
      for i = 1, filenum do
        local filename = ResourceCenter:getDownloadResFileName(i - 1)
        local nosufixxfilename = ""
        filename, nosufixxfilename = self.model:GetNoPathFileName(filename)
        local ftype = self.model:GetResFileType(filename)
        local srcFilePath = ret.dir_ .. filename
        local destdir = "data/custommodel_pre/"
        local destFilePath = ""
        local srcFilePathSub = ""
        local destFilePathSub = ""
        if ftype == self.define.CustomResourceTypes.FULLY_CUSTOM_MODEL then
          destdir = "data/custommodel_pre/fully/"
          destFilePath = "data/custommodel_pre/fully/" .. filename
          file_type = ftype
        elseif ftype == self.define.CustomResourceTypes.ACTOR_CUSTOM_MODEL then
          destdir = "data/custommodel_pre/actormodelmf/"
          destFilePath = "data/custommodel_pre/actormodelmf/" .. filename
          file_type = ftype
        elseif ftype == self.define.CustomResourceTypes.SINGLE_CUSTOM_MODEL then
          destFilePath = "data/custommodel_pre/" .. filename
        elseif ftype == self.define.CustomResourceTypes.PACKING_FULLY_CUSTOM_MODEL then
          destdir = "data/custommodel_pre/fully/packing/"
          destFilePath = "data/custommodel_pre/fully/packing/" .. filename
          file_type = ftype
        elseif ftype == self.define.CustomResourceTypes.IMPORT_CUSTOM_MODEL then
          destdir = "data/custommodel_pre/import/"
          destFilePath = "data/custommodel_pre/import/" .. filename
          destFilePathSub = "data/custommodel_pre/import/" .. nosufixxfilename .. ".zip"
          srcFilePathSub = ret.dir_ .. nosufixxfilename .. ".zip"
          file_type = ftype
        end
        if not gFunc_isStdioDirExist(destdir) then
          gFunc_makeStdioDir(destdir)
        end
        ret_v = ResourceCenter:copyNeededUploadFileToTempFolder(srcFilePath, destFilePath)
        if ret_v then
          if gFunc_isStdioFileExist(srcFilePath) then
            gFunc_deleteStdioFile(srcFilePath)
          end
          local fileentry = {fnosufixxname = nosufixxfilename, ft = ftype}
          table.insert(filesinfo, fileentry)
        else
          Log("PreviewResCompleteCallBack Cpoy Download Files Failed!!!")
          break
        end
        if destFilePathSub ~= "" then
          ret_v = ResourceCenter:copyNeededUploadFileToTempFolder(srcFilePathSub, destFilePathSub)
          if ret_v then
            if gFunc_isStdioFileExist(srcFilePathSub) then
              gFunc_deleteStdioFile(srcFilePathSub)
            end
          else
            Log("Cpoy Download Files Failed!!!")
            break
          end
        end
      end
      if 0 < #filesinfo then
        for k = 1, #filesinfo do
          local fileEntry = filesinfo[k]
          local nosufixxfilename = fileEntry.fnosufixxname
          local ftype = fileEntry.ft
          if file_type ~= self.define.CustomResourceTypes.SINGLE_CUSTOM_MODEL and ftype == self.define.CustomResourceTypes.SINGLE_CUSTOM_MODEL then
          else
            ResourceCenter:AddResToLibs(3, nosufixxfilename, ftype)
            break
          end
        end
        GetInst("ResourceService"):AddPreviewResToCache(ret.resId_, filesinfo)
      end
    end
  end
end

function ResourceCenterCtrl:clearMapNewAddModel()
  self.define.mapNewAddModel = {}
end

function ResourceCenterCtrl:IsNewModel(id)
  return self.define.mapNewAddModel[id]
end

function ResourceCenterCtrl:GetUploadedResSize(resId)
  return self.model:GetUploadedResSize(resId)
end

function ResourceCenterCtrl:StartUploadTask()
  print("ResourceCenterCtrl:StartUploadTask() --- ", self.define.current_upload_file)
  print(self.define.upload_queue)
  if #self.define.upload_queue > 0 then
    if GetInst("ResourceDataManager"):EnableUploadMaxLimit() and self:GetCurUploadResourceCount(CUSTOM_MODEL_TYPE) >= self:GetUploadResourceLimitCount(CUSTOM_MODEL_TYPE) then
      ShowGameTips(GetS(16173), 3)
      self:OnProcessUploadError(false)
      return
    end
    local taskData = self.define.upload_queue[1]
    if self.define.current_upload_file == taskData.fileName then
      return
    end
    self.define.current_upload_file = taskData.fileName
    threadpool:work(function(...)
      local needUpLoadFileName = taskData.fileName
      if CanNotBePublishedImportModel(needUpLoadFileName) then
        self:FinishCurrentUploadTask()
        return
      end
      self.model:GetNeededPackResNames(needUpLoadFileName)
      local needUploadFilesDir = self.model:CopyNeededUploadFilesToTmpFolder("data/custommodel", needUpLoadFileName)
      GetInst("ResourceService"):ReqPreUploadCdnUrl(needUploadFilesDir, taskData)
    end)
  end
end

function ResourceCenterCtrl:FinishCurrentUploadTask()
  print("ResourceCenterCtrl:FinishCurrentUploadTask() --- ", self.define.current_upload_file)
  print(self.define.upload_queue)
  local queueMax = #self.define.upload_queue
  if 0 < queueMax then
    for i = queueMax, 1, -1 do
      if self.define.current_upload_file == self.define.upload_queue[i].fileName then
        table.remove(self.define.upload_queue, i)
      end
    end
  end
  self.define.current_upload_file = ""
  self:StartUploadTask()
end

function ResourceCenterCtrl:ClearUploadQueue()
  self.define.current_upload_file = ""
  self.define.upload_queue = {}
end

function ResourceCenterCtrl:IsResourceUploading(fileName)
  return fileName == self.define.current_upload_file
end

function ResourceCenterCtrl:IsResourceInUploadQueue(fileName)
  for i, v in ipairs(self.define.upload_queue) do
    if fileName == v.fileName then
      return true
    end
  end
  return false
end

function ResourceCenterCtrl:OnProcessUploadError(bContinue)
  if bContinue then
    self:FinishCurrentUploadTask()
  else
    self:ClearUploadQueue()
  end
  self:RefreshResources()
  self:RefreshUploadResourceTips()
end

function ResourceCenterCtrl:StartDownloadTask()
  print("ResourceCenterCtrl:StartDownloadTask() --- ", self.define.current_download_file)
  print(self.define.download_queue)
  if #self.define.download_queue > 0 then
    local taskData = self.define.download_queue[1]
    if self.define.current_download_file == taskData.resId then
      return
    end
    self.define.current_download_file = taskData.resId
    local netdata = self.model:GetNetUploadDataByResID(taskData.resId)
    if netdata then
      GetInst("ResourceService"):reqDownLoadOneRes(netdata, taskData)
      reLoadBackPackDevDef = true
      OnChangeResourceData()
    end
  end
end

function ResourceCenterCtrl:FinishCurrentDownloadTask()
  print("ResourceCenterCtrl:FinishCurrentDownloadTask() --- ", self.define.current_download_file)
  print(self.define.download_queue)
  local queueMax = #self.define.download_queue
  if 0 < queueMax then
    for i = queueMax, 1, -1 do
      if self.define.current_download_file == self.define.download_queue[i].resId then
        table.remove(self.define.download_queue, i)
      end
    end
  end
  self.define.current_download_file = ""
  threadpool:wait(1)
  self:StartDownloadTask()
end

function ResourceCenterCtrl:ClearDownloadQueue()
  self.define.current_download_file = ""
  self.define.download_queue = {}
end

function ResourceCenterCtrl:IsResourceDownloading(resId)
  return resId == self.define.current_download_file
end

function ResourceCenterCtrl:IsResourceInDownloadQueue(resId)
  for i, v in ipairs(self.define.download_queue) do
    if resId == v.resId then
      return true
    end
  end
  return false
end

function ResourceCenterCtrl:StartCancelUploadTask()
  print("ResourceCenterCtrl:StartCancelUploadTask() --- ", self.define.current_cancel_upload_file)
  print(self.define.cancel_upload_queue)
  if #self.define.cancel_upload_queue > 0 then
    local taskData = self.define.cancel_upload_queue[1]
    if self.define.current_cancel_upload_file == taskData.resId then
      return
    end
    self.define.current_cancel_upload_file = taskData.resId
    threadpool:work(function(...)
      GetInst("ResourceService"):CancelUploadTask(taskData.resId, taskData)
    end)
  end
end

function ResourceCenterCtrl:FinishCurrentCancelUploadTask()
  print("ResourceCenterCtrl:FinishCurrentCancelUploadTask() --- ", self.define.current_cancel_upload_file)
  print(self.define.cancel_upload_queue)
  local queueMax = #self.define.cancel_upload_queue
  if 0 < queueMax then
    for i = queueMax, 1, -1 do
      if self.define.current_cancel_upload_file == self.define.cancel_upload_queue[i].resId then
        table.remove(self.define.cancel_upload_queue, i)
      end
    end
  end
  self.define.current_cancel_upload_file = ""
  self:StartCancelUploadTask()
end

function ResourceCenterCtrl:ClearCancelUploadQueue()
  self.define.current_cancel_upload_file = ""
  self.define.cancel_upload_queue = {}
end

function ResourceCenterCtrl:OnEscape()
  if self.define.manageState == 1 then
    self:SetManageState(0)
  elseif getglobal("MousePickItem"):IsShown() then
    UIEndDrag("MousePickItem")
  else
    self:CloseBtnClicked()
  end
end

function ResourceCenterCtrl:OnHelpClick()
  GetInst("UIManager"):Open("CommonHelp", {
    textTitle = GetS(16147),
    textContent = GetS(16148)
  })
end

function ResourceCenterCtrl:HideResourceListBoxItemTexture(btnName)
  self.view:HideResourceListBoxItemTexture(btnName)
end

function ResourceCenterCtrl:SetDownloadGoodsBanResList(list)
  self.model:SetDownloadGoodsBanResList(list)
end

function ResourceCenterCtrl:IsInBanResList(resId)
  return self.model:IsInBanResList(resId)
end

function ResourceCenterCtrl:AddToBanResList(resId)
  self.model:AddToBanResList(resId)
end

function ResourceCenterCtrl:ResourceCenterNetExceptionHandle(errorCode)
  if errorCode == GetInst("ResourceDataManager").define.UPLOAD_FILEDIR_NOTEXIST or errorCode == GetInst("ResourceDataManager").define.UPLOAD_PULL_CDNADDR_ERROR or errorCode == GetInst("ResourceDataManager").define.UPLOAD_COMPRESSFILE_FALLED or errorCode == GetInst("ResourceDataManager").define.UPLOAD_SERVERSPACE_NOTENOUGH or errorCode == GetInst("ResourceDataManager").define.UPLOAD_MD5CHECK_FAILED or errorCode == GetInst("ResourceDataManager").define.UPLOAD_NETPROCCESS_FAILED then
    self:OnProcessUploadError(true)
  end
end

function ResourceCenterCtrl:ResourceCenter_OnUpdate()
  self.view:UpdateUI_WaterMark_UI()
end

function ResourceCenterCtrl:UploadTestBtnClicked()
  local transData = {}
  local invalidData = {}
  local oldVersionData = {}
  local fromType = self.define.menuTypes[self.define.current_menu]
  local fromIndex = self.define.current_folder - 1
  local restype = self.define.ResourceTypes[self.define.current_labels[self.define.current_menu]]
  local folderData = self.define.foldersTable[self.define.current_folder]
  if fromType ~= RES_MODEL_CLASS then
    return
  end
  if restype ~= CUSTOM_MODEL_TYPE then
    return
  end
  for i = 1, folderData:getModelNum() do
    if self.define.selected_resources[i] then
      local status = folderData:getResourceLocalStatus(i - 1)
      local filename = folderData:getModelName(i - 1)
      if filename ~= "" and ResourceCenter:checkUploadedResLocalStatus(fromType, filename, restype) then
        local customModel = CustomModelMgr:getCustomModel(fromType, filename)
        if customModel and customModel:getModelType() == BLOCK_MODEL then
          if customModel.convert2SmallRoutine and customModel:convert2SmallRoutine(fromType) == 0 then
            GetInst("ResourceService"):ReqPreUploadCdnUrlTest("data/custommodel/" .. filename .. ".txt")
            break
          end
        else
          local fullyCustomModel = FullyCustomModelMgr:findFullyCustomModel(fromType, filename, true)
          if fullyCustomModel and fullyCustomModel.convert2SmallRoutine and fullyCustomModel:convert2SmallRoutine(fromType) == 0 then
            GetInst("ResourceService"):ReqPreUploadCdnUrlTest("data/custommodel/" .. filename .. ".txt")
            break
          end
        end
      end
    end
  end
  self:SetManageState(0)
end

function ResourceCenterCtrl:CreateBoardBtnClicked()
  if IsStandAloneMode() then
    return
  end
  GetInst("UIManager"):Open("ResourceCenterCreateBoard")
end

function ResourceCenterCtrl:ImportModelBtnClicked()
  if IsStandAloneMode() then
    return
  end
  local fileName = gFuncGetOpenFileName(2)
  if fileName ~= "" then
    local desFile = ImportCustomModelMgr:copyModelZipFromStudioToRes(fileName)
    if desFile ~= "" then
      GetInst("OpenRCImportModelViewMgr"):OpenUI({resfile = desFile})
    end
  end
end

function ResourceCenterCtrl:OnRotateMouseDown()
  self:OnClick()
  local modelViewData = self.model:GetModelViewData() or {}
  local viewUI = self.view.ModelView
  modelViewData.yawAngle = viewUI:getCameraYaw()
  modelViewData.pitchAngle = viewUI:getCameraPitch()
  modelViewData.cameraX, modelViewData.cameraY, modelViewData.cameraZ = viewUI:getCameraPosition(modelViewData.cameraX, modelViewData.cameraY, modelViewData.cameraZ)
  modelViewData.rotateDir = ""
  self.model:SetModelViewData(modelViewData)
end

function ResourceCenterCtrl:OnRotateMouseMove()
  if not self.view.ModelView then
    return
  end
  if arg5 == 0 then
    local viewData = self.model:GetModelViewData()
    local viewUI = self.view.ModelView
    if viewData.rotateDir == "" then
      if math.abs(arg4 - arg2) > math.abs(arg3 - arg1) then
        viewData.rotateDir = "vertical"
      elseif math.abs(arg4 - arg2) < math.abs(arg3 - arg1) then
        viewData.rotateDir = "horizontal"
      end
    end
    if viewData.rotateDir == "vertical" then
      local angleY = viewData.pitchAngle + (arg4 - arg2)
      viewUI:setCameraAngle(viewData.yawAngle, angleY, 0)
      local r = self.define.VIEW_RADIUS
      local y = math.sin(math.rad(angleY)) * r
      local tmpR = math.cos(math.rad(angleY)) * r
      local z = math.cos(math.rad(viewData.yawAngle)) * tmpR
      local x = math.sin(math.rad(viewData.yawAngle)) * tmpR
      viewUI:setCameraPosition(-x, y + 1000, -z)
    elseif viewData.rotateDir == "horizontal" then
      local angleX = viewData.yawAngle + (arg3 - arg1)
      viewUI:setCameraAngle(angleX, viewData.pitchAngle, 0)
      local r = self.define.VIEW_RADIUS
      local tmpR = math.cos(math.rad(viewData.pitchAngle)) * r
      local z = math.cos(math.rad(angleX)) * tmpR
      local x = math.sin(math.rad(angleX)) * tmpR
      viewUI:setCameraPosition(-x, viewData.cameraY, -z)
    end
  end
end

function ResourceCenterCtrl:MoveAnimationFolder(fromType, targetType, animId)
  if fromType == targetType then
    return
  end
  if targetType == MAP_MODEL_CLASS then
    ARMotionCapture:MoveGeneraMotionToMapMoton(animId)
  elseif targetType == RES_MODEL_CLASS then
    ARMotionCapture:MoveMapMotionToGeneraMotion(animId)
  end
  local motionData = ARMotionCapture:GetSingleMotionData(animId)
  local motionID = 0
  local motionType = 0
  if motionData then
    for _, motion in pairs(motionData.Motion) do
      if motion.FileName and motion.FileName ~= "" then
        local fromPath = ResourceCenterGetAnimationFolderByClass(fromType) .. motion.FileName .. ".cmt"
        local targetPath = ResourceCenterGetAnimationFolderByClass(targetType) .. motion.FileName .. ".cmt"
        if gFunc_isFileExist(fromPath) and not gFunc_isFileExist(targetPath) then
          local ret = ResourceCenter:copyNeededUploadFileToTempFolder(fromPath, targetPath)
          if ResourceCenterAnimationTest then
            print("\230\139\183\232\180\157\229\138\168\228\189\156\232\181\132\230\186\144\239\188\154", ret, fromPath, targetPath)
          end
        end
        motionID = motion.MotionID
        motionType = motion.MotionType
      end
    end
    local worldType = 0
    local owid = 0
    if ClientCurGame:isInGame() then
      local desc = AccountManager:getCurWorldDesc()
      if desc then
        worldType = desc.worldtype
      end
      owid = CurWorld and CurWorld:getOWID() or 0
    end
    if motionData.DataType == MotionDataType.SINGLE then
      statisticsInGameToStr(30045, worldType, motionType, motionID, owid)
    elseif motionData.DataType == MotionDataType.GROUP then
      statisticsInGameToStr(30045, worldType, "-1", animId, owid)
    end
  end
end

function ResourceCenterCtrl:RemoveAnimation(menuType, animId)
  ARMotionCapture:DeleteMotionData(animId, menuType)
end

function ResourceCenterCtrl:canMoveAnimation(animId, menuType)
  local motionData = ARMotionCapture:GetSingleMotionData(animId)
  if not motionData then
    return false
  end
  local fileFolder = ResourceCenterGetAnimationFolderByClass(menuType)
  for _, motion in pairs(motionData.Motion) do
    if motion.FileName and motion.FileName ~= "" then
      local filePath = fileFolder .. motion.FileName .. ".cmt"
      if not gFunc_isFileExist(filePath) then
        return false
      end
    end
  end
  return true
end

function ResourceCenterCtrl:canDeleteAnimation(animId, menuType)
  return true
end

function ResourceCenterCtrl:canUploadAnimation(animId, menuType)
  if menuType == MAP_MODEL_CLASS then
    return false
  end
  local motionData = ARMotionCapture:GetSingleMotionData(animId)
  if not motionData then
    return false
  end
  local selfUin = AccountManager:getUin()
  if motionData.AuthUin ~= selfUin then
    return false
  end
  local isAllUploaded = true
  for _, motion in pairs(motionData.Motion) do
    if motion.AuthUin ~= selfUin then
      return false
    end
    if motion.NeedUpload == true then
      isAllUploaded = false
    end
  end
  if isAllUploaded then
    return false
  end
  return true
end

function ResourceCenterCtrl:canCancelUploadAnimation(animId, menuType)
  if menuType == MAP_MODEL_CLASS then
    return false
  end
  local motionData = ARMotionCapture:GetSingleMotionData(animId)
  if not motionData then
    return false
  end
  local selfUin = AccountManager:getUin()
  if motionData.AuthUin ~= selfUin then
    return false
  end
  for _, motion in pairs(motionData.Motion) do
    if motion.NeedUpload == false then
      return true
    end
  end
  return false
end

function ResourceCenterCtrl:canDownloadAnimation(animId, menuType)
  if menuType == MAP_MODEL_CLASS then
    return false
  end
  local motionData = ARMotionCapture:GetSingleMotionData(animId)
  if not motionData then
    return false
  end
  for _, motion in pairs(motionData.Motion) do
    if motion.NeedDownload == true then
      return true
    end
  end
  return false
end

function ResourceCenterCtrl:UploadAnimations(transData)
  local selfUin = AccountManager:getUin()
  if ResourceCenterAnimationTest then
    print(transData)
  end
  for i, v in ipairs(transData) do
    local fileName = v.fileName
    local motionData = ARMotionCapture:GetSingleMotionData(fileName)
    if motionData then
      for _, motion in pairs(motionData.Motion) do
        if motion.NeedUpload == true and selfUin == motion.AuthUin then
          local param = {
            motionID = motion.MotionID,
            motionType = motion.MotionType,
            callback = function()
              print("upload motion file callback", fileName, motion.MotionID, motion.MotionType)
              self:RefreshResources()
              if GetInst("SceneEditorMsgHandler") then
                GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.single_animation_status_update, v)
              end
            end
          }
          ARMotionCapture:UpLoadMotionFile(param)
        end
      end
    end
  end
end

function ResourceCenterCtrl:CancelUploadAnimations(transData)
  for i, v in ipairs(transData) do
    local fileName = v.fileName
    ARMotionCapture:CancleMotionFile(fileName)
    self:RefreshResources()
    if GetInst("SceneEditorMsgHandler") then
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.single_animation_status_update, v)
    end
  end
end

function ResourceCenterCtrl:DownloadAnimations(transData)
  for i, v in ipairs(transData) do
    local fileName = v.fileName
    local motionData = ARMotionCapture:GetSingleMotionData(fileName)
    if motionData then
      for _, motion in pairs(motionData.Motion) do
        if motion.NeedDownload == true then
          local param = {
            motionID = motion.MotionID,
            motionType = motion.MotionType,
            uin = motion.AuthUin,
            callback = function()
              print("download motion file callback", fileName, motion.MotionID, motion.MotionType, motion.AuthUin)
              self:RefreshResources()
              if GetInst("SceneEditorMsgHandler") then
                GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.single_animation_status_update, v)
              end
            end
          }
          ARMotionCapture:DownloadMotionFile(param)
        end
      end
    end
  end
end

function ResourceCenterCtrl:ShortcutOnShow()
  local openType = GetInst("ResourceDataManager"):GetIsFromLobby()
  if openType ~= ResourceCenterOpenFrom.FromMap then
    self.view:RefreshShortCutMask(true)
  else
    self.view:RefreshShortCutMask(false)
  end
end

function ResourceCenterCtrl:OnShow()
  if GetInst("SceneEditorMsgHandler") then
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.frame.show, {
      name = "ResourceCenterShortcut"
    })
  end
end

function ResourceCenterCtrl:OnHide()
  if GetInst("SceneEditorMsgHandler") then
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.frame.hide, {
      name = "ResourceCenterShortcut"
    })
  end
end

function ResourceCenterCtrl:GetMenuType()
  return self.define.menuTypes[self.define.current_menu]
end
