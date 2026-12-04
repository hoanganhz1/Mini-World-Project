local MainV2LobbyView = Class("MainV2LobbyView")

local function _DebugLobbyLog(...)
  DebugV2LobbyLog("MainV2LobbyView", ...)
end

local MultiLangStyle = {
  MoreGame = {
    txt_size = {default = 28, en = 24}
  }
}

function MainV2LobbyView:isAllowLogicClick()
  local current = os.time()
  if self.clickTime and current <= self.clickTime + 0.1 then
    return false
  end
  self.clickTime = current
  return true
end

function MainV2LobbyView:isAllowUIClick()
  local current = os.time()
  if self.clickTime2 and current <= self.clickTime2 + 0.2 then
    return false
  end
  self.clickTime2 = current
  return true
end

function MainV2LobbyView:init(_params)
  _DebugLobbyLog("[init]")
  if not self.rootNode then
    return
  end
  self.define = self.owner:getModel().define
  self.clickTime = nil
  self.clickTime2 = nil
  self.mainLobbyAttr = self.owner:getUIAttribute(G_V2LobbyConstants.EUIType.MainLobby)
  self:initBackground()
  self:initUI()
  self:initPlayerProperty()
  self:registerLobbyUIEvent()
  self:initGuide()
  self:adaptScreen()
  self:setEnterenceByCfg()
end

function MainV2LobbyView:initBackground()
  self.img_bg = self.rootNode:getChildByPath("img_home_background")
  if self.img_bg then
    if self.mainLobbyAttr and self.mainLobbyAttr.bgResPath then
      self.img_bg:setURL(self.mainLobbyAttr.bgResPath)
    else
      _DebugLobbyLog("\229\164\167\229\142\133\232\131\140\230\153\175\229\155\190\232\181\132\230\186\144\232\183\175\229\190\132\230\152\175\231\169\186\231\154\132")
    end
  else
    _DebugLobbyLog("\229\164\167\229\142\133\232\131\140\230\153\175\229\155\190UI\230\152\175\231\169\186\231\154\132")
  end
end

function MainV2LobbyView:initUI()
  self.btn_list = {}
  self:initMainUI()
  local submoduleRootPath = self.mainLobbyAttr.submoduleRootPath
  local submoduleDict = self.owner:getModel():getSubModuleDict()
  MainLobbyMgr:clearDynamicBtns(self.rootNode, submoduleDict)
  local btns = MainLobbyMgr:addDynamicBtns(self.rootNode, submoduleRootPath, submoduleDict)
  if btns then
    for uiType, btn in pairs(btns) do
      self.btn_list[uiType] = btn
    end
  else
    _DebugLobbyLog("\229\138\168\230\128\129\230\183\187\229\138\160\230\140\137\233\146\174\229\164\177\232\180\165 uiType=", uiType)
  end
  self:initMultiLangUI()
  self.activity_bar = self.rootNode:getChildByPath("activity_bar")
  if self.activity_bar then
    self.activity_bar:setWidth(0)
  end
end

function MainV2LobbyView:initMainUI()
  local mainBtns = self.owner:getModel():getMainBtns()
  for _, uiType in ipairs(mainBtns) do
    local info = self.owner:getUIAttribute(uiType)
    if info and info.uiName and "" ~= info.uiName then
      local btn = self.rootNode:getChildByPath(info.uiName)
      if btn then
        self.btn_list[info.uiType] = btn
        btn.info = info
        if info.stringId then
          btn:setText(GetS(info.stringId))
        end
        if info.modelPath and self.load3dModel then
          self:load3dModel(info.uiType, info.modelPath)
        end
        if info.picPath then
          self:loadBtnPic(info.uiType, info.picPath)
        end
        if info.getRemotePicPath and self.loadBtnRemotePic then
          self:loadBtnRemotePic(info.uiType, info.getRemotePicPath())
        end
      else
        _DebugLobbyLog("\230\179\168\229\134\140\230\140\137\233\146\174\228\186\139\228\187\182 \232\183\175\229\190\132\233\148\153\232\175\175,\230\151\160\230\179\149\229\136\157\229\167\139\229\140\150 uiName=", info.uiType, info.uiName)
      end
    else
      _DebugLobbyLog("\230\179\168\229\134\140\230\140\137\233\146\174\228\186\139\228\187\182 \230\151\160\230\179\149\230\159\165\232\175\162\229\136\176\229\175\185\229\186\148\229\177\158\230\128\167 uiType=", uiType)
    end
  end
end

function MainV2LobbyView:initMultiLangUI()
  local MultiLangStyle = {
    MoreGame = {
      txt_size = {default = 28, en = 24}
    }
  }
  for k, v in pairs(MultiLangStyle) do
    if self.btn_list[k] then
      local txt = self.btn_list[k]:getChildByPath("txt")
      if txt then
        local fntSizeDict = v.txt_size
        if fntSizeDict then
          local size = fntSizeDict[gFunc_getLanguage()]
          if size then
            txt:setFontSize(size)
          end
        end
      end
    end
  end
end

function MainV2LobbyView:setEnterenceByCfg()
end

function MainV2LobbyView:initPlayerProperty()
  self.comp_profile = self.rootNode:getChildByPath("PlayerProfile")
  self.ui_profile = {}
  local img_headicon = self.comp_profile:getChildByPath("comp_headicon.icon")
  self.ui_profile.img_headicon = img_headicon
  local txt_name = self.comp_profile:getChildByPath("txt_name")
  if txt_name then
    self.ui_profile.txt_name = txt_name
  end
  local txt_uin = self.comp_profile:getChildByPath("txt_uin")
  if txt_uin then
    self.ui_profile.txt_uin = txt_uin
  end
  local img_headiconframe = self.comp_profile:getChildByPath("img_frame")
  if img_headiconframe then
    self.ui_profile.img_headiconframe = img_headiconframe
    self.ui_profile.img_headiconframe:setVisible(true)
  end
  local minicoin = self.rootNode:getChildByPath("MiniCoin")
  if minicoin then
    self.ui_profile.txt_minicoin = minicoin:getChildByPath("txt_value")
    self.ui_profile.txt_minicoin:setText("")
  end
  local minibean = self.rootNode:getChildByPath("MiniBean")
  if minibean then
    self.ui_profile.txt_minibean = minibean:getChildByPath("txt_value")
    self.ui_profile.txt_minibean:setText("")
  end
  local minipoint = self.rootNode:getChildByPath("MiniPoint")
  if minipoint then
    self.ui_profile.txt_minipoint = minipoint:getChildByPath("txt_value")
    self.ui_profile.txt_minipoint:setText("")
    if GetClientInfo():isPC() then
      minipoint:setVisible(false)
    end
  end
end

function MainV2LobbyView:updatePlayerProperty()
  if self.ui_profile.txt_minicoin then
    self.ui_profile.txt_minicoin:setText(MainLobbyMgr:addThousandSeparator(AccountManager:getAccountData():getMiniCoin()))
  end
  if self.ui_profile.txt_minibean then
    self.ui_profile.txt_minibean:setText(MainLobbyMgr:addThousandSeparator(AccountManager:getAccountData():getMiniBean()))
  end
  if self.ui_profile.txt_minipoint then
    self.ui_profile.txt_minipoint:setText(MainLobbyMgr:addThousandSeparator(AccountManager:getAccountData():getADPoint()))
  end
end

function MainV2LobbyView:updateRedDot(displayData)
  local btn = self:getUI(displayData.uiType)
  if btn then
    NewRedDotMgr:UpdateUI(btn, displayData.redDotType, displayData.redDotNum)
  else
  end
end

function MainV2LobbyView:registerLobbyUIEvent()
  if self.listenerList then
    for k, v in ipairs(self.listenerList) do
      GetInst("MiniUIEventDispatcher"):removeEventListener(v.obj, v.key)
    end
  end
  self.listenerList = {}
  for uiType, btn in pairs(self.btn_list) do
    local info = self.owner:getUIAttribute(uiType)
    local key = GetInst("MiniUIEventDispatcher"):addEventListener(btn, UIEventType_Click, cc.handler(self, self.onClickBtn))
    table.insert(self.listenerList, {key = key, obj = btn})
  end
end

function MainV2LobbyView:initGuide()
  if not self.img_mask then
    self.img_mask = self.rootNode:getChildByPath("img_mask")
  end
  if self.img_mask then
    self.img_mask:setVisible(false)
  end
  self.guideFocusBtns = {}
  self.guideFocusBtns[G_V2LobbyConstants.EUIType.Survival] = {
    obj = self.btn_list[G_V2LobbyConstants.EUIType.Survival],
    defaultStrata = 0,
    defaultLevel = 0
  }
  self.guideFocusBtns[G_V2LobbyConstants.EUIType.MultiPlayer] = {
    obj = self.btn_list[G_V2LobbyConstants.EUIType.MultiPlayer],
    defaultStrata = 0,
    defaultLevel = 0
  }
  self.guideFocusBtns[G_V2LobbyConstants.EUIType.MoreGame] = {
    obj = self.btn_list[G_V2LobbyConstants.EUIType.MoreGame],
    defaultStrata = 0,
    defaultLevel = 0
  }
  for k, v in pairs(self.guideFocusBtns) do
    local btn = v.obj
    if btn then
      v.defaultStrata = btn:GetFrameStrata()
      v.defaultLevel = 1
    end
  end
end

function MainV2LobbyView:adaptScreen()
  local root = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
  if not root then
    GetInst("MiniUISceneMgr"):loadScene("MiniUICommonScene")
    root = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
  end
  self.rootNode:makeFullScreen()
  self.rootNode:addRelation(root, Size_RelationType)
  local screenEdgeOffset = UIFrameMgr:GetScreenEdge() or 0
  if 100 < screenEdgeOffset then
    screenEdgeOffset = screenEdgeOffset - 35
  elseif screenEdgeOffset < -100 then
    screenEdgeOffset = screenEdgeOffset + 35
  end
  if 0 < screenEdgeOffset then
    local offset = screenEdgeOffset
    local img_profile_framebg = self.comp_profile:getChildByPath("img_bg")
    if img_profile_framebg then
      img_profile_framebg:setWidth(img_profile_framebg:getInitSize().width + screenEdgeOffset)
    end
    local img_profile_iconbg = self.comp_profile:getChildByPath("img_iconbg")
    if img_profile_iconbg then
      local pos_profile_iconbg = img_profile_iconbg:getPosition()
      img_profile_iconbg:setX(pos_profile_iconbg.x + screenEdgeOffset)
    end
    screenEdgeOffset = -screenEdgeOffset
  end
  if screenEdgeOffset < 0 then
    local group_righttop = self.rootNode:getChildByPath("zhanwei1")
    if group_righttop then
      group_righttop:setX(group_righttop:getX() + screenEdgeOffset)
    end
    local group_main = self.rootNode:getChildByPath("group_main")
    if group_main then
      group_main:setX(group_main:getX() + screenEdgeOffset)
    end
    local group_bottom = self.rootNode:getChildByPath("zhanwei2")
    if group_bottom then
      group_bottom:setX(group_bottom:getX() + screenEdgeOffset)
    end
  end
end

function MainV2LobbyView:setUin(uin)
  self.ui_profile.txt_uin:setText(getShortUin(uin))
end

function MainV2LobbyView:setNickName(name, maxWidth, scale)
  if name == self.ui_profile.txt_name:getText() then
    return
  end
  self.ui_profile.txt_name:setText(name)
  local offsetWidth = self.ui_profile.txt_name:getWidth() - self.ui_profile.txt_name:getInitSize().width
  if 0 < offsetWidth then
    local nameBg = self.comp_profile:getChildByPath("img_namebg")
    if not nameBg then
      return
    end
    scale = scale or 1
    local newWidth = nameBg:getInitSize().width / scale + offsetWidth
    if maxWidth < newWidth then
      newWidth = maxWidth
    end
    _DebugLobbyLog("\232\176\131\230\149\180\230\152\181\231\167\176\232\131\140\230\153\175\233\149\191\229\186\166 ", nameBg:getInitSize().width, ">", newWidth)
    nameBg:setWidth(newWidth)
  end
end

function MainV2LobbyView:setHeadIcon(uin, roleInfo)
end

function MainV2LobbyView:getHeadIcon()
  return self.ui_profile.img_headicon
end

function MainV2LobbyView:setHeadIconFrame(texturePath)
  if not texturePath or "string" ~= type(texturePath) or "" == type(texturePath) then
    print("[\232\174\190\231\189\174\229\164\180\229\131\143\230\161\134-\233\166\150\233\161\181]\233\157\158\230\179\149texturePath", texturePath)
    return
  end
  if self.ui_profile.img_headiconframe then
    self.ui_profile.img_headiconframe:setIcon(texturePath)
  end
  local default = self.comp_profile:getChildByPath("n16")
  if default then
    default:setVisible(false)
  end
end

function MainV2LobbyView:setDefaultProfile(info)
  self:setUin(info.uin)
  self:setNickName(info.nickName)
end

function MainV2LobbyView:setProfile(info)
  _DebugLobbyLog("\232\174\190\231\189\174\229\159\186\231\161\128\228\191\161\230\129\175 info=", info)
end

function MainV2LobbyView:ShowDownloadAnim(showAnim)
  local cell = self.btn_list[G_V2LobbyConstants.EUIType.Download]
  if cell then
    local anim = cell:getChild("anim")
    if anim then
      anim:setVisible(showAnim)
    end
    local icon = cell:getChild("icon")
    if icon then
      icon:setVisible(not showAnim)
    end
  end
end

function MainV2LobbyView:ShowDownloadTip(show)
  local cell = self.btn_list[G_V2LobbyConstants.EUIType.Download]
  if cell then
    local tip = cell:getChild("tip")
    if tip then
      tip:setVisible(show)
    end
  end
end

function MainV2LobbyView:onClickBtn(context)
  local info = context.info
  self:onOpenUI(info.uiType, info)
end

function MainV2LobbyView:onOpenUI(uiType, info)
  if uiType == G_V2LobbyConstants.EUIType.ActivityBar then
    if not self:isAllowUIClick() then
      return
    end
  elseif not self:isAllowLogicClick() then
    _DebugLobbyLog("[onOpenUI]\233\152\178\230\173\162\233\135\141\229\164\141\231\130\185\229\135\187uiType=", uiType)
    return
  end
  _DebugLobbyLog("[onOpenUI]uiType=", uiType)
  if self.owner.doOpenUI then
    self.owner:doOpenUI(uiType, info)
  end
end

function MainV2LobbyView:updateDisplay(_displayData)
  if not _displayData then
    _DebugLobbyLog("[updateDisplay]displayData \230\152\175\231\169\186\231\154\132")
    return
  end
  if _displayData.isUpdateRedDot then
    self:updateRedDot(_displayData)
  end
  if _displayData.isUpdateProperty then
    self:updatePlayerProperty()
  end
  if _displayData.downloadTipsStatus then
    if _displayData.downloadTipsStatus == 1 then
      self:ShowDownloadTip(true)
    elseif _displayData.downloadTipsStatus == 0 then
      self:ShowDownloadTip(false)
    end
  end
  if _displayData.isEnter then
    local function doCallback(obj)
      self.currentMainUITransformStatus = self.define.MainUITransformStatus.Normal
      
      if _displayData.callback then
        _displayData.callback(obj.params)
      end
    end
    
    local animationT1 = self.rootNode:getTransition("t1")
    if not animationT1 then
      doCallback(_displayData)
    end
    animationT1.params = _displayData.params
    animationT1.timeOutTime = 2
    self.currentMainUITransformStatus = self.define.MainUITransformStatus.enter
    GetInst("MiniUIComponents"):clearCallback(animationT1, "Transition.play", nil)
    _DebugLobbyLog("\232\191\155\229\156\186\229\138\168\231\148\187--\230\146\173\230\148\190")
    GetInst("MiniUIComponents"):run(animationT1, "Transition.play", function(obj)
      _DebugLobbyLog("\232\191\155\229\156\186\229\138\168\231\148\187--\230\146\173\230\148\190\229\174\140\230\136\144")
      doCallback(obj)
    end)
    local leaveAnimProtect = GetInst("MiniUIScheduler"):regPrivate(self.rootNode, function()
      if self.currentMainUITransformStatus == self.define.MainUITransformStatus.enter then
        _DebugLobbyLog("\232\191\155\229\156\186\229\138\168\231\148\187--\232\182\133\230\151\182\229\129\156\230\173\162")
        GetInst("MiniUIComponents"):run(animationT1, "Transition.stop")
        doCallback(_displayData)
      end
      self.currentMainUITransformStatus = self.define.MainUITransformStatus.Empty
    end, 1, 1, animationT1.timeOutTime)
  elseif _displayData.isExit then
    local function doCallback(obj)
      self.currentMainUITransformStatus = self.define.MainUITransformStatus.Empty
      
      if _displayData.callback then
        _displayData.callback(obj.params)
      end
    end
    
    local animationT2 = self.rootNode:getTransition("t2")
    if not animationT2 then
      doCallback(_displayData)
      return
    end
    animationT2.params = _displayData.params
    animationT2.timeOutTime = 2
    self.currentMainUITransformStatus = self.define.MainUITransformStatus.Leaving
    GetInst("MiniUIComponents"):clearCallback(animationT2, "Transition.play", nil)
    _DebugLobbyLog("\231\166\187\229\156\186\229\138\168\231\148\187--\230\146\173\230\148\190")
    GetInst("MiniUIComponents"):run(animationT2, "Transition.play", function(obj)
      _DebugLobbyLog("\231\166\187\229\156\186\229\138\168\231\148\187--\230\146\173\230\148\190\229\174\140\230\136\144")
      doCallback(obj)
    end)
    local leaveAnimProtect = GetInst("MiniUIScheduler"):regPrivate(self.rootNode, function()
      if self.currentMainUITransformStatus == self.define.MainUITransformStatus.Leaving then
        _DebugLobbyLog("\231\166\187\229\156\186\229\138\168\231\148\187--\232\182\133\230\151\182\229\129\156\230\173\162")
        if _displayData.callback then
          _displayData.callback(_displayData)
        end
      end
    end, 1, 1, animationT2.timeOutTime)
  end
  if _displayData.isIdle then
    local function playIdle()
      local animationT3 = self.rootNode:getTransition("t3")
      
      if animationT3 then
        GetInst("MiniUIComponents"):run(animationT3, "Transition.play", function(obj)
        end, -1)
      end
    end
    
    playIdle()
  end
  if _displayData.isGuide and nil ~= _displayData.isFocus then
    self:setFocusState(_displayData.isFocus, _displayData)
  end
  if _displayData.isDisplayUI then
    local btn = self.btn_list[_displayData.uiType]
    if btn then
      if _displayData.uiType == G_V2LobbyConstants.EUIType.Survival or _displayData.uiType == G_V2LobbyConstants.EUIType.MultiPlayer or _displayData.uiType == G_V2LobbyConstants.EUIType.MoreGame then
        local img_lock = btn:getChildByPath("img_lock")
        if img_lock then
          local isDisplay = not _displayData.isDisplay
          img_lock:setVisible(isDisplay or false)
        end
      else
        btn:setVisible(_displayData.isDisplay or false)
      end
    end
  end
end

function MainV2LobbyView:getUIMoveTransformStatus()
  return self.currentMainUITransformStatus
end

function MainV2LobbyView:setFocusState(enable, _displayData)
  if not enable then
    for k, v in pairs(self.guideFocusBtns) do
      local btn = v.obj
      btn:SetFrameStrata(v.defaultStrata)
      btn:SetFrameLevel(v.defaultLevel)
    end
    if self.img_mask then
      self.img_mask:setVisible(false)
    end
    return
  else
    local count = 3
    local idx = 0
    local startLevel = 1000
    for k, v in pairs(self.guideFocusBtns) do
      local btn = v.obj
      btn:SetFrameStrata(FS_MEDIUM)
      btn:SetFrameLevel(startLevel + idx)
      idx = idx + 1
    end
    if self.img_mask then
      self.img_mask:setVisible(true)
      self.img_mask:SetFrameStrata(FS_MEDIUM)
      self.img_mask:SetFrameLevel(startLevel + 1 + count)
    end
    local targetBtn = self.guideFocusBtns[_displayData.target].obj
    targetBtn:SetFrameLevel(startLevel + 2 + count)
  end
end

function MainV2LobbyView:setUIEnable(enable, uiTypes)
  if type(uiTypes) ~= "table" then
    return
  end
  for uiType, v in pairs(uiTypes) do
    if self.btn_list[uiType] then
      self.btn_list[uiType]:setTouchable(enable)
    end
  end
end

function MainV2LobbyView:updateVersion(versionInfo)
  local txt_version = self.rootNode:getChildByPath("txt_version")
  if txt_version then
    if MainLobbyMgr:GetLobbyType() == G_V2LobbyConstants.LobbyType.LobbyV4 or MainLobbyMgr:GetLobbyType() == G_V2LobbyConstants.LobbyType.LobbyV2 then
      txt_version:setColor({
        r = 51,
        g = 51,
        b = 51
      })
    end
    UpdateUI_WaterMark(txt_version)
  end
end

function MainV2LobbyView:onEnterView()
  if GetInst("MiniUIGuideMgr"):IsU1GuideRunning() then
    if self.img_mask then
      self.img_mask:setVisible(true)
    end
    return
  end
  if self.img_mask then
    self.img_mask:setVisible(false)
  end
end

function MainV2LobbyView:onExitView()
  if self.img_mask then
    self.img_mask:setVisible(false)
  end
end

function MainV2LobbyView:setMainButtonVisible(enterName, isShow)
  _DebugLobbyLog("setMainButtonVisible=", enterName, isShow)
  local info = self.owner:getUIAttribute(enterName)
  if info and info.uiName and "" ~= info.uiName then
    local btn = self.rootNode:getChildByPath(info.uiName)
    if btn then
      btn:setVisible(isShow)
    end
  end
end

function MainV2LobbyView:loadBtnPic(uiType, picPath)
  if not MainLobbyMgr:IsLobbyValid() then
    _DebugLobbyLog("\232\174\190\231\189\174\230\140\137\233\146\174\229\155\190\231\137\135\233\148\153\232\175\175 \233\166\150\233\161\181\230\156\170\229\177\149\231\164\186 uiType=", uiType)
    return
  end
  local btn = self:getBtn(uiType)
  if btn then
    local loader = btn:getChildByPath("loader")
    if loader then
      if not picPath then
        local attr = self.owner:getUIAttribute(uiType)
        if attr then
          picPath = attr and attr.picPath
        end
      end
      if picPath then
        _DebugLobbyLog("\232\174\190\231\189\174\230\140\137\233\146\174\229\155\190\231\137\135 uiType=", uiType, ",picPath=", picPath)
        loader:setURL(picPath)
      else
        _DebugLobbyLog("\232\174\190\231\189\174\230\140\137\233\146\174\229\155\190\231\137\135\233\148\153\232\175\175-\232\183\175\229\190\132\228\184\186\231\169\186 uiType=", uiType)
      end
    else
      _DebugLobbyLog("\232\174\190\231\189\174\230\140\137\233\146\174\229\155\190\231\137\135\233\148\153\232\175\175-\231\188\186\229\176\145loader uiType=", uiType)
    end
  else
    _DebugLobbyLog("\232\174\190\231\189\174\230\140\137\233\146\174\229\155\190\231\137\135\233\148\153\232\175\175 \230\140\137\233\146\174\228\184\141\229\173\152\229\156\168 uiType=", uiType)
  end
end

function MainV2LobbyView:getBtn(uiType)
  local status = MainLobbyMgr:GetLobbyStatus()
  if status == G_LobbyStatus.Destroy then
    _DebugLobbyLog("\229\189\147\229\137\141\231\138\182\230\128\129\230\151\160\230\179\149\232\142\183\229\143\150\230\140\137\233\146\174 uiType=", uiType, ",status=", status)
    return nil
  end
  if not self.btn_list or type(self.btn_list) ~= "table" then
    _DebugLobbyLog("\229\189\147\229\137\141\230\140\137\233\146\174\230\156\170\230\179\168\229\134\140 uiType=", uiType)
    return nil
  end
  return self.btn_list[uiType]
end

function MainV2LobbyView:getUI(uiType)
  if uiType == G_V2LobbyConstants.EUIType.Profile then
    return self.comp_profile
  end
  return self:getBtn(uiType)
end

function MainV2LobbyView:load3dModel(uiType, picPath)
  _DebugLobbyLog("load3dModel \230\150\185\230\179\149\230\156\170\229\174\158\231\142\176")
end
