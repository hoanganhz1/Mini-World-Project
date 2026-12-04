local ActivityUIRequire = Class("ActivityUIRequire")

function ActivityUIRequire:Init()
end

function ActivityUIRequire:GetStartUpRequires()
  return nil
end

function ActivityUIRequire:GetStartLoadingRequires()
  local list = {
    "miniui/module/countryTreasure/countryTreasure/countryTreasureDataMgr.lua",
    "miniui/module/countryTreasure/countryTreasure/countryTreasureService.lua",
    "miniui/module/WeekendPackage/WeekendGift/WeekendGiftDataMgr.lua",
    "miniui/module/WeekendPackage/WeekendGift/WeekendGiftService.lua",
    "miniui/module/MiNiMusicFestival/MiNiMusicFestivalDataMgr.lua",
    "miniui/module/MiNiMusicFestival/MiNiMusicFestivalService.lua",
    "miniui/module/weekendpackagev2/WeekendPackagev2DataManager.lua",
    "miniui/module/signin/activity_home_pat/activity_home_patService.lua",
    "miniui/module/signin/activity_home_pat/activity_home_patDataMgr.lua",
    "miniui/module/activityPvpCompetition/PvpCompetitionManager.lua",
    "miniui/module/ActivityTimeLimitRecharge/ActivityTimeLimitRechargeManager.lua",
    "miniui/module/ActivityTimeLimitRecharge/ActivityTimeLimitRechargeCommonModel.lua",
    "miniui/module/music_sharenum/MusicNumShareManager.lua",
    "miniui/module/buyActivityTicket/buyActivityTicketManger.lua",
    "miniui/module/selection/developer/developerService.lua",
    "miniui/module/selection/developer/developerDataMgr.lua",
    "miniui/module/party/MatchPartyInterface.lua",
    "miniui/module/Activity_miniWorker/MiniWorkerManger.lua",
    "miniui/module/Activity_miniWorker/MiniWorkerService.lua",
    "miniui/module/ActivityAdRevenue/AdRevenueInterface.lua",
    "miniui/module/newbiesocial/NewbieSocialDataMgr.lua",
    "miniui/module/VipAct/VipActDataManager.lua",
    "miniui/module/ActivityChineseNewYear/TangDynastyDataManager.lua",
    "miniui/module/ActivityChineseNewYear/TangDynastyInterface.lua",
    "miniui/module/ActivityChineseNewYear/TangDynastyService.lua",
    "miniui/module/ActivityChineseNewYear/YearmonsterGame.lua",
    "miniui/module/ActivityChineseNewYear/chinesenewyearMgr.lua",
    "miniui/module/ActivityChineseNewYear/ActivityMoneyGodManager.lua",
    "miniui/module/ActivityChineseNewYear/ActivityMoneyGodService.lua",
    "miniui/module/Act_51/MagicForgeActInterface.lua",
    "miniui/module/Act_51/MagicForgeActService.lua",
    "miniui/module/activityPvpCompetition/PvpCompetitionManager.lua",
    "miniui/manager/task_error_code.lua",
    "miniui/manager/convert_error_code.lua",
    "miniui/manager/task_service.lua",
    "miniui/manager/task_api.lua",
    "miniui/manager/convert_service.lua",
    "miniui/manager/GeneralTaskReport.lua",
    "miniui/module/activity_treasure/activity_treasure_service.lua",
    "miniui/module/activity_treasure/acitvity_treasure_manager.lua",
    "miniui/module/activity_whole_create/activity_whole_create_mgr.lua",
    "miniui/module/activity_whole_create/activity_whole_create_service.lua",
    "miniui/module/activity_whole_create/activity_local_cfg.lua",
    "miniui/module/activityRecharge/activityRechargeRewardMgr.lua",
    "miniui/module/activityCommonCompetition/CommonCompetitionManager.lua",
    "miniui/module/activityCommonCompetition/lottery/CompetitionLotteryMgr.lua",
    "miniui/module/activityCommonCompetition/lottery/CompetitionLotteryService.lua",
    "ui/mobile/mvc/NewBattlePass/NewBattlePassAdvert/NewBPAdvertMgr.lua",
    "ui/mobile/mvc/NewBattlePass/NewBattlePassAdvert/NewBattlePassAdvertService.lua"
  }
  return list
end

function ActivityUIRequire:GetEnterLobbyRequires()
  return nil
end

function ActivityUIRequire:GetMapLoadingRequires()
  return nil
end

function ActivityUIRequire:GetUIModuleRequires()
  local list = {
    countryTreasure = "miniui/module/countryTreasure/countryTreasure",
    WeekendGift = "miniui/module/WeekendPackage/WeekendGift",
    GameRule = "miniui/module/WeekendPackage/GameRule",
    GameRewardWithShare = "miniui/module/WeekendPackage/GameRewardWithShare",
    help_panel = "miniui/module/weekendpackagev2/help_panel",
    Time_limited_gift = "miniui/module/weekendpackagev2/Time_limited_gift",
    skin_try_on = "miniui/module/NewNoviceTask/skin_try_on",
    NewNoviceTaskLanding = "miniui/module/NewNoviceTask/NewNoviceTaskLanding",
    reward_about_expire = "miniui/module/NewNoviceTask/reward_about_expire",
    activity_home_help = "miniui/module/signin/acitivity_home_help",
    activity_home_pat = "miniui/module/signin/activity_home_pat",
    PvpCompetition = "miniui/module/activityPvpCompetition",
    CompetitionRank = "miniui/module/activityPvpCompetition/competitionRank",
    ActivityTimeLimitRecharge = "miniui/module/ActivityTimeLimitRecharge",
    TimeLimitFirstRecharge = "miniui/module/ActivityTimeLimitRecharge/TimeLimitFirstRecharge",
    TimeLimitAddUpRecharge = "miniui/module/ActivityTimeLimitRecharge/TimeLimitAddUpRecharge",
    TimeLimitAddUpConsume = "miniui/module/ActivityTimeLimitRecharge/TimeLimitAddUpConsume",
    MiNiMusicFestival = "miniui/module/MiNiMusicFestival",
    music_sharenum = "miniui/module/music_sharenum",
    xumengyuan_popups = "miniui/module/xumengyuan_popups",
    buyActivityTicket = "miniui/module/buyActivityTicket",
    activity_rules = "miniui/module/activity_rules",
    activity_revisit = "miniui/module/activity_revisit",
    activity_reward = "miniui/module/activity_reward",
    developer = "miniui/module/selection/developer",
    authorIntroduce = "miniui/module/selection/authorIntroduce",
    exchangeStore = "miniui/module/selection/exchangeStore",
    getTickets = "miniui/module/selection/getTickets",
    rankPage = "miniui/module/selection/rankPage",
    selectionRules = "miniui/module/selection/selectionRules",
    Communitystar = "miniui/module/selection/Communitystar",
    VideoCreation = "miniui/module/selection/VideoCreation",
    main_speed_dating = "miniui/module/party/main_speed_dating",
    main_speed_dating_loading = "miniui/module/party/main_speed_dating_loading",
    main_miniWorker = "miniui/module/Activity_miniWorker/main_miniWorker",
    main_miniWorker_rules = "miniui/module/Activity_miniWorker/main_miniWorker_rules",
    main_miniWorker_reward = "miniui/module/Activity_miniWorker/main_miniWorker_reward",
    main_miniWorker_loading = "miniui/module/Activity_miniWorker/main_miniWorker_loading",
    main_birthday_party_countdown = "miniui/module/main_birthday_party_countdown",
    Comp_upgrade = "miniui/module/Comp_upgrade",
    Comp_Popup = "miniui/module/newbiesocial/Comp_Popup",
    ComeBack = "miniui/module/ComeBack/ComeBack",
    Member_group = "miniui/module/VipAct/Member_group",
    Party_main = "miniui/module/VipAct/Party_main",
    Integral_task = "miniui/module/VipAct/Integral_task",
    newbie_reward_v13 = "miniui/module/newbie_guide/newbie_reward_v13",
    newbie_beLost_v13 = "miniui/module/newbie_guide/newbie_beLost_v13",
    main_mlbxtr = "miniui/module/ActivityChineseNewYear/main_mlbxtr",
    main_shangyuan_festival = "miniui/module/ActivityChineseNewYear/main_shangyuan_festival",
    main_popup_dlxyzh = "miniui/module/ActivityChineseNewYear/main_popup_dlxyzh",
    main_popup_help = "miniui/module/ActivityChineseNewYear/main_popup_help",
    main_sharepassword = "miniui/module/ActivityChineseNewYear/main_sharepassword",
    main_tangyear = "miniui/module/ActivityChineseNewYear/main_tangyear",
    main_yearbeast = "miniui/module/ActivityChineseNewYear/main_yearbeast",
    main_map = "miniui/module/ActivityChineseNewYear/main_map",
    main_hbjs = "miniui/module/ActivityChineseNewYear/main_hbjs",
    main_popup_khbycs_popups = "miniui/module/ActivityChineseNewYear/main_popup_khbycs_popups",
    main_loading = "miniui/module/ActivityChineseNewYear/main_loading",
    main_popup_hdjl = "miniui/module/ActivityChineseNewYear/main_popup_hdjl",
    main_popup_cs = "miniui/module/ActivityChineseNewYear/main_popup_cs",
    main_lottery = "miniui/module/ActivityChineseNewYear/main_lottery",
    main_khbycs = "miniui/module/ActivityChineseNewYear/main_khbycs",
    main_popup_box = "miniui/module/ActivityChineseNewYear/main_popup_box",
    main_treasurebox = "miniui/module/ActivityChineseNewYear/main_treasurebox",
    main_popup_csjl = "miniui/module/ActivityChineseNewYear/main_popup_csjl",
    main_magicForgeActivity = "miniui/module/Act_51/main_magicForgeActivity",
    main_magicExchange = "miniui/module/Act_51/main_magicExchange",
    main_magicPopup = "miniui/module/Act_51/main_magicPopup",
    main_magicReward = "miniui/module/Act_51/main_magicReward",
    activityRechargeReward = "miniui/module/activityRecharge",
    activityRechargeShop = "miniui/module/activityRecharge/shop",
    CommonCompetition = "miniui/module/activityCommonCompetition",
    CommonCompetitionRank = "miniui/module/activityCommonCompetition/commonCompetitionRank",
    CompetitionLottery = "miniui/module/activityCommonCompetition/lottery",
    CompetitionReward = "miniui/module/activityCommonCompetition/reward",
    CompetitionPopMsg = "miniui/module/activityCommonCompetition/popMsg",
    NewBPBuyCardFui = "ui/mobile/mvc/NewBattlePass/NewBPBuyCardFui",
    NewBPBuyLevelFui = "ui/mobile/mvc/NewBattlePass/NewBPBuyLevelFui",
    activityCenterMainPage = "miniui/module/activity_center/MainPage"
  }
  return list
end

function ActivityUIRequire:GetUIModuleExtraRequires()
  local list = {
    ActivityTriggerMain = {
      "miniui/module/ActivityTrigger/ActivityTriggerModel.lua",
      "miniui/module/ActivityTrigger/ActivityTriggerView.lua",
      "miniui/module/ActivityTrigger/ActivityTriggerMain.lua"
    },
    MiniUINationalDayMain = {
      "miniui/module/nationalday/MiniUINationalDayMain.lua",
      "miniui/module/nationalday/MiniUINationalDayMainView.lua"
    },
    MiniUIBattlePassCtrl = {
      "miniui/module/battlepass/MiniUIBattlePassModel.lua",
      "miniui/module/battlepass/MiniUIBattlePassView.lua",
      "miniui/module/battlepass/MiniUIBattlePassCtrl.lua"
    },
    TimeLimitAddUpConsume = {
      "miniui/module/ActivityTimeLimitRecharge/TimeLimitAddUpConsume/TimeLimitAddUpConsumeTaskCellCtrl.lua"
    },
    TimeLimitAddUpRecharge = {
      "miniui/module/ActivityTimeLimitRecharge/TimeLimitAddUpRecharge/TimeLimitAddUpRechargeProgressCtrl.lua"
    },
    AdRevenueMain = {
      "miniui/module/ActivityAdRevenue/AdRevenueModel.lua",
      "miniui/module/ActivityAdRevenue/AdRevenueView.lua",
      "miniui/module/ActivityAdRevenue/AdRevenueMain.lua"
    },
    activity_home_helpAutoGen = {
      "miniui/module/signin/acitivity_home_help/activity_home_helpAutoGen.lua"
    },
    activityTreasureMain = {
      "miniui/module/activity_treasure/Main/activity_treasure_main_autogen.lua",
      "miniui/module/activity_treasure/Main/activity_treasure_main_ctrl.lua",
      "miniui/module/activity_treasure/Main/activity_treasure_main_view.lua",
      "miniui/module/activity_treasure/Main/activity_treasure_main_model.lua"
    },
    activityTreasureHelp = {
      "miniui/module/activity_treasure/Help/activity_treasure_help_autogen.lua",
      "miniui/module/activity_treasure/Help/activity_treasure_help_ctrl.lua",
      "miniui/module/activity_treasure/Help/activity_treasure_help_view.lua",
      "miniui/module/activity_treasure/Help/activity_treasure_help_model.lua"
    },
    activityTreasureRemind = {
      "miniui/module/activity_treasure/Remind/activity_treasure_remind_autogen.lua",
      "miniui/module/activity_treasure/Remind/activity_treasure_remind_ctrl.lua",
      "miniui/module/activity_treasure/Remind/activity_treasure_remind_view.lua",
      "miniui/module/activity_treasure/Remind/activity_treasure_remind_model.lua"
    },
    activityWholeCreateVote = {
      "miniui/module/activity_whole_create/vote/activity_whole_create_vote_autogen.lua",
      "miniui/module/activity_whole_create/vote/activity_whole_create_vote_ctrl.lua",
      "miniui/module/activity_whole_create/vote/activity_whole_create_vote_view.lua",
      "miniui/module/activity_whole_create/vote/activity_whole_create_vote_model.lua"
    },
    activityWholeCreateShare = {
      "miniui/module/activity_whole_create/share/activity_whole_create_share_autogen.lua",
      "miniui/module/activity_whole_create/share/activity_whole_create_share_ctrl.lua",
      "miniui/module/activity_whole_create/share/activity_whole_create_share_view.lua",
      "miniui/module/activity_whole_create/share/activity_whole_create_share_model.lua"
    },
    activityWholeCreateRank = {
      "miniui/module/activity_whole_create/Rank/activity_whole_create_rank_autogen.lua",
      "miniui/module/activity_whole_create/Rank/activity_whole_create_rank_ctrl.lua",
      "miniui/module/activity_whole_create/Rank/activity_whole_create_rank_view.lua",
      "miniui/module/activity_whole_create/Rank/activity_whole_create_rank_model.lua"
    },
    NewBattlePassAdvertCtrl = {
      "ui/mobile/mvc/NewBattlePass/NewBattlePassAdvert/NewBattlePassAdvertCtrl.lua",
      "ui/mobile/mvc/NewBattlePass/NewBattlePassAdvert/NewBattlePassAdvertModel.lua",
      "ui/mobile/mvc/NewBattlePass/NewBattlePassAdvert/NewBattlePassAdvertView.lua"
    },
    activityCenterMainPage = {
      "miniui/module/activity_center/MainPageNode/activityMainPageNodeCtrl.lua",
      "miniui/module/activity_center/MainPageNode/activityMainPageNodeModel.lua",
      "miniui/module/activity_center/MainPageNode/activityMainPageNodeView.lua",
      "miniui/module/activity_center/DailyPage/dailyPageNodeCtrl.lua",
      "miniui/module/activity_center/DailyPage/dailyPageNodeModel.lua",
      "miniui/module/activity_center/DailyPage/dailyPageNodeView.lua",
      "miniui/module/activity_center/DailyPage/Sign/dailyPageSignNodeCtrl.lua",
      "miniui/module/activity_center/DailyPage/Sign/dailyPageSignNodeModel.lua",
      "miniui/module/activity_center/DailyPage/Sign/dailyPageSignNodeView.lua",
      "miniui/module/activity_center/DailyPage/LuckySquare/dailyPageLuckySquareNodeCtrl.lua",
      "miniui/module/activity_center/DailyPage/LuckySquare/dailyPageLuckySquareNodeView.lua",
      "miniui/module/activity_center/DailyPage/LuckySquare/dailyPageLuckySquareNodeModel.lua",
      "miniui/module/activity_center/DailyPage/WeekendGift/dailyPageWeekendGiftNodeCtrl.lua",
      "miniui/module/activity_center/DailyPage/WeekendGift/dailyPageWeekendGiftNodeView.lua",
      "miniui/module/activity_center/DailyPage/WeekendGift/dailyPageWeekendGiftNodeModel.lua",
      "miniui/module/activity_center/Recommend/recommendPageNodeCtrl.lua",
      "miniui/module/activity_center/Recommend/recommendPageNodeModel.lua",
      "miniui/module/activity_center/Recommend/recommendPageNodeView.lua",
      "miniui/module/activity_center/DailyPage/CDKey/dailyPageCDKeyNodeCtrl.lua",
      "miniui/module/activity_center/DailyPage/CDKey/dailyPageCDKeyNodeModel.lua",
      "miniui/module/activity_center/DailyPage/CDKey/dailyPageCDKeyNodeView.lua",
      "miniui/module/activity_center/DailyPage/GetMiniBeans/dailyPageMiniBeansNodeCtrl.lua",
      "miniui/module/activity_center/DailyPage/GetMiniBeans/dailyPageMiniBeansNodeModel.lua",
      "miniui/module/activity_center/DailyPage/GetMiniBeans/dailyPageMiniBeansNodeView.lua",
      "miniui/module/activity_center/Calendar/calendarPageNodeCtrl.lua",
      "miniui/module/activity_center/Calendar/calendarPageNodeModel.lua",
      "miniui/module/activity_center/Calendar/calendarPageNodeView.lua"
    }
  }
  return list
end
