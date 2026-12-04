FunctionLimitCtrl = {}

function GetFunctionLimitCtrl()
  return FunctionLimitCtrl
end

function FunctionLimitCtrl:Init()
  print("FunctionLimitCtrl.Init:")
  self.ParamMap = {}
  self.ParamMap[FunctionType.RSET_NICKNAME] = {
    tip = GetS(100270),
    visitorTip = GetS(100268)
  }
  self.ParamMap[FunctionType.COMMUNITY] = {
    tip = GetS(100269),
    visitorTip = GetS(100265)
  }
  self.ParamMap[FunctionType.PL_HOMEPAGE_DYNAMIC] = {
    tip = GetS(100273),
    visitorTip = GetS(100265)
  }
  self.ParamMap[FunctionType.PL_HOMEPAGE_COMMENT] = {
    tip = GetS(100276),
    visitorTip = GetS(100267)
  }
  self.ParamMap[FunctionType.FRIEND_CHAT_MSG] = {
    tip = GetS(100274),
    visitorTip = GetS(100265)
  }
  self.ParamMap[FunctionType.GCHAT_CHAT_MSG] = {
    tip = GetS(100272),
    visitorTip = GetS(100265)
  }
  self.ParamMap[FunctionType.INMAP_CHAT_MSG] = {
    tip = GetS(100274),
    visitorTip = GetS(100265)
  }
  self.ParamMap[FunctionType.RSET_MAPNAME] = {
    tip = GetS(100275),
    visitorTip = GetS(100266)
  }
  self.ParamMap[FunctionType.VOICE_ROOM] = {
    tip = GetS(100271),
    visitorTip = GetS(100265)
  }
  self.ParamMap[FunctionType.PAY] = {tip = ""}
  self.HandleTypeMap = {}
  self.HandleTypeMap[FunctionLimitType.PASS] = nil
  self.HandleTypeMap[FunctionLimitType.DISABLE] = self.ShowGameTips
  self.HandleTypeMap[FunctionLimitType.HINT_AUTO] = self.ShowAuthenticationFrame
  self.HandleTypeMap[FunctionLimitType.COERCE_AUTO] = self.ShowFrameAndTipsForce
  self.UIBtnType = {}
  self.UIBtnType.NORMAL = 1
  self.UIBtnType.EXCLUSIVE = 2
  self.UIBtnType.COMMON = 3
  self.UIBtnMap = {}
  self.UIBtnMap.MiniLobbyFrameBottomCommunity = {
    orgfuncName = "MiniLobbyFrameBottomCommunity_OnClick();",
    hookfuncName = "BtnClickHookFunc",
    orgfunc = MiniLobbyFrameBottomCommunity_OnClick,
    functiontype = FunctionType.COMMUNITY
  }
  self.UIBtnMap.GVoiceJoinRoomBtn = {
    orgfuncName = "GVoiceJoinRoomBtn_OnClick();",
    hookfuncName = "BtnClickHookFunc",
    orgfunc = GVoiceJoinRoomBtn_OnClick,
    functiontype = FunctionType.VOICE_ROOM
  }
  self.UIBtnMap.FriendFrameTabsTab2 = {
    orgfuncName = "FriendTabBtnTemplate_OnClick();",
    hookfuncName = "BtnClickHookFunc",
    orgfunc = FriendTabBtnTemplate_OnClick,
    functiontype = FunctionType.GCHAT_CHAT_MSG,
    prefixBtnName = "FriendFrameTabsTab",
    type = self.UIBtnType.EXCLUSIVE
  }
  self.UIBtnMap.FriendChatFrameMainTab2 = {
    orgfuncName = "FriendChat_FriendTabBtnTemplate_OnClick();",
    hookfuncName = "BtnClickHookFunc",
    orgfunc = FriendChat_FriendTabBtnTemplate_OnClick,
    functiontype = FunctionType.GCHAT_CHAT_MSG,
    prefixBtnName = "FriendChatFrameMainTab",
    type = self.UIBtnType.EXCLUSIVE
  }
  self.UIBtnMap.PlayerExhibitionCenterLeftTabBtn3 = {
    orgfuncName = "ExhibitionLeftTabBtnTemplate_OnClick();",
    hookfuncName = "BtnClickHookFunc",
    orgfunc = ExhibitionLeftTabBtnTemplate_OnClick,
    functiontype = FunctionType.PL_HOMEPAGE_DYNAMIC,
    prefixBtnName = "PlayerExhibitionCenterLeftTabBtn",
    type = self.UIBtnType.EXCLUSIVE
  }
  self.UIBtnMap.FriendChatFrameMainBottomSendBtn = {
    orgfuncName = "FriendChatFrameMainBottomSendBtn_OnClick();",
    hookfuncName = "BtnClickHookFunc",
    orgfunc = FriendChatFrameMainBottomSendBtn_OnClick,
    functiontype = FunctionType.FRIEND_CHAT_MSG
  }
  self.UIBtnMap.FriendChatFrameMainBottomChatEdit = {
    orgfuncName = "FriendChatFrameMainBottomChatEdit_OnFocusLost();",
    hookfuncName = "BtnClickHookFunc",
    orgfunc = FriendChatFrameMainBottomChatEdit_OnFocusLost,
    functiontype = FunctionType.FRIEND_CHAT_MSG
  }
  self.UIBtnMap.PlayerCenterDataEditPage1NickNameBtn = {
    orgfuncName = "PlayerCenterDataEditPage1NickName_OnClick();",
    hookfuncName = "BtnClickHookFunc",
    orgfunc = PlayerCenterDataEditPage1NickName_OnClick,
    functiontype = FunctionType.RSET_NICKNAME
  }
  self.UIBtnMap.GameSetFrameBaseLayersScrollMotifyName = {
    orgfuncName = "BaseMotifyName_OnClick();",
    hookfuncName = "BtnClickHookFunc",
    orgfunc = BaseMotifyName_OnClick,
    functiontype = FunctionType.RSET_NICKNAME
  }
  self.UIBtnMap.FriendDynamicFrameEditSendBtn = {
    orgfuncName = "FriendDynamicFrameEditSendBtn_OnClick();",
    hookfuncName = "BtnClickHookFunc",
    orgfunc = FriendDynamicFrameEditSendBtn_OnClick,
    functiontype = FunctionType.PL_HOMEPAGE_COMMENT
  }
  self.UIBtnMap.FriendDynamicFrameEditTextEdit = {
    orgfuncName = "FriendDynamicFrameEditTextEdit_OnEnterPressed();",
    hookfuncName = "BtnClickHookFunc",
    orgfunc = FriendDynamicFrameEditTextEdit_OnEnterPressed,
    functiontype = FunctionType.PL_HOMEPAGE_COMMENT
  }
  self.hooklist = {}
  self.container = _G.container
  for k, v in pairs(self.UIBtnMap) do
    if k and v and v.orgfuncName and v.hookfuncName then
      self:hook(v.orgfuncName, v.hookfuncName)
    end
  end
end

function FunctionLimitCtrl:hook(s, f)
  self.container.hook[s] = {method = f, obj = self}
  table.insert(self.hooklist, s)
end

function FunctionLimitCtrl:BtnClickHookFunc()
  print("FunctionLimitCtrl.BtnClickHookFunc:")
  local btnname = this:GetName()
  local haveHooked = false
  local functiontype, orgfunc
  print("btnname = ", btnname)
  if self.UIBtnMap[btnname] then
    local v = self.UIBtnMap[btnname]
    haveHooked = true
    orgfunc = v.orgfunc
    functiontype = v.functiontype
  else
    haveHooked = false
    for k, v in pairs(self.UIBtnMap) do
      if k and v and v.prefixBtnName and string.find(btnname, v.prefixBtnName) then
        orgfunc = v.orgfunc
      end
    end
  end
  if haveHooked then
    if self:IsNormalBtnClick(functiontype) and orgfunc then
      orgfunc()
    end
  elseif orgfunc then
    orgfunc()
  end
end

function FunctionLimitCtrl:IsNormalBtnClick(func)
  print("FunctionLimitCtrl.IsNormalBtnClick:")
  local LimitType = FunctionLimitType.PASS
  LimitType = FunctionLimitClass:GetModeFuncLimitType(func)
  print("LimitType = ", LimitType)
  if LimitType == FunctionLimitType.PASS then
    return true
  else
    local handle = self.HandleTypeMap[LimitType]
    local param = self.ParamMap[func]
    param.FunctionType = func
    if handle then
      handle(param)
      return false
    end
    return false
  end
end

function FunctionLimitCtrl.ShowGameTips(param)
  print("FunctionLimitCtrl.ShowGameTips:")
  if AccountGameModeClass:IsVisitorMode() then
    if param and param.visitorTip and string.len(param.visitorTip) > 0 then
      ShowGameTips(param.visitorTip, 3)
    else
      ShowGameTips(GetS(100265))
    end
  elseif param and param.tip and 0 < string.len(param.tip) then
    ShowGameTips(param.tip, 3)
  else
    ShowGameTips(GetS(100264), 3)
  end
end

function FunctionLimitCtrl.ShowAuthenticationFrame(param)
  print("FunctionLimitCtrl.ShowAuthenticationFrame:", param)
  if AccountGameModeClass:IsVisitorMode() then
    if param and param.visitorTip and string.len(param.visitorTip) > 0 then
      ShowGameTips(param.visitorTip, 3)
    else
      ShowGameTips(GetS(100265))
    end
  elseif param and param.tip and 0 < string.len(param.tip) then
    ShowGameTips(param.tip, 3)
  else
    ShowGameTips(GetS(100265), 3)
  end
  if param and param.FunctionType then
    IdentityNameAuthClass:SPSceneByFunctionType(param.FunctionType)
  end
  local adsType = RealNameFunc and RealNameFunc.isShowIdentityNameAuth and RealNameFunc:isShowIdentityNameAuth(8)
  if adsType then
    ShowIdentityNameAuthFrame(true, true, nil, nil, nil, adsType, true)
  else
    ShowIdentityNameAuthFrame(true, true)
  end
end

function FunctionLimitCtrl.ShowFrameAndTips(param)
  print("FunctionLimitCtrl.ShowFrameAndTips:")
  if AccountGameModeClass:IsVisitorMode() then
    if param and param.visitorTip and string.len(param.visitorTip) > 0 then
      ShowGameTips(param.visitorTip, 3)
    else
      ShowGameTips(GetS(100265))
    end
  elseif param and param.tip and 0 < string.len(param.tip) then
    ShowGameTips(param.tip, 3)
  else
    ShowGameTips(GetS(100265), 3)
  end
  if param and param.FunctionType then
    IdentityNameAuthClass:SPSceneByFunctionType(param.FunctionType)
  end
  local adsType = RealNameFunc and RealNameFunc.isShowIdentityNameAuth and RealNameFunc:isShowIdentityNameAuth(8)
  if adsType then
    ShowIdentityNameAuthFrame(true, true, nil, nil, nil, adsType, true)
  else
    ShowIdentityNameAuthFrame(true, true)
  end
end

function FunctionLimitCtrl.ShowFrameAndTipsForce(param)
  print("FunctionLimitCtrl.ShowFrameAndTipsForce:")
  if param and param.FunctionType then
    IdentityNameAuthClass:SPSceneByFunctionType(param.FunctionType)
  end
  local adsType = RealNameFunc and RealNameFunc.isShowIdentityNameAuth and RealNameFunc:isShowIdentityNameAuth(8)
  if adsType then
    ShowIdentityNameAuthFrame(false, true, nil, nil, nil, adsType, true)
  else
    ShowIdentityNameAuthFrame(false, true)
  end
end
