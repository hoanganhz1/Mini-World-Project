local PlayerInfoCardMgr = ClassEx("PlayerInfoCardMgr")
local instance

function PlayerInfoCardMgr:GetInst()
  if not instance then
    instance = ClassList.PlayerInfoCardMgr.instance()
    instance:AfterInit()
  end
  return instance
end

function PlayerInfoCardMgr:AfterInit()
  print("=======PlayerInfoCardMgr:Init()=======")
  self.def_funcBtn = {
    PlayerCenter = 0,
    AddFriend = 1,
    PrivateChat = 2,
    SwitchTop = 3,
    Remark = 4,
    TeamTransLeader = 5,
    TeamKickMember = 6,
    NearbyTrack = 7,
    FriendTrack = 8,
    SendGift = 9,
    TeamInvite = 10,
    Focus = 11
  }
  self.forbiddenFuncBtn = {
    [self.def_funcBtn.SwitchTop] = true,
    [self.def_funcBtn.Remark] = true,
    [self.def_funcBtn.NearbyTrack] = true,
    [self.def_funcBtn.SendGift] = true,
    [self.def_funcBtn.Focus] = true
  }
  self.def_exBtn = {DelFriend = 0, Report = 1}
  self.def_mode = {Whole = 0, Simple = 1}
  self.def_descType = {
    Custom = 0,
    FridOnlineStatus = 1,
    Recommend = 2
  }
  self.def_coreEvt = {
    FuncBtn_Click = "PlayerInfoCardMgr_FuncBtn_Click"
  }
  self.def_direction = {left = 0, right = 1}
  self.def_margin = {
    top = 36,
    bottom = 36,
    left = 0,
    right = 0
  }
  self.def_arrowLimitY = {top = 45, bottom = 20}
  self.def_fromPage = {
    Friend = 1,
    FriendChat = 2,
    GroupChat = 3,
    RoomMember = 4,
    RoomChat = 5,
    RoomExit = 6,
    TeamMainAvator = 7,
    MapPageComment = 8,
    MapPageRoom = 9,
    MapDetailInfo = 10,
    SearchPlayer = 11,
    WorkSpaceMember = 12,
    HomelandFridChat = 13,
    RecentlyPlayer = 14,
    NearbyPlayer = 15,
    MessageGroup = 16,
    GroupMember = 17,
    HomelandChat = 18,
    ResourceShop = 19,
    FollowPlayers = 20,
    BestPartner = 21,
    SocialCommon = 22,
    Dynamic = 23
  }
  for key, evtName in pairs(self.def_coreEvt) do
    SandboxLua.eventDispatcher:CreateEvent(nil, evtName)
  end
  self.waitDestoryEvt = {}
end

function PlayerInfoCardMgr:InitData()
end

function PlayerInfoCardMgr:RegisterServiceListeners()
end

function PlayerInfoCardMgr:SetOldUIMaskVisible(visible)
  local obj = getglobal("PlayInfoCardOldUIMask")
  if obj then
    if visible then
      obj:Show()
    else
      obj:Hide()
    end
  end
end

function PlayerInfoCardMgr:CheckOldUIMaskNeedHide(resetPos)
  if not self:IsShown() then
    self:SetOldUIMaskVisible(false)
  end
  if resetPos then
    local obj = getglobal("PlayInfoCardOldUIMask")
    local objPlane = getglobal("PlayInfoCardOldUIMaskPlane")
    if obj and objPlane then
      local boxObj = obj:GetAbsRect()
      local boxPlane = objPlane:GetAbsRect()
      local offsetRange = boxPlane.m_nBottom - boxPlane.m_nTop - (boxObj.m_nBottom - boxObj.m_nTop)
      obj:setCurOffsetY(offsetRange * -0.25)
    end
  end
end

function PlayerInfoCardMgr:CreateSandboxEvent(coreEvt, lifeTag)
  local cusEventName = self:FormatSandboxEvent(coreEvt, lifeTag)
  SandboxLua.eventDispatcher:CreateEvent(nil, cusEventName)
  self.waitDestoryEvt[cusEventName] = nil
  return cusEventName
end

function PlayerInfoCardMgr:DestroySandboxEvent(coreEvt, lifeTag)
  local cusEventName = self:FormatSandboxEvent(coreEvt, lifeTag)
  self.waitDestoryEvt[cusEventName] = true
  if not self.__destoryEvtDelay then
    self.__destoryEvtDelay = GetInst("MiniUIScheduler"):regGloabel(function()
      for evtName, value in pairs(self.waitDestoryEvt) do
        if value then
          SandboxLua.eventDispatcher:DestroyEvent(nil, evtName)
        end
      end
      self.waitDestoryEvt = {}
      self.__destoryEvtDelay = nil
    end, 0, 0, 0.1, false)
  end
end

function PlayerInfoCardMgr:FormatSandboxEvent(coreEvt, lifeTag)
  if ("string" ~= type(coreEvt) or "string" ~= type(lifeTag)) and get_game_env() == 1 and PlatformUtility:isDevBuild() then
    ShowGameTipsWithoutFilter("env1\230\143\144\231\164\186:PlayerInfoCardMgr:FormatSandboxEvent,\232\175\183\228\191\174\229\164\141")
  end
  return string.format("%s*%s", tostring(coreEvt), tostring(lifeTag))
end

function PlayerInfoCardMgr:__IN_CalcAlignPosition(direction, rect)
  if direction == self.def_direction.left then
    local ret = {}
    ret.direction = direction
    ret.x = rect.x
    ret.y = rect.y + rect.h * 0.5
    return ret
  elseif direction == self.def_direction.right then
    local ret = {}
    ret.direction = direction
    ret.x = rect.x + rect.w
    ret.y = rect.y + rect.h * 0.5
    return ret
  end
  return nil
end

function PlayerInfoCardMgr:CloseUI()
  GetInst("MiniUIManager"):CloseUI("PlayerInfoCardAutoGen")
end

function PlayerInfoCardMgr:ShowByParam(param)
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/PlayerInfoCard",
    "miniui/miniworld/common",
    "miniui/miniworld/BestPartner"
  })
  GetInst("MiniUIManager"):OpenUI("PlayerInfoCard", "miniui/miniworld/PlayerInfoCard", "PlayerInfoCardAutoGen", param)
end

function PlayerInfoCardMgr:IsShown(checkLifeTag)
  local ctrl = GetInst("MiniUIManager"):GetCtrl("PlayerInfoCard")
  if ctrl and ctrl:IsShown() then
    if checkLifeTag then
      return checkLifeTag == ctrl:GetNodeLifeTag()
    else
      return true
    end
  end
  return false
end

function PlayerInfoCardMgr:ShowByParamOldUIObj(param, obj, direction, posFix)
  if "table" ~= type(param) then
    return
  end
  local posCfg = {}
  if "table" == type(posFix) then
    posFix = posFix or {}
    posFix.x = tonumber(posFix.x or 0) or 0
    posFix.y = tonumber(posFix.y or 0) or 0
    posCfg.posFix = posFix
  end
  if obj then
    local left = obj:GetRealLeft()
    local top = obj:GetRealTop()
    local width = obj:GetRealRight() - obj:GetRealLeft()
    local height = obj:GetRealBottom() - obj:GetRealTop()
    local rect = {
      x = left,
      y = top,
      w = width,
      h = height
    }
    rect.x = rect.x + (UIFrameMgr:GetScreenEdge() or 0)
    posCfg.alignPos = self:__IN_CalcAlignPosition(direction, rect)
    if posCfg.alignPos then
      posCfg.showArrow = true
    end
  end
  param.posCfg = posCfg
  self:ShowByParam(param)
end

function PlayerInfoCardMgr:ShowByParamFguiObj(param, obj, direction, posFix)
  if "table" ~= type(param) then
    return
  end
  local posCfg = {}
  if "table" == type(posFix) then
    posFix = posFix or {}
    posFix.x = tonumber(posFix.x or 0) or 0
    posFix.y = tonumber(posFix.y or 0) or 0
    posCfg.posFix = posFix
  end
  if obj then
    local temp = obj:localToGlobal({x = 0, y = 0})
    local left = temp.x
    local top = temp.y
    temp = obj:localToGlobal({
      x = obj:getWidth(),
      y = obj:getHeight()
    })
    local width = temp.x - left
    local height = temp.y - top
    local pivot = obj:getPivot()
    if not obj:isPivotAsAnchor() then
      pivot.x = 0
      pivot.y = 0
    end
    local rect = {
      x = left - pivot.x * width,
      y = top - pivot.y * height,
      w = width,
      h = height
    }
    posCfg.alignPos = self:__IN_CalcAlignPosition(direction, rect)
    if posCfg.alignPos then
      posCfg.showArrow = true
    end
  end
  param.posCfg = posCfg
  self:ShowByParam(param)
end

function PlayerInfoCardMgr:CloseUI()
  GetInst("MiniUIManager"):CloseUI("PlayerInfoCardAutoGen")
end

function PlayerInfoCardMgr:GetLabelGroupSortValueTb()
  local tb = {}
  setmetatable(tb, {
    __index = function(t, k)
      return -1
    end
  })
  local nscfg = ns_version.playerInfoCard
  if "table" == type(nscfg) and "string" == type(nscfg.lableGroupSort) then
    local parseTb = string.split(nscfg.lableGroupSort, ",")
    for index, value in ipairs(parseTb) do
      local num = tonumber(value)
      if num then
        tb[num] = #parseTb - index + 1
      end
    end
  end
  return tb
end

function PlayerInfoCardMgr:GetLabelShowCntLimit()
  local nscfg = ns_version.playerInfoCard
  if "table" == type(nscfg) and "number" == type(nscfg.labelShowCnt) then
    return nscfg.labelShowCnt
  end
  return 999
end

function PlayerInfoCardMgr:IsProhibitUin(uin)
  local nscfg = ns_version.playerInfoCard
  if "table" == type(nscfg) and "table" == type(nscfg.prohibitLook) then
    for index, value in ipairs(nscfg.prohibitLook) do
      if value == uin then
        return true
      end
    end
  end
  return false
end

function PlayerInfoCardMgr:GetLabelGroupColorCode(labelType)
  local nscfg = ns_version.playerInfoCard
  if "table" == type(nscfg) and "table" == type(nscfg.labelGroupColor) then
    return nscfg.labelGroupColor[tonumber(labelType)] or "green"
  end
  return "green"
end

function PlayerInfoCardMgr:IsFriendSticked(uin)
  if IsFriendTop then
    return IsFriendTop(uin)
  end
  return false
end

function PlayerInfoCardMgr:SwitchFriendStick(uin)
  local flag = self:IsFriendSticked(uin) and 0 or 1
  if ReqFriendTop then
    ReqFriendTop(uin, flag)
  end
end

function PlayerInfoCardMgr:GetFriendRemark(uin)
  if GetFriendNote then
    return GetFriendNote(uin)
  else
    return nil
  end
end

function PlayerInfoCardMgr:ShowModifyNoteFrame(uin, nickName)
  if uin and nickName then
    GetInst("MiniUIManager"):AddPackage({
      "miniui//miniworldcommon"
    })
    GetInst("MiniUIManager"):OpenUI("modifynote", "miniui/miniworld/modifynote", "modifynoteAutoGen", {
      fullScreen = {Type = "IgnoreEdge"},
      uin = uin,
      name = nickName
    })
  end
end

PlayerInfoCardMgr:GetInst()
