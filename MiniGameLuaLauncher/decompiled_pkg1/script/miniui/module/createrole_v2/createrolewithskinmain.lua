local CreateRoleWithSkinMain = Class("CreateRoleWithSkinMain", ClassList.MiniUICommonNodeClass)
F12_RELOAD("CreateRoleWithSkinMain")

function DebugCreateRolePrint(text, ...)
  do return end
  if GetClientInfo():isPC() then
    print("albert>>\229\136\155\232\167\146v2 " .. text, ...)
  elseif GetClientInfo():isAndroid() then
    g_ASLog("albert>>\229\136\155\232\167\146v2 " .. text, ...)
  end
end

local function _DebugGuideLog(...)
  DebugGuideLog("CreateRole", ...)
end

function DebugCreateRoleToast(text)
end

function CreateRoleWithSkinMain:onLoad()
  DebugCreateRolePrint("CreateRoleWithSkinMain:onLoad")
  if not self.rootNode then
    return
  end
  UIActorBodyManager:releaseActorBody()
  self.rootNode:makeFullScreen()
  self.rootNode:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.model = ClassList.CreateRoleWithSkinModel:new()
  self.view = ClassList.CreateRoleWithSkinView:new()
  self.view.rootNode = self.rootNode
  self.view:onLoad()
  self:registerEventCallbacks()
  DebugCreateRolePrint("CreateRoleWithSkinMain:onLoad finish")
  self.hasCreateRoleGuide = false
  self.preventButtonClick = false
end

function CreateRoleWithSkinMain:init(param)
  if not self.rootNode then
    return
  end
  self:InitData()
  self.model:init(param, self.define)
  self.view:init(self.define)
end

function CreateRoleWithSkinMain:onShow()
  SetIsShowLobby(false)
  DebugCreateRolePrint("CreateRoleWithSkinMain:onShow")
  StatisticsTools:reportFirebaseAnalytic("create_role", nil)
  GetIWorldConfig():setGameData("physxparam", 0)
  DebugMgr:setRenderInfoPhysx(false)
  self.view:InitActor()
  self:ReloadDataAndRefreshAvatars()
  StatisticsTools:reportFirebaseAnalytic("create_role_avatar_show", nil)
  if not self.model:ShopDataLoadSuccessFinish() then
    self:LoadNetworkDataErrorDeal()
  end
  self:RandomNameBtnClicked()
  self.view:SetMonthBtnText(self.model.birthMonth)
  self.view:SetYearBtnText(self.model.birthYear)
  self.avatarIsRandom = nil
  g_DelayedTaskMgr:PushTask(function()
    if GetClientInfo():isPC() then
      ShowOverseaPolisyFrame()
    end
  end, "ShowOverseaPolisyFrame")
  local uin = AccountManager:getUin()
  if 1000 < uin then
    SetGuideStep(3)
  end
  BattlePassRedTagClass.hasCreatePlayer = true
  if not GetClientInfo():isPC() and GetCreateRoleAgeABTest() then
    self.view.btn_birthday:setVisible(false)
    self:ShowAgeWindows({
      callback = self.SetBirthYear,
      main = self
    })
    self:ViewReport("Birthdaypopup", "view")
  else
    if not ns_version.agecollection_v1_config or ns_version.agecollection_v1_config and ns_version.agecollection_v1_config.display_status == 1 then
      local c1 = self.view.btn_birthday:getController("button")
      local c2 = self.rootNode:getController("c2")
      if c1 and c2 then
        c1:setSelectedIndex(1)
        c2:setSelectedIndex(1)
      end
    end
    if GetClientInfo():isPC() then
      self.view.mobileProgressBar:setVisible(false)
      self.view.pcProgressBar:setVisible(true)
    else
      local scene = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
      local sceneWidth = scene:getWidth()
      local sceneHeight = scene:getHeight()
      if tonumber(sceneHeight / sceneWidth) < 0.55 then
        self.view.mobileProgressBar:setVisible(true)
        self.view.pcProgressBar:setVisible(false)
      else
        self.view.mobileProgressBar:setVisible(false)
        self.view.pcProgressBar:setVisible(true)
      end
    end
    local OverseaPolisyFrameTimer = GetInst("MiniUIScheduler"):regPrivate(self.view.rootNode, function(dt)
      DebugCreateRolePrint("uin == ", AccountManager:getUin())
      self:ViewReport("main_page", "view")
      self:ViewReport("Birthdaybutton", "view")
      standReportEvent("36", "tech_reg_page", "", "page_show", {
        standby1 = {
          page = 2,
          adid = MINIW__GetIDFA and MINIW__GetIDFA() or ""
        }
      })
      TechRecordUtils.RecordResp("36", ETechRecordType.CreateRole_Page_Show, ETechRecordCode.OK)
    end, 0.5, 0, 0, false)
  end
  self.age = 0
  self.isAgePlay = false
  DebugCreateRolePrint("CreateRoleWithSkinMain:onShow finish")
  self.initActorTimerTimes = 0
  local OverseaPolisyFrameTimer2 = GetInst("MiniUIScheduler"):regPrivate(self.view.rootNode, function(dt)
    self.initActorTimerTimes = self.initActorTimerTimes + 1
    if self.model.shopDataLoadFinish and self.model:ShopDataLoadSuccessFinish() and not self.actorInitFinish then
      self.view:ClearActorSkin()
      self.view:InitActor()
      self.actorInitFinish = true
      DebugCreateRolePrint("CreateRoleWithSkinMain:onShow finish bbbbb", self.initActorTimerTimes)
    end
  end, 0, 9999, 0.5, false)
end

function CreateRoleWithSkinMain:ShowAgeWindows(param)
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/newcreaterole_v2"
  })
  GetInst("MiniUIManager"):OpenUI("comp_popup2", "miniui/miniworld/newcreaterole_popup", "CreateRoleAgeAutoGen", param)
end

function CreateRoleWithSkinMain:LoadNetworkDataErrorDeal()
  self.nRetryTimesCount = 0
  DebugCreateRolePrint("CreateRoleWithSkinMain LoadNetworkDataErrorDeal")
  self.shopDataReloadTimer = GetInst("MiniUIScheduler"):regPrivate(self.view.rootNode, function(dt)
    self.nRetryTimesCount = self.nRetryTimesCount + 1
    self:ReloadDataAndRefreshAvatars()
    if self.model:ShopDataLoadSuccessFinish() then
      GetInst("MiniUIScheduler"):unreg(self.shopDataReloadTimer)
    elseif self.nRetryTimesCount >= 100 then
      DebugCreateRolePrint("CreateRoleWithSkinMain ShopDataLoad error so mush times")
    end
  end, 0.5, 100, 0.5, false)
end

function CreateRoleWithSkinMain:ReloadDataAndRefreshAvatars()
  self:Refresh()
  if self.model:ShopDataLoadSuccessFinish() then
    self:PartTypeBtnClicked(2)
  end
end

function CreateRoleWithSkinMain:onHide()
  self:setOperateUI(false)
end

function CreateRoleWithSkinMain:onRemove()
  self:setOperateUI(false)
end

function CreateRoleWithSkinMain:unRegister()
end

function CreateRoleWithSkinMain:registerEventCallbacks()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_OK, UIEventType_Click, function(obj, context)
    if not GetClientInfo():isPC() and GetInst("MiniUIManager"):IsShown("CreateRoleAge") then
      DebugGuideLog("\229\185\180\233\190\132\229\188\185\231\170\151\230\156\170\229\133\179\233\151\173\239\188\140\231\166\129\230\173\162\229\174\140\230\136\144")
      return
    end
    if not GetCreateRoleAgeABTest() and ns_version.agecollection_v1_config and ns_version.agecollection_v1_config.filling_requirement == 1 and self.age == 0 then
      self:AgeMustTips(true)
      return
    end
    if self.tryingLogin then
      return
    end
    self.tryingLogin = true
    if self.schedulerKey then
      GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
      self.schedulerKey = nil
    end
    self.schedulerKey = GetInst("MiniUIScheduler"):regPrivate(self.view.rootNode, function(dt)
      self.tryingLogin = false
    end, 0, 0, self.loginProtectDeley, false)
    pcall(gFunc_LogTimeStamp, "CreateRole btn_OK click Start")
    DebugCreateRolePrint("btn_OK click, is multi click:", tostring(self.tryingLogin))
    threadpool:work(function()
      threadpool:wait(0)
      DebugABTest("\229\166\130\230\158\156\230\173\164\229\137\141\230\178\161\230\156\137\230\139\137\229\136\176ABTest\239\188\140\229\136\153\229\134\141\230\139\137\229\143\150\228\184\128\230\172\161,\230\156\137\231\154\132\232\175\157\229\176\177\231\148\168\231\188\147\229\173\152\231\154\132")
      ABTestMgr.LoadABTestAccount(true)
      MainLobbyMgr:SetLobbyMgrStatus(G_LobbyMgrStatus.Init)
      GetInst("GuideConfig"):ChooseConfig()
      self:comfirmSettings()
    end)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.progressBarAge, UIEventType_Changed, function(obj, context)
    self:ChangeAge(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.progressBarAgeLong, UIEventType_Changed, function(obj, context)
    self:ChangeAge(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_custom_head, UIEventType_Click, function(obj, context)
    self:PartTypeBtnClicked(2)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_custom_cloth, UIEventType_Click, function(obj, context)
    self:PartTypeBtnClicked(3)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_custom_pants, UIEventType_Click, function(obj, context)
    self:PartTypeBtnClicked(4)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_custom_shoes, UIEventType_Click, function(obj, context)
    self:PartTypeBtnClicked(5)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_custom_suit, UIEventType_Click, function(obj, context)
    self:PartTypeBtnClicked(6)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_random, UIEventType_Click, function(obj, context)
    self:RandomAvatarBtnClicked(context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_dice, UIEventType_Click, function(obj, context)
    self:RandomNameBtnClicked(context)
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.list_custom_head, "GList.itemRenderer", function(comp, idx, obj)
    self:RenderHeadItemNode(idx, obj)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.list_custom_head, UIEventType_ClickItem, function(obj, context)
    self:onClickHeadListItem(context)
  end)
  self.view.list_custom_head:setNumItems(self.view.list_custom_head:numChildren())
  GetInst("MiniUIComponents"):setCallback(self.view.list_custom_cloth, "GList.itemRenderer", function(comp, idx, obj)
    self:RenderClothItemNode(idx, obj)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.list_custom_cloth, UIEventType_ClickItem, function(obj, context)
    self:onClickClothListItem(context)
  end)
  self.view.list_custom_cloth:setNumItems(self.view.list_custom_cloth:numChildren())
  GetInst("MiniUIComponents"):setCallback(self.view.list_custom_pants, "GList.itemRenderer", function(comp, idx, obj)
    self:RenderPantsItemNode(idx, obj)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.list_custom_pants, UIEventType_ClickItem, function(obj, context)
    self:onClickPantsListItem(context)
  end)
  self.view.list_custom_pants:setNumItems(self.view.list_custom_pants:numChildren())
  GetInst("MiniUIComponents"):setCallback(self.view.list_custom_shoes, "GList.itemRenderer", function(comp, idx, obj)
    self:RenderShoesItemNode(idx, obj)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.list_custom_shoes, UIEventType_ClickItem, function(obj, context)
    self:onClickShoesListItem(context)
  end)
  self.view.list_custom_shoes:setNumItems(self.view.list_custom_shoes:numChildren())
  GetInst("MiniUIComponents"):setCallback(self.view.list_custom_suit, "GList.itemRenderer", function(comp, idx, obj)
    self:RenderSuitItemNode(idx, obj)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.list_custom_suit, UIEventType_ClickItem, function(obj, context)
    self:onClickSuitListItem(context)
  end)
  self.view.list_custom_suit:setNumItems(self.view.list_custom_suit:numChildren())
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.text_name, UIEventType_KeyReturn, function(obj, context, text)
    local tobj = tolua.cast(obj, "miniui.GTextInput")
    if obj.getText then
      local t = obj:getText()
      self.model:SetCurNickName(t)
      self.view:RefreshNameShow(t)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.text_name, UIEventType_LostFocus, function(obj, context, text)
    local tobj = tolua.cast(obj, "miniui.GTextInput")
    if obj.getText then
      local t = obj:getText()
      self.model:SetCurNickName(t)
      self.view:RefreshNameShow(t)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.text_name, UIEventType_GainFocus, function(obj, context)
    if self.preventButtonClick then
      return
    end
    self:ViewReport("type_name_button", "click")
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.text_name, UIEventType_TextChange, function(obj, context)
    self.isRandomName = false
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_birthday, UIEventType_Click, function(obj, context)
    self:OnClickBirth(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_birthday, UIEventType_TouchBegin, function(obj, context)
    self.view:ScaleBirthdayBtn(0.98)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_birthday, UIEventType_TouchEnd, function(obj, context)
    self.view:ScaleBirthdayBtn(1)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_month, UIEventType_Click, function(obj, context)
    self.view:ShowMonthList(not self.view.MonthIsShow)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_year, UIEventType_Click, function(obj, context)
    self.view:ShowYearList(not self.view.YearIsShow)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.list_month_list, UIEventType_ClickItem, function(obj, context)
    self:OnClickMonthItem(obj, context)
  end)
  if self.view.list_year_list then
    GetInst("MiniUIEventDispatcher"):addEventListener(self.view.list_year_list, UIEventType_ClickItem, function(obj, context)
      self:OnClickYearItem(obj, context)
    end)
    GetInst("MiniUIComponents"):setCallback(self.view.list_year_list, "GList.itemRenderer", function(comp, idx, obj)
      self:RenderItemNode(idx, obj)
    end)
    self.view.list_year_list:setVirtual()
    self.view.list_year_list:setNumItems(100)
  end
end

function CreateRoleWithSkinMain:onClickHeadListItem(context)
  if self.preventButtonClick then
    return
  end
  local itemNode = tolua.cast(context:getData(), "miniui.GButton")
  local clickIndex = itemNode:getCustomData()
  self:UseSkinPart(clickIndex)
  self.avatarIsRandom = false
  self:PartCellBtnClickedReport(2, clickIndex)
end

function CreateRoleWithSkinMain:RenderHeadItemNode(idx, obj)
  idx = idx + 1
  obj = tolua.cast(obj, "miniui.GButton")
  obj:setCustomData(idx)
end

function CreateRoleWithSkinMain:onClickClothListItem(context)
  if self.preventButtonClick then
    return
  end
  local itemNode = tolua.cast(context:getData(), "miniui.GButton")
  local clickIndex = itemNode:getCustomData()
  self:UseSkinPart(clickIndex)
  self.avatarIsRandom = false
  self:PartCellBtnClickedReport(3, clickIndex)
end

function CreateRoleWithSkinMain:RenderPantsItemNode(idx, obj)
  idx = idx + 1
  obj = tolua.cast(obj, "miniui.GButton")
  obj:setCustomData(idx)
end

function CreateRoleWithSkinMain:onClickPantsListItem(context)
  if self.preventButtonClick then
    return
  end
  local itemNode = tolua.cast(context:getData(), "miniui.GButton")
  local clickIndex = itemNode:getCustomData()
  self:UseSkinPart(clickIndex)
  self.avatarIsRandom = false
  self:PartCellBtnClickedReport(4, clickIndex)
end

function CreateRoleWithSkinMain:RenderClothItemNode(idx, obj)
  idx = idx + 1
  obj = tolua.cast(obj, "miniui.GButton")
  obj:setCustomData(idx)
end

function CreateRoleWithSkinMain:onClickShoesListItem(context)
  if self.preventButtonClick then
    return
  end
  local itemNode = tolua.cast(context:getData(), "miniui.GButton")
  local clickIndex = itemNode:getCustomData()
  self:UseSkinPart(clickIndex)
  self.avatarIsRandom = false
  self:PartCellBtnClickedReport(5, clickIndex)
end

function CreateRoleWithSkinMain:RenderShoesItemNode(idx, obj)
  idx = idx + 1
  obj = tolua.cast(obj, "miniui.GButton")
  obj:setCustomData(idx)
end

function CreateRoleWithSkinMain:onClickSuitListItem(context)
  if self.preventButtonClick then
    return
  end
  local itemNode = tolua.cast(context:getData(), "miniui.GButton")
  local clickIndex = itemNode:getCustomData()
  self:SelectSkin(clickIndex)
  self.avatarIsRandom = false
  self:SuitCellBtnClickedReport(6, clickIndex)
end

function CreateRoleWithSkinMain:RenderSuitItemNode(idx, obj)
  idx = idx + 1
  obj = tolua.cast(obj, "miniui.GButton")
  obj:setCustomData(idx)
end

function CreateRoleWithSkinMain:SelectSkin(index)
  local skinListData = self.model:GetSkinListData()
  if skinListData[index] then
    self.model:RecordCurPart(self.define.PART_TYPE.SUIT, 1000, skinListData[index].ID)
    self.view:ShowSelectActor(skinListData[index])
  end
end

function CreateRoleWithSkinMain:comfirmSettings()
  local cost_time = os.time()
  _DebugGuideLog("\229\136\155\232\167\146\232\175\183\230\177\1301")
  DebugCreateRolePrint("comfirmSettings")
  local name = self.model.nickName
  if not self:checkNameIsOK(name) then
    return
  end
  DebugCreateRolePrint("comfirmSettings check name OK", tostring(name))
  local user_birth = {
    month = self.model.birthMonth,
    year = self.model.birthYear
  }
  local avatarRandomStandby3 = 2
  if self.avatarIsRandom == true then
    avatarRandomStandby3 = 0
  elseif self.avatarIsRandom == false then
    avatarRandomStandby3 = 1
  end
  local parts = self.model:GetCurPartsRecord()
  local dressUpData = {}
  if parts then
    if parts[self.define.PART_TYPE.SUIT] then
      dressUpData = parts[self.define.PART_TYPE.SUIT].ModelID
    else
      for _, value in pairs(parts) do
        table.insert(dressUpData, {
          value.Uin,
          value.ModelID
        })
      end
    end
  end
  local ret = false
  local createRoleRetCode = 0
  local failStr = ""
  local errorStep = 0
  LoginManager.protectNickName = name
  setkv("protectNickName", name)
  self:ViewReport("Gobutton", "click", user_birth, name, avatarRandomStandby3)
  StatisticsTools:reportFirebaseAnalytic("create_role_click", nil)
  DebugCreateRolePrint("comfirmSettings ready send to service")
  local uin = AccountManager:getUin()
  DebugCreateRolePrint("name == ", tostring(name), "uin == ", tostring(uin))
  DebugCreateRolePrint("birthday == ", user_birth.year, user_birth.month)
  if not self:checkNameIsOK(name) then
    return
  end
  if IsStandAloneMode() then
    local data = {
      name = name,
      user_birth = user_birth,
      dressUpData = dressUpData
    }
    setkv("CreateRoleData", JSON:encode(data), "standmode", 1)
  end
  self:SetPreventButtonClick(true)
  TechRecordUtils.RecordReq("36", ETechRecordType.CreateRole_Req)
  if not parts[self.define.PART_TYPE.SUIT] then
    DebugCreateRolePrint("comfirmSettings send to service path 1")
    ret, createRoleRetCode, errorStep = AccountManager:requestModifyRole(name, 2, 0, nil, user_birth, nil, nil, dressUpData)
  else
    DebugCreateRolePrint("comfirmSettings send to service path 2")
    ret, createRoleRetCode, errorStep = AccountManager:requestModifyRole(name, 2, 0, nil, user_birth, nil, nil, dressUpData)
  end
  DebugCreateRolePrint("comfirmSettings requestModifyRole finish", tostring(ret))
  local resultNickName = AccountManager:getNickName()
  if resultNickName == nil or string.len(resultNickName) == 0 then
    ret = false
    DebugCreateRolePrint("comfirmSettings requestModifyRole fail nickName result ==", tostring(resultNickName))
    ShowGameTips(GetS(50162), 3)
  end
  if ret == true then
    if #dressUpData == 0 then
      setkv("need_to_dressup_createrolegift", self.DRESS_UP_MODE.EMPTY_AVATAR)
    elseif not parts[self.define.PART_TYPE.SUIT] then
      setkv("need_to_dressup_createrolegift", self.DRESS_UP_MODE.AVATAR)
    else
      setkv("need_to_dressup_createrolegift", self.DRESS_UP_MODE.SKIN)
      setkv("need_to_dressup_createrolegift_id", parts[self.define.PART_TYPE.SUIT].ModelID)
    end
  else
    local codeStepStr = " code [" .. tostring(createRoleRetCode) .. "]."
    if errorStep == 2 then
      codeStepStr = codeStepStr .. "], interface [ shopsvr.skin_role_free ]."
      failStr = "shopsvr.skin_role_free fail." .. codeStepStr
    elseif errorStep == 1 then
      codeStepStr = codeStepStr .. "], interface [ shopsvr.avatar_skin_role_free ]."
      failStr = "shopsvr.avatar_skin_role_free fail." .. codeStepStr
    else
      codeStepStr = codeStepStr .. "], interface [ baseinfo.update ]."
      failStr = "requestModifyRole fail." .. codeStepStr
    end
  end
  if ret == 0 or ret == true then
    LoginService:UpdateAuthParams({isnewuser = false})
    threadpool:work(function()
      WWW_file_version()
      _DebugGuideLog("\229\136\155\232\167\146\229\174\140\230\136\1441 cost_time=", os.time() - cost_time)
      cost_time = os.time()
      DebugCreateRolePrint("requestModifyRole success")
      DebugCreateRoleToast("create_role finish success")
      MiniLobbyFrame_TryToDressUpCreateRoleGift()
      TechRecordUtils.RecordResp("36", ETechRecordType.CreateRole_Req, ETechRecordCode.OK)
      TechRecordUtils.RecordResp("36", ETechRecordType.CreateRole_Finish, ETechRecordCode.OK)
      self:ViewReport("Createfinish", "success", user_birth, name, avatarRandomStandby3)
      
      local function callback()
        local hasNotGuide = self:HasNotGuide()
        _DebugGuideLog("\229\136\155\232\167\146\229\174\140\230\136\1443 cost_time=", os.time() - cost_time, ",hasNotGuide=", hasNotGuide)
        cost_time = os.time()
        self:onCreateRoleFinish(true)
        if not self:HasNotGuide() then
          local time1 = socket.gettime()
          _DebugGuideLog("\229\143\175\232\131\189onCreateRoleFinish\232\167\166\229\143\145\229\164\167\229\142\133\230\137\147\229\188\128\228\186\134\239\188\140\230\156\137\229\164\167\229\142\133\229\188\149\229\175\188\232\167\166\229\143\145")
          threadpool:work(function()
            threadpool:wait(0)
            threadpool:wait(1.5)
            _DebugGuideLog("\230\152\190\231\164\186\229\188\149\229\175\188 cost_time=", socket.gettime() - time1)
            GetInst("MiniUIGuideMgr"):DisplayGuide(true, true)
          end)
          _DebugGuideLog("\233\154\144\232\151\143\229\188\149\229\175\188")
          GetInst("MiniUIGuideMgr"):DisplayGuide(false, true)
        end
        if not self.hasCreateRoleGuide then
          _DebugGuideLog("\229\133\179\233\151\173\229\136\155\232\167\146\233\161\181\233\157\162")
          GetInst("MiniUIManager"):CloseUI("CreateRoleWithSkinMain")
        else
          _DebugGuideLog("\229\189\147\229\137\141\233\161\181\233\157\162\230\156\137\229\188\149\229\175\188\239\188\140\230\154\130\228\184\141\229\133\179\233\151\173\229\136\155\232\167\146\233\161\181\233\157\162")
        end
        _DebugGuideLog("\229\136\155\232\167\146\229\174\140\230\136\1444 cost_time=", os.time() - cost_time)
        DebugCreateRolePrint("create_role and enter lobby finish")
      end
      
      if GetInst("MiniUIGuideMgr"):IsNeedWait() then
        _DebugGuideLog("\229\136\155\232\167\146\229\174\140\230\136\1442-1", os.time() - cost_time)
        cost_time = os.time()
        threadpool:work(function()
          local curTime = os.time()
          local seq = gen_gid()
          while true do
            local isOK = true
            if GetClientInfo():isApple() and GameEnum.eModuleSwitch.eNewDeepLinkJump then
              isOK = GetClientInfo():getSchemeJson() ~= ""
            end
            if isOK and ABTestMgr.HasABTestDataAccount() and GetInst("MiniUIGuideMgr"):GetNewMachineAndUser() then
              callback()
              return
            end
            if os.time() - curTime >= 2 then
              callback()
              return
            end
          end
        end)
      else
        _DebugGuideLog("\229\136\155\232\167\146\229\174\140\230\136\1442-2", os.time() - cost_time)
        cost_time = os.time()
        callback()
      end
      if self.schedulerKey then
        GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
        self.schedulerKey = nil
      end
    end)
  else
    self:SetPreventButtonClick(false)
    DebugCreateRolePrint("error requestModifyRole fail", failStr)
    DebugCreateRoleToast("create_role finish fail")
    self:ViewReport("Createfinish", "failed", {failStr})
    TechRecordUtils.RecordResp("36", ETechRecordType.CreateRole_Req, createRoleRetCode, {detail = failStr})
    self:onCreateRoleFinish(false, failStr)
    if self.schedulerKey then
      GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
      self.schedulerKey = nil
    end
    self.tryingLogin = false
  end
end

function CreateRoleWithSkinMain:InitData(param)
  self.define = {}
  self.define.PART_TYPE = {
    HEAD = 1,
    CLOTH = 4,
    PANTS = 6,
    SHOES = 7,
    SUIT = 11,
    SkinColor = 10
  }
  self.define.tabType = {
    none = 0,
    customSkinLib = 1,
    ownedCustomSkinLib = 2
  }
  self.define.actorView = {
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
      25,
      -320
    },
    actorScale = 1,
    actorPosition2 = {
      0,
      -10,
      -320
    },
    actorScale2 = 1,
    actorId = 4000,
    actorAnimType = 3,
    actorBodyType = 3,
    actorDefaultSkin = {
      {partId = 2, partType = 1},
      {partId = 3, partType = 4},
      {partId = 4, partType = 6}
    },
    actorRotateAngle = -25,
    actorAnimId = 100100,
    actorComparePos1 = 170,
    actorComparePos2 = 410,
    actorComparePos3 = 30,
    actorCompareAngle = 360
  }
  self.define.skinType = {
    none = 0,
    skin = 1,
    customSkinPart = 2,
    customSkin = 3,
    changeSkin = 4
  }
  self.define.dress = {
    partTypes = {
      {
        index = 1,
        partType = self.define.PART_TYPE.SkinColor,
        nameID = 9277,
        icon = ".png",
        oID = "AllTab",
        reportID = 6
      },
      {
        index = 2,
        partType = self.define.PART_TYPE.HEAD,
        nameID = 9235,
        icon = "icon_custom_head.png",
        oID = "HeadDressTab",
        reportID = 1
      },
      {
        index = 3,
        partType = self.define.PART_TYPE.CLOTH,
        nameID = 9238,
        icon = "icon_custom_cloth.png",
        oID = "JacketTab",
        reportID = 2
      },
      {
        index = 4,
        partType = self.define.PART_TYPE.PANTS,
        nameID = 9239,
        icon = "icon_custom_pants.png",
        oID = "TrousersTab",
        reportID = 3
      },
      {
        index = 5,
        partType = self.define.PART_TYPE.SHOES,
        nameID = 9240,
        icon = "icon_custom_shoes.png",
        oID = "ShoesTab",
        reportID = 4
      },
      {
        index = 6,
        partType = self.define.PART_TYPE.SUIT,
        nameID = 9240,
        icon = ".png",
        oID = "ShoesTab",
        reportID = 5
      }
    },
    partAnims = {
      100401,
      nil,
      nil,
      100402,
      100403,
      100404,
      nil,
      100405,
      nil
    },
    offsetX = -15,
    offsetY = 12,
    tabHeight = 68
  }
  self.define.skinPartTypeNum = 11
  self.define.skinPartType = {
    none = 0,
    head = 1,
    face = 2,
    mask = 3,
    coat = 4,
    glove = 5,
    pants = 6,
    shoes = 7,
    back = 8,
    footprint = 9
  }
  self.define.wishListEmptyTips = 9280
  self.define.partListView = {
    width = 450,
    height = 543,
    cellCountOfRow = 3,
    startOffsetX = 5,
    offsetX = 147,
    offsetY = 10,
    cellWidth = 132,
    cellHeight = 180
  }
  self.define.part = {
    iconPath = "ui/roleicons/avatar_icon1000_%s.png",
    defaultIconPath = "ui/roleicons/sdjm_bd07_no.png",
    sortBase1 = 1000000,
    sortBase2 = 10000,
    sortBase3 = 100,
    sortBase4 = 1
  }
  self.define.sortType = {
    default = 1,
    time = 2,
    priceDrop = 3,
    priceRise = 4,
    maleFirst = 5,
    famaleFirst = 6
  }
  self.define.costType = {
    none = 0,
    prop_exCoin = 1,
    coin = 2,
    prop = 3,
    bean = 4,
    prop_exBean = 5
  }
  self.define.seat = {
    seatType = {
      none = 0,
      normal = 1,
      ar = 2
    },
    titleId = {9246, 20232},
    tipsId = 20488,
    groupSeatMaxNum = 5,
    deleteFail = 773,
    messageBoxType = 5,
    messageBoxTips = 9176,
    unlockTips = 9184,
    lackCoin = 453,
    lackCoin2 = 456,
    lackBean = 4775,
    unlockSuccess = 4773,
    unlockConfirm = 3802
  }
  self.define.searchPartType = 12
  self.DRESS_UP_MODE = {
    AVATAR = 1,
    SKIN = 2,
    EMPTY_AVATAR = 3
  }
  self.loginProtectDeley = 10
end

function CreateRoleWithSkinMain:Start()
end

function CreateRoleWithSkinMain:Refresh()
  DebugCreateRolePrint("CreateRoleWithSkinMain:Refresh")
  self.model:OrganizeSkinPartDefs()
  self.model:InitTryOnSkinParts()
  self.model:OrganizeSkinSeatInfo()
  DebugCreateRolePrint("CreateRoleWithSkinMain:Refresh finish", self.model:ShopDataLoadSuccessFinish())
end

function CreateRoleWithSkinMain:Reset()
end

function CreateRoleWithSkinMain:ClearCache()
  self.model:ClearTabOpenList()
  self.model:SetCurTabType(self.define.tabType.customSkinLib)
  self.model:SetCurPartType(self.define.dress.partTypes[1].partType)
  self.model:SetCurPartIndex(0)
  self.model:SetCurPartSortType(self.define.sortType.default)
  self.model:SetCurSkinIndex(0, 0)
  self.view:ClearAllActor()
end

function CreateRoleWithSkinMain:Show(isBtnClick)
  self.view:AttachAllActor()
  self.view:UpdateSkinListView(true)
end

function CreateRoleWithSkinMain:ChangePartType(partType)
  self.model:SetCurPartType(partType)
  local curPartType = self.model:GetCurPartType()
  local skinPartTypeDefs = self.model:GetSkinPartTypeDefs(curPartType)
  local skinListData = self.model:GetSkinListData()
  local curPartsRecord = self.model:GetCurPartsHistory()
  if not skinPartTypeDefs and not skinListData then
    return
  end
  self.view:UpdatePartListView(partType, skinPartTypeDefs, skinListData, curPartsRecord[partType])
end

function CreateRoleWithSkinMain:PartTypeBtnClicked(index)
  self.tabSelectIndex = index
  local partType = self.define.dress.partTypes[self.tabSelectIndex] and self.define.dress.partTypes[self.tabSelectIndex].partType or 0
  local curPartType = self.model:GetCurPartType()
  if partType ~= curPartType then
    self:ChangePartType(partType)
    if curPartType == 11 then
      local curPartsRecord = self.model:GetCurPartsHistory()
      self.view:ClearActorSkin()
      self.view:InitActor()
      self.model:ClearPartRecord()
      for key, value in pairs(curPartsRecord) do
        if key ~= self.define.PART_TYPE.SUIT then
          self:TryOnSkinPart(value, true)
        end
      end
    end
  end
  self:PartTypeBtnClickedReport(index)
end

function CreateRoleWithSkinMain:PartTypeIndexToType(index)
  if 2 <= index and index <= 5 then
    local partTypesDef = self.define.dress.partTypes
    return partTypesDef[index].partType
  end
  return 1
end

function CreateRoleWithSkinMain:PartTypeToTypeIndex(partType)
  local partTypesDef = self.define.dress.partTypes
  for i = 1, #partTypesDef do
    local aPartTypeDef = partTypesDef[i]
    if aPartTypeDef.partType == partType then
      return aPartTypeDef.index
    end
  end
end

function CreateRoleWithSkinMain:RandomAvatarBtnClicked()
  if self.preventButtonClick then
    return
  end
  self:ClearBtnClicked()
  self.model:ClearPartHistory()
  local curPartType = self.model:GetCurPartType()
  if curPartType == 11 then
    self.view:ClearActorSkin()
    self.view:InitActor()
  end
  self.model:ClearPartRecord()
  local partList, curIndex = self.model:GetPartList()
  local customSkinDef = GetInst("ShopDataManager"):GetSkinPartDefById(partList)
  local allParts = {
    self.define.PART_TYPE.HEAD,
    self.define.PART_TYPE.CLOTH,
    self.define.PART_TYPE.PANTS,
    self.define.PART_TYPE.SHOES
  }
  for i = 1, #customSkinDef do
    self:TryOnSkinPart(customSkinDef[i], true)
    for index, part in ipairs(allParts) do
      if part == customSkinDef[i].Part then
        table.remove(allParts, index)
        break
      end
    end
  end
  local animId = self.define.dress.partAnims[4]
  self.view:GetActor():stopAllAnim()
  self.view:GetActor():playAnimBySeqId(animId)
  self.view:GetActor():playAnimBySeqId(self.define.actorView.actorAnimId)
  self.view:PlayDressUpEffect(partList)
  for i = 1, #customSkinDef do
    self.model:SortPartByTopID(customSkinDef[i].Part, customSkinDef[i].ModelID)
  end
  local curPartType = self.model:GetCurPartType()
  self:ChangePartType(curPartType)
  self.avatarIsRandom = true
  self:ViewReport("random_avatar_button", "click")
  StatisticsTools:reportFirebaseAnalytic("create_role_random_avatar_click", nil)
end

function CreateRoleWithSkinMain:TryOnSkinPart(partDef, ingoreAnim)
  if not partDef then
    return
  end
  self:UseSkin(2, {
    id = partDef.ModelID,
    body = self.view:GetActor(),
    actorView = self.view:GetActorView(),
    isUse = true
  })
  self.model:HistoryCurPart(partDef.Part, partDef.Uin, partDef.ModelID)
  self.model:RecordCurPart(partDef.Part, partDef.Uin, partDef.ModelID)
  local skinPartTypeDefs = self.model:GetSkinPartTypeDefs(partDef.Part)
  local curPartType = self.model:GetCurPartType()
  self.view:ForceSelectCell(partDef, skinPartTypeDefs, curPartType)
  if not ingoreAnim then
    local animId = self.define.dress.partAnims[partDef.Part]
    if animId then
      self.view:GetActor():stopAllAnim()
      self.view:GetActor():playAnimBySeqId(animId)
      self.view:GetActor():playAnimBySeqId(self.define.actorView.actorAnimId)
    end
  end
  self:CheckSkinPartScale()
end

function CreateRoleWithSkinMain:TakeOffSkinPart(partDef)
  if not partDef then
    return
  end
  self.model:SetTryOnSkinPart(false, partDef.Part, partDef.ModelID)
  self.model:RemovePart(partDef.Part)
  self:UseSkin(2, {
    type = partDef.Part,
    body = self.view:GetActor(),
    isUse = false
  })
  local skinPartTypeDefs = self.model:GetSkinPartTypeDefs(partDef.Part)
  local curPartType = self.model:GetCurPartType()
  self.view:ForceSelectCell(partDef, skinPartTypeDefs, curPartType, true)
  self:CheckSkinPartScale()
end

function CreateRoleWithSkinMain:GetPartDefByIndex(index)
  local curPartType = self.model:GetCurPartType()
  local skinPartTypeDefs = self.model:GetSkinPartTypeDefs(curPartType)
  local partDef
  if skinPartTypeDefs then
    partDef = skinPartTypeDefs[index]
  end
  return partDef
end

function CreateRoleWithSkinMain:ClearBtnClicked(needStatistics)
  self.model:SetTryOnSkinPart(false, nil, nil)
  self:UseSkin(2, {
    isAll = true,
    body = self.view:GetActor(),
    isUse = false
  })
  self:CheckSkinPartScale()
end

function CreateRoleWithSkinMain:CheckSkinPartScale()
  local tryOnSkinParts = self.model:GetTryOnSkinParts()
  local scaleRatio = 1
  for k, v in pairs(tryOnSkinParts) do
    if v.Resize and tonumber(v.Resize) > 0 and scaleRatio > tonumber(v.Resize) then
      scaleRatio = v.Resize
    end
  end
  self.view:GetActor():setScale(self.define.actorView.actorScale * scaleRatio * 0.8)
end

function CreateRoleWithSkinMain:UpdatePartCell(index)
  local curPartType = self.model:GetCurPartType()
  local skinPartTypeDefs = self.model:GetSkinPartTypeDefs(curPartType)
  local tryOnSkinParts = self.model:GetTryOnSkinParts()
  local partTypeIndex = self:PartTypeToTypeIndex(curPartType)
  return self.view:UpdatePartCell(index, skinPartTypeDefs, tryOnSkinParts, partTypeIndex)
end

function CreateRoleWithSkinMain:GetPartCellCount()
  local curPartType = self.model:GetCurPartType()
  local skinPartTypeDefs = self.model:GetSkinPartTypeDefs(curPartType)
  return #skinPartTypeDefs
end

function CreateRoleWithSkinMain:GetPartCellSize(index)
  local def = self.define.partListView
  local cellIndex = math.mod(index, def.cellCountOfRow)
  def.width = self.view:GetPartListView():GetRealWidth2()
  def.offsetX = math.modf(def.width / def.cellCountOfRow)
  def.startOffsetX = math.modf((def.width + def.offsetX - def.cellWidth - def.offsetX * def.cellCountOfRow) / 2)
  return def.startOffsetX + def.offsetX * cellIndex, def.offsetY, def.cellWidth, def.cellHeight
end

function CreateRoleWithSkinMain:UseSkinPart(partIndex, cell)
  self.model:SetCurPartIndex(partIndex)
  local curPartType = self.model:GetCurPartType()
  local skinPartTypeDefs = self.model:GetSkinPartTypeDefs(curPartType)
  local skinPartDef = skinPartTypeDefs[partIndex]
  if skinPartDef then
    local isTryOn = true
    local tryOnSkinParts = self.model:GetCurPartsRecord()
    for k, v in pairs(tryOnSkinParts) do
      if v.Part == skinPartDef.Part and v.ModelID == skinPartDef.ModelID then
        isTryOn = false
        break
      end
    end
    if isTryOn then
      self:TryOnSkinPart(skinPartDef)
      self.model:RecordCurPart(skinPartDef.Part, skinPartDef.Uin, skinPartDef.ModelID)
      self.model:HistoryCurPart(skinPartDef.Part, skinPartDef.Uin, skinPartDef.ModelID)
    else
      self:TakeOffSkinPart(skinPartDef)
    end
  end
end

function CreateRoleWithSkinMain:RefreshForUseSkin(param)
  local editCtrl = GetInst("UIManager"):GetCtrl("ShopCustomSkinEdit", "uiCtrlOpenList")
  if editCtrl then
    editCtrl:RefreshForUseSkin()
  else
    local curTabType = self.model:GetCurTabType()
    if curTabType == self.define.tabType.customSkinLib then
      local curPartIndex = self.model:GetCurPartIndex()
      if curPartIndex ~= 0 then
        local partListView = self.view:GetPartListView()
        self.view:UpdatePartListView(true)
        local curPartCell = partListView:cellAtIndex(curPartIndex - 1)
        local curPartType = self.model:GetCurPartType()
        local skinPartTypeDefs = self.model:GetSkinPartTypeDefs(curPartType)
        local tryOnSkinParts = self.model:GetTryOnSkinParts()
        self.view:UpdatePartCellUI(curPartIndex, skinPartTypeDefs, tryOnSkinParts, curPartCell)
        if curPartType ~= self.define.dress.partTypes[2].partType then
          GetInst("ShopDataManager"):AddPartToHistory(skinPartTypeDefs[curPartIndex].ModelID)
          self.model:GetPartHistory()
        end
        self.model:SetCurPartIndex(0)
      else
        self.view:UpdatePartListView(true)
      end
    elseif curTabType == self.define.tabType.ownedCustomSkinLib and not param.isPart then
      self.model:OrganizeSkinSeatInfo()
      if param.seatId then
        self.view:DelApplySkinDef(param.seatId)
      end
      self.view:UpdateSkinListView(true)
      local shopSkinLib = GetInst("UIManager"):GetCtrl("ShopSkinLib")
      if shopSkinLib then
        shopSkinLib.view:UpdateSkinListView(true)
      end
    end
  end
end

function CreateRoleWithSkinMain:RandomNameBtnClicked()
  if self.preventButtonClick then
    return
  end
  local nickname = DefMgr:getRandomName(0)
  setkv("protectNickName", nickname)
  self.view:NickNameMaxLengthForceChange(50)
  self.model:SetCurNickName(nickname)
  self.view:RefreshNameShow(nickname)
  self.view:InitNickNameMaxLength()
  self.isRandomName = true
  self:ViewReport("random_name_button", "click")
  StatisticsTools:reportFirebaseAnalytic("create_role_randon_name_click", nil)
end

function CreateRoleWithSkinMain:OnClickBirth(obj, context)
  DebugCreateRolePrint("CreateRoleWithSkinMain:OnClickBirth")
  self:ViewReport("Birthdaybutton", "click")
  if self.isAgePlay then
    self:AgeMustTips(false)
  end
end

function CreateRoleWithSkinMain:OnClickMonthItem(obj, context)
  DebugCreateRolePrint("CreateRoleWithSkinMain:OnClickMonthItem ")
  local itemNode = tolua.cast(context:getData(), "miniui.GButton")
  local mouthNum = itemNode:getCustomData()
  self.model:SetBirthMonth(mouthNum)
  self.view:SetMonthBtnText(mouthNum)
  self.view:ShowMonthList(not self.view.MonthIsShow)
end

function CreateRoleWithSkinMain:OnClickYearItem(obj, context)
  DebugCreateRolePrint("CreateRoleWithSkinMain:OnClickYearItem ")
  local itemNode = tolua.cast(context:getData(), "miniui.GButton")
  local clickIndex = itemNode:getCustomData()
  local year = self.model:GetYearCellData(clickIndex)
  self.model:SetBirthYear(year)
  self.view:SetYearBtnText(year)
  self.view:ShowYearList(not self.view.YearIsShow)
end

function CreateRoleWithSkinMain:RenderItemNode(idx, obj)
  local itemNode = tolua.cast(obj, "miniui.GButton")
  DebugCreateRolePrint("CreateRoleWithSkinMain:RenderItemNode ", tostring(idx))
  local data = self.model:GetYearCellData(idx)
  self.view:RefreshYearListItem(itemNode, idx, data)
  itemNode:setCustomData(idx)
end

function CreateRoleWithSkinMain:UseSkin(skinType, param)
  if skinType == self.define.skinType.skin or skinType == self.define.skinType.changeSkin then
  elseif skinType == self.define.skinType.customSkinPart then
    self:UseCustomSkinPart(param)
  elseif skinType == self.define.skinType.customSkin then
  end
end

function CreateRoleWithSkinMain:UseCustomSkinPart(param)
  if param.isUse then
    GetInst("AvatarBodyManager"):AddSkinPart(param)
  else
    GetInst("AvatarBodyManager"):DelSkinPart(param)
  end
end

function CreateRoleWithSkinMain:onCreateRoleFinish(isSuccess, failStr)
  failStr = failStr or ""
  if isSuccess then
    DebugCreateRolePrint("reportFirebaseAnalytic create_role_click_success")
    StatisticsTools:reportFirebaseAnalytic("create_role_click_success", nil)
    ReportFirstCreateRoleEventToAppFlyer()
    if gIsSingleGame then
      local uin = AccountManager:getUin()
      local nickName = AccountManager:getNickName()
      StatisticsTools:chooseRole("hello", nickName, uin)
      readStatisticsData()
      StatisticsTools:gameEvent("EnterLobby")
      local GoogleAnalytics = _G.GoogleAnalytics
      GoogleAnalytics:CreatePostBuilder():SetAction(GoogleAnalytics.Actions.CREATE_ROLE):Post()
    end
    local uin = AccountManager:getUin()
    if 1000 < uin then
      SetGuideStep(3)
    end
    statisticsGameEventNew(982, GetClientInfo():getDeviceID(), not GetClientInfo().isFirstEnterGame or GetClientInfo():isFirstEnterGame() and 1 or 2, tostring(get_game_lang()))
    statisticsGameEventNew(957, GetClientInfo():getDeviceID(), 1, ClientCurGame and ClientCurGame:getSelectRoleIndex() + 1, not GetClientInfo().isFirstEnterGame or GetClientInfo():isFirstEnterGame() and 1 or 2, tostring(get_game_lang()))
    StatisticsTools:send(true, true)
    standReportEvent("36", "tech_reg_page", "", "reg_success")
    self.hasCreateRoleGuide = false
    if GetInst("MiniUIGuideMgr") then
      _DebugGuideLog("\229\136\155\232\167\146\229\174\140\230\136\144\227\128\139\227\128\139\229\164\132\231\144\134\229\188\149\229\175\188\233\133\141\231\189\174")
      GetInst("MiniUIGuideMgr"):LoadGuideConfig(true)
      _DebugGuideLog("\230\163\128\230\181\139\229\136\155\232\167\146\229\188\149\229\175\188")
      self.hasCreateRoleGuide = GetInst("MiniUIGuideMgr"):HasGuideCreateRole() and GUIDE_ENABLE
      if self.hasCreateRoleGuide then
        _DebugGuideLog("\230\156\137\229\136\155\232\167\146\229\188\149\229\175\188")
        GetInst("MiniUIGuideMgr"):U1CheckGuide({
          SceneId = EGuideScene.CreateRole
        }, true)
        ReqMapConfig()
        local animation = self.view.rootNode:getTransition("t1")
        
        local function onContinueGuide()
          GetInst("MiniUIGuideMgr"):ContinueCurGuide()
          GetInst("MiniUIComponents"):clearCallback(animation, "Transition.play", nil)
        end
        
        local function OnShowAnimationCallBack()
          local curGuideData = GetInst("MiniUIGuideMgr"):GetCurGuideData()
          if curGuideData.GuideId == EGuideId.CreateRole_Talk_All then
            local RoleType = {Tumeimei = 3, Misira = 4}
            local roleType = RoleType.Tumeimei
            if not GetInst("GuideConfig"):IsUseOldConfig() then
              roleType = RoleType.Misira
            end
            self:PlayNPCMove(roleType, function()
              threadpool:wait(1)
              onContinueGuide()
            end)
          else
            onContinueGuide()
          end
        end
        
        GetInst("MiniUIComponents"):run(animation, "Transition.play", OnShowAnimationCallBack)
      else
        _DebugGuideLog("\230\151\160\229\136\155\232\167\146\229\188\149\229\175\188")
      end
    end
    if self:HasNotGuide() and not self.hasCreateRoleGuide then
      OldPlayerBtn_OnClick()
    end
  else
    StatisticsTools:gameEvent("EnterLobbyFail")
    statisticsGameEventNew(957, GetClientInfo():getDeviceID(), 2, ClientCurGame:getSelectRoleIndex() + 1, not GetClientInfo().isFirstEnterGame or GetClientInfo():isFirstEnterGame() and 1 or 2, tostring(get_game_lang()))
    StatisticsTools:send(true, true)
    if IsStandAloneMode() then
      ChangeStandAloneMode(true)
      StandeModeCreateRoleEnterGame()
    end
    standReportEvent("36", "tech_reg_page", "", "reg_failed", {
      standby1 = {page = 2, fail_msg = failStr}
    })
  end
end

function CreateRoleWithSkinMain:CheckFilterString(content, isShowTips)
  if isShowTips == nil then
    isShowTips = true
  end
  local ret = false
  if DefMgr:checkFilterString(content) then
    if isShowTips then
      ShowGameTips(GetS(50161), 3)
    end
    ret = true
  end
  return ret
end

function CreateRoleWithSkinMain:checkNameIsOK(nameText)
  if string.len(nameText) == 0 or nameText == "" or nameText == nil then
    ShowGameTips(GetS(50162), 3)
    InputRoleBtnEabled = true
    statisticsGameEventNew(957, GetClientInfo():getDeviceID(), 2, ClientCurGame:getSelectRoleIndex() + 1, not GetClientInfo().isFirstEnterGame or GetClientInfo():isFirstEnterGame() and 1 or 2, tostring(get_game_lang()))
    StatisticsTools:send(true, true)
    return false
  end
  if string.find(nameText, "\\n") then
    ShowGameTips(GetS(20664), 3)
    InputRoleBtnEabled = true
    statisticsGameEventNew(957, GetClientInfo():getDeviceID(), 2, ClientCurGame:getSelectRoleIndex() + 1, not GetClientInfo().isFirstEnterGame or GetClientInfo():isFirstEnterGame() and 1 or 2, tostring(get_game_lang()))
    StatisticsTools:send(true, true)
    return false
  end
  if not self.isRandomName then
    local length = string.len(nameText)
    DebugCreateRolePrint("name length=", length)
    if length > cpp_const.NAME_LEN - 1 then
      ShowGameTips(GetS(50160))
      return false
    end
  end
  if not self.isRandomName and self:CheckFilterString(nameText) then
    InputRoleBtnEabled = true
    statisticsGameEventNew(957, GetClientInfo():getDeviceID(), 2, ClientCurGame:getSelectRoleIndex() + 1, not GetClientInfo().isFirstEnterGame or GetClientInfo():isFirstEnterGame() and 1 or 2, tostring(get_game_lang()))
    StatisticsTools:send(true, true)
    return false
  end
  if string.find(nameText, "#") then
    ShowGameTips(GetS(121), 3)
    InputRoleBtnEabled = true
    statisticsGameEventNew(957, GetClientInfo():getDeviceID(), 2, ClientCurGame:getSelectRoleIndex() + 1, not GetClientInfo().isFirstEnterGame or GetClientInfo():isFirstEnterGame() and 1 or 2, get_game_lang())
    StatisticsTools:send(true, true)
    return false
  end
  return true
end

function CreateRoleWithSkinMain:ViewReport(componentID, event_code, standby1, standby2, standby3)
  DebugCreateRolePrint("CreateRoleWithSkinMain:ViewReport", componentID, event_code, standby1, standby2, standby3)
  standReportEvent("37", "NEWPLAYER_ROLE_BUILD", componentID, event_code, {
    standby1 = standby1,
    standby2 = standby2,
    standby3 = standby3
  })
end

function CreateRoleWithSkinMain:PartCellBtnClickedReport(index, cellIndex)
  local reportPartID = self.define.dress.partTypes[index] and self.define.dress.partTypes[index].reportID
  local curPartType = self.model:GetCurPartType()
  local skinPartTypeDefs = self.model:GetSkinPartTypeDefs(curPartType)
  local skinPartDef = skinPartTypeDefs[cellIndex]
  self:ViewReport("content_select", "click", reportPartID, skinPartDef.ModelID)
end

function CreateRoleWithSkinMain:SuitCellBtnClickedReport(index, cellIndex)
  local reportPartID = self.define.dress.partTypes[index] and self.define.dress.partTypes[index].reportID
  local skinListData = self.model:GetSkinListData()
  if skinListData[cellIndex] then
    self:ViewReport("content_select", "click", reportPartID, skinListData[cellIndex].ID)
  end
end

function CreateRoleWithSkinMain:PartTypeBtnClickedReport(index)
  local reportPartID = self.define.dress.partTypes[index] and self.define.dress.partTypes[index].reportID
  self:ViewReport("content_menu", "click", reportPartID)
end

function CreateRoleWithSkinMain:HasNotGuide()
  return GetInst("MiniUIGuideMgr") and not GetInst("MiniUIGuideMgr"):HasGuide()
end

function CreateRoleWithSkinMain:PlayNPCMove(roleType, callback)
  if not self.hasNPCMoved then
    self.hasNPCMoved = true
    _DebugGuideLog("\230\146\173\230\148\190\228\186\186\231\137\169\231\167\187\229\138\168\229\138\168\231\148\187 roleType=", roleType)
    self.view:PlayNPCMove(roleType, callback)
  end
end

function CreateRoleWithSkinMain:SetBirthYear(year)
  self.model:SetBirthYear(year)
end

function CreateRoleWithSkinMain:ChangeAge(obj, context)
  if self.preventButtonClick then
    return
  end
  local ageValue = tonumber(obj:getValue())
  if ageValue then
    self.view.bubbleAge:setText(GetS(55498, ageValue))
    self.view.bubbleAgeLong:setText(GetS(55498, ageValue))
    self.age = ageValue
    local year = tonumber(os.date("%Y", os.time()))
    self:ViewReport("Birthdaybutton", "click")
    if year and ageValue ~= 0 then
      self.model:SetBirthYear(year - ageValue)
      if self.isAgePlay then
        self:AgeMustTips(false)
      end
    end
  end
end

function CreateRoleWithSkinMain:AgeMustTips(isShow)
  if isShow then
    self.view.birthdayRedCircle:setVisible(true)
    self.view.ageMustTips:setVisible(true)
    if self.rootNode:getController("c2"):getSelectedIndex() == 1 then
      self.view.ageMustTips:setPosition(700, self.view.ageMustTips:getPosition().y)
    else
      self.view.ageMustTips:setPosition(409, 580)
    end
    self.view.birthdayEffect:play(-1, 0)
  else
    self.view.birthdayRedCircle:setVisible(false)
    self.view.ageMustTips:setVisible(false)
    self.view.birthdayEffect:stop()
    self.view.birthdayEffect:play(1, 0, 0, 1)
  end
  self.isAgePlay = isShow
end

function CreateRoleWithSkinMain:SetPreventButtonClick(preventClick)
  self.preventButtonClick = preventClick
end
