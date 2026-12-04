local SkinShopRecommendConfig = Class("SkinShopRecommendConfig")
local instance

function SkinShopRecommendConfig:GetInst()
  if instance == nil then
    instance = ClassList.SkinShopRecommendConfig.instance()
  end
  return instance
end

local recommendCount = 10
local artificialRecommendCount = 2
local operateTime = 5
local TabData_origin = {
  customSkinLib = {
    index = 4,
    nameID = 9175,
    nColor = {
      191,
      228,
      227
    },
    cColor = {
      76,
      76,
      76
    },
    isOpen = false,
    node = "Page1",
    order = 601
  },
  ownedCustomSkinLib = {
    index = 2,
    nameID = 55555,
    nColor = {
      191,
      228,
      227
    },
    cColor = {
      76,
      76,
      76
    },
    isOpen = true,
    node = "Page2",
    order = 602
  },
  recommendSkinLib = {
    index = 3,
    nameID = 50691,
    nColor = {
      191,
      228,
      227
    },
    cColor = {
      76,
      76,
      76
    },
    isOpen = false,
    order = 603
  },
  customSkinLibv2 = {
    index = 1,
    nameID = 9175,
    nColor = {
      191,
      228,
      227
    },
    cColor = {
      76,
      76,
      76
    },
    isOpen = true,
    order = 601
  }
}
local TabData = {
  customSkinLib = {
    index = 4,
    nameID = 9175,
    nColor = {
      191,
      228,
      227
    },
    cColor = {
      76,
      76,
      76
    },
    isOpen = false,
    node = "Page1",
    order = 601
  },
  ownedCustomSkinLib = {
    index = 3,
    nameID = 55555,
    nColor = {
      191,
      228,
      227
    },
    cColor = {
      76,
      76,
      76
    },
    isOpen = true,
    node = "Page2",
    order = 602
  },
  recommendSkinLib = {
    index = 2,
    nameID = 50691,
    nColor = {
      191,
      228,
      227
    },
    cColor = {
      76,
      76,
      76
    },
    isOpen = true,
    order = 603
  },
  customSkinLibv2 = {
    index = 1,
    nameID = 9175,
    nColor = {
      191,
      228,
      227
    },
    cColor = {
      76,
      76,
      76
    },
    isOpen = true,
    order = 601
  }
}
local AbTabData = {
  customSkinLib = {
    index = 4,
    nameID = 9175,
    nColor = {
      191,
      228,
      227
    },
    cColor = {
      76,
      76,
      76
    },
    isOpen = false,
    node = "Page1",
    order = 601
  },
  ownedCustomSkinLib = {
    index = 3,
    nameID = 55555,
    nColor = {
      191,
      228,
      227
    },
    cColor = {
      76,
      76,
      76
    },
    isOpen = true,
    node = "Page2",
    order = 602
  },
  recommendSkinLib = {
    index = 1,
    nameID = 50691,
    nColor = {
      191,
      228,
      227
    },
    cColor = {
      76,
      76,
      76
    },
    isOpen = true,
    order = 603
  },
  customSkinLibv2 = {
    index = 2,
    nameID = 9175,
    nColor = {
      191,
      228,
      227
    },
    cColor = {
      76,
      76,
      76
    },
    isOpen = true,
    order = 601
  }
}
local SkinDefault = {
  {
    avatar_list = {
      [1] = 111,
      [2] = 328,
      [3] = 350,
      [4] = 383,
      [5] = 446,
      [6] = 778
    },
    skin_id = 29434
  },
  {
    avatar_list = {
      [1] = 191,
      [2] = 295,
      [3] = 618,
      [4] = 623,
      [5] = 624,
      [6] = 625,
      [7] = 693
    },
    skin_id = 163483
  },
  {
    avatar_list = {
      [1] = 51,
      [2] = 219,
      [3] = 328,
      [4] = 446,
      [5] = 466,
      [6] = 699,
      [7] = 839,
      [8] = 1029,
      [9] = 1185
    },
    skin_id = 306694
  },
  {
    avatar_list = {
      [1] = 55,
      [2] = 58,
      [3] = 76,
      [4] = 80,
      [5] = 468,
      [6] = 778,
      [7] = 835
    },
    skin_id = 52966
  },
  {
    avatar_list = {
      [1] = 328,
      [2] = 415,
      [3] = 630,
      [4] = 778,
      [5] = 923,
      [6] = 925
    },
    skin_id = 305060
  },
  {
    avatar_list = {
      [1] = 413,
      [2] = 415,
      [3] = 620,
      [4] = 954,
      [5] = 1103,
      [6] = 1207,
      [7] = 1632
    },
    skin_id = 536917
  },
  {
    avatar_list = {
      [1] = 498,
      [2] = 1256
    },
    skin_id = 404425
  },
  {
    avatar_list = {
      [1] = 390,
      [2] = 498
    },
    skin_id = 35353
  },
  {
    avatar_list = {
      [1] = 41,
      [2] = 54,
      [3] = 55
    },
    skin_id = 50830
  },
  {
    avatar_list = {
      [1] = 340,
      [2] = 1022,
      [3] = 1111,
      [4] = 1566,
      [5] = 1641,
      [6] = 1724
    },
    skin_id = 692310
  },
  {
    avatar_list = {
      [1] = 231,
      [2] = 328,
      [3] = 331,
      [4] = 602,
      [5] = 663,
      [6] = 1563,
      [7] = 1645
    },
    skin_id = 545876
  },
  {
    avatar_list = {
      [1] = 168,
      [2] = 487,
      [3] = 718,
      [4] = 748,
      [5] = 1122,
      [6] = 1177,
      [7] = 1181,
      [8] = 1228
    },
    skin_id = 285658
  },
  {
    avatar_list = {
      [1] = 111,
      [2] = 328,
      [3] = 350,
      [4] = 1455,
      [5] = 1604,
      [6] = 1643,
      [7] = 1663
    },
    skin_id = 622942
  },
  {
    avatar_list = {
      [1] = 32,
      [2] = 111,
      [3] = 328,
      [4] = 525,
      [5] = 1680
    },
    skin_id = 652765
  },
  {
    avatar_list = {
      [1] = 1756,
      [2] = 1759,
      [3] = 1760,
      [4] = 1762
    },
    skin_id = 563856
  },
  {
    avatar_list = {
      [1] = 871,
      [2] = 1327,
      [3] = 1409,
      [4] = 1661,
      [5] = 1723
    },
    skin_id = 691856
  },
  {
    avatar_list = {
      [1] = 882,
      [2] = 1465,
      [3] = 1532,
      [4] = 1638,
      [5] = 1641,
      [6] = 1677
    },
    skin_id = 693482
  },
  {
    avatar_list = {
      [1] = 747,
      [2] = 1079
    },
    skin_id = 199857
  },
  {
    avatar_list = {
      [1] = 741,
      [2] = 1210,
      [3] = 1602,
      [4] = 1771,
      [5] = 1789,
      [6] = 1806,
      [7] = 1811
    },
    skin_id = 611658
  },
  {
    avatar_list = {
      [1] = 62,
      [2] = 193,
      [3] = 220,
      [4] = 1264,
      [5] = 1410,
      [6] = 1667,
      [7] = 1741,
      [8] = 1770
    },
    skin_id = 695492
  }
}
local SkinRecommend = {
  {
    avatar_list = {
      [1] = 1826,
      [2] = 1824,
      [3] = 1726,
      [4] = 1827,
      [5] = 1770
    },
    skin_id = 545876
  },
  {
    avatar_list = {
      [1] = 168,
      [2] = 487,
      [3] = 718,
      [4] = 748,
      [5] = 1122,
      [6] = 1177,
      [7] = 1181,
      [8] = 1228
    },
    skin_id = 285658
  }
}

function SkinShopRecommendConfig:getTabData()
  if GetSkinShopRecommendABResult() then
    if GetSkinShopRecommendSortABResult() then
      return AbTabData
    else
      return TabData
    end
  else
    return TabData_origin
  end
end

function SkinShopRecommendConfig:getRecommendCount()
  return recommendCount
end

function SkinShopRecommendConfig:getDefaultSkinList()
  return SkinDefault
end

function SkinShopRecommendConfig:getArtificialRecommend()
  return SkinRecommend
end

function SkinShopRecommendConfig:getArtificialRecommendCount()
  return artificialRecommendCount
end

function SkinShopRecommendConfig:getOperateTime()
  return operateTime
end
