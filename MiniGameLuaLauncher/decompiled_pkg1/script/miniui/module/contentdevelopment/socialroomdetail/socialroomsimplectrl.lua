local SocialRoomSimpleCtrl = Class("SocialRoomSimpleCtrl", ClassList.UIBaseCtrl)

function SocialRoomSimpleCtrl:Create(param)
  return ClassList.SocialRoomSimpleCtrl.new(param)
end

function SocialRoomSimpleCtrl:Init(param)
  self.super:Init(param)
end

function SocialRoomSimpleCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self.define.PlayerInfoCard_LifeTag = "SocialRoomSimpleCtrl"
  self.define.bubbleType = {
    guide = 1,
    fridTeam = 2,
    none = 3
  }
end

function SocialRoomSimpleCtrl:Refresh()
  self.super:Refresh()
  self:RegistEvtListener()
  self:RegScheduler()
  self.model:ReqWholeWorldPlayerNum(false)
  self.view.root:setClickPass(true)
  local cnt = self.view.root:numChildren()
  for idx = 1, cnt do
    local item = self.view.root:getChildAt(idx - 1)
    item:setClickPass(false)
  end
  self:ReportTopView()
  SandboxLua.eventDispatcher:CreateEvent(nil, "JOIN_TEAM")
  self.joinTeamEvent = SandboxLua.eventDispatcher:SubscribeEvent(nil, "JOIN_TEAM", function(context)
    self:CheckFirstChanelBubble()
    self.view:setChangeChanelBtnState(true)
  end)
  SandboxLua.eventDispatcher:CreateEvent(nil, "QUIT_TEAM")
  self.quitTeamEvent = SandboxLua.eventDispatcher:SubscribeEvent(nil, "QUIT_TEAM", function(context)
    self.view:setChangeChanelBtnState(false)
    if YouMeVoiceMgr:configIsOpen() then
      YouMeVoiceMgr:JoinVoiceRoom(false)
    end
  end)
  self:CheckFirstFriendBubble()
  self:CheckFirstChanelBubble()
  self:ChekChangeChanelBtnState()
end

function SocialRoomSimpleCtrl:Reset()
  self.super:Reset()
  self:UnRegistEvtListener()
end

function SocialRoomSimpleCtrl:Remove()
  self.super:Reset()
  self:UnRegistEvtListener()
end

function SocialRoomSimpleCtrl:FGUIHandleEvent(eventName)
end

function SocialRoomSimpleCtrl:RegistEvtListener()
  self:UnRegistEvtListener()
  self.sanboxEvtListener = {}
  local infoCardMgr = GetInst("PlayerInfoCardMgr")
  local evtListenCfg = {
    {
      evtName = GetInst("SocialHallDataMgr").SandEvt.FriendCreateTeam,
      funcName = "SandboxHandler_FriendCreateTeam"
    },
    {
      evtName = GetInst("SocialHallDataMgr").SandEvt.WorldPlayerNum,
      funcName = "SandboxHandler_WorldPlayerNum"
    }
  }
  for index, evtCfg in ipairs(evtListenCfg or {}) do
    if "table" == type(evtCfg) and evtCfg.evtName and "function" == type(self[evtCfg.funcName]) then
      local function evtCb(context)
        if self:IsEnable() then
          local paramData = context:GetParamData()
          
          self[evtCfg.funcName](self, paramData)
        end
      end
      
      local listener = SandboxLua.eventDispatcher:SubscribeEvent(nil, evtCfg.evtName, evtCb)
      if listener then
        table.insert(self.sanboxEvtListener, {
          evtName = evtCfg.evtName,
          listener = listener
        })
      end
    end
  end
end

function SocialRoomSimpleCtrl:UnRegistEvtListener()
  for index, value in ipairs(self.sanboxEvtListener or {}) do
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, value.evtName, value.listener)
  end
  SandboxLua.eventDispatcher:UnsubscribeEvent(nil, "JOIN_TEAM", self.joinTeamEvent)
  SandboxLua.eventDispatcher:UnsubscribeEvent(nil, "QUIT_TEAM", self.quitTeamEvent)
  local infoCardMgr = GetInst("PlayerInfoCardMgr")
  self.sanboxEvtListener = {}
  if self.schedulerPlayerListKey then
    print("\231\164\190\228\186\164\229\164\167\229\142\133-\230\137\139\229\138\168\231\167\187\233\153\164 schedulerPlayerListKey=", self.schedulerPlayerListKey)
    GetInst("MiniUIScheduler"):unreg(self.schedulerPlayerListKey)
    self.schedulerPlayerListKey = nil
  end
  if self.schedulerWholePlayertKey then
    print("\231\164\190\228\186\164\229\164\167\229\142\133-\230\137\139\229\138\168\231\167\187\233\153\164 schedulerWholePlayertKey=", self.schedulerWholePlayertKey)
    GetInst("MiniUIScheduler"):unreg(self.schedulerWholePlayertKey)
    self.schedulerWholePlayertKey = nil
  end
end

function SocialRoomSimpleCtrl:SandboxHandler_FriendCreateTeam(paramData)
  paramData = paramData or {}
  local alignOldNode = getglobal("GongNengFrameTeamBtn")
  if paramData.uin and "string" == type(paramData.name) then
    name = GetInst("GameHallToolInterface"):CutStringByWord(paramData.name, 7)
    local contentText = string.format(GetS(28611), name)
    self:ShowTeamBtnBubble(contentText, self.define.bubbleType.fridTeam)
  end
end

function SocialRoomSimpleCtrl:SandboxHandler_WorldPlayerNum(paramData)
  paramData = paramData or {}
  if paramData.WorldPlayerNum then
    self.model:SetWholeWorldPlayerNum(paramData.WorldPlayerNum)
  end
end

function SocialRoomSimpleCtrl:ShowTeamBtnBubble(contentText, bubbleType)
  self.view:ShowTeamBtnBubble(contentText, bubbleType)
end

function SocialRoomSimpleCtrl:CheckFirstFriendBubble()
  if not GetInst("SocialHallDataMgr"):GetOtherCache("FirstFriendBubble") and ClientCurGame and ClientCurGame:isInGame() then
    local names = {}
    local num = ClientCurGame:getNumPlayerBriefInfo()
    for i = 1, num do
      if 2 < #names then
        break
      end
      local briefInfo = ClientCurGame:getPlayerBriefInfo(i - 1)
      if IsMyFriend(briefInfo.uin) then
        table.insert(names, DefMgr:filterString(briefInfo.nickname))
      end
    end
    if 0 < #names then
      local nameStr = table.concat(names, ",")
      nameStr = GetInst("GameHallToolInterface"):CutStringByWord(nameStr, 10)
      local content = string.format(GetS(28658), nameStr)
      self.view:ShowFriendBubble(content)
    end
  end
  GetInst("SocialHallDataMgr"):SetOtherCache("FirstFriendBubble", true)
end

function SocialRoomSimpleCtrl:ChekChangeChanelBtnState()
  local inTeam = GetInst("TeamupService"):IsInTeam(AccountManager:getUin())
  self.view:setChangeChanelBtnState(inTeam)
end

function SocialRoomSimpleCtrl:CheckFirstChanelBubble()
  if YouMeVoiceMgr:configIsOpen() and not GetInst("SocialHallDataMgr"):GetOtherCache("FirstChanelBubble") and ClientCurGame and ClientCurGame:isInGame() and GetInst("TeamupService"):IsInTeam(AccountManager:getUin()) then
    GetInst("SocialHallDataMgr"):SetOtherCache("FirstChanelBubble", true)
    self.view:ShowChangeChanelBubble(GetS(55588))
  end
end

function SocialRoomSimpleCtrl:IsEnable()
  return not tolua.isnull(self.view.root) and self.view.root:isVisible()
end

function SocialRoomSimpleCtrl:RegScheduler()
  if not self.schedulerPlayerListKey then
    self.schedulerPlayerListKey = GetInst("MiniUIScheduler"):regPrivate(self.view.root, function()
      self:RefreshPlayerCntDesc()
    end, 0.1, 4294967280, 0, false)
    print("\231\164\190\228\186\164\229\164\167\229\142\133-\229\174\154\230\151\182\229\153\168\231\155\145\229\144\172 schedulerPlayerListKey=", self.schedulerPlayerListKey)
  end
  if not self.schedulerWholePlayertKey then
    self.schedulerWholePlayertKey = GetInst("MiniUIScheduler"):regPrivate(self.view.root, function()
      self:RefreshPlayerCntDesc()
      self.model:ReqWholeWorldPlayerNum(true)
    end, 5, 4294967280, 0, false)
    print("\231\164\190\228\186\164\229\164\167\229\142\133-\229\174\154\230\151\182\229\153\168\231\155\145\229\144\172 schedulerWholePlayertKey=", self.schedulerWholePlayertKey)
  end
end

function SocialRoomSimpleCtrl:RefreshPlayerCntDesc()
  local max = 1
  if ClientCurGame and ClientCurGame.getMaxPlayerNum then
    max = ClientCurGame:getMaxPlayerNum()
  end
  local cur = self:GetPlayerCnt()
  self.view:UpdatePlayerCntLabel(cur, max)
end

function SocialRoomSimpleCtrl:SetDetailViewShow(bshow)
  if bshow then
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/c_miniwork"
    })
    GetInst("MiniUIManager"):OpenUI("SocialRoomDetail", "miniui/miniworld/SocialRoomDetail", "SocialRoomDetailAutoGen", {
      rootNode = self.view.root,
      sortingOrder = 10
    })
  else
    GetInst("MiniUIManager"):CloseUI("SocialRoomDetailAutoGen")
  end
end

function SocialRoomSimpleCtrl:SimpleTouchObjClick(obj, context)
  self:SetDetailViewShow(not self:GetDetailViewShow())
  if self:GetDetailViewShow() then
    self:StandReport("SOCIA_HALL_CONTAINER", "SociaHallListButton", "click")
  end
end

function SocialRoomSimpleCtrl:GetDetailViewShow()
  GetInst("MiniUIManager"):IsShown("SocialRoomDetailAutoGen")
end

function SocialRoomSimpleCtrl:GetBubbleType()
  return self.view.bubbleType or self.define.bubbleType.none
end

function SocialRoomSimpleCtrl:StandReport(cid, oid, evt, eventTb, sid)
  sid = sid or 1003
  eventTb = eventTb or {
    cid = G_GetFromMapid(),
    standby1 = self:GetPlayerCnt(),
    standby2 = self:GetWholeWorldPlayerNum()
  }
  eventTb.cid = eventTb.cid or G_GetFromMapid()
  standReportEvent(sid, cid, oid, evt, eventTb)
end

local _lastRptTopView = -1

function SocialRoomSimpleCtrl:ReportTopView()
  local cid = G_GetFromMapid()
  local curCnt = self:GetPlayerCnt()
  threadpool:work(function()
    threadpool:wait(2)
    if _lastRptTopView == RoomInteractiveData.initTk then
      return
    end
    local eventTb = {
      cid = cid,
      standby1 = curCnt,
      standby2 = self:GetWholeWorldPlayerNum()
    }
    standReportEvent(1003, "SOCIA_HALL_TOP", "-", "view", eventTb)
    _lastRptTopView = RoomInteractiveData.initTk
  end)
end

function SocialRoomSimpleCtrl:GetPlayerCnt()
  return self.model:GetPlayerCnt()
end

function SocialRoomSimpleCtrl:GetWholeWorldPlayerNum()
  return self.model:GetWholeWorldPlayerNum()
end

function SocialRoomSimpleCtrl:RefreshMatchProgress(current, totoal, str)
  print("SocialRoomSimpleCtrl:RefreshMatchProgress str = ", str)
  self.view:UpdateMatchProgress(current, totoal, str)
end

function SocialRoomSimpleCtrl:RefreshMatchStatus(bMatching)
  if not tolua.isnull(self.view.root) then
    self.view.widgets.comp_match:setVisible(bMatching)
  end
end
