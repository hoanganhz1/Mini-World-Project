local PlayerInfoCardModel = ClassEx("PlayerInfoCardModel", ClassList.UIBaseModel)

function PlayerInfoCardModel:Create(param)
  return ClassList.PlayerInfoCardModel.new(param)
end

function PlayerInfoCardModel:Init(param)
  self.super:Init(param)
  self.cache_data = {}
  self.funcBtnCondition = {
    [GetInst("PlayerInfoCardMgr").def_funcBtn.SwitchTop] = self.CheckCondition_FuncBtn_SwitchTop,
    [GetInst("PlayerInfoCardMgr").def_funcBtn.Remark] = self.CheckCondition_FuncBtn_Remark,
    [GetInst("PlayerInfoCardMgr").def_funcBtn.FriendTrack] = self.CheckCondition_FuncBtn_FriendTrack,
    [GetInst("PlayerInfoCardMgr").def_funcBtn.NearbyTrack] = self.CheckCondition_FuncBtn_NearbyTrack,
    [GetInst("PlayerInfoCardMgr").def_funcBtn.AddFriend] = self.CheckCondition_FuncBtn_AddFriend,
    [GetInst("PlayerInfoCardMgr").def_funcBtn.PrivateChat] = self.CheckCondition_FuncBtn_PrivateChat,
    [GetInst("PlayerInfoCardMgr").def_funcBtn.TeamTransLeader] = self.CheckCondition_FuncBtn_TeamTransLeader,
    [GetInst("PlayerInfoCardMgr").def_funcBtn.TeamKickMember] = self.CheckCondition_FuncBtn_TeamKickMember,
    [GetInst("PlayerInfoCardMgr").def_funcBtn.SendGift] = self.CheckCondition_FuncBtn_SendGift,
    [GetInst("PlayerInfoCardMgr").def_funcBtn.TeamInvite] = self.CheckCondition_FuncBtn_TeamInvite,
    [GetInst("PlayerInfoCardMgr").def_funcBtn.Focus] = self.CheckCondition_FuncBtn_Focus
  }
  self.defualt_headInfo = {
    frame = 1,
    model = 2,
    skinID = 0,
    hasAvatar = 0
  }
end

function PlayerInfoCardModel:CheckParam()
  local param = self:GetIncomingParam()
  if not param or not param.uin then
    if get_game_env() == 1 and PlatformUtility:isDevBuild() then
      ShowGameTipsWithoutFilter("env1\230\143\144\231\164\186:PlayerInfoCardModel:CheckParam, \231\188\186\229\176\145,\232\175\183\228\191\174\229\164\141")
    end
    return false
  end
  if param.uin == GetMiniCaptainUin() then
    return false
  end
  if GetInst("PlayerInfoCardMgr"):IsProhibitUin(param.uin) then
    return false
  end
  if not param.supportSelf and param.uin == AccountManager:getUin() then
    return false
  end
  if not self:GetNodeLifeTag() then
    if get_game_env() == 1 and PlatformUtility:isDevBuild() then
      ShowGameTipsWithoutFilter("env1\230\143\144\231\164\186:PlayerInfoCardModel:CheckParam, \229\143\130\230\149\176life\229\191\133\233\161\187\228\184\186string,\232\175\183\228\191\174\229\164\141")
    end
    return false
  end
  return true
end

function PlayerInfoCardModel:Refresh()
  self.cache_data = {}
end

function PlayerInfoCardModel:SetUin(uin)
  self.cache_data.uin = uin
end

function PlayerInfoCardModel:GetUin()
  return self.cache_data.uin or 0
end

function PlayerInfoCardModel:SetBattlePass(level)
  self.cache_data.bpLv = tonumber(level) or 0
end

function PlayerInfoCardModel:GetBattlePass()
  return self.cache_data.bpLv or 0
end

function PlayerInfoCardModel:SetHeadInfo(headInfo)
  if "table" ~= type(headInfo) then
    headInfo = copy_table(self.defualt_headInfo)
  else
    for key, value in pairs(self.defualt_headInfo) do
      headInfo[key] = headInfo[key] or value
    end
  end
  self.cache_data.headInfo = headInfo
end

function PlayerInfoCardModel:GetHeadInfo(headInfo)
  return self.cache_data.headInfo or copy_table(self.defualt_headInfo)
end

function PlayerInfoCardModel:MatchNodeLifeTag(lifeTag)
  local param = self:GetIncomingParam()
  if lifeTag and lifeTag == tostring(param.lifeTag) then
    return true
  end
  return false
end

function PlayerInfoCardModel:GetNodeLifeTag()
  local param = self:GetIncomingParam()
  if "string" == type(param.lifeTag) then
    return param.lifeTag
  end
  return nil
end

function PlayerInfoCardModel:GetUserDataStr()
  local param = self:GetIncomingParam()
  if "string" == type(param.userDataStr) then
    return param.userDataStr
  end
  return nil
end

function PlayerInfoCardModel:GetPosCfg()
  local param = self:GetIncomingParam()
  if "table" == type(param.posCfg) then
    return param.posCfg
  end
  return {}
end

function PlayerInfoCardModel:GetFromPage()
  local param = self:GetIncomingParam()
  if "table" == type(param) then
    return param.fromPage
  end
  return nil
end

function PlayerInfoCardModel:ShowRoleLabel()
  local param = self:GetIncomingParam()
  if param.showRoleLabel and G_GetRecommendationsOpen() then
    return true
  end
  return false
end

function PlayerInfoCardModel:SetShowMode(showMode)
  self.cache_data.showMode = showMode
end

function PlayerInfoCardModel:IsWholeMode()
  return self.cache_data.showMode == GetInst("PlayerInfoCardMgr").def_mode.Whole
end

function PlayerInfoCardModel:SetRoleLabels(roleLabels)
  roleLabels = roleLabels or {}
  local temp = {}
  local showCnt = 0
  local cntLimit = GetInst("PlayerInfoCardMgr"):GetLabelShowCntLimit() or 0
  roleLabels = self:SortRoleLabel(roleLabels)
  for index, label in ipairs(roleLabels) do
    if showCnt >= cntLimit then
      break
    end
    if "table" == type(label) and "string" == type(label.label) and "" ~= label.label then
      table.insert(temp, label)
    end
  end
  self.cache_data.roleLabels = temp
end

function PlayerInfoCardModel:GetRoleLabels()
  return self.cache_data.roleLabels or {}
end

function PlayerInfoCardModel:SetDescType(descType)
  self.cache_data.descType = descType
end

function PlayerInfoCardModel:GetDescType()
  return self.cache_data.descType
end

function PlayerInfoCardModel:SetNickName(nickName)
  self.cache_data.nickName = nickName
end

function PlayerInfoCardModel:GetNickName()
  local str = GetInst("PlayerInfoCardMgr"):GetFriendRemark(self:GetUin()) or self:GetRealNickName()
  return str
end

function PlayerInfoCardModel:GetRealNickName()
  local str = self.cache_data.nickName or ""
  return str
end

function PlayerInfoCardModel:SetGender(gender)
  self.cache_data.gender = gender
end

function PlayerInfoCardModel:GetGender()
  return self.cache_data.gender
end

function PlayerInfoCardModel:SetFuncBtns(funcBtns)
  local funcBtnTypes = {}
  local funcBtnHock = {}
  local funcBtnData = {}
  local hasCache = {}
  local forbiddenFuncBtns = GetInst("PlayerInfoCardMgr").forbiddenFuncBtn or {}
  local myuin = AccountManager:getUin()
  for index, funcBtnInfo in ipairs(funcBtns or {}) do
    if "table" == type(funcBtnInfo) and not forbiddenFuncBtns[funcBtnInfo.type] and self:CheckFuncBtnCondition(funcBtnInfo.type, funcBtnInfo.data) and not hasCache[funcBtnInfo.type] then
      local add = true
      if self:GetUin() == myuin and funcBtnInfo.type ~= GetInst("PlayerInfoCardMgr").def_funcBtn.PlayerCenter then
        add = false
      end
      if add then
        table.insert(funcBtnTypes, funcBtnInfo.type)
        hasCache[funcBtnInfo.type] = #funcBtnTypes
        funcBtnHock[funcBtnInfo.type] = funcBtnInfo.hock
        funcBtnData[funcBtnInfo.type] = funcBtnInfo.data
      end
    end
  end
  if hasCache[GetInst("PlayerInfoCardMgr").def_funcBtn.NearbyTrack] and hasCache[GetInst("PlayerInfoCardMgr").def_funcBtn.FriendTrack] then
    table.remove(funcBtnTypes, hasCache[GetInst("PlayerInfoCardMgr").def_funcBtn.FriendTrack])
  end
  self.cache_data.funcBtnTypes = funcBtnTypes
  self.cache_data.funcBtnHock = funcBtnHock
  self.cache_data.funcBtnData = funcBtnData
  return funcBtnTypes
end

function PlayerInfoCardModel:SetExBtns(exBtnTypes)
  local exBtns = {}
  local hasCache = {}
  for index, exBtnType in ipairs(exBtnTypes or {}) do
    if not hasCache[exBtnType] then
      local add = true
      if not IsMyFriend(self:GetUin()) and exBtnType == GetInst("PlayerInfoCardMgr").def_exBtn.DelFriend then
        add = false
      end
      if add then
        table.insert(exBtns, exBtnType)
        hasCache[exBtnType] = #exBtns
      end
    end
  end
  self.cache_data.exBtns = exBtns
  return exBtns
end

function PlayerInfoCardModel:GetFuncBtns()
  return self.cache_data.funcBtnTypes or {}
end

function PlayerInfoCardModel:GetFuncBtnData(funcBtnType)
  local funcBtnData = self.cache_data.funcBtnData or {}
  return funcBtnData[funcBtnType]
end

function PlayerInfoCardModel:IsFuncBtnHock(funcBtnType)
  local funcBtnHock = self.cache_data.funcBtnHock or {}
  return funcBtnHock[funcBtnType]
end

function PlayerInfoCardModel:IsFriendTrackMode()
  for index, value in ipairs(self:GetFuncBtns()) do
    if value == GetInst("PlayerInfoCardMgr").def_funcBtn.FriendTrack then
      return true
    end
  end
  return false
end

function PlayerInfoCardModel:GetFriendStateDesc()
  local uin = self:GetUin()
  local retDesc = ""
  if IsMyFriend(uin) then
    repeat
      local fridData = GetFriendDataByUin(uin, false, true)
      if "table" ~= type(fridData) or not fridData.uin then
      elseif not fridData.is_online then
        retDesc = GetS(4716)
      elseif not fridData.is_ingame then
        retDesc = GetS(4715)
      else
        local ingame_exdata = fridData.ingame_exdata
        if not ingame_exdata then
          retDesc = GetS(1112918)
        elseif ingame_exdata.roomlabel then
          local labelStr = GetInst("MapKindMgr"):GetKindName(tonumber(ingame_exdata.roomlabel) or 0, GetLabel2Owtype(ingame_exdata.roomtype or 0))
          if labelStr then
            retDesc = string.format(GetS(1112920), labelStr or "")
          else
            retDesc = GetS(1112919)
          end
        else
          retDesc = GetS(1112919)
          break -- pseudo-goto
        end
      end
    until true
  end
  return retDesc
end

function PlayerInfoCardModel:ReqRoleProfile(uin, callBack)
  if "function" ~= type(callBack) then
    function callBack()
    end
  end
  t_exhibition:GetPlayerProfileByUin(uin, function(ret)
    threadpool:work(function()
      local tempCache = {}
      if ret and ret.profile and next(ret.profile) then
        t_exhibition.setRetToPoolByUin(ret, uin)
        local profile = ret.profile
        if profile then
          local headInfo = copy_table(self.defualt_headInfo)
          headInfo.frame = profile.head_frame_id or headInfo.frame
          if profile.RoleInfo then
            headInfo.model = profile.RoleInfo.Model or headInfo.model
            headInfo.skinID = profile.RoleInfo.SkinID or headInfo.skinID
            headInfo.hasAvatar = profile.RoleInfo.HasAvatar or headInfo.hasAvatar
          end
          if headInfo.model <= 0 then
            headInfo.model = 2
          end
          tempCache.headInfo = headInfo
          if profile.RoleInfo then
            tempCache.nickName = profile.RoleInfo.NickName
          end
          if profile.gender then
          end
          tempCache.gender = profile.gender
          tempCache.expert = profile.expert
          local unregisterTime = tonumber(profile.unregister_time)
          if unregisterTime and 0 < unregisterTime and not tempCache.nickName then
            tempCache.nickName = GetS(9218) or "-"
          end
        end
      end
      if not tempCache.nickName then
        local fridData = GetFriendDataByUin(uin, true, true)
        if fridData then
          local headInfo = copy_table(self.defualt_headInfo)
          headInfo.frame = fridData.headframe or headInfo.frame
          headInfo.model = fridData.headmodel or headInfo.model
          headInfo.skinID = fridData.headskin or headInfo.skinID
          headInfo.hasAvatar = fridData.HasAvatar or headInfo.hasAvatar
          if headInfo.model <= 0 then
            headInfo.model = 2
          end
          tempCache.headInfo = headInfo
          tempCache.nickName = fridData.name or "-"
        end
      end
      callBack(tempCache)
    end)
  end, nil)
end

function PlayerInfoCardModel:SortRoleLabel(labels)
  if "table" == type(labels) then
    local sortValueTb = GetInst("PlayerInfoCardMgr"):GetLabelGroupSortValueTb()
    table.sort(labels, function(a, b)
      local a_sv = 0
      local b_sv = 0
      if "table" == type(a) then
        a_sv = sortValueTb[a.label_group] or 0
      end
      if "table" == type(b) then
        b_sv = sortValueTb[b.label_group] or 0
      end
      return a_sv > b_sv
    end)
  end
  return labels
end

function PlayerInfoCardModel:ReqRoleLabels(uin, callBack)
  if "function" ~= type(callBack) then
    function callBack()
    end
  end
  local myuin = AccountManager:getUin()
  local s2, s2t, s2tpure = get_login_sign()
  local now_ = getServerTime()
  local md5 = gFunc_getmd5(now_ .. s2 .. myuin)
  local token = gFunc_getmd5(now_ .. s2t .. myuin)
  local url = GePushUrl() .. "/miniw/social_proxy?cmd=user_short_label_recommend&uin_list=" .. uin .. "&uin=" .. myuin
  url = url .. s2t .. "&time=" .. now_ .. "&token=" .. token .. "&auth=" .. md5
  ns_http.func.rpc_string_raw_ex(url, function(ret)
    if ret then
      local retTable = json2table(ret) or {}
      if next(retTable) and retTable.code == 0 then
        if "table" ~= type(retTable.data) or "table" ~= type(retTable.data.recommend_list) then
          return
        end
        for index, recommend in ipairs(retTable.data.recommend_list) do
          if "table" == type(recommend) and recommend.uin == uin then
            if "table" == type(recommend.label_list) then
              callBack(recommend.label_list, uin)
            end
            break
          end
        end
      end
    end
  end, nil, nil, 2)
end

function PlayerInfoCardModel:ReqRoleRoleDesc(uin, callBack)
  if "function" ~= type(callBack) then
    function callBack()
    end
  end
end

function PlayerInfoCardModel:ReqRoleRoleAchieve(uin, callBack)
  local url_ = g_http_common .. "/miniw/achieve?act=query_others_achieve_task&op_uin=" .. uin .. "&" .. http_getS1()
  Log(url_)
  if "function" ~= type(callBack) then
    function callBack()
    end
  end
  
  local function cb(ret, uin)
    if ret and ret.ret == 0 then
      local achieveData = ret.data[1].used_achieve
      if achieveData and next(achieveData) ~= nil then
        callBack(achieveData, uin)
      end
    end
  end
  
  ns_http.func.rpc(url_, cb, uin, nil, true)
end

function PlayerInfoCardModel:ReqRoleBattlePass(uin, callBack)
  if "function" ~= type(callBack) then
    function callBack()
    end
  end
end

function PlayerInfoCardModel:CheckFuncBtnCondition(funcBtnType, data)
  local condtionFunc = self.funcBtnCondition[funcBtnType]
  if "function" == type(condtionFunc) then
    return condtionFunc(self, data)
  end
  return true
end

function PlayerInfoCardModel:CheckCondition_FuncBtn_SwitchTop()
  return IsMyFriend(self:GetUin())
end

function PlayerInfoCardModel:CheckCondition_FuncBtn_Remark()
  return IsMyFriend(self:GetUin())
end

function PlayerInfoCardModel:CheckCondition_FuncBtn_FriendTrack()
  return IsMyFriend(self:GetUin()) and not ClientCurGame:isInGame()
end

function PlayerInfoCardModel:CheckCondition_FuncBtn_NearbyTrack(data)
  if ClientCurGame and ClientCurGame:isInGame() then
    return false
  end
  data = data or self:GetFuncBtnData(GetInst("PlayerInfoCardMgr").def_funcBtn.NearbyTrack)
  local trackState, confirmStep = FriendTraceMgr:GetTrackStatebyInGameExData(self:GetUin(), data)
  return trackState == FriendTraceMgr.define.trackType.Direct or trackState == FriendTraceMgr.define.trackType.Confirm
end

function PlayerInfoCardModel:CheckCondition_FuncBtn_AddFriend()
  return not IsMyFriend(self:GetUin())
end

function PlayerInfoCardModel:CheckCondition_FuncBtn_PrivateChat()
  return IsMyFriend(self:GetUin())
end

function PlayerInfoCardModel:CheckCondition_FuncBtn_TeamTransLeader()
  local teamService = GetInst("TeamupService")
  local myuin = AccountManager:getUin()
  local uin = self:GetUin()
  if teamService and teamService:IsInTeam(myuin) and teamService:IsInTeam(uin) then
    local isLeader = teamService:IsLeader(myuin)
    return isLeader
  end
  return false
end

function PlayerInfoCardModel:CheckCondition_FuncBtn_TeamKickMember()
  local teamService = GetInst("TeamupService")
  local myuin = AccountManager:getUin()
  local uin = self:GetUin()
  if teamService and teamService:IsInTeam(myuin) and teamService:IsInTeam(uin) then
    local isLeader = teamService:IsLeader(myuin)
    return isLeader
  end
  return false
end

function PlayerInfoCardModel:CheckCondition_FuncBtn_TeamInvite()
  return true
end

function PlayerInfoCardModel:CheckCondition_FuncBtn_Focus()
  return true
end

function PlayerInfoCardModel:CheckInitBestPartnerInfo(callfun)
  local param = self:GetIncomingParam()
  if param.isSetBestPartner then
    if callfun then
      callfun(param.BestPartner)
    end
  elseif GetInst("BestPartnerDataMgr") then
    GetInst("BestPartnerDataMgr"):GetIsPartnerAndPartnerInfoByUin(function(isPartner, PartnerInfo)
      if callfun then
        callfun(PartnerInfo)
      end
    end, self:GetUin())
  end
end

function PlayerInfoCardModel:CheckCondition_FuncBtn_SendGift()
  if self:GetFromPage() == GetInst("PlayerInfoCardMgr").def_fromPage.TeamMainAvator then
    local teamService = GetInst("TeamupService")
    local myuin = AccountManager:getUin()
    local uin = self:GetUin()
    if teamService and teamService:IsInTeam(myuin) and teamService:IsInTeam(uin) then
      local isLeader = teamService:IsLeader(myuin)
      if isLeader then
        return false
      end
    end
    return true
  else
    return true
  end
end
