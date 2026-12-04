local ShopARFactoryCtrl = Class("ShopARFactoryCtrl", ClassList.UIBaseCtrl)

function ShopARFactoryCtrl:Create(param)
  return ClassList.ShopARFactoryCtrl.new(param)
end

function ShopARFactoryCtrl:Init(param)
  self.define.isPlayAnim = true
  self.define.pageList = {
    {
      id = 1,
      name = GetS(20348),
      isAvator = true,
      skinId = 4100,
      animId = 100211,
      isOpen = true,
      avatorTexPath = "ui/StarSkin_1.png_",
      fontPath = "ui/mobile/texture0/bigtex/font_dress"
    },
    {
      id = 2,
      name = GetS(20346),
      skinId = 77,
      animId = 300234,
      isOpen = true,
      fontPath = "ui/mobile/texture0/bigtex/font_dance"
    },
    {
      id = 3,
      name = GetS(20350),
      isOpen = false,
      fontPath = "ui/mobile/texture0/bigtex/font_update"
    }
  }
  self.define.FontTextureCfg = {
    {
      w = 300,
      h = 301,
      offsetX = 0,
      offsetY = -11
    },
    {
      w = 396,
      h = 397,
      offsetX = -18,
      offsetY = -17
    },
    {
      w = 300,
      h = 301,
      offsetX = 5,
      offsetY = -11
    }
  }
  self.define.defaultPageId = 2
  self.define.bgEffect = {
    path = "particles/ui_bg_ar.ent",
    posX = -1,
    posY = 100,
    posZ = -295
  }
  self.define.dynamicBgEffect = {
    path = "particles/ui_lz_ar.ent",
    posX = -1,
    posY = 100,
    posZ = -295
  }
  self.define.actorEffect = {
    path = "particles/ui_kk_ar.ent",
    posX = -1,
    posY = 100,
    posZ = -300
  }
  self.define.selectEffect = {
    path = "particles/ui_xz2_ar.ent",
    posX = -1,
    posY = 100,
    posZ = -295
  }
  self.define.lockEffect = {
    path = "particles/ui_qd_ar.ent",
    posX = -12,
    posY = 110,
    posZ = 100
  }
  self.define.minPageIndex = 1
  self.define.maxPageIndex = 5
  self.define.text1 = 20323
  self.define.text2 = 20324
  self.define.text3 = 20318
  self.define.text3Color = {
    203,
    227,
    255
  }
  self.define.defaultUrl = "http://www.mini1.cn"
  self.define.soundPath = "ui/mobile/texture0/bigtex/arblueprintcn.png"
  self.define.savePath = "data/arblueprint.png"
  self.define.downloadFailedTips = 20306
  self.define.downloadSuccessTips = 20307
  self.define.downloadTipsTime = 3
  self.define.className = "org/appplay/lib/ClientMethodCommonApi"
  self.define.methodName = "copyARBlueprintPng"
  self.define.signature = "()Z"
  self.define.closeAccountTips = 762
  self.define.closeAccountTipsTime = 3
  self.define.statisticsId = 50000
  self.define.part1Text = 20243
  self.define.part2Text = 20244
  self.define.partTextColor = {
    203,
    227,
    255
  }
  self.define.ARTexturePath = "entity/player/player12/body.png"
  self.dressStartX = 0
  self.dressEndX = 0
  self.define.dancePageIndex = 1
  self.danceStartY = 0
  self.danceEndY = 0
  self.define.fullSeatTips = 20235
  self.define.tempAnimList = {
    100211,
    300234,
    0
  }
  self.define.ShopARImportMiniPAvatarFrame = getglobal("ShopARImportMiniPAvatar")
  self.define.waitGetMiniPDataList = false
  self.enableEscapeClose = true
end

function ShopARFactoryCtrl:Start()
  if isAbroadEvn() then
    self.define.soundPath = "ui/mobile/texture0/bigtex/arblueprinten.png"
  end
  self.view:CreatePageList()
  self:Register()
  threadpool:work(function()
    threadpool:wait(1.5)
  end)
end

function ShopARFactoryCtrl:Register()
  self:AddGameEvent()
end

function ShopARFactoryCtrl:AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.AvatarArTexture, function(context)
    NewEventBridgeOldEvent(GameEventType.AvatarArTexture, context)
    arg1 = GameEventType.AvatarArTexture
    self:HandleEvent()
  end)
end

function ShopARFactoryCtrl:HandleEvent()
  self:GetMiniPDataList()
  local eventData = GameEventQue:getCurEvent()
  if arg1 == "GIE_AVATAR_AR_TEXTURE" then
    Log("event GIE_AVATAR_AR_TEXTURE")
    local txPath = eventData.body.avatarinfo.texturePath
    local photoMode = eventData.body.avatarinfo.photographMode
    local curSeatId = self.model:GetCurSeatId()
    local minipEntryMode = self.model:GetMiniPEntryMode()
    self:SetARPhotographMode(photoMode)
    GetInst("UIManager"):Open("ShopARScore", {
      seatId = curSeatId,
      texturePath = txPath,
      photographMode = photoMode
    })
    self:CloseDressGuidePanel()
    self:CloseBtnClicked()
  end
end

function ShopARFactoryCtrl:Refresh()
  standReportEvent("23", "MINI_STAR_FACTORY_TOP", "-", "view")
  self.model:SetSelectIndex(self.define.defaultPageId)
  local isOpenAnim = getkv("ARFactoryIsOpenAnim")
  if isOpenAnim == nil then
    self.model:SetIsOpenAnim(true)
  else
    self.model:SetIsOpenAnim(isOpenAnim)
  end
  local selectIndex, selectIndexs = self.model:GetSelectIndex()
  if self.define.isPlayAnim then
    self.view:ShowPageWithAnim(selectIndexs)
  else
    self.view:ShowPage(selectIndexs)
  end
  GetMusicManager():PlayMusic("sounds/music/MiniStarBGM.ogg")
  local env = get_game_env()
  if env == 1 then
    self.view:RefreshTestBtn()
  end
  self.view:UpdateUseActionBtnView()
end

function ShopARFactoryCtrl:Reset()
end

function ShopARFactoryCtrl:Update()
end

function ShopARFactoryCtrl:CloseBtnClicked(nType)
  standReportEvent("23", "MINI_STAR_FACTORY_TOP", "close", "click")
  GetInst("UIManager"):Close(self.define.uiName)
  if nType and nType == 1 then
    GetMusicManager():PlayMusic("sounds/music/theme1.ogg")
  end
  RefreshMiniLobbyExRoleView()
  RefreshMapArchiveListRoleView()
  local ArchiveUseActionCtrl = GetInst("UIManager"):GetCtrl("ArchiveUseAction", "uiCtrlOpenList")
  if ArchiveUseActionCtrl then
    ArchiveUseActionCtrl:CloseClicked()
  end
end

function ShopARFactoryCtrl:FuncBtnClicked()
  self.view:OpenSettingMenu()
end

function ShopARFactoryCtrl:HelpBtnClicked_PC()
  self.view:OpenHelpPanel()
  if GetInst("MiniUIManager") then
    GetInst("MiniUIManager"):PushUIViewToHistory("ShopARFactoryCtrlHelpPanel", {
      enableEscapeClose = true,
      onAccelKey_Escape = function()
        self:CloseHelpBtnClicked()
      end
    }, true, true)
  end
end

function ShopARFactoryCtrl:CloseHelpBtnClicked()
  self.view:OpenHelpPanel()
end

function ShopARFactoryCtrl:SettingBtnClicked()
  local isOpenAnim = self.model:GetIsOpenAnim()
  self.view:OpenSettingPanel(isOpenAnim)
  if GetInst("MiniUIManager") then
    GetInst("MiniUIManager"):PushUIViewToHistory("ShopARFactoryCtrlSettingMenu", {
      enableEscapeClose = true,
      onAccelKey_Escape = function()
        self:CloseSettingPanelBtnClicked()
      end
    }, true, true)
  end
end

function ShopARFactoryCtrl:ItemClicked()
  local index = this:GetParentFrame():GetClientID()
  local selectIndex = self.model:GetSelectIndex()
  if index == selectIndex then
    if self.define.pageList[index] and self.define.pageList[index].isOpen then
      if index == 1 then
        if not if_open_ar_drawing() then
          ShowGameTips(GetS(100264))
          return
        end
        self:ImportAvatar()
      elseif index == 2 then
        if not if_open_ar_motion() then
          ShowGameTips(GetS(100264))
          return
        end
        if GetClientInfo():isPC() then
          ShowGameTips(GetS(20312))
        else
          ShowGameTips(GetS(20467))
        end
      end
    else
      ShowGameTips(GetS(20350))
    end
  else
    self.model:SetSelectIndex(index)
    local selectIndex, selectIndexs = self.model:GetSelectIndex()
    self.view:MoveItem(selectIndexs)
  end
end

function ShopARFactoryCtrl:ImportAvatar()
  local useNum, openNum, maxNum = GetInst("ShopDataManager"):GetSkinSeatNum(2)
  if openNum <= useNum then
    ShowGameTips(GetS(self.define.fullSeatTips))
    return
  end
  self.view:OpenDressGuidePanel(true)
  self.view:ShowBottomBtn(true, self.model:CheckMiniPBinding())
  self:GetMiniPDataList()
  if GetInst("MiniUIManager") then
    GetInst("MiniUIManager"):PushUIViewToHistory("ShopARFactoryCtrlImportAvatar", {
      enableEscapeClose = true,
      onAccelKey_Escape = function()
        self:CloseDressGuidePanel()
      end
    }, true, true)
  end
end

function ShopARFactoryCtrl:DeepLink()
  local useNum, openNum, maxNum = GetInst("ShopDataManager"):GetSkinSeatNum(2)
  if openNum <= useNum then
    ShowGameTips(GetS(self.define.fullSeatTips))
    return
  end
  self.view:OpenDressGuidePanel(true)
  local hasBoundMiniP = self.model:CheckMiniPBinding()
  self.view:ShowBottomBtn(true, hasBoundMiniP)
  if hasBoundMiniP then
    self:GetMiniPDataListAndShow()
  else
    ShowGameTips("\230\130\168\231\154\132\232\191\183\228\189\160\229\143\183\229\176\154\230\156\170\229\156\168\229\176\143\231\168\139\229\186\143\228\184\173\231\187\145\229\174\154")
  end
end

function ShopARFactoryCtrl:CloseSettingPanelBtnClicked()
  self.view:OpenSettingPanel()
end

function ShopARFactoryCtrl:SettingPanelSwitchBtnClicked()
  local isOpenAnim = self.model:GetIsOpenAnim()
  self.model:SetIsOpenAnim(not isOpenAnim)
  self.view:ChangeSettingPanelSwitchState(not isOpenAnim)
end

function ShopARFactoryCtrl:SettingRecoverBtnClicked()
  self.model:SetIsOpenAnim(true)
  self.view:ChangeSettingPanelSwitchState(true)
  for i = 1, #self.define.pageList do
    local animId = self.define.pageList[i].animId
    local selectIndex = self.model:GetSelectIndex()
    if animId and 0 < animId then
      self.define.tempAnimList[i] = animId
      self.model:SetCurAnimId(i, animId)
      if selectIndex == i then
        self.view:UpdatePageItemAnim(i, animId)
      end
    end
  end
end

function ShopARFactoryCtrl:SettingLinkBtnClicked()
  open_http_link("https://mnsr.miniworldgame.com")
end

function ShopARFactoryCtrl:InitAnimPlay()
  for i = 1, #self.define.pageList do
    local id = self.define.pageList[i].id
    local animId = self.model:GetCurAnimId(id)
    if animId and 0 < animId then
      self.view:UpdatePageItemAnim(i, animId)
    end
  end
end

function ShopARFactoryCtrl:SelectAnimBtnClicked()
  self.view:OpenSettingPanel()
  
  local function callback(animKey)
    local selectIndex = self.model:GetSelectIndex()
    local id = self.define.pageList[selectIndex].id
    self:PlayAnimByKey(selectIndex, animKey)
  end
  
  local param = {}
  param.callBack = callback
  param.importType = "motion"
  param.motionType = {
    [MotionDataType.SINGLE] = true
  }
  GetInst("UIManager"):Open("FullyCustomModelImport", param)
end

function ShopARFactoryCtrl:PlayAnimByKey(selectIndex, animKey)
  local animId = self.define.pageList[selectIndex].animId
  local id = self.define.pageList[selectIndex].id
  if animKey then
    local motionData = ARMotionCapture:GetSingleMotionData(animKey.filename)
    if motionData then
      local Motion = motionData.Motion
      if Motion then
        for k, v in pairs(Motion) do
          if k and v then
            local MotionID = v.MotionID
            if MotionID then
              animId = CustomMotionMgr:findCusMotionID(MotionID)
              if 0 < animId then
                self.define.tempAnimList[selectIndex] = animId
                self.model:SetCurAnimId(id, animId)
                self.view:UpdatePageItemAnim(selectIndex, animId)
              end
            end
            break
          end
        end
      end
    end
  end
end

function ShopARFactoryCtrl:LeftBtnClicked()
  local selectIndex = self.model:GetSelectIndex()
  local index = selectIndex - 1
  if index < 1 then
    index = #self.define.pageList
  end
  self.model:SetSelectIndex(index)
  local selectIndex, selectIndexs = self.model:GetSelectIndex()
  self.view:MoveItem(selectIndexs)
end

function ShopARFactoryCtrl:RightBtnClicked()
  local selectIndex = self.model:GetSelectIndex()
  local index = selectIndex + 1
  if index > #self.define.pageList then
    index = 1
  end
  self.model:SetSelectIndex(index)
  local selectIndex, selectIndexs = self.model:GetSelectIndex()
  self.view:MoveItem(selectIndexs)
end

function ShopARFactoryCtrl:CloseDressGuidePanel()
  self.view:OpenDressGuidePanel(false)
  self.view:OpenShadowMask(false)
end

function ShopARFactoryCtrl:DressLeftBtnClicked()
  local curPageIndex = self.model:GetCurPageIndex()
  curPageIndex = curPageIndex - 1
  if curPageIndex < 1 then
    curPageIndex = self.define.maxPageIndex
  end
  self.model:SetCurPageIndex(curPageIndex)
  self.view:DressGuideShowPage(curPageIndex)
end

function ShopARFactoryCtrl:DressRightBtnClicked()
  local curPageIndex = self.model:GetCurPageIndex()
  curPageIndex = curPageIndex + 1
  if 5 < curPageIndex then
    curPageIndex = self.define.minPageIndex
  end
  self.model:SetCurPageIndex(curPageIndex)
  self.view:DressGuideShowPage(curPageIndex)
end

function ShopARFactoryCtrl:StartBtnClicked()
  if AccountManager:isFreeze() then
    ShowGameTips(GetS(self.define.closeAccountTips), self.define.closeAccountTipsTime)
    return
  end
  statisticsGameEvent(self.define.statisticsId, "%lls", "StartARCameraBtn")
  self.model:SetMiniPEntryMode(false)
  local curSeatId = GetInst("ShopDataManager"):FindEmptySeatId(2)
  self.model:SetCurSeatId(curSeatId)
  if GetClientInfo():isPC() then
    local filename = gFuncGetOpenFileName(1)
    if filename and filename ~= "" then
      GetClientInfo():cropARAvatarPhoto(filename, curSeatId)
    end
    setkv("ShopARFactoryBottomStart", true)
    self.view:RefreshBottomRedTag()
    return
  else
    self:ARPhotograph(curSeatId)
  end
end

function ShopARFactoryCtrl:CreateTempleteDrawClicked()
  getglobal("ShadowMaskFrame"):Show()
  getglobal("ShopARDressGuideMaskTouch"):Show()
end

function ShopARFactoryCtrl:Content_OnClick()
  getglobal("ShadowMaskFrame"):Hide()
  getglobal("ShopARDressGuideMaskTouch"):Hide()
end

function ShopARFactoryCtrl:NativeOpenClick()
  local profile = WWW_get_self_profile()
  local headUrl = profile and profile.header and profile.header.url or nil
  headUrl = headUrl or HeadCtrl.headUrl
  headUrl = headUrl or ""
  local uin = GetMyUin()
  local nickName = AccountManager:getNickName()
  InvocationBuilder():setSignature("(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V"):setClassName("com/minitech/miniworld/harmony/miniworld/MiniWorldView"):setMethodName("luaOpenLocalCreationPad"):addString(tostring(uin)):addString(tostring(headUrl)):addString(tostring(nickName)):build():invokeStatic()
end

function ShopARFactoryCtrl:GoToAnotherDeviceClick()
  local profile = WWW_get_self_profile()
  local headUrl = profile and profile.header and profile.header.url or nil
  headUrl = headUrl or HeadCtrl.headUrl
  headUrl = headUrl or ""
  local uin = GetMyUin()
  local nickName = AccountManager:getNickName()
  InvocationBuilder():setSignature("(Ljava/lang/String;Ljava/lang/String;Ljava/lang/String;)V"):setClassName("com/minitech/miniworld/harmony/miniworld/MiniWorldView"):setMethodName("luaContinueToCreationPad"):addString(tostring(uin)):addString(tostring(headUrl)):addString(tostring(nickName)):build():invokeStatic()
end

function ShopARFactoryCtrl:DressGuideCourseBtnClick()
end

function ShopARFactoryCtrl:ARPhotograph(seatId)
  if GetClientInfo():isHarmony() then
    ShowGameTipsWithoutFilter("\230\173\163\229\156\168\231\187\180\230\138\164\228\184\173")
    return
  end
  if not GetClientInfo():isPC() then
    local pictureName = self.model:GetTextureName(seatId)
    local PhotographMode = self.model:GetPhotographMode()
    if self:ARcameraAndroidOrIOSHelpBtn(pictureName) then
      return
    end
    InvocationBuilder():setClassName("org/appplay/lib/ClientMethodCommonApi"):setMethodName("setEnableMVCShop"):setSignature("(Z)V"):addBoolean(true):build():invokeStatic()
    if PhotographMode == 3 then
      GetClientInfo():takeARCameraAvatar(pictureName, 3, true)
    elseif PhotographMode == 4 then
      if IsIosPlatform() then
        GetClientInfo():takeARCameraAvatar(pictureName, 7, false)
      else
        GetClientInfo():takeARCameraAvatar(pictureName, 6, false)
      end
    elseif self.model:GetCurPageIndex() == 1 then
      GetClientInfo():takeARCameraAvatar(pictureName, 3, true)
    else
      GetClientInfo():takeARCameraAvatar(pictureName, 4, true)
    end
  end
end

function ShopARFactoryCtrl:TakePhotosAgain()
  if self.model:GetMiniPEntryMode() then
    self:ImportAvatar()
    self:MiniPBtn_OnClick()
  else
    self:StartBtnClicked()
  end
end

function ShopARFactoryCtrl:ARcameraAndroidOrIOSHelpBtn(pictureName)
  local helpModeId = self.model:GetARcameraHelpMode()
  if helpModeId == 0 then
    return false
  elseif helpModeId == 3 then
    GetClientInfo():takeARCameraAvatar(pictureName, 3, false)
  elseif helpModeId == 4 then
    GetClientInfo():takeARCameraAvatar(pictureName, 4, false)
  elseif helpModeId == 5 then
    GetClientInfo():takeARCameraAvatar(pictureName, 5, false)
  elseif helpModeId == 6 then
    GetClientInfo():takeARCameraAvatar(pictureName, 6, false)
  elseif helpModeId == 7 then
    GetClientInfo():takeARCameraAvatar(pictureName, 7, false)
  else
    self:SetARcameraHelpMode(0)
    return false
  end
  self:SetARcameraHelpMode(0)
  return true
end

function ShopARFactoryCtrl:SetARcameraHelpMode(modeId)
  print("ShopARFactoryCtrl:SetARcameraHelpMode: ", modeId)
  self.model:SetARcameraHelpMode(modeId)
end

function ShopARFactoryCtrl:HelpBtnClicked()
  GetInst("UIManager"):Open("ShopARFactory", {entryType = 2, isMobileStart = true})
  print("ShopARFactoryCtrl:HelpBtnClicked")
end

function ShopARFactoryCtrl:SetARPhotographMode(modeId)
  self.model:SetPhotographMode(modeId)
end

function ShopARFactoryCtrl:DiyBtnClicked()
  self:DressRightBtnClicked()
end

function ShopARFactoryCtrl:StepGuideBtnClicked()
  local url = self.define.defaultUrl
  if ns_version.AR_wiki_url then
    url = ns_version.AR_wiki_url
  end
  open_http_link(url)
end

function ShopARFactoryCtrl:BluePrintBtnClicked()
  local url = self.define.defaultUrl
  if ns_version.AR_pic_url then
    url = ns_version.AR_pic_url
  end
  open_http_link(url)
end

function ShopARFactoryCtrl:SaveBluePrintBtnClicked()
  local sourcePath = self.define.soundPath
  local saveFlag = self.model:GetSaveBluePrintFlag()
  local savePath = self.define.savePath
  if gFunc_isStdioFileExist(savePath) then
    gFunc_deleteStdioFile(savePath)
  end
  local result = gFunc_copyFileFromPkgToStdio(sourcePath, savePath)
  if result then
    ShowGameTips(GetS(self.define.downloadSuccessTips), self.define.downloadTipsTime)
  else
    ShowGameTips(GetS(self.define.downloadFailedTips), self.define.downloadTipsTime)
  end
  if GetClientInfo():isAndroid() or IsIosPlatform() and saveFlag then
    GetClientInfo():scanImage(GetClientInfo():getDataDir() .. savePath)
    self.model:SetSaveBluePrintFlag(false)
  end
end

function ShopARFactoryCtrl:StartTipsClicked()
  self:OpenARHelpFrame({
    textTitle = GetS(20338),
    textContent = GetS(20339)
  })
end

function ShopARFactoryCtrl:DressPageBtnMouseDown()
  self.dressStartX = arg3
  self.dressEndX = arg3
end

function ShopARFactoryCtrl:DressPageBtnMouseMove()
  self.dressEndX = arg3
end

function ShopARFactoryCtrl:DressPageBtnMouseUp()
  if self.dressStartX - self.dressEndX < -20 then
    self:DressLeftBtnClicked()
  elseif self.dressStartX - self.dressEndX > 20 then
    self:DressRightBtnClicked()
  end
end

function ShopARFactoryCtrl:CloseDanceGuidePanel()
  self.view:OpenDanceGuidePanel(false)
end

function ShopARFactoryCtrl:DanceLeftBtnClicked()
  if self.define.dancePageIndex == 1 then
    self.define.dancePageIndex = 2
  else
    self.define.dancePageIndex = 1
  end
  self.view:DanceGuideShowPage(self.define.dancePageIndex)
end

function ShopARFactoryCtrl:DanceRightBtnClicked()
  if self.define.dancePageIndex == 2 then
    self.define.dancePageIndex = 1
  else
    self.define.dancePageIndex = 2
  end
  self.view:DanceGuideShowPage(self.define.dancePageIndex)
end

function ShopARFactoryCtrl:DanceCourseBtnClicked()
  local url = self.define.defaultUrl
  if ns_version.AR_dance_wiki_url then
    url = ns_version.AR_dance_wiki_url
  end
  open_http_link(url)
end

function ShopARFactoryCtrl:DanceQuestionBtnClicked()
  local url = self.define.defaultUrl
  if ns_version.AR_dance_question_url then
    url = ns_version.AR_dance_question_url
  end
  open_http_link(url)
end

function ShopARFactoryCtrl:DanceOpenBtnClicked()
  self:CloseDanceGuidePanel()
  self:CloseBtnClicked()
  if GetInst("UIManager"):GetOpenCtrl("Shop") then
    GetInst("UIManager"):GetCtrl("Shop"):CloseBtnClicked()
  end
  GetInst("UIManager"):Open("ARMotionCapture", {entryType = 1})
end

function ShopARFactoryCtrl:DanceImgBtnMouseDown()
  self.danceStartY = arg4
  self.danceEndY = arg4
end

function ShopARFactoryCtrl:DanceImgBtnMouseMove()
  self.danceEndY = arg4
end

function ShopARFactoryCtrl:DanceImgBtnMouseUp()
  if self.danceEndY - self.danceStartY > 20 then
    self:DanceLeftBtnClicked()
  elseif self.danceEndY - self.danceStartY < -20 then
    self:DanceRightBtnClicked()
  end
end

function ShopARFactoryCtrl:OpenARHelpFrame(param)
  self.view:OpenARHelpFrame(true)
  self.view:SetHelpFrameTxt(param)
end

function ShopARFactoryCtrl:CloseARHelpFrameBtnClicked()
  self.view:OpenARHelpFrame(false)
end

function ShopARFactoryCtrl:HuaweiARTestBtnClick(seatid)
  if GetClientInfo():isPureServer() then
    return
  end
  self:CloseDanceGuidePanel()
  self:CloseBtnClicked()
  GetInst("UIManager"):GetCtrl("Shop"):CloseBtnClicked()
  LobbyFrameCloseBtn_OnClick()
  AREnginePresenter:displayShowARTestFrame()
end

function ShopARFactoryCtrl:ARMotionCaptureBtnClick(seatid)
  if GetClientInfo():isPureServer() then
    return
  end
  self:CloseDanceGuidePanel()
  self:CloseBtnClicked()
  GetInst("UIManager"):GetCtrl("Shop"):CloseBtnClicked()
  LobbyFrameCloseBtn_OnClick()
  GetInst("UIManager"):Open("ARMotionCapture", {entryType = 2})
end

function ShopARFactoryCtrl:MiniPBtn_OnClick()
  self.view:OpenImportMinipAvatar(true, self.model:GetMiniPnums(), self.model:GetMiniPImportData())
  self:GetMiniPDataList()
end

function ShopARFactoryCtrl:MiniPCover_OnClicked()
  Log("MiniPCover_OnClicked")
  local ind = this:GetClientID()
  local data = self.model:GetMiniPImportData()
  self.model:SetMiniPEntryMode(true)
  if data and data[ind] and data[ind].url then
    local url = data[ind].url
    local reverseUrl = string.reverse(url)
    local slashPos = string.find(reverseUrl, "/")
    reverseUrl = string.sub(reverseUrl, 5, slashPos - 1)
    local filepath = g_download_root .. "minip_" .. string.reverse(reverseUrl)
    
    local function callback_(filename)
      local src = g_download_root .. "minip_" .. filename
      local dir = g_download_root .. filename .. "/"
      local ret = CSOWorld:unzipFile2StdioDir(src, dir)
      if ret == 0 then
        gFunc_deleteStdioFile(src)
      end
      local curSeatId = GetInst("ShopDataManager"):FindEmptySeatId(2)
      self.model:SetCurSeatId(curSeatId)
      local filepic = dir .. "avatar_texture.jpg"
      self.define.ShopARImportMiniPAvatarFrame:Hide()
      if filepic and filepic ~= "" then
        GetClientInfo():cropARAvatarPhoto(filepic, curSeatId)
      end
      gFunc_deleteStdioDir(dir)
    end
    
    ns_http.func.downloadFile(url, filepath, nil, callback_, string.reverse(reverseUrl))
  else
    self:GetMiniPDataList()
    self.view:OpenImportMinipAvatar(true, self.model:GetMiniPnums(), self.model:GetMiniPImportData())
  end
end

function ShopARFactoryCtrl:MiniPCloseBtn_OnClick()
  self.view:OpenImportMinipAvatar(false)
end

function ShopARFactoryCtrl:OnGetMiniPImportData(ret)
  self.model:SetMiniPImportData(ret)
end

function ShopARFactoryCtrl:GetCreateBoardResListUrl()
  local strUrl = "http://indevelop.mini1.cn:7071/minigame/logic?cmd=20035&uin=" .. AccountManager:getUin() .. "&flag=2"
  if 0 == tonumber(get_game_env()) then
    strUrl = "http://minigame-login.mini1.cn:7071/minigame/logic?cmd=20035&uin=" .. AccountManager:getUin() .. "&flag=2"
  end
  return strUrl
end

function ShopARFactoryCtrl:GetMiniPDataList()
  if self.define.waitGetMiniPDataList then
    threadpool:work(function()
      threadpool:wait(3)
      self.define.waitGetMiniPDataList = false
    end)
    return
  end
  self.define.waitGetMiniPDataList = true
  local strUrl = self:GetCreateBoardResListUrl()
  
  local function callback_(ret)
    print(ret)
    local jret, dataTable = pcall(JSON.decode, JSON, ret)
    if jret == true then
      local ctrl = GetInst("UIManager"):GetCtrl("ShopARFactory")
      if ctrl then
        ctrl:OnGetMiniPImportData(dataTable)
      end
    end
  end
  
  ns_http.func.rpc_string_raw(strUrl, callback_, nil, nil)
end

function ShopARFactoryCtrl:GetMiniPDataListAndShow()
  if self.define.waitGetMiniPDataList then
    threadpool:work(function()
      threadpool:wait(3)
      self.define.waitGetMiniPDataList = false
    end)
    return
  end
  self.define.waitGetMiniPDataList = true
  local strUrl = self:GetCreateBoardResListUrl()
  
  local function callback_(ret)
    print(ret)
    local jret, dataTable = pcall(JSON.decode, JSON, ret)
    if jret == true then
      local ctrl = GetInst("UIManager"):GetCtrl("ShopARFactory")
      if ctrl then
        ctrl:OnGetMiniPImportData(dataTable)
        ctrl:MiniPBtn_OnClick()
      end
    end
  end
  
  ns_http.func.rpc_string_raw(strUrl, callback_, nil, nil)
end
