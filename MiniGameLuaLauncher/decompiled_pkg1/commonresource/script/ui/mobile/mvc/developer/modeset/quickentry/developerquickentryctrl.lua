local DeveloperQuickEntryCtrl = Class("DeveloperQuickEntryCtrl", ClassList.UIBaseCtrl)

function DeveloperQuickEntryCtrl:Create(param)
  return ClassList.DeveloperQuickEntryCtrl.new(param)
end

function DeveloperQuickEntryCtrl:Init(param)
  self.define.quickEntry = {
    {
      clientID = 1,
      name = GetS(14505),
      icon = "icon_library_entry.png"
    },
    {
      clientID = 2,
      name = GetS(3917),
      icon = "icon_plugin_entry.png"
    },
    {
      clientID = 3,
      name = GetS(3947),
      icon = "icon_resource_entry.png"
    },
    {
      clientID = 4,
      name = GetS(13001),
      icon = "icon_trigger_entry.png"
    },
    {
      clientID = 5,
      name = GetS(13002),
      icon = "icon_coded_entry.png"
    },
    {
      clientID = 6,
      name = GetS(21702),
      icon = "icon_shop_entry.png"
    },
    {
      clientID = 7,
      name = GetS(181101),
      icon = "icon_upload_entry.png"
    }
  }
  self.define.quickEntryType = {
    objLib = 1,
    pluginLib = 2,
    resCenter = 3,
    trigger = 4,
    script = 5,
    shopSet = 6,
    shareMap = 7
  }
  self.define.shortCut = {
    {
      clientID = 1,
      name = GetS(20123),
      icon = 1151,
      tip = GetS(20128)
    },
    {
      clientID = 2,
      name = GetS(20124),
      icon = 1063,
      tip = GetS(20129)
    },
    {
      clientID = 3,
      name = GetS(20125),
      icon = 706,
      tip = GetS(20131)
    },
    {
      clientID = 4,
      name = GetS(20126),
      icon = 1140,
      tip = GetS(20130)
    }
  }
  self.define.shortCutType = {
    modelMaking = 1,
    quickBuild = 2,
    cirDesign = 3,
    playDesign = 4
  }
  self.define.modelMaking = {
    [1] = 10501,
    [2] = 1138,
    [3] = 1142,
    [4] = 1150,
    [5] = 1151,
    [6] = 10500,
    [7] = 11100,
    [8] = 1066
  }
  self.define.quickBuild = {
    [1] = 10500,
    [2] = 10501,
    [3] = 1138,
    [4] = 1142,
    [5] = 11100,
    [6] = 1063,
    [7] = 1066,
    [8] = 1062
  }
  self.define.cirDesign = {
    [1] = 706,
    [2] = 1009,
    [3] = 701,
    [4] = 415,
    [5] = 711,
    [6] = 702,
    [7] = 704,
    [8] = 716
  }
  self.define.playDesign = {
    [1] = 1036,
    [2] = 1072,
    [3] = 1140,
    [4] = 1141,
    [5] = 11100,
    [6] = 990,
    [7] = 1079,
    [8] = 998
  }
  self.define.popularity = 0
  self.define.creatorLv = 0
  self.define.creator_pop = {
    [1] = 60,
    [2] = 500,
    [3] = 2500,
    [4] = 12500,
    [5] = 62500,
    [6] = 250000,
    [7] = 999999999
  }
  self.define.mapShareState = {
    notShare = 1,
    shared = 2,
    check = 3,
    recheck = 4
  }
  self.data = self.data or {}
  self.data.NewStarEntry = nil
end

function DeveloperQuickEntryCtrl:Start()
  self.view:InitBtns()
end

function DeveloperQuickEntryCtrl:Refresh()
  standReportEvent("50", "MINI_DEVELOPER_TOOLS", "-", "view")
  standReportEvent("50", "MINI_DEVELOPER_TOOLS", "ModelCreation", "view")
  standReportEvent("50", "MINI_DEVELOPER_TOOLS", "InstantBuild", "view")
  standReportEvent("50", "MINI_DEVELOPER_TOOLS", "CircuitDesign", "view")
  standReportEvent("50", "MINI_DEVELOPER_TOOLS", "GameplayDesign", "view")
  standReportEvent("50", "MINI_DEVELOPER_TOOLS", "Trigger", "view")
  standReportEvent("50", "MINI_DEVELOPER_TOOLS", "Script", "view")
  standReportEvent("50", "MINI_DEVELOPER_TOOLS", "ObjectLibrary", "view")
  standReportEvent("50", "MINI_DEVELOPER_TOOLS", "ResourceCenter", "view")
  standReportEvent("50", "MINI_DEVELOPER_TOOLS", "ShopSettings", "view")
  self:GetPopularityByUin()
  self.view:SetPlayerInfo()
  self:QueryPlayerWorkSpaceInfo()
  self:UpdateMapShareState()
  local state = self.model:ReSetMapShareState()
  if state == self.define.mapShareState.shared then
    standReportEvent("50", "MINI_DEVELOPER_TOOLS", "UpdateShare", "view")
  elseif state == self.define.mapShareState.notShare then
    standReportEvent("50", "MINI_DEVELOPER_TOOLS", "UploadMap", "view")
  elseif state == self.define.mapShareState.check then
    standReportEvent("50", "MINI_DEVELOPER_TOOLS", "Reviewing", "view")
  elseif state == self.define.mapShareState.recheck then
    standReportEvent("50", "MINI_DEVELOPER_TOOLS", "Rechecking", "view")
  end
  getglobal("DeveloperQuickEntryShareMapProgressFrame"):Hide()
  self:CheckNewStarEntry()
  self.view:InitBtns()
end

function DeveloperQuickEntryCtrl:Reset()
end

function DeveloperQuickEntryCtrl:QueryPlayerWorkSpaceInfo()
  local uin = GetMyUin()
  local uins = {uin}
  self.view:ShowPlayerWorkSpaceInfo(false)
  self.model:SetWorkSpaceInfo(nil)
  GetInst("WorkSpaceDataManager"):ReqWorkSpacesInfoByUins(uins, function(ret, data)
    if ret and ret[1] then
      self.model:SetWorkSpaceInfo(ret[1])
      self.view:ShowPlayerWorkSpaceInfo(true, true, ret[1])
    else
    end
  end, uins)
end

function DeveloperQuickEntryCtrl:ShowWorkSpaceDetail()
  local info = self.model:GetWorkSpaceInfo()
  if info and info.workSpaceId then
    GetInst("WorkSpaceInterface"):ShowWorkSpace(1, info.workSpaceId)
  else
    ShowGameTips("\230\156\170\232\142\183\229\143\150\229\183\165\228\189\156\229\174\164id")
  end
end

function DeveloperQuickEntryCtrl:KnowAboutWorkSpace()
  GetInst("WorkSpaceInterface"):ShowWorkSpace(1)
end

function DeveloperQuickEntryCtrl:CheckNewStarEntry()
  if nil ~= self.data.NewStarEntry then
    if self.data.NewStarEntry then
      getglobal("DeveloperQuickEntryNewStar"):Show()
    else
      getglobal("DeveloperQuickEntryNewStar"):Hide()
    end
  else
    self:RequireNewStarEntryState()
  end
end

function DeveloperQuickEntryCtrl:RequireNewStarEntryState()
  local uin_ = AccountManager:getUin() or get_default_uin()
  local s2, s2t, s2tpure = get_login_sign()
  local now_ = os.time()
  local auth_ = gFunc_getmd5(now_ .. s2 .. uin_)
  local lang_ = get_game_lang() or "nil"
  local param = {
    uin = uin_,
    st = s2tpure,
    auth = auth_,
    from = "2",
    language = lang_,
    ct = now_
  }
  local param_str = string.format("&uin=%s&s2t=%s&auth=%s&from=%s&language=%s&ct=%s", uin_, s2tpure, auth_, 2, lang_, now_)
  local server = ClientUrl:GetUrlString("HttpDeveloperCenter", "/")
  local web = server .. "/center/creator/"
  local url = string.format("%s?act=get_newstar_config%s", web, param_str)
  
  local function call_back(retstr)
    retstr = retstr or ""
    local ret = JSON:decode(retstr)
    if ret then
      if ret.code == 0 then
        self.data.NewStarEntry = ret.data.open
        if self.data.NewStarEntry then
          getglobal("DeveloperQuickEntryNewStar"):Show()
        else
          getglobal("DeveloperQuickEntryNewStar"):Hide()
        end
      else
        ShowGameTips(ret.msg)
      end
    end
  end
  
  ns_http.func.rpc_string_raw_ex(url, call_back, nil, nil, ns_http.SecurityTypeHigh)
end

function DeveloperQuickEntryCtrl:NewStarEntry()
  if not self.data.NewStarEntry then
    ShowGameTips("\229\133\165\229\143\163\230\156\170\229\188\128\230\148\190")
    return
  end
  local uin_ = AccountManager:getUin() or get_default_uin()
  local s2, s2t, s2tpure = get_login_sign()
  local now_ = os.time()
  local auth_ = gFunc_getmd5(now_ .. s2 .. uin_)
  local lang_ = get_game_lang() or "nil"
  local param = {
    uin = uin_,
    st = s2tpure,
    auth = auth_,
    from = "2",
    language = lang_,
    ct = now_
  }
  local param_str = string.format("?uin=%s&st=%s&auth=%s&from=%s&language=%s&ct=%s&portrait=1", uin_, s2tpure, auth_, 2, lang_, now_)
  local url = ClientUrl:GetUrlString("HttpDeveloperCenter")
  if GetClientInfo():isPC() then
    url = url .. "/activity/star-plan/pc/index.html" .. param_str
  else
    url = url .. "/activity/star-plan/mobile/index.html" .. param_str
  end
  SdkManager:BrowserShowWebpage(url)
end

function DeveloperQuickEntryCtrl:BecomeCreatorBtnOnClick()
  standReportEvent("50", "MINI_DEVELOPER_TOOLS", "CertifiedDeveloper", "click")
  OpenDeveloperLink(1, 1)
end

function DeveloperQuickEntryCtrl:QuickEntryBtnOnClick()
  local id = this:GetClientID()
  if id == self.define.quickEntryType.objLib then
    standReportEvent("50", "MINI_DEVELOPER_TOOLS", "ObjectLibrary", "click")
    CurWorld:gotoToolMode(TOOL_MODE_AREA)
    
    local function callback(strOpType, tabIndex, iscreate)
      if not iscreate then
        return
      end
      if tabIndex == 1 then
        CurWorld:gotoToolMode(TOOL_MODE_AREA)
      elseif tabIndex == 2 then
        CurWorld:gotoToolMode(TOOL_MODE_POINT)
      elseif tabIndex == 3 then
        CurWorld:gotoToolMode(TOOL_MODE_ACTOR)
      elseif tabIndex == 4 then
        CurWorld:gotoToolMode(TOOL_MODE_DISPLAYBOARD)
      end
    end
    
    local param = {}
    param.useType = 1
    param.callback = callback
    GetInst("UIManager"):Open("ToolObjLib", param)
  elseif id == self.define.quickEntryType.pluginLib then
    GongNengFramePluginLibBtn_OnClick()
  elseif id == self.define.quickEntryType.resCenter then
    standReportEvent("50", "MINI_DEVELOPER_TOOLS", "ResourceCenter", "click")
    GongNengFrameModelLibBtn_OnClick()
  elseif id == self.define.quickEntryType.trigger then
    standReportEvent("50", "MINI_DEVELOPER_TOOLS", "Trigger", "click")
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/commonTexture"
    })
    GetInst("MiniUIManager"):OpenUI("devToolsMain", "miniui/miniworld/ugc_devTools", "DevToolsAutoGen")
    local devCtrl = GetInst("MiniUIManager"):GetCtrl("DevTools")
    if devCtrl then
      devCtrl:SelectLeftTabWithUI(2)
    end
  elseif id == self.define.quickEntryType.script then
    standReportEvent("50", "MINI_DEVELOPER_TOOLS", "Script", "click")
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/commonTexture"
    })
    GetInst("MiniUIManager"):OpenUI("devToolsMain", "miniui/miniworld/ugc_devTools", "DevToolsAutoGen")
    local devCtrl = GetInst("MiniUIManager"):GetCtrl("DevTools")
    if devCtrl then
      devCtrl:SelectLeftTabWithUI(3)
    end
  elseif id == self.define.quickEntryType.shopSet then
    standReportEvent("50", "MINI_DEVELOPER_TOOLS", "ShopSettings", "click")
    GongNengFrameDeveloperStoreBtn_OnClick(2)
  elseif id == self.define.quickEntryType.shareMap then
    self:MapShareBtnOnClick()
    return
  end
  if GetInst("UIManager"):GetCtrl("DeveloperModeSet") then
    GetInst("UIManager"):GetCtrl("DeveloperModeSet"):CloseBtnOnClicked()
  end
  if id ~= self.define.quickEntryType.trigger and id ~= self.define.quickEntryType.script then
    local devCtrl = GetInst("MiniUIManager"):GetCtrl("DevTools")
    if devCtrl then
      devCtrl:CloseBtnClicked()
    end
  end
end

function DeveloperQuickEntryCtrl:ChangeShortCutBtnClick()
  local id = this:GetClientID()
  
  local function ChangeItem()
    if id == self.define.shortCutType.modelMaking then
      standReportEvent("50", "MINI_DEVELOPER_TOOLS", "ModelCreation", "click")
      self:ChangeShortCutItem(self.define.modelMaking)
    elseif id == self.define.shortCutType.quickBuild then
      standReportEvent("50", "MINI_DEVELOPER_TOOLS", "InstantBuild", "click")
      self:ChangeShortCutItem(self.define.quickBuild)
    elseif id == self.define.shortCutType.cirDesign then
      standReportEvent("50", "MINI_DEVELOPER_TOOLS", "CircuitDesign", "click")
      self:ChangeShortCutItem(self.define.cirDesign)
    elseif id == self.define.shortCutType.playDesign then
      standReportEvent("50", "MINI_DEVELOPER_TOOLS", "GameplayDesign", "click")
      self:ChangeShortCutItem(self.define.playDesign)
    end
    ShowGameTips(self.define.shortCut[id].tip, 3)
    if GetInst("UIManager"):GetCtrl("DeveloperModeSet") then
      GetInst("UIManager"):GetCtrl("DeveloperModeSet"):CloseBtnOnClicked()
    end
  end
  
  if self:CheckShortCut() then
    MessageBox(31, GetS(20132), function(btn)
      if btn == "left" then
        return
      elseif btn == "right" then
        ChangeItem()
      end
    end, nil, nil, nil, true)
  else
    ChangeItem()
  end
end

function DeveloperQuickEntryCtrl:CheckShortCut()
  for i = 1, MAX_SHORTCUT do
    local index = i - 1 + ClientBackpack:getShortcutStartIndex()
    local grid = ClientBackpack:index2Grid(index)
    local itemId = grid:getItemID()
    local meshType = grid:getItemMeshType()
    if meshType and (meshType == CUSTOM_GEN_MESH or meshType == FULLY_CUSTOM_GEN_MESH or meshType == IMPORT_MODEL_GEN_MESH) then
      return true
    end
    if itemId == ITEM_LETTERS or itemId == ITEM_BLUEPRINT then
      return true
    end
  end
  return false
end

function DeveloperQuickEntryCtrl:ChangeShortCutItem(itemTable)
  for i = 1, MAX_SHORTCUT do
    local index = i - 1 + ClientBackpack:getShortcutStartIndex()
    local grid = ClientBackpack:index2Grid(index)
    ClientBackpack:setItem(itemTable[i], index, 1)
  end
end

function DeveloperQuickEntryCtrl:GetPopularityByUin()
  function call_back(ret_)
    if ret_ and ret_.ret == 0 and ret_.data and ret_.data.creator then
      self.define.popularity = ret_.data.creator.map_score or 0
      
      if ret_.data.creator.ext_score then
        self.define.popularity = self.define.popularity + ret_.data.creator.ext_score
      end
      if ret_.data.creator.level then
        self.define.creatorLv = ret_.data.creator.level
      end
    else
      self.define.popularity = 0
      self.define.creatorLv = 0
    end
    self.view:SetCreatorInfo()
    self.view:SetPopularity()
    if self.view.becomeCreatorBtn:IsShown() then
      standReportEvent("50", "MINI_DEVELOPER_TOOLS", "CertifiedDeveloper", "view")
    end
  end
  
  local url_ = g_http_root_map .. "miniw/profile?act=getCreatorInfo&op_uin=" .. AccountManager:getUin() .. "&" .. http_getS1Map()
  ns_http.func.rpc(url_, call_back, nil, nil, true)
end

function DeveloperQuickEntryCtrl:UpdateMapShareState()
  local state = self.model:ReSetMapShareState()
  self.view:UpdateMapShareState(state)
  return state
end

function DeveloperQuickEntryCtrl:MapShareBtnOnClick()
  local state = self.model:ReSetMapShareState()
  local shareType = 1
  if state == self.define.mapShareState.notShare then
    standReportEvent("50", "MINI_DEVELOPER_TOOLS", "UploadMap", "click")
  elseif state == self.define.mapShareState.shared then
    standReportEvent("50", "MINI_DEVELOPER_TOOLS", "UpdateShare", "click")
  elseif state == self.define.mapShareState.check then
    standReportEvent("50", "MINI_DEVELOPER_TOOLS", "Reviewing", "click")
  elseif state == self.define.mapShareState.recheck then
    standReportEvent("50", "MINI_DEVELOPER_TOOLS", "Rechecking", "click")
  end
  
  local function OpenShareArchiveFrame(shareType)
    local wdesc = AccountManager:getCurWorldDesc()
    if wdesc then
      local param = {}
      param.archiveIndex = 0
      param.shareType = shareType
      param.worldId = wdesc.worldid
      param.from = 3
      GetInst("UIManager"):Open("ShareArchive", param)
    end
  end
  
  if state == self.define.mapShareState.check then
    local function callback(sType)
      if sType == "right" then
        return
      end
      local wdesc = AccountManager:getCurWorldDesc()
      if wdesc then
        AccountManager:requestOpenOWorld(wdesc.worldid, 0, 0, 0, 0, -1, 0, 0, 0, 1)
      end
      threadpool:work(function()
        threadpool:wait(0.1)
        OpenShareArchiveFrame(shareType)
      end)
    end
    
    MessageBox(5, GetS(10654), callback)
    GetInst("MessageBoxFrameMgr"):SetClientString("")
    return
  elseif state == self.define.mapShareState.recheck then
    ShowGameTips(GetS(10655), 3)
    return
  elseif state == self.define.mapShareState.shared then
    shareType = 2
  end
  OpenShareArchiveFrame(shareType)
end

function MapShareCancelBtnOnClick()
  local ctrl = GetInst("UIManager"):GetCtrl("DeveloperQuickEntry")
  if ctrl then
    ctrl:MapShareCancelBtnOnClick()
  end
end

function DeveloperQuickEntryCtrl:MapShareCancelBtnOnClick()
  local function callback(sType)
    if sType == "right" then
      return
    end
    local wdesc = AccountManager:getCurWorldDesc()
    if wdesc then
      local frame = getglobal("DeveloperQuickEntryShareMapProgressFrame")
      AccountManager:requestAbortOpenWorld(wdesc.worldid)
      ShowGameTips(GetS(34646), 3)
      if frame then
        frame:Hide()
      end
    end
  end
  
  MessageBox(5, GetS(25771), callback)
end

function DeveloperQuickEntryShareMapProgressFrame_OnLoad()
  DeveloperQuickEntryShareMapProgressFrame_AddGameEvent()
end

function DeveloperQuickEntryShareMapProgressFrame_AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.WorldChange, function(context)
    NewEventBridgeOldEvent(GameEventType.WorldChange, context)
    arg1 = GameEventType.WorldChange
    DeveloperQuickEntryShareMapProgressFrame_OnEvent()
  end)
end

function DeveloperQuickEntryShareMapProgressFrame_OnEvent()
  if ClientCurGame and ClientCurGame:isInGame() then
    if arg1 == "GE_WORLD_CHANGE" then
      print("DeveloperQuickEntryShareMapProgressFrame_OnEvent:")
      local ge = GameEventQue:getCurEvent()
      if ge then
        local owid = ge.body.worldchange.owid
        local wdesc = AccountManager:getCurWorldDesc()
        local frame = getglobal("DeveloperQuickEntryShareMapProgressFrame")
        local progress = getglobal("DeveloperQuickEntryShareMapProgressFrameBarProgress")
        local txtProgress = getglobal("DeveloperQuickEntryShareMapProgressFrameRatio")
        if wdesc and owid == wdesc.worldid then
          print("wdesc.realowneruin = ", wdesc.realowneruin)
          if AccountManager:getUin() == wdesc.realowneruin then
            local openpushtype = wdesc.openpushtype
            local openpushprocess = wdesc.openpushprocess
            print("openpushtype = ", openpushtype, ", openpushprocess = ", openpushprocess)
            if openpushtype == 1 then
              if not frame:IsShown() then
                frame:Show()
              end
              local width = math.floor(396 * openpushprocess / 100)
              local text = openpushprocess .. "%"
              progress:SetWidth(width)
              txtProgress:SetText(text)
              if 100 <= openpushprocess then
                frame:Hide()
              end
            elseif frame:IsShown() and openpushtype == 0 then
              if GetInst("MessageBoxFrameMgr"):IsShown() then
                GetInst("MessageBoxFrameMgr"):GetCtrl():MessageBoxFrameRightBtn_OnClick()
              end
              DeveloperStoreSetting(AccountManager:getUin(), owid)
              frame:Hide()
              ShowGameTips(GetS(33208), 3)
            else
              frame:Hide()
            end
          else
            frame:Hide()
          end
        else
          frame:Hide()
        end
      end
    end
    if GetInst("UIManager"):GetCtrl("DeveloperQuickEntry") then
      GetInst("UIManager"):GetCtrl("DeveloperQuickEntry"):UpdateMapShareState()
    end
    local ctrl = GetInst("MiniUIManager"):GetCtrl("ExitGameMenu")
    if ctrl and ctrl.RefreshUploadBtn then
      ctrl:RefreshUploadBtn()
    end
  else
    local frame = getglobal("DeveloperQuickEntryShareMapProgressFrame")
    if frame:IsShown() then
      frame:Hide()
    end
  end
end
