local BattleFrameCtrl = Class("BattleFrameCtrl", ClassList.UIBaseCtrl)

function BattleFrameCtrl:Create(param)
  return ClassList.BattleFrameCtrl.new(param)
end

function BattleFrameCtrl:Init(param)
  self.customGameStageCB = SubscribeGameEvent(nil, GameEventType.CustomGameStage, function(context)
    NewEventBridgeOldEvent(GameEventType.CustomGameStage, context)
    local ge = GameEventQue:getCurEvent()
    local stage = ge.body.cgstage.stage
    local gametime = ge.body.cgstage.gametime
    if stage == 4 and gametime == 0 then
      if GetInst("MiniUIManager"):IsShown("BattleFrameAutoGen") then
        GetInst("MiniUIManager"):CloseUI("BattleFrameAutoGen")
      end
    elseif GetInst("MiniUIManager"):IsShown("BattleFrameAutoGen") then
      local ctrl = GetInst("MiniUIManager"):GetCtrl("BattleFrame")
      if ctrl then
        ctrl:UpdateBattleInfo(stage, gametime)
      end
    end
  end)
end

function BattleFrameCtrl:Start()
  self.players = {}
end

function BattleFrameCtrl:Refresh()
  self.view:InitView()
  MiniLog(">>>> @todo", ClientCurGame)
  if ClientCurGame then
    local stage = ClientCurGame:getGameStage()
    if stage ~= 4 and not IsCustomGameEnd then
      self:UpdateBattleInfo(stage, gametime)
    end
  end
end

function BattleFrameCtrl:Reset()
  if self.customGameStageCB then
    UnsubscribeGameEvent(nil, GameEventType.CustomGameStage, self.customGameStageCB)
    self.customGameStageCB = nil
  end
end

function BattleFrameCtrl:FGUIHandleEvent(eventName)
end

function BattleFrameCtrl:OnCloseClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("BattleFrameAutoGen")
end

function BattleFrameCtrl:UpdateBattleInfo(stage, gametime)
  if not ClientCurGame or not ClientCurGame.getNumPlayerBriefInfo then
    return
  end
  self.players = {}
  local num = ClientCurGame:getNumPlayerBriefInfo()
  local myBriefInfo = ClientCurGame:getPlayerBriefInfo(-1)
  if myBriefInfo ~= nil and myBriefInfo.teamid ~= 999 then
    table.insert(self.players, myBriefInfo)
  end
  for i = 1, num do
    local briefInfo = ClientCurGame:getPlayerBriefInfo(i - 1)
    if briefInfo ~= nil and briefInfo.teamid ~= 999 then
      table.insert(self.players, briefInfo)
    end
  end
  if #self.players > 1 then
    table.sort(self.players, function(a, b)
      return a.teamid > b.teamid
    end)
  end
  self.view:SetNumItems(#self.players)
  if (stage == 4 or IsCustomGameEnd) and myBriefInfo.teamid ~= 999 then
    if gametime == 0 then
      local teamNum = ClientCurGame:getNumTeam()
      local result = myBriefInfo.cgamevar[1]
      if result == 0 then
      elseif result == 1 then
        self.view:setTitle(GetS(270), {
          r = 239,
          g = 93,
          b = 93
        })
      elseif result == 2 then
        self.view:setTitle(GetS(271), {
          r = 239,
          g = 93,
          b = 93
        })
      elseif result == 3 then
        self.view:setTitle(GetS(272), {
          r = 255,
          g = 255,
          b = 255
        })
      end
    end
  else
    self.view:setTitle(GetS(208), {
      r = 77,
      g = 112,
      b = 117
    })
  end
  GetInst("BattleEndFriendListGData"):CacheGamePlayMates()
end

local t_TeamInfo = {
  {
    name = 748,
    r = 255,
    g = 249,
    b = 235
  },
  {
    name = 713,
    r = 255,
    g = 87,
    b = 69
  },
  {
    name = 714,
    r = 69,
    g = 139,
    b = 225
  },
  {
    name = 715,
    r = 37,
    g = 198,
    b = 105
  },
  {
    name = 717,
    r = 255,
    g = 210,
    b = 0
  },
  {
    name = 718,
    r = 255,
    g = 128,
    b = 64
  },
  {
    name = 716,
    r = 163,
    g = 73,
    b = 164
  }
}

function BattleFrameCtrl:OnItemRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GComponent")
  item:setCustomData(idx)
  if not self.players or idx >= #self.players then
    return
  end
  if not ClientCurGame or not ClientCurGame.getNumPlayerBriefInfo then
    return
  end
  local playerInfo = self.players[idx + 1]
  local my = item:getChild("my")
  local head = item:getChild("head")
  local name = item:getChild("name")
  local team = item:getChild("team")
  local score = item:getChild("score")
  local i = idx + 1
  if head and head.skinid ~= self.players[i].skinid then
    HeadCtrl:SetPlayerHeadIcoByUin(head, self.players[i].uin, self.players[i].model, self.players[i].skinid)
    head.skinid = self.players[i].skinid
  end
  if head.headClickHandle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(head, head.headClickHandle)
    head.headClickHandle = nil
  end
  head.headClickHandle = GetInst("MiniUIEventDispatcher"):addEventListener(head, UIEventType_Click, function(obj, context)
    local idx = item:getCustomData()
    if not idx or type(idx) ~= "number" then
      return
    end
    if not self.players or idx >= #self.players then
      return
    end
    local uin = self.players[idx + 1].uin
    local userinfo = GetRoomUserInfo(uin)
    if next(userinfo) then
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/common",
        "miniui/miniworld/userInfoInteract"
      })
      GetInst("MiniUIManager"):OpenUI("main_userinfocard", "miniui/miniworld/userInfoInteract", "main_userinfocardAutoGen", userinfo)
    end
    standReportEvent("1003", "SCORE_BOARD", "Profile", "click")
  end)
  local teamId = self.players[i].teamid + 1
  local color = {
    r = t_TeamInfo[teamId].r,
    g = t_TeamInfo[teamId].g,
    b = t_TeamInfo[teamId].b
  }
  local text = GetNewFriendNote and GetNewFriendNote(self.players[i].uin, self.players[i].nickname, true) or self.players[i].nickname
  if text and type(text) == "string" then
    name:setText(text)
  else
    name:setText(self.players[i].nickname)
  end
  name:setColor(color)
  if self.players[i].uin == AccountManager:getUin() then
    my:setAlpha(0.5)
  else
    my:setAlpha(1)
  end
  local str = G_VipNamePreFixEntrency(name, self.players[i].uin, self.players[i].nickname, color, 1 < teamId)
  if WorldMgr then
    local baseSetterMgr = WorldMgr:getBaseSettingManager()
    if baseSetterMgr and baseSetterMgr:getTeamName(self.players[i].teamid) ~= "" then
      local oldText = baseSetterMgr:getTeamName(self.players[i].teamid)
      oldText = GetEditorLangShowText(oldText, LangEnum.MapRuleTeamNamePrefix .. teamId)
      team:setText(oldText)
    else
      team:setText(GetS(t_TeamInfo[teamId].name))
    end
    team:setColor({
      r = t_TeamInfo[teamId].r,
      g = t_TeamInfo[teamId].g,
      b = t_TeamInfo[teamId].b
    })
  end
  if GetClientInfo():GetClientVersion() < 5888 then
    score:setText(self.players[i].cgamevar[0])
  else
    score:setText(LuaInterface:band(self.players[i].cgamevar[0], 16777215))
  end
  score:setColor({
    r = t_TeamInfo[teamId].r,
    g = t_TeamInfo[teamId].g,
    b = t_TeamInfo[teamId].b
  })
end
