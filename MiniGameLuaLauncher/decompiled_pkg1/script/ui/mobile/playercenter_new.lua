local m_NewPlayerCenterParam = {m_bIsNew = true}
local settingPage3Name = "PlayerCenterDataEditPage3"
local permissionStateTextName = {
  [settingPage3Name + "LocateStatusText"] = DevicePermission_Location,
  [settingPage3Name + "AlbumStatusText"] = DevicePermission_WriteExternalStorage,
  [settingPage3Name + "CameraStatusText"] = DevicePermission_Camera,
  [settingPage3Name + "ContactStatusText"] = DevicePermission_Contacts,
  [settingPage3Name + "MicrophoneStatusText"] = DevicePermission_MicroPhone,
  [settingPage3Name + "CalendarStatusText"] = DevicePermission_Calendar
}
local permissionUIName = {
  [1] = "PlayerCenterDataEditPage3Locate",
  [2] = "PlayerCenterDataEditPage3Album",
  [3] = "PlayerCenterDataEditPage3Camera",
  [4] = "PlayerCenterDataEditPage3Contact",
  [5] = "PlayerCenterDataEditPage3Microphone",
  [6] = "PlayerCenterDataEditPage3Calendar",
  [7] = "PlayerCenterDataEditPage3Recommend"
}
local m_permissionIdx = {
  locate = 1,
  album = 2,
  camera = 3,
  contact = 4,
  microphone = 5,
  calendar = 6,
  recommend = 7
}
local m_permissionTitle = {
  GetS(1000614),
  GetS(1000615),
  GetS(1000616),
  GetS(1000617),
  GetS(1000618),
  GetS(1000619)
}
local m_permissionContent = {
  GetS(1000623),
  GetS(1000624),
  GetS(1000625),
  GetS(1000626),
  GetS(1000627),
  GetS(1000628),
  GetS(1000629)
}
local m_emojis = {
  {
    code = "#A106",
    icon = "face1.png",
    anim = 100166,
    effect = "anim_100166"
  },
  {
    code = "#A101",
    icon = "face2.png",
    anim = 100167,
    effect = "anim_100167"
  },
  {
    code = "#A104",
    icon = "face3.png",
    anim = 100168,
    effect = "anim_100168"
  },
  {
    code = "#A102",
    icon = "face4.png",
    anim = 100169,
    effect = "anim_100169"
  },
  {
    code = "#A103",
    icon = "face5.png",
    anim = 100158,
    effect = "anim_100158"
  },
  {
    code = "#A105",
    icon = "face6.png",
    anim = 100159,
    effect = "anim_100159"
  },
  {
    code = "#A107",
    icon = "xihuan.png",
    anim = 100171,
    effect = "anim_100171"
  },
  {
    code = "#A108",
    icon = "wabikong.png",
    anim = 100172,
    effect = "anim_100172"
  },
  {
    code = "#A109",
    icon = "dianzan.png",
    anim = 100173,
    effect = "anim_100173"
  },
  {
    code = "#A110",
    icon = "haixiu.png",
    anim = 100174,
    effect = "anim_100174"
  },
  {
    code = "#A111",
    icon = "liulei.png",
    anim = 100175,
    effect = "anim_100175"
  },
  {
    code = "#A112",
    icon = "keai.png",
    anim = 100176,
    effect = "anim_100176"
  },
  {
    code = "#A113",
    icon = "shouqibao.png",
    anim = 100177,
    effect = "anim_100177"
  },
  {
    code = "#A114",
    icon = "kun.png",
    anim = 100178,
    effect = "anim_100178"
  },
  {
    code = "#A115",
    icon = "jingya.png",
    anim = 100179,
    effect = "anim_100179"
  },
  {
    code = "#A116",
    icon = "yun.png",
    anim = 100180,
    effect = "anim_100180"
  },
  {
    code = "#A117",
    icon = "shaojiao.png",
    anim = 100181,
    effect = "anim_100181"
  },
  {
    code = "#A118",
    icon = "bye.png",
    anim = 100182,
    effect = "anim_100182"
  },
  {
    code = "#A100",
    icon = "face6.png",
    anim = 100108
  },
  callback = nil
}
g_heads_frame_config = nil
g_heads_frame_config_map = nil
g_picType = 0
local curTabIdx

function OpenNewPlayerCenter(playerUin, from)
  if threadpool.running then
    __IN_OpenNewPlayerCenter(playerUin, from)
  else
    threadpool:work(function()
      __IN_OpenNewPlayerCenter(playerUin, from)
    end)
  end
end

function __IN_OpenNewPlayerCenter(playerUin, from)
  print("OpenNewPlayerCenter:")
  PlayerCenterFrame_setTarget(playerUin)
  local eventMgr = GetInst("eventMgr")
  eventMgr:dispatchDelay(EnumGameEvent.MultiGame_OpenPage)
  if m_NewPlayerCenterParam.m_bIsNew then
    t_exhibition:parseSwitch()
    t_exhibition.init(playerUin)
    getglobal("PlayerExhibitionCenter"):Show()
    ExhibitionLeftTabBtnTemplate_OnClick(t_ExhibitionCenter.define.tabHome, nil, true)
    if ClientCurGame and ClientCurGame:isInGame() and not ClientCurGame:isOperateUI() then
      ClientCurGame:setOperateUI(true)
    end
    if GetInst("MiniUIManager") then
      GetInst("MiniUIManager"):PushUIViewToHistory("PlayerCenterFrame", {enableEscapeClose = true, onAccelKey_Escape = PlayerExhibitionCenterClose_OnClick}, true, true)
    end
  else
    getglobal("PlayerCenterFrame"):Show()
  end
  openCenterFromType = from
  if from == "mobpush" then
    standReportEvent("9923", "BACKFLOW", "Personal", "view", {standby1 = 1, standby2 = 0})
  end
end

function NewPlayerCenterFrameCloseBtn_OnClick()
  getglobal("NewPlayerCenterFrame"):Hide()
end

local m_ZoneIsPostingRedTagShow = false

function OnPostingMsg(msg_)
  print("OnPostingMsg msg_=", msg_)
  ZoneSetPostingRedTagState(false, true)
  NewRedDotMgr:AddRedDotItem(NewRedDotConst.E_DataType.Reply, msg_.event_session)
end

function ZoneSetPostingRedTagState(bIsInit, bNeedShow)
  print("ZoneSetPostingRedTagState:")
  local k = "zone_postredtag"
  if bIsInit then
    print("Init:")
    bNeedShow = getkv(k, k)
  else
    print("not Init:")
  end
  if bNeedShow then
    setkv(k, true, k)
    ShowMiniLobbyHeadPostingRedTag()
    m_ZoneIsPostingRedTagShow = true
  else
    setkv(k, false, k)
    HideMiniLobbyHeadPostingRedTag()
    m_ZoneIsPostingRedTagShow = false
  end
  NewRedDotMgr:RefreshRedDot(NewRedDotConst.E_DataType.Reply)
end

function ZoneGetPostingRedTagState()
  print("ZoneGetPostingRedTagState:")
  print(m_ZoneIsPostingRedTagShow)
  return m_ZoneIsPostingRedTagShow
end

local m_ExhibitionCenter = {}

function ExhibitionInfoPage2_OnLoad()
  print("ExhibitionInfoPage2_OnLoad:")
end

function CreateDynamicItemsByTemplate()
  print("CreateDynamicItemsByTemplate:")
  local list = {
    {
      singleH = 137,
      boxH = 502,
      createCount = 200,
      type_name = "Button",
      template_name = "FriendDynamicTemplate",
      parent_name = "ExhibitionInfoPage2CommentSlider",
      planeUI = "ExhibitionInfoPage2CommentSliderPlane",
      firstName = "ExhibitionInfoPage2CommentSliderCell"
    },
    {
      singleH = 137,
      boxH = 502,
      createCount = 200,
      type_name = "Button",
      template_name = "MyDynamicTemplate",
      parent_name = "MyDynamicBox",
      planeUI = "MyDynamicBoxPlane",
      firstName = "MyDynamicBoxCell"
    },
    {
      singleH = 137,
      boxH = 502,
      createCount = 200,
      type_name = "Button",
      template_name = "LatestDynamicTemplate",
      parent_name = "LatestDynamicBox",
      planeUI = "LatestDynamicBoxPlane",
      firstName = "LatestDynamicBoxCell"
    },
    {
      singleH = 100,
      boxH = 405,
      createCount = 200,
      type_name = "Button",
      template_name = "FriendDynamicReplyTemplate",
      parent_name = "FriendDynamicFrameReplyBox",
      planeUI = "FriendDynamicFrameReplyBoxPlane",
      firstName = "FriendDynamicFrameReplyBoxItem"
    }
  }
  local y = 0
  local planeUI = ""
  for i = 1, #list do
    local list_node = list[i]
    local planeUI = list_node.planeUI
    local plane = getglobal(planeUI)
    local createCount = list_node.createCount
    for i = 1, createCount do
      local name = list_node.firstName .. i
      local item = UIFrameMgr:CreateFrameByTemplate(list_node.type_name, name, list_node.template_name, list_node.parent_name)
      if item then
        item:Hide()
        item:SetHeight(list_node.singleH)
        item:SetClientID(i)
        y = y + list_node.singleH
      end
    end
    y = math.max(y, 465)
    plane:SetHeight(y)
  end
end

function ExhibitionInfoPage2_OnShow()
end

function ExhibitionInfoPage2_OnHide()
end

function ExhibitionInfoPage2MoreBtn_OnClick()
  print("ExhibitionInfoPage2_MoreBtn_OnClick:")
  if false == AccountSafetyCheck:FunCheck(AccountSafetyCheck.FunType.DYNAMIC_PUBLISH, ExhibitionInfoPage2MoreBtn_OnClick) then
    return
  end
  if ns_data.IsGameFunctionProhibited("p", 10585, 10586) then
    return
  end
  standReportEvent("7", "PERSONAL_INFO_UPDATES", "SendUpdatesButton", "click")
  getglobal("DynamicPublishFrame"):Show()
end

local m_ZoneStoreData = {
  rootData = {
    bIsRoot = true,
    bNeedRestoreData = false,
    bIsClickCloseBtn = false
  }
}
local CountryNameIds = {4150, 4151}
local m_ZoneDynamicMgrParam = {
  needPull = true,
  needPullMyList = true,
  needPullLatest = true,
  uin = 0,
  curDynamicIndex = 1,
  curDynamicDetail = {},
  curCommentList = {},
  curLastCommentCT = 0,
  curFriendCircleCT = 0,
  curMyListCT = 0,
  curLatestCT = 0,
  bNeedSetCommentBottom = false,
  curReplyIndex = 0,
  curPicCount = 0,
  curLink = nil,
  curLinkTitle = nil,
  curPicSeatUsed = {
    false,
    false,
    false
  },
  bIsPublishing = false,
  UploadedPicCount = 0,
  bIsMainPageDirty = true,
  bIsMyPageDirty = true,
  bIsLatestPageDirty = true,
  CircleList = {},
  MyDataList = {},
  LatestList = {},
  WhiteList = {},
  DataList = {},
  curPullType = 1,
  curFrame = "",
  SensitiveWordShieldingPicPath = "ui/snap_jubao.png",
  SensitiveWordWhiteList = {
    [1000] = 1,
    [1000001000] = 1,
    [1001] = 1,
    [1000001001] = 1,
    [1002] = 1,
    [1000001002] = 1
  },
  DomesticPublishWhiteList = {
    [1000] = 1,
    [1101] = 1,
    [1102] = 1,
    [1109] = 1,
    [2315] = 1,
    [1103] = 1
  },
  OverseasPublishWhiteList = {
    [1000001000] = 1
  },
  myCommentList = {},
  bIsMyDynamicPlaneAddHeight = false,
  myDynamicPlaneAdaptHeight = 0,
  Init = function(self, _uin)
    print("Init:uin = " .. _uin)
    self.curDynamicDetail = {}
    self.curCommentList = {}
    self.curDynamicIndex = 1
    self.curLastCommentCT = 0
    self.curFriendCircleCT = 0
    self.curMyListCT = 0
    self.curLatestCT = 0
    self.curLink = nil
    self.curReplyIndex = 0
    self.curPicCount = 0
    self.curPicSeatUsed = {
      false,
      false,
      false
    }
    self.bNeedSetCommentBottom = false
    self.needPull = true
    self.needPullMyList = true
    self.needPullLatest = true
    self.bIsMainPageDirty = true
    self.bIsMyPageDirty = true
    self.curPullType = 1
    self.CircleList = {}
    self.MyDataList = {}
    self.uin = _uin
    self.selectPullType = 1
    self.WhiteList = self.DomesticPublishWhiteList
    local env = GetIWorldConfig():getGameData("game_env")
    if env == 10 or 10 < env then
      self.WhiteList = self.OverseasPublishWhiteList
    end
    self:IninCellList("ExhibitionInfoPage2CommentSliderCell")
    self:IninCellList("MyDynamicBoxCell")
    self:IninCellList("LatestDynamicBoxCell")
    self:ReStoreRootData()
    getglobal("ExhibitionInfoPage2CommentSlider"):resetOffsetPos()
    getglobal("MyDynamicBox"):resetOffsetPos()
    getglobal("LatestDynamicBox"):resetOffsetPos()
  end,
  InitPublishFrame = function(self)
    print("InitPublishFrame:")
    self.curPicCount = 0
    self.curLink = nil
    self.curLinkTitle = nil
    self.curPicSeatUsed = {
      false,
      false,
      false
    }
    self.UploadedPicCount = 0
    self.bIsUploadingPic = false
    for i = 1, 3 do
      getglobal("DynamicPublishFrameDynamicPic" .. i):Hide()
      getglobal("DynamicPublishFrameDynamicPic" .. i .. "Del"):Hide()
    end
    getglobal("DynamicPublishFrameDynamicLink"):Hide()
    if ShareToDynamic.isShareDynamic then
      ShareToDynamic:AddPicture()
    end
    print("ns_version.posting_pic = ", ns_version.posting_pic)
    local picBtn = getglobal("DynamicPublishFrameInsertPicBtn")
    picBtn:Hide()
    if ns_version and check_apiid_ver_conditions(ns_version.posting_pic, false) then
      print("\228\184\138\228\188\160\229\155\190\231\137\135\229\188\128\229\133\179:")
      picBtn:Show()
    end
    local linkBtn = getglobal("DynamicPublishFrameInsertLinkBtn")
    linkBtn:Hide()
    if ns_version and check_apiid_ver_conditions(ns_version.posting_link, false) then
      print("\228\184\138\228\188\160\233\147\190\230\142\165\229\188\128\229\133\179:")
      linkBtn:Show()
    end
  end,
  PushDynamic = function(self)
    print("PushDynamic:")
    local content = getglobal("DynamicPublishFrameTextEdit"):GetText() or ""
    if CheckFilterString(content) then
      HideNoTransparentLoadLoop()
      return
    end
    if content == nil or content == "" then
      ShowGameTips(GetS(20562))
      HideNoTransparentLoadLoop()
      return
    end
    content = escape(content)
    if ns_version and ns_version.proxy_url then
      print("ns_version.proxy_url = " .. ns_version.proxy_url)
    else
      ShowGameTips(GetS(20561))
      HideNoTransparentLoadLoop()
      return
    end
    
    local function callback(ret)
      print("callback:", ret)
      HideNoTransparentLoadLoop()
      getglobal("DynamicPublishFrame"):Hide()
      getglobal("DynamicPublishFrameTextEdit"):Clear()
      getglobal("DynamicLinkEditFrameLinkEdit"):Clear()
      getglobal("DynamicLinkEditFrameTitleEdit"):Clear()
      getglobal("DynamicPublishFrameCommitBtn"):Enable()
      t_share_data:ShowNextRewardDisplay()
      if not ret then
        ShowGameTips(GetS(20561) .. ", ret is nil")
        return
      end
      if ret and ret.ret == 0 then
        print("\229\143\145\232\161\168\230\136\144\229\138\159")
        if IsOverseasVer() or isAbroadEvn() then
          ShowGameTips(GetS(20667), 3)
        else
          ShowGameTips(GetS(20591), 3)
        end
        print(ret)
        self.needPull = true
        self.needPullLatest = true
        self.needPullMyList = true
        self.bIsMainPageDirty = true
        self.bIsMyPageDirty = true
        self.bIsLatestPageDirty = true
        self.curFriendCircleCT = 0
        self.curMyListCT = 0
        self.curLatestCT = 0
        self.CircleList = {}
        self.MyDataList = {}
        self.LatestList = {}
        self.DataList = {}
        self:PullDyanmicList(curTabIdx or 1)
        getglobal("ExhibitionInfoPage2CommentSlider"):resetOffsetPos()
        NewBattlePassEventOnTrigger("publish")
        MAReportTask(EnumMATaskParam.SendPost)
        if GetInst("UIManager"):GetCtrl("ArchiveInfoFrameEx") then
          GetInst("UIManager"):GetCtrl("ArchiveInfoFrameEx"):ShareSuccess()
        end
      elseif ret.ret == 9 then
        ShowGameTips(GetS(121) .. "(" .. ret.ret .. ")", 3)
      elseif ret.ret == 21 then
        ShowGameTips(GetS(22037) .. "(" .. ret.ret .. ")", 3)
      elseif ret.ret == 22 then
        ShowGameTipsWithoutFilter(GetS(10643) .. "(" .. ret.ret .. ")", 3)
      elseif ret.ret == 20 then
        ShowGameTipsWithoutFilter(GetS(100218) .. "(" .. ret.ret .. ")", 3)
      elseif ret.ret == 1 then
        ShowGameTips(GetS("55704"))
      elseif ret.ret then
        ShowGameTips(GetS(20561) .. "(" .. ret.ret .. ")")
      else
        ShowGameTips(GetS(20561))
      end
    end
    
    local seq = ""
    if self.curPicCount == 1 then
      seq = "1"
    elseif self.curPicCount == 2 then
      seq = "1,2"
    elseif self.curPicCount == 3 then
      seq = "1,2,3"
    end
    local action = ""
    local actionParametar = ShareToDynamic.t_actionParameter
    action = "&action=" .. actionParametar.action .. "&action_url=" .. actionParametar.action_url .. "&action_title=" .. actionParametar.action_title
    local url = ""
    if self.curPicCount > 0 then
      url = ns_version.proxy_url .. "/miniw/posting?act=add_posting" .. action .. "&content=" .. content .. "&seq=" .. seq .. "&" .. http_getS2Act("posting")
    else
      url = ns_version.proxy_url .. "/miniw/posting?act=add_posting" .. action .. "&content=" .. content .. "&" .. http_getS2Act("posting")
    end
    url = url .. "&" .. http_getRealNameMobileSum(content)
    url = DynamicFrameUrlAddToken(url)
    print("PushDynamic url", url)
    print(url)
    ShowNoTransparentLoadLoop()
    ns_http.func.rpc(url, callback, nil, nil, true)
  end,
  PullDyanmicList = function(self, nPullType)
    local needPull = true
    local curLastCT = 0
    self.selectPullType = nPullType
    if nPullType == 2 then
      print("\230\139\137\229\143\150\230\136\145\231\154\132\229\138\168\230\128\129\229\136\151\232\161\168:")
      self.DataList = self.MyDataList
      needPull = self.needPullMyList
      curLastCT = self.curMyListCT
    elseif nPullType == 3 then
      print("\230\139\137\229\143\150\230\156\128\232\191\145\229\155\158\229\164\141\229\136\151\232\161\168:")
      self.DataList = self.LatestList
      needPull = self.needPullLatest
      curLastCT = self.curLatestCT
    else
      print("\230\139\137\229\143\150\230\156\139\229\143\139\229\156\136:")
      self.DataList = self.CircleList
      needPull = self.needPull
      curLastCT = self.curFriendCircleCT
    end
    print("needPull:", needPull)
    print("curLastCT:", curLastCT)
    if needPull and curLastCT ~= -1 then
      if ns_version and ns_version.proxy_url then
        print("ns_version.proxy_url = " .. ns_version.proxy_url)
      else
        ShowGameTips(GetS(21849))
        return
      end
      
      local function callback(ret)
        print("callback:")
        print(ret)
        if ret and ret.ret == 0 then
          print("\232\142\183\229\143\150\229\138\168\230\128\129\229\136\151\232\161\168\230\136\144\229\138\159", nPullType)
          local isOver = false
          if ret.data and ret.data.list and #ret.data.list < 19 then
            isOver = true
          end
          if nPullType == 2 then
            self.bIsMyPageDirty = true
            self.needPullMyList = false
            self.bIsMainPageDirty = true
            self.curMyListCT = ret.data.ct or 0
            if isOver then
              self.curMyListCT = -1
            end
            if curLastCT == 0 then
              print("\231\172\172\228\184\128\230\172\161\230\139\137\229\143\150:")
              self.MyDataList = ret.data
            end
          elseif nPullType == 3 then
            self.bIsLatestPageDirty = true
            self.needPullLatest = false
            self.curLatestCT = ret.data.ct or 0
            if isOver then
              self.curLatestCT = -1
            end
            print("self.curLatestCT = " .. self.curLatestCT)
            if curLastCT == 0 then
              print("\231\172\172\228\184\128\230\172\161\230\139\137\229\143\150:")
              self.LatestList = ret.data
            end
          else
            self.bIsMainPageDirty = true
            self.needPull = false
            self.curFriendCircleCT = ret.data.ct or 0
            if isOver then
              self.curFriendCircleCT = -1
            end
            print("self.curFriendCircleCT = " .. self.curFriendCircleCT)
            if curLastCT == 0 then
              print("\231\172\172\228\184\128\230\172\161\230\139\137\229\143\150:")
              self.CircleList = ret.data
            end
          end
          if curLastCT == ret.data.ct and 0 < curLastCT then
            print("rePullDynamic, return;")
            return
          end
          if 0 < curLastCT then
            print("\228\184\141\230\152\175\231\172\172\228\184\128\230\172\161\230\139\137\229\143\150:")
            if ret.data and ret.data.list then
              local num = 0
              self.DataList.list = self.DataList.list or {}
              for i = 1, #ret.data.list do
                num = num + 1
                table.insert(self.DataList.list, ret.data.list[i])
              end
            end
            if ret.data and ret.data.role_info_list then
              self.DataList.role_info_list = self.DataList.role_info_list or {}
              for k, v in pairs(ret.data.role_info_list) do
                if k and v then
                  self.DataList.role_info_list[k] = v
                end
              end
            end
          end
        else
          print("\232\142\183\229\143\150\229\138\168\230\128\129\229\136\151\232\161\168\229\164\177\232\180\165")
        end
        if nPullType == 2 then
          if t_exhibition:isLookSelf() then
            self:UpdateMyPage()
          else
            self:UpdateMainPage()
          end
        elseif nPullType == 3 then
          self:UpdateLatelyPage()
        else
          self:UpdateMainPage()
        end
        ShowLoadLoopFrame(false)
      end
      
      local op_uin = self.uin
      print("op_uin = " .. op_uin)
      if 0 < op_uin then
        local act = "get_posting_list"
        if t_exhibition:isLookSelf() then
          if nPullType == 2 then
            act = "get_posting_list"
          elseif nPullType == 3 then
            act = "get_reps_list"
          else
            act = "get_friend_posting"
          end
        else
          act = "get_posting_list"
        end
        local url = ""
        url = ns_version.proxy_url .. "/miniw/posting?act=" .. act .. "&op_uin=" .. op_uin .. "&" .. http_getS2Act("posting") .. getFriendRelationReqStr(op_uin)
        if 0 < curLastCT then
          url = url .. "&ct=" .. curLastCT
        end
        print(url)
        ShowLoadLoopFrame(true, "file:playercenter_new -- func:PullDyanmicList")
        ns_http.func.rpc(url, callback, nil, nil, true)
      end
    end
    if nPullType == 2 then
      if t_exhibition:isLookSelf() then
        self:UpdateMyPage()
      else
        self:UpdateMainPage()
      end
    elseif nPullType == 3 then
      self:UpdateLatelyPage()
    else
      self:UpdateMainPage()
    end
    ShowLoadLoopFrame(false)
  end,
  AddLink = function(self)
    print("AddLink:")
    getglobal("DynamicLinkEditFrame"):Hide()
    self.curLink = getglobal("DynamicLinkEditFrameLinkEdit"):GetText()
    self.curLinkTitle = getglobal("DynamicLinkEditFrameTitleEdit"):GetText()
    local url_ = self.curLink
    if url_ == "" then
      print("url_=", url)
      ShowGameTips(GetS(21846))
      getglobal("DynamicPublishFrameDynamicLink"):Hide()
      return
    end
    if self.curLinkTitle == "" or self.curLinkTitle == nil then
      ShowGameTips(GetS(21846))
      getglobal("DynamicPublishFrameDynamicLink"):Hide()
      return
    end
    local dynamic_linkText_ = GetS(21848) .. url_
    print("dynamic_linkText_=", dynamic_linkText_)
    local isAction = tonumber(url_)
    if isAction then
      ShareToDynamic:SetActionParameter(url_)
    else
      ShareToDynamic:SetActionParameter(99, url_, self.curLinkTitle)
    end
    getglobal("DynamicPublishFrameDynamicLinkCurLink"):SetText(dynamic_linkText_)
    getglobal("DynamicPublishFrameDynamicLink"):Show()
    ShowGameTips(GetS(21847))
  end,
  AddPicture = function(self)
    print("AddPicture:")
    if self.curPicCount >= 3 then
      print("\230\156\128\229\164\154\228\188\1603\229\188\160\229\155\190\231\137\135")
      return
    end
    local emptySeat = 1
    for i = 1, 3 do
      if self.curPicSeatUsed[i] then
      else
        emptySeat = i
        break
      end
    end
    print("emptySeat = ", emptySeat)
    local index = emptySeat
    local filename = "dynamic_upload_tmp" .. index .. ".png"
    
    function ns_playercenter.upload_pic_callback()
      print("AddPicture:Successful:")
      local file = g_photo_root .. filename
      if gFunc_isStdioFileExist(file) then
        print("file ok:")
        print(file)
        self.curPicCount = self.curPicCount + 1
        self.curPicSeatUsed[emptySeat] = true
        local picUI = "DynamicPublishFrameDynamicPic" .. index
        local delUI = "DynamicPublishFrameDynamicPic" .. index .. "Del"
        getglobal(picUI):Show()
        getglobal(delUI):Show()
        getglobal(picUI):ReleaseTexture(file)
        getglobal(picUI):SetTexture(file)
      else
        print("file error:")
      end
    end
    
    local crop = true
    if ns_version and check_apiid_ver_conditions(ns_version.posting_link, false) then
      crop = false
    end
    g_picType = GetClientInfo():showImagePicker(g_photo_root .. filename, 1, crop)
    if g_picType ~= 0 then
      if g_picType == 2 then
        filename = string.sub(filename, 0, string.len(filename) - 4)
        filename = filename .. ".gif"
      end
    else
      Log("showImagePicker = false")
      ns_playercenter.upload_pic_callback = nil
    end
  end,
  DeletePic = function(self, id)
    print("DeletePic:id = ", id)
    self.curPicSeatUsed[id] = false
    self.curPicCount = self.curPicCount - 1
    local picUI = "DynamicPublishFrameDynamicPic" .. id
    local delUI = "DynamicPublishFrameDynamicPic" .. id .. "Del"
    getglobal(picUI):Hide()
    getglobal(delUI):Hide()
  end,
  UploadPicture = function(self, picIndex)
    print("UploadPicture:")
    local filenameIndex = 1
    local seatUsedCount = 0
    for i = 1, 3 do
      if self.curPicSeatUsed[i] then
        seatUsedCount = seatUsedCount + 1
        if picIndex == seatUsedCount then
          filenameIndex = i
          break
        end
      end
    end
    print("picIndex = ", picIndex, "filenameIndex = ", filenameIndex)
    
    local function callback_pos(ret_)
      print("callback_pos:", ret_)
      if ret_ and string.sub(ret_, 1, 3) == "ok:" then
        local upload_url_ = string.sub(ret_, 4)
        upload_url_ = string_trim(upload_url_)
        print("[" .. upload_url_ .. "]")
        
        local function callback_up(ret, token_)
          print("callback_up:")
          print(ret)
          print(token_)
          if ret == 200 then
            print("successful:200:")
            if token_ and string.sub(token_, 1, 3) == "ok:" then
              print("ok:")
              local sub_token_ = string.sub(token_, 4)
              sub_token_ = string_trim(sub_token_)
              Log("[" .. sub_token_ .. "]")
              local file_path_ = g_photo_root .. "dynamic_upload_tmp" .. filenameIndex
              local ext = "png"
              if g_picType == 2 then
                file_path_ = file_path_ .. ".gif"
                ext = "gif"
              else
                file_path_ = file_path_ .. ".png"
              end
              
              local function callback_add(ret_)
                print("callback_add:", ret_)
                if ret_ and ret_.ret == 0 then
                  self.UploadedPicCount = self.UploadedPicCount + 1
                  print("self.UploadedPicCount = " .. self.UploadedPicCount)
                  if self.UploadedPicCount >= self.curPicCount then
                    print("all picture Upload Successful:")
                    self:PushDynamic()
                  end
                elseif ret_ == nil or ret_.ret ~= 0 then
                  ShowGameTips(GetS(146))
                  ShowLoadLoopFrame(false)
                end
              end
              
              local md5 = gFunc_getBigFileMd5(file_path_)
              print("file_path_ = " .. file_path_)
              print("md5 = " .. md5)
              local url = ns_version.proxy_url .. "/miniw/posting?act=add_posting_pic" .. "&seq=" .. picIndex .. "&md5=" .. md5 .. "&ext=" .. ext .. "&" .. sub_token_ .. "&" .. http_getS2Act("posting")
              ShowLoadLoopFrame(true, "file:playercenter_new -- func:UploadPicture 1")
              ns_http.func.rpc(url, callback_add, nil, nil, true)
            end
          elseif ret == nil or ret < 0 then
            ShowGameTips(GetS(146))
            ShowLoadLoopFrame(false)
          end
        end
        
        local filename = g_photo_root .. "dynamic_upload_tmp" .. filenameIndex
        if g_picType == 2 then
          filename = filename .. ".gif"
        else
          filename = filename .. ".png"
        end
        print("filename = " .. filename)
        ShowLoadLoopFrame(true, "file:playercenter_new -- func:UploadPicture 2")
        ns_http.func.upload_md5_file(filename, upload_url_, callback_up)
      else
        Log("PlayerCenterFrame_uploadHeadPre_cb = false")
        if ret_ == nil or ret_ < 0 then
          ShowGameTips(GetS(146))
          ShowLoadLoopFrame(false)
        end
      end
    end
    
    ns_http.func.upload_md5_file_pre(callback_pos)
  end,
  UploadCommentCount = function(self, num)
    self.DataList.list[self.curDynamicIndex].comment_count = self.DataList.list[self.curDynamicIndex].comment_count or 0
    self.DataList.list[self.curDynamicIndex].comment_count = num
    if t_exhibition:isLookSelf() then
      local Curlist = self.CircleList
      local Otherlist = self.MyDataList
      if self.curPullType == 2 then
        Curlist = self.MyDataList
        Otherlist = self.CircleList
      elseif self.curPullType == 3 then
        if Curlist and Curlist.list then
          for i, v in pairs(Curlist.list) do
            if v.pid == self.DataList.list[self.curDynamicIndex].pid then
              Curlist.list[i].comment_count = num
              break
            end
          end
        end
        if Otherlist and Otherlist.list then
          for i, v in pairs(Otherlist.list) do
            if v.pid == self.DataList.list[self.curDynamicIndex].pid then
              Otherlist.list[i].comment_count = num
              break
            end
          end
        end
        return
      end
      Curlist.list[self.curDynamicIndex].comment_count = num
      if Otherlist and Otherlist.list then
        for i, v in pairs(Otherlist.list) do
          if v.pid == self.DataList.list[self.curDynamicIndex].pid then
            Otherlist.list[i].comment_count = num
            break
          end
        end
      end
    end
  end,
  UploadLastComments = function(self, list)
    if self.curPullType ~= 3 then
      self.DataList.list[self.curDynamicIndex].last_comments = self.DataList.list[self.curDynamicIndex].last_comments or {}
      self.DataList.list[self.curDynamicIndex].last_comments = list
    end
    if t_exhibition:isLookSelf() then
      local Curlist = self.CircleList
      local Otherlist = self.MyDataList
      if self.curPullType == 2 then
        Curlist = self.MyDataList
        Otherlist = self.CircleList
      elseif self.curPullType == 3 then
        if Curlist and Curlist.list then
          for i, v in pairs(Curlist.list) do
            if v.pid == self.DataList.list[self.curDynamicIndex].pid then
              Curlist.list[i].last_comments = list
              break
            end
          end
        end
        if Otherlist and Otherlist.list then
          for i, v in pairs(Otherlist.list) do
            if v.pid == self.DataList.list[self.curDynamicIndex].pid then
              Otherlist.list[i].last_comments = list
              break
            end
          end
        end
        return
      end
      Curlist.list[self.curDynamicIndex].last_comments = list
      if Otherlist and Otherlist.list then
        for i, v in pairs(Otherlist.list) do
          if v.pid == self.DataList.list[self.curDynamicIndex].pid then
            Otherlist.list[i].last_comments = list
            break
          end
        end
      end
    end
  end,
  AddComment = function(self)
    print("AddComment:")
    local content = getglobal("FriendDynamicFrameEditTextEdit"):GetText() or ""
    if CheckFilterString(content) then
      return
    end
    if self.DataList and self.DataList.list and self.DataList.list[self.curDynamicIndex] then
      local black_stat = self.DataList.list[self.curDynamicIndex].black_stat
      if black_stat == 1 or black_stat == 2 then
        ShowGameTipsWithoutFilter(GetS(10574))
        return
      end
    end
    if content == nil or content == "" then
      ShowGameTips(GetS(20562))
      return
    end
    print("content = " .. content)
    local op_uin = 0
    if self.curReplyIndex == 0 then
      print("111:")
    else
      print("222:")
      local commentData = self.curCommentList
      if commentData and commentData.list and commentData.list[self.curReplyIndex] then
        list_node = commentData.list[self.curReplyIndex]
        print(list_node.uin)
        local RoleInfo = commentData.role_info_list[tostring(list_node.uin)]
        op_uin = list_node.uin
      end
    end
    print("content = " .. content)
    content = gFunc_urlEscape(content)
    local pid = self.DataList.list[self.curDynamicIndex].pid
    local _pid_uin, _time = self:ParseUinByPid(pid)
    local ctime = os.time()
    local url = ""
    if 0 < op_uin then
      url = ns_version.proxy_url .. "/miniw/posting?act=add_comment" .. "&content=" .. content .. "&pid=" .. pid .. "&op_uin=" .. op_uin .. "&" .. http_getS2Act("posting")
    else
      url = ns_version.proxy_url .. "/miniw/posting?act=add_comment" .. "&content=" .. content .. "&pid=" .. pid .. "&" .. http_getS2Act("posting")
    end
    
    local function callback(ret)
      print("AddComment callback:", ret)
      ShowLoadLoopFrame(false)
      if ret then
        if ret.ret == 0 then
          getglobal("FriendDynamicFrameEdit"):Hide()
          print("\232\175\132\232\174\186\230\136\144\229\138\159", ret.ret)
          if IsOverseasVer() or isAbroadEvn() then
            ShowGameTips(GetS(20667), 3)
          else
            ShowGameTips(GetS(20665), 3)
          end
          self.bNeedSetCommentBottom = true
          self.curLastCommentCT = 0
          self.curCommentList = {}
          self:AddMyComment(pid, ctime, _time, _pid_uin, content)
          self:PullComment()
          self.bIsMainPageDirty = true
          self.bIsMyPageDirty = true
          self.bIsLatestPageDirty = true
          self.needPull = true
          self.needPullMyList = true
          self.needPullLatest = true
          getglobal("FriendDynamicFrameEditTextEdit"):Clear()
          print("AddComment callback222:", self.curPullType, self.DataList)
          if self.curPullType and 3 ~= self.curPullType then
            if self.DataList and self.DataList.list and self.DataList.list[self.curDynamicIndex] then
              local pid = self.DataList.list[self.curDynamicIndex].pid
              local _pid_uin, _time = self:ParseUinByPid(pid)
              self.DataList.list[self.curDynamicIndex].last_comments = self.DataList.list[self.curDynamicIndex].last_comments or {}
              table.insert(self.DataList.list[self.curDynamicIndex].last_comments, 1, {
                uin = GetMyUin(),
                time = os.time(),
                pid_ct = os.time(),
                pid_uin = _pid_uin,
                content = unescape(content),
                op_uin = op_uin
              })
              local commentCount = self.DataList.list[self.curDynamicIndex].comment_count and self.DataList.list[self.curDynamicIndex].comment_count + 1 or 1
              self:UploadCommentCount(commentCount)
            end
            if self.DataList then
              self.DataList.role_info_list = self.DataList.role_info_list or {}
              if not self.DataList.role_info_list[GetMyUin()] then
                print("Comment Successful Then Add RoleInfo:")
                print(self.DataList.role_info_list)
                self.DataList.role_info_list[GetMyUin()] = {
                  head_id = GetHeadIconIndex(),
                  uin = GetMyUin(),
                  NickName = AccountManager:getNickName()
                }
              end
            end
          end
        elseif ret.ret == 2 then
          ShowGameTips("\232\175\132\232\174\186\233\135\141\229\164\141")
        elseif ret.ret == 5 then
          local NickName = getglobal("FriendDynamicFrameInfoName"):GetText() or ""
          ShowGameTips(GetS(21839, NickName))
          return
        elseif ret.ret == 9 then
          ShowGameTips(GetS(121), 3)
        elseif ret.ret == 21 then
          ShowGameTips(GetS(22037), 3)
        elseif ret.ret == 20 then
          ShowGameTipsWithoutFilter(GetS(100218), 3)
        elseif ret.ret == 22 then
          ShowGameTipsWithoutFilter(GetS(10643), 3)
        elseif ret.msg then
          if string.find(ret.msg, "only_self") or string.find(ret.msg, "only_friend") or string.find(ret.msg, "only_follow") then
            ShowGameTips(GetS(20586), 3)
          else
            ShowGameTips(GetS(20563) .. "(" .. ret.msg .. ")")
          end
        else
          ShowGameTips(GetS(21840))
        end
      else
        ShowGameTips(GetS(20563))
      end
    end
    
    url = url .. "&" .. http_getRealNameMobileSum(content)
    url = url .. getFriendRelationReqStr(_pid_uin)
    print("------------------->>>>", url)
    ShowLoadLoopFrame(true, "file:playercenter_new -- func:AddComment")
    ns_http.func.rpc(url, callback, nil, nil, true)
  end,
  DeleteComment = function(self, index, type)
    local pid, op_uin, op_create_time = self:GetReportCommentInfo(index)
    local o_pid = pid
    
    local function callback(ret)
      if ret then
        if ret.ret and ret.ret >= 0 then
          self:UploadCommentCount(ret.ret)
          self:UploadLastComments(ret.last_comments)
          self.bIsMainPageDirty = true
          self.bIsMyPageDirty = true
          self.bIsLatestPageDirty = true
          self.needPullLatest = true
          self.curLatestCT = 0
          self.curLastCommentCT = 0
          self.curCommentList = {}
          self:DeleteMyComment(o_pid, op_create_time)
          self:PullComment()
          ShowGameTips(GetS(21833))
        else
          ShowLoadLoopFrame(false)
          ShowGameTips(GetS(773))
        end
      end
    end
    
    local url = ""
    if type == 0 then
      pid = pid .. "_" .. op_uin .. "_" .. op_create_time
      url = ns_version.proxy_url .. "/miniw/posting?act=delete_single_comment" .. "&pid=" .. pid .. "&" .. http_getS2Act("posting")
    else
      pid = pid .. "_" .. op_uin
      url = ns_version.proxy_url .. "/miniw/posting?act=delete_player_comment" .. "&pid=" .. pid .. "&" .. http_getS2Act("posting")
    end
    url = DynamicFrameUrlAddToken(url)
    print("delete_single_comment url", url)
    ShowLoadLoopFrame(true, "file:playercenter_new -- func:DeleteComment")
    ns_http.func.rpc(url, callback, nil, nil, true)
  end,
  OpenCommentEditFrame = function(self, index)
    print("OpenCommentEditFrame:")
    print("index = ", index)
    if self.DataList and self.DataList.list and self.DataList.list[self.curDynamicIndex] then
      local black_stat = self.DataList.list[self.curDynamicIndex].black_stat
      if black_stat == 1 or black_stat == 2 then
        ShowGameTipsWithoutFilter(GetS(10574))
        return
      end
    end
    self.curReplyIndex = index or 0
    local defaultText = getglobal("FriendDynamicFrameEditEditDefaultTxt")
    local ui_edittext = getglobal("FriendDynamicFrameEditTextEdit")
    defaultText:Hide()
    ui_edittext:Clear()
    local wangText = getglobal("FriendDynamicFrameEditEditWarnTxt")
    wangText:Show()
    wangText:SetAnchorOffset(0, 5)
    if index and 0 < index then
      local commentData = self.curCommentList
      if commentData and commentData.list and commentData.list[self.curReplyIndex] then
        list_node = commentData.list[self.curReplyIndex]
        print(list_node.uin)
        if list_node.uin == GetMyUin() then
          print("\228\184\141\232\166\129\232\135\170\229\183\177\229\155\158\229\164\141\232\135\170\229\183\177:")
          return
        end
      end
      local op_RoleInfo = self:GetRoleInfoByUin(commentData.role_info_list, list_node.uin)
      if op_RoleInfo then
        local NickName = op_RoleInfo and op_RoleInfo.NickName or ""
        local defaultContent = GetS(20609) .. NickName .. ":"
        defaultText:Show()
        defaultText:SetText(defaultContent)
        wangText:SetAnchorOffset(0, 35)
      end
    end
    if self.curDynamicDetail and self.curDynamicDetail.posting and self.curDynamicDetail.posting.auth_rep and self.curDynamicDetail.posting.auth_rep == 3 then
      print("\228\189\156\232\128\133\229\133\179\233\151\173\228\186\134\232\175\132\232\174\186:")
      ShowGameTips(GetS(20585), 3)
      return
    end
    getglobal("FriendDynamicFrameEdit"):Show()
  end,
  PullDynamicDetail = function(self, index, nPullType)
    print("PullDynamicDetail")
    if nPullType == 2 then
      print("222")
      self.DataList = self.MyDataList
    elseif nPullType == 3 then
      print("333")
      self.DataList = self.LatestList
    else
      print("111")
      self.DataList = self.CircleList
    end
    self.curPullType = nPullType or 1
    self.curDynamicIndex = index
    self.curDynamicDetail = {}
    getglobal("FriendDynamicFrameReplyBox"):resetOffsetPos()
    print("PullDynamicDetail, index = " .. index)
    
    local function callback(ret)
      print("callback:")
      if ret and ret.ret == 0 then
        print("\232\142\183\229\143\150\229\138\168\230\128\129\232\175\166\230\131\133\230\136\144\229\138\159")
        print(ret)
        self.curDynamicDetail = ret.data
        self.curLastCommentCT = 0
        self.curCommentList = {}
        self:PullComment()
      else
        ShowGameTips(GetS(20564))
      end
    end
    
    if self.DataList and self.DataList.list and self.DataList.list[self.curDynamicIndex] then
      local pid = self.DataList.list[self.curDynamicIndex].pid
      local url = ns_version.proxy_url .. "/miniw/posting?act=get_posting" .. "&pid=" .. pid .. "&" .. http_getS2Act("posting")
      print(url)
      ns_http.func.rpc(url, callback, nil, nil, true)
      return pid
    end
  end,
  PullComment = function(self)
    print("PullComment:")
    if self.curLastCommentCT and self.curLastCommentCT == -1 then
      ShowGameTips(GetS(770), 3)
      return
    end
    if not self.DataList or not self.DataList.list then
      print("playercenter_new PullComment DataList list is null")
      return
    end
    local pid = self.DataList.list[self.curDynamicIndex].pid
    
    local function callback(ret)
      print("callback:")
      ShowLoadLoopFrame(false)
      if ret and ret.ret == 0 then
        print("\232\142\183\229\143\150\232\175\132\232\174\186\230\136\144\229\138\159")
        print(ret)
        print("**************************************")
        if ret.data and ret.data.list then
          local num = 0
          self.curCommentList.list = self.curCommentList.list or {}
          for i = 1, #ret.data.list do
            num = num + 1
            table.insert(self.curCommentList.list, ret.data.list[i])
            self.curLastCommentCT = ret.data.list[i].last_time or 0
            print("self.curLastCommentCT, ", self.curLastCommentCT)
          end
          if num < 20 then
            self.curLastCommentCT = -1
          end
        end
        if ret.data and ret.data.role_info_list then
          self.curCommentList.role_info_list = self.curCommentList.role_info_list or {}
          for k, v in pairs(ret.data.role_info_list) do
            if k and v then
              self.curCommentList.role_info_list[k] = v
            end
          end
        end
        if self.myCommentList[GetMyUin()] then
          local mclist = self.myCommentList[GetMyUin()]
          self.curCommentList.role_info_list = self.curCommentList.role_info_list or {}
          for i = 1, #mclist do
            if mclist[i].pid_ and mclist[i].pid_ == pid then
              local ccl = self.curCommentList.list
              local isInsert = true
              for j = 1, #ccl do
                if ccl[j].uin == GetMyUin() and ccl[j].last_time == mclist[i].last_time and ns_http.func.url_decode(ccl[j].content) == mclist[i].content then
                  isInsert = false
                end
              end
              if isInsert then
                table.insert(self.curCommentList.list, mclist[i])
                self.curCommentList.role_info_list[mclist[i].uin] = {
                  NickName = AccountManager:getNickName(),
                  uin = mclist[i].uin,
                  head_id = GetHeadIconIndex()
                }
              end
            end
          end
        end
        print(self.curCommentList)
      else
      end
      self:UpdateDetailPage()
    end
    
    local url = ns_version.proxy_url .. "/miniw/posting?act=get_comment" .. "&pid=" .. pid .. "&" .. http_getS2Act("posting")
    if self.curLastCommentCT and self.curLastCommentCT > 0 then
      local ct = self.curLastCommentCT
      url = ns_version.proxy_url .. "/miniw/posting?act=get_comment" .. "&pid=" .. pid .. "&ct=" .. ct .. "&" .. http_getS2Act("posting")
    else
    end
    print(url)
    ShowLoadLoopFrame(true, "file:playercenter_new -- func:PullComment")
    ns_http.func.rpc(url, callback, nil, nil, true)
  end,
  PrizeDynamic = function(self, index, bIsCai, cellUI)
    print("PrizeDynamic: index = " .. index)
    if self.DataList.list and next(self.DataList.list) then
    else
      print("error: self.DataList.list = nil")
      return
    end
    local list_node = self.DataList.list[index]
    local pid = list_node.pid
    
    local function callback(ret)
      print("callback:")
      print(ret)
      ShowLoadLoopFrame(false)
      if ret and ret.ret == 0 then
        print("\231\130\185\232\181\158\230\136\144\229\138\159:")
        if bIsCai then
          list_node.cai_count = list_node.cai_count or 0
          list_node.cai_count = list_node.cai_count + 1
        else
          list_node.prize_count = list_node.prize_count or 0
          list_node.prize_count = list_node.prize_count + 1
          NewBattlePassEventOnTrigger("prize")
          MAReportTask(EnumMATaskParam.LikePost)
        end
        self:SetPriseState(pid, bIsCai)
        self:SetCommentNum(list_node, cellUI)
      else
        print("\231\130\185\232\181\158/\232\184\169\229\164\177\232\180\165")
      end
    end
    
    if not self:IsPrised(pid, bIsCai) then
      print("\229\143\175\228\187\165\231\130\185\232\181\158")
      ShowLoadLoopFrame(true, "file:playercenter_new -- func:PrizeDynamic")
      local url = ""
      if bIsCai then
        url = ns_version.proxy_url .. "/miniw/posting?act=prize_posting" .. "&pid=" .. pid .. "&cai=" .. 1 .. "&" .. http_getS2Act("posting")
      else
        url = ns_version.proxy_url .. "/miniw/posting?act=prize_posting" .. "&pid=" .. pid .. "&" .. http_getS2Act("posting")
      end
      print(url)
      ns_http.func.rpc(url, callback, nil, nil, true)
    else
      print("\228\184\141\232\131\189\233\135\141\229\164\141\231\130\185\232\181\158")
    end
  end,
  UpdateMainPage = function(self)
    if t_exhibition:isLookSelf() then
      print("self:")
      self.DataList = self.CircleList
    else
      print("other:")
      self.DataList = self.MyDataList
    end
    getglobal("DynamicHandleFrameEmptyFrame"):Hide()
    local num = 0
    if self.bIsMainPageDirty then
      self.bIsMainPageDirty = false
      self:IninCellList("ExhibitionInfoPage2CommentSliderCell")
      local list = {}
      if self.DataList and self.DataList.list then
        list = self.DataList.list
      end
      local role_info_list = self.DataList.role_info_list
      local y = 5
      local height = 340
      if list and next(list) then
        num = #list
      end
      print("num=", num)
      print(role_info_list)
      print("................................")
      print(list)
      for i = 1, 999 do
        local cellUI = "ExhibitionInfoPage2CommentSliderCell" .. i
        local dateY = 25
        if not HasUIFrame(cellUI) then
          break
        end
        local cell = getglobal(cellUI)
        local contentUI = cellUI .. "Content"
        if i <= num and list[i] and list[i].pid then
          print("\230\156\139\229\143\139\229\156\136: i = ", i)
          if list[i].auth_see and list[i].auth_see == 3 then
            cell:Hide()
          else
            cell:Show()
            cell:SetPoint("top", "ExhibitionInfoPage2CommentSliderPlane", "top", 0, y)
            local op_uin, time = self:ParseUinByPid(list[i].pid)
            local RoleInfo = self:GetRoleInfoByUin(role_info_list, op_uin)
            local content = unescape(list[i].content)
            local black_stat = list[i].black_stat or nil
            local ui_content = getglobal(cellUI .. "Content")
            local ui_date = getglobal(cellUI .. "Date")
            local ui_reportPic = getglobal(cellUI .. "ReportPic")
            local ui_reportTitle = getglobal(cellUI .. "ReportTitle")
            local ui_officialBkg = getglobal(cellUI .. "OfficialBkg")
            local ui_official = getglobal(cellUI .. "Official")
            local uin = tonumber(op_uin)
            if self.WhiteList[uin] == 1 then
              ui_officialBkg:Show()
              ui_official:Show()
            else
              ui_officialBkg:Hide()
              ui_official:Hide()
            end
            self:SetRoleInfo(RoleInfo, cellUI)
            self:SetCommentNum(list[i], cellUI)
            self:SetCommentBtnState(cellUI .. "CommentBtn", list[i].auth_rep)
            if black_stat == nil or black_stat ~= 1 then
              self:SetContent(content, time, cellUI)
              self:Set3Pic(list[i].pic_list, cellUI)
              ui_reportPic:Hide()
              ui_reportTitle:Hide()
            elseif black_stat == 1 then
              ui_reportPic:Show()
              ui_reportTitle:Show()
              ui_reportTitle:SetText(GetS(20309))
              ui_officialBkg:Show()
              ui_official:Show()
              if AccountManager:getUin() == tonumber(op_uin) then
                ui_reportPic:SetPoint("top", cell:GetName(), "top", 297, 11)
                self:SetContent(content, time, cellUI)
                self:Set3Pic(list[i].pic_list, cellUI)
              else
                ui_reportPic:SetPoint("top", cell:GetName(), "top", 0, 30)
                self:SetContent("", time, cellUI)
                self:Set3Pic(nil, cellUI)
              end
            end
            local last_comments = {}
            if list[i].last_comments then
              for k, v in pairs(list[i].last_comments) do
                local black_stat = v.black_stat or nil
                if black_stat == nil or black_stat ~= 1 then
                  table.insert(last_comments, v)
                end
              end
            end
            self:Set2LastComment(last_comments, cellUI, true)
            local jumpText = getglobal(cellUI .. "JumpText")
            local infoPic = getglobal(cellUI .. "Pic")
            jumpText:Hide()
            local posting = list[i]
            if posting and posting.action and "" ~= posting.action then
              jumpText:Show()
              cell:SetHeight(cell:GetHeight() + 20)
              infoPic:SetPoint("topleft", contentUI, "bottomleft", 0, 45)
              dateY = dateY + 20
              if posting.action == 99 then
                local title = posting.action_title or "LINK"
                jumpText:SetText("#L#c0A7FEF" .. title)
              else
                jumpText:SetText("#L#c0A7FEF" .. GetS(4756))
              end
            else
              infoPic:SetPoint("topleft", contentUI, "bottomleft", 0, 25)
            end
            if infoPic:IsShown() then
              dateY = dateY + 128
            end
            ui_date:SetPoint("topleft", ui_content:GetName(), "bottomleft", 0, dateY)
            height = cell:GetHeight() + 10
            y = y + height
          end
        else
          cell:Hide()
        end
      end
      y = 502 < y and y or 502
      getglobal("ExhibitionInfoPage2CommentSliderPlane"):SetHeight(y)
      ExhibitionInfoPage2CommentSlider_SetGotoTopBtnState()
    end
    if not (self.DataList and self.DataList.list) or 0 == #self.DataList.list then
      print("UpdateMainPage_NoList:")
      getglobal("DynamicHandleFrameEmptyFrame"):Show()
      getglobal("DynamicHandleFrameEmptyFrameTip"):SetText(GetS(20589))
    end
  end,
  UpdateDetailPage = function(self)
    print("UpdateDetailPage:")
    local detailData = self.curDynamicDetail
    print(detailData)
    local cellUI = "FriendDynamicFrameInfo"
    local ui_Info = getglobal(cellUI)
    local ui_EmptyBkg = getglobal("FriendDynamicFrameEmptyBkg")
    local ui_EmptyTips = getglobal("FriendDynamicFrameEmptyTips")
    ui_Info:Hide()
    ui_EmptyBkg:Show()
    ui_EmptyTips:Show()
    getglobal("FriendDynamicFrameReplyBox"):Hide()
    if self.DataList and self.DataList.list and self.DataList.list[self.curDynamicIndex] then
      local list_node = self.DataList.list[self.curDynamicIndex]
      local role_info_list = self.DataList.role_info_list
      local op_uin, time = self:ParseUinByPid(list_node.pid)
      local RoleInfo = self:GetRoleInfoByUin(role_info_list, op_uin)
      local content = unescape(detailData.posting.content)
      list_node.comment_count = list_node.comment_count or detailData.posting.comment_count
      local black_stat = list_node.black_stat or nil
      local ui_reportPic = getglobal(cellUI .. "ReportPic")
      local ui_reportTitle = getglobal(cellUI .. "ReportTitle")
      local btn_reportBtn = getglobal(cellUI .. "ReportBtn")
      ui_Info:SetClientID(self.curDynamicIndex)
      if black_stat == nil or black_stat ~= 1 then
        self:SetContent(content, time, cellUI)
        self:Set3Pic_DetailPage(detailData.posting.pic_list)
        ui_reportPic:Hide()
        ui_reportTitle:Hide()
        if AccountManager:getUin() == tonumber(op_uin) then
          btn_reportBtn:Hide()
        else
          btn_reportBtn:Show()
        end
      elseif black_stat == 1 then
        btn_reportBtn:Hide()
        ui_reportPic:Show()
        ui_reportTitle:Show()
        ui_reportTitle:SetText(GetS(20309))
        if AccountManager:getUin() == tonumber(op_uin) then
          ui_reportPic:SetPoint("top", getglobal(cellUI):GetName(), "top", 462, 5)
          self:SetContent(content, time, cellUI)
          self:Set3Pic_DetailPage(detailData.posting.pic_list)
        else
          ui_reportPic:SetPoint("top", getglobal(cellUI):GetName(), "top", 0, 30)
          self:SetContent("", time, cellUI)
          self:Set3Pic_DetailPage(_)
        end
      end
      self:SetRoleInfo(RoleInfo, cellUI)
      self:SetCommentNum(list_node, cellUI)
      self:SetCommentBtnState(cellUI .. "CommentBtn", list_node.auth_rep)
      self:UpdateCommentList()
      local jumpBtn = getglobal("FriendDynamicFrameJumpBtn")
      jumpBtn:Hide()
      print("detailData.posting.action = ", detailData.posting.action)
      local contentUI = getglobal("FriendDynamicFrameInfoContent")
      local jumpText = getglobal("FriendDynamicFrameInfoJumpText")
      local infoPic = getglobal("FriendDynamicFrameInfoPic")
      local row = math.ceil(CalculateStringWidth(content) / 2 / math.floor(37.27272727272727))
      jumpText:Hide()
      if detailData.posting and detailData.posting.action and "" ~= detailData.posting.action then
        print("detailData.posting.action:")
        jumpText:Show()
        infoPic:SetPoint("bottomleft", "FriendDynamicFrameInfo", "bottomleft", 0, -13)
        if row <= 1 then
          contentUI:SetHeight(20)
          jumpText:SetPoint("topleft", "FriendDynamicFrameInfoContent", "bottomleft", 0, 7)
          infoPic:SetPoint("bottomleft", "FriendDynamicFrameInfo", "bottomleft", 0, -30)
        else
          contentUI:SetHeight(40)
          jumpText:SetPoint("topleft", "FriendDynamicFrameInfoContent", "bottomleft", 0, 18)
          infoPic:SetPoint("bottomleft", "FriendDynamicFrameInfo", "bottomleft", 0, -2)
        end
        if detailData.posting.action == 99 then
          local title = detailData.posting.action_title or "LINK"
          jumpText:SetText("#L#c0A7FEF" .. title)
        else
          jumpText:SetText("#L#c0A7FEF" .. GetS(4756))
        end
      else
        infoPic:SetPoint("bottomleft", "FriendDynamicFrameInfo", "bottomleft", 0, -42)
      end
      ui_Info:Show()
      ui_EmptyBkg:Hide()
      ui_EmptyTips:Hide()
    else
      ui_Info:Hide()
      ui_EmptyBkg:Show()
      ui_EmptyTips:Show()
    end
  end,
  UpdateCommentList = function(self)
    print("UpdateCommentList:")
    local y = 36
    local commentData = self.curCommentList
    local ui_replyBox = getglobal("FriendDynamicFrameReplyBox")
    local ui_replyEmptyBkg = getglobal("FriendDynamicFrameReplyBoxEmptyBkg")
    local ui_replyEmptyTips = getglobal("FriendDynamicFrameReplyBoxEmptyTips")
    local ui_replyPlane = getglobal("FriendDynamicFrameReplyBoxPlane")
    ui_replyBox:Show()
    ui_replyEmptyBkg:Hide()
    ui_replyEmptyTips:Hide()
    ui_replyPlane:Show()
    for i = 1, 200 do
      local itemUI = "FriendDynamicFrameReplyBoxItem" .. i
      if not HasUIFrame(itemUI) then
        break
      end
      local item = getglobal(itemUI)
      item:Hide()
      if commentData and commentData.list and i <= #commentData.list then
        item:Show()
        y = y + item:GetHeight()
        list_node = commentData.list[i]
        print("commentData.role_info_list: i = ", i)
        print(commentData.role_info_list)
        print(list_node)
        print(list_node.uin)
        local RoleInfo = self:GetRoleInfoByUin(commentData.role_info_list, list_node.uin)
        local op_RoleInfo = list_node.op_uin and list_node.op_uin > 0 and self:GetRoleInfoByUin(commentData.role_info_list, list_node.op_uin) or nil
        local content = unescape(list_node.content)
        local time = list_node.last_time
        local op_NickName = ""
        print("list_node.content = " .. list_node.content)
        print("comment_content = " .. content)
        if op_RoleInfo then
          op_NickName = op_RoleInfo.NickName
        end
        if op_NickName and op_NickName ~= "" then
          content = GetS(20566) .. op_NickName .. ": " .. content
        end
        local black_stat = list_node.black_stat or nil
        local ui_reportPic = getglobal(itemUI .. "ReportPic")
        local ui_reportTitle = getglobal(itemUI .. "ReportTitle")
        if black_stat == nil or black_stat ~= 1 then
          self:SetContent(content, time, itemUI, true)
          ui_reportPic:Hide()
          ui_reportTitle:Hide()
        elseif black_stat == 1 then
          ui_reportPic:Show()
          ui_reportTitle:Show()
          ui_reportTitle:SetText(GetS(20309))
          if AccountManager:getUin() == tonumber(list_node.uin) then
            ui_reportPic:SetPoint("center", item:GetName(), "center", 475, 0)
            self:SetContent(content, time, itemUI, true)
          else
            ui_reportPic:SetPoint("center", item:GetName(), "center", -17, 0)
            self:SetContent("", time, itemUI, true)
          end
        end
        self:SetRoleInfo(RoleInfo, itemUI)
      end
    end
    local boxH = getglobal("FriendDynamicFrameReplyBox"):GetHeight()
    y = y < boxH and boxH or y
    print("y = " .. y)
    getglobal("FriendDynamicFrameReplyBoxPlane"):SetHeight(y)
    if not (commentData and commentData.list) or #commentData.list <= 0 then
      ui_replyEmptyBkg:Show()
      ui_replyEmptyTips:Show()
      ui_replyPlane:Hide()
      return
    end
  end,
  UpdateMyPage = function(self)
    print("UpdateMyPage:")
    getglobal("DynamicHandleFrameEmptyFrame"):Hide()
    if self.bIsMyPageDirty then
      self.bIsMyPageDirty = false
      self.DataList = self.MyDataList
      self:IninCellList("MyDynamicBoxCell")
      if self.DataList.list then
        print("UpdateMyPage: ok:")
        local list = self.DataList.list
        local role_info_list = self.DataList.role_info_list
        local num = #list
        local y = 5
        local height = 166
        local firstUI = "MyDynamicBox"
        local planeUI = firstUI .. "Plane"
        print(role_info_list)
        print("***************")
        print(list)
        for i = 1, 200 do
          local cellUI = firstUI .. "Cell" .. i
          if not HasUIFrame(cellUI) then
            break
          end
          local cell = getglobal(cellUI)
          local contentUI = cellUI .. "Content"
          if i <= num and list[i] and list[i].pid then
            cell:Show()
            cell:SetPoint("top", planeUI, "top", 0, y)
            local op_uin, time = self:ParseUinByPid(list[i].pid)
            local RoleInfo = self:GetRoleInfoByUin(role_info_list, op_uin)
            local content = unescape(list[i].content)
            local state = list[i].stat or 0
            self:SetRoleInfo(RoleInfo, cellUI)
            self:SetContent(content, time, cellUI)
            self:SetCommentNum(list[i], cellUI)
            self:SetState(list[i], cellUI)
            self:Set3Pic_MyPage(list[i].pic_list, cellUI)
            self:Set2LastComment(list[i].last_comments, cellUI, true)
            local jumpText = getglobal(cellUI .. "JumpText")
            local infoPic = getglobal(cellUI .. "Pic")
            jumpText:Hide()
            local posting = list[i]
            if posting and posting.action and "" ~= posting.action then
              jumpText:Show()
              cell:SetHeight(cell:GetHeight() + 20)
              infoPic:SetPoint("topleft", contentUI, "bottomleft", 0, 45)
              if posting.action == 99 then
                local title = posting.action_title or "\232\182\133\233\147\190\230\142\165"
                jumpText:SetText("#L#c0A7FEF" .. title)
              else
                jumpText:SetText("#L#c0A7FEF" .. GetS(4756))
              end
            else
              infoPic:SetPoint("topleft", contentUI, "bottomleft", 0, 25)
            end
            if list[i].stat and list[i].stat == 4 then
              cell:Hide()
            else
              height = cell:GetHeight() + 10
              y = y + height
            end
          else
            cell:Hide()
          end
        end
        local realHeight = getglobal(firstUI):GetRealHeight2()
        y = y > realHeight and y or realHeight
        getglobal(planeUI):SetHeight(y)
      end
    end
    if not (self.DataList and self.DataList.list) or 0 == #self.DataList.list then
      print("UpdateMainPage_NoList:")
      getglobal("DynamicHandleFrameEmptyFrame"):Show()
      getglobal("DynamicHandleFrameEmptyFrameTip"):SetText(GetS(20589))
    end
  end,
  UpdateLatelyPage = function(self)
    print("UpdateLatelyPage:")
    getglobal("DynamicHandleFrameEmptyFrame"):Hide()
    if self.bIsLatestPageDirty then
      self.bIsLatestPageDirty = false
      self.DataList = self.LatestList
      self:IninCellList("LatestDynamicBoxCell")
      if self.DataList.list then
        print("UpdateLatelyPage: ok:")
        local list = self.DataList.list
        local role_info_list = self.DataList.role_info_list
        local num = #list
        local y = 5
        local height = 166
        local firstUI = "LatestDynamicBox"
        local planeUI = firstUI .. "Plane"
        print(self.DataList)
        for i = 1, 200 do
          local cellUI = firstUI .. "Cell" .. i
          if not HasUIFrame(cellUI) then
            break
          end
          local cell = getglobal(cellUI)
          local contentUI = cellUI .. "Content"
          local comment = getglobal(cellUI .. "Comment1")
          if i <= num and list[i] and (list[i].black_stat and list[i].black_stat ~= 1 and list[i].black_stat ~= 2 or not list[i].black_stat) then
            cell:Show()
            cell:SetPoint("top", planeUI, "top", 0, y)
            local op_uin = list[i].uin
            local time = list[i].time
            local RoleInfo = self:GetRoleInfoByUin(role_info_list, op_uin)
            local content = unescape(list[i].pid_content)
            local commentTxt = unescape(list[i].content)
            self:SetRoleInfo(RoleInfo, cellUI)
            self:SetContent(content, time, cellUI)
            print("latelyComment1:", commentTxt)
            local index = getglobal(cellUI):GetClientID()
            if not self:IsUinInWhiteList(list, index) then
              local text = self:SensitiveWordsShieldTxtOrPic(nil, commentTxt)
              if text ~= "" then
                commentTxt = text
              end
            end
            commentTxt = DefMgr:filterString(commentTxt)
            comment:SetText(commentTxt, 61, 69, 70)
            local scale = UIFrameMgr:GetScreenScaleY()
            local firstLineHeight = comment:GetLineHeight(1) / scale
            if firstLineHeight < 35 then
              comment:SetHeight(22)
              comment:SetPoint("topleft", cellUI .. "Name", "bottomleft", 5, 15)
            else
              comment:SetHeight(40)
              comment:SetPoint("topleft", cellUI .. "Name", "bottomleft", 5, 15)
            end
            list[i].pid = list[i].pid_uin .. "_" .. list[i].pid_ct
            height = cell:GetHeight() + 10
            y = y + height
          else
            cell:Hide()
          end
        end
        y = 502 < y and y or 502
        getglobal(planeUI):SetHeight(y)
      end
    end
    if not (self.DataList and self.DataList.list) or 0 == #self.DataList.list then
      print("UpdateMainPage_NoList:")
      getglobal("DynamicHandleFrameEmptyFrame"):Show()
      getglobal("DynamicHandleFrameEmptyFrameTip"):SetText(GetS(20589))
    end
  end,
  IninCellList = function(self, firstUI)
    print("IninCellList: firstUI = ", firstUI)
    for i = 1, 200 do
      local cellUI = firstUI .. i
      if not HasUIFrame(cellUI) then
        break
      end
      local cell = getglobal(cellUI)
      cell:Hide()
    end
  end,
  GetRoleInfoByUin = function(self, role_info_list, uin)
    print("GetRoleInfoByUin:")
    if role_info_list and next(role_info_list) then
      for k, v in pairs(role_info_list) do
        if k and tonumber(uin) == tonumber(k) then
          print("find role_info:")
          print(v)
          return v
        end
      end
    end
    return nil
  end,
  SetRoleInfo = function(self, RoleInfo, cellUI)
    print("SetRoleInfo:")
    if RoleInfo then
      print(RoleInfo)
      if AccountManager:getUin() == RoleInfo.uin or type(RoleInfo.uin) == "string" and AccountManager:getUin() == tonumber(RoleInfo.uin) then
        HeadCtrl:CurrentHeadIcon(cellUI .. "HeadIcon")
        HeadFrameCtrl:CurrentHeadFrame(cellUI .. "HeadNormal")
        HeadFrameCtrl:CurrentHeadFrame(cellUI .. "HeadPushedBG")
      else
        if RoleInfo.HasAvatar and RoleInfo.HasAvatar >= 1 then
          HeadCtrl:SetPlayerHeadByUin(cellUI .. "HeadIcon", RoleInfo.uin, RoleInfo.head_id, nil, RoleInfo.HasAvatar)
        else
          HeadCtrl:SetPlayerHead(cellUI .. "HeadIcon", 2, RoleInfo.head_id)
        end
        if RoleInfo.head_frame_id then
          HeadFrameCtrl:SetPlayerheadFrame(cellUI .. "Head", tonumber(RoleInfo.head_frame_id))
        end
      end
      if RoleInfo.NickName then
        local name = getglobal(cellUI .. "Name")
        local str = RoleInfo.NickName
        if not IsIgnoreReplace(str, {CheckMiniAccountNick = true}) then
          str = ReplaceFilterString(str)
        end
        name:SetText(str)
        local country = getglobal(cellUI .. "CountryFlag")
        if country then
          AreaFlagMgr:RefreshCountryFlag(RoleInfo.uin, country)
          AreaFlagMgr:AdapterFlagPosition(str, name, country, -4)
        end
      end
    end
  end,
  Set2LastComment = function(self, last_comments, cellUI, bIsRichText)
    print("Set2LastComment:")
    local role_info_list = self.DataList.role_info_list
    print(role_info_list)
    for i = 1, 2 do
      local commentUI = cellUI .. "Comment" .. i
      if not HasUIFrame(commentUI) then
        break
      end
      local comment = getglobal(commentUI)
      comment:Hide()
      if last_comments and i <= #last_comments then
        local RoleInfo = self:GetRoleInfoByUin(role_info_list, last_comments[i].uin)
        local op_RoleInfo = last_comments[i].op_uin and self:GetRoleInfoByUin(role_info_list, last_comments[i].op_uin) or nil
        local NickName = RoleInfo and RoleInfo.NickName or ""
        local op_NickName = op_RoleInfo and op_RoleInfo.NickName or ""
        local content = ns_http.func.url_decode(last_comments[i].content)
        if not self:IsUinInWhiteList(last_comments, i) then
          local text = self:SensitiveWordsShieldTxtOrPic(nil, content)
          if text ~= "" then
            content = text
          end
        end
        local txt = "#c4d9bad" .. NickName .. "\239\188\154" .. "#c819688" .. content
        comment:Show()
        if bIsRichText then
          comment:SetText(txt, 159, 124, 82)
        else
          comment:SetText(txt)
        end
        if i == 1 then
          local scale = UIFrameMgr:GetScreenScaleY()
          local firstLineHeight = comment:GetLineHeight(1) / scale
          print("scale = ", scale)
          print("firstLineHeight = ", firstLineHeight)
          if firstLineHeight < 35 then
            comment:SetHeight(18)
            comment:SetPoint("topleft", cellUI .. "Comment", "topleft", 98, 15)
          else
            comment:SetHeight(40)
            comment:SetPoint("topleft", cellUI .. "Comment", "topleft", 98, 5)
          end
        end
      end
    end
    local num = 0
    local primaryH = 137
    local commentH = 10
    local commentFrame = getglobal(cellUI .. "Comment")
    if last_comments and next(last_comments) then
      num = #last_comments
    end
    primaryH = getglobal(cellUI):GetHeight()
    commentFrame:Hide()
    if num == 0 then
      commentH = 1
      commentFrame:SetHeight(1)
    elseif num == 1 then
      commentH = 45
      commentFrame:SetHeight(45)
      commentFrame:Show()
    else
      commentH = 85
      commentFrame:SetHeight(85)
      commentFrame:Show()
    end
    local cellHeight = primaryH + commentH
    local cell = getglobal(cellUI)
    cell:SetHeight(cellHeight)
  end,
  IsUinInWhiteList = function(self, list, index)
    local curList = list or {}
    if curList ~= {} and curList[index] and curList[index].pid then
      local uin = tonumber(string.sub(curList[index].pid, 1, string.find(curList[index].pid, "_") - 1))
      if uin and self.SensitiveWordWhiteList[uin] then
        return true
      end
    elseif curList ~= {} and curList[index] and curList[index].uin and self.SensitiveWordWhiteList[curList[index].uin] then
      return true
    end
    return false
  end,
  SensitiveWordsShieldTxtOrPic = function(self, picUI, text)
    local promptText = GetS(10545)
    if picUI then
      local pic = getglobal(picUI)
      local picBtn = getglobal(picUI .. "Btn")
      local content = pic:GetParentFrame():GetParentFrame():GetName() .. "Content"
      if HasUIFrame(content) then
        local curList = self.DataList.list or {}
        local index = getglobal(pic:GetParentFrame():GetParentFrame():GetName()):GetClientID()
        local ContentText = getglobal(content):GetText()
        if not self:IsUinInWhiteList(curList, index) and (string.find(ContentText, promptText) ~= nil or FilterMgr.GetFilterScore(ContentText)) then
          pic:SetTexture(self.SensitiveWordShieldingPicPath)
          picBtn:SetClientString(self.SensitiveWordShieldingPicPath)
          pic:Show()
          picBtn:Show()
          showPicNoStretch(picUI)
          return false
        end
      end
      return true
    elseif text then
      if string.find(text, promptText) ~= nil or FilterMgr.GetFilterScore(text) then
        text = promptText
      end
      return text
    end
    return ""
  end,
  SetContent = function(self, content, time, cellUI, bIsRichText)
    print("SetContent:")
    print(content)
    print(time)
    local curList = self.DataList.list or {}
    if string.find(cellUI, "FriendDynamicFrameReplyBox") then
      curList = self.curCommentList.list or {}
    end
    local index = getglobal(cellUI):GetClientID()
    if not self:IsUinInWhiteList(curList, index) then
      local text = self:SensitiveWordsShieldTxtOrPic(nil, content)
      if text ~= "" then
        content = text
      end
    end
    local contentObj = getglobal(cellUI .. "Content")
    local timeObj = getglobal(cellUI .. "Date")
    if bIsRichText then
      contentObj:SetText("***", 61, 69, 70)
      if content then
        content = DefMgr:filterString(content)
        contentObj:SetText(content, 61, 69, 70)
      end
    else
      contentObj:SetText("***")
      if content then
        content = DefMgr:filterString(content)
        contentObj:SetText(content)
      end
    end
    local nowTime = os.time()
    if time then
      if nowTime - time < 86400 then
        local minute = math.ceil((nowTime - time) / 60)
        if minute <= 0 then
          minute = 1
        end
        if minute < 60 then
          timeObj:SetText(minute .. GetS(20587))
        else
          local hour = math.ceil((nowTime - time) / 3600)
          if hour <= 0 then
            hour = 1
          end
          timeObj:SetText(hour .. GetS(20588))
        end
      else
        timeObj:SetText(os.date("%Y-%m-%d", time))
      end
    else
      timeObj:SetText(os.date("%Y-%m-%d", time))
    end
    timeObj:SetPoint("BOTTOMLEFT", cellUI .. "Comment", "TOPLEFT", 98, -15)
  end,
  SetCommentNum = function(self, list_node, cellUI)
    print("SetCommentNum:")
    print(list_node)
    local commentNum = list_node.comment_count or 0
    local priseNum = list_node.prize_count or 0
    local negativeNum = list_node.cai_count or 0
    local comment = getglobal(cellUI .. "CommentBtnFont")
    local prise = getglobal(cellUI .. "PraiseBtnFont")
    local negative = getglobal(cellUI .. "NegativeBtnFont")
    comment:SetText("(" .. commentNum .. ")")
    prise:SetText("(" .. priseNum .. ")")
    negative:SetText("(" .. negativeNum .. ")")
    local pid = list_node.pid
    local priseIcon = getglobal(cellUI .. "PraiseBtnIcon")
    local caiIcon = getglobal(cellUI .. "NegativeBtnIcon")
    if self:IsPrised(pid) then
      priseIcon:SetTextureHuiresXml("ui/mobile/texture2/playercenter.xml")
      priseIcon:SetTexUV("icon_thumb_h")
    else
      priseIcon:SetTextureHuiresXml("ui/mobile/texture2/playercenter.xml")
      priseIcon:SetTexUV("icon_thumb_big")
    end
    getglobal(cellUI .. "CommentBtn"):SetPoint("BOTTOMLEFT", cellUI .. "Date", "BOTTOMLEFT", 516, 0)
    getglobal(cellUI .. "PraiseBtn"):SetPoint("TOPLEFT", cellUI .. "CommentBtn", "TOPLEFT", 150, 0)
  end,
  Set3Pic = function(self, pic_list, cellUI)
    print("Set3Pic:")
    local cell = getglobal(cellUI)
    local picFrame = getglobal(cellUI .. "Pic")
    local hasPicH = 270
    local notHasPicH = 137
    if pic_list then
      cell:SetHeight(hasPicH)
      picFrame:Show()
      for i = 1, 3 do
        local picUI = cellUI .. "Pic" .. i
        if not HasUIFrame(picUI) then
          break
        end
        print("picUI = " .. picUI)
        local pic = getglobal(picUI)
        local picBtn = getglobal(picUI .. "Btn")
        pic:Hide()
        picBtn:Hide()
        picBtn:SetClientString("")
        if i <= #pic_list and self:SensitiveWordsShieldTxtOrPic(picUI) then
          local function no_stretch(ret)
            print("Set3Pic:callback:", ret)
            
            local picUI = ret
            if picUI then
              local pic = getglobal(picUI)
              local picBtn = getglobal(picUI .. "Btn")
              pic:Show()
              picBtn:Show()
              local filename = picBtn:GetClientString()
              pic:SetTexture(filename)
              showPicNoStretch(picUI)
            end
          end
          
          local url = pic_list[i].url
          local filename = g_photo_root .. getHttpUrlLastPart(url)
          picBtn:SetClientString(filename .. "_")
          print("url = " .. url)
          print("filename = " .. filename)
          ns_http.func.downloadPng(url, filename .. "_", nil, picUI, no_stretch)
        end
      end
    else
      print("dont have pic:")
      cell:SetHeight(notHasPicH)
      picFrame:Hide()
    end
  end,
  Set3Pic_DetailPage = function(self, pic_list)
    print("Set3Pic_DetailPage:")
    local cellUI = "FriendDynamicFrameInfo"
    local cell = getglobal(cellUI)
    local picFrame = getglobal(cellUI .. "Pic")
    local box = getglobal("FriendDynamicFrameReplyBox")
    if pic_list then
      cell:SetHeight(276)
      picFrame:Show()
      box:SetHeight(365)
      for i = 1, 3 do
        local picUI = cellUI .. "Pic" .. i
        if not HasUIFrame(picUI) then
          break
        end
        print("picUI = " .. picUI)
        local pic = getglobal(picUI)
        local picBtn = getglobal(picUI .. "Btn")
        pic:Hide()
        picBtn:Hide()
        picBtn:SetClientString("")
        if i <= #pic_list and self:SensitiveWordsShieldTxtOrPic(picUI) then
          local function no_stretch(ret)
            print("Set3Pic_DetailPage:callback:", ret)
            
            local picUI = ret
            if picUI then
              local pic = getglobal(picUI)
              local picBtn = getglobal(picUI .. "Btn")
              pic:Show()
              picBtn:Show()
              local filename = picBtn:GetClientString()
              pic:SetTexture(filename)
              showPicNoStretch(picUI)
            end
          end
          
          local url = pic_list[i].url
          local filename = g_photo_root .. getHttpUrlLastPart(url)
          picBtn:SetClientString(filename .. "_")
          print("url = " .. url)
          print("filename = " .. filename)
          ns_http.func.downloadPng(url, filename .. "_", nil, picUI, no_stretch)
        end
      end
    else
      print("dont have pic:")
      cell:SetHeight(160)
      box:SetHeight(488)
      picFrame:Hide()
    end
  end,
  Set3Pic_MyPage = function(self, pic_list, cellUI)
    print("Set3Pic_MyPage:", cellUI)
    local cell = getglobal(cellUI)
    local picFrame = getglobal(cellUI .. "Pic")
    if pic_list then
      cell:SetHeight(270)
      picFrame:Show()
      for i = 1, 3 do
        local picUI = cellUI .. "Pic" .. i
        if not HasUIFrame(picUI) then
          break
        end
        print("picUI = " .. picUI)
        local pic = getglobal(picUI)
        local picBtn = getglobal(picUI .. "Btn")
        pic:Hide()
        picBtn:Hide()
        picBtn:SetClientString("")
        if i <= #pic_list and self:SensitiveWordsShieldTxtOrPic(picUI) then
          local function no_stretch(ret)
            print("Set3Pic_MyPage:callback:", ret)
            
            local picUI = ret
            if picUI then
              local pic = getglobal(picUI)
              local picBtn = getglobal(picUI .. "Btn")
              pic:Show()
              picBtn:Show()
              local filename = picBtn:GetClientString()
              pic:SetTexture(filename)
              showPicNoStretch(picUI)
            end
          end
          
          local url = pic_list[i].url
          local filename = g_photo_root .. getHttpUrlLastPart(url)
          local length = string.len(filename)
          if string.find(filename, "_") == length then
            filename = string.sub(filename, 1, length - 1)
          end
          picBtn:SetClientString(filename .. "_")
          print("url = " .. url)
          print("filename = " .. filename)
          ns_http.func.downloadPng(url, filename .. "_", nil, picUI, no_stretch)
        end
      end
    else
      print("dont have pic:")
      cell:SetHeight(137)
      picFrame:Hide()
    end
  end,
  SetOfficialDes = function(self, RoleInfo, cellUI, pid)
    local official = getglobal(cellUI .. "Official")
    local bkg = getglobal(cellUI .. "OfficialBkg")
    local uin = ""
    local x = 1
    if pid then
      local pos = string.find(pid, "_")
      if 0 < pos then
        uin = string.sub(pid, 0, pos - 1)
      end
    end
    if RoleInfo.uin == 1000 or uin == 1000 then
      official:Show()
      bkg:Show()
    else
      official:Hide()
      bkg:Hide()
    end
  end,
  SetSourceDes = function(self, RoleInfo, cellUI, from_type)
    local source_id = RoleInfo and RoleInfo.relation or 0
    print("SetSourceDes: source_id = ", source_id)
    local source = getglobal(cellUI .. "Source")
    local bkg = getglobal(cellUI .. "SourceBkg")
    if RoleInfo and RoleInfo.uin == GetMyUin() then
      source_id = 0
    end
    if t_exhibition:isLookSelf() then
      bkg:Hide()
      source:Hide()
      if 0 < source_id then
        if 16 <= source_id then
          source:SetText(GetS(20551))
        else
          source:SetText(GetS(20550))
        end
      else
        bkg:Hide()
        source:Hide()
      end
      if from_type and from_type == "web" then
        bkg:Show()
        source:Show()
        source:SetText(GetS(21561))
      end
    else
      bkg:Hide()
      source:Hide()
    end
  end,
  ParseUinByPid = function(self, pid)
    print("ParseUinByPid:")
    print("pid = ", pid)
    local uin = ""
    local time = ""
    if pid then
      local pos = string.find(pid, "_")
      if 0 < pos then
        uin = string.sub(pid, 0, pos - 1)
        time = string.sub(pid, pos + 1)
      end
    end
    print("uin = " .. uin)
    print("time = " .. time)
    return uin, time
  end,
  m_PriseLib = {},
  LoadPriseLib = function(self)
    print("LoadPriseLib:")
    if self.m_PriseLib and next(self.m_PriseLib) then
    else
      local k = "zoneprise"
      self.m_PriseLib = getkv(k, k) or {}
      if type(self.m_PriseLib) ~= "table" then
        print("LoadPriseLib:\230\149\176\230\141\174\232\162\171\229\134\153\229\157\143\228\186\134:")
        self.m_PriseLib = {}
        self:SavePriseLib()
        return
      end
      for k, v in pairs(self.m_PriseLib) do
        if k and v then
          if nil == v.last_time then
            print("not has last_time: k = " .. k)
            v.last_time = 0
          end
          if os.time() - v.last_time > 604800 then
            k = nil
          end
        end
      end
    end
    print(LoadPriseLib)
  end,
  SavePriseLib = function(self)
    print("SavePriseLib:")
    local k = "zoneprise"
    setkv(k, self.m_PriseLib, k)
  end,
  SetPriseState = function(self, pid, bIsCai)
    print("SetPriseState:")
    self:LoadPriseLib()
    if not self:IsPrised(pid, bIsCai) then
      print("set state:")
      if bIsCai then
        if self.m_PriseLib[pid] then
          self.m_PriseLib[pid].cai = true
        else
          self.m_PriseLib[pid] = {}
          self.m_PriseLib[pid].cai = true
        end
      elseif self.m_PriseLib[pid] then
        self.m_PriseLib[pid].zan = true
      else
        self.m_PriseLib[pid] = {}
        self.m_PriseLib[pid].zan = true
      end
      self.m_PriseLib[pid].last_time = os.time()
      self:SavePriseLib()
    end
  end,
  IsPrised = function(self, pid, bIsCai)
    print("IsPrised: pid = " .. pid)
    self:LoadPriseLib()
    if self.m_PriseLib and next(self.m_PriseLib) then
      if self.m_PriseLib[pid] then
        if bIsCai then
          return self.m_PriseLib[pid].cai
        else
          return self.m_PriseLib[pid].zan
        end
      else
        return false
      end
    else
      return false
    end
  end,
  DeleteDynamic = function(self, index)
    print("DeleteDynamic:")
    index = self.curDynamicIndex
    if 0 < index and self.MyDataList and self.MyDataList.list and self.MyDataList.list[index] then
      print("index = " .. index)
      
      local function callback_del(ret)
        print("callback_del:")
        print(ret)
        ShowLoadLoopFrame(false)
        if ret and ret.ret == 0 then
          print("\229\136\160\233\153\164\229\138\168\230\128\129\230\136\144\229\138\159")
          ShowGameTips(GetS(20583), 3)
          table.remove(self.MyDataList.list, index)
          self.bIsMyPageDirty = true
          self:UpdateMyPage()
          self.needPull = true
          self.curFriendCircleCT = 0
          self:PullDyanmicList(1)
        else
          ShowGameTips(GetS(20565))
        end
      end
      
      local pid = self.MyDataList.list[index].pid
      local url = ns_version.proxy_url .. "/miniw/posting?act=delete_posting" .. "&pid=" .. pid .. "&" .. http_getS2Act("posting")
      url = DynamicFrameUrlAddToken(url)
      print("DeleteDynamic", url)
      ShowLoadLoopFrame(true, "file:playercenter_new -- func:DeleteDynamic")
      ns_http.func.rpc(url, callback_del, nil, nil, true)
    end
  end,
  SetTopDynamic = function(self)
    print("SetTopDynamic:")
    local index = self.curDynamicIndex
    local bIsCancel = false
    print("index = ", index)
    if 0 < index and self.MyDataList and self.MyDataList.list and self.MyDataList.list[index] then
      local list_node = self.MyDataList.list[self.curDynamicIndex]
      local pid = list_node.pid
      
      local function callback_settop(ret)
        print("callback_settop:")
        ShowLoadLoopFrame(false)
        if ret and ret.ret == 0 then
          print("\231\189\174\233\161\182\229\184\150\229\173\144\230\136\144\229\138\159")
          local node = deep_copy_table(self.MyDataList.list[index])
          table.remove(self.MyDataList.list, index)
          table.insert(self.MyDataList.list, 1, node)
          self.MyDataList.top_pid = pid
          self.bIsMyPageDirty = true
          self.needPullMyList = true
          self.curMyListCT = 0
          self:PullDyanmicList(2)
          getglobal("MyDynamicBox"):resetOffsetPos()
          if bIsCancel then
            ShowGameTips(GetS(20578), 3)
          else
            ShowGameTips(GetS(20577), 3)
          end
        else
          print("\231\189\174\233\161\182\229\184\150\229\173\144\229\164\177\232\180\165")
        end
      end
      
      if list_node and list_node.auth_see == 3 then
        ShowGameTips(GetS(20584), 3)
        return
      else
        if self.MyDataList.top_pid and self.MyDataList.top_pid == pid then
          pid = 0
          bIsCancel = true
        end
        local url = ns_version.proxy_url .. "/miniw/posting?act=set_top" .. "&pid=" .. pid .. "&" .. http_getS2Act("posting")
        print(url)
        ShowLoadLoopFrame(true, "file:playercenter_new -- func:SetTopDynamic")
        ns_http.func.rpc(url, callback_settop, nil, nil, true)
      end
    end
  end,
  SetPostingAuth = function(self, bIsAll, ptype, pauth)
    print("SetPostingAuth:")
    print("ptype, pauth: ", ptype, pauth)
    local pid = 0
    local MyDataList = {}
    if bIsAll then
      pid = "acc"
    else
      local index = self.curDynamicIndex
      MyDataList = self.MyDataList.list[index]
      pid = MyDataList.pid
    end
    
    local function callback_auth(ret)
      print("callback_auth:")
      print(ret)
      ShowLoadLoopFrame(false)
      if ret and ret.ret == 0 then
        print("\232\174\190\231\189\174\230\157\131\233\153\144\230\136\144\229\138\159:")
        if bIsAll then
          if ptype == "see" then
            t_exhibition.auth_see = pauth
          elseif ptype == "rep" then
            t_exhibition.auth_rep = pauth
          end
          ZoneUpdateRepAndSeeUIState()
        else
          if ptype == "see" then
            MyDataList.auth_see = pauth
            if pauth == 3 then
              ShowGameTips(GetS(20581), 3)
            else
              ShowGameTips(GetS(20582), 3)
            end
          elseif ptype == "rep" then
            MyDataList.auth_rep = pauth
            if pauth == 3 then
              ShowGameTips(GetS(20579), 3)
            else
              ShowGameTips(GetS(20580), 3)
            end
          end
          self.bIsMyPageDirty = true
          self:UpdateMyPage()
        end
      else
      end
    end
    
    local url = ns_version.proxy_url .. "/miniw/posting?act=setPostingAuth" .. "&pid=" .. pid .. "&ptype=" .. ptype .. "&pauth=" .. pauth .. "&" .. http_getS2Act("posting")
    print(url)
    ShowLoadLoopFrame(true, "file:playercenter_new -- func:SetPostingAuth")
    ns_http.func.rpc(url, callback_auth, nil, nil, true)
  end,
  UpdatePostingAuth = function(self)
    print("UpdatePostingAuth:")
    local firstUI = "EditMenuFrameDialog"
    local topCommentTxt = getglobal(firstUI .. "Btn1Name")
    local closeCommentTxt = getglobal(firstUI .. "Btn2Name")
    local hideCommentTxt = getglobal(firstUI .. "Btn3Name")
    local index = self.curDynamicIndex
    topCommentTxt:SetText(GetS(20557))
    closeCommentTxt:SetText(GetS(20558))
    hideCommentTxt:SetText(GetS(20559))
    if 0 < index and self.MyDataList and self.MyDataList.list and self.MyDataList.list[index] then
      print("ok:")
      local list_node = self.MyDataList.list[index]
      if self.MyDataList.top_pid and self.MyDataList.top_pid == list_node.pid then
        topCommentTxt:SetText(GetS(20577))
      end
      print("list_node.auth_rep:", list_node.auth_rep)
      if list_node.auth_rep and list_node.auth_rep == 3 then
        closeCommentTxt:SetText(GetS(20568))
      end
      print("list_node.auth_see:", list_node.auth_see)
      if list_node.auth_see and list_node.auth_see == 3 then
        hideCommentTxt:SetText(GetS(20569))
      end
    end
  end,
  SetState = function(self, list_node, cellUI)
    print("SetState:")
    local state = list_node.stat
    local state_obj = getglobal(cellUI .. "State")
    state_obj:Show()
    if state == 0 then
      state_obj:SetText(GetS(20552))
    elseif state == 1 then
      state_obj:SetText("")
    elseif state == 2 then
      state_obj:SetText(GetS(20554))
    elseif state == 3 then
      state_obj:SetText(GetS(20555))
    elseif state == 4 then
      state_obj:SetText(GetS(20556))
    elseif state == 9 then
      state_obj:SetText(GetS(20552))
    elseif state == 10 then
      state_obj:SetText("")
    else
      state_obj:Hide()
    end
    print(self.MyDataList.top_pid)
    print(list_node.auth_see)
    local label = getglobal(cellUI .. "Label")
    local labelPic = getglobal(cellUI .. "LabelPic")
    local labelIcon = getglobal(cellUI .. "LabelIcon")
    label:Hide()
    if self.MyDataList.top_pid and self.MyDataList.top_pid == list_node.pid then
      print("\231\189\174\233\161\182:")
      label:Show()
      labelPic:SetTexUV("label_map_top")
      labelIcon:SetTexUV("icon_top")
    elseif list_node.auth_see and list_node.auth_see == 3 then
      print("\233\154\144\232\151\143:")
      label:Show()
      labelPic:SetTexUV("label_map_hide")
      labelIcon:SetTexUV("icon_hide_white")
    end
    self:SetCommentBtnState(cellUI .. "CommentBtn", list_node.auth_rep)
  end,
  SetCommentBtnState = function(self, commentBtnUI, auth_rep)
    print("SetCommentBtnState:")
    print("auth_ret=", auth_rep)
    local commentIcon = getglobal(commentBtnUI .. "Icon")
    local commentBtn = getglobal(commentBtnUI)
    if auth_rep and auth_rep == 3 then
      commentIcon:SetGray(true)
      commentBtn:Disable()
    else
      commentIcon:SetGray(false)
      commentBtn:Enable()
    end
  end,
  StoreRootData = function(self)
    print("StoreRootData:")
    getglobal("PlayerExhibitionCenter"):Hide()
    if m_ZoneStoreData.rootData.bIsRoot then
      print("store:ok:")
      if getglobal("FriendDynamicFrame"):IsShown() then
        self.curFrame = "FriendDynamicFrame"
      elseif getglobal("DynamicHandleFrame"):IsShown() then
        self.curFrame = "DynamicHandleFrame"
      else
        self.curFrame = "ZoneMainPage"
      end
      m_ZoneStoreData.rootData.bIsRoot = false
      m_ZoneStoreData.rootData.needPull = self.needPull
      m_ZoneStoreData.rootData.needPullMyList = self.needPullMyList
      m_ZoneStoreData.rootData.needPullLatest = self.needPullLatest
      m_ZoneStoreData.rootData.uin = self.uin
      m_ZoneStoreData.rootData.curDynamicIndex = self.curDynamicIndex
      m_ZoneStoreData.rootData.curCommentList = deep_copy_table(self.curCommentList)
      m_ZoneStoreData.rootData.curPicCount = 0
      m_ZoneStoreData.rootData.bIsPublishing = self.bIsPublishing
      m_ZoneStoreData.rootData.UploadedPicCount = self.UploadedPicCount
      m_ZoneStoreData.rootData.bIsMainPageDirty = true
      m_ZoneStoreData.rootData.bIsMyPageDirty = true
      m_ZoneStoreData.rootData.bIsLatestPageDirty = true
      m_ZoneStoreData.rootData.CircleList = deep_copy_table(self.CircleList)
      m_ZoneStoreData.rootData.MyDataList = deep_copy_table(self.MyDataList)
      m_ZoneStoreData.rootData.LatestList = deep_copy_table(self.LatestList)
      m_ZoneStoreData.rootData.DataList = deep_copy_table(self.DataList)
      m_ZoneStoreData.rootData.curPullType = self.curPullType or 1
      m_ZoneStoreData.rootData.curFrame = self.curFrame
    end
  end,
  ReStoreRootData = function(self)
    print("ReStoreRootData:")
    if m_ZoneStoreData.rootData.bIsRoot and m_ZoneStoreData.rootData.bNeedRestoreData then
      print("need restore:")
      m_ZoneStoreData.rootData.bNeedRestoreData = false
      self.needPull = m_ZoneStoreData.rootData.needPull
      self.needPullMyList = m_ZoneStoreData.rootData.needPullMyList
      self.needPullLatest = m_ZoneStoreData.rootData.needPullLatest
      self.uin = m_ZoneStoreData.rootData.uin
      self.curDynamicIndex = m_ZoneStoreData.rootData.curDynamicIndex
      self.curCommentList = deep_copy_table(m_ZoneStoreData.rootData.curCommentList)
      self.curPicCount = m_ZoneStoreData.rootData.curPicCount
      self.bIsPublishing = m_ZoneStoreData.rootData.bIsPublishing
      self.UploadedPicCount = m_ZoneStoreData.rootData.UploadedPicCount
      self.bIsMainPageDirty = m_ZoneStoreData.rootData.bIsMainPageDirty
      self.bIsMyPageDirty = m_ZoneStoreData.rootData.bIsMyPageDirty
      self.bIsLatestPageDirty = m_ZoneStoreData.rootData.bIsLatestPageDirty
      self.CircleList = deep_copy_table(m_ZoneStoreData.rootData.CircleList)
      self.MyDataList = deep_copy_table(m_ZoneStoreData.rootData.MyDataList)
      self.LatestList = deep_copy_table(m_ZoneStoreData.rootData.LatestList)
      self.DataList = deep_copy_table(m_ZoneStoreData.rootData.DataList)
      self.curPullType = m_ZoneStoreData.rootData.curPullType
      self.curFrame = m_ZoneStoreData.rootData.curFrame
      print("self.curFrame = ", self.curFrame)
      if string.find(self.curFrame, "FriendDynamicFrame") then
        print("111:")
        self:PullDynamicDetail(self.curDynamicIndex, self.curPullType)
        getglobal("FriendDynamicFrame"):Show()
      elseif string.find(self.curFrame, "DynamicHandleFrame") then
        print("222")
      end
    end
  end,
  ReStore2Root = function(self)
    print("ReStore2Root:")
    local bRet = false
    print(m_ZoneStoreData.rootData.bIsRoot)
    if m_ZoneStoreData.rootData.bIsClickCloseBtn and m_ZoneStoreData.rootData.bIsRoot == false then
      print("ReStore2Root:ok:")
      m_ZoneStoreData.rootData.bIsRoot = true
      m_ZoneStoreData.rootData.bIsClickCloseBtn = false
      if string.find(self.curFrame, "ZoneMainPage") then
        print("\228\184\187\233\161\181")
        m_ZoneStoreData.rootData.bNeedRestoreData = false
        OpenNewPlayerCenter(m_ZoneStoreData.rootData.uin)
      elseif string.find(self.curFrame, "FriendDynamicFrame") then
        print("\232\175\166\230\131\133\233\161\181")
        m_ZoneStoreData.rootData.bNeedRestoreData = true
        OpenNewPlayerCenter(m_ZoneStoreData.rootData.uin)
      elseif string.find(self.curFrame, "DynamicHandleFrame") then
        print("\230\136\145\231\154\132\229\138\168\230\128\129\233\161\181")
        m_ZoneStoreData.rootData.bNeedRestoreData = true
        OpenNewPlayerCenter(m_ZoneStoreData.rootData.uin)
      end
      ExhibitionLeftTabBtnTemplate_OnClick(t_ExhibitionCenter.define.tabDynamic)
      bRet = true
    end
    return bRet
  end,
  Step2FriendZone = function(self, nType, id)
    print("Step2FriendZone: nType = " .. nType)
    local DataList
    if nType == 1 then
      DataList = self.CircleList
      if DataList and DataList.list and DataList.list[id] then
        local op_uin, time = self:ParseUinByPid(DataList.list[id].pid)
        op_uin = tonumber(op_uin) or 0
        if self:CanJumpZone(op_uin) then
          self:StoreRootData()
          getglobal("DynamicHandleFrame"):Hide()
          OpenNewPlayerCenter(op_uin)
        end
      end
    elseif nType == 2 then
    else
      if nType == 3 then
        local op_uin = 0
        local commentData = self.curCommentList
        if commentData and commentData.list and commentData.list[id] then
          op_uin = commentData.list[id].uin or 0
          if self:CanJumpZone(op_uin) then
            self:StoreRootData()
            getglobal("FriendDynamicFrame"):Hide()
            if getglobal("DynamicHandleFrame"):IsShown() then
              getglobal("DynamicHandleFrame"):Hide()
            end
            if getglobal("DynamicPublishFrame"):IsShown() then
              getglobal("DynamicPublishFrame"):Hide()
            end
            OpenNewPlayerCenter(op_uin)
          end
        end
      else
      end
    end
  end,
  CanJumpZone = function(self, op_uin)
    print("CanJumpZone:")
    local bRet = true
    local my_uin = GetMyUin()
    if op_uin and 0 < op_uin and op_uin ~= self.uin and op_uin ~= my_uin then
      if m_ZoneStoreData.rootData.uin and m_ZoneStoreData.rootData.uin == op_uin then
        bRet = false
      end
    else
      bRet = false
    end
    print(bRet)
    return bRet
  end,
  GetPid = function(self, index)
    if self.DataList == nil or self.DataList.list == nil then
      return nil
    end
    local list_node
    if index and 0 < index then
      list_node = self.DataList.list[index]
    else
      list_node = self.DataList.list[self.curDynamicIndex]
    end
    if list_node == nil then
      return nil
    end
    local pid = list_node.pid
    return pid
  end,
  GetReportCommentInfo = function(self, index)
    print("\228\191\161\230\129\175\230\159\165\232\175\162")
    print(index)
    if index and 0 < index then
      local commentData = self.curCommentList
      if commentData and commentData.list and commentData.list[index] then
        local list_node = commentData.list[index]
        return list_node.pid_uin .. "_" .. list_node.pid_ct, list_node.uin, list_node.last_time, list_node, commentData.role_info_list
      end
    end
    return nil
  end,
  CheckReportCommentState = function(self, index)
    if index and 0 < index then
      local commentData = self.curCommentList
      if commentData and commentData.list and commentData.list[index] then
        local list_node = commentData.list[index]
        return list_node.black_stat
      end
    end
    return nil
  end,
  CheckDynamicState = function(self, index)
    if index and 0 < index then
      local list = self.DataList.list
      if list and list[index] then
        local black_stat = list[index].black_stat or nil
        return black_stat
      end
    end
    return nil
  end,
  AddMyComment = function(self, pid, ctime, _time, _pid_uin, content)
    if IsOverseasVer() or isAbroadEvn() then
      return
    end
    if not self.myCommentList[GetMyUin()] then
      self.myCommentList[GetMyUin()] = {}
    end
    table.insert(self.myCommentList[GetMyUin()], {
      pid_ = pid,
      uin = GetMyUin(),
      last_time = ctime,
      pid_ct = _time,
      pid_uin = tonumber(_pid_uin),
      content = unescape(content),
      op_uin = 0
    })
  end,
  DeleteMyComment = function(self, pid, last_time)
    if self.myCommentList[GetMyUin()] then
      local mclist = self.myCommentList[GetMyUin()]
      for i = 1, #mclist do
        if mclist[i].pid_ and mclist[i].pid_ == pid and mclist[i].pid_ct and mclist[i].last_time == last_time then
          table.remove(self.myCommentList[GetMyUin()], i)
          break
        end
      end
    end
  end
}

function ZoneDynamicInit(uin)
  print("ZoneDynamicInit:")
  m_ZoneDynamicMgrParam:Init(uin)
end

function ZoneDynamicTabOnClick()
  print("ZoneDynamicTabOnClick:")
  statisticsGameEvent(51100, "%d", 3)
  DynamicHandleTabBtnTemplate_OnClick(1)
  if t_exhibition:isLookSelf() and ZoneGetPostingRedTagState() then
    getglobal("ExhibitionInfoMorePostingRedTag"):Show()
  else
  end
end

function ZoneReStore2Root()
  print("ZoneReStore2Root:")
  local bRet = m_ZoneDynamicMgrParam:ReStore2Root()
  return bRet
end

function ZoneCloseBtnClick_SetReStoreState()
  print("ZoneCloseBtnClick_SetReStoreState:")
  m_ZoneStoreData.rootData.bIsClickCloseBtn = true
end

function DynamicPublishFrameCloseBtn_OnClick()
  getglobal("DynamicPublishFrameTextEdit"):SetText("")
  getglobal("DynamicPublishFrame"):Hide()
  t_share_data:ShowNextRewardDisplay()
end

function DynamicPublishFrameCommitBtn_OnClick()
  ShowNoTransparentLoadLoop()
  local content = getglobal("DynamicPublishFrameTextEdit"):GetText() or ""
  if CheckFilterString(content, false) or FilterMgr.GetFilterScore(content) then
    ShowGameTips(GetS(121), 3)
    HideNoTransparentLoadLoop()
    return
  end
  if content == nil or content == "" then
    ShowGameTips(GetS(20562))
    HideNoTransparentLoadLoop()
    return
  end
  if m_ZoneDynamicMgrParam.curPicCount and m_ZoneDynamicMgrParam.curPicCount > 0 then
    for i = 1, m_ZoneDynamicMgrParam.curPicCount do
      if ShareToDynamic.isShareDynamic and i == 1 then
        ShareToDynamic:UploadPicture(i)
      else
        m_ZoneDynamicMgrParam:UploadPicture(i)
      end
    end
  else
    m_ZoneDynamicMgrParam:PushDynamic()
  end
end

function DynamicPublishFrameCleanBtn_OnClick()
  m_ZoneDynamicMgrParam:InitPublishFrame()
  getglobal("DynamicPublishFrameTextEdit"):SetText("")
  getglobal("DynamicLinkEditFrameLinkEdit"):SetText("")
  getglobal("DynamicLinkEditFrameTitleEdit"):SetText("")
  getglobal("DynamicPublishFrameDynamicLink"):Hide()
end

function DynamicPublishFrame_OnShow()
  print("DynamicPublishFrame_OnShow:")
  getglobal("DynamicPublishFrameEditDefaultTxt"):Show()
  m_ZoneDynamicMgrParam:InitPublishFrame()
  if GetInst("MiniUIManager") then
    GetInst("MiniUIManager"):PushUIViewToHistory("ExhibitionRecomendFrame", {enableEscapeClose = true, onAccelKey_Escape = DynamicPublishFrameCloseBtn_OnClick}, true, true)
  end
end

function DynamicPublishFrame_OnHide()
  print("DynamicPublishFrame_OnHide:")
  ShareToDynamic:Reset()
  while ClientCurGame:isInGame() and ClientCurGame:isOperateUI() and getglobal("PlayerExhibitionCenter"):IsShown() == false do
    ClientCurGame:setOperateUI(false)
  end
  if ClientCurGame and ClientCurGame:isInGame() and GetShareScene() and string.find(GetShareScene(), "Battle", 1) then
    ClientCurGame:setOperateUI(true)
  end
end

function DynamicPublishFrame_OnUpdate()
end

function DynamicPublishFrameInsertPicBtn_OnClick()
  if IsProtectMode() then
    ShowGameTips(GetS(4842), 3)
    return
  end
  m_ZoneDynamicMgrParam:AddPicture()
end

function DynamicPublishFrameDynamicPicDel_OnClick(id)
  print("DynamicPublishFrameDynamicPicDel_OnClick,id=", id)
  m_ZoneDynamicMgrParam:DeletePic(id)
end

function DynamicPublishFrameInsertLinkBtn_OnClick()
  getglobal("DynamicLinkEditFrame"):Show()
  local link_ = m_ZoneDynamicMgrParam.curLink
  local linkTitle_ = m_ZoneDynamicMgrParam.curLinkTitle
  if link_ then
    getglobal("DynamicLinkEditFrameEditBkg"):Show()
    getglobal("DynamicLinkEditFrameLinkEdit"):SetText(link_)
    getglobal("DynamicLinkEditFrameEditDefaultTxt"):Hide()
  else
    DynamicLinkEditFrameLinkEdit_OnFocusLost()
  end
  if linkTitle_ then
    getglobal("DynamicLinkEditFrameLinkEdit"):Show()
    getglobal("DynamicLinkEditFrameTitleEdit"):SetText(linkTitle_)
    getglobal("DynamicLinkEditFrameEditDefaultTxt2"):Hide()
  else
    DynamicLinkEditFrameTitleEdit_OnFocusLost()
  end
end

function FriendDynamicFrameEditSendBtn_OnClick()
  if not FunctionLimitCtrl:IsNormalBtnClick(FunctionType.PL_HOMEPAGE_COMMENT) then
    return
  end
  if false == AccountSafetyCheck:FunCheck(AccountSafetyCheck.FunType.DYNAMIC_COMMENT, FriendDynamicFrameEditSendBtn_OnClick) then
    return
  end
  getglobal("FriendDynamicFrameEdit"):Hide()
  m_ZoneDynamicMgrParam:AddComment()
end

function FriendDynamicFrameEditTextEdit_OnEnterPressed()
  FriendDynamicFrameEditSendBtn_OnClick()
end

function FriendDynamicFrameEditTextEdit_OnTextSet()
  print("FriendDynamicFrameEditTextEdit_OnTextSet:")
  local defaultText = getglobal("FriendDynamicFrameEditEditDefaultTxt")
  if defaultText:IsShown() then
    defaultText:Hide()
  end
  local wangText = getglobal("FriendDynamicFrameEditEditWarnTxt")
  if wangText:IsShown() then
    wangText:Hide()
  end
end

function FriendDynamicTemplatePriseBtn_OnClick(nType)
  local index = this:GetParentFrame():GetClientID()
  local cellUI = this:GetParentFrame():GetName()
  if IsLookSelf() then
    standReportEvent("7", "PERSONAL_INFO_UPDATES", "Like", "click")
  else
    standReportEvent("43", "PLAYER_INFO_UPDATES", "Like", "click")
  end
  if nType == 2 then
    m_ZoneDynamicMgrParam:PrizeDynamic(index, true, cellUI)
  else
    local black_stat = m_ZoneDynamicMgrParam:CheckDynamicState(index)
    if black_stat == 1 or black_stat == 2 then
      ShowGameTipsWithoutFilter(GetS(10574))
      return
    end
    m_ZoneDynamicMgrParam:PrizeDynamic(index, false, cellUI)
  end
end

function FriendDynamicFrameInfoPraiseBtn_OnClick(nType)
  if ns_data.IsGameFunctionProhibited("pc", 10587, 10588) then
    return
  end
  local index = m_ZoneDynamicMgrParam.curDynamicIndex
  local cellUI = this:GetParentFrame():GetName()
  if m_ZoneDynamicMgrParam.DataList and m_ZoneDynamicMgrParam.DataList.list and m_ZoneDynamicMgrParam.DataList.list[m_ZoneDynamicMgrParam.curDynamicIndex] then
    local black_stat = m_ZoneDynamicMgrParam.DataList.list[m_ZoneDynamicMgrParam.curDynamicIndex].black_stat
    if black_stat == 1 or black_stat == 2 then
      ShowGameTipsWithoutFilter(GetS(10574))
      return
    end
  end
  if nType == 2 then
    m_ZoneDynamicMgrParam:PrizeDynamic(index, true, cellUI)
  else
    m_ZoneDynamicMgrParam:PrizeDynamic(index, false, cellUI)
  end
  m_ZoneDynamicMgrParam.bIsMainPageDirty = true
end

function DynamicPublishFrameManageBtn_OnClick()
  getglobal("DynamicHandleFrame"):Show()
  statisticsGameEvent(51100, "%d", 1)
end

function DynamicHandleFrameCloseBtn_OnClick()
  getglobal("DynamicHandleFrame"):Hide()
  m_ZoneDynamicMgrParam.curMyListCT = 0
  m_ZoneDynamicMgrParam:PullDyanmicList(1)
end

function ExhibitionInfoPage2Go2Top_OnClick()
  getglobal("ExhibitionInfoPage2CommentSlider"):resetOffsetPos()
end

function DynamicLinkEditFrameInputLinkBtn_OnClick()
  getglobal("DynamicLinkEditFrameEditBkg"):Show()
  getglobal("DynamicLinkEditFrameLinkEdit"):Show()
  getglobal("DynamicLinkEditFrameLinkEdit"):SetText("")
  getglobal("DynamicLinkEditFrameTitleEdit"):SetText("")
end

function DynamicLinkEditFrameCancleBtn_OnClick()
  getglobal("DynamicLinkEditFrameLinkEdit"):SetText("")
  getglobal("DynamicLinkEditFrameTitleEdit"):SetText("")
end

function DynamicLinkEditFrameDeterBtn_OnClick()
  m_ZoneDynamicMgrParam:AddLink()
end

function DynamicLinkEditFrameCloseBtn_OnClick()
  getglobal("DynamicLinkEditFrame"):Hide()
end

function DynamicLinkEditFrameLinkEdit_OnFocusLost()
  local text = getglobal("DynamicLinkEditFrameLinkEdit"):GetText()
  if text == "" then
    getglobal("DynamicLinkEditFrameEditDefaultTxt"):Show()
  else
    getglobal("DynamicLinkEditFrameEditDefaultTxt"):Hide()
  end
end

function DynamicLinkEditFrameLinkEdit_OnFocusGained()
  getglobal("DynamicLinkEditFrameEditDefaultTxt"):Hide()
end

function DynamicLinkEditFrameTitleEdit_OnFocusLost()
  local text = getglobal("DynamicLinkEditFrameTitleEdit"):GetText()
  if text == "" then
    getglobal("DynamicLinkEditFrameEditDefaultTxt2"):Show()
  else
    getglobal("DynamicLinkEditFrameEditDefaultTxt2"):Hide()
  end
end

function DynamicLinkEditFrameTitleEdit_OnFocusGained()
  getglobal("DynamicLinkEditFrameEditDefaultTxt2"):Hide()
end

function DynamicHandleFrame_OnLoad()
  print("DynamicHandleFrame_OnLoad:")
  local nameIds = {
    20525,
    20515,
    20516
  }
  for i = 1, #nameIds do
    local btnname = getglobal("DynamicHandleFrameTabBtn" .. i .. "Name")
    btnname:SetText(GetS(nameIds[i]))
  end
end

function DynamicHandleFrame_OnShow()
  print("DynamicHandleFrame_OnShow:")
  if ZoneGetPostingRedTagState() then
    ZoneSetPostingRedTagState(false, false)
    DynamicHandleTabBtnTemplate_OnClick(2)
  else
    DynamicHandleTabBtnTemplate_OnClick(1)
  end
end

function DynamicHandleFrame_OnHide()
  print("DynamicHandleFrame_OnHide:")
end

function DynamicHandleTabBtnTemplate_OnClick(id)
  print("DynamicHandleTabBtnTemplate_OnClick:")
  if id then
  else
    id = this:GetClientID()
  end
  local frameUIList = {
    "ExhibitionInfoPage2CommentSlider",
    "MyDynamicBox",
    "LatestDynamicBox"
  }
  curTabIdx = id
  for i = 1, 3 do
    local btnui = "DynamicHandleFrameTabBtn" .. i
    local name = getglobal(btnui .. "Name")
    local Checked = getglobal(btnui .. "Checked")
    local page = getglobal(frameUIList[i])
    if i == id then
      name:SetTextColor(76, 76, 76)
      Checked:Show()
      page:Show()
    else
      name:SetTextColor(191, 228, 227)
      Checked:Hide()
      page:Hide()
    end
  end
  print("id = ", id)
  if id == 1 then
    local tb = {
      "-",
      "Updates",
      "Comment",
      "Like",
      "Avatar"
    }
    if t_exhibition:isLookSelf() then
      for _, value in ipairs(tb) do
        standReportEvent("7", "PERSONAL_INFO_UPDATES", value, "view")
      end
      m_ZoneDynamicMgrParam:PullDyanmicList(1)
      standReportEvent("7", "PERSONAL_INFO_UPDATES", "SendUpdatesButton", "view")
    else
      for index = 1, 4 do
        standReportEvent("43", "PLAYER_INFO_UPDATES", tb[index], "view")
      end
      m_ZoneDynamicMgrParam:PullDyanmicList(2)
    end
  elseif id == 2 then
    standReportEvent("7", "MY_UPDATES", "-", "view")
    m_ZoneDynamicMgrParam:PullDyanmicList(2)
  elseif id == 3 then
    standReportEvent("7", "RECENT_REPLY", "-", "view")
    m_ZoneDynamicMgrParam:PullDyanmicList(3)
    statisticsGameEvent(51100, "%d", 2)
  end
end

function MyDynamicTemplate_OnClick(id)
  if id then
  else
    id = this:GetClientID()
  end
  standReportEvent("7", "MY_UPDATES", "Updates", "click", {
    slot = tostring(id)
  })
  if id and 0 < id then
    OpenFriendDynamicFrame(id, false, 2)
  end
end

function MyDynamicTemplateMore_OnClick()
  local id = this:GetParentFrame():GetClientID()
  MyDynamicTemplate_OnClick(id)
end

function LatestDynamicTemplate_OnClick()
  local id = this:GetClientID()
  if id and 0 < id then
    local pid = OpenFriendDynamicFrame(id, false, 3)
    local tb = {}
    if pid then
      local uin = ""
      local pos = string.find(pid, "_")
      if 0 < pos then
        uin = string.sub(pid, 0, pos - 1)
      end
      tb.standby1 = uin
      tb.slot = tostring(id)
    end
    standReportEvent("7", "RECENT_REPLY", "Reply", "click", tb)
  end
end

function MyDynamicTemplateFunc_OnClick()
  local id = this:GetParentFrame():GetClientID()
  local ui = this:GetName()
  standReportEvent("7", "MY_UPDATES", "MyUpdatesMore", "click", {
    slot = tostring(id)
  })
  m_ZoneDynamicMgrParam.bIsMyDynamicPlaneAddHeight = false
  local listCount = m_ZoneDynamicMgrParam.MyDataList.list and #m_ZoneDynamicMgrParam.MyDataList.list or 0
  local bLastItem = listCount == id
  if bLastItem and id ~= 1 then
    MyDynamicPlaneChangePos(id, ui)
  else
    ShowEditMenuFrame(id, ui)
  end
  m_ZoneDynamicMgrParam.curDynamicIndex = id
  m_ZoneDynamicMgrParam:UpdatePostingAuth()
end

function MyDynamicPlaneChangePos(id, ui)
  local popupHeight = getglobal("EditMenuFrameDialog"):GetHeight()
  m_ZoneDynamicMgrParam.myDynamicPlaneAdaptHeight = popupHeight * 0.5
  local planeBoxHeight = getglobal("MyDynamicBoxPlane"):GetHeight()
  local curOffsetY = getglobal("MyDynamicBox"):getCurOffsetY()
  local newHeight = planeBoxHeight + m_ZoneDynamicMgrParam.myDynamicPlaneAdaptHeight
  getglobal("MyDynamicBoxPlane"):SetHeight(newHeight)
  m_ZoneDynamicMgrParam.bIsMyDynamicPlaneAddHeight = true
  getglobal("MyDynamicBox"):setCurOffsetY(curOffsetY - m_ZoneDynamicMgrParam.myDynamicPlaneAdaptHeight)
  threadpool:delay(0.15, function()
    ShowEditMenuFrame(id, ui)
  end)
end

function ShowEditMenuFrame(id, ui)
  print("ShowEditMenuFrame: id = " .. id .. ", ui = " .. ui)
  local btn = getglobal(ui)
  getglobal("EditMenuFrameDialog"):SetPoint("topright", ui, "bottom", 21, 0)
  getglobal("EditMenuFrame"):Show()
end

function EditMenuFrame_OnShow()
  print("EditMenuFrame_OnShow:")
  local tb = {
    "-",
    "StickPost",
    "CloseComment",
    "Conceal",
    "Delete"
  }
  for _, value in ipairs(tb) do
    standReportEvent("7", "MY_UPDATES_MORE_POPUP", value, "view")
  end
end

function EditMenuFrame_OnHide()
  print("EditMenuFrame_OnHide:")
  local curMyDynamicBoxPlaneHight = getglobal("MyDynamicBoxPlane"):GetHeight()
  if m_ZoneDynamicMgrParam.bIsMyDynamicPlaneAddHeight then
    getglobal("MyDynamicBoxPlane"):SetHeight(curMyDynamicBoxPlaneHight - 70)
  end
end

function EditMenuFrame_OnClick()
  getglobal("EditMenuFrame"):Hide()
end

function EditMenuFrameDeleteBtn_OnClick()
  getglobal("EditMenuFrame"):Hide()
  standReportEvent("7", "MY_UPDATES_MORE_POPUP", "Delete", "click")
  m_ZoneDynamicMgrParam:DeleteDynamic()
end

function EditMenuFrameTopBtn_OnClick()
  getglobal("EditMenuFrame"):Hide()
  standReportEvent("7", "MY_UPDATES_MORE_POPUP", "StickPost", "click")
  m_ZoneDynamicMgrParam:SetTopDynamic()
end

function EditMenuFrameCloseCommentBtn_OnClick()
  getglobal("EditMenuFrame"):Hide()
  standReportEvent("7", "MY_UPDATES_MORE_POPUP", "CloseComment", "click")
  if m_ZoneDynamicMgrParam.MyDataList.list then
    local index = m_ZoneDynamicMgrParam.curDynamicIndex
    local list_node = m_ZoneDynamicMgrParam.MyDataList.list[index]
    if list_node and list_node.auth_rep == 3 then
      m_ZoneDynamicMgrParam:SetPostingAuth(false, "rep", 0)
    else
      m_ZoneDynamicMgrParam:SetPostingAuth(false, "rep", 3)
    end
  end
end

function EditMenuFrameHideCommentBtn_OnClick()
  getglobal("EditMenuFrame"):Hide()
  standReportEvent("7", "MY_UPDATES_MORE_POPUP", "Conceal", "click")
  if m_ZoneDynamicMgrParam.MyDataList.list then
    local index = m_ZoneDynamicMgrParam.curDynamicIndex
    local list_node = m_ZoneDynamicMgrParam.MyDataList.list[index]
    if list_node and list_node.auth_see == 3 then
      m_ZoneDynamicMgrParam:SetPostingAuth(false, "see", 0)
    else
      m_ZoneDynamicMgrParam:SetPostingAuth(false, "see", 3)
    end
  end
end

function FriendDynamicFrameCloseBtn_OnClick()
  getglobal("FriendDynamicFrame"):Hide()
end

function FriendDynamicFrameReplyBox_OnMovieFinished()
  if getglobal("LoadLoopFrame"):IsShown() then
    print("\230\173\163\229\156\168\232\189\172\229\156\136:")
    return
  end
  m_ZoneDynamicMgrParam:PullComment()
end

function ExhibitionInfoPage2CommentSlider_OnMovieFinished()
  if getglobal("LoadLoopFrame"):IsShown() then
    print("\230\173\163\229\156\168\232\189\172\229\156\136:")
    return
  end
  m_ZoneDynamicMgrParam.needPull = true
  m_ZoneDynamicMgrParam:PullDyanmicList(1)
end

function ExhibitionInfoPage2CommentSlider_OnMouseWheel()
  ExhibitionInfoPage2CommentSlider_SetGotoTopBtnState()
end

function ExhibitionInfoPage2CommentSlider_SetGotoTopBtnState()
  local curOffsetY = getglobal("ExhibitionInfoPage2CommentSlider"):getCurOffsetY()
  if curOffsetY < -10 then
  else
  end
end

function MyDynamicBox_OnMovieFinished()
  if getglobal("LoadLoopFrame"):IsShown() then
    print("\230\173\163\229\156\168\232\189\172\229\156\136:")
    return
  end
  m_ZoneDynamicMgrParam.needPullMyList = true
  m_ZoneDynamicMgrParam:PullDyanmicList(2)
end

function LatestDynamicBox_OnMovieFinished()
  if getglobal("LoadLoopFrame"):IsShown() then
    print("\230\173\163\229\156\168\232\189\172\229\156\136:")
    return
  end
  m_ZoneDynamicMgrParam.needPullLatest = true
  m_ZoneDynamicMgrParam:PullDyanmicList(3)
end

function FriendDynamicFrameInfoPicBtn_OnClick(id)
  print(id)
  local filename = this:GetClientString()
  if filename and filename ~= "" then
    ZoneOpenPicDisplayFrame(filename)
    if GetInst("MiniUIManager") then
      GetInst("MiniUIManager"):PushUIViewToHistory("ZonePicDisplayFrame", {enableEscapeClose = true, onAccelKey_Escape = ZonePicDisplayFrame_OnClick}, true, true)
    end
  end
end

function FriendDynamicTemplate_OnClick(id, isEdit)
  if id then
  else
    id = this:GetClientID()
  end
  if t_exhibition:isLookSelf() then
    local pid = OpenFriendDynamicFrame(id, isEdit)
    local tb = {
      slot = tostring(id)
    }
    if pid then
      local uin = ""
      local pos = string.find(pid, "_")
      if 0 < pos then
        uin = string.sub(pid, 0, pos - 1)
      end
      local myUin = tostring(AccountManager:getUin())
      tb.standby1 = uin == myUin and "1" or "2"
      tb.standby2 = uin
    end
    standReportEvent("7", "PERSONAL_INFO_UPDATES", "Updates", "click", tb)
  else
    standReportEvent("43", "PLAYER_INFO_UPDATES", "Updates", "click", {
      slot = tostring(id)
    })
    OpenFriendDynamicFrame(id, isEdit, 2)
  end
end

function FriendDynamicTemplateHeadBtn_OnClick()
  local id = this:GetParentFrame():GetClientID()
  standReportEvent("7", "PERSONAL_INFO_UPDATES", "Avatar", "click")
  m_ZoneDynamicMgrParam:Step2FriendZone(1, id)
end

function FriendDynamicReplyTemplateHead_OnClick()
  local id = this:GetParentFrame():GetClientID()
  m_ZoneDynamicMgrParam:Step2FriendZone(3, id)
end

function FriendDynamicTemplateMoreBtn_OnClick()
  local id = this:GetParentFrame():GetClientID()
  FriendDynamicTemplate_OnClick(id)
end

function FriendDynamicTemplateCommentBtn_OnClick(id)
  if id then
  else
    id = this:GetParentFrame():GetClientID()
  end
  if IsLookSelf() then
    standReportEvent("7", "PERSONAL_INFO_UPDATES", "Comment", "click")
  else
    standReportEvent("43", "PLAYER_INFO_UPDATES", "Comment", "click")
  end
  local black_stat = m_ZoneDynamicMgrParam:CheckDynamicState(id)
  if black_stat == 1 or black_stat == 2 then
    ShowGameTipsWithoutFilter(GetS(10574))
    return
  end
  FriendDynamicTemplate_OnClick(id, true)
end

function OpenFriendDynamicFrame(id, isEdit, nPullType)
  print("OpenFriendDynamicFrame: id = " .. id)
  if isEdit then
    m_ZoneDynamicMgrParam:OpenCommentEditFrame(0)
  else
    getglobal("FriendDynamicFrameEdit"):Hide()
  end
  local pid = m_ZoneDynamicMgrParam:PullDynamicDetail(id, nPullType)
  getglobal("FriendDynamicFrame"):Show()
  return pid
end

function FriendDynamicFrame_OnClick()
  getglobal("FriendDynamicFrameCommentFunc"):Hide()
end

function FriendDynamicFrameInfo_OnClick()
  getglobal("FriendDynamicFrameCommentFunc"):Hide()
end

function FriendDynamicFrame_OnShow()
  InitEmojis("DynamicEmojiFrameDialogEmojiBtn")
  getglobal("FriendDynamicFrameInfo"):Hide()
  getglobal("FriendDynamicFrameReplyBox"):Hide()
  getglobal("FriendDynamicFrameEmptyBkg"):Show()
  getglobal("FriendDynamicFrameEmptyTips"):Show()
  if GetInst("MiniUIManager") then
    GetInst("MiniUIManager"):PushUIViewToHistory("FriendDynamicFrame", {enableEscapeClose = true, onAccelKey_Escape = FriendDynamicFrameCloseBtn_OnClick}, true, true)
  end
end

function FriendDynamicFrame_OnHide()
  getglobal("FriendDynamicFrameCommentFunc"):Hide()
  getglobal("FriendDynamicFrameEditTextEdit"):Clear()
  if getglobal("LatestDynamicBox"):IsShown() then
    m_ZoneDynamicMgrParam:PullDyanmicList(3)
  end
  m_ZoneDynamicMgrParam:UpdateMainPage()
  m_ZoneDynamicMgrParam:UpdateMyPage()
end

function FriendDynamicFrameJumpBtn_OnClick()
  local detailData = m_ZoneDynamicMgrParam.curDynamicDetail
  print(detailData)
  if detailData and detailData.posting then
    print("ok:")
    local action = detailData.posting.action
    local action_url = detailData.posting.action_url
    local enterType
    print("action", action)
    print("action_url", action_url)
    if action then
      getglobal("FriendDynamicFrame"):Hide()
      if action and (action == 25 or action == 98 or action ~= 99) then
        local uin = AccountManager:getUin()
        if detailData.posting.pid then
          strs = StringSplit(detailData.posting.pid, "_")
          uin = tonumber(strs[1])
        end
        local owid = tonumber(detailData.posting.action_url) or 0
        if tonumber(SpecialHomeLandWorldID()) == owid then
          ShowGameTips(GetS(9170), 3)
          return
        elseif gFunc_IsHomeGardenWorldType and gFunc_IsHomeGardenWorldType(owid) then
          uin = gFunc_GetUinByHomeGardenWorldID(owid)
          OpenHomeLandByUin(uin)
          getglobal("PlayerExhibitionCenter"):Hide()
          return
        end
      else
        getglobal("PlayerExhibitionCenter"):Hide()
      end
      if action == 1 then
        action_url = 6
      elseif action == 2 then
        if action_url ~= "" then
          local id = tonumber(action_url)
          local skinDef = GetInst("ShopDataManager"):GetSkinDefById(id)
          if skinDef then
            action = 36
            action_url = id
            enterType = 1
            getglobal("PlayerExhibitionCenter"):Hide()
          end
        else
          action_url = 6
        end
      elseif action == 26 then
        action_url = JSON:decode(action_url)
      end
      global_jump_ui(action, action_url, enterType)
    end
  end
end

function FriendDynamicFrameListJumpBtn_OnClick(id)
  if not this:GetParentFrame() then
    return
  end
  if id then
  else
    id = this:GetParentFrame():GetClientID()
  end
  if id and 0 < id then
    local dataList = m_ZoneDynamicMgrParam.DataList.list
    if m_ZoneDynamicMgrParam.selectPullType == 2 then
      dataList = m_ZoneDynamicMgrParam.MyDataList.list
    elseif m_ZoneDynamicMgrParam.selectPullType == 1 then
      dataList = m_ZoneDynamicMgrParam.CircleList.list
    end
    local data = dataList[id]
    if data then
      local action = data.action
      local action_url = data.action_url
      local enterType
      if action then
        if action and (action == 25 or action == 98 or action == 99) then
          local uin = AccountManager:getUin()
          if data.pid then
            strs = StringSplit(data.pid, "_")
            uin = tonumber(strs[1])
          end
          local owid = tonumber(data.action_url) or 0
          if tonumber(SpecialHomeLandWorldID()) == owid then
            ShowGameTips(GetS(9170), 3)
            return
          elseif gFunc_IsHomeGardenWorldType and gFunc_IsHomeGardenWorldType(owid) then
            uin = gFunc_GetUinByHomeGardenWorldID(owid)
            OpenHomeLandByUin(uin)
            getglobal("PlayerExhibitionCenter"):Hide()
            return
          end
        else
          getglobal("PlayerExhibitionCenter"):Hide()
        end
        if action == 1 then
          action_url = 6
        elseif action == 2 then
          if action_url ~= "" then
            local id = tonumber(action_url)
            local skinDef = GetInst("ShopDataManager"):GetSkinDefById(id)
            if skinDef then
              action = 36
              action_url = id
              enterType = 1
            end
          else
            action_url = 6
          end
        elseif action == 26 then
          action_url = JSON:decode(action_url)
        elseif action == 57 and action_url ~= "" then
          local id = tonumber(action_url)
          local weaponDef = GetInst("ShopDataManager"):FindCurrentWeaponDef(id)
          if weaponDef then
            action = 58
            action_url = id
          end
        end
        global_jump_ui(action, action_url, enterType)
      end
    end
  end
end

function FriendDynamicFrameInfoCommentBtn_OnClick()
  if ns_data.IsGameFunctionProhibited("pc", 10587, 10588) then
    return
  end
  m_ZoneDynamicMgrParam:OpenCommentEditFrame(0)
end

function FriendDynamicReplyTemplateCommentBtn_OnClick()
  if ns_data.IsGameFunctionProhibited("pc", 10587, 10588) then
    return
  end
  getglobal("FriendDynamicFrameCommentFunc"):Hide()
  local id = this:GetClientID()
  m_ZoneDynamicMgrParam:OpenCommentEditFrame(id)
end

function DynamicEmoji_ClickCallBack(index)
  local e = m_emojis[index]
  getglobal("FriendDynamicFrameEditTextEdit"):AddText(e.code)
  getglobal("DynamicEmojiFrame"):Hide()
end

function FriendDynamicFrameEditMoodBtn_OnClick()
  m_emojis.callback = DynamicEmoji_ClickCallBack
  getglobal("DynamicEmojiFrameDialog"):SetPoint("bottomleft", "FriendDynamicFrameEditMoodBtn", "bottomleft", -44, -76)
  getglobal("DynamicEmojiFrame"):Show()
end

function DynamicEmojiFrameDialogCloseBtn_OnClick()
  getglobal("DynamicEmojiFrame"):Hide()
  local moodFrameName = t_exhibition:getMoodUiName()
  if getglobal(moodFrameName):IsShown() then
    t_exhibition.mood_icon_select = "A100"
    getglobal(moodFrameName .. "MoodPageEmojiTxt"):Clear()
  end
end

function DynamicEmojiBtnTemplate_OnClick()
  local index = this:GetClientID()
  if m_emojis.callback then
    m_emojis.callback(index)
  end
end

function FriendDynamicFrameEdit_OnShow()
  SetCurEditBox("FriendDynamicFrameEditTextEdit")
end

function FriendDynamicFrameEdit_OnClick()
  getglobal("FriendDynamicFrameEdit"):Hide()
end

function DynamicEmojiFrame_OnClick()
  getglobal("DynamicEmojiFrame"):Hide()
end

function DynamicEmojiFrame_OnShow()
  local cancleBtn = getglobal("DynamicEmojiFrameDialogCancle")
  if getglobal(t_exhibition:getMoodUiName()):IsShown() then
    cancleBtn:Show()
  else
    cancleBtn:Hide()
  end
end

function ZoneOpenPicDisplayFrame(filename)
  print("ZoneOpenPicDisplayFrame:")
  if filename and filename ~= "" then
    print("filename", filename)
    local pic = getglobal("ZonePicDisplayFramePic")
    pic:SetTexture(filename)
    local m_iRelWidth = pic:getRelWidth()
    local m_iRelHeight = pic:getRelHeight()
    local maxWidth = 1080
    local maxHeight = 630
    local desWidth = m_iRelWidth
    local desHeight = m_iRelHeight
    if m_iRelWidth == 256 and m_iRelHeight == 144 then
      desWidth = 640
      desHeight = 360
    elseif m_iRelWidth > maxWidth or m_iRelHeight > maxHeight then
      local radio = 1
      if m_iRelHeight > maxHeight then
        radio = m_iRelHeight / maxHeight
      elseif m_iRelWidth > maxWidth then
        radio = m_iRelWidth / maxWidth
      end
      print("radio = " .. radio)
      desWidth = math.floor(desWidth / radio)
      desHeight = math.floor(desHeight / radio)
    end
    print(m_iRelWidth)
    print(m_iRelHeight)
    print(desWidth)
    print(desHeight)
    pic:SetSize(desWidth, desHeight)
    getglobal("ZonePicDisplayFrame"):Show()
  end
end

function ZonePicDisplayFrame_OnShow()
  print("ZonePicDisplayFrame_OnShow:")
end

function ZonePicDisplayFrame_OnClick()
  getglobal("ZonePicDisplayFrame"):Hide()
end

local m_PlayerCenterMoodParam = {
  curMood = "",
  curMood_select = "",
  bIsShow = false,
  curTick = 0
}

function ZoneStopPlayAnim(player, mood_icon)
  print("ZoneStopPlayAnim:")
  if player and mood_icon and mood_icon ~= "" then
    print("mood_icon = " .. mood_icon)
    local id, effect = ZoneGetModeViewAnimId(mood_icon)
    player:stopAnimBySeqId(id)
    if effect and "" ~= effect then
      print("ZoneStopPlayAnim:222:" .. ", effect = " .. effect)
      local roleview = getglobal(t_exhibition:getModelViewUiName())
      roleview:stopEffect(effect, 0)
    end
  end
end

function ZonePlayAnim(player, bNeedAttach, extrasFlag)
  print("ZonePlayAnim:")
  local roleview = getglobal(t_exhibition:getModelViewUiName())
  if player then
    player:setAnimSwitchIsCall(true)
    Log("ZonePlayAnim:111:")
    if player and t_exhibition.mood_icon_last and t_exhibition.mood_icon_last ~= "" then
      print("mood_icon = " .. t_exhibition.mood_icon_last)
      local id, effect = ZoneGetModeViewAnimId(t_exhibition.mood_icon_last)
      if player == nil then
        return
      end
      player:stopAnimBySeqId(id)
      player:playAnimBySeqId(100100)
      if effect and "" ~= effect then
        print("ZoneStopPlayAnim:222:" .. ", effect = " .. effect)
        local exhibitionCenterRoleView = getglobal(t_exhibition:getModelViewUiName())
        if exhibitionCenterRoleView:IsShown() then
          exhibitionCenterRoleView:stopEffect(effect, 0)
        end
      end
    end
    local animId, effect = ZoneGetModeViewAnimId(t_exhibition.mood_icon)
    print("ZonePlayAnim:animId = " .. animId)
    roleview:playActorAnim(animId, 0)
    if effect and "" ~= effect then
      print("ZonePlayAnim:222:" .. ", effect = " .. effect)
      roleview:playEffect(effect, 0)
    else
      print("ZonePlayAnim:333:")
      if ZoneIsCurModeIsAvator() then
        print("ZonePlayAnim:444:")
      else
        print("ZonePlayAnim:555:")
        local errcode = 0
        local info
        errcode, info = ZoneGetLockInfo()
        local skinModel = 0
        if t_exhibition.isHost then
          skinModel = AccountManager:getRoleSkinModel()
        else
          local playerInfo = t_exhibition.getPlayerInfo()
          if playerInfo and playerInfo.SkinID then
            print("ZonePlayAnim:666:")
            skinModel = playerInfo.SkinID
          end
        end
        if errcode == ErrorCode.OK and info then
          skinModel = info.RoleInfo.SkinID
        end
        if skinModel and 0 < skinModel then
          local skinDef = RoleSkinCsv:get(skinModel)
          if skinDef and skinDef.ShowTimeEffect ~= nil then
            gPlayerCenter_PlaySkinModelMusic(true, skinModel)
            roleview:playEffect(skinDef.ShowTimeEffect, 0)
          end
        end
      end
    end
  end
end

function ZoneGetModeViewAnimId(mood_icon)
  print("ZoneGetModeViewAnimId")
  local animId = 100108
  local effect = ""
  if ZoneIsCurModeIsAvator() then
    print("is avator:")
    if mood_icon then
      for i = 1, #m_emojis do
        if string.find(m_emojis[i].code, mood_icon) then
          animId = m_emojis[i].anim
          effect = m_emojis[i].effect
          break
        end
      end
    end
  else
    print("not avator:")
  end
  print("animId = " .. animId)
  return animId, effect
end

function PlayerCenterActorAnimComplete(animID)
  local roleview = getglobal(t_exhibition:getModelViewUiName())
  if roleview and roleview:IsShown() then
    local body = roleview:getActorBody()
    body = tolua.cast(body, "ActorBody")
    if body and animID == 100108 and body.getPlayerIndex and body:getPlayerIndex() > 0 then
      ActorAnimCtrl.IsAngle = true
      body:setAnimSwitchIsCall(false)
      local skinModel = body:getSkinID()
      if skinModel == 74 or skinModel == 75 or skinModel == 76 then
        local skinDef = RoleSkinCsv:get(skinModel)
        if skinDef and skinDef.ChangeContact and skinDef.ChangeContact[0] then
          local horse = UIActorBodyManager:getHorseBody(skinDef.ChangeContact[0] + 0, false)
          if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
            roleview:detachActorBody(body)
            roleview:attachActorBody(horse)
          else
            body:detachUIModelView(roleview)
            horse:attachUIModelView(roleview)
          end
          horse:setScale(1)
        end
      end
      ActorAnimCtrl:ActorAngle("LobbyFrameRoleView")
    end
  end
end

function PlayerExhibitionCenterMood_Init(bIsShow)
  m_PlayerCenterMoodParam.bIsShow = bIsShow
  m_PlayerCenterMoodParam.curTick = 0
  if bIsShow then
    getglobal("PlayerExhibitionCenterMoodFrame"):Show()
  else
    getglobal("PlayerExhibitionCenterMoodFrame"):Hide()
  end
end

function PlayerExhibitionCenterMood_UpdateTime()
  if m_PlayerCenterMoodParam.bIsShow then
    m_PlayerCenterMoodParam.curTick = m_PlayerCenterMoodParam.curTick + 1
    if m_PlayerCenterMoodParam.curTick >= 100 then
      m_PlayerCenterMoodParam.curTick = 0
      m_PlayerCenterMoodParam.bIsShow = false
      print("TimeOutCloseMoodFrame:")
      getglobal("PlayerExhibitionCenterMoodFrame"):Hide()
    end
  end
end

function PlayerExhibitionCenterMoodBtn_OnClick()
  if not checkModifyHeadNameSignatureOpened() then
    return
  end
  standReportEvent("7", "PERSONAL_INFO_HOMEPAGE", "MoodSendButton", "click")
  if false == AccountSafetyCheck:FunCheck(AccountSafetyCheck.FunType.MOOD_PUBLISH, PlayerExhibitionCenterMoodBtn_OnClick) then
    return
  end
  getglobal(t_exhibition:getMoodUiName()):Show()
  if GetInst("MiniUIManager") then
    GetInst("MiniUIManager"):PushUIViewToHistory(t_exhibition:getMoodUiName(), {enableEscapeClose = true, onAccelKey_Escape = MoodPublishFrameCloseBtn_OnClick}, true, true)
  end
end

function MoodPublishFrame_OnShow()
  local MoodPublishFrameName = t_exhibition:getMoodUiName()
  local TitleFrame = getglobal(MoodPublishFrameName .. "TitleFrameName")
  if TitleFrame then
    TitleFrame:SetText(GetS(20518))
  end
  if t_exhibition.mood_text and t_exhibition.mood_text ~= "" then
    getglobal(MoodPublishFrameName .. "MoodPageTextEdit"):SetText(t_exhibition.mood_text)
    getglobal(MoodPublishFrameName .. "MoodPageEditDefaultTxt"):Hide()
    PlayerCenter_SetMood(t_exhibition.mood_icon, t_exhibition.mood_text)
  end
  local tb = {
    "-",
    "Close",
    "Input",
    "Emoji",
    "SendButton",
    "CancleButton"
  }
  for _, value in ipairs(tb) do
    standReportEvent("7", "MOOD_SEND_POPUP", value, "view")
  end
end

function MoodPublishFrame_OnHide()
end

function MoodPublishFrameCloseBtn_OnClick()
  standReportEvent("7", "MOOD_SEND_POPUP", "Close", "click")
  getglobal(t_exhibition:getMoodUiName()):Hide()
end

function MoodPublishFrameTextEdit_OnFocusLost()
  local moodFrameName = t_exhibition:getMoodUiName()
  local MoodPageName = moodFrameName .. "MoodPage"
  local text = getglobal(MoodPageName .. "TextEdit"):GetText()
  if text == "" then
    print("\230\160\135\230\131\133\229\134\181\228\184\173\231\154\132\230\150\135\229\173\151\230\152\175:", getglobal(MoodPageName .. "EmojiTxt"):GetTextLines())
    getglobal(MoodPageName .. "EditDefaultTxt"):Show()
  else
    getglobal(MoodPageName .. "EditDefaultTxt"):Hide()
  end
end

function MoodPublishFrameTextEdit_OnFocusGained()
  standReportEvent("7", "MOOD_SEND_POPUP", "Input", "click")
  getglobal(t_exhibition:getMoodUiName() .. "MoodPageEditDefaultTxt"):Hide()
end

function MoodPublish_ClickCallBack(index)
  local e = m_emojis[index]
  local moodFrameName = t_exhibition:getMoodUiName()
  getglobal(moodFrameName .. "MoodPageEditDefaultTxt"):Hide()
  t_exhibition.mood_icon_select = e.code
  getglobal(moodFrameName .. "MoodPageEmojiTxt"):SetText(e.code, 255, 253, 233)
  getglobal("DynamicEmojiFrame"):Hide()
end

function MoodPublishFrameInsertEmojiBtn_OnClick()
  standReportEvent("7", "MOOD_SEND_POPUP", "Emoji", "click")
  InitEmojis("DynamicEmojiFrameDialogEmojiBtn")
  m_emojis.callback = MoodPublish_ClickCallBack
  local moodFrameName = t_exhibition:getMoodUiName()
  getglobal("DynamicEmojiFrameDialog"):SetPoint("bottomleft", moodFrameName .. "MoodPageMoodBtn", "top", -70, -16)
  getglobal("DynamicEmojiFrame"):Show()
end

function MoodPublishFrameCancelBtn_OnClick()
  standReportEvent("7", "MOOD_SEND_POPUP", "CancleButton", "click")
  MoodPublishFrameCloseBtn_OnClick()
end

function PlayerCenter_SetMood(mood, txt)
  print("PlayerCenter_SetMood:")
  PlayerCenter_CleanMood()
  if (mood == nil or mood == "A100" or mood == "") and (txt == nil or txt == "") then
    PlayerExhibitionCenterMood_Init(false)
    return
  else
    PlayerExhibitionCenterMood_Init(true)
  end
  local uiMoodFrameName = t_exhibition:getUiName() .. "MoodFrame"
  local txtObj = getglobal(uiMoodFrameName .. "Txt")
  local moodObj = getglobal(uiMoodFrameName .. "Mood")
  if mood and string.find(mood, "A") then
    if not string.find(mood, "#") then
      mood = "#" .. mood
    end
    moodObj:SetText(mood, 255, 253, 233)
    getglobal(t_exhibition:getMoodUiName() .. "MoodPageEmojiTxt"):SetText(mood, 255, 253, 233)
  end
  local moodFrame = getglobal("PlayerExhibitionCenterMoodFrame")
  local w = moodObj:GetTotalHeight()
  print("w = " .. w)
  if w and 0 < w then
    moodFrame:SetWidth(380)
    txtObj:SetPoint("left", uiMoodFrameName, "left", 70, 0)
    txtObj:resizeRichWidth(234)
  else
    moodFrame:SetWidth(323)
    txtObj:SetPoint("center", uiMoodFrameName, "center", 0, 0)
    txtObj:resizeRichWidth(295)
  end
  if txt then
    print("txt:" .. txt)
    txt = DefMgr:filterString(txt)
    txtObj:SetText(txt, 55, 54, 49)
  end
end

function PlayerCenter_CleanMood()
  print("PlayerCenter_CleanMood:")
  local txtObj = getglobal("PlayerExhibitionCenterMoodFrameTxt")
  local moodObj = getglobal("PlayerExhibitionCenterMoodFrameMood")
  txtObj:Clear()
  moodObj:Clear()
end

function MoodPublishFrameCommitBtn_OnClick()
  standReportEvent("7", "MOOD_SEND_POPUP", "SendButton", "click")
  local moodFrameName = t_exhibition:getMoodUiName()
  local txt = getglobal(moodFrameName .. "MoodPageTextEdit"):GetText()
  if CheckFilterString(txt) then
    return
  end
  t_exhibition.mood_text_select = txt
  WWW_setPlayerMood(t_exhibition.mood_icon_select, t_exhibition.mood_text_select)
  statisticsGameEvent(701, "%s", "OnClick", "%lls", "PlayerCenterMoodBtn")
  if not t_exhibition:isThreeVerOpen() then
    getglobal(moodFrameName):Hide()
  end
end

function WWW_setPlayerMood(mood_icon, mood_text)
  print("WWW_setPlayerMood:")
  if mood_icon and string.find(mood_icon, "#") then
    print("mood_icon = " .. mood_icon)
    mood_icon = string.gsub(mood_icon, "#", "")
    print("mood_icon = " .. mood_icon)
  end
  if t_exhibition.net_ok then
    local mood_text = escape(mood_text)
    local url_ = g_http_root_map .. "miniw/profile?act=setProfile&mood_icon=" .. mood_icon .. "&mood_text=" .. mood_text .. "&" .. http_getS1Map()
    url_ = url_ .. "&" .. http_getRealNameMobileSum(mood_text)
    print(url_)
    ns_http.func.rpc(url_, WWW_setPlayerMood_cb, nil, nil, true)
    t_exhibition.self_data_dirty = true
  else
  end
end

function WWW_setPlayerMood_cb(ret_)
  print("call WWW_setPlayerFrameId_cb", ret_)
  if ret_ and ret_.ret then
    if ret_.ret == 0 then
      t_exhibition.mood_icon_last = t_exhibition.mood_icon
      t_exhibition.mood_icon = t_exhibition.mood_icon_select
      t_exhibition.mood_text = t_exhibition.mood_text_select
      PlayerCenter_SetMood(t_exhibition.mood_icon, t_exhibition.mood_text)
      if IsOverseasVer() or isAbroadEvn() then
        ShowGameTips(GetS(20667), 3)
      else
        ShowGameTips(GetS(20666), 3)
      end
      local player = PlayerCenterGetActorBody()
      Log("call WWW_setPlayerFrameId_cb player")
      if player then
        ZonePlayAnim(player, false, 0)
      end
    elseif ret_.ret == 11 then
      if ret_.flag == "00" then
        ShowGameTipsWithoutFilter(GetS(22037), 3)
      elseif ret_.flag == "01" then
        ShowGameTipsWithoutFilter(GetS(10643), 3)
      elseif ret_.flag == "10" then
        ShowGameTipsWithoutFilter(GetS(100218), 3)
      end
    elseif ret_.ret == 12 then
      ShowGameTips(GetS(121), 3)
    end
  else
    Log("ERROR: ret=nil")
  end
end

local RepNameIds = {
  20570,
  20572,
  20571,
  20573
}
local SeeNameIds = {
  20570,
  20572,
  20571,
  20574
}
local SkinNameIds = {
  20570,
  20571,
  20574
}
local GenderIds = {
  3465,
  3466,
  3467
}
local m_PlayerCenterDataEditParam = {
  curPage = 1,
  tab = {
    {name = 3454},
    {name = 9008}
  }
}

function GetPlayerCenterSettingParams()
  return RepNameIds, SeeNameIds, SkinNameIds, GenderIds
end

function PECSetBtn_OnClick()
  standReportEvent("7", "PERSONAL_INFO_CONTAINER", "Settings", "click")
  getglobal("PlayerCenterSetFrame"):Show()
  if GetInst("MiniUIManager") then
    GetInst("MiniUIManager"):PushUIViewToHistory("PlayerCenterSetFrame", {enableEscapeClose = true, onAccelKey_Escape = PlayerCenterSetFrameCloseBtn_OnClick}, true, true)
  end
end

function PlayerCenterDataEditCloseBtn_OnClick()
  if getglobal("PlayerCenterDataEditPage2CommentAuthListBox"):IsShown() then
    PlayerCenterDataEditPage2CommentAuthList_OnClick()
  end
  if getglobal("PlayerCenterDataEditPage2SeeAuthListBox"):IsShown() then
    PlayerCenterDataEditPage2SeeAuthList_OnClick()
  end
  getglobal("PlayerCenterDataEdit"):Hide()
end

function PlayerCenterSetFrame_OnLoad()
  local iconList = {
    [1] = "icon_male",
    [2] = "icon_female",
    [3] = "icon_sex"
  }
  local y = 0
  for i = 1, 3 do
    local item = getglobal("PlayerCenterDataEditPage1GenderListF" .. i)
    local name = getglobal("PlayerCenterDataEditPage1GenderListF" .. i .. "Name")
    local icon = getglobal("PlayerCenterDataEditPage1GenderListF" .. i .. "Icon")
    item:SetPoint("top", "PlayerCenterDataEditPage1GenderList", "top", 0, y)
    name:SetText(GetS(GenderIds[i]))
    icon:Show()
    icon:SetTexUV(iconList[i])
    y = y + 46
    if i == 3 then
      getglobal("PlayerCenterDataEditPage1GenderListF3Line"):Hide()
      icon:SetSize(28, 10)
    elseif i == 2 then
      icon:SetSize(25, 25)
    else
      icon:SetSize(25, 25)
    end
  end
end

function PlayerCenterSetFrame_OnShow()
  print("PlayerCenterDataEdit_OnShow:")
  local tb = {
    "-",
    "AvatarFrame",
    "NameChange",
    "Gender",
    "UpdatesReplyLimit",
    "UpdatesViewLimit",
    "Close"
  }
  for _, value in ipairs(tb) do
    standReportEvent("7", "PERSONAL_INFO_SETTINGS", value, "view")
  end
  getglobal("PlayerCenterSetFrameTitleFrameName"):SetText(GetS(9008))
  local DataEditFrame = "PlayerCenterDataEdit"
  getglobal(DataEditFrame .. "Page2PrivacyPolicy"):SetText("#cFF0000" .. GetS(100504))
  getglobal(DataEditFrame .. "Page2LicenseAndServiceAgreement"):SetText("#cFF0000" .. GetS(100503))
  getglobal(DataEditFrame .. "Page2ChildrenPrivacyPolicy"):SetText("#cFF0000" .. GetS(1000601))
  local PlaneName = DataEditFrame .. "Plane"
  local editPage1Name = DataEditFrame .. "Page1"
  local editPage2Name = DataEditFrame .. "Page2"
  local editPage3Name = DataEditFrame .. "Page3"
  local MoodFrameName = editPage1Name .. "MoodFrame"
  local MoodFrameNameHeight = 0
  getglobal(editPage1Name):SetHeight(350)
  getglobal(MoodFrameName):Hide()
  if getglobal("PlayerCenterDataEditPage1GenderList"):IsShown() then
    getglobal(editPage2Name):SetPoint("top", editPage1Name, "bottom", 0, 60)
  else
    getglobal(editPage2Name):SetPoint("top", editPage1Name, "bottom", 0, 10)
  end
  PlayerCenterDataEdit_PageInit()
  ShowCountryPanel()
end

function ShowCountryPanel()
  getglobal("PlayerCenterDataEditPage2ShowCountry"):Hide()
  local page2 = getglobal("PlayerCenterDataEditPage2")
  page2:SetHeight(350)
end

function PlayerCenterSetFrameCloseBtn_OnClick()
  standReportEvent("7", "PERSONAL_INFO_SETTINGS", "Close", "click")
  getglobal("PlayerCenterSetFrame"):Hide()
end

function PlayerCenterDataEdit_PageInit()
  print("PlayerCenterDataEdit_PageInit:")
  zone_refresh_ui()
  local y = 0
  for i = 1, 4 do
    local item = getglobal("PlayerCenterDataEditPage2CommentAuthListBoxF" .. i)
    local name = getglobal("PlayerCenterDataEditPage2CommentAuthListBoxF" .. i .. "Name")
    name:SetText(GetS(RepNameIds[i]))
    item:SetPoint("top", "PlayerCenterDataEditPage2CommentAuthListBox", "top", 0, y)
    y = y + 46
  end
  local y = 0
  for i = 1, 4 do
    local item = getglobal("PlayerCenterDataEditPage2SeeAuthListBoxF" .. i)
    local name = getglobal("PlayerCenterDataEditPage2SeeAuthListBoxF" .. i .. "Name")
    name:SetText(GetS(SeeNameIds[i]))
    item:SetPoint("top", "PlayerCenterDataEditPage2SeeAuthListBox", "top", 0, y)
    y = y + 46
  end
  local y = 0
  for i = 1, 3 do
    local item = getglobal("PlayerCenterDataEditPage2SkinAuthListBoxF" .. i)
    local name = getglobal("PlayerCenterDataEditPage2SkinAuthListBoxF" .. i .. "Name")
    name:SetText(GetS(SkinNameIds[i]))
    item:SetPoint("top", "PlayerCenterDataEditPage2SkinAuthListBox", "top", 0, y)
    y = y + 46
  end
  local y = 0
  for i = 1, 2 do
    local item = getglobal("PlayerCenterDataEditPage2ShowCountryListBoxF" .. i)
    local name = getglobal("PlayerCenterDataEditPage2ShowCountryListBoxF" .. i .. "Name")
    name:SetText(GetS(CountryNameIds[i]))
    item:SetPoint("top", "PlayerCenterDataEditPage2ShowCountryListBox", "top", 0, y)
    y = y + 46
  end
end

function changeGenderTxtPic(gender_, pic_, txt_)
  local pic_obj_, txt_obj_
  if pic_ and 0 < #pic_ then
    pic_obj_ = getglobal(pic_)
  end
  if txt_ and 0 < #txt_ then
    txt_obj_ = getglobal(txt_)
  end
  if gender_ == 1 then
    if pic_obj_ then
      pic_obj_:SetTexUV("icon_male.png")
      pic_obj_:SetSize(25, 25)
    end
    if txt_obj_ then
      txt_obj_:SetText(GetS(3465))
    end
  elseif gender_ == 2 then
    if pic_obj_ then
      pic_obj_:SetTexUV("icon_female.png")
      pic_obj_:SetSize(25, 25)
    end
    if txt_obj_ then
      txt_obj_:SetText(GetS(3466))
    end
  else
    if pic_obj_ then
      pic_obj_:SetTexUV("icon_sex.png")
      pic_obj_:SetSize(28, 10)
    end
    if txt_obj_ then
      txt_obj_:SetText(GetS(3467))
    end
  end
end

function PlayerCenterDataEditPage1Head_OnClick()
  if not checkModifyHeadNameSignatureOpened() then
    return
  end
  getglobal("ZoneHeadEdit"):Show()
  if GetInst("MiniUIManager") then
    GetInst("MiniUIManager"):PushUIViewToHistory("ZoneHeadEdit", {
      enableEscapeClose = true,
      onAccelKey_Escape = function()
        getglobal("ZoneHeadEdit"):Hide()
      end
    }, true, true)
  end
  standReportEvent("7", "HEAD_FREAM", "-", "view")
  statisticsGameEvent(701, "%s", "OnClick", "%lls", "PlayerCenterHeadEditBtn")
  standReportEvent("7", "PERSONAL_INFO_SETTINGS", "AvatarFrame", "click")
  if getglobal("PlayerCenterDataEditPage2CommentAuthListBox"):IsShown() then
    PlayerCenterDataEditPage2CommentAuthList_OnClick()
  end
  if getglobal("PlayerCenterDataEditPage1GenderList"):IsShown() then
    PlayerCenterDataEditPage1GenderBtn_OnClick()
  end
  if getglobal("PlayerCenterDataEditPage2SeeAuthListBox"):IsShown() then
    PlayerCenterDataEditPage2SeeAuthList_OnClick()
  end
end

function PlayerCenterDataEditPage1NickName_OnClick()
  standReportEvent("7", "PERSONAL_INFO_SETTINGS", "NameChange", "click")
  if IsOverseasVer() or isAbroadEvn() then
    getglobal("NickModifyFrame"):Show()
  else
    local renameState = AccountManager.get_rename_review and AccountManager.get_rename_review() or 0
    if renameState == 3 then
      ShowGameTips(GetS(20670), 3)
    else
      if not checkModifyHeadNameSignatureOpened() then
        return
      end
      getglobal("NickModifyFrame"):Show()
    end
  end
  statisticsGameEvent(701, "%s", "OnClick", "%lls", "PlayerCenterNicknameEditBtn")
end

function PlayerCenterDataEditPage1Gender_OnClick()
  getglobal("ZoneEditGender"):Show()
  statisticsGameEvent(701, "%s", "OnClick", "%lls", "PlayerCenterGenderEditBtn")
end

function TemplateZoneListItem_OnClick(id)
  print("TemplateZoneListItem_OnClick:")
  if id then
  else
    id = this:GetClientID()
  end
  print("id = " .. id)
  local btnname = this:GetName()
  if string.find(btnname, "Priority") then
    print("Priority:")
    WWW_setZoneFirstUI(id)
  elseif string.find(btnname, "CommentAuth") then
    print("CommentAuth:")
    local auth_rep_list = {
      0,
      1,
      2,
      3
    }
    local auth_rep = auth_rep_list[id]
    print("auth_rep:", auth_rep)
    m_ZoneDynamicMgrParam:SetPostingAuth(true, "rep", auth_rep)
    PlayerCenterDataEditPage2CommentAuthList_OnClick()
  elseif string.find(btnname, "SeeAuth") then
    print("SeeAuth:")
    local auth_see_list = {
      0,
      1,
      2,
      3
    }
    local auth_see = auth_see_list[id]
    print("auth_see:", auth_see)
    m_ZoneDynamicMgrParam:SetPostingAuth(true, "see", auth_see)
    PlayerCenterDataEditPage2SeeAuthList_OnClick()
  elseif string.find(btnname, "SkinAuth") then
    print("SkinAuth:")
    local auth_skin_list = {
      0,
      1,
      2
    }
    local auth_skin = auth_skin_list[id] or 0
    print("auth_skin:", auth_skin)
    WWW_setPlayerSkinAuth(auth_skin)
    PlayerCenterDataEditPage2SkinAuthList_OnClick()
  elseif string.find(btnname, "Gender") then
    print("Gender:")
    if t_exhibition.gender_select == id then
    else
      t_exhibition.gender_select = id
      WWW_setPlayerGender(t_exhibition.gender_select)
    end
    PlayerCenterDataEditPage1GenderBtn_OnClick()
  else
    if string.find(btnname, "ShowCountry") then
      print("ShowCountry:", id == 1 and GetS(4151) or GetS(4150))
      WWW_setPlayerShowCountry(id)
      PlayerCenterDataEditPage2ShowCountryList_OnClick()
    else
    end
  end
end

function WWW_setPlayerShowCountry(id)
  local show_country_list = {0, 1}
  local show_country = show_country_list[id]
  
  local function callback(ret)
    print("WWW_setPlayerShowCountry ret:", ret)
    t_exhibition.auth_show_country = show_country
    UpdateShowCountrySelectUI(id)
    ShowAreaFlagView()
  end
  
  AreaFlagMgr:SetPlayerCenterCountryState(show_country, callback)
end

function UpdateShowCountrySelectUI(id)
  local text = GetS(CountryNameIds[id])
  local textName = getglobal("PlayerCenterDataEditPage2ShowCountryListName")
  if textName then
    textName:SetText(text or "")
  end
end

function PlayerCenterDataEditPage2ShowCountryList_OnClick()
  local box = getglobal("PlayerCenterDataEditPage2ShowCountryListBox")
  local down = getglobal("PlayerCenterDataEditPage2ShowCountryListDown")
  local up = getglobal("PlayerCenterDataEditPage2ShowCountryListUp")
  local DataEditFrame = "PlayerCenterDataEdit"
  local PlaneName = DataEditFrame .. "Plane"
  local editPage1Name = DataEditFrame .. "Page1"
  local editPage2Name = DataEditFrame .. "Page2"
  local editPage3Name = DataEditFrame .. "Page3"
  if box:IsShown() then
    box:Hide()
    down:Show()
    up:Hide()
  else
    box:Show()
    down:Hide()
    up:Show()
    if getglobal("PlayerCenterDataEditPage2CommentAuthListBox"):IsShown() then
      PlayerCenterDataEditPage2CommentAuthList_OnClick()
    end
    if getglobal("PlayerCenterDataEditPage1GenderList"):IsShown() then
      PlayerCenterDataEditPage1GenderBtn_OnClick()
    end
    if getglobal("PlayerCenterDataEditPage2SeeAuthListBox"):IsShown() then
      PlayerCenterDataEditPage2SeeAuthList_OnClick()
    end
  end
end

function WWW_setPlayerSkinAuth(auth_skin)
  local function callback(data)
    print("setPlayerSkinAuth_callback:")
    
    local ret = data.ret
    print(ret)
    if ret == 0 then
      print("\232\174\190\231\189\174\231\148\168\230\136\183\228\184\170\230\128\167\230\144\173\233\133\141\230\157\131\233\153\144\230\136\144\229\138\159:")
      t_exhibition.auth_skin = tonumber(data.display or 0)
      ZoneUpdateRepAndSeeUIState()
    else
      print("\232\174\190\231\189\174\231\148\168\230\136\183\228\184\170\230\128\167\230\144\173\233\133\141\230\157\131\233\153\144\229\164\177\232\180\165:")
    end
  end
  
  print("WWW_setPlayerSkinAuth:")
  if t_exhibition.net_ok then
    local url_ = g_http_root_map .. "miniw/profile?act=setProfile&display=" .. auth_skin .. "&" .. http_getS1Map()
    Log(url_)
    ns_http.func.rpc(url_, callback, nil, nil, true)
    t_exhibition.self_data_dirty = true
    t_exhibition.first_ui_select = first_ui
  else
  end
end

function WWW_setZoneFirstUI(first_ui)
  print("WWW_setZoneFirstUI: first_ui = " .. first_ui)
  if t_exhibition.net_ok then
    local url_ = g_http_root_map .. "miniw/profile?act=setProfile&first_ui=" .. first_ui .. "&" .. http_getS1Map()
    Log(url_)
    ns_http.func.rpc(url_, WWW_setZoneFirstUI_cb, nil, nil, true)
    t_exhibition.self_data_dirty = true
    t_exhibition.first_ui_select = first_ui
  else
  end
end

function WWW_setZoneFirstUI_cb(ret_)
  print("call WWW_setZoneFirstUI_cb")
  if ret_ and ret_.ret then
    if ret_.ret == 0 then
      t_exhibition.first_ui = t_exhibition.first_ui_select
      ShowGameTips(GetS(20527))
      PlayerCenter_SetFirstUI()
    end
  else
    print("ERROR: ret=nil")
  end
end

function PlayerCenter_SetFirstUI()
  local nameIds = {
    20524,
    20525,
    20526,
    20593
  }
  local txt = t_exhibition.first_ui and nameIds[t_exhibition.first_ui] and GetS(nameIds[t_exhibition.first_ui])
end

function ZoneGetRepandSeeAuthState()
  print("ZoneGetRepandSeeAuthState:")
  if ns_version.proxy_url then
    local function callback(ret)
      print("authstate_callback:")
      
      print(ret)
      if ret then
        print("\232\142\183\229\143\150\230\157\131\233\153\144\231\138\182\230\128\129\230\136\144\229\138\159:")
        t_exhibition.auth_rep = ret.auth_rep or 2
        t_exhibition.auth_see = ret.auth_see or 0
        ZoneUpdateRepAndSeeUIState()
      else
        print("\232\142\183\229\143\150\230\157\131\233\153\144\231\138\182\230\128\129\229\164\177\232\180\165:")
      end
    end
    
    local url = ns_version.proxy_url .. "/miniw/posting?act=getPostingPlayerInfo" .. "&" .. http_getS2Act("posting")
    ShowLoadLoopFrame(true, "file:playercenter_new -- func:ZoneGetRepandSeeAuthState")
    ns_http.func.rpc(url, callback, nil, nil, true)
  end
end

function ZoneGetPlayerProfile()
  local uin = t_exhibition.uin
  local url = g_http_root_map .. "miniw/profile?act=getProfile&op_uin=" .. uin .. "&" .. http_getS1Map()
  ShowLoadLoopFrame(true, "file:ZoneGetPlayerProfile -- func:getProfile")
  
  local function callback(data)
    ShowLoadLoopFrame(false)
    if data and data.ret == 0 then
      print("\232\175\183\230\177\130\231\142\169\229\174\182profile\230\136\144\229\138\159:")
      local profile = data.profile or {}
      local permission = profile.permission or {}
      t_exhibition.auth_skin = tonumber(permission.display or 0)
      t_exhibition.auth_show_country = tonumber(profile.show_country)
    else
      print("\232\175\183\230\177\130\231\142\169\229\174\182profile\229\164\177\232\180\165:")
    end
  end
  
  ns_http.func.rpc(url, callback, nil, nil, true)
end

function ZoneUpdateRepAndSeeUIState()
  print("ZoneUpdateRepAndSeeUIState:")
  local auth_rep = t_exhibition.auth_rep
  local auth_see = t_exhibition.auth_see
  local auth_skin = t_exhibition.auth_skin
  local auth_show_country = t_exhibition.auth_show_country or 1
  local repTxt = GetS(RepNameIds[auth_rep + 1])
  local seeTxt = GetS(SeeNameIds[auth_see + 1])
  local skinTxt = GetS(SkinNameIds[auth_skin + 1])
  local showCountryTxt = GetS(CountryNameIds[auth_show_country + 1])
  local rep = getglobal("PlayerCenterDataEditPage2CommentAuthListName")
  local see = getglobal("PlayerCenterDataEditPage2SeeAuthListName")
  local skin = getglobal("PlayerCenterDataEditPage2SkinAuthListName")
  local show_country = getglobal("PlayerCenterDataEditPage2ShowCountryListName")
  rep:SetText(repTxt)
  see:SetText(seeTxt)
  skin:SetText(skinTxt)
  show_country:SetText(showCountryTxt)
end

function PlayerCenterDataEditPage2CommentAuthList_OnClick()
  local box = getglobal("PlayerCenterDataEditPage2CommentAuthListBox")
  local down = getglobal("PlayerCenterDataEditPage2CommentAuthListDown")
  local up = getglobal("PlayerCenterDataEditPage2CommentAuthListUp")
  standReportEvent("7", "PERSONAL_INFO_SETTINGS", "UpdatesReplyLimit", "click")
  if box:IsShown() then
    box:Hide()
    down:Show()
    up:Hide()
  else
    box:Show()
    down:Hide()
    up:Show()
    if getglobal("PlayerCenterDataEditPage2SeeAuthListBox"):IsShown() then
      PlayerCenterDataEditPage2SeeAuthList_OnClick()
    end
    if getglobal("PlayerCenterDataEditPage1GenderList"):IsShown() then
      PlayerCenterDataEditPage1GenderBtn_OnClick()
    end
    if getglobal("PlayerCenterDataEditPage2SkinAuthListBox"):IsShown() then
      PlayerCenterDataEditPage2SkinAuthList_OnClick()
    end
    if getglobal("PlayerCenterDataEditPage2ShowCountryListBox"):IsShown() then
      PlayerCenterDataEditPage2ShowCountryList_OnClick()
    end
  end
end

function PlayerCenterDataEditPage2SeeAuthList_OnClick()
  local box = getglobal("PlayerCenterDataEditPage2SeeAuthListBox")
  local down = getglobal("PlayerCenterDataEditPage2SeeAuthListDown")
  local up = getglobal("PlayerCenterDataEditPage2SeeAuthListUp")
  standReportEvent("7", "PERSONAL_INFO_SETTINGS", "UpdatesViewLimit", "click")
  local DataEditFrame = "PlayerCenterDataEdit"
  local PlaneName = DataEditFrame .. "Plane"
  local editPage1Name = DataEditFrame .. "Page1"
  local editPage2Name = DataEditFrame .. "Page2"
  local editPage3Name = DataEditFrame .. "Page3"
  if box:IsShown() then
    box:Hide()
    down:Show()
    up:Hide()
  else
    box:Show()
    down:Hide()
    up:Show()
    if getglobal("PlayerCenterDataEditPage2CommentAuthListBox"):IsShown() then
      PlayerCenterDataEditPage2CommentAuthList_OnClick()
    end
    if getglobal("PlayerCenterDataEditPage1GenderList"):IsShown() then
      PlayerCenterDataEditPage1GenderBtn_OnClick()
    end
    if getglobal("PlayerCenterDataEditPage2SkinAuthListBox"):IsShown() then
      PlayerCenterDataEditPage2SkinAuthList_OnClick()
    end
    if getglobal("PlayerCenterDataEditPage2ShowCountryListBox"):IsShown() then
      PlayerCenterDataEditPage2ShowCountryList_OnClick()
    end
  end
end

function PlayerCenterDataEditPage2SkinAuthList_OnClick()
  local box = getglobal("PlayerCenterDataEditPage2SkinAuthListBox")
  local down = getglobal("PlayerCenterDataEditPage2SkinAuthListDown")
  local up = getglobal("PlayerCenterDataEditPage2SkinAuthListUp")
  local DataEditFrame = "PlayerCenterDataEdit"
  local PlaneName = DataEditFrame .. "Plane"
  local editPage1Name = DataEditFrame .. "Page1"
  local editPage2Name = DataEditFrame .. "Page2"
  local editPage3Name = DataEditFrame .. "Page3"
  if box:IsShown() then
    box:Hide()
    down:Show()
    up:Hide()
  else
    box:Show()
    down:Hide()
    up:Show()
    if getglobal("PlayerCenterDataEditPage2CommentAuthListBox"):IsShown() then
      PlayerCenterDataEditPage2CommentAuthList_OnClick()
    end
    if getglobal("PlayerCenterDataEditPage1GenderList"):IsShown() then
      PlayerCenterDataEditPage1GenderBtn_OnClick()
    end
    if getglobal("PlayerCenterDataEditPage2SeeAuthListBox"):IsShown() then
      PlayerCenterDataEditPage2SeeAuthList_OnClick()
    end
    if getglobal("PlayerCenterDataEditPage2ShowCountryListBox"):IsShown() then
      PlayerCenterDataEditPage2ShowCountryList_OnClick()
    end
  end
end

function PlayerCenterDataEditPage1GenderBtn_OnClick()
  local box = getglobal("PlayerCenterDataEditPage1GenderList")
  local down = getglobal("PlayerCenterDataEditPage1GenderDown")
  local up = getglobal("PlayerCenterDataEditPage1GenderUp")
  local listBkg = getglobal("PlayerCenterDataEditPage1GenderListBkg")
  local page2 = getglobal("PlayerCenterDataEditPage2")
  standReportEvent("7", "PERSONAL_INFO_SETTINGS", "Gender", "click")
  if box:IsShown() then
    box:Hide()
    down:Show()
    up:Hide()
    listBkg:Hide()
    page2:SetPoint("top", "PlayerCenterDataEditPage1", "bottom", 0, 10)
  else
    box:Show()
    down:Hide()
    up:Show()
    listBkg:Show()
    page2:SetPoint("top", "PlayerCenterDataEditPage1", "bottom", 0, 60)
  end
end

function ZoneLoadHeadFrameConfig()
  print("ZoneLoadHeadFrameConfig:")
  if not g_heads_frame_config then
    g_heads_frame_config = {}
    g_heads_frame_config_map = loadwwwcache("res.HeadFrameDef")
    g_heads_frame_config_map[1] = {
      FrameID = 1,
      ItemID = 1,
      StringID = 5300,
      Group = 1
    }
    for k, v in pairs(g_heads_frame_config_map) do
      if v.ItemID == v.FrameID then
        table.insert(g_heads_frame_config, v)
      end
    end
    
    local function comps_(a, b)
      return a.FrameID < b.FrameID
    end
    
    table.sort(g_heads_frame_config, comps_)
  end
end

function ZoneHeadEdit_OnLoad()
  print("ZoneHeadEdit_OnLoad:")
  local createCount = t_exhibition.head_max
  local type_name = "Button"
  local template_name = "ZoneHeadFrameTemplate"
  local parent_name = "ZoneHeadEditBox"
  for i = 1, createCount do
    local name = "ZoneHeadEditHeadFrame" .. i
    local item = UIFrameMgr:CreateFrameByTemplate(type_name, name, template_name, parent_name)
    if item then
      item:Hide()
      item:SetClientID(i)
    end
  end
end

function ZoneHeadEdit_OnShow()
  print("ZoneHeadEdit_OnShow:")
  getglobal("ZoneHeadEditTitleFrameName"):SetText(GetS(3489))
  ZoneLoadHeadFrameConfig()
  ZoneHeadEditChannel_OnClick(1)
  getglobal("ZoneHeadEditChannel1"):Checked()
  local x_, y_ = 0, 0
  local boxUI = "ZoneHeadEditBox"
  local planeUI = boxUI .. "Plane"
  local row = 1
  for i = 1, #t_exhibition.head_select do
    x_ = x_ + 1
    if 6 < x_ then
      x_ = 1
      y_ = y_ + 1
      row = row + 1
    end
    if planeUI then
      if getglobal("ZoneHeadEditHeadFrame" .. i) then
        getglobal("ZoneHeadEditHeadFrame" .. i):SetPoint("topleft", planeUI, "topleft", (x_ - 1) * 107, y_ * 100)
      else
        print("[\229\164\180\229\131\143\230\161\134\233\148\153\232\175\175\229\177\149\231\164\186]-ZoneHeadEditHeadFrame" .. i .. " is nil")
      end
    else
      print("[\229\164\180\229\131\143\230\161\134\233\148\153\232\175\175\229\177\149\231\164\186]-planeUI is nil")
    end
  end
  local totalH = row * 100 + 20
  totalH = math.max(getglobal(boxUI):GetHeight(), totalH)
  getglobal(planeUI):SetHeight(totalH)
end

function ZoneHeadEditChannel_OnClick(num_)
  Log("call ZoneHeadEditChannel_OnClick=" .. num_)
  t_exhibition.playerinfo.head_frame_id_select = t_exhibition.playerinfo.head_frame_id
  for i = 1, 3 do
    if i == num_ then
      getglobal("ZoneHeadEditChannel" .. i):Disable()
      getglobal("ZoneHeadEditChannel" .. i):SetGray(false)
      ZoneShowAllHeadByType(i)
    else
      getglobal("ZoneHeadEditChannel" .. i):Enable()
      getglobal("ZoneHeadEditChannel" .. i):DisChecked()
    end
  end
end

local function ZoneSortHeadFrameByOpenType(it1, it2)
  print("ZoneSortHeadFrameByOpenType:")
  if nil == it1 or nil == it2 then
    return false
  end
  local open1, left1 = func_has_opened_head_frames(it1.FrameID)
  local open2, left1 = func_has_opened_head_frames(it2.FrameID)
  print(open1, open2)
  if open1 > open2 then
    return true
  end
  if open1 < open2 then
    return false
  end
  if it1.FrameID > it2.FrameID then
    return true
  end
  if it1.FrameID < it2.FrameID then
    return false
  end
  return false
end

function ZoneShowAllHeadByType(type_)
  print("ZoneShowAllHeadByType: type_ = " .. type_)
  t_exhibition.head_select_type = type_
  t_exhibition.head_select = {}
  
  local function is_no_hide_(v)
    local beginTime = 0
    if 0 >= func_has_opened_head_frames(v.FrameID) then
      if v.BeginTime and type(v.BeginTime) == "number" then
        beginTime = v.BeginTime
      end
      if beginTime <= AccountManager:getSvrTime() then
        if v.HideType and v.HideType == 1 then
          return false
        end
      else
        return false
      end
    end
    return true
  end
  
  for k, v in ipairs(g_heads_frame_config) do
    if type_ == 1 then
      if is_no_hide_(v) then
        table.insert(t_exhibition.head_select, v)
      end
    elseif type_ == v.Group and is_no_hide_(v) then
      table.insert(t_exhibition.head_select, v)
    end
  end
  if t_exhibition.head_select then
    table.sort(t_exhibition.head_select, ZoneSortHeadFrameByOpenType)
  end
  for i = 1, t_exhibition.head_max do
    if t_exhibition.head_select[i] then
      getglobal("ZoneHeadEditHeadFrame" .. i):Show()
      local icon_ = getglobal("ZoneHeadEditHeadFrame" .. i .. "Frame")
      icon_:SetTexture(HeadFrameCtrl:getTexPath(t_exhibition.head_select[i].FrameID))
      icon_:Show()
      local locker_ = getglobal("ZoneHeadEditHeadFrame" .. i .. "Lock")
      local temp_ = getglobal("ZoneHeadEditHeadFrame" .. i .. "Temp")
      temp_:Hide()
      local open_, left_ = func_has_opened_head_frames(t_exhibition.head_select[i].FrameID)
      Log("head_frame open=" .. open_ .. ", left=" .. left_ .. ", for " .. t_exhibition.head_select[i].FrameID)
      if 0 < open_ then
        locker_:Hide()
        if 0 < left_ then
          temp_:Show()
        end
      else
        locker_:Show()
      end
    else
      getglobal("ZoneHeadEditHeadFrame" .. i):Hide()
    end
    if t_exhibition.head_select[i] and t_exhibition.head_select[i].FrameID == t_exhibition.playerinfo.head_frame_id_select then
      getglobal("ZoneHeadEditHeadFrame" .. i .. "Head"):Show()
    else
      getglobal("ZoneHeadEditHeadFrame" .. i .. "Head"):Hide()
    end
  end
end

function func_has_opened_head_frames(head_id_)
  if head_id_ == 1 then
    return 3, 0
  elseif t_exhibition.playerinfo.head_frames and t_exhibition.playerinfo.head_frames[head_id_] then
    return 3, 0
  elseif t_exhibition.playerinfo.head_frames_temp and t_exhibition.playerinfo.head_frames_temp[head_id_] then
    local t_ = t_exhibition.playerinfo.head_frames_temp[head_id_].t or 0
    local left_ = t_exhibition.playerinfo.head_frames_temp[head_id_].left or 0
    local s_time_ = getServerNow()
    local left_ = t_ + left_ - s_time_
    if 0 < left_ then
      return 1, left_
    end
  end
  return 0, 0
end

function ZoneHeadFrameTemplate_OnClick()
  local id = this:GetClientID()
  if id == 0 then
    Log("call ZoneHeadFrameTemplate_OnClick=0, normal ignore.")
  elseif t_exhibition.head_select and t_exhibition.head_select[id] then
    if t_exhibition.playerinfo.head_frame_id_select ~= t_exhibition.head_select[id].FrameID then
      Log("call ZoneHeadFrameTemplate_OnClick=" .. id .. ", head=" .. t_exhibition.head_select[id].FrameID)
      t_exhibition.playerinfo.head_frame_id_select = t_exhibition.head_select[id].FrameID
      ZoneShowAllHeadByType(t_exhibition.head_select_type)
    end
    local info_ = g_heads_frame_config_map[t_exhibition.playerinfo.head_frame_id_select]
    if info_ and info_.StringID then
      local tips1_ = getglobal("ZoneHeadEditTips1")
      if info_.StringID == 5300 then
        tips1_:SetText(GetS(5300))
      else
        local itemDef = ItemDefCsv:get(info_.FrameID)
        if itemDef then
          tips1_:SetText(tostring(itemDef.Name) .. ": " .. tostring(itemDef.GetWay))
        else
          tips1_:SetText("")
        end
      end
      tips1_:Show()
      local tips2_ = getglobal("ZoneHeadEditTips2")
      local open_, left_ = func_has_opened_head_frames(t_exhibition.playerinfo.head_frame_id_select)
      if 0 < left_ then
        local day = math.floor(left_ / 86400)
        local hour = math.floor(left_ % 86400 / 3600)
        local left_text_ = GetS(3179) .. ":" .. day .. GetS(3118) .. hour .. GetS(4088)
        tips2_:Show()
        tips2_:SetText(left_text_)
      else
        tips2_:Hide()
      end
    end
  end
end

function resetAllHead()
  if not m_NewPlayerCenterParam then
    return
  end
  if m_NewPlayerCenterParam.m_bIsNew then
    if not t_exhibition then
      print("[\232\174\190\231\189\174\229\164\180\229\131\143]resetAllHead-not t_exhibition")
      return
    end
    if not t_exhibition.playerinfo then
      print("[\232\174\190\231\189\174\229\164\180\229\131\143]resetAllHead-not t_exhibition.playerinfo")
      return
    end
    if not t_exhibition.playerinfo.headIndexFile then
      print("[\232\174\190\231\189\174\229\164\180\229\131\143]resetAllHead-not t_exhibition.playerinfo.headIndexFile")
      return
    end
    print("[\232\174\190\231\189\174\229\164\180\229\131\143]resetAllHead:", gDebugTraceback())
    local file_name_ = t_exhibition.playerinfo.headIndexFile
    if file_name_ then
      print("file_name_:" .. file_name_)
      if IsLookSelf() then
        print("lookSelf:")
        ResetMiniLobbyRoleInfoIcon()
        HeadCtrl:SetMiniwMainHead(getglobal("PlayerExhibitionCenterRoleInfoHeadIcon"))
        HeadCtrl:CurrentHeadIcon("PlayerExhibitionCenterRoleInfoHeadIcon")
      elseif t_exhibition:CheckProfileBlackStat(ns_playercenter.uin) then
        local headIcon = GetMiniLobbyRoleInfoIconFrame()
        if headIcon then
          headIcon:SetTextureCentrally("ui/snap_jubao.png")
        end
      end
      getglobal("ZoneHeadEdit")
      getglobal("ZoneHeadEditHead"):Show()
      if file_name_ and string.find(file_name_, "data/http/") then
        getglobal("ZoneHeadEditHead"):SetTexture(file_name_)
        showPicNoStretch("ZoneHeadEditHead")
      else
        HeadCtrl:CurrentHeadIcon("ZoneHeadEditHead")
      end
      getglobal("PlayerCenterDataEditPage1HeadBtnHead"):Show()
      HeadCtrl:CurrentHeadIcon("PlayerCenterDataEditPage1HeadBtnHead")
    end
  else
  end
end

function ZoneHeadEditConfirm_OnClick()
  Log("call ZoneHeadEditConfirm_OnClick, id=" .. t_exhibition.playerinfo.head_frame_id_select)
  if t_exhibition.playerinfo.head_frame_id_select == t_exhibition.playerinfo.head_frame_id then
    Log("same headframe")
    ShowGameTips(GetS(5298))
    return
  end
  local select_ = g_heads_frame_config_map[t_exhibition.playerinfo.head_frame_id_select]
  if select_ then
    if func_has_opened_head_frames(t_exhibition.playerinfo.head_frame_id_select) > 0 then
      Log("has open")
      HeadFrameCtrl:SetHeadFrameId(t_exhibition.playerinfo.head_frame_id_select)
    else
      Log("not open")
      ShowGameTips(GetS(5299))
      return
    end
    WWW_setPlayerFrameId(t_exhibition.playerinfo.head_frame_id_select)
    if select_.FrameID ~= 1 then
      local itemDef = ItemDefCsv:get(select_.ItemID)
      local open_, left_ = func_has_opened_head_frames(select_.FrameID)
      if 0 < open_ then
        local timeType = 0 < left_ and 2 or 1
        statisticsGameEvent(62004, "%d", select_.FrameID, "%lls", itemDef.Name, "%d", timeType, "%d", 2)
      end
    end
    getglobal("ZoneHeadEdit"):Hide()
  else
    Log("error: no this id")
  end
end

function WWW_setPlayerFrameId(head_frame_id_)
  print("WWW_setPlayerFrameId:")
  if t_exhibition.net_ok then
    local url_ = g_http_root_map .. "miniw/profile?act=setProfile&head_frame_id=" .. head_frame_id_ .. "&" .. http_getS1Map()
    Log(url_)
    ns_http.func.rpc(url_, WWW_setPlayerFrameId_cb, nil, nil, true)
    t_exhibition.self_data_dirty = true
  else
  end
end

function WWW_setPlayerFrameId_cb(ret_)
  print("call WWW_setPlayerFrameId_cb")
  if ret_ and ret_.ret then
    if ret_.ret == 0 then
      t_exhibition.playerinfo.head_frame_id = t_exhibition.playerinfo.head_frame_id_select
      if t_exhibition:isLookSelf() then
        setkv("head_frame_id_cache", t_exhibition.playerinfo.head_frame_id)
        if ns_playercenter.server_ret_pool then
          local playerCache = ns_playercenter.server_ret_pool[AccountManager:getUin()]
          if playerCache then
            local profile = playerCache.profile
            if profile and profile.head_frame_id then
              profile.head_frame_id = t_exhibition.playerinfo.head_frame_id
              print("WWW_setPlayerFrameId_cb \232\174\190\231\189\174\229\164\180\229\131\143\230\161\134-\230\155\180\230\150\176 profile \231\188\147\229\173\152 head_frame_id=", profile.head_frame_id)
              setkv("head_frame_id", profile.head_frame_id)
            end
          end
        end
      end
      zone_refresh_ui()
      ShowGameTips(GetS(5297))
    else
    end
  else
    Log("ERROR: ret=nil")
  end
end

function changeHeadFrameTxtPic(head_frame_id_, pic_)
  Log("call changeHeadFrameTxtPic = " .. head_frame_id_)
  local pic_obj_ = getglobal(pic_)
  if pic_obj_ then
    pic_obj_:SetTexture(HeadFrameCtrl:getTexPath(head_frame_id_))
  end
end

function zone_refresh_ui()
  print("zone_refresh_ui:")
  changeGenderTxtPic(t_exhibition.playerinfo.gender, "PlayerCenterDataEditPage1GenderPic", "PlayerCenterDataEditPage1GenderName")
  changeGenderTxtPic(t_exhibition.playerinfo.gender, "PlayerExhibitionCenterRoleInfoGender")
  HeadFrameCtrl:SetPlayerheadFrame("PlayerExhibitionCenterRoleInfoHead", t_exhibition.playerinfo.head_frame_id)
  HeadFrameCtrl:SetPlayerheadFrame("ExhibitionInfoPage1AhutorCommentHead", t_exhibition.playerinfo.head_frame_id)
  HeadFrameCtrl:SetPlayerheadFrameName("PlayerCenterDataEditPage1HeadBtnFrame", t_exhibition.playerinfo.head_frame_id)
  if t_exhibition:isLookSelf() then
    HeadFrameCtrl:SetPlayerheadFrame(GetMiniLobbyRoleInfoHeadFrameName(), t_exhibition.playerinfo.head_frame_id)
  end
  PlayerCenter_SetFirstUI()
  ZoneUpdateRepAndSeeUIState()
  getglobal("PlayerCenterDataEditPage1NickNameName"):SetText(t_exhibition.playerinfo.NickName)
  setPlayerHeadByUrl(t_exhibition.playerinfo.head_url)
  if IsLookSelf() then
    Zone_resetUploadHead()
  end
end

function Zone_resetUploadHead()
  print("Zone_resetUploadHead:")
  if t_exhibition.head_unlock == 1 then
    getglobal("ZoneHeadEditUploadBtnText"):SetText(GetS(3470))
    getglobal("ZoneHeadEditUploadBtn"):Hide()
    getglobal("ZoneHeadEditChangeHeadBtn"):Show()
    getglobal("ZoneHeadEditDelHeadBtn"):Show()
  else
    getglobal("ZoneHeadEditUploadBtnText"):SetText(GetS(4771))
    getglobal("ZoneHeadEditUploadBtn"):Show()
    getglobal("ZoneHeadEditChangeHeadBtn"):Hide()
    getglobal("ZoneHeadEditDelHeadBtn"):Hide()
  end
end

function CheckBeforeEditHeadImage(discard_upload_check)
  if ns_data.IsGameFunctionProhibited("u", 10579, 10580) then
    return
  end
  if IsLookSelf() then
  else
    return
  end
  if t_exhibition.close_upload == 1 and not discard_upload_check then
    ShowGameTips(GetS(3479), 3)
    return
  end
  if IsProtectMode() then
    ShowGameTips(GetS(4842), 3)
    return
  end
  if t_exhibition.head_unlock == 0 then
    beginUnlockHead(1)
    return
  end
  return true
end

function ZoneHeadEditUploadHeadBtn_OnClick()
  Log("call ZoneHeadEditUploadHeadBtn_OnClick")
  if not CheckBeforeEditHeadImage() then
    return
  end
  local head_path_ = getkv("head_pic_cache")
  Log("head_path_=" .. (head_path_ or "nil"))
  if head_path_ and 0 < #head_path_ and gFunc_isStdioFileExist(head_path_) then
    PlayerCenterFrameHeadChange_OnClick(0)
  else
    private_upload_head()
  end
end

function ZoneHeadEditChangeHeadBtn_OnClick()
  if not CheckBeforeEditHeadImage() then
    return
  end
  local head_path_ = getkv("head_pic_cache")
  Log("head_path_=" .. (head_path_ or "nil"))
  if head_path_ and 0 < #head_path_ and gFunc_isStdioFileExist(head_path_) then
    PlayerCenterFrameHeadChange_OnClick(1)
  else
    private_upload_head()
  end
end

function ZoneHeadEditDelHeadBtn_OnClick()
  if not CheckBeforeEditHeadImage(1) then
    return
  end
  local file_name_ = t_exhibition.playerinfo.headIndexFile
  if file_name_ and string.find(file_name_, "data/http/") then
  else
    ShowGameTips(GetS(25301))
    return
  end
  PlayerCenterFrameHeadChange_OnClick(2)
end

function PlayerCenterFrameHeadChange_OnClick(act_)
  Log("call PlayerCenterFrameHeadChange_OnClick, act=" .. act_)
  if t_exhibition:isLookSelf() then
  else
    return
  end
  if act_ == 0 then
    getglobal("PlayerCenterFrameHeadChange"):Show()
  elseif act_ == 1 then
    private_upload_head()
    getglobal("PlayerCenterFrameHeadChange"):Hide()
  elseif act_ == 2 then
    private_remove_head()
    getglobal("PlayerCenterFrameHeadChange"):Hide()
  else
    getglobal("PlayerCenterFrameHeadChange"):Hide()
  end
end

function PlayerCenterFrame_dataChange(value)
  if value == 2 then
    t_exhibition.playerinfo.NickName = AccountManager:getNickName()
    t_exhibition.self_data_dirty = true
    getglobal("PlayerCenterDataEditPage1NickNameName"):SetText(t_exhibition.playerinfo.NickName)
  end
  if GetInst("MainV2Config"):isUseMainV2() then
    local newLobbyUI = GetMainV2LobbyCtrl()
    if newLobbyUI then
      newLobbyUI:updateProfile({
        name = AccountManager:getNickName(),
        uin = AccountManager:getUin()
      })
    end
  end
end

function ZoneEditGender_OnShow()
  ZoneEditGenderSelect_OnClick(t_exhibition.playerinfo.gender)
  getglobal("ZoneEditGenderSelect" .. t_exhibition.playerinfo.gender):Checked()
  t_exhibition.gender_select = t_exhibition.playerinfo.gender
end

function ZoneEditGenderCloseBtn_OnClick()
  getglobal("ZoneEditGender"):Hide()
end

function ZoneEditGenderSelect_OnClick(num_)
  print("ZoneEditGenderSelect_OnClick:num_ = " .. num_)
  for i = 0, 2 do
    if i == num_ then
      getglobal("ZoneEditGenderSelect" .. i):Disable()
      t_exhibition.gender_select = num_
      getglobal("ZoneEditGenderSelect" .. i .. "Tips"):SetTextColor(251, 253, 246)
    else
      getglobal("ZoneEditGenderSelect" .. i):Enable()
      getglobal("ZoneEditGenderSelect" .. i):DisChecked()
      getglobal("ZoneEditGenderSelect" .. i .. "Tips"):SetTextColor(149, 131, 95)
    end
  end
end

function ZoneEditGenderConfirm_OnClick(num_)
  if num_ ~= 1 or t_exhibition.gender_select == t_exhibition.playerinfo.gender then
  else
    WWW_setPlayerGender(t_exhibition.gender_select)
  end
  getglobal("ZoneEditGender"):Hide()
end

function WWW_setPlayerGender(gender_)
  print("WWW_setPlayerGender:")
  if t_exhibition.net_ok then
    local url_ = g_http_root_map .. "miniw/profile?act=setProfile&gender=" .. gender_ .. "&" .. http_getS1Map()
    Log(url_)
    ns_http.func.rpc(url_, WWW_setPlayerGender_cb, nil, nil, true)
    t_exhibition.self_data_dirty = true
  else
  end
end

function WWW_setPlayerGender_cb(ret_)
  Log("call WWW_setPlayerGender_cb")
  if ret_ and ret_.ret then
    if ret_.ret == 0 then
      t_exhibition.playerinfo.gender = t_exhibition.gender_select
      zone_refresh_ui()
    else
    end
  else
    Log("ERROR: ret=nil")
  end
end

function ZoneSetLockIconState()
  local lockIcon = getglobal("PlayerExhibitionCenterLockBtnIcon")
  lockIcon:SetTexUV("icon_lock_open")
  local errcode, info = ZoneGetLockInfo()
  if errcode == ErrorCode.OK and info then
    lockIcon:SetTexUV("icon_lock")
  end
end

function PlayerExhibitionCenterLockBtn_OnClick()
  if AccountManager.role_lock_info then
    standReportEvent("7", "PERSONAL_INFO_HOMEPAGE", "AvatarLock", "click")
    print("have func role_lock_info:")
    local info = AccountManager:role_lock_info()
    print(info)
    if AccountManager:check_role_unlock() then
      ShowGameTips(GetS(20538), 3)
      AccountManager:role_unlock()
      ZoneDetachPlayerCenterUIModel()
      PEC_ShowSkinModel()
    elseif ZoneCheckAvatorPartAllForever() then
      print("all forever:")
      ShowGameTips(GetS(20544), 3)
      AccountManager:role_lock()
      local info = AccountManager:role_lock_info()
      statisticsGameEvent(701, "%s", "OnClick", "%lls", "PlayerCenterLockBtn")
      print("after lock:")
      print(info)
    else
      print("not all forever:")
      ShowGameTips(GetS(20542), 3)
    end
    ZoneSetLockIconState()
  end
end

function ZoneGetLockInfo()
  print("ZoneGetLockInfo:")
  local errcode = 0
  local info
  if AccountManager.role_lock_info then
    if t_exhibition:isLookSelf() then
      info = AccountManager:role_lock_info()
      print("ZoneGetLockInfo self")
    else
      errcode, info = AccountManager:other_role_lock_info(t_exhibition.uin)
      print("ZoneGetLockInfo other")
    end
    if info then
      print("ZoneGetLockInfo", info)
    end
  end
  return errcode, info
end

function PlayerCenterSetBodyInfo(bodyType, bodyId)
  t_exhibition.curBodyInfo = {}
  t_exhibition.curBodyInfo.bodyType = bodyType
  t_exhibition.curBodyInfo.bodyId = bodyId
end

function PlayerCenterGetActorBody()
  local body
  if t_exhibition.curBodyInfo and t_exhibition.curBodyInfo.bodyType > 0 and 0 <= t_exhibition.curBodyInfo.bodyId then
    if t_exhibition.curBodyInfo.bodyType == 1 then
      body = UIActorBodyManager:getRoleBody(t_exhibition.curBodyInfo.bodyId, false)
    elseif t_exhibition.curBodyInfo.bodyType == 2 then
      body = UIActorBodyManager:getSkinBody(t_exhibition.curBodyInfo.bodyId, false)
    elseif t_exhibition.curBodyInfo.bodyType == 3 then
      body = UIActorBodyManager:getAvatarBody(t_exhibition.curBodyInfo.bodyId, false)
    end
  end
  return body
end

function ZoneGetPlayer2Model()
  Log("ZoneGetPlayer2Model:")
  local info
  local errcode = 0
  local player
  errcode, info = ZoneGetLockInfo()
  local myBool = true
  if getglobal("HomeChestFrame"):IsShown() then
    myBool = false
  else
    myBool = true
  end
  local skinModel = 0
  local model = 0
  local seatInfo
  if errcode == ErrorCode.OK and info then
    print("have locked:")
    if info.RoleInfo then
      model = info.RoleInfo.Model
      skinModel = info.RoleInfo.SkinID
      print("model = " .. model)
      print("skinModel = " .. skinModel)
    end
    if info.seat then
      seatInfo = info.seat
    end
    PlayerCenterSetBodyInfo(1, model - 1)
    if 0 < skinModel then
      print("have skinModel:")
      player = UIActorBodyManager:getSkinBody(skinModel, myBool)
      PlayerCenterSetBodyInfo(2, skinModel)
    else
      player = UIActorBodyManager:getRoleBody(model - 1, myBool)
    end
    if seatInfo then
      print("seatInfo = ", seatInfo)
      player = PlayCenterGetAtModel(seatInfo)
      PlayerCenterSetBodyInfo(3, 97)
    end
  else
    print("unlocked:")
    print("t_exhibition.isHost:", t_exhibition.isHost)
    if t_exhibition.isHost then
      skinModel = AccountManager:getRoleSkinModel()
      model = AccountManager:getRoleModel()
      PlayerCenterSetBodyInfo(1, model - 1)
      if 0 < skinModel then
        PlayerCenterSetBodyInfo(2, skinModel)
      end
      seatInfo = GetInst("ShopDataManager"):GetPlayerUsingSeatInfo()
      if seatInfo then
        print("seatInfo = ", seatInfo)
        PlayerCenterSetBodyInfo(3, 99)
        player = Zone_SeatInfoGetAvatarBody(99, seatInfo)
        if seatInfo.scale and player then
          player:setScale(seatInfo.scale)
        end
      elseif 0 < skinModel then
        player = UIActorBodyManager:getSkinBody(skinModel, myBool)
      else
        player = UIActorBodyManager:getRoleBody(model - 1, myBool)
      end
      return player
    else
      local playerInfo = t_exhibition.getPlayerInfo()
      print("playerInfo skinID = ", playerInfo and playerInfo.SkinID)
      print("playerInfo Model = ", playerInfo and playerInfo.Model)
      print("playerInfo HasAvatar = ", playerInfo and playerInfo.HasAvatar)
      if playerInfo and playerInfo.SkinID and playerInfo.Model and 0 < playerInfo.SkinID then
        print("ZoneGetPlayer2Model:SkinID = " .. playerInfo.SkinID .. " model = " .. playerInfo.Model)
        player = GetPlayer2ModelByNum(playerInfo.Model, playerInfo.SkinID)
        PlayerCenterSetBodyInfo(2, playerInfo.SkinID)
      elseif playerInfo and playerInfo.HasAvatar and playerInfo.HasAvatar == 1 then
        local code, info = AccountManager:avatar_other_seat_info(t_exhibition.uin, 0)
        print("ZoneGetPlayer2Model avatar_other_seat_info code,info = ", code, info)
        if code == ErrorCode.OK and info then
          print("ZoneGetPlayer2Model:888:")
          if t_exhibition:CheckProfileBlackStat(t_exhibition.uin) then
            player = UIActorBodyManager:getAvatarBody(98, myBool)
            PlayerCenterSetBodyInfo(3, 98)
          else
            PlayerCenterSetBodyInfo(3, 99)
            player = Zone_SeatInfoGetAvatarBody(99, info, t_exhibition.uin)
          end
          if info and info.scale and player then
            player:setScale(info.scale)
          end
        elseif playerInfo and playerInfo.SkinID and playerInfo.Model and 0 < playerInfo.Model then
          player = GetPlayer2ModelByNum(playerInfo.Model, playerInfo.SkinID)
          PlayerCenterSetBodyInfo(1, playerInfo.Model - 1)
        end
      else
        print("ZoneGetPlayer2Model:000", playerInfo.Model)
        if playerInfo and playerInfo.SkinID and playerInfo.Model and 0 < playerInfo.Model then
          player = GetPlayer2ModelByNum(playerInfo.Model, playerInfo.SkinID)
          PlayerCenterSetBodyInfo(1, playerInfo.Model - 1)
        end
      end
    end
  end
  return player
end

function Zone_SeatInfoGetAvatarBody(seatID, seatInfo, uin)
  print("Zone_SeatInfoGetAvatarBody1", seatID, uin, seatInfo)
  if not seatID or seatID < 0 then
    return nil
  end
  uin = uin or AccountManager:getUin()
  local seatModel = SeatInfoSetCustomBody(seatID, seatInfo, uin, 3)
  return seatModel
end

function ZoneDetachPlayerCenterUIModel()
  print("ZoneDetachPlayerCenterUIModel:")
  local roleview = getglobal(t_exhibition:getModelViewUiName())
  roleview:detachActorBody()
  local seatID = AccountManager:avatar_seat_current()
  UIActorBodyManager:releaseAvatarBody(99)
end

function ZoneCheckAvatorPartAllForever()
  print("ZoneCheckAvatorPartAllForever:")
  local seatInfo = GetInst("ShopDataManager"):GetPlayerUsingSeatInfo()
  if seatInfo then
    print("is avator:")
    if seatInfo and seatInfo.skin then
      print(seatInfo)
      for k, v in pairs(seatInfo.skin) do
        if v and v.skin then
          print("ZoneCheckAvatorPartAllForever:v:")
          print(v)
          if v.skin.ExpireTime then
            if v.skin.ExpireTime == -1 then
              print("ZoneCheckAvatorPartAllForever:111")
            else
              print("ZoneCheckAvatorPartAllForever:222")
              return false
            end
          else
            print("ZoneCheckAvatorPartAllForever:333")
          end
        end
      end
      print("ZoneCheckAvatorPartAllForever:444")
      return true
    end
    print("ZoneCheckAvatorPartAllForever:555")
    return false
  else
    print("not avator:")
    local skinModel = AccountManager:getRoleSkinModel()
    local model = AccountManager:getRoleModel()
    if skinModel and 0 < skinModel then
      local time = AccountManager:getAccountData():getSkinTime(skinModel)
      print("time = " .. time)
      if time < 0 then
        return true
      else
        return false
      end
    else
      return true
    end
  end
end

function ZoneIsCurModeIsAvator()
  print("ZoneIsCurModeIsAvator:")
  local errcode = 0
  local info
  errcode, info = ZoneGetLockInfo()
  if errcode == ErrorCode.OK and info then
    print("ZoneIsCurModeIsAvator:111")
    if info.seat then
      seatInfo = info.seat
      print("ZoneIsCurModeIsAvator:222")
      return true
    end
  else
    print("ZoneIsCurModeIsAvator:333")
    if t_exhibition:isLookSelf() then
      local seatInfo = GetInst("ShopDataManager"):GetPlayerUsingSeatInfo()
      if seatInfo then
        print("ZoneIsCurModeIsAvator:444")
        return true
      end
    else
      print("ZoneIsCurModeIsAvator:666")
      local code, info = AccountManager:avatar_other_seat_info(t_exhibition.uin, 0)
      if code == ErrorCode.OK and info then
        return true
      else
        return false
      end
    end
  end
  print("ZoneIsCurModeIsAvator:555")
  return false
end

function GetZoneDynamicMgrParam()
  return m_ZoneDynamicMgrParam
end

function FriendDynamicFrameReportBtn_OnClick()
  InformControl:ClearAllInformInfo()
  local text = GetS(10517) .. "#c1ec832" .. GetS(10557) .. "#n"
  local op_uin, pid
  if string.find(this:GetParentFrame():GetName(), "FriendDynamicFrame") ~= nil then
    pid = m_ZoneDynamicMgrParam:GetPid()
  elseif string.find(this:GetParentFrame():GetName(), "ExhibitionInfoPage") ~= nil then
    local id = this:GetParentFrame():GetClientID()
    pid = m_ZoneDynamicMgrParam:GetPid(id)
  end
  if pid then
    op_uin = m_ZoneDynamicMgrParam:ParseUinByPid(pid)
  else
    return
  end
  if op_uin == nil then
    return
  end
  if m_ZoneDynamicMgrParam.curDynamicDetail and m_ZoneDynamicMgrParam.curDynamicDetail.black_stat then
    local black_stat = m_ZoneDynamicMgrParam.curDynamicDetail.black_stat
    if black_stat == 1 or black_stat == 2 then
      ShowGameTipsWithoutFilter(GetS(10574))
      return
    end
  end
  InformControl:AddInformInfo(107, op_uin, nil, nil, text):SetPid(pid):Enqueue()
end

function FriendDynamicFrameReplyBoxItem_OnClick()
  local id = this:GetClientID()
  local pid, op_uin, op_create_time, list = m_ZoneDynamicMgrParam:GetReportCommentInfo(id)
  local myUin = AccountManager:getUin()
  local isMyReply = false
  if myUin == tonumber(op_uin) and myUin ~= list.pid_uin then
    return
  elseif myUin == tonumber(op_uin) then
    isMyReply = true
  end
  local black_stat = m_ZoneDynamicMgrParam:CheckReportCommentState(id)
  if black_stat == 1 or black_stat == 2 then
    ShowGameTipsWithoutFilter(GetS(10573), 3)
    return
  end
  local frame_func = getglobal("FriendDynamicFrameCommentFunc")
  local btn_ReplyBtn = getglobal("FriendDynamicFrameCommentFuncReplyBtn")
  local btn_ReportBtn = getglobal("FriendDynamicFrameCommentFuncReportBtn")
  local btn_BlacklistBtn = getglobal("FriendDynamicFrameCommentFuncBlacklistBtn")
  local btn_DeleteBtn = getglobal("FriendDynamicFrameCommentFuncDeleteBtn")
  if list.pid_uin == myUin and not isMyReply then
    btn_ReplyBtn:Show()
    btn_ReportBtn:Show()
    btn_BlacklistBtn:Show()
    btn_DeleteBtn:Show()
    frame_func:SetHeight(253)
    frame_func:SetPoint("center", this:GetName(), "center", 0, -85)
    btn_DeleteBtn:SetPoint("top", "FriendDynamicFrameCommentFuncReplyBtn", "bottom", 0, 9)
  elseif isMyReply then
    btn_ReplyBtn:Hide()
    btn_ReportBtn:Hide()
    btn_BlacklistBtn:Hide()
    btn_DeleteBtn:Show()
    frame_func:SetHeight(76)
    frame_func:SetPoint("center", this:GetName(), "center", 0, 0)
    btn_DeleteBtn:SetPoint("center", "FriendDynamicFrameCommentFunc", "center", 0, 0)
  else
    btn_ReplyBtn:Show()
    btn_ReportBtn:Show()
    btn_BlacklistBtn:Hide()
    btn_DeleteBtn:Hide()
    frame_func:SetHeight(139)
    frame_func:SetPoint("center", this:GetName(), "center", 0, -35)
  end
  TemplateZoneListItem_OnClick()
  if frame_func:IsShown() then
    frame_func:Hide()
  else
    frame_func:Show()
    btn_ReplyBtn:SetClientID(id)
    btn_ReportBtn:SetClientID(id)
    btn_BlacklistBtn:SetClientID(id)
    btn_DeleteBtn:SetClientID(id)
  end
end

function FriendDynamicFrameReplyReportBtn_OnClick()
  getglobal("FriendDynamicFrameCommentFunc"):Hide()
  local id = this:GetClientID()
  local pid, op_uin, op_create_time = m_ZoneDynamicMgrParam:GetReportCommentInfo(id)
  if pid and op_uin and op_create_time then
    local text = GetS(10517) .. "#c1ec832" .. GetS(10558) .. "#n"
    InformControl:AddInformInfo(108, op_uin, nil, nil, text):SetPid(pid):SetOpCreateTime(op_create_time):Enqueue()
  end
end

function FriendDynamicFrameCommentFuncDeleteBtn_OnClick()
  local id = getglobal("FriendDynamicFrameCommentFuncDeleteBtn"):GetClientID()
  local AlertFrame = getglobal("FriendDynamicFrameAlertFrame")
  local AlertFrameOkBtn = getglobal("FriendDynamicFrameAlertFrameOkBtn")
  AlertFrameOkBtn:SetClientID(id)
  AlertFrame:SetClientID(id)
  AlertFrame:Show()
  this:GetParentFrame():Hide()
end

function FriendDynamicFrameCommentFuncBlacklistBtn_OnClick()
  local id = getglobal("FriendDynamicFrameCommentFuncBlacklistBtn"):GetClientID()
  getglobal("FriendDynamicFrameAlertFrameOkBtn"):SetClientID(id)
  local _, op_uin, _, _, role_info_list = m_ZoneDynamicMgrParam:GetReportCommentInfo(id)
  if IncludeBlacklistByUin(op_uin) then
    ShowGameTips(GetS(21842))
    return
  end
  local role_info = m_ZoneDynamicMgrParam:GetRoleInfoByUin(role_info_list, op_uin)
  local text = GetS(21837, role_info.NickName, op_uin)
  MessageBox(31, text, function(btn, param)
    if btn == "right" and param then
      ReqAddBlacklist(param)
      FriendDynamicFrameCommentFuncDeleteBtn_OnClick()
    end
  end, op_uin)
  this:GetParentFrame():Hide()
end

function FriendDynamicFrameAlertFrame_OnShow()
  local tickBtn = getglobal("FriendDynamicFrameAlertFrameTickBtn")
  local tickIcon = getglobal("FriendDynamicFrameAlertFrameTickBtnTick")
  local AlertFrameDesc = getglobal("FriendDynamicFrameAlertFrameDesc")
  local id = this:GetClientID()
  tickBtn:SetClientID(0)
  if tickIcon:IsShown() then
    tickIcon:Hide()
  end
  local pid, op_uin, op_create_time, list, role_info_list = m_ZoneDynamicMgrParam:GetReportCommentInfo(id)
  local role_info = m_ZoneDynamicMgrParam:GetRoleInfoByUin(role_info_list, op_uin)
  local text = unescape(list.content)
  if not m_ZoneDynamicMgrParam:IsUinInWhiteList({
    [1] = list
  }, 1) then
    local curtext = m_ZoneDynamicMgrParam:SensitiveWordsShieldTxtOrPic(nil, text)
    if curtext ~= "" then
      text = curtext
    end
  end
  local len = string.len(text)
  if 80 < len then
    text = string.sub(text, 1, 50) .. "..."
  end
  AlertFrameDesc:SetText("#c4D9BAD" .. role_info.NickName .. ":#n\n" .. text)
end

function FriendDynamicFrameAlertFrameOkBtn_OnClick()
  local id = this:GetClientID()
  local type = getglobal("FriendDynamicFrameAlertFrameTickBtn"):GetClientID()
  m_ZoneDynamicMgrParam:DeleteComment(id, type)
  this:GetParentFrame():Hide()
end

function FriendDynamicFrameAlertFrameClose_OnClick()
  getglobal("FriendDynamicFrameAlertFrame"):Hide()
end

function FriendDynamicFrameAlertFrameTickBtn_OnClick()
  local tickBtn = getglobal("FriendDynamicFrameAlertFrameTickBtnTick")
  if tickBtn:IsShown() then
    tickBtn:Hide()
    this:SetClientID(0)
  else
    local id = this:GetParentFrame():GetClientID()
    local _, op_uin, _, _, role_info_list = m_ZoneDynamicMgrParam:GetReportCommentInfo(id)
    local role_info = m_ZoneDynamicMgrParam:GetRoleInfoByUin(role_info_list, op_uin)
    local text = GetS(21836, role_info.NickName, op_uin)
    MessageBox(31, text, function(btn, param)
      if btn == "right" then
        param.tickBtn:Show()
        param.thisFrame:SetClientID(1)
      end
    end, {tickBtn = tickBtn, thisFrame = this})
  end
end

t_ExhibitionModelView = {
  uiName = "PlayerExhibitionCenterModelFrame",
  isOpenStatus = false,
  allMyPosShowDatas = {},
  allOtherPosShowDatas = {},
  showType = {
    unlock = -1,
    default = 0,
    dress = 1,
    awatar = 2,
    model = 3
  },
  actorViewCfgs = {
    cameraWidthFov = 30,
    cameraLookAt = {
      0,
      220,
      -1200,
      0,
      128,
      0
    },
    actorPosition = {
      0,
      -35,
      -320
    },
    actorScale1 = 1.5,
    actorScale2 = 1
  }
}

function t_ExhibitionModelView:Init(uin)
  self.uin = uin or AccountManager:getUin()
  self.isMy = self.uin == AccountManager:getUin()
  self.isOpenStatus = true
  self.circleChildNum = 0
  self.InitModelViewAngle = 0
  self.maxPosShowNum = 9
  self.buyNeedNum = 100
  self.isMovingFlag = false
  if ns_version.profile_revision then
    if ns_version.profile_revision.max_show_num then
      self.maxPosShowNum = ns_version.profile_revision.max_show_num
      if self.maxPosShowNum < 1 then
        self.maxPosShowNum = 1
      end
    end
    if ns_version.profile_revision.purchase_show_coin then
      self.buyNeedNum = ns_version.profile_revision.purchase_show_coin
    end
  end
  self:InitView()
  if not self.isMy then
    self.allOtherPosShowDatas = {}
  end
  self:SetCurPosShowIndex(1)
  self:ReqPosShowDatas(true)
end

function t_ExhibitionModelView:InitView()
  self.mainView = getglobal(self.uiName)
  self.circleContainer = getglobal(self.uiName .. "CircleContainer")
  self.actorView = getglobal(t_exhibition:getModelViewUiName())
  local ModeBase = getglobal(self.uiName .. "ModeViewModeBase")
  self.actorView:SetPoint("bottom", ModeBase:GetParentFrame():GetName(), "bottom", 0, 0)
  ModeBase:SetPoint("bottom", ModeBase:GetParentFrame():GetName(), "bottom", 0, 0)
  local AddShowBtIcon = getglobal(self.uiName .. "AddShowBtIcon")
  AddShowBtIcon:SetTexUV("icon_add_white")
  local UnLockShowBt = getglobal(self.mainView:GetName() .. "UnLockShowBt")
  local UnLockShowBtTip = getglobal(UnLockShowBt:GetName() .. "Tip")
  UnLockShowBtTip:SetText(GetS(110096))
  self.mainView:Show()
end

function t_ExhibitionModelView:GetUiName()
  return self.uiName
end

function t_ExhibitionModelView:GetOpenStatus()
  return self.isOpenStatus
end

function t_ExhibitionModelView:GetAllPosShowDatas()
  if not self.isMy then
    return self.allOtherPosShowDatas
  end
  return self.allMyPosShowDatas
end

function t_ExhibitionModelView:GetAllPosShowNum()
  if not self.isMy then
    return #self.allOtherPosShowDatas
  end
  return #self.allMyPosShowDatas
end

function t_ExhibitionModelView:GetCurPosShowData()
  if not self.isMy then
    return self.allOtherPosShowDatas[self.curPosShowIndex]
  end
  return self.allMyPosShowDatas[self.curPosShowIndex]
end

function t_ExhibitionModelView:SetCurPosShowIndex(index)
  index = index or 1
  self.curPosShowIndex = index
end

function t_ExhibitionModelView:GetCurPosShowIndex()
  return self.curPosShowIndex
end

function t_ExhibitionModelView:Refresh()
  if self.uin == AccountManager:getUin() then
    self:ReqPosShowDatas(false)
  end
end

function t_ExhibitionModelView:UpdateShowPosView()
  self:UpdateElementsView()
  self:UpdateModelView()
  self:SetNameDesc()
  self:RefreshCircleContainer()
end

function t_ExhibitionModelView:RefreshCircleContainer()
  local totalNum = self:GetAllPosShowNum()
  if 1 < totalNum then
    self.circleContainer:Show()
  else
    self.circleContainer:Hide()
    return
  end
  local curIndx = self:GetCurPosShowIndex()
  local parentName = self.circleContainer:GetName()
  local childNamePre = parentName .. "Item"
  self.circleChildNum = math.max(self.circleChildNum, totalNum)
  local intervalH = 11
  if 0 < totalNum then
    self.circleContainer:SetWidth(totalNum * 12 + (totalNum - 1) * intervalH)
  end
  local posStarx = 0
  local item, itemIcon
  local childName = ""
  for index = 1, self.maxPosShowNum do
    childName = childNamePre .. index
    item = getglobal(childName)
    item = item or UIFrameMgr:CreateFrameByTemplate("Frame", childName, "NewPlayerCenterModelViewCircleTemplate", parentName)
    if index <= totalNum then
      item:Show()
      item:SetPoint("left", parentName, "left", posStarx, 0)
      itemIcon = getglobal(childName .. "Icon")
      if index == curIndx then
        itemIcon:SetTexUV("img_label_page_yellow")
      else
        itemIcon:SetTexUV("img_label_page")
      end
      posStarx = posStarx + intervalH + item:GetWidth()
    else
      item:Hide()
    end
  end
end

function t_ExhibitionModelView:UpdateElementsView()
  local UnLockShowBt = getglobal(self.mainView:GetName() .. "UnLockShowBt")
  local AddShowBt = getglobal(self.mainView:GetName() .. "AddShowBt")
  local DelModelBt = getglobal(self.mainView:GetName() .. "DelModelBt")
  local PreBt = getglobal(self.mainView:GetName() .. "PreBt")
  local NextBtn = getglobal(self.mainView:GetName() .. "NextBtn")
  local showPosCfgs = self:GetCurPosShowData()
  local curShowIndex = self:GetCurPosShowIndex()
  if showPosCfgs and showPosCfgs.type then
    if showPosCfgs.type <= self.showType.unlock then
      UnLockShowBt:Show()
      AddShowBt:Hide()
      DelModelBt:Hide()
    elseif showPosCfgs.type == self.showType.default then
      UnLockShowBt:Hide()
      AddShowBt:Show()
      DelModelBt:Hide()
    else
      if curShowIndex == 1 then
        DelModelBt:Hide()
      else
        DelModelBt:Show()
      end
      AddShowBt:Hide()
      UnLockShowBt:Hide()
    end
  else
    DelModelBt:Hide()
    AddShowBt:Hide()
    UnLockShowBt:Hide()
  end
end

function t_ExhibitionModelView:SetNameDesc()
  if not self.mainView then
    return
  end
  local showPosCfgs = self:GetCurPosShowData()
  local skinName = ""
  if showPosCfgs and showPosCfgs.type and showPosCfgs.type > self.showType.default then
    if showPosCfgs.type == self.showType.dress then
      skinName = DefMgr:getRoleSkinDef(showPosCfgs.infoid).Name or ""
    elseif showPosCfgs.type == self.showType.model then
      skinName = DefMgr:getRoleDef(showPosCfgs.infoid, 0).Name or ""
    elseif type(showPosCfgs.infoid) == "table" and showPosCfgs.infoid.name then
      skinName = showPosCfgs.infoid.name
    end
  end
  local name = getglobal(self.mainView:GetName() .. "Name")
  if name then
    name:SetText(skinName)
  end
end

function t_ExhibitionModelView:UpdateModelView()
  if not self.actorView then
    return
  end
  local actor = self.actorView:getActorBody()
  actor = tolua.cast(actor, "ActorBody")
  if actor then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      self.actorView:detachActorBody(actor)
    else
      actor:detachUIModelView(self.actorView)
    end
  end
  local showPosCfgs = self:GetCurPosShowData()
  local scale = self.actorViewCfgs.actorScale1
  local actor
  if showPosCfgs and showPosCfgs.type and showPosCfgs.type > self.showType.default and showPosCfgs.infoid then
    self.actorView:Show()
    self.actorView:setCameraWidthFov(self.actorViewCfgs.cameraWidthFov)
    self.actorView:setCameraLookAt(self.actorViewCfgs.cameraLookAt[1], self.actorViewCfgs.cameraLookAt[2], self.actorViewCfgs.cameraLookAt[3], self.actorViewCfgs.cameraLookAt[4], self.actorViewCfgs.cameraLookAt[5], self.actorViewCfgs.cameraLookAt[6])
    self.actorView:setActorPosition(self.actorViewCfgs.actorPosition[1], self.actorViewCfgs.actorPosition[2], self.actorViewCfgs.actorPosition[3])
    if type(showPosCfgs.infoid) == "number" then
      if showPosCfgs.type == self.showType.dress then
        actor = UIActorBodyManager:getSkinBodyWithoutCache(showPosCfgs.infoid)
        local skinDef = DefMgr:getRoleSkinDef(showPosCfgs.infoid)
        if skinDef.WindowScale and skinDef.WindowScale > 0 then
          scale = self.actorViewCfgs.actorScale2
        end
      else
        actor = UIActorBodyManager:getRoleBodyWithoutCache(showPosCfgs.infoid - 1)
      end
    else
      actor = UIActorBodyManager:getAvatarBody(98, false)
      GetInst("AvatarBodyManager"):DelSkinPart({
        isAll = true,
        body = actor,
        isUse = false
      })
      if showPosCfgs.type == self.showType.awatar and type(showPosCfgs.infoid) == "table" then
        GetInst("AvatarBodyManager"):AddSkinPart({
          actorView = self.actorView,
          id = showPosCfgs.infoid,
          body = actor,
          isAsyn = true,
          asynInterval = 0.1,
          isUse = true
        })
      end
    end
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      self.actorView:attachActorBody(actor, 0, false)
    else
      actor:attachUIModelView(self.actorView, 0, false)
    end
    actor:setScale(scale)
  else
    self.actorView:Hide()
  end
end

function t_ExhibitionModelView:GetPosShowDefaultData()
  return {
    type = self.showType.unlock,
    infoid = 0
  }
end

function t_ExhibitionModelView:ReqPosShowDatas(bChangeIndex)
  local allPosShowDatas = {}
  self:ReqPlayerDefaultPos(allPosShowDatas)
  local code = ErrorCode.OK
  local ret
  if self.isMy then
    ret = AccountManager:query_personal_show_list()
  else
    code, ret = AccountManager:other_query_personal_show_list(self.uin)
  end
  print("ReqPosShowDatas code", code)
  print("ReqPosShowDatas ret", ret)
  local singleData = self:GetPosShowDefaultData()
  if code == ErrorCode.OK and type(ret) == "table" then
    for index = 1, #ret do
      singleData = self:GetPosShowDefaultData()
      singleData.type = ret[index].type
      singleData.infoid = ret[index].infoid
      allPosShowDatas[#allPosShowDatas + 1] = singleData
    end
  end
  if self.isMy then
    self.allMyPosShowDatas = allPosShowDatas
  else
    self.allOtherPosShowDatas = allPosShowDatas
  end
  print("pre allPosShowDatas ", allPosShowDatas)
  self:CheckRespData()
  bChangeIndex = bChangeIndex or false
  if bChangeIndex then
    self:CheckSelectIndex(false)
  end
  self:UpdateShowPosView()
end

function t_ExhibitionModelView:ReqPlayerDefaultPos(outDatas)
  local defalutData = self:GetPosShowDefaultData()
  local errcode, info = ZoneGetLockInfo()
  local skinModel = 0
  local model = 0
  local seatInfo
  if errcode == ErrorCode.OK and info then
    if info.seat then
      defalutData.type = self.showType.awatar
      defalutData.infoid = info.seat
    elseif info.RoleInfo then
      model = info.RoleInfo.Model
      skinModel = info.RoleInfo.SkinID
      defalutData.type = self.showType.model
      defalutData.infoid = model
      if 0 < skinModel then
        defalutData.type = self.showType.dress
        defalutData.infoid = skinModel
      end
    end
  elseif self.isMy then
    skinModel = AccountManager:getRoleSkinModel()
    model = AccountManager:getRoleModel()
    seatInfo = GetInst("ShopDataManager"):GetPlayerUsingSeatInfo()
    if seatInfo then
      defalutData.type = self.showType.awatar
      defalutData.infoid = seatInfo
    else
      defalutData.type = self.showType.model
      defalutData.infoid = model
      if 0 < skinModel then
        defalutData.type = self.showType.dress
        defalutData.infoid = skinModel
      end
    end
  else
    local code, info = AccountManager:avatar_other_seat_info(self.uin, 0)
    if code == ErrorCode.OK and info then
      if t_exhibition:CheckProfileBlackStat(self.uin) then
        defalutData.type = self.showType.awatar
        defalutData.infoid = info
      else
        defalutData.type = self.showType.awatar
        defalutData.infoid = info
      end
    else
      local playerInfo = t_exhibition.getPlayerInfo()
      if playerInfo and playerInfo.SkinID and playerInfo.Model then
        model = playerInfo.Model
        skinModel = playerInfo.SkinID
        defalutData.type = self.showType.model
        defalutData.infoid = model
        if 0 < skinModel then
          defalutData.type = self.showType.dress
          defalutData.infoid = skinModel
        end
      end
    end
  end
  outDatas[#outDatas + 1] = defalutData
end

function t_ExhibitionModelView:CheckRespData()
  if self.isMy then
    local totalPosShowNum = self:GetAllPosShowNum()
    if totalPosShowNum > self.maxPosShowNum then
      for index = self.maxPosShowNum + 1, totalPosShowNum do
        self.allMyPosShowDatas[index] = nil
      end
    elseif 0 < totalPosShowNum and totalPosShowNum < self.maxPosShowNum and self.allMyPosShowDatas[totalPosShowNum].type ~= self.showType.unlock then
      local defaultData = self:GetPosShowDefaultData()
      self.allMyPosShowDatas[#self.allMyPosShowDatas + 1] = defaultData
    end
  else
    local tempDatas = {}
    for index = 1, #self.allOtherPosShowDatas do
      if self.allOtherPosShowDatas[index].type > self.showType.default then
        tempDatas[#tempDatas + 1] = self.allOtherPosShowDatas[index]
      end
    end
    self.allOtherPosShowDatas = tempDatas
  end
end

function t_ExhibitionModelView:CheckSelectIndex(bDel)
  bDel = bDel or false
  local checkIndex = self:GetCurPosShowIndex()
  if bDel then
    checkIndex = checkIndex - 1
    if checkIndex < 1 then
      checkIndex = 1
    end
  else
    local allDatas = self:GetAllPosShowDatas()
    for index = 2, #allDatas do
      if allDatas[index].type > self.showType.default then
        checkIndex = index
        break
      end
    end
  end
  self:SetCurPosShowIndex(checkIndex)
end

function t_ExhibitionModelView:AddModelBt_OnClick(bDel)
  local id = this:GetClientID()
  if id == 1 then
    ExhibitionLeftTabBtnTemplate_OnClick(t_ExhibitionCenter.define.tabWardrobe, {
      index = self:GetCurPosShowIndex()
    })
  else
    self:BuyUnlockShowPos()
  end
end

function t_ExhibitionModelView:BuyUnlockShowPos()
  local needNum = self.buyNeedNum
  local state = CheckMiniBean(needNum)
  if state == 0 then
    getglobal("BeanConvertFrame"):Show()
    return
  end
  local costId = 10000
  local index = self:GetCurPosShowIndex()
  local content = GetS(110101, needNum, tostring(index))
  
  local function callback(btnName, param)
    if btnName == "right" then
      local code, ret = AccountManager:personal_show_buy_seat(index - 1)
      print("BuyUnlockShowPos code", code)
      print("BuyUnlockShowPos ret", ret)
      if code == ErrorCode.OK then
        local singleData = self:GetPosShowDefaultData()
        singleData.type = self.showType.default
        self.allMyPosShowDatas[index] = singleData
        self:CheckRespData()
        self:UpdateShowPosView()
      end
    end
  end
  
  StoreMsgBox(5, content, GetS(110096), -4, needNum, needNum, costId, callback)
end

function t_ExhibitionModelView:DelModePos_OnClick()
  MessageBoxFrame2:Open(2, GetS(110100), GetS(110099), function(btn)
    if btn == "right" then
      ShowLoadLoopFrame(true, "file:playercenter_new-- DelModePos_OnClick")
      local delIndex = self:GetCurPosShowIndex()
      print("DelModePos_OnClick delIndex", delIndex)
      local code, ret = AccountManager:personal_show_set(delIndex - 1, 0, 0)
      if code == ErrorCode.OK then
        local singleData = self:GetPosShowDefaultData()
        singleData.type = self.showType.default
        self.allMyPosShowDatas[delIndex] = singleData
        self:UpdateShowPosView()
      end
      ShowLoadLoopFrame(false)
    end
  end)
end

function t_ExhibitionModelView:PrePage_OnClick()
  local curIndex = self:GetCurPosShowIndex()
  curIndex = curIndex - 1
  if curIndex < 1 then
    return
  end
  self:SetCurPosShowIndex(curIndex)
  self:UpdateShowPosView()
end

function t_ExhibitionModelView:NextPage_OnClick()
  local totalNum = self:GetAllPosShowNum()
  local curIndex = self:GetCurPosShowIndex()
  curIndex = curIndex + 1
  if totalNum < curIndex then
    return
  end
  self:SetCurPosShowIndex(curIndex)
  self:UpdateShowPosView()
end

function t_ExhibitionModelView:RotateView_OnMouseDown()
  if not self.actorView then
    return
  end
  self.InitModelViewAngle = self.actorView:getRotateAngle()
  self.isMovingFlag = false
end

function t_ExhibitionModelView:RotateView_OnMouseMove()
  if not self.actorView then
    return
  end
  local posX = self.actorView:getActorPosX()
  local posY = self.actorView:getActorPosY()
  if arg1 > posX - 170 and arg1 < posX + 170 and arg2 > posY - 410 and arg2 < posY + 30 then
    local angle = (arg1 - arg3) * 1
    if 360 < angle then
      angle = angle - 360
    end
    if angle < -360 then
      angle = angle + 360
    end
    angle = angle + self.InitModelViewAngle
    self.actorView:setRotateAngle(angle)
    self.isMovingFlag = true
  end
end

function t_ExhibitionModelView:RotateView_OnMouseUp()
  if not self.isMovingFlag then
    ExhibitionLeftTabBtnTemplate_OnClick(t_ExhibitionCenter.define.tabWardrobe, {
      index = self:GetCurPosShowIndex()
    })
  end
  self.isMovingFlag = false
end

function t_ExhibitionModelView:OnPermissionDetailClick(permissionType)
  getglobal("PlayerCenterDataEdit"):Hide()
  getglobal("PlayerCenterSetFrameBack"):Show()
  getglobal("PlayerCenterPermissionDetail"):Show()
  self:ShowPermissionDetailContent(permissionType)
end

function t_ExhibitionModelView:ShowPermissionDetailContent(permissionIdx)
  local detailName = "PlayerCenterPermissionDetail"
  if not permissionIdx and not m_permissionContent[permissionIdx] then
    return
  end
  if permissionIdx < m_permissionIdx.recommend then
    getglobal(detailName .. "Content1TitleText"):SetText(m_permissionContent[permissionIdx])
    getglobal(detailName .. "Explain"):Hide()
    for i = 1, 4 do
      getglobal(detailName .. "title" .. i):Show()
      getglobal(detailName .. "Content" .. i):Show()
    end
    getglobal(detailName .. "title1TitleText"):SetText(m_permissionTitle[permissionIdx])
    getglobal(detailName .. "Plane"):SetHeight(700)
  else
    getglobal(detailName .. "Explain"):Show()
    for i = 1, 4 do
      getglobal(detailName .. "title" .. i):Hide()
      getglobal(detailName .. "Content" .. i):Hide()
    end
    getglobal(detailName .. "ExplainText"):SetText(m_permissionContent[permissionIdx])
    getglobal(detailName .. "Plane"):SetHeight(getglobal(detailName):GetHeight())
  end
end

function t_ExhibitionModelView:OnPermissionLocateSettingClick(textType, name)
  if not name then
    return
  end
  local textName = settingPage3Name .. name .. "StatusText"
  local permissionId = self:findPermissionIdxByName(textName)
  if permissionId then
    local bHasPermission = false
    if GetClientInfo():isAndroid() then
      bHasPermission = MINIW__CheckHasPermission(permissionId)
    elseif GetClientInfo():isApple() then
      bHasPermission = SdkManager:CheckHasPermission(permissionId)
    else
      bHasPermission = MINIW__CheckHasPermission(permissionId)
    end
    if bHasPermission then
      print("MINIW__OpenSystemSetting")
      if MINIW__OpenSystemSetting and GetClientInfo():isAndroid() then
        MINIW__OpenSystemSetting()
      elseif SdkManager.OpenSystemSetting and GetClientInfo():isApple() then
        SdkManager:OpenSystemSetting()
      end
    else
      print("MINIW__RequestPermission permissionId=", permissionId)
      if MINIW__RequestPermission and GetClientInfo():isAndroid() then
        MINIW__RequestPermission(permissionId)
      elseif SdkManager.RequestPermission and GetClientInfo():isApple() then
        SdkManager:RequestPermission(permissionId)
      end
    end
    PlayerCenterSetFrameCloseBtn_OnClick()
  end
end

function t_ExhibitionModelView:findPermissionIdxByName(textName)
  for k, v in pairs(permissionStateTextName) do
    if textName == k then
      return v
    end
  end
  return nil
end

function t_ExhibitionModelView:OnPermissionDetailBackClick()
  getglobal("PlayerCenterDataEdit"):Show()
  getglobal("PlayerCenterSetFrameBack"):Hide()
  getglobal("PlayerCenterPermissionDetail"):Hide()
end

function InitPermissionState()
  for k, v in pairs(permissionStateTextName) do
    if getglobal(k) then
      getglobal(k):SetTextColor(61, 69, 70)
      if GetClientInfo():isAndroid() then
        if MINIW__CheckHasPermission and MINIW__CheckHasPermission(v) then
          getglobal(k):SetText(GetS(1000633))
          getglobal(k):SetTextColor(10, 170, 26)
        else
          getglobal(k):SetText(GetS(1000634))
          getglobal(k):SetTextColor(61, 69, 70)
        end
      elseif GetClientInfo():isApple() then
        if SdkManager.CheckHasPermission and SdkManager:CheckHasPermission(v) then
          getglobal(k):SetText(GetS(1000633))
          getglobal(k):SetTextColor(10, 170, 26)
        else
          getglobal(k):SetText(GetS(1000634))
          getglobal(k):SetTextColor(61, 69, 70)
        end
      end
    end
  end
end

function InitPermissionUI()
  for k, v in pairs(permissionUIName) do
    if GetClientInfo():isPC() then
      if k == 7 then
        getglobal(v):Show()
        getglobal(v):SetPoint("topleft", "PlayerCenterDataEditPage3", "topleft", 29, 60)
      else
        getglobal(v):Hide()
      end
    else
      getglobal(v):Show()
    end
  end
end
