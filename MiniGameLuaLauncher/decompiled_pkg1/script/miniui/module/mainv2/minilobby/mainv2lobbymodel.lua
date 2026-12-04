local MainV2LobbyModel = Class("MainV2LobbyModel")

local function _DebugV2LobbyLog(...)
  DebugV2LobbyLog("MainV2LobbyModel", ...)
end

function MainV2LobbyModel:init(_params)
  self.lastFCM_Token = nil
  self.define = {
    MainUITransformStatus = {
      Normal = 1,
      Leaving = 2,
      Empty = 3,
      Enter = 4
    }
  }
  self.curLobbyConstants = _params.constants
  self.cacheSkinInfo = nil
end

function MainV2LobbyModel:setCustomHeadIconPath(path)
  self.headIconPath = path
end

function MainV2LobbyModel:getCustomHeadIconPath()
  return self.headIconPath
end

function MainV2LobbyModel:updateSkin()
end

function MainV2LobbyModel:getMainBtns()
  return self.curLobbyConstants.MainModuleBtns
end

function MainV2LobbyModel:getSubModule1Btns()
  return self.curLobbyConstants.SubModuleBtns
end

function MainV2LobbyModel:getSubModuleDict()
  return self.curLobbyConstants.SubModuleDict
end

function MainV2LobbyModel:getSubModuleDictActivityInfo()
  return self.curLobbyConstants.ActivityInfo
end

function MainV2LobbyModel:getLobbyUIMapper()
  return self.curLobbyConstants.EUIAttrMapper
end

function MainV2LobbyModel:ReqPlayerProfile(uin, callback)
  t_exhibition:GetPlayerProfileByUin(uin, function(ret)
    local roleInfo = self:onGetPlayerInfo(ret)
    if callback then
      callback(roleInfo)
    end
  end)
end

function MainV2LobbyModel:onGetPlayerInfo(ret)
  DebugV2LobbyLog("\231\148\168\230\136\183\228\191\161\230\129\175\232\191\148\229\155\158[OnGetPlayerInfo]ret=", ret)
  if ret and ret and ret.ret == 0 then
    local t_exhibition = _G.t_exhibition
    t_exhibition.uin = ret.profile.uin
    t_exhibition.setRetToPool(ret)
    if ret.profile then
      return ret.profile
    end
  end
  return nil
end

function MainV2LobbyModel:reqFistTimeEnterCfg()
  g_DelayedTaskMgr:PushTask(WWW_get_cf_info, "WWW_get_cf_info", g_DelayedTaskMgr.highTaskPriority)
  g_DelayedTaskMgr:PushTask(function()
    statisticsGameEventNew(730, get_game_lang(), SkinConfigCtrl.getCurUseSkinId() - 1)
  end, "statisticsGameEventNew 730")
  g_DelayedTaskMgr:PushTask(function()
    ns_hotfix.clearErrorProtectCountPatch()
  end, "clearErrorProtectCountPatch")
  g_DelayedTaskMgr:PushTask(GetPCSystemInfo, "GetPCSystemInfo")
  g_DelayedTaskMgr:PushTask(OfflineDataUploadOnMinilobby, "OfflineDataUploadOnMinilobby")
  g_DelayedTaskMgr:PushTask(CheckForAntiPlugin, "CheckForAntiPlugin")
  g_DelayedTaskMgr:PushTask(OverseasReportIpAndCountryInit, "OverseasReportIpAndCountryInit")
  g_DelayedTaskMgr:PushTask(InitServerUrls, "InitServerUrls", g_DelayedTaskMgr.highTaskPriority)
  g_DelayedTaskMgr:PushTask(ReportWaterInfoAfterLogin, "ReportWaterInfoAfterLogin", g_DelayedTaskMgr.lowTaskPriority)
  g_DelayedTaskMgr:PushTask(MapServiceInit, "MapServiceInit")
  g_DelayedTaskMgr:PushTask(WWW_get_self_profile, "WWW_get_self_profile")
  g_DelayedTaskMgr:PushTask(function()
    GetInst("UserTaskInterface"):UserTaskReFresh()
  end, "UserTaskReFresh")
  if CheckActivityTriggerConfigEventContent(1002) then
    g_DelayedTaskMgr:PushTask(ActivityTriggerOnLineTimeReport, "ActivityTriggerOnLineTimeReport")
  end
  g_DelayedTaskMgr:PushTask(DoSomethingForAndroidOnFirstShow, "DoSomethingForAndroidOnFirstShow")
  g_DelayedTaskMgr:PushTask(function()
    CheckMissChargeOrder()
  end, "CheckMissChargeOrder")
  g_DelayedTaskMgr:PushTask(function()
    GetInst("UIEditorModelManager"):initData()
  end)
  g_DelayedTaskMgr:PushTask(FriendServiceRefreshOnLogin, "FriendServiceRefreshOnLogin", g_DelayedTaskMgr.lowTaskPriority)
  g_DelayedTaskMgr:PushTask(function()
    GetInst("TeamupService"):DecodeTeamInviteInfo()
    CSCollectRoom:GetCollectRoomIdList(true)
    if RunTeamupFun then
      RunTeamupFun()
    end
  end, "DecodeTeamInviteInfo")
  if GetInst("UploadMapMgr") then
    GetInst("UploadMapMgr"):LoadData()
  end
  self:reqNotFirstTimeEnterCfg()
end

function MainV2LobbyModel:reqNotFirstTimeEnterCfg()
  check_global_timed_event()
  UpdateForCombackSysConfig()
  Global_NovicePailian_ABTest()
end

function MainV2LobbyModel:onMiniLobbyTopGiftShow()
end

function MainV2LobbyModel:onMiniPointBtnShow()
end

function MainV2LobbyModel:getUIAttribute(uiType)
  return self.curLobbyConstants.EUIAttrMapper[uiType]
end

function MainV2LobbyModel:hasComponent(uiType)
  return self.curLobbyConstants.DynamicComponent[uiType] or false
end
