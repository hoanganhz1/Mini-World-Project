local Config = {}
Config.ClsName = "ShopAdvertLottery"
Config.LotteryItemListMax = 9
Config.LotteryItemNameMaxWidth = 128
Config.PrizeItemListMax = 6
Config.LotteryAnim = {DefaultPlayTime = 10}
Config.QualityCfg = {
  [0] = {
    name = GetS(41005),
    uvName = "label_map_gray"
  },
  [1] = {
    name = GetS(41006),
    uvName = "label_map_blue"
  },
  [2] = {
    name = GetS(41007),
    uvName = "label_map_purple"
  },
  [3] = {
    name = GetS(41008),
    uvName = "label_map_orange"
  }
}
Config.LevelCfg = {
  [1] = {
    name = GetS(41008),
    uvName = "label_map_orange"
  },
  [2] = {
    name = GetS(41007),
    uvName = "label_map_purple"
  }
}
Config.RewardListView = {
  Column = 5,
  Item = {
    StartPos = {x = 110, y = 5},
    Size = {w = 113, h = 140}
  }
}
ShopAdvertLotteryCfg = Config
return Config
