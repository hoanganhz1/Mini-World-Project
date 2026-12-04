local ActDevelopmentUIRequire = Class("ActDevelopmentUIRequire")

function ActDevelopmentUIRequire:Init()
end

function ActDevelopmentUIRequire:GetStartUpRequires()
  local list = {
    "miniui/module/ActDevelopment/main/mainDataMgr.lua"
  }
  return list
end

function ActDevelopmentUIRequire:GetStartLoadingRequires()
  local list = {
    "miniui/module/ActDevelopment/ActivityBaseManager.lua",
    "miniui/module/ActDevelopment/ActivityBaseService.lua",
    "miniui/module/ActDevelopment/Douluo/ActivityDouluoManager.lua",
    "miniui/module/ActDevelopment/Douluo/ActivityDouluoService.lua",
    "miniui/module/ActDevelopment/Douluo/ActivityDouluoModel.lua",
    "miniui/module/ActDevelopment/anniversary/ActivityAnniversaryManager.lua",
    "miniui/module/ActDevelopment/anniversary/ActivityAnniversaryService.lua",
    "miniui/module/ActDevelopment/creditscore/CreditScoreService.lua",
    "miniui/module/ActDevelopment/creditscore/CreditScoreModel.lua",
    "miniui/module/ActDevelopment/ActivityUtil.lua",
    "miniui/module/ActDevelopment/addfriends/ActivityAddFriendsManager.lua",
    "miniui/module/ActDevelopment/addfriends/ActivityAddFriendsService.lua",
    "miniui/module/ActDevelopment/BoatFestival/BoatFestivalManager.lua",
    "miniui/module/ActDevelopment/BoatFestival/BoatFestivalService.lua"
  }
  return list
end

function ActDevelopmentUIRequire:GetEnterLobbyRequires()
  return nil
end

function ActDevelopmentUIRequire:GetMapLoadingRequires()
  return nil
end

function ActDevelopmentUIRequire:GetUIModuleRequires()
  local list = {
    main = "miniui/module/ActDevelopment/main",
    CreateTeamUi = "miniui/module/ActDevelopment/CreateTeamUi",
    activity_douluo_video = "miniui/module/ActDevelopment/Douluo/activity_douluo_video",
    activity_douluo_stage1 = "miniui/module/ActDevelopment/Douluo/activity_douluo_stage1",
    activity_douluo_stage2 = "miniui/module/ActDevelopment/Douluo/activity_douluo_stage2",
    activity_douluo_stage3 = "miniui/module/ActDevelopment/Douluo/activity_douluo_stage3",
    activity_douluo_bind = "miniui/module/ActDevelopment/Douluo/activity_douluo_bind",
    activity_douluo_get = "miniui/module/ActDevelopment/Douluo/activity_douluo_get",
    activity_douluo_help = "miniui/module/ActDevelopment/Douluo/activity_douluo_help",
    activity_douluo_main = "miniui/module/ActDevelopment/Douluo/activity_douluo_main",
    activity_douluo_shop = "miniui/module/ActDevelopment/Douluo/activity_douluo_shop",
    activity_douluo_shop_tip = "miniui/module/ActDevelopment/Douluo/activity_douluo_shop_tip",
    activity_douluo_ranking = "miniui/module/ActDevelopment/Douluo/activity_douluo_ranking",
    activity_douluo_subscribe = "miniui/module/ActDevelopment/Douluo/activity_douluo_subscribe",
    activity_douluo_loading = "miniui/module/ActDevelopment/Douluo/activity_douluo_loading",
    activity_douluo_team = "miniui/module/ActDevelopment/Douluo/activity_douluo_team",
    activity_douluo_together = "miniui/module/ActDevelopment/Douluo/activity_douluo_together",
    activity_douluo_pailian = "miniui/module/ActDevelopment/Douluo/activity_douluo_pailian",
    main_createrole = "miniui/module/ActDevelopment/main_createrole",
    popups_guide = "miniui/module/ActDevelopment/popups_guide",
    main_birthday_party = "miniui/module/ActDevelopment/anniversary/main_birthday_party",
    main_hall = "miniui/module/ActDevelopment/anniversary/main_hall",
    main_greatwall = "miniui/module/ActDevelopment/anniversary/main_greatwall",
    main_cartoon = "miniui/module/ActDevelopment/anniversary/main_cartoon",
    main_birthday_party_box = "miniui/module/ActDevelopment/anniversary/main_birthday_party_box",
    main_birthday_shop = "miniui/module/ActDevelopment/anniversary/main_birthday_shop",
    main_birthday_void_attack = "miniui/module/ActDevelopment/anniversary/main_birthday_void_attack",
    main_party_box_award = "miniui/module/ActDevelopment/anniversary/main_party_box_award",
    main_letter = "miniui/module/ActDevelopment/anniversary/main_letter",
    main_anniversary_rules = "miniui/module/ActDevelopment/anniversary/main_anniversary_rules",
    main_anniversary_reward = "miniui/module/ActDevelopment/anniversary/main_anniversary_reward",
    main_loading = "miniui/module/ActDevelopment/anniversary/main_loading",
    main_addfriends = "miniui/module/ActDevelopment/addfriends/main_addfriends",
    activity_base_loading = "miniui/module/ActDevelopment/activity_base_loading",
    boat_festival_main = "miniui/module/ActDevelopment/BoatFestival/boat_festival_main",
    boat_festival_reward = "miniui/module/ActDevelopment/BoatFestival/boat_festival_reward",
    boat_festival_rules = "miniui/module/ActDevelopment/BoatFestival/boat_festival_rules",
    boat_festival_task = "miniui/module/ActDevelopment/BoatFestival/boat_festival_task",
    boat_festival_bind = "miniui/module/ActDevelopment/BoatFestival/boat_festival_bind",
    boat_festival_shop = "miniui/module/ActDevelopment/BoatFestival/boat_festival_shop",
    boat_festival_ranking = "miniui/module/ActDevelopment/BoatFestival/boat_festival_ranking",
    boat_festival_share = "miniui/module/ActDevelopment/BoatFestival/boat_festival_share"
  }
  return list
end

function ActDevelopmentUIRequire:GetUIModuleExtraRequires()
  local list = {
    main = {
      "miniui/module/FeedBanner/FeedBannerModel.lua",
      "miniui/module/FeedBanner/FeedBannerView.lua",
      "miniui/module/FeedBanner/FeedBannerMgr.lua"
    }
  }
  return list
end
