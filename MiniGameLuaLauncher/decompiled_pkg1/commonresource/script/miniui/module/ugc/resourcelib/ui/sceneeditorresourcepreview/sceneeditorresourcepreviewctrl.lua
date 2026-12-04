local SceneEditorResourcePreviewCtrl = ClassEx("SceneEditorResourcePreviewCtrl")

function SceneEditorResourcePreviewCtrl:Create(param)
  return ClassList.SceneEditorResourcePreviewCtrl.new(param)
end

function SceneEditorResourcePreviewCtrl:Init(param)
  print("SceneEditorResourcePreviewCtrl:init")
  self.define = {}
  self.incomingParam = param.incomingParam
  print(self.incomingParam.test)
  self.parasiticCls = param.parasiticCls
  self.define.SHOWUITYPE = {
    NOTHING = 0,
    PICTURE = 1,
    MODEL = 2,
    AUDIO = 3,
    ACTION_MODEL = 4
  }
  self.define.CLASSIFY = {
    BLOCK = 1,
    ACTOR = 2,
    PROPS = 3,
    PLAYMODE = 4,
    UI = 5,
    STATE = 6,
    PLOT = 7,
    FORMULA = 8,
    FURNACE = 9,
    PLUGIN_PACKAGE = 10,
    MODEL = 11,
    ACTION_MODEL = 12,
    PICTURE = 13,
    AUDIO = 14
  }
  self.define.LIB_TYPES = {MAP_LIB = MAP_MODEL_CLASS, TOTAL_LIB = RES_MODEL_CLASS}
  self.define.OFFICIAL_BUF_ICON_PATH = "ui/bufficons/"
  self.define.PICTURE_SUFFIX = ".png"
  self.define.DEFAULT_RES = {
    CUSTOM_PIC = "items/unknown.png",
    PLUGIN_PACKAGE = "ui/mobile/texture0/bigtex/cjk_tydt02.png",
    AUDIO = "ui://ugc_sceneeditor/image/img_resourcelibrary_music_bak"
  }
  self.define.MOTION_CONFIG = {
    [g_enum_comm.MotionType.CUSTOM] = {
      animationId = g_enum_comm.MotionType.CUSTOM,
      nameID = 12583,
      icon = "ui://ugc_sceneeditor/resource/mainFrame/view/textures/icon_act_default"
    },
    [g_enum_comm.MotionType.STAND] = {
      animationId = g_enum_comm.MotionType.STAND,
      nameID = 12515,
      icon = "ui://ugc_sceneeditor/resource/mainFrame/view/textures/icon_act_walk"
    },
    [g_enum_comm.MotionType.RUN] = {
      animationId = g_enum_comm.MotionType.RUN,
      nameID = 12516,
      icon = "ui://ugc_sceneeditor/resource/mainFrame/view/textures/icon_act_run"
    },
    [g_enum_comm.MotionType.LIE_DOWN] = {
      animationId = g_enum_comm.MotionType.LIE_DOWN,
      nameID = 12517,
      icon = "ui://ugc_sceneeditor/resource/mainFrame/view/textures/icon_act_lie"
    },
    [g_enum_comm.MotionType.SIT_DOWN] = {
      animationId = g_enum_comm.MotionType.SIT_DOWN,
      nameID = 12518,
      icon = "ui://ugc_sceneeditor/resource/mainFrame/view/textures/icon_act_set"
    },
    [g_enum_comm.MotionType.SWIMMING] = {
      animationId = g_enum_comm.MotionType.SWIMMING,
      nameID = 12519,
      icon = "ui://ugc_sceneeditor/resource/mainFrame/view/textures/icon_act_swim"
    },
    [g_enum_comm.MotionType.ATTACK] = {
      animationId = g_enum_comm.MotionType.ATTACK,
      nameID = 12520,
      icon = "ui://ugc_sceneeditor/resource/mainFrame/view/textures/icon_act_atk"
    },
    [g_enum_comm.MotionType.DIE] = {
      animationId = g_enum_comm.MotionType.DIE,
      nameID = 12521,
      icon = "ui://ugc_sceneeditor/resource/mainFrame/view/textures/icon_act_dead"
    },
    [g_enum_comm.MotionType.BEAR_ATTACK] = {
      animationId = g_enum_comm.MotionType.BEAR_ATTACK,
      nameID = 12522,
      icon = "ui://ugc_sceneeditor/resource/mainFrame/view/textures/icon_act_strike"
    },
    [g_enum_comm.MotionType.SAY_HELLO] = {
      animationId = g_enum_comm.MotionType.SAY_HELLO,
      nameID = 15250,
      icon = "ui://ugc_sceneeditor/resource/mainFrame/view/textures/icon100140"
    },
    [g_enum_comm.MotionType.THINK_DOWN] = {
      animationId = g_enum_comm.MotionType.THINK_DOWN,
      nameID = 15251,
      icon = "ui://ugc_sceneeditor/resource/mainFrame/view/textures/icon100162"
    },
    [g_enum_comm.MotionType.WEEP] = {
      animationId = g_enum_comm.MotionType.WEEP,
      nameID = 15252,
      icon = "ui://ugc_sceneeditor/resource/mainFrame/view/textures/icon100159"
    },
    [g_enum_comm.MotionType.GET_ANGRY] = {
      animationId = g_enum_comm.MotionType.GET_ANGRY,
      nameID = 15253,
      icon = "ui://ugc_sceneeditor/resource/mainFrame/view/textures/icon100158"
    },
    [g_enum_comm.MotionType.STRETCH_ONESELF] = {
      animationId = g_enum_comm.MotionType.STRETCH_ONESELF,
      nameID = 15254,
      icon = "ui://ugc_sceneeditor/resource/mainFrame/view/textures/icon100163"
    },
    [g_enum_comm.MotionType.VICTORY] = {
      animationId = g_enum_comm.MotionType.VICTORY,
      nameID = 15255,
      icon = "ui://ugc_sceneeditor/resource/mainFrame/view/textures/icon100155"
    },
    [g_enum_comm.MotionType.THANKS] = {
      animationId = g_enum_comm.MotionType.THANKS,
      nameID = 15256,
      icon = "ui://ugc_sceneeditor/resource/mainFrame/view/textures/icon100131"
    },
    [g_enum_comm.MotionType.LEISURE_ACTION] = {
      animationId = g_enum_comm.MotionType.LEISURE_ACTION,
      nameID = 15257,
      icon = "ui://ugc_sceneeditor/resource/mainFrame/view/textures/icon100130"
    },
    [g_enum_comm.MotionType.FALL_GROUND] = {
      animationId = g_enum_comm.MotionType.FALL_GROUND,
      nameID = 15258,
      icon = "ui://ugc_sceneeditor/resource/mainFrame/view/textures/icon100157"
    },
    [g_enum_comm.MotionType.POSE] = {
      animationId = g_enum_comm.MotionType.POSE,
      nameID = 15259,
      icon = "ui://ugc_sceneeditor/resource/mainFrame/view/textures/icon100133"
    }
  }
  self.define.DESC_TYPE = {
    NAME = 1,
    RES_TYPE = 2,
    DESC = 3,
    DURATION = 4,
    TRIGGER_CONDITION = 5,
    MATERIAL = 6,
    BURN_TIME = 7,
    LOW_TEMP_PRODUCT = 8,
    MEDIUM_TEMP_PRODUCT = 9,
    HIGH_TEMP_PRODUCT = 10,
    STATE = 11,
    FILE_SIZE = 12,
    MODEL_TYPE = 13,
    MINI_NUM = 14,
    MOTION_MASK = 15,
    PIC_SIZE = 16,
    AUDIO_TYPE = 17,
    TIME = 18
  }
  self.define.DESC_CONFIG = {
    [self.define.DESC_TYPE.NAME] = {
      nameID = 13047,
      descType = 1,
      defaultStr = "\229\144\141\231\167\176"
    },
    [self.define.DESC_TYPE.RES_TYPE] = {
      nameID = 20405,
      descType = 2,
      defaultStr = "\232\181\132\230\186\144\231\177\187\229\158\139"
    },
    [self.define.DESC_TYPE.DESC] = {
      nameID = 156,
      descType = 3,
      defaultStr = "\230\143\143\232\191\176"
    },
    [self.define.DESC_TYPE.DURATION] = {
      nameID = 4657,
      descType = 4,
      defaultStr = "\230\140\129\231\187\173\230\151\182\233\151\180"
    },
    [self.define.DESC_TYPE.TRIGGER_CONDITION] = {
      nameID = 11029,
      descType = 5,
      defaultStr = "\232\167\166\229\143\145\231\155\174\230\160\135"
    },
    [self.define.DESC_TYPE.MATERIAL] = {
      nameID = 1244,
      descType = 6,
      defaultStr = "\233\156\128\232\166\129\230\157\144\230\150\153"
    },
    [self.define.DESC_TYPE.BURN_TIME] = {
      nameID = 1248,
      descType = 7,
      defaultStr = "\231\135\131\231\131\167\230\151\182\233\151\180"
    },
    [self.define.DESC_TYPE.LOW_TEMP_PRODUCT] = {
      nameID = 1560,
      descType = 8,
      defaultStr = "\228\189\142\230\184\169\228\186\167\231\137\169"
    },
    [self.define.DESC_TYPE.MEDIUM_TEMP_PRODUCT] = {
      nameID = 1562,
      descType = 9,
      defaultStr = "\228\184\173\230\184\169\228\186\167\231\137\169"
    },
    [self.define.DESC_TYPE.HIGH_TEMP_PRODUCT] = {
      nameID = 1563,
      descType = 10,
      defaultStr = "\233\171\152\230\184\169\228\186\167\231\137\169"
    },
    [self.define.DESC_TYPE.STATE] = {
      nameID = 9550,
      descType = 11,
      defaultStr = "\231\138\182\230\128\129"
    },
    [self.define.DESC_TYPE.FILE_SIZE] = {
      nameID = 20408,
      descType = 12,
      defaultStr = "\230\150\135\228\187\182\229\164\167\229\176\143"
    },
    [self.define.DESC_TYPE.MODEL_TYPE] = {
      nameID = 20409,
      descType = 13,
      defaultStr = "\230\168\161\229\158\139\231\177\187\229\158\139"
    },
    [self.define.DESC_TYPE.MINI_NUM] = {
      nameID = 20407,
      descType = 14,
      defaultStr = "\228\189\156\232\128\133\232\191\183\228\189\160\229\143\183"
    },
    [self.define.DESC_TYPE.MOTION_MASK] = {
      nameID = 20406,
      descType = 15,
      defaultStr = "\229\138\168\228\189\156\230\160\135\232\174\176"
    },
    [self.define.DESC_TYPE.PIC_SIZE] = {
      nameID = 300039,
      descType = 16,
      defaultStr = "\229\155\190\231\137\135\229\176\186\229\175\184"
    },
    [self.define.DESC_TYPE.AUDIO_TYPE] = {
      nameID = 300359,
      descType = 17,
      defaultStr = "\233\159\179\233\162\145\231\177\187\229\158\139"
    },
    [self.define.DESC_TYPE.TIME] = {
      nameID = 25417,
      descType = 18,
      defaultStr = "\230\151\182\233\149\191"
    }
  }
  self.define.RES_TYPE_STRID = {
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
  self.curBackpackSelectedItemData = nil
  self:ResetModelViewData()
end

function SceneEditorResourcePreviewCtrl:ResetModelViewData()
  self.define.modelViewData = {
    yawAngle = 0,
    pitchAngle = 0,
    cameraX = 0,
    cameraY = 0,
    cameraZ = 0,
    rotateDir = "",
    radius = 500,
    cameraYOffset = 100,
    modelScale = 1,
    viewAngle = 0,
    touchStartX = -1,
    touchStartY = -1
  }
end

function SceneEditorResourcePreviewCtrl:OnShow()
  print("SceneEditorResourcePreviewCtrl:OnShow")
  self.view = self.parasiticCls.previewViewInst
  self.model = self.parasiticCls.previewModelInst
  self:UnRegisterListener()
  self:RegisterListener()
  self.curBackpackSelectedItemData = GetInst("SceneEditorResourceUIHelp"):GetResBackpackSelectedItemData()
  if self.curBackpackSelectedItemData == nil then
    self.view:ShowUiByType(self.define.SHOWUITYPE.NOTHING)
    return
  end
  self:UpdatePreview()
end

function SceneEditorResourcePreviewCtrl:RegisterListener()
  self.view.showBehaviorDialogBtn:addEventListener(UIEventType_Click, function(context)
    self.view:BehavorPickDialogVisible(true)
  end, 101)
  self.view.hideBehaviorDialogBtn:addEventListener(UIEventType_Click, function(context)
    self.view:BehavorPickDialogVisible(false)
  end, 101)
  self.view.behaviorPickDialogMotionList:addEventListener(UIEventType_ClickItem, function(context)
    if self.MotionListClickItem then
      self:MotionListClickItem(self.view.behaviorPickDialogMotionList, context)
    end
  end, 101)
  self.view.audioControlBtn:addEventListener(UIEventType_Click, function(context)
    if self.AudioControlClick then
      self:AudioControlClick(self.view.audioControlBtn, context)
    end
  end, 101)
  if self.view.audioControlBtn then
    self.audioFinishKey = GetInst("MiniUIEventDispatcher"):addGameEventListener(self.view.audioControlBtn, "GE_PLAY_SOUND_FINISH", function(obj, eventName)
      self.lastPlayAudioId = nil
      self.view:UpdateAudioCurProgress(0, "0:00")
      self.view:UpdateAudioControlState(false)
      if self.audioControlBtnSchedulerKey then
        GetInst("MiniUIScheduler"):unreg(self.audioControlBtnSchedulerKey)
      end
      self.audioControlBtnSchedulerKey = nil
    end)
  end
  self.view.previewModel:addEventListener(UIEventType_TouchBegin, function(context)
    self.view:ModelViewTouchBegin(context)
  end, 101)
  self.view.previewModel:addEventListener(UIEventType_TouchMove, function(context)
    self.view:ModelViewTouchMove(context)
  end, 101)
  self.view.sliderProgress:addEventListener(UIEventType_Changed, function(context)
    local dataValue = context:getDataValue()
    if type(dataValue) ~= "boolean" or dataValue == false then
      return
    end
    if not self.view.sliderProgress then
      return
    end
    local curValue = self.view.sliderProgress:getValue()
    if type(curValue) ~= "number" then
      return
    end
    if curValue < self.view.sliderProgress:getMin() or curValue > self.view.sliderProgress:getMax() then
      return
    end
    local curValueMs = curValue * 1000
    FmodSoundSystemEX:GetSingletonPtr():setTriggerSoundPosition(curValueMs)
  end, 101)
  if self.view.behaviorPickDialogMotionList then
    self.behaviorPickDialogMotionListCb = true
    GetInst("MiniUIComponents"):setCallback(self.view.behaviorPickDialogMotionList, "GList.itemRenderer", function(comp, idx, obj)
      if self.view and self.view.MotionListItemRenderer then
        local fileName = self.curBackpackSelectedItemData.fileName
        local firstClassifyID = self.curBackpackSelectedItemData.firstClassify
        if firstClassifyID == self.define.CLASSIFY.ACTION_MODEL then
          idx = idx + 1
        end
        local itemData = self.model:GetMotionConfigItemByIndex(idx)
        self.view:MotionListItemRenderer(comp, itemData, obj)
        if firstClassifyID ~= self.define.CLASSIFY.ACTION_MODEL then
          obj:setGrayed(false)
          obj:setTouchable(true)
          return
        end
        if not fileName then
          return
        end
        local motionData = self.model:GetMotionData(fileName)
        if not motionData then
          return
        end
        if motionData.Motion[self.define.MOTION_CONFIG[idx].animationId] then
          obj:setGrayed(false)
          obj:setTouchable(true)
        else
          obj:setGrayed(true)
          obj:setTouchable(false)
        end
      end
    end)
  end
  if self.view.previewDetailList then
    GetInst("MiniUIComponents"):setCallback(self.view.previewDetailList, "GList.itemRenderer", function(comp, idx, obj)
      if self.view and self.view.DescListItemRenderer then
        local descInfoItem = self.model:GetDescInfoTabItem(idx)
        self.view:DescListItemRenderer(comp, descInfoItem, obj)
      end
    end)
  end
  self.msgHandlerFuncTable = self:MsgHandlerList()
  GetInst("SceneEditorMsgHandler"):regByEventTab(self.msgHandlerFuncTable)
end

function SceneEditorResourcePreviewCtrl:MsgHandlerList()
  local msgHandlerTable = {
    [SceneEditorResourceDef.event.single_check_item] = function(eventName, param)
      self.curBackpackSelectedItemData = param.data
      self:UpdatePreview()
    end,
    [SceneEditorResourceDef.event.single_check_item_preview] = function(eventName, param)
      self.curBackpackSelectedItemData = param.data
      self:UpdatePreview()
    end,
    [SceneEditorResourceDef.event.refish_single_itemview] = function(eventName, param)
      if not param then
        return
      end
      if self.curBackpackSelectedItemData == nil or self.curBackpackSelectedItemData.resourceID == param.resourceID then
        self.curBackpackSelectedItemData = param
      else
        return
      end
      self:UpdatePreview()
    end
  }
  return msgHandlerTable
end

function SceneEditorResourcePreviewCtrl:UpdatePreview()
  if not self.model or not self.view then
    return
  end
  if not self.curBackpackSelectedItemData then
    self.view:ShowUiByType(self.define.SHOWUITYPE.NOTHING)
    self:StopAudioPlay()
    return
  end
  local firstClassifyID = self.curBackpackSelectedItemData.firstClassify
  local secondClassifyId = self.curBackpackSelectedItemData.secondClassify
  if firstClassifyID == self.define.CLASSIFY.PLUGIN_PACKAGE or firstClassifyID == self.define.CLASSIFY.UI then
    return
  end
  self.model:UpdatePreviewInfo(self.curBackpackSelectedItemData.PreviewInfo)
  local modelSourceType = self.model:GetModelSourceType()
  local colorId = self.curBackpackSelectedItemData.colorId or 1
  local notOfficial = colorId ~= SceneEditorResourceDef.resourceSource.OFFICIAL
  self:UpdateResDescInfo()
  self:StopAudioPlay()
  self.view:UpdateAudioControlState(false)
  self:ResetModelViewData()
  self.view:ResetModelViewParam()
  self.view:SetActorPosition(0, 0, 0)
  if firstClassifyID == self.define.CLASSIFY.BLOCK or firstClassifyID == self.define.CLASSIFY.PROPS or firstClassifyID == self.define.CLASSIFY.PLAYMODE then
    self.view:ShowUiByType(self.define.SHOWUITYPE.PICTURE)
    local infoDef = ItemDefCsv:get(self.curBackpackSelectedItemData.resourceID)
    if infoDef == nil then
      return
    end
    MiniuiSetItemIcon(infoDef.ID, self.view.previewPic)
  elseif firstClassifyID == self.define.CLASSIFY.ACTOR then
    self.view:ShowUiByType(self.define.SHOWUITYPE.MODEL)
    local monsterId = self.model:ConvertEggIdToMonsterId(self.curBackpackSelectedItemData.resourceID, self.curBackpackSelectedItemData.uuid)
    local monsterDef
    if not monsterId then
      monsterDef = self.model:GetCustomMonsterDef(self.curBackpackSelectedItemData.InvolvedID, self.curBackpackSelectedItemData.uuid)
      if not monsterDef then
        return
      end
      monsterId = monsterDef.ID
    end
    local actorBody = UIActorBodyManager:getMonsterBody(monsterId, true)
    if not actorBody then
      return
    end
    monsterDef = monsterDef or DefMgr:getMonsterDef(monsterId)
    if monsterId == 3213 then
      self:ShowSpecSkin(actorBody, 3, 3)
      if type(actorBody.showSkin) == "function" then
        actorBody:showSkin("breast_eq_8", false)
        actorBody:showSkin("leg_eq_8", false)
        actorBody:showSkin("shoe_eq_8", false)
        actorBody:showSkin("head_eq_8", false)
        actorBody:showSkin("breast_pro_9", false)
      end
      if type(actorBody.setEquipItem) == "function" then
        actorBody:setEquipItem(0, 12221)
        actorBody:setEquipItem(1, 12222)
        actorBody:setEquipItem(2, 12223)
        actorBody:setEquipItem(3, 12224)
        actorBody:setEquipItem(5, 12003)
      end
    elseif monsterId == 3200 then
      self:ShowSpecSkin(actorBody, 1)
    elseif monsterId == 3201 then
      self:ShowSpecSkin(actorBody, 1)
    elseif monsterId == 3233 then
      self:ShowIceSpecSkin(actorBody, 1)
    elseif monsterId == 3234 then
      self:ShowIceSpecSkin(actorBody, 2)
    end
    local previewScale = monsterDef.PreScale
    actorBody:setScale(previewScale * 0.8)
    self.view:AttachActorBody(actorBody)
  elseif firstClassifyID == self.define.CLASSIFY.STATE then
    self.view:ShowUiByType(self.define.SHOWUITYPE.PICTURE)
    local iconLibDef = DefMgr:getIconLibDef(self.curBackpackSelectedItemData.resourceIcon)
    if iconLibDef then
      local bufIconPath = ""
      local buffFilePath = SceneEditorResourceDef.statusIconFilePath[iconLibDef.Type]
      if buffFilePath then
        bufIconPath = "ui/" .. buffFilePath .. "/" .. iconLibDef.IconName .. ".png"
      end
      if bufIconPath then
        self.view.previewPic:setIcon(bufIconPath)
      end
    end
  elseif firstClassifyID == self.define.CLASSIFY.FORMULA or firstClassifyID == self.define.CLASSIFY.FURNACE then
    self.view:ShowUiByType(self.define.SHOWUITYPE.PICTURE)
    local furnaceIconName = self.curBackpackSelectedItemData.resourceIcon
    if furnaceIconName then
      MiniuiSetItemIcon(furnaceIconName, self.view.previewPic)
    end
  elseif firstClassifyID == self.define.CLASSIFY.PLOT then
    self.view:ShowUiByType(self.define.SHOWUITYPE.PICTURE)
    local plotIconName = self.curBackpackSelectedItemData.resourceIcon
    local delimiterIndex = string.find(plotIconName, "_")
    if delimiterIndex == nil then
      MiniuiSetItemIcon(200, self.view.previewPic)
      return
    end
    local plotId = string.sub(plotIconName, delimiterIndex + 1, -1)
    if plotId == nil then
      return
    end
    if string.find(plotIconName, "mob") then
      self.view.previewPic:setIcon("ui/roleicons/" .. plotId .. ".png")
    else
      MiniuiSetItemIcon(plotId, self.view.previewPic)
    end
  elseif firstClassifyID == self.define.CLASSIFY.AUDIO then
    if self.curBackpackSelectedItemData.needDownload == true then
      self.view:ShowUiByType(self.define.SHOWUITYPE.NOTHING)
      return
    end
    self.view:ShowUiByType(self.define.SHOWUITYPE.AUDIO)
    self.view.previewPic:setIcon(self.define.DEFAULT_RES.AUDIO)
    self.view:UpdateAudioCurProgress(0, "0:00")
    local audioName = self.curBackpackSelectedItemData.resourceName
    local audioId = self.curBackpackSelectedItemData.resourceID
    local audioType = self.curBackpackSelectedItemData.resType
    local duration = self.model:GetAudioDurationById(audioId, audioType)
    if not duration then
      return
    end
    self.view:UpdateAudioMaxProgress(duration, self.model:GetTimeString(duration))
    self.view:UpdateAudioControlState(true)
    self:AudioControlClick(self.view.audioControlBtn)
  elseif firstClassifyID == self.define.CLASSIFY.MODEL then
    if self.curBackpackSelectedItemData.needDownload == true then
      self.view:ShowUiByType(self.define.SHOWUITYPE.NOTHING)
      return
    end
    local customModelName = self.curBackpackSelectedItemData.fileName
    if customModelName == nil then
      return
    end
    local modelActorBody, assetType
    if self.curBackpackSelectedItemData.isMapResData then
      assetType = UGCMapResourceInterface:GetAssetTypeByLogicId(self.curBackpackSelectedItemData.resId)
      modelActorBody = UIActorBodyManager:getUgcModelBody(self.curBackpackSelectedItemData.resId, assetType)
      modelActorBody:setScale(0.7)
    else
      modelActorBody = UIActorBodyManager:getCustomModelBody(customModelName)
      modelActorBody:setScale(0.8)
    end
    if not modelActorBody then
      return
    end
    self.view:AttachActorBody(modelActorBody)
    self.view:SetActorPosition(0, 36, 0)
    local modelType = self.model:GetModelType(modelSourceType, customModelName)
    if modelType == ACTOR_MODEL then
      self.view:ShowUiByType(self.define.SHOWUITYPE.ACTION_MODEL)
      self.view:RefreshMotionList(true, true)
      self.view:UpdateBehaviorPickDialogSeletedIndex(0)
      self:PlayActorAnimationByIndex(customModelName, 0)
      return
    end
    local hasMotion = self.model:HasMotionModelType(modelType)
    if hasMotion then
      local isFullyActorModel = modelType == FULLY_ACTOR_MODEL
      self.view:ShowUiByType(self.define.SHOWUITYPE.ACTION_MODEL)
      self.view:RefreshMotionList(false)
      if isFullyActorModel then
        self.view:UpdateBehaviorPickDialogSeletedIndex(1)
        self:PlayActorAnimationByIndex(customModelName, 1)
      else
        self.view:UpdateBehaviorPickDialogSeletedIndex(0)
        self:PlayActorAnimationByIndex(customModelName, 0)
      end
    elseif assetType ~= nil then
      if assetType == UgcAssetType.OMOD then
        self.view:ShowUiByType(self.define.SHOWUITYPE.ACTION_MODEL)
        self.view:RefreshMotionList(false)
        self.view:UpdateBehaviorPickDialogSeletedIndex(0)
        self:PlayActorAnimationByIndex(customModelName, 0)
      else
        self.view:ShowUiByType(self.define.SHOWUITYPE.MODEL)
      end
    else
      self.view:ShowUiByType(self.define.SHOWUITYPE.MODEL)
    end
  elseif firstClassifyID == self.define.CLASSIFY.PLUGIN_PACKAGE then
    self.view:ShowUiByType(self.define.SHOWUITYPE.PICTURE)
    local pluginResPath = self.curBackpackSelectedItemData.resourceIcon
    if not pluginResPath or not gFunc_isStdioFileExist(pluginResPath) then
      pluginResPath = self.define.DEFAULT_RES.PLUGIN_PACKAGE
    end
    self.view.previewPicon:setIcon(pluginResPath)
  elseif firstClassifyID == self.define.CLASSIFY.ACTION_MODEL then
    if self.curBackpackSelectedItemData.needDownload == true then
      self.view:ShowUiByType(self.define.SHOWUITYPE.NOTHING)
      return
    end
    self.view:ShowUiByType(self.define.SHOWUITYPE.ACTION_MODEL)
    local animationFileName = self.curBackpackSelectedItemData.fileName
    if animationFileName == nil then
      return
    end
    local motionData, dataType, index = self.model:GetMotionDataByIndex(animationFileName)
    if not motionData then
      return
    end
    local modelActorBody = UIActorBodyManager:getAvatarBody(97, false)
    if not modelActorBody then
      return
    end
    if dataType == MotionDataType.SINGLE then
      self.view:BehavorPickDialogVisible(false)
      self.view:ShowBehaviorDialogBtnVisible(false)
    else
      self.view:UpdateBehaviorPickDialogSeletedIndex(index - 1)
    end
    self.view:AttachActorBody(modelActorBody)
    self.view:PlayMotionAnimation(motionData)
    self.view:RefreshMotionList(true, false)
    if self.define.MOTION_CONFIG[index] and dataType == MotionDataType.GROUP then
      self.view:UpdateCurAnimTitle(self.define.MOTION_CONFIG[index].nameID)
    end
  elseif firstClassifyID == self.define.CLASSIFY.PICTURE then
    self.view:ShowUiByType(self.define.SHOWUITYPE.PICTURE)
    if self.curBackpackSelectedItemData.isMapResData then
      local item = tolua.cast(self.view.previewPic, "miniui.GObject")
      item:setCustomData(self.curBackpackSelectedItemData.resId)
      local temploader = tolua.cast(self.view.previewPic, "fairygui::GLoader")
      if temploader then
        UgcAssetMgr:LoadTextureAsync(self.curBackpackSelectedItemData.resId, temploader)
      end
    else
      local customPictureId = self.curBackpackSelectedItemData.resId
      if customPictureId then
        MiniuiSetCustomPicIcon(self.view.previewPic, customPictureId)
      else
        self.view.previewPic:setIcon(self.define.DEFAULT_RES.CUSTOM_PIC)
      end
    end
  end
end

function SceneEditorResourcePreviewCtrl:ShowSpecSkin(actorBody, showIndex, showNumIndex)
  if not actorBody then
    return
  end
  if type(actorBody.showSkin) ~= "function" then
    return
  end
  local eqname = {
    "head",
    "breast",
    "leg",
    "shoe",
    "back",
    "hand"
  }
  local proname = {
    "base",
    "pro",
    "eq"
  }
  local num = {
    [1] = 7,
    [2] = 6,
    [3] = 6,
    [4] = 6,
    [5] = 6,
    [6] = 2
  }
  for i = 1, 6 do
    for j = 1, 3 do
      for k = 1, num[i] do
        actorBody:showSkin(string.format("%s_%s_%d", eqname[i], proname[j], k), false)
      end
    end
  end
  if type(showIndex) ~= "number" then
    return
  end
  if showIndex < 0 or 3 < showIndex then
    return
  end
  for i = 1, 6 do
    for j = 1, 3 do
      if j == showIndex then
        if type(showNumIndex) == "number" then
          actorBody:showSkin(string.format("%s_%s_%d", eqname[i], proname[j], showNumIndex), true)
        else
          for k = 1, num[i] do
            actorBody:showSkin(string.format("%s_%s_%d", eqname[i], proname[j], k), true)
          end
        end
      end
    end
  end
end

function SceneEditorResourcePreviewCtrl:ShowIceSpecSkin(actorBody, showIndex)
  if not actorBody then
    return
  end
  if type(actorBody.showAllSkins) ~= "function" or type(actorBody.showSkin) ~= "function" then
    return
  end
  actorBody:showAllSkins(false)
  actorBody:showSkin("body", true)
  actorBody:showSkin("shoe_base1", true)
  actorBody:showSkin("leg_base1", false)
  actorBody:showSkin("head_base_1", true)
  actorBody:showSkin("breast_base_1", true)
  if showIndex == 1 then
    actorBody:showSkin("face7", true)
  elseif showIndex == 2 then
    actorBody:showSkin("face1", true)
  end
end

function SceneEditorResourcePreviewCtrl:OnHide()
  print("SceneEditorResourcePreviewCtrl:OnHide")
  self:StopAudioPlay()
  self:UnRegisterListener()
  self.curBackpackSelectedItemData = nil
end

function SceneEditorResourcePreviewCtrl:UnRegisterListener()
  if self.audioFinishKey then
    GetInst("MiniUIEventDispatcher"):removeGameEventListener(self.view.audioControlBtn, self.audioFinishKey)
  end
  if self.audioControlBtnSchedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.audioControlBtnSchedulerKey)
  end
  if self.view and self.view.behaviorPickDialogMotionList and self.behaviorPickDialogMotionListCb then
    self.behaviorPickDialogMotionListCb = nil
  end
  if self.msgHandlerFuncTable then
    GetInst("SceneEditorMsgHandler"):unregByEventTab(self.msgHandlerFuncTable)
    self.msgHandlerFuncTable = nil
  end
end

function SceneEditorResourcePreviewCtrl:MotionListClickItem(obj, context)
  self.view:BehavorPickDialogVisible(false)
  local clickIndex = self.view:GetMotionListClickItemIndex(context)
  local fileName = self.curBackpackSelectedItemData.fileName
  if fileName == nil then
    return
  end
  local firstClassifyID = self.curBackpackSelectedItemData.firstClassify
  if firstClassifyID == self.define.CLASSIFY.MODEL then
    self:PlayActorAnimationByIndex(fileName, clickIndex)
  elseif firstClassifyID == self.define.CLASSIFY.ACTION_MODEL then
    clickIndex = clickIndex + 1
    local motionData = self.model:GetMotionDataByIndex(fileName, clickIndex)
    if not motionData then
      return
    end
    self.view:PlayMotionAnimation(motionData)
    local motionConfig = self.model:GetMotionConfigItemByIndex(clickIndex)
    self.view:UpdateCurAnimTitle(motionConfig.nameID)
  end
end

function SceneEditorResourcePreviewCtrl:PlayActorAnimationByIndex(fileName, clickIndex)
  if not fileName then
    return
  end
  if type(clickIndex) ~= "number" then
    return
  end
  local virtualAnimationId = self.define.MOTION_CONFIG[clickIndex].animationId
  if virtualAnimationId == nil then
    return
  end
  local realAnimId = ARMotionCapture:GetMotionTypeToMotionID(virtualAnimationId)
  if realAnimId == nil then
    return
  end
  local lastPlayActorAnimId = self.model:GetLastPlayActorAnimId()
  if lastPlayActorAnimId ~= nil then
    self.view:StopActorAnimation(lastPlayActorAnimId)
  end
  self.view:PlayActorAnimation(realAnimId)
  self.model:SetCurPlayActorAnimId(realAnimId)
  local motionConfig = self.model:GetMotionConfigItemByIndex(clickIndex)
  self.view:UpdateCurAnimTitle(motionConfig.nameID)
end

function SceneEditorResourcePreviewCtrl:AudioControlClick(obj, context)
  local audioName = self.curBackpackSelectedItemData.resourceName
  local audioId = self.curBackpackSelectedItemData.resourceID
  local audioType = self.curBackpackSelectedItemData.resType
  local isSelected = obj:isSelected()
  if self.audioControlBtnSchedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.audioControlBtnSchedulerKey)
  end
  self.audioControlBtnSchedulerKey = nil
  if isSelected then
    self.view.sliderProgress:setTouchable(true)
    self.view.sliderProgress:setGrayed(false)
    self.audioControlBtnSchedulerKey = GetInst("MiniUIScheduler"):regPrivate(self.view.audioControlBtn, function()
      self:onUpdateTime()
    end, 0.2, -1)
    if audioType == CUSTOM_SOUND_TYPE then
      self:PlayCommonAudio(audioId)
    elseif audioType == CUSTOM_MIDI_TYPE then
      self:PlayMidiAudio(audioId)
    end
  else
    self.view.sliderProgress:setTouchable(false)
    self.view.sliderProgress:setGrayed(true)
    self:StopAudioPlay(true)
  end
end

function SceneEditorResourcePreviewCtrl:PlayCommonAudio(audioId)
  if not audioId then
    return
  end
  if audioId == self.lastPlayAudioId then
    self:StopAudioPlay(false)
    return
  end
  self.lastPlayAudioId = audioId
  local audioInfo = GetInst("ResourceDataManager"):GetCustomAudioItemById(audioId)
  if not audioInfo or not audioInfo.id then
    return ""
  end
  if type(audioInfo.id) == "string" and string.sub(audioInfo.id, 1, 2) == "s_" then
    if FmodSoundSystemEX then
      FmodSoundSystemEX:GetSingletonPtr():playTriggerFmodSound2D(audioInfo.id)
    end
  else
    local audioPath = GetInst("ResourceDataManager"):GetCustomAudioPathById(audioInfo.id)
    if audioPath and gFunc_isFileExist(audioPath) and FmodSoundSystemEX then
      FmodSoundSystemEX:GetSingletonPtr():playTriggerFmodSound2D(audioPath)
    end
  end
end

function SceneEditorResourcePreviewCtrl:PlayMidiAudio(audioId)
  if not audioId then
    return
  end
  if audioId == self.lastPlayAudioId then
    self:StopAudioPlay(false)
    return
  end
  self.lastPlayAudioId = audioId
  local midiAudioInfo = GetInst("ResourceDataManager"):GetMidiItemById(audioId)
  if not midiAudioInfo or not midiAudioInfo.id then
    return ""
  end
  local midiFileName = midiAudioInfo.id
  if midiAudioInfo.md5 and string.len(midiAudioInfo.md5) > 0 then
    midiFileName = midiAudioInfo.md5
  end
  local audioPath = GetInst("ResourceDataManager"):GetMidiPathById(midiFileName)
  if audioPath and gFunc_isFileExist(audioPath) and FmodSoundSystemEX then
    FmodSoundSystemEX:GetSingletonPtr():playTriggerMidiSound2D(audioPath, -1, 0)
  end
end

function SceneEditorResourcePreviewCtrl:StopAudioPlay(isPause)
  if not FmodSoundSystemEX then
    return
  end
  if isPause ~= nil then
    FmodSoundSystemEX:GetSingletonPtr():pauseTriggerSound(isPause)
    return
  end
  self.lastPlayAudioId = nil
  FmodSoundSystemEX:GetSingletonPtr():stopTriggerSound()
  if self.audioControlBtnSchedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.audioControlBtnSchedulerKey)
  end
  self.audioControlBtnSchedulerKey = nil
end

function SceneEditorResourcePreviewCtrl:UpdateResDescInfo()
  local previewInfoTab = self.model:GetPreviewInfo()
  if type(previewInfoTab) ~= "table" then
    return
  end
  local descTab = {}
  for index, infoType in ipairs(previewInfoTab) do
    local info = self.model:GetPreviewInfoByType(self.curBackpackSelectedItemData, infoType)
    if info then
      table.insert(descTab, info)
    end
  end
  self.model:SetDescInfoTab(descTab)
  self.view:UpdateResDescInfo(descTab)
end

function SceneEditorResourcePreviewCtrl:onUpdateTime()
  if not self.view or not self.view.sliderProgress then
    return
  end
  local curValue = self.view.sliderProgress:getValue()
  if type(curValue) ~= "number" then
    return
  end
  curValue = curValue + 0.2
  if curValue > self.view.sliderProgress:getMax() then
    curValue = self.view.sliderProgress:getMax()
  end
  self.view.sliderProgress:setValue(curValue)
  self.view:UpdateAudioCurProgress(curValue, self.model:GetTimeString(curValue))
end

function SceneEditorResourcePreviewCtrl:OnDestroy()
  print("SceneEditorResourcePreviewCtrl:OnDestroy")
  self.incomingParam = nil
  self.parasiticCls = nil
  self.view = nil
  self.model = nil
  self.curBackpackSelectedItemData = nil
end
