local ActLocalCfg = Class("ActLocalCfg")
local instance

function ActLocalCfg:GetInst()
  if instance == nil then
    instance = ClassList.ActLocalCfg.instance()
  end
  return instance
end

function ActLocalCfg:Init()
  self.actLocalCfgs = {
    [5] = {
      mgrName = "RealNameActMgr",
      reportId = "RealNameAuthentication",
      jumpId = nil
    },
    [6] = {
      mgrName = "HomelandFruitActMgr",
      reportId = "MyHomeLandFruit",
      jumpId = nil
    },
    [9] = {
      mgrName = "FirstRechargeActMgr",
      reportId = "ExclusiveReward",
      jumpId = nil
    },
    [11] = {
      mgrName = "WebActMgr",
      reportId = "H5activity11",
      jumpId = nil
    },
    [12] = {
      mgrName = "WebActMgr",
      reportId = "H5activity12",
      jumpId = nil
    },
    [13] = {
      mgrName = "WebActMgr",
      reportId = "H5activity13",
      jumpId = nil
    },
    [14] = {
      mgrName = "WebActMgr",
      reportId = "H5activity14",
      jumpId = nil
    },
    [15] = {
      mgrName = "WebActMgr",
      reportId = "H5activity15",
      jumpId = nil
    },
    [17] = {
      mgrName = "TriggerGiftActMgr",
      reportId = "Surprise",
      jumpId = nil
    },
    [29] = {
      mgrName = nil,
      reportId = "VipEntry",
      jumpId = nil
    },
    [36] = {
      mgrName = nil,
      reportId = "NeverLand",
      jumpId = 80
    },
    [37] = {
      mgrName = "main_pifushoumaiManager",
      reportId = "SkinSaleActivity",
      jumpId = 1006
    },
    [38] = {
      mgrName = nil,
      reportId = "AutumnFestival",
      jumpId = 81
    },
    [39] = {
      mgrName = nil,
      reportId = "NoRewardActivityButton",
      jumpId = 60
    },
    [40] = {
      mgrName = nil,
      reportId = "CumChargeActivity",
      jumpId = 82
    },
    [41] = {
      mgrName = nil,
      reportId = "DreamCity",
      jumpId = 61
    },
    [42] = {
      mgrName = nil,
      reportId = "MapExclusiveActivity",
      jumpId = nil
    },
    [43] = {
      mgrName = nil,
      reportId = "MiniAutoWorld",
      jumpId = 62
    },
    [45] = {
      mgrName = nil,
      reportId = "LimitedTimeDiscount",
      jumpId = 85
    },
    [46] = {
      mgrName = nil,
      reportId = "MapCarnival2023",
      jumpId = nil
    },
    [47] = {
      mgrName = nil,
      reportId = "TheOceanOfSecret",
      jumpId = 87
    },
    [48] = {
      mgrName = nil,
      reportId = "ChaseLightPlan",
      jumpId = 1020
    },
    [49] = {
      mgrName = nil,
      reportId = "CumConsumeActivity",
      jumpId = 88
    },
    [50] = {
      mgrName = nil,
      reportId = "SeventhAnniversary",
      jumpId = 89
    },
    [51] = {
      mgrName = nil,
      reportId = "BusinessLabour2023",
      jumpId = 1030
    },
    [52] = {
      mgrName = nil,
      reportId = "TransformerMini",
      jumpId = 90
    },
    [53] = {
      mgrName = nil,
      reportId = "IceSheetProtection",
      jumpId = 68
    },
    [54] = {
      mgrName = nil,
      reportId = "BusinessAnniversary",
      jumpId = 1027
    },
    [55] = {
      mgrName = nil,
      reportId = nil,
      jumpId = 1028
    },
    [57] = {
      mgrName = nil,
      reportId = "DragonBoat2023",
      jumpId = 75
    },
    [58] = {
      mgrName = nil,
      reportId = "BpCompetition",
      jumpId = 86
    },
    [59] = {
      mgrName = "DinosCrisisInterface",
      reportId = "DinosaurCrisis",
      jumpId = 74
    },
    [66] = {
      mgrName = "IceFieldHomePageInterface",
      reportId = "VoidNight",
      jumpId = 73
    },
    [60] = {
      mgrName = "SanrioThemeInterface",
      reportId = "SanrioActivity2023",
      jumpId = 1031
    },
    [61] = {
      mgrName = nil,
      reportId = "MiniGameEntry1",
      jumpId = nil
    },
    [62] = {
      mgrName = nil,
      reportId = "MiniGameEntry2",
      jumpId = nil
    },
    [63] = {
      mgrName = nil,
      reportId = "MiniGameEntry3",
      jumpId = nil
    },
    [64] = {
      mgrName = nil,
      reportId = "MiniGameEntry4",
      jumpId = nil
    },
    [65] = {
      mgrName = nil,
      reportId = "MiniGameEntry5",
      jumpId = nil
    },
    [67] = {
      mgrName = nil,
      reportId = "ZhiFuBao",
      jumpId = 485
    },
    [68] = {
      mgrName = nil,
      reportId = "MiniSchool",
      jumpId = 1035
    },
    [69] = {
      mgrName = nil,
      reportId = "QixiActivity",
      jumpId = 1036
    },
    [71] = {
      mgrName = "ActTemplateInterface",
      reportId = "DragonRiders",
      jumpId = 71
    },
    [72] = {
      mgrName = "NewVersionForesightInterface",
      reportId = "VersionDisclosure",
      jumpId = 47
    },
    [73] = {
      mgrName = nil,
      reportId = "ActivityFrameLuckSquare",
      jumpId = 65
    },
    [74] = {
      mgrName = nil,
      reportId = "MiniTownActivity",
      jumpId = 1040
    },
    [75] = {
      mgrName = nil,
      reportId = "PleasantGoatActivity",
      jumpId = 1038
    },
    [76] = {
      mgrName = nil,
      reportId = "BusinessLotteryActivity",
      jumpId = 1038
    },
    [1001] = {
      mgrName = "NoviceSendGiftActMgr",
      reportId = nil,
      jumpId = nil
    },
    [1002] = {
      mgrName = "UserComebackActMgr",
      reportId = nil,
      jumpId = nil
    },
    [1003] = {
      mgrName = "AnimatedUserActMgr",
      reportId = nil,
      jumpId = nil
    },
    [1004] = {
      mgrName = "NoviceTaskActMgr",
      reportId = nil,
      jumpId = nil
    },
    [1034] = {
      mgrName = nil,
      reportId = "EventEntranceMinidou",
      jumpId = 1034
    }
  }
end

function ActLocalCfg:GetActLocalCfg()
  return self.actLocalCfgs
end
