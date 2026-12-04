local ShareArchiveCtrl = Class("ShareArchiveCtrl", ClassList.UIBaseCtrl)
ShareArchiveDefine = {}
ShareArchiveDefine.WorldTypeMap = {
  {
    WorldType = 0,
    LabelState = 2,
    nameId = 418,
    labelList = {
      {
        WorldType = 0,
        LabelState = 2,
        nameId = 418
      }
    }
  },
  {
    WorldType = 1,
    LabelState = 3,
    nameId = 419,
    labelList = {
      {
        WorldType = 1,
        LabelState = 3,
        nameId = 419
      }
    }
  },
  {
    WorldType = 2,
    LabelState = 2,
    nameId = 418,
    labelList = {
      {
        WorldType = 2,
        LabelState = 2,
        nameId = 418
      }
    }
  },
  {
    WorldType = 3,
    LabelState = 2,
    nameId = 418,
    labelList = {
      {
        WorldType = 3,
        LabelState = 2,
        nameId = 418
      }
    }
  },
  {
    WorldType = 4,
    LabelState = 3,
    nameId = 419,
    labelList = {
      {
        WorldType = 5,
        LabelState = 4,
        nameId = 420
      },
      {
        WorldType = 5,
        LabelState = 5,
        nameId = 421
      },
      {
        WorldType = 5,
        LabelState = 6,
        nameId = 422
      },
      {
        WorldType = 5,
        LabelState = 7,
        nameId = 423
      },
      {
        WorldType = 5,
        LabelState = 8,
        nameId = 3027
      },
      {
        WorldType = 4,
        LabelState = 3,
        nameId = 419
      }
    }
  },
  {
    WorldType = 5,
    LabelState = 8,
    nameId = 3806,
    labelList = {
      {
        WorldType = 5,
        LabelState = 4,
        nameId = 420
      },
      {
        WorldType = 5,
        LabelState = 5,
        nameId = 421
      },
      {
        WorldType = 5,
        LabelState = 6,
        nameId = 422
      },
      {
        WorldType = 5,
        LabelState = 7,
        nameId = 423
      },
      {
        WorldType = 5,
        LabelState = 8,
        nameId = 3027
      },
      {
        WorldType = 4,
        LabelState = 3,
        nameId = 419
      }
    }
  },
  {
    WorldType = 6,
    LabelState = 2,
    nameId = 418,
    labelList = {
      {
        WorldType = 6,
        LabelState = 2,
        nameId = 418
      }
    }
  },
  {
    WorldType = 9,
    LabelState = 9,
    nameId = 7570,
    labelList = {
      {
        WorldType = 9,
        LabelState = 9,
        nameId = 7570
      }
    }
  }
}

function ShareArchiveCtrl:Create(param)
  return ClassList.ShareArchiveCtrl.new(param)
end

function ShareArchiveCtrl:Init(param)
  self.define.TickBtnCfg = {
    {
      txtName = GetS(25756)
    },
    {
      txtName = GetS(7565)
    },
    {
      txtName = GetS(34403)
    },
    {
      txtName = GetS(37200)
    },
    {
      txtName = GetS(37201)
    }
  }
  self.define.TemplateFrameUI = "ArchiveTemplateSetFrame"
  self.define.WarningDesc = {
    {
      GetS(34412),
      GetS(34413),
      GetS(34414)
    },
    {
      GetS(34409),
      GetS(34410),
      GetS(34411)
    }
  }
  self.define.OpenType = {
    GetS(25804),
    GetS(25805)
  }
  self.define.TemplateType = {
    GetS(34407),
    GetS(34406)
  }
  self.define.TemplateTypeOnlyStudy = {
    GetS(34407)
  }
  self.define.TemplatePriceType = {
    GetS(362),
    GetS(372),
    GetS(74)
  }
  self.define.ServerLimitType = {
    Close = 1,
    Study = 2,
    BuyOut = 3
  }
  self.define.TopicStatus = {
    None = 0,
    Illegal = 4,
    Examined = 9,
    Legal = 10
  }
  self.enableEscapeClose = true
end

function ShareArchiveCtrl:Start()
end

function ShareArchiveCtrl:Refresh()
  GetInst("ShareArchiveInterface"):StandReportEvent("MINI_MAP_UPLOAD", "-", "view")
  GetInst("ShareArchiveInterface"):StandReportEvent("MINI_MAP_UPLOAD", "MapName", "view")
  GetInst("ShareArchiveInterface"):StandReportEvent("MINI_MAP_UPLOAD", "MapMode", "view")
  GetInst("ShareArchiveInterface"):StandReportEvent("MINI_MAP_UPLOAD", "MapIntro", "view")
  GetInst("ShareArchiveInterface"):StandReportEvent("MINI_MAP_UPLOAD", "UploadSitting", "view")
  self.model:SetServerLimitType(GetInst("ShareArchiveInterface"):GetUserShareTempType())
  self:InitMapInfoConfig()
  self:InitApiidsConfig(0, false)
  self:RequestDeveloperClass(AccountManager:getUin())
  self.model:SetCoverTip2(tostring(self.model:GetCoverWidthMin()) .. "*" .. tostring(self.model:GetCoverHeightMin()) .. "<" .. GetS(25754) .. "<" .. tostring(self.model:GetCoverWidthMax()) .. "*" .. tostring(self.model:GetCoverHeightMax()) .. [[

 ]] .. GetS(25755) .. "<" .. tostring(self.model:GetCoverFileMax() / 1024) .. "M")
  local param = self.model:GetIncomingParam()
  local worldId = param.worldId
  self.model:SetCurWorldId(worldId)
  sa_ImagePackerManager:InitCoverConfig(worldId)
  sa_ImagePackerManager:InitIntroPicsConfig(worldId, self.UpdateIntroPics, self)
  local worldInfo = AccountManager:findWorldDesc(worldId)
  local createtime = worldInfo.createtime
  local worldMap
  if mapservice.selfMapInfoList and mapservice.selfMapInfoList[worldId] then
    worldMap = mapservice.selfMapInfoList[worldId]
  end
  self.model:SetCurWorldMap(worldMap)
  local WorldType = worldInfo.worldtype
  local GameLabelState = worldInfo.gameLabel
  if g_WorldType.OWTYPE_GAMEMAKER == WorldType then
    GameLabelState = ShareArchiveDefine.WorldTypeMap[g_WorldType.OWTYPE_GAMEMAKER + 1].LabelState
  end
  local curLabelList = GetLabelListByWorldType(WorldType)
  local curLabelText, GameLabelState = GetLabelTextByLabelState(curLabelList, GameLabelState, WorldType)
  local DescMax = self.model:GetDescMaxInput()
  local DescMax = self.model:GetDescMaxInput()
  self.view:InitDescEditMaxChar(DescMax)
  self.model:SetCurLabelList(curLabelList)
  self.model:RefreshData(worldInfo, GameLabelState)
  self:InitTemplateSetFrame()
  self:LabelStateDropDownRegister(curLabelText)
  self:DropDownBtnRegister()
  self:RefreshView(worldInfo)
  self.model:SetIsSavePaySet(false)
  threadpool:work(function()
    threadpool:wait(0.1)
    DeveloperWelfareReport:resavePaySet(worldId)
    self.model:SetIsSavePaySet(true)
  end)
  local topicInfo
  local b_topic_opened = GetInst("ShareArchiveInterface"):IsTopicOpened()
  if b_topic_opened then
    if worldMap and worldMap.topic then
      for key, value in pairs(worldMap.topic) do
        topicInfo = {
          content = value.topic,
          status = value.state
        }
        self:InitGetHttpTopicInfo(value.topic)
        break
      end
    end
    self.firstTopic = topicInfo
  end
  self:RefreshTopic(topicInfo)
  self:RefreshTopicGotoBtn()
  lobbyDisEnableArchiveListScroll()
  self.model:SetTickState(5, true)
  self:UpdateTickBtn()
end

function ShareArchiveCtrl:InitMapInfoConfig()
  if nil ~= ns_version.map_upload_page then
    local map_1 = ns_version.map_upload_page
    local b_exist = check_apiid_ver_conditions(map_1)
    self.model:SetCoverBtnSwitch(0 ~= map_1.addcover.open)
    if not b_exist then
      self.model:SetCoverBtnSwitch(false)
    end
    self.model:SetCoverBtnTip(map_1.addcover.tip_type)
    self.model:SetNameMaxInput(map_1.name_limit)
    self.model:SetDescMaxInput(map_1.desc_limit)
    self.model:SetCoverWidthMin(map_1.addcover.width_min)
    self.model:SetCoverHeightMin(map_1.addcover.height_min)
    self.model:SetCoverWidthMax(map_1.addcover.width_max)
    self.model:SetCoverHeightMax(map_1.addcover.height_max)
    self.model:SetCoverFileMax(map_1.addcover.size_limit)
  else
    sa_ImagePackerManager.intropic_numlimit = 3
    self.model:SetCoverBtnSwitch(true)
    self.model:SetCoverBtnUseful(true)
    self.model:SetCoverBtnTip(1)
    self.model:SetNameMaxInput(11)
    self.model:SetDescMaxInput(40)
    self.model:SetCoverWidthMin(512)
    self.model:SetCoverHeightMin(288)
    self.model:SetCoverWidthMax(2048)
    self.model:SetCoverHeightMax(2048)
    self.model:SetCoverFileMax(5120)
  end
end

function ShareArchiveCtrl:InitApiidsConfig(limit, b_useful)
  sa_ImagePackerManager.intropic_numlimit = limit
  self.model:SetCoverBtnUseful(b_useful)
end

function ShareArchiveCtrl:RequestDeveloperClass(uin)
  if not ns_http then
    ShowGameTips(GetS(146))
    return
  end
  if nil == ns_version.map_upload_page then
    ShowGameTips(GetS(41474))
    return
  end
  
  function call_back(ret_)
    local not_develop_index = 100
    local develop_level = 0
    local map_1 = ns_version.map_upload_page
    if map_1 then
      if ret_ and ret_.data and ret_.data.creator then
        local creator = ret_.data.creator
        develop_level = creator.level
        self.model:SetDevelopLevel(creator.level)
      else
        self.model:SetDevelopLevel(0)
      end
      local map_2 = map_1[not_develop_index]
      if 0 < develop_level and develop_level <= 7 then
        map_2 = map_1[develop_level]
      elseif 0 == develop_level then
        map_2 = map_1[not_develop_index]
      end
      local b_studio = false
      if b_studio then
        local studio_level = 1
        map_2 = map_1[100 + studio_level]
      end
      if nil == map_2 then
        map_2 = {useful = 0, num_limit = 0}
      end
      self:InitApiidsConfig(map_2.num_limit, 0 ~= map_2.useful)
      local b_show_addmorebtn = false
      if sa_ImagePackerManager.cover_config.b_cover and 0 < sa_ImagePackerManager.intropic_numlimit then
        b_show_addmorebtn = true
      end
      self.view:ShowAddMoreBtn(b_show_addmorebtn)
      self:UpdateIntroPics()
      if b_show_addmorebtn then
        GetInst("ShareArchiveInterface"):StandReportEvent("MINI_MAP_UPLOAD", "AddMore", "view")
      end
    end
  end
  
  local timeout = 10
  local seq = gen_gid()
  local url_ = g_http_root_map .. "miniw/profile?act=getCreatorInfo&op_uin=" .. uin .. "&" .. http_getS1Map()
  ns_http.func.rpc(url_, call_back, nil, nil, true)
end

function ShareArchiveCtrl:Reset()
  lobbyEnableArchiveListScroll()
end

function ShareArchiveCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
end

function ShareArchiveCtrl:RefreshView(worldInfo)
  local open = self.model:GetOpenState()
  local worldMap = self.model:GetCurWorldMap()
  self:UpdateTickBtn()
  self.view:UpdatePic(worldInfo, worldMap)
  self:UpdateIntroPics()
  self.view:Refresh(worldInfo.worldid, worldInfo.worldname, worldInfo.memo, self.model:GetOpenState(), self.model:GetDescMaxInput())
  self:ShowOrHideTemplateSetBtn()
  self:ShowOrHideChargeType()
  self:ShowOrHideCoverBtn()
  self:UpdateOKBtn(worldInfo)
  self:ShowCoverTip2()
  self:CheckMapADInfo(worldInfo)
end

function ShareArchiveCtrl:CheckMapADInfo(worldInfo)
  if worldInfo then
    _G.SSMgrAd:CheckMapAd(worldInfo.worldid)
  end
end

function ShareArchiveCtrl:ShowOrHideTemplateSetBtn()
  local curWorldType = self.model:GetCurWorldType()
  local curOpenIndex = self.model:GetOpenState()
  local bHide = false
  if curWorldType ~= g_WorldType.OWTYPE_GAMEMAKER and curWorldType ~= g_WorldType.OWTYPE_GAMEMAKER_RUN then
    bHide = true
  end
  if curOpenIndex == 2 then
    bHide = true
  end
  if bHide then
    self.model:SetTickState(3, false)
    self:UpdateTickBtn()
  end
  local FixedTemplate = self.model:GetFixedTempType()
  if FixedTemplate == 1 then
    bHide = true
  end
  local limitType = self.model:GetServerLimitType()
  if limitType == self.define.ServerLimitType.Close then
    bHide = true
  end
  self.view:ShowTemplateSetBtn(bHide, FixedTemplate)
end

function ShareArchiveCtrl:ShowOrHideChargeType()
  local templateType = self.model:GetTemplateType()
  local bHide = templateType <= 1
  self.view:ShowChargeType(bHide)
  self.view:UpdateWarning(templateType)
end

function ShareArchiveCtrl:ShowOrHideCoverBtn()
  local coverBtnSwitch = self.model:GetCoverBtnSwitch()
  local b_had = sa_ImagePackerManager:HaveCoverPic()
  self.view:ShowCoverBtn(coverBtnSwitch, b_had)
  if coverBtnSwitch then
    GetInst("ShareArchiveInterface"):StandReportEvent("MINI_MAP_UPLOAD", "CustomCover", "view")
  end
end

function ShareArchiveCtrl:ShowCoverTip2()
  local b_upload = self.model:GetIsUpload()
  if b_upload then
    local b_tipshow = not sa_ImagePackerManager:IsUploadCover()
    B_UploadPicChanged = b_tipshow
    self.view:ShowCoverTip2(b_tipshow)
  else
    self.view:ShowCoverTip2(false)
  end
end

function ShareArchiveCtrl:UpdateOKBtn(worldInfo)
  local bupdate = false
  if IsNewbieWorld(worldInfo.worldid) then
  elseif worldInfo.realowneruin ~= 0 and worldInfo.realowneruin ~= 1 and worldInfo.owneruin ~= worldInfo.realowneruin then
  elseif worldInfo.openpushtype == 1 then
  elseif worldInfo.openpushtype == 2 then
  elseif not (0 < worldInfo.open) or worldInfo.openpushtype >= 4 then
  elseif worldInfo.open == 2 then
    if not if_open_mapupload_autonymcheck() or AccountSafetyCheck:MiniAutonymCheckState() then
      bupdate = true
    end
  elseif worldInfo.openpushtype == 0 then
    bupdate = true
  end
  self.model:SetIsUpload(bupdate)
  self.view:UpdateOKBtn(bupdate)
  if bupdate then
    GetInst("ShareArchiveInterface"):StandReportEvent("MINI_MAP_UPLOAD", "UpdateShare", "view")
  else
    GetInst("ShareArchiveInterface"):StandReportEvent("MINI_MAP_UPLOAD", "Upload", "view")
  end
end

function ShareArchiveCtrl:UpdateIntroPics(worldMap)
  if #sa_ImagePackerManager.intropic_list >= sa_ImagePackerManager.intropic_numlimit then
    self.view:DisableAddMoreBtn()
  else
    self.view:EnableAddMoreBtn()
  end
  local worldMap = self.model:GetCurWorldMap()
  self.view:UpdateIntroPics(sa_ImagePackerManager.intropic_list, worldMap)
  self.view:UpdateSliderFrame(sa_ImagePackerManager.intropic_list)
end

function GetLabelListByWorldType(WorldType)
  local LabelList = {}
  for i = 1, #ShareArchiveDefine.WorldTypeMap do
    if WorldType == ShareArchiveDefine.WorldTypeMap[i].WorldType then
      LabelList = ShareArchiveDefine.WorldTypeMap[i].labelList
      break
    end
  end
  return LabelList
end

function GetLabelTextByLabelState(curLabelList, _labelState, WorldType)
  local LabelText = ""
  local LabelState = _labelState
  if g_WorldType.OWTYPE_GAMEMAKER_RUN == WorldType then
    LabelText = "#cB9B9B9" .. GetS(25757) .. "#n"
  elseif nil ~= curLabelList and type(curLabelList) == "table" and 0 < #curLabelList then
    LabelText = GetS(curLabelList[1].nameId)
    LabelState = curLabelList[1].LabelState
  end
  for i = 1, #curLabelList do
    if WorldType == curLabelList[i].WorldType and _labelState == curLabelList[i].LabelState then
      LabelText = GetS(curLabelList[i].nameId)
      LabelState = curLabelList[i].LabelState
      break
    end
  end
  return LabelText, LabelState
end

function ShareArchiveCtrl:UIIndex2LabelState(index)
  local curLabelList = self.model:GetCurLabelList()
  local labelState = curLabelList[index].LabelState
  return labelState
end

function ShareArchiveCtrl:WorldType2UIIndex(labelState, WorldType)
  local curLabelList = self.model:GetCurLabelList()
  for i = 1, #curLabelList do
    if WorldType == curLabelList[i].WorldType and curLabelList[i].LabelState == labelState then
      return i
    end
  end
  return -1
end

function ShareArchiveCtrl:LabelState2WorldType(labelState)
  local curLabelList = self.model:GetCurLabelList()
  for i = 1, #curLabelList do
    if curLabelList[i].LabelState == labelState then
      return curLabelList[i].WorldType
    end
  end
  return -1
end

function ShareArchiveCtrl:LabelStateDropDownRegister(curLabelText)
  local function onItemClick(index, DropBtnUI)
    self:LabelStateDropDownItemOnClick(index, DropBtnUI)
  end
  
  local curLabelList = self.model:GetCurLabelList()
  local dropdownParam = {
    callbackItemClick = onItemClick,
    DropBtnUI = "ShareArchiveBoxLeftLabelBtn",
    list = curLabelList
  }
  GetInst("ShareArchiveDropDownCtrl1"):Register(dropdownParam, curLabelText)
end

function ShareArchiveCtrl:DropDownBtnRegister()
  local function onItemClick(index, DropBtnUI)
    self:DropDownBtnItemOnClick(index, DropBtnUI)
  end
  
  local dropdownParam1 = {
    callbackItemClick = onItemClick,
    DropBtnUI = "ShareArchiveUploadTipTypeBtn",
    list = self.define.OpenType
  }
  GetInst("CommDropDownListCtrl"):Register(dropdownParam1)
end

function ShareArchiveCtrl:DropDownBtnOnClick()
  local uiName = this:GetName()
  if uiName == "ShareArchiveBoxLeftLabelBtn" then
    local tSize = {w = 340, h = 50}
    local labelstate = self.model:GetLabelState()
    local worldtype = self.model:GetCurWorldType()
    local selectIndex = self:WorldType2UIIndex(labelstate, worldtype)
    if -1 == selectIndex then
      selectIndex = 1
      if g_WorldType.OWTYPE_GAMEMAKER_RUN == worldtype then
        selectIndex = 0
      end
    end
    GetInst("ShareArchiveDropDownCtrl1"):Open("ShareArchiveBoxLeftLabelBtn", selectIndex, tSize)
    GetInst("ShareArchiveInterface"):StandReportEvent("MINI_MAP_UPLOAD", "MapMode", "click")
    GetInst("ShareArchiveInterface"):StandReportEvent("MINI_MAP_MODE", "-", "view")
    local curLabelList = self.model:GetCurLabelList()
    for i = 1, #curLabelList do
      if 3 == curLabelList[i].LabelState then
        GetInst("ShareArchiveInterface"):StandReportEvent("MINI_MAP_MODE", "Create", "view")
      end
      if 4 == curLabelList[i].LabelState then
        GetInst("ShareArchiveInterface"):StandReportEvent("MINI_MAP_MODE", "Battle", "view")
      end
      if 5 == curLabelList[i].LabelState then
        GetInst("ShareArchiveInterface"):StandReportEvent("MINI_MAP_MODE", "Circuit", "view")
      end
      if 6 == curLabelList[i].LabelState then
        GetInst("ShareArchiveInterface"):StandReportEvent("MINI_MAP_MODE", "Decrypt", "view")
      end
      if 7 == curLabelList[i].LabelState then
        GetInst("ShareArchiveInterface"):StandReportEvent("MINI_MAP_MODE", "Parkour", "view")
      end
      if 8 == curLabelList[i].LabelState then
        GetInst("ShareArchiveInterface"):StandReportEvent("MINI_MAP_MODE", "Other", "view")
      end
    end
  elseif uiName == "ShareArchiveUploadTipTypeBtn" then
    local tSize = {w = 190, h = 50}
    local selectIndex = self.model:GetOpenState()
    GetInst("CommDropDownListCtrl"):Open("ShareArchiveUploadTipTypeBtn", selectIndex, tSize)
    GetInst("ShareArchiveInterface"):StandReportEvent("MINI_MAP_UPLOAD_SETTING", "PublicUploadSitting", "click")
    GetInst("ShareArchiveInterface"):StandReportEvent("MINI_MAP_UPLOAD_SETTING_PUBLIC", "Public", "view")
    GetInst("ShareArchiveInterface"):StandReportEvent("MINI_MAP_UPLOAD_SETTING_PUBLIC", "Private", "view")
  end
end

function ShareArchiveCtrl:LabelStateDropDownItemOnClick(index, DropBtnUI)
  local labelState = self:UIIndex2LabelState(index)
  local newworldtype = self:LabelState2WorldType(labelState)
  local oldstate = self.model:GetLabelState()
  local oldworldtype = self.model:GetCurWorldType()
  if 3 == labelState then
    GetInst("ShareArchiveInterface"):StandReportEvent("MINI_MAP_MODE", "Create", "click")
  end
  if 4 == labelState then
    GetInst("ShareArchiveInterface"):StandReportEvent("MINI_MAP_MODE", "Battle", "click")
  end
  if 5 == labelState then
    GetInst("ShareArchiveInterface"):StandReportEvent("MINI_MAP_MODE", "Circuit", "click")
  end
  if 6 == labelState then
    GetInst("ShareArchiveInterface"):StandReportEvent("MINI_MAP_MODE", "Decrypt", "click")
  end
  if 7 == labelState then
    GetInst("ShareArchiveInterface"):StandReportEvent("MINI_MAP_MODE", "Parkour", "click")
  end
  if 8 == labelState then
    GetInst("ShareArchiveInterface"):StandReportEvent("MINI_MAP_MODE", "Other", "click")
  end
  local b_show_messagebox = false
  local text_index = 25766
  if g_WorldType.OWTYPE_GAMEMAKER == oldworldtype and g_WorldType.OWTYPE_GAMEMAKER_RUN == newworldtype then
    b_show_messagebox = true
    text_index = 25765
  elseif g_WorldType.OWTYPE_GAMEMAKER_RUN == oldworldtype and g_WorldType.OWTYPE_GAMEMAKER == newworldtype then
    b_show_messagebox = true
    text_index = 25766
  elseif 0 == oldstate and g_WorldType.OWTYPE_GAMEMAKER == newworldtype then
    b_show_messagebox = true
    text_index = 25766
  else
    b_show_messagebox = false
    text_index = 0
  end
  if b_show_messagebox then
    self.model:SetTempLabelState(labelState)
    GetInst("ShareArchiveInterface"):StandReportEvent("MINI_MAP_UPLOAD_SWITCH_MODE", "-", "view")
    GetInst("ShareArchiveInterface"):StandReportEvent("MINI_MAP_UPLOAD_SWITCH_MODE", "Confirm", "view")
    MessageBox(28, GetS(text_index), function(btn)
      if btn == "left" then
        local param = self.model:GetIncomingParam()
        if param and param.worldId then
          if newworldtype ~= oldworldtype then
            AccountManager:toggleWorldType(param.worldId)
          end
          self.model:InitWorldType(newworldtype, labelState)
        else
          Log("[Xyang]error:change lablestate and worldtype failed because that param is nil")
        end
        GetInst("ShareArchiveInterface"):StandReportEvent("MINI_MAP_UPLOAD_SWITCH_MODE", "Confirm", "click", {
          standby1 = tostring(oldworldtype)
        })
        self:ShowOrHideTemplateSetBtn()
        GetInst("ShareArchiveDropDownCtrl1"):RefreshBtnName(index)
      elseif btn == "right" then
        GetInst("ShareArchiveInterface"):StandReportEvent("MINI_MAP_UPLOAD_SWITCH_MODE", "Cancel", "click")
      end
    end)
  else
    self.model:SetLabelState(labelState)
    self:ShowOrHideTemplateSetBtn()
    GetInst("ShareArchiveDropDownCtrl1"):RefreshBtnName(index)
  end
end

function ShareArchiveCtrl:ChangeLabelState()
  local labelState = self.model:GetTempLabelState()
  self.model:SetLabelState(labelState)
  self:ShowOrHideTemplateSetBtn()
  GetInst("ShareArchiveDropDownCtrl1"):RefreshBtnName()
end

function ShareArchiveCtrl:DropDownBtnItemOnClick(index, DropBtnUI)
  if DropBtnUI == "ShareArchiveBoxLeftLabelBtn" then
  elseif DropBtnUI == "ShareArchiveUploadTipTypeBtn" then
    self.model:SetOpenState(index)
    self:ShowOrHideTemplateSetBtn()
    if 1 == index then
      GetInst("ShareArchiveInterface"):StandReportEvent("MINI_MAP_UPLOAD_SETTING_PUBLIC", "Public", "view")
    end
    if 2 == index then
      GetInst("ShareArchiveInterface"):StandReportEvent("MINI_MAP_UPLOAD_SETTING_PUBLIC", "Private", "view")
    end
  end
end

function ShareArchiveCtrl:TickBtnOnClick()
  local id = this:GetClientID()
  self.model:ChangeTickStateByIndex(id)
  self:UpdateTickBtn()
  if 2 == id then
    GetInst("ShareArchiveInterface"):StandReportEvent("MINI_MAP_UPLOAD_SETTING", "AllowVideo", "click")
  end
  if id == 4 then
    GetInst("ShareArchiveInterface"):StandReportEvent("MINI_MAP_UPLOAD_SETTING", "OpenMusicPlayer", "click")
  elseif id == 5 then
    GetInst("ShareArchiveInterface"):StandReportEvent("MINI_MAP_UPLOAD_SETTING", "OpenChatBubble", "click")
  end
end

function ShareArchiveCtrl:UpdateTickBtn()
  local TickStateList = self.model:GetTickState()
  self.view:UpdateTickBtn(TickStateList)
end

function ShareArchiveCtrl:SetBtnOnClick()
  self:ShowTemplateSetFrame()
end

function ShareArchiveCtrl:UploadTipBtnOnClick()
  GetInst("ShareArchiveInterface"):StandReportEvent("MINI_MAP_UPLOAD", "UploadSitting", "click")
  local bshow = self.model:GetUploadTipShow()
  bshow = not bshow
  self.model:SetUploadTipShow(bshow)
  self.view:ShowUploadTip(bshow)
  if bshow then
    GetInst("ShareArchiveInterface"):StandReportEvent("MINI_MAP_UPLOAD_SETTING", "-", "view")
    GetInst("ShareArchiveInterface"):StandReportEvent("MINI_MAP_UPLOAD_SETTING", "AllowVideo", "view")
    GetInst("ShareArchiveInterface"):StandReportEvent("MINI_MAP_UPLOAD_SETTING", "PublicUploadSitting", "view")
    GetInst("ShareArchiveInterface"):StandReportEvent("MINI_MAP_UPLOAD_SETTING_PUBLIC", "-", "view")
  end
end

function ShareArchiveCtrl:OKBtnOnClick()
  if not CanUseNet() then
    return
  end
  if not self.model:GetIsSavePaySet() then
    return
  end
  local b_topic_opened = GetInst("ShareArchiveInterface"):IsTopicOpened()
  if b_topic_opened then
    local topic = self.model:GetTopic()
    local firstConten = ""
    if self.firstTopic then
      firstConten = self.firstTopic.content
      if self.firstTopic.status == self.define.TopicStatus.Illegal then
        firstConten = ""
      end
    end
    local content = ""
    if topic then
      content = topic.content
      if topic.status == self.define.TopicStatus.Illegal then
        content = ""
      end
    end
    if firstConten ~= content then
      B_UploadPicChanged = true
    end
    local param = self.model:GetIncomingParam()
    local worldId = param.worldId
    self.model:SetWillUpTopic(worldId, topic)
  end
  local standby1 = ""
  if GetInst("ShareArchiveInterface") then
    local param = self.model:GetIncomingParam()
    local worldId = param and param.worldId or nil
    if GetInst("ShareArchiveInterface"):WDescMusicValue(worldId) then
      standby1 = standby1 .. "1"
    end
    if GetInst("ShareArchiveInterface"):WDescChatBubbleValue(worldId) then
      standby1 = standby1 .. "2"
    end
  end
  local param = self.model:GetIncomingParam()
  local worldId = param and param.worldId or nil
  local b_update = self.model:GetIsUpload()
  if b_update then
    GetInst("ShareArchiveInterface"):StandReportEvent("MINI_MAP_UPLOAD", "UpdateShare", "click", {
      standby1 = standby1,
      cid = tostring(worldId)
    })
  else
    GetInst("ShareArchiveInterface"):StandReportEvent("MINI_MAP_UPLOAD", "Upload", "click", {
      standby1 = standby1,
      cid = tostring(worldId)
    })
  end
  local TickStateList = self.model:GetTickState()
  if not TickStateList[1] then
    ShowGameTips(GetS(4523), 3)
    return
  end
  if g_WorldType.OWTYPE_GAMEMAKER_RUN == self.model:GetCurWorldType() and (self.model:GetLabelState() < 4 or self.model:GetLabelState() > 8) then
    ShowGameTips(GetS(25757))
    return
  end
  if sa_ImagePackerManager:IsIntroPICSOverFlow() then
    ShowGameTips(GetS(25767, tostring(sa_ImagePackerManager.intropic_numlimit)))
    return
  end
  local ShareParam = self:OrganizeShareData()
  if ShareParam.name == "" then
    ShowGameTips(GetS(181), 3)
    return
  end
  local param = self.model:GetIncomingParam()
  local worldId = param.worldId
  if isEnableNewLobby and isEnableNewLobby() then
    local worldInfo = AccountManager:findWorldDesc(worldId)
    if self:JudgeMapHasModified(worldInfo, ShareParam) then
    else
      if lobbyIsToModifyMap(worldInfo) then
        ShowGameTips(GetS(111208), 3)
      else
        ShowGameTips(GetS(25799), 3)
      end
      return
    end
  end
  if worldId and 0 < worldId then
    local netState = GetClientInfo():getNetworkState()
    local isOK = false
    if netState == 0 then
      ShowGameTips(GetS(18), 3)
      isOK = false
      return
    elseif netState == 2 then
      local strType = MessageBoxEx(1, GetS(21))
      if strType == "ok" then
        isOK = true
      end
    else
      isOK = true
    end
    if isOK then
      local function callback()
        if getglobal("ShareArchive"):IsShown() then
          self:OKBtnOnClick()
        end
      end
      
      IdentityNameAuthClass.IsShow = true
      if ShareParam.open ~= 2 and false == AccountSafetyCheck:FunCheck(AccountSafetyCheck.FunType.MAP_SHARE, callback) then
        if IsOverseasVer() or isAbroadEvn() then
          ShowGameTips("Share Map error at account safe check", 3)
        end
        return
      end
      MessageBox(28, GetS(3639), function(btn)
        if btn == "left" then
          GetInst("ShareArchiveInterface"):NewShareMap(worldId, ShareParam)
        elseif btn == "right" then
        end
      end)
    end
  end
end

function ShareArchiveCtrl:OrganizeShareData()
  local ShareParam = {}
  local tickStateList = self.model:GetTickState()
  ShareParam.name = getglobal("ShareArchiveBoxLeftNameEdit"):GetText()
  ShareParam.desc = getglobal("ShareArchiveBoxLeftDescBoxDescEdit"):GetText()
  ShareParam.label = self.model:GetLabelState()
  ShareParam.open = self.model:GetOpenState()
  ShareParam.canrecord = tickStateList[2] and 1 or 0
  ShareParam.templateType = tickStateList[3] and self.model:GetTemplateType() or 0
  ShareParam.priceType = self.model:GetPriceType()
  ShareParam.price = self.model:GetTemplatePrice()
  
  function ShareParam.callback(isSuccessful)
    self:RespShareMap(isSuccessful)
    local param = self.model:GetIncomingParam()
    if param.uploadError then
      param.uploadError(isSuccessful)
    end
  end
  
  if ShareParam.open == 1 then
    if 0 < self.model:GetPwid() then
      local param = self.model:GetIncomingParam()
      local worldId = param.worldId
      local worldInfo = AccountManager:findWorldDesc(worldId)
      if worldInfo and ShareParam.templateType ~= worldInfo.TempType then
        ShareParam.templateType = worldInfo.TempType
      end
    else
      if 0 < ShareParam.templateType then
        local curWorldType = self.model:GetCurWorldType()
        if curWorldType ~= g_WorldType.OWTYPE_GAMEMAKER and curWorldType ~= g_WorldType.OWTYPE_GAMEMAKER_RUN then
          ShareParam.templateType = 0
        end
      end
      if 0 < ShareParam.templateType then
        local limitType = self.model:GetServerLimitType()
        if limitType == self.define.ServerLimitType.Close then
          ShareParam.templateType = 0
        elseif limitType == self.define.ServerLimitType.Study and 1 < ShareParam.templateType then
          ShareParam.templateType = 1
        end
      end
    end
  else
    ShareParam.templateType = 0
  end
  return ShareParam
end

function ShareArchiveCtrl:RespShareMap(isSuccessful)
  GetInst("UIManager"):Close(self.define.uiName)
end

function ShareArchiveCtrl:NameEdit_OnFocusLost()
  local text = ReplaceFilterString(getglobal("ShareArchiveBoxLeftNameEdit"):GetText())
  local maxchar = self.model:GetNameMaxInput()
  local text_final, length = GetInst("ShareArchiveInterface"):GetStringLength(text, maxchar)
  getglobal("ShareArchiveBoxLeftNameEdit"):SetText(text_final)
end

function ShareArchiveCtrl:NameEdit_OnClick()
  GetInst("ShareArchiveInterface"):StandReportEvent("MINI_MAP_UPLOAD", "MapName", "click")
  if FunctionLimitCtrl:IsNormalBtnClick(FunctionType.RSET_MAPNAME) then
    this:enableEdit(true)
    local nameMax = self.model:GetNameMaxInput()
    self.view:InitNameEditMaxChar(nameMax)
  else
    this:enableEdit(false)
    return
  end
end

function ShareArchiveCtrl:DescEdit_OnFocusLost()
  local text = ReplaceFilterString(getglobal("ShareArchiveBoxLeftDescBoxDescEdit"):GetText())
  local locktime = 20
  local time = 0
  while string.find(text, [[


]]) do
    text = string.gsub(text, [[


]], "\n")
    time = time + 1
    if locktime < time then
      break
    end
  end
  while string.find(text, "\r\r") do
    text = string.gsub(text, "\r\r", "\r")
    time = time + 1
    if locktime < time then
      break
    end
  end
  while string.find(text, "\r\n\r\n") do
    text = string.gsub(text, "\r\n\r\n", "\r\n")
    time = time + 1
    if locktime < time then
      break
    end
  end
  local maxchar = self.model:GetDescMaxInput()
  local text_final, length = GetInst("ShareArchiveInterface"):GetStringLength(text, maxchar)
  self.view:SetDescText(text_final)
  self.view:ReFreshDescInputText(tostring(length) .. "/" .. tostring(maxchar))
end

function ShareArchiveCtrl:DescEdit_OnFocusGained()
  GetInst("ShareArchiveInterface"):StandReportEvent("MINI_MAP_UPLOAD", "MapIntro", "click")
  if FunctionLimitCtrl:IsNormalBtnClick(FunctionType.RSET_MAPNAME) then
    this:enableEdit(true)
    self.view:DisableSliderFrame()
    self.view:OnFocusDescEdit()
  else
    this:enableEdit(false)
    return
  end
end

function ShareArchiveCtrl:ShowTemplateSetFrame()
  getglobal(self.define.TemplateFrameUI):Show()
end

function ShareArchiveCtrl:InitTemplateSetFrame()
  getglobal(self.define.TemplateFrameUI .. "TitleName"):SetText(GetS(34405))
  
  local function onItemClick(index, DropBtnUI)
    self:TemplateSetFrameTypeItemOnClick(index, DropBtnUI)
  end
  
  local dropdownParam = {
    callbackItemClick = onItemClick,
    DropBtnUI = "ArchiveTemplateSetFrameTypeBtn"
  }
  local limitType = self.model:GetServerLimitType()
  if limitType == self.define.ServerLimitType.Study then
    dropdownParam.list = self.define.TemplateTypeOnlyStudy
  else
    dropdownParam.list = self.define.TemplateType
  end
  GetInst("CommDropDownListCtrl"):Register(dropdownParam)
  local dropdownParam1 = {
    callbackItemClick = onItemClick,
    DropBtnUI = "ArchiveTemplateSetFrameChargeBtn",
    list = self.define.TemplatePriceType
  }
  GetInst("CommDropDownListCtrl"):Register(dropdownParam1)
  local tickStateList = self.model:GetTickState()
  local templateType = self.model:GetTemplateType()
  local priceType = self.model:GetPriceType()
  if tickStateList[3] then
    getglobal("ArchiveTemplateSetFrameTypeBtnName"):SetText(self.define.TemplateType[templateType])
    getglobal("ArchiveTemplateSetFrameChargeBtnName"):SetText(self.define.TemplatePriceType[priceType + 1])
  else
    getglobal("ArchiveTemplateSetFrameTypeBtnName"):SetText(self.define.TemplateType[1])
    getglobal("ArchiveTemplateSetFrameChargeBtnName"):SetText(self.define.TemplatePriceType[1])
  end
end

function ShareArchiveCtrl:TemplateSetFrameCloseBtnOnClick()
  getglobal(self.define.TemplateFrameUI):Hide()
end

function ShareArchiveCtrl:TemplateSetFrameTypeBtnOnClick()
  local uiName = this:GetName()
  if uiName == "ArchiveTemplateSetFrameTypeBtn" then
    local tSize = {w = 340, h = 50}
    GetInst("CommDropDownListCtrl"):Open("ArchiveTemplateSetFrameTypeBtn", 1, tSize)
  elseif uiName == "ArchiveTemplateSetFrameChargeBtn" then
    local tSize = {w = 223, h = 50}
    GetInst("CommDropDownListCtrl"):Open("ArchiveTemplateSetFrameChargeBtn", 1, tSize)
  end
end

function ShareArchiveCtrl:TemplateSetFrameTypeItemOnClick(index, DropBtnUI)
  if DropBtnUI == "ArchiveTemplateSetFrameTypeBtn" then
    self.model:SetTemplateType(index)
    self:ShowOrHideChargeType()
  elseif DropBtnUI == "ArchiveTemplateSetFrameChargeBtn" then
    self.model:SetPriceType(index - 1)
  end
end

function ShareArchiveCtrl:ShowAgreement()
  ShareArchiveInfoFrameAgreementContent_OnClick()
end

function ShareArchiveCtrl:OpenSafeTipFrame()
  OpenSafeTipsView()
end

function ShareArchiveCtrl:OnCoverBtnDown()
  GetInst("ShareArchiveInterface"):StandReportEvent("MINI_MAP_UPLOAD", "CustomCover", "click")
  if IsProtectMode() then
    ShowGameTips(GetS(4842), 3)
    return
  end
  if not self:CanCurUserTypeUse() then
    GetInst("ShareArchiveInterface"):StandReportEvent("MINI_MAP_UPLOAD_IMAGE_UNAVAILABLE", "-", "view")
    GetInst("ShareArchiveInterface"):StandReportEvent("MINI_MAP_UPLOAD_IMAGE_UNAVAILABLE", "CertifiedDeveloper", "view")
    local tiptype = self.model:GetCoverBtnTip()
    local tiptext = ""
    if 1 == tiptype then
      tiptext = GetS(25761)
    elseif 2 == tiptype then
      tiptext = GetS(25762)
    else
      tiptext = GetS(25761)
    end
    MessageBox(32, tiptext, function(btn)
      if btn == "right" then
        GetInst("ShareArchiveInterface"):StandReportEvent("MINI_MAP_UPLOAD_IMAGE_UNAVAILABLE", "CertifiedDeveloper", "click")
        OpenDeveloperLink(2)
      end
    end)
    return
  end
  local param = self.model:GetIncomingParam()
  local worldId = param.worldId
  local tipstring = GetS(25764) .. "\n" .. self.model:GetCoverTip2()
  local maxsize = self.model:GetCoverFileMax()
  sa_ImagePackerManager:AddCoverPicture(worldId, tipstring, maxsize, self.OnAddCoverPicSuccessed, self)
end

function ShareArchiveCtrl:RefreshTopic(topicInfo)
  local b_topic_opened = GetInst("ShareArchiveInterface"):IsTopicOpened()
  self.view:UpdateTopicOpen(b_topic_opened)
  if b_topic_opened then
    self.model:SetTopic(topicInfo)
    local date = GetInst("ShareArchiveInterface"):GetTopicDate()
    self.model:SetTopicDate(date)
    self.view:UpdateTopicBtn(self.model:GetTopic())
  end
end

function ShareArchiveCtrl:RefreshTopicGotoBtn()
  self.model:SetTopicGotoCfg(ns_version.upArchiveTopicCfg)
  self.view:UpdateTopicGotoBtn(self.model:GetTopicGotoCfg())
end

function ShareArchiveCtrl:OnTopicBtnDown()
  local _worldId = self.model:GetCurWorldId()
  local worldInfo = AccountManager:findWorldDesc(_worldId)
  local createtime = worldInfo.createtime
  if (nil == createtime or 0 == createtime) and mapservice.selfMapInfoList and mapservice.selfMapInfoList[_worldId] then
    createtime = mapservice.selfMapInfoList[_worldId].create_time
  end
  local date_8_2 = self.model:GetTopicDate()
  if createtime < date_8_2 then
    ShowGameTips(GetS(25777))
  else
    local param = {
      worldId = _worldId,
      parent = self,
      callback = self.OnTopicSelected,
      topicInfo = self.model:GetTopic()
    }
    GetInst("UIManager"):Open("ShareArchiveTopic", param)
  end
end

function ShareArchiveCtrl:OnTopicSelected(_text, _status)
  if self.define.TopicStatus.Legal == _status then
    local topicInfo = {content = _text, status = _status}
    self:RefreshTopic(topicInfo)
    ShowGameTips(GetS(25776))
  else
    self:GetHttpTopicInfo(_text)
  end
end

function ShareArchiveCtrl:InitGetHttpTopicInfo(param)
  local b_topic_opened = GetInst("ShareArchiveInterface"):IsTopicOpened()
  if b_topic_opened then
    local url = mapservice.getserver() .. "/miniw/talk_topic?act=getTalkTopicStatus&tt_content=" .. param
    url = UrlAddAuth(url)
    ns_http.func.rpc(url, ShareArchive_RespInitTopicInfo, param, nil, true)
  end
end

function ShareArchive_RespInitTopicInfo(ret, text)
  local define = GetInst("UIManager"):GetCtrl("ShareArchive").define
  if 0 == ret.ret then
    local topicInfo = {
      content = ret.data.content,
      status = ret.data.status
    }
    GetInst("UIManager"):GetCtrl("ShareArchive"):RefreshTopic(topicInfo)
  end
end

function ShareArchiveCtrl:GetHttpTopicInfo(param)
  local b_topic_opened = GetInst("ShareArchiveInterface"):IsTopicOpened()
  if b_topic_opened then
    local url = mapservice.getserver() .. "/miniw/talk_topic?act=getTalkTopicStatus&tt_content=" .. param
    url = UrlAddAuth(url)
    ns_http.func.rpc(url, ShareArchive_RespTopicInfo, param, nil, true)
  end
end

function ShareArchive_RespTopicInfo(ret, text)
  local define = GetInst("UIManager"):GetCtrl("ShareArchive").define
  if 0 == ret.ret then
    local topicInfo = {
      content = ret.data.content,
      status = ret.data.status
    }
    GetInst("UIManager"):GetCtrl("ShareArchive"):RefreshTopic(topicInfo)
    if define.TopicStatus.Illegal ~= ret.data.status then
      ShowGameTips(GetS(25776))
    else
      ShowGameTips(GetS(25782))
    end
  elseif 1 == ret.ret then
    local topicInfo = {
      content = text,
      status = define.TopicStatus.None
    }
    GetInst("UIManager"):GetCtrl("ShareArchive"):RefreshTopic(topicInfo)
    ShowGameTips(GetS(25776))
  else
    ShowGameTips(ret.msg)
  end
end

function ShareArchiveCtrl:OnDeleteTopicBtnDown()
  self:RefreshTopic(nil)
end

function ShareArchiveCtrl:ShowTopicLink()
  local cfg = self.model:GetTopicGotoCfg()
  if cfg and 1 == cfg.type then
    open_http_link(cfg.url, "posting")
  else
    GetInst("UIManager"):Close(self.define.uiName)
    global_jump_ui(46)
  end
end

function ShareArchiveCtrl:OnAddCoverPicSuccessed(thumb_path)
  if not self.view:IsAddMoreBtnShown() then
    GetInst("ShareArchiveInterface"):StandReportEvent("MINI_MAP_UPLOAD", "AddMore", "view")
  end
  local b_show_addmorebtn = sa_ImagePackerManager.intropic_numlimit > 0
  self.view:ShowCoverPic(thumb_path, b_show_addmorebtn)
  self.view:SetCoverBtnName(true)
  self:ShowCoverTip2()
end

function ShareArchiveCtrl:CanCurUserTypeUse()
  return self.model:GetCoverBtnUseful()
end

function ShareArchiveCtrl:OnDeleteCover()
  MessageBox(28, GetS(25763), function(btn)
    if btn == "left" then
      local param = self.model:GetIncomingParam()
      local worldId = param.worldId
      sa_ImagePackerManager:DeleteCoverPic(worldId)
      local worldInfo = AccountManager:findWorldDesc(worldId)
      local worldMap = self.model:GetCurWorldMap()
      self.view:UpdatePic(worldInfo, worldMap)
      self.view:ShowAddMoreBtn(false)
      self.view:SetCoverBtnName(false)
      self:ShowCoverTip2()
    elseif btn == "right" then
    end
  end)
end

function ShareArchiveCtrl:OnAddMoreBtnDown()
  GetInst("ShareArchiveInterface"):StandReportEvent("MINI_MAP_UPLOAD", "AddMore", "click")
  if IsProtectMode() then
    ShowGameTips(GetS(4842), 3)
    return
  end
  if not self:CanCurUserTypeUse() then
    GetInst("ShareArchiveInterface"):StandReportEvent("MINI_MAP_UPLOAD_IMAGE_UNAVAILABLE", "-", "view")
    GetInst("ShareArchiveInterface"):StandReportEvent("MINI_MAP_UPLOAD_IMAGE_UNAVAILABLE", "CertifiedDeveloper", "view")
    local tiptype = self.model:GetCoverBtnTip()
    local tiptext = ""
    if 1 == tiptype then
      tiptext = GetS(25761)
    elseif 2 == tiptype then
      tiptext = GetS(25762)
    else
      tiptext = GetS(25761)
    end
    local strType = MessageBoxEx(7, tiptext, "")
    if strType and strType == "cancel" then
      GetInst("ShareArchiveInterface"):StandReportEvent("MINI_MAP_UPLOAD_IMAGE_UNAVAILABLE", "CertifiedDeveloper", "click")
      OpenDeveloperLink(2)
    else
    end
    return
  end
  local param = self.model:GetIncomingParam()
  local worldId = param.worldId
  local tipstring = GetS(25764) .. "\n" .. self.model:GetCoverTip2()
  local maxsize = self.model:GetCoverFileMax()
  sa_ImagePackerManager:AddIntroPicture(worldId, tipstring, maxsize, self.OnAddIntroPicSuccessed, self)
end

function ShareArchiveCtrl:OnAddIntroPicSuccessed()
  self:ShowCoverTip2()
end

function ShareArchiveCtrl:OnDeleteIntroPic()
  local index = this:GetParentFrame():GetClientID()
  local param = self.model:GetIncomingParam()
  local worldId = param.worldId
  sa_ImagePackerManager:DeleteIntroPic(worldId, index)
  self:ShowCoverTip2()
end

function ShareArchiveCtrl:CloseUploadTip()
  self.model:SetUploadTipShow(false)
  self.view:ShowUploadTip(false)
end

function ShareArchiveCtrl:Pic_OnMouseDown()
end

function ShareArchiveCtrl:Pic_OnMouseMove()
end

function ShareArchiveCtrl:Pic_OnMouseUp()
end

function ShareArchiveCtrl:onDragBtnMouseDown(iKey, szFlag, iPressedDownX, iPressedDownY)
end

function ShareArchiveCtrl:onDragBtnMouseUp(iKey, szFlag)
end

function ShareArchiveCtrl:Pic_OnMouseLeave(iKey, szFlag)
end

function ShareArchiveCtrl:onDragBtnMouseMove(iPressedDownX, iPressedDownY, iMouseX, iMouseY)
end

function ShareArchiveCtrl:JudgeMapHasModified(worldInfo, param)
  if worldInfo and param then
    if worldInfo.worldname ~= param.name then
      return true
    end
    if worldInfo.memo ~= param.desc then
      return true
    end
    if worldInfo.gameLabel ~= param.label then
      return true
    end
    if worldInfo.open ~= param.open then
      return true
    end
    if worldInfo.PriceType ~= param.priceType then
      return true
    end
    if worldInfo.TempType ~= param.templateType then
      return true
    end
    if worldInfo.Price ~= param.price then
      return true
    end
    if worldInfo.canrecord ~= param.canrecord then
      return true
    end
    if worldInfo.logintime > worldInfo.shareVersion then
      return true
    end
  end
  if GetInst("ShareArchiveInterface"):GetSocialIsChange() then
    return true
  end
  return false
end

sa_ImagePackerManager = {
  cover_config = {
    b_cover = false,
    b_upload = false,
    cover_fullpath = ""
  },
  AddCoverPicture = function(self, worldId, tipstring, maxsize, success_callback, myself)
    print("sa_ImagePackerManager:AddCoverPicture:")
    local filepath = "data/w" .. tostring(worldId) .. "/"
    local filename = "cover1.png"
    local filenametemp = "cover1_temp.png"
    local filetemp = filepath .. filenametemp
    local file = filepath .. filename
    local thumb_path = filepath .. "thumb.png_"
    local thumb_temp_path = filepath .. "thumb_temp.png_"
    local webp_path = filepath .. "thumb.webp_"
    local webp_temp_path = filepath .. "thumb_temp.webp_"
    local config_path = filepath .. "cover.data"
    local b_overflow = false
    
    function sa_ImagePackerManager.upload_pic_callback()
      local picSize = gFunc_getStdioFileSize(filetemp)
      picSize = picSize / 1024
      if picSize >= maxsize then
        MessageBox(4, tipstring)
        b_overflow = true
        return
      end
      local ret = Snapshot:cutPicMaxSize(filetemp, file, 512, 288)
      if 0 == ret then
        if not self.cover_config.b_cover then
          gFunc_renameStdioPath(thumb_path, thumb_temp_path)
          Snapshot:calculateAndSavePicSizeFB(thumb_temp_path)
          gFunc_renameStdioPath(webp_path, webp_temp_path)
        end
        gFunc_renameStdioPath(file, thumb_path)
        gFunc_png2webp(thumb_path, webp_path, 90)
        Snapshot:updateSnapshotInfo(worldId)
        self.cover_config.b_cover = true
        self.cover_config.b_upload = false
        self.cover_config.cover_fullpath = thumb_path
        local jsonFile = JSON:encode(self.cover_config)
        local length = string.len(jsonFile)
        gFunc_writeBinaryFile(config_path, jsonFile, length)
      else
        if 3 == ret then
          MessageBox(4, tipstring)
          b_overflow = true
        else
        end
      end
      print("sa_ImagePackerManager AddPicture:Successful:")
      if gFunc_isStdioFileExist(thumb_path) then
        if not b_overflow then
          success_callback(myself, thumb_path)
        end
      else
        print("file error:")
      end
    end
    
    if GetClientInfo():isPC() then
      g_picType = GetClientInfo():showImagePicker(filetemp, 1, true)
    else
      g_picType = GetClientInfo():showImagePicker(filetemp, 1, false)
    end
    if g_picType ~= 0 then
    else
      Log("showImagePicker = false " .. tostring(g_picType))
      sa_ImagePackerManager.upload_pic_callback = nil
    end
  end,
  InitCoverConfig = function(self, worldId)
    local filepath = "data/w" .. tostring(worldId) .. "/"
    local config_path = filepath .. "cover.data"
    if gFunc_isStdioFileExist(config_path) then
      local length = 0
      local cfgstr = gFunc_readBinaryFile(config_path, length)
      cfgstr = cfgstr and JSON:decode(cfgstr)
      if nil ~= cfgstr.b_cover then
        self.cover_config.b_cover = cfgstr.b_cover
        self.cover_config.b_upload = cfgstr.b_upload
      end
      if nil ~= cfgstr.cover_fullpath then
        self.cover_config.cover_fullpath = cfgstr.cover_fullpath
      end
    else
      self.cover_config.b_cover = false
      self.cover_config.b_upload = false
      self.cover_config.cover_fullpath = ""
    end
  end,
  DeleteCoverPic = function(self, worldId)
    self.cover_config.b_cover = false
    self.cover_config.b_upload = false
    self.cover_config.cover_fullpath = ""
    local filepath = "data/w" .. tostring(worldId) .. "/"
    local config_path = filepath .. "cover.data"
    self:WriteCoverCfg(config_path)
    local thumb_path = filepath .. "thumb.png_"
    local thumb_temp_path = filepath .. "thumb_temp.png_"
    gFunc_renameStdioPath(thumb_temp_path, thumb_path)
    local webp_path = filepath .. "thumb.webp_"
    local webp_temp_path = filepath .. "thumb_temp.webp_"
    gFunc_renameStdioPath(webp_temp_path, webp_path)
    self:DeleteAllIntroPics(worldId)
  end,
  HaveCoverPic = function(self)
    return self.cover_config.b_cover
  end,
  HasCover = function(self, worldId)
    local filepath = "data/w" .. tostring(worldId) .. "/"
    local thumb_temp_path = filepath .. "thumb_temp.png_"
    return gFunc_isStdioFileExist(thumb_temp_path)
  end,
  ScreenShot = function(self, worldId)
    self.cover_config.b_cover = false
    self.cover_config.b_upload = false
    self.cover_config.cover_fullpath = ""
    local filepath = "data/w" .. tostring(worldId) .. "/"
    local config_path = filepath .. "cover.data"
    self:WriteCoverCfg(config_path)
    local thumb_temp_path = filepath .. "thumb_temp.png_"
    local webp_temp_path = filepath .. "thumb_temp.webp_"
    if gFunc_isStdioFileExist(thumb_temp_path) then
      gFunc_deleteStdioFile(thumb_temp_path)
    end
    if gFunc_isStdioFileExist(webp_temp_path) then
      gFunc_deleteStdioFile(webp_temp_path)
    end
    self:DeleteAllIntroPics(worldId)
  end,
  WriteCoverCfg = function(self, config_path)
    local jsonFile = JSON:encode(self.cover_config)
    local length = string.len(jsonFile)
    gFunc_writeBinaryFile(config_path, jsonFile, length)
  end,
  intropic_list = {},
  intropic_numlimit = 3,
  update_intropic_callback = nil,
  update_intropic_self = nil,
  GetIntroPicsNum = function(self)
    if nil == self.intropic_list then
      return 0
    end
    return #self.intropic_list
  end,
  WriteIntroPicCfg = function(self, config_path)
    local jsonFile = JSON:encode(self.intropic_list)
    local length = string.len(jsonFile)
    gFunc_writeBinaryFile(config_path, jsonFile, length)
  end,
  AddIntroPicture = function(self, worldId, tipstring, maxsize, success_callback, myself)
    print("sa_ImagePackerManager.AddIntroPicture:")
    local index = self:GetIntroPicsNum() + 1
    local filepath = "data/w" .. tostring(worldId) .. "/intropics/"
    local filetempname = "intro" .. index .. "_temp.png"
    local filename = "intro" .. index .. ".png"
    local filetemp = filepath .. filetempname
    local file = filepath .. filename
    local config_path = filepath .. "intropics.data"
    local config_path2 = "data/w" .. tostring(worldId) .. "/cover.data"
    if not gFunc_isStdioDirExist(filepath) then
      gFunc_makeStdioDir(filepath)
    end
    
    function sa_ImagePackerManager.upload_pic_callback2()
      local picSize = gFunc_getStdioFileSize(filetemp)
      picSize = picSize / 1024
      if picSize >= maxsize then
        MessageBox(4, tipstring)
        return
      end
      local ret = Snapshot:cutPicMaxSize(filetemp, file, 512, 288)
      if 0 == ret then
        self.cover_config.b_upload = false
        local final_file = file .. "_"
        gFunc_renameStdioPath(file, final_file)
        table.insert(self.intropic_list, final_file)
        self:WriteIntroPicCfg(config_path)
        self:WriteCoverCfg(config_path2)
        Snapshot:calculateAndSavePicSizeFB(final_file)
      else
        if 3 == ret then
          MessageBox(4, tipstring)
        else
        end
      end
      print("sa_ImagePackerManager AddPicture:Successful:")
      self:RefreshIntroPics()
      success_callback(myself)
    end
    
    if GetClientInfo():isPC() then
      g_picType = GetClientInfo():showImagePicker(filetemp, 1, true)
    else
      g_picType = GetClientInfo():showImagePicker(filetemp, 1, false)
    end
    if g_picType ~= 0 then
    else
      Log("showImagePicker = false " .. tostring(g_picType))
      self.upload_pic_callback2 = nil
    end
  end,
  InitIntroPicsConfig = function(self, worldId, callback, myself)
    local filepath = "data/w" .. tostring(worldId) .. "/intropics/"
    local config_path = filepath .. "intropics.data"
    if gFunc_isStdioFileExist(config_path) then
      local length = 0
      local cfgstr = gFunc_readBinaryFile(config_path, length)
      cfgstr = cfgstr and JSON:decode(cfgstr)
      if nil ~= cfgstr then
        self.intropic_list = cfgstr
      end
    else
      self.intropic_list = {}
    end
    self.update_intropic_callback = callback
    self.update_intropic_self = myself
  end,
  DeleteIntroPic = function(self, worldId, index)
    if index > #self.intropic_list then
      Log("Delete failed ")
    end
    self.cover_config.b_upload = false
    local filepath = "data/w" .. tostring(worldId) .. "/intropics/"
    local length = #self.intropic_list
    for i = index, length - 1 do
      local ii = i + 1
      local front_file = filepath .. "intro" .. i .. ".png_"
      local behind_file = filepath .. "intro" .. ii .. ".png_"
      gFunc_renameStdioPath(behind_file, front_file)
    end
    table.remove(self.intropic_list, length)
    local last_file = filepath .. "intro" .. length .. ".png_"
    gFunc_deleteStdioFile(last_file)
    local config_path = filepath .. "intropics.data"
    self:WriteIntroPicCfg(config_path)
    local config_path2 = "data/w" .. tostring(worldId) .. "/cover.data"
    self:WriteCoverCfg(config_path2)
    self:RefreshIntroPics()
  end,
  DeleteAllIntroPics = function(self, worldId)
    for i = 1, #self.intropic_list do
      gFunc_deleteStdioFile(self.intropic_list[i])
    end
    self.intropic_list = {}
    local filepath = "data/w" .. tostring(worldId) .. "/intropics/"
    local config_path = filepath .. "intropics.data"
    self:WriteIntroPicCfg(config_path)
    self:RefreshIntroPics()
  end,
  RefreshIntroPics = function(self)
    if nil ~= self.update_intropic_callback then
      self.update_intropic_callback(self.update_intropic_self)
    end
  end,
  IsIntroPICSOverFlow = function(self)
    return #self.intropic_list > self.intropic_numlimit
  end,
  OnUploadMap = function(self, worldId)
    self.cover_config.b_upload = true
    local filepath = "data/w" .. tostring(worldId) .. "/"
    local config_path = filepath .. "cover.data"
    self:WriteCoverCfg(config_path)
  end,
  IsUploadCover = function(self)
    return self.cover_config.b_upload
  end
}

function GetCurIntroPics()
  return sa_ImagePackerManager.intropic_list
end

B_UploadPicChanged = false

function GetIsUploadPicChanged()
  return B_UploadPicChanged
end

function ShareArchive_MapUploadEnd(wid)
  local ctrl = GetInst("UIManager"):GetCtrl("ShareArchive")
  if ctrl then
    local topic = GetInst("UIManager"):GetCtrl("ShareArchive").model:GetWillUpTopic(wid)
    local uin = AccountManager:getUin()
    local define = GetInst("UIManager"):GetCtrl("ShareArchive").define
    if nil == topic then
      GetInst("UIManager"):GetCtrl("ShareArchive").view:ShowBindingBtn(false)
    elseif define.TopicStatus.Illegal == topic.status then
      GetInst("UIManager"):GetCtrl("ShareArchive").view:ShowBindingBtn(false)
    else
      ShareArchive_MapTopicBind(wid, topic.content, uin)
    end
  end
end

function ShareArchive_MapTopicBind(worldId, topic, uin)
  local b_topic_opened = GetInst("ShareArchiveInterface"):IsTopicOpened()
  if b_topic_opened then
    local url = mapservice.getserver() .. "/miniw/map/?act=map_topic_bind&wid=" .. worldId .. "&topic=" .. topic
    url = UrlAddAuth(url)
    ns_http.func.rpc(url, RespShareArchive_MapTopicBind, tonumber(worldId), nil, true)
  end
end

function RespShareArchive_MapTopicBind(ret, wid)
  GetInst("UIManager"):GetCtrl("ShareArchive").view:ShowBindingBtn(false)
  GetInst("UIManager"):GetCtrl("ShareArchive").model:ClearWillUpTopic(wid)
  if 0 == ret.ret then
    local topic = ret.data.topic
    if mapservice.mapTopicList and mapservice.mapTopicList[wid] then
      mapservice.mapTopicList[wid] = topic
    end
    if mapservice.selfMapInfoList and mapservice.selfMapInfoList[wid] then
      mapservice.selfMapInfoList[wid].topic = topic
    end
    local param = GetInst("UIManager"):GetCtrl("ShareArchive").model:GetIncomingParam()
    local worldId = param.worldId
    if getglobal("ShareArchive"):IsShown() and wid == worldId then
      local topicInfo
      if topic then
        for key, value in pairs(topic) do
          topicInfo = {
            content = value.topic,
            status = value.state
          }
          break
        end
      end
      GetInst("UIManager"):GetCtrl("ShareArchive").firstTopic = topicInfo
      GetInst("UIManager"):GetCtrl("ShareArchive"):RefreshTopic(topicInfo)
    end
    GetInst("UserTaskInterface"):UserTaskEventReport("Topic", 1)
  elseif 11 == ret.ret then
    ShowGameTips(GetS(25783))
  else
    ShowGameTips(GetS(25784))
  end
end

function ShareArchive_MapUploadFailed()
  if GetInst("UIManager") and GetInst("UIManager"):GetCtrl("ShareArchive") and GetInst("UIManager"):GetCtrl("ShareArchive").view then
    GetInst("UIManager"):GetCtrl("ShareArchive").view:ShowBindingBtn(false)
  end
end
