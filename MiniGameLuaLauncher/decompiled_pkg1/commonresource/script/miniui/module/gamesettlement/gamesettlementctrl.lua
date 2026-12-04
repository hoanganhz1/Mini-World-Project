local GameSettlementCtrl = Class("GameSettlementCtrl", ClassList.UIBaseCtrl)

local function handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function GameSettlementCtrl:Create(param)
  return ClassList.GameSettlementCtrl.new(param)
end

function GameSettlementCtrl:Init(param)
  self.super:Init(param)
  self.define = self.define or {}
  self.define.TEAM_DESC = {
    {
      strID = 748,
      lbl_color = {
        r = 255,
        g = 255,
        b = 255
      },
      boder_color = {
        r = 49,
        g = 49,
        b = 49
      }
    },
    {
      strID = 713,
      lbl_color = {
        r = 255,
        g = 139,
        b = 124
      },
      boder_color = {
        r = 151,
        g = 14,
        b = 0
      }
    },
    {
      strID = 714,
      lbl_color = {
        r = 38,
        g = 186,
        b = 255
      },
      boder_color = {
        r = 8,
        g = 72,
        b = 140
      }
    },
    {
      strID = 715,
      lbl_color = {
        r = 50,
        g = 214,
        b = 81
      },
      boder_color = {
        r = 20,
        g = 73,
        b = 8
      }
    },
    {
      strID = 717,
      lbl_color = {
        r = 255,
        g = 210,
        b = 0
      },
      boder_color = {
        r = 102,
        g = 55,
        b = 4
      }
    },
    {
      strID = 718,
      lbl_color = {
        r = 255,
        g = 165,
        b = 22
      },
      boder_color = {
        r = 102,
        g = 55,
        b = 4
      }
    },
    {
      strID = 716,
      lbl_color = {
        r = 233,
        g = 146,
        b = 255
      },
      boder_color = {
        r = 95,
        g = 13,
        b = 115
      }
    }
  }
  self.define.EVENT = {
    ADD_FRIEND = "ADD_FRIEND",
    ON_RECEIVE_INVITE = "MAIN_SETTLEMENT_EVENT_BEINVITE",
    MAIN_SETTLE_SHOW_REOPEN = "MAIN_SETTLE_SHOW_REOPEN",
    MAIN_SETTLE_GIVE_A_LIKE = "MAIN_SETTLE_GIVE_A_LIKE",
    MAIN_SETTLE_UPDATE_ACHIVEMENT = "MAIN_SETTLE_UPDATE_ACHIVEMENT",
    GAME_SETTLEMENT_GIVE_A_LIKE = "GAME_SETTLEMENT_GIVE_A_LIKE"
  }
  self.define.MAX_SHOW_PLAYER_NUM = 6
  self.BattleEndAutoGoToMainMenuTime = 0
  self.define.AD_CONFIG = {
    posId = 61,
    width = 416,
    height = 120,
    margin_left = 22,
    margin_top = 22
  }
  self.define.PLAYER_POS = {
    {
      x = 270,
      y = -95,
      z = 815
    },
    {
      x = 50,
      y = -85,
      z = 830
    },
    {
      x = 170,
      y = 40,
      z = 825
    },
    {
      x = 400,
      y = 35,
      z = 810
    },
    {
      x = 500,
      y = -110,
      z = 800
    },
    {
      x = -50,
      y = 45,
      z = 840
    }
  }
  self.define.LIST_HEIGHT = {HAS_AD = 481, NO_AD = 619}
  self.define.PLAYER_ANGLE = {
    25,
    15,
    20,
    30,
    30,
    15
  }
  self.define.MAX_SHOW_PLAYER_NUM = 6
  self.define.TICK_INTERVAL = 0.016666666666666666
  self.define.NAME_BG_RES = {
    "ui://activity_settlement/c_img/board_id_white",
    "ui://activity_settlement/c_img/board_id_red",
    "ui://activity_settlement/c_img/board_id_blue",
    "ui://activity_settlement/c_img/board_id_green",
    "ui://activity_settlement/c_img/board_id_yellow",
    "ui://activity_settlement/c_img/board_id_orange",
    "ui://activity_settlement/c_img/board_id_purple"
  }
  self.define.fast_run_flag = false
end

function GameSettlementCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self._eventHandlers = {}
end

function GameSettlementCtrl:Refresh()
  self.super:Refresh()
  self.model:Refresh()
  self.view:Refresh()
  self:AddEventSubscribe(self.define.EVENT.ADD_FRIEND, handler(self, self.OnAddFriend))
  self:AddEventSubscribe(self.define.EVENT.ON_RECEIVE_INVITE, handler(self, self.OnReceiveInvite))
  self:AddEventSubscribe(self.define.EVENT.MAIN_SETTLE_SHOW_REOPEN, handler(self, self.CheckCanAutoReOpen))
  self:AddEventSubscribe(self.define.EVENT.GAME_SETTLEMENT_GIVE_A_LIKE, handler(self, self.OnReceiveGiveALike))
  self:AddEventSubscribe(self.define.EVENT.MAIN_SETTLE_UPDATE_ACHIVEMENT, handler(self, self.OnUpdateArchievement))
  standReportEvent("415", "GAME_END", "MemberSettlementList", "view")
  self.view:RefreshPlayerMateCount(#GetInst("GameSettlementGData"):GetPlaymateInfo())
  self.schedulerHandler = GetInst("MiniUIScheduler"):regGloabel(handler(self, self.OnUpdate), self.define.TICK_INTERVAL, 9999, nil, false)
  if self.define.fast_run_flag then
  else
    GetInst("GameSettlementGData"):ReqUseAchieveByUinlist()
  end
end

function GameSettlementCtrl:Reset()
  self.super:Reset()
  if self.schedulerHandler then
    GetInst("MiniUIScheduler"):unreg(self.schedulerHandler)
    self.schedulerHandler = nil
  end
  for k, v in pairs(self._eventHandlers) do
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, v.name, v.handler)
  end
  self._eventHandlers = {}
  self.view:Reset()
  self.model:Reset()
end

function GameSettlementCtrl:AddEventSubscribe(eventName, callfunc)
  SandboxLua.eventDispatcher:CreateEvent(nil, eventName)
  local handler = SandboxLua.eventDispatcher:SubscribeEvent(nil, eventName, callfunc)
  table.insert(self._eventHandlers, {name = eventName, handler = handler})
end

function GameSettlementCtrl:RegEvent()
  self.initlikeStateCall = SandboxLua.eventDispatcher:SubscribeEvent(nil, self.define.EVENT.INIT_LIKESTATE, function(context)
    local paramData = context:GetParamData()
    if paramData and paramData.like ~= nil and paramData.dislike ~= nil then
      self:InitArchiveInfoLikeBtnIconState(paramData.like, paramData.dislike)
    end
  end)
  self.addLikeCall = SandboxLua.eventDispatcher:SubscribeEvent(nil, self.define.EVENT.ADD_LIKE, function(context)
    local paramData = context:GetParamData()
    self:AddLikeMap(paramData.like_count, paramData.dislike_count)
  end)
  self.cancelLikeCall = SandboxLua.eventDispatcher:SubscribeEvent(nil, self.define.EVENT.CANCEL_LIKE, function(context)
    local paramData = context:GetParamData()
    self:CancelLikeMap(paramData.like_count, paramData.dislike_count)
  end)
  self.addDislikeCall = SandboxLua.eventDispatcher:SubscribeEvent(nil, self.define.EVENT.ADD_DISLIKE, function(context)
    local paramData = context:GetParamData()
    self:AddDislikeMap(paramData.like_count, paramData.dislike_count)
  end)
  self.cancelDislikeCall = SandboxLua.eventDispatcher:SubscribeEvent(nil, self.define.EVENT.CANCEL_DISLIKE, function(context)
    local paramData = context:GetParamData()
    self:CancelDislikeMap(paramData.like_count, paramData.dislike_count)
  end)
  self.updateRewardCall = SandboxLua.eventDispatcher:SubscribeEvent(nil, self.define.EVENT.UPDATE_REWARD, function(context)
    self:UpdateWorksArchiveInfoReward()
  end)
  self.updateshareCall = SandboxLua.eventDispatcher:SubscribeEvent(nil, self.define.EVENT.UPDATE_SHARECOUNT, function(context)
    local paramData = context:GetParamData()
    self:UpdataShareCountMap(paramData.share_count)
  end)
  self.updateCollectCall = SandboxLua.eventDispatcher:SubscribeEvent(nil, self.define.EVENT.UPDATE_COLLECT, function(context)
    local paramData = context:GetParamData()
    self:UpdateArchiveInfoCollectBtnState(paramData.isCollect, paramData.count)
  end)
end

function GameSettlementCtrl:RemoveEvent()
  if self.initlikeStateCall then
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, self.define.EVENT.INIT_LIKESTATE, self.initlikeStateCall)
  end
  if self.addLikeCall then
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, self.define.EVENT.ADD_LIKE, self.addLikeCall)
  end
  if self.cancelLikeCall then
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, self.define.EVENT.CANCEL_LIKE, self.cancelLikeCall)
  end
  if self.addDislikeCall then
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, self.define.EVENT.ADD_DISLIKE, self.addDislikeCall)
  end
  if self.cancelDislikeCall then
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, self.define.EVENT.CANCEL_DISLIKE, self.cancelDislikeCall)
  end
  if self.updateRewardCall then
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, self.define.EVENT.UPDATE_REWARD, self.updateRewardCall)
  end
  if self.updateshareCall then
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, self.define.EVENT.UPDATE_SHARECOUNT, self.updateshareCall)
  end
  if self.updateCollectCall then
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, self.define.EVENT.UPDATE_COLLECT, self.updateCollectCall)
  end
end

function GameSettlementCtrl:FGUIHandleEvent(eventName)
end

function GameSettlementCtrl:Btn_joinClick(obj, context)
  OnInviteJoinRoom("left")
  MiniUI_GameSettlement.CloseUI()
end

function GameSettlementCtrl:Btn_observeClick(obj, context)
  BattleEndFrameSpectatorModeBtn_OnClick()
  MiniUI_GameSettlement.CloseUI()
end

function GameSettlementCtrl:Btn_againClick(obj, context)
  BattleFrameReopen_OnClick()
end

function GameSettlementCtrl:Btn_shareClick(obj, context)
  BattleEndFrameShareBtn_OnClick()
end

function GameSettlementCtrl:Btn_closeClick(obj, context)
  if self.define.fast_run_flag then
    MiniUI_GameSettlement.CloseUI()
  else
    BattleEndFrameCloseBtn_OnClick()
  end
end

function GameSettlementCtrl:List_rankingClickItem(obj, context)
end

function GameSettlementCtrl:List_rankingItemRenderer(comp, idx, obj)
  if not obj or tolua.isnull(obj) then
    return
  end
  idx = idx + 1
  local briefInfo = GetInst("GameSettlementGData"):GetBriefInfoEx(idx)
  self.view:RankListItemRenderer(comp, idx, obj, briefInfo)
end

function GameSettlementCtrl:OnAddFriend(context)
  local param = context:GetParamData()
  local uin = param.uin
  if not isShouQPlatform() and GetFriendDataByUin(uin) ~= nil then
    ShowGameTips(GetS(38), 3)
    return
  end
  if #friendservice.myfriends >= MaxFriends then
    ShowGameTips(GetS(39), 3)
    return
  end
  if isShouQPlatform() then
    local fridData = GetFriendDataByUin(uin)
    if fridData and fridData.relation and fridData.relation.is_qq then
      ReqAddQQFriend(uin)
    else
      AddUinAsFriend(uin)
    end
  else
    AddUinAsFriend(uin)
  end
end

function GameSettlementCtrl:OnUpdate()
  self.view:OnUpdate()
end

function GameSettlementCtrl:SetSpectatorModeBtnDisplay(bView)
  self.view:SetSpectatorModeBtnVisible(bView)
end

function GameSettlementCtrl:OnReceiveInvite()
  if not MiniUI_GameSettlement.IsShown() then
    return
  end
  if not IsCurRoomOwner() then
    self.view:SetJoinBtnVisible(true)
  end
  self.view:SetSpectatorModeBtnVisible(false)
end

function GameSettlementCtrl:CheckCanAutoReOpen()
  self.view:CheckCanShowReopen()
end

function GameSettlementCtrl:OnReceiveGiveALike()
  if not MiniUI_GameSettlement.IsShown() then
    return
  end
  local likeDatas = GetInst("GameSettlementGData"):GetLikeDatas()
  self.view:UpdateBubbleContent(likeDatas)
end

function GameSettlementCtrl:OnUpdateArchievement()
  local achieveDatas = GetInst("GameSettlementGData"):GetAllAchiveDatas()
  self.view:UpdatePlayerAchievement(achieveDatas)
end

_G.MiniUI_GameSettlement = {
  ShowUI = function()
    if isAbroadEvn() or not GetInst("MatchTeamupService"):CheckAbleShowBattleReport() then
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/common",
        "miniui/miniworld/ExitGameMenu",
        "miniui/miniworld/common_comp",
        "miniui/miniworld/c_exitgamemenu"
      })
      GetInst("MiniUIManager"):OpenUI("GameSettlement", "miniui/miniworld/activity_settlement", "GameSettlementAutoGen", {
        fullScreen = {Type = "IgnoreEdge"}
      })
    else
      if GetInst("MiniUIManager"):IsShown("BattleEndShadeFrameAutoGen") then
        GetInst("MiniUIManager"):CloseUI("BattleEndShadeFrameAutoGen")
      end
      GetInst("BattleReportDataSys"):SysBattleReportData()
    end
  end,
  CloseUI = function(isClean)
    if GetInst("MiniUIManager"):IsShown("GameSettlement") then
      GetInst("MiniUIManager"):CloseUI("GameSettlementAutoGen", isClean or true)
    end
  end,
  IsShown = function()
    if GetInst("MiniUIManager"):IsShown("GameSettlement") or GetInst("MiniUIManager"):IsShown("BattleReport") then
      return true
    end
    return false
  end
}
