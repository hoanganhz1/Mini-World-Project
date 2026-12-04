local LocalGeneralTaskType = {
  [_G.GeneralTaskType_Kill] = {
    oversea = UserTaskReportType.UserTaskReportType_KILLMOB,
    inland = "ondie"
  },
  [_G.GeneralTaskType_Teamd] = {
    oversea = UserTaskReportType.UserTaskReportType_TAMED,
    inland = "tamedmob"
  },
  [_G.GeneralTaskType_TamedVillage] = {
    oversea = nil,
    inland = "tamedvillage"
  },
  [_G.GeneralTaskType_Feed] = {oversea = nil, inland = "feed"},
  [_G.GeneralTaskType_Craft] = {
    oversea = UserTaskReportType.UserTaskReportType_CRAFT,
    inland = "Craft"
  },
  [_G.GeneralTaskType_Get] = {
    oversea = UserTaskReportType.UserTaskReportType_ITEMGET,
    inland = "pickupitem"
  },
  [_G.GeneralTaskType_Deal] = {
    oversea = UserTaskReportType.UserTaskReportType_DEAL,
    inland = "trade_business"
  },
  [_G.GeneralTaskType_Dialog] = {
    oversea = UserTaskReportType.UserTaskReportType_DIALOG,
    inland = nil
  },
  [_G.GeneralTaskType_DriftBottle] = {
    oversea = UserTaskReportType.UserTaskReportType_DriftBottle,
    inland = "ocean_drift_bottle"
  },
  [_G.GeneralTaskType_FishingItem] = {
    oversea = UserTaskReportType.UserTaskReportType_Angle,
    inland = "fishingitem"
  },
  [_G.GeneralTaskType_OpenChest] = {
    oversea = UserTaskReportType.UserTaskReportType_CHESTANDJAR,
    inland = "ocean_open_treasure"
  },
  [_G.GeneralTaskType_LayEgg] = {oversea = nil, inland = "horseegg"},
  [_G.GeneralTaskType_ChangeStart] = {oversea = nil, inland = "starchange"},
  [_G.GeneralTaskType_EatFood] = {oversea = nil, inland = "eatfood"},
  [_G.GeneralTaskType_Fall] = {oversea = nil, inland = "fall"}
}

local function ReportToInland(player, uin, type, id1, id2, id3)
  if not LocalGeneralTaskType[type] or not LocalGeneralTaskType[type].inland then
    return
  end
  local _type = LocalGeneralTaskType[type].inland
  local _val = id1
  local _extendData = id2 .. ""
  WorldMgr:syncBattlePassEventToClient(player, _type, _val, _extendData)
end

local function ReportToOversea(player, uin, type, id1, id2, id3)
  if not LocalGeneralTaskType[type] or not LocalGeneralTaskType[type].oversea then
    return
  end
  userTaskReportedGlobal(uin, LocalGeneralTaskType[type].oversea, id1, id2, id3)
end

function GeneralTaskReported(player, uin, type, id1, id2, id3)
  if id3 == 0 and NewBattlePassEventOnTrigger then
    NewBattlePassEventOnTrigger(LocalGeneralTaskType[type].inland, id1, id2)
  end
  ReportToOversea(player, uin, type, id1, id2, id3)
end
