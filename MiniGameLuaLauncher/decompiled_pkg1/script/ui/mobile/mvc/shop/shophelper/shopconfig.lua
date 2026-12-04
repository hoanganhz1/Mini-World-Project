local ShopConfig = Class("ShopConfig")
local instance
_G.E_ShopTabType = {
  commend = 1,
  subscription = 2,
  gashapon = 3,
  skinLib = 4,
  weapon = 5,
  customSkinLib = 6,
  debris = 7,
  advert = 8,
  role = 9,
  recharge = 10,
  preferential = 11,
  warehouse = 99,
  gashaponCheap = 301,
  gashaponExpensive = 302,
  mountsMall = 303,
  customSkinLibSub = 601,
  ownedCustomSkinLib = 602,
  recommendSkinLib = 603,
  debrisMounts = 701,
  debrisRole = 702,
  wealfareShop = 801,
  wealfareLottery = 802,
  gift = 1101,
  item = 1102,
  sprayPaint = 1103
}

function ShopConfig:GetInst()
  if instance == nil then
    instance = ClassList.ShopConfig.instance()
  end
  return instance
end

function ShopConfig:Init()
  self.localCfg = nil
  self.serverCfg = nil
  self.define = {}
  self.define.skinType = {
    none = 0,
    skin = 1,
    customSkin = 2
  }
  self.define.skinTagType = {
    [1] = {
      pic = "label_shop_time",
      nameId = 3156
    },
    [2] = {
      pic = "label_shop_set_new",
      nameId = 9003
    },
    [3] = {
      pic = "label_shop_sale",
      nameId = 950
    },
    [4] = {
      pic = "label_shop_hot",
      nameId = 20299
    },
    [5] = {
      pic = "label_shop_hot",
      nameId = 9004
    }
  }
  self.limitSkin = {}
  local E_RedDotDataType = NewRedDotConst.E_DataType
  local E_MergeDataType = NewRedDotConst.E_MergeDataType
  self.mRedDotDict = {}
  self.mRedDotDict[E_ShopTabType.gift] = E_RedDotDataType.Giftpack
  self.mRedDotDict[E_ShopTabType.item] = E_RedDotDataType.Item
  self.mRedDotDict[E_ShopTabType.sprayPaint] = E_RedDotDataType.Graffiti
  self.mRedDotDict[E_ShopTabType.gashaponExpensive] = E_RedDotDataType.Starpack
  self.mRedDotDict[E_ShopTabType.gashaponCheap] = E_RedDotDataType.Dreampack
  self.mRedDotDict[E_ShopTabType.mountsMall] = E_RedDotDataType.Mountpack
  self.mRedDotDict[E_ShopTabType.weapon] = E_RedDotDataType.Weapon
  self.mRedDotDict[E_ShopTabType.customSkinLibSub] = E_RedDotDataType.Avatar
  self.mRedDotDict[E_ShopTabType.debrisMounts] = E_RedDotDataType.Mount
  self.mRedDotDict[E_ShopTabType.recharge] = E_RedDotDataType.Minicoin
  self.mRedDotDict[E_ShopTabType.wealfareLottery] = E_RedDotDataType.Adsdraw
  self.mMergeRedDot = {}
  self.mMergeRedDot[E_ShopTabType.preferential] = E_MergeDataType.ShopPreferential
  self.mMergeRedDot[E_ShopTabType.gashapon] = E_MergeDataType.ShopGashapon
  self.mMergeRedDot[E_ShopTabType.customSkinLib] = E_MergeDataType.ShopCustomSkinLib
  self.mMergeRedDot[E_ShopTabType.debris] = E_MergeDataType.ShopDebris
  self.mMergeRedDot[E_ShopTabType.skinLib] = E_MergeDataType.ShopSkin
  self.mMergeRedDot[E_ShopTabType.advert] = E_MergeDataType.ShopAdvert
  self.mMergeRedDot[E_ShopTabType.wealfareShop] = E_MergeDataType.ShopAdvertShop
  self.mTabRedDotDataType = {}
  self.mTabRedDotDataType[E_MergeDataType.ShopSkin] = E_RedDotDataType.Skin
  self.mTabRedDotDataType[E_MergeDataType.ShopAdvertShop] = E_RedDotDataType.Adsshop
end

function ShopConfig:GetNewRedDotData(tabIndex)
  local isMerge = false
  local dataType = self.mRedDotDict[tabIndex]
  if not dataType then
    dataType = self.mMergeRedDot[tabIndex]
    if not dataType then
      return nil
    end
    isMerge = true
    return NewRedDotMgr:GetMergeRedDotData(dataType), isMerge
  end
  return NewRedDotMgr:GetRedDotData(dataType), isMerge
end

function ShopConfig:ConverMergeToTab(mergeType)
  return self.mTabRedDotDataType[mergeType]
end

function ShopConfig:CheckFreeBagConfig(config, configName)
  if not config or not configName then
    return false, false
  end
  local TAG = "\229\149\134\229\159\142-\229\185\191\229\145\138-\229\133\141\232\180\185\231\166\143\229\136\169-"
  local dataType
  if configName == "skin_freegift" then
    dataType = NewRedDotConst.E_DataType.ShopSkinFreeBag
    TAG = TAG .. "\232\163\133\230\137\174-"
  elseif configName == "advert_freegift" then
    TAG = TAG .. "\229\185\191\229\145\138-"
    dataType = NewRedDotConst.E_DataType.ShopAdvertFreeBag
    local advertCfg = GetInst("ShopConfig"):GetCfgByKey("advertCfg")
    if not (advertCfg and advertCfg.advert) or advertCfg.advert ~= 1 or GetClientInfo():isPC() then
      LogRedDot(TAG .. "\231\186\162\231\130\185\233\154\144\232\151\143-PC dataType=", dataType, ",advert=", advertCfg and advertCfg.advert)
      return false, false
    end
  else
    LogRedDot(TAG .. "\233\157\158\230\179\149config")
    return false, false
  end
  local isShowButton = true
  local isShowRedTag = false
  local task_id = config.id
  if not task_id or not ns_ma.reward_list[task_id] then
    LogRedDot(TAG .. "task_id=", task_id, ",\233\133\141\231\189\174\230\156\170\229\135\134\229\164\135\229\165\189 dataType=" .. dataType)
    return false, false
  end
  LogRedDot(TAG .. "task_id=", task_id, ",dataType=" .. dataType)
  if ns_ma.reward_list[task_id].stat and ns_ma.reward_list[task_id].stat == 1 then
    isShowButton = true
    isShowRedTag = true
  end
  if ns_ma.reward_list[task_id].hide and ns_ma.reward_list[task_id].hide == 4 then
    isShowButton = false
    isShowRedTag = false
  end
  if isShowRedTag then
    LogRedDot(TAG .. "\231\186\162\231\130\185\230\152\190\231\164\186 dataType=", dataType)
    NewRedDotMgr:UpdateRedDotItem(dataType)
  else
    NewRedDotMgr:CancelRedDotItem(dataType)
    LogRedDot(TAG .. "\231\186\162\231\130\185\233\154\144\232\151\143 dataType=", dataType)
  end
  NewRedDotMgr:RefreshRedDot(dataType)
  return isShowButton, isShowRedTag
end

function ShopConfig:GetCfg()
  if self.serverCfg then
    return self.serverCfg
  elseif self.localCfg then
    return self.localCfg
  else
    return {}
  end
end

function ShopConfig:GetCfgByKey(key)
  local cfg = self:GetCfg()
  if not cfg then
    return
  end
  if key == "rollingCommendSkins" then
    if next(GetInst("LocalLanguageConfig"):GetByKey("rollingCommendSkins")) == nil then
      return cfg[key]
    else
      return GetInst("LocalLanguageConfig"):GetByKey("rollingCommendSkins")
    end
  else
    return cfg[key]
  end
end

function ShopConfig:SetCfgByKey(key, value)
  local cfg = self:GetCfg()
  cfg[key] = value
end

function ShopConfig:GetPointSkinCfg(skinId)
  if self.pointSkinCfg then
    if skinId then
      return self.pointSkinCfg[skinId]
    else
      return self.pointSkinCfg
    end
  else
    return nil
  end
end

function ShopConfig:InitCfg()
  if not self.localCfg then
    self:InitLocalCfg()
  end
  if not self.serverCfg then
    self:InitServerCfg()
  end
  WWW_file_gift_config()
  WWW_file_treasure_chest_config()
  WWW_file_minidian_config()
  self:InitRandomCommendSkins()
  self:SetSubTabGashaponRedPointStatus(0)
end

function ShopConfig:ResetCfg()
  self.localCfg = nil
  self.serverCfg = nil
  self.pointSkinCfg = nil
  self:InitCfg()
  self.limitSkin = {}
  self:SetSubTabGashaponRedPointStatus(0)
end

function ShopConfig:InitLocalCfg()
  self.localCfg = {}
  self.localCfg.rollingCommendSkins = {
    {
      type = 1,
      id = 48,
      name = "\229\141\142\228\185\144",
      picUrl = "https://image.mini1.cn/c/20200828/huale01.png",
      picId = 1
    },
    {
      type = 1,
      id = 47,
      name = "\229\149\190\229\149\190",
      picUrl = "https://image.mini1.cn/c/20200828/jiujiu02.png",
      picId = 2
    },
    {
      type = 2,
      id = {
        446,
        442,
        352,
        436
      },
      name = "\228\184\173\231\167\139\229\150\156\228\185\144",
      picUrl = "https://image.mini1.cn/c/20200828/zhognqiu03.png",
      picId = 3
    }
  }
  self.localCfg.groupCommendSkins = {
    {
      title = "\229\143\164\233\163\142\230\131\133\230\128\128",
      skins = {
        {
          type = 1,
          id = 24,
          tag = 5
        },
        {
          type = 2,
          id = {
            302,
            361,
            351,
            371
          },
          tag = 0
        },
        {
          type = 2,
          id = {
            446,
            442,
            352,
            436
          },
          tag = 0
        },
        {
          type = 2,
          id = {
            363,
            354,
            375,
            359
          },
          tag = 0
        }
      }
    },
    {
      title = "\229\146\140\233\163\142\233\159\181\229\145\179",
      skins = {
        {
          type = 2,
          id = {
            411,
            341,
            326,
            331
          },
          tag = 0
        },
        {
          type = 2,
          id = {
            353,
            333,
            340,
            330
          },
          tag = 0
        },
        {
          type = 2,
          id = {
            153,
            334,
            328,
            342,
            215
          },
          tag = 0
        },
        {
          type = 2,
          id = {
            243,
            344,
            335,
            330,
            326
          },
          tag = 0
        }
      }
    },
    {
      title = "\231\171\165\232\175\157\228\184\150\231\149\140",
      skins = {
        {
          type = 1,
          id = 37,
          tag = 5
        },
        {
          type = 2,
          id = {
            385,
            379,
            438,
            392,
            415,
            398
          },
          tag = 0
        },
        {
          type = 2,
          id = {
            394,
            323,
            401,
            396,
            390
          },
          tag = 0
        },
        {
          type = 2,
          id = {
            283,
            284,
            285,
            286,
            292
          },
          tag = 0
        }
      }
    },
    {
      title = "\230\189\174\230\181\129\229\137\141\231\186\191",
      skins = {
        {
          type = 2,
          id = {
            193,
            304,
            318,
            311,
            164,
            298
          },
          tag = 0
        },
        {
          type = 2,
          id = {
            415,
            200,
            410,
            421,
            419
          },
          tag = 0
        },
        {
          type = 2,
          id = {
            409,
            305,
            422,
            418,
            437,
            136
          },
          tag = 0
        },
        {
          type = 2,
          id = {
            425,
            382,
            420,
            417,
            412,
            414
          },
          tag = 0
        }
      }
    },
    {
      title = "\233\149\191\228\185\144\230\156\170\229\164\174",
      skins = {
        {
          type = 1,
          id = 20,
          tag = 5
        },
        {
          type = 1,
          id = 21,
          tag = 5
        },
        {
          type = 2,
          id = {
            470,
            475,
            351,
            277,
            356
          },
          tag = 0
        },
        {
          type = 2,
          id = {
            379,
            469,
            464,
            474,
            324,
            476
          },
          tag = 0
        }
      }
    },
    {
      title = "\228\184\135\229\156\163\230\131\138\233\173\130",
      skins = {
        {
          type = 2,
          id = {
            485,
            494,
            496,
            489,
            499
          },
          tag = 0
        },
        {
          type = 2,
          id = {498, 486},
          tag = 0
        },
        {
          type = 2,
          id = {
            491,
            497,
            488,
            500
          },
          tag = 0
        },
        {
          type = 2,
          id = {
            487,
            433,
            408,
            207,
            434,
            472
          },
          tag = 0
        }
      }
    },
    {
      title = "\229\176\145\229\165\179\230\131\133\231\187\147",
      skins = {
        {
          type = 2,
          id = {
            484,
            426,
            468,
            388
          },
          tag = 0
        },
        {
          type = 2,
          id = {
            200,
            208,
            218,
            212,
            378,
            221,
            462
          },
          tag = 0
        },
        {
          type = 2,
          id = {
            187,
            441,
            444,
            360,
            295
          },
          tag = 0
        },
        {
          type = 2,
          id = {
            146,
            477,
            161,
            400,
            390,
            56
          },
          tag = 0
        }
      }
    },
    {
      title = "\231\191\169\231\191\169\229\176\145\229\185\180",
      skins = {
        {
          type = 2,
          id = {
            217,
            309,
            411,
            314
          },
          tag = 0
        },
        {
          type = 2,
          id = {
            259,
            246,
            264,
            269,
            254
          },
          tag = 0
        },
        {
          type = 2,
          id = {
            447,
            430,
            443,
            435,
            457
          },
          tag = 0
        },
        {
          type = 2,
          id = {
            47,
            48,
            49,
            50,
            51
          },
          tag = 0
        }
      }
    },
    {
      title = "\230\156\170\230\157\165\231\167\145\229\185\187",
      skins = {
        {
          type = 1,
          id = 29,
          tag = 5
        },
        {
          type = 1,
          id = 28,
          tag = 5
        },
        {
          type = 2,
          id = {
            262,
            233,
            294,
            267,
            257,
            272
          },
          tag = 0
        },
        {
          type = 2,
          id = {
            228,
            229,
            230,
            231,
            232,
            243
          },
          tag = 0
        }
      }
    },
    {
      title = "\230\181\183\230\187\169\229\129\135\230\151\165",
      skins = {
        {
          type = 1,
          id = 32,
          tag = 5
        },
        {
          type = 2,
          id = {
            35,
            36,
            37,
            38,
            39,
            40
          },
          tag = 0
        },
        {
          type = 2,
          id = {
            41,
            43,
            44,
            45,
            46,
            190
          },
          tag = 0
        },
        {
          type = 2,
          id = {
            213,
            195,
            316,
            80,
            191
          },
          tag = 0
        }
      }
    },
    {
      title = "\231\142\169\232\182\163\230\144\158\230\128\170",
      skins = {
        {
          type = 2,
          id = {
            395,
            404,
            389
          },
          tag = 0
        },
        {
          type = 2,
          id = {
            81,
            403,
            210,
            415
          },
          tag = 0
        },
        {
          type = 2,
          id = {
            281,
            282,
            296,
            85
          },
          tag = 0
        },
        {
          type = 2,
          id = {
            153,
            160,
            289,
            144
          },
          tag = 0
        }
      }
    },
    {
      title = "\229\155\189\233\163\142\232\141\159\232\144\131",
      skins = {
        {
          type = 2,
          id = {
            292,
            473,
            374
          },
          tag = 0
        },
        {
          type = 2,
          id = {
            364,
            350,
            373,
            303
          },
          tag = 0
        },
        {
          type = 2,
          id = {
            68,
            69,
            70,
            71,
            72,
            73
          },
          tag = 0
        },
        {
          type = 2,
          id = {
            63,
            64,
            65,
            66,
            67
          },
          tag = 0
        }
      }
    },
    {
      title = "\229\136\186\229\174\162\232\129\148\231\155\159",
      skins = {
        {
          type = 1,
          id = 45,
          tag = 5
        },
        {
          type = 1,
          id = 46,
          tag = 5
        },
        {
          type = 2,
          id = {
            335,
            354,
            369,
            366,
            359,
            326
          },
          tag = 0
        },
        {
          type = 2,
          id = {
            79,
            358,
            368,
            353,
            367,
            68,
            324
          },
          tag = 0
        }
      }
    },
    {
      title = "\232\191\156\230\180\139\230\181\183\233\163\142",
      skins = {
        {
          type = 2,
          id = {
            308,
            323,
            313,
            303,
            300
          },
          tag = 0
        },
        {
          type = 2,
          id = {
            217,
            309,
            411,
            314
          },
          tag = 0
        },
        {
          type = 2,
          id = {
            86,
            316,
            211,
            217,
            191
          },
          tag = 0
        },
        {
          type = 2,
          id = {
            174,
            194,
            315,
            310,
            218
          },
          tag = 0
        }
      }
    },
    {
      title = "\232\151\143\232\181\183\229\176\190\229\183\180",
      skins = {
        {
          type = 2,
          id = {
            350,
            111,
            112
          },
          tag = 0
        },
        {
          type = 2,
          id = {
            180,
            181,
            182,
            183,
            184,
            186,
            154
          },
          tag = 0
        },
        {
          type = 2,
          id = {
            425,
            440,
            462,
            216,
            377,
            327,
            429,
            419
          },
          tag = 0
        },
        {
          type = 2,
          id = {
            448,
            432,
            431,
            207,
            211,
            217,
            433,
            328
          },
          tag = 0
        }
      }
    }
  }
  self.localCfg.skinTags = {
    {
      title = "\231\131\173\229\141\150",
      id = {
        48,
        47,
        21,
        42,
        37,
        29,
        24,
        23,
        32,
        46
      }
    },
    {
      title = "\232\138\177\232\175\173\231\168\139\232\161\140",
      id = {
        21,
        20,
        46,
        45,
        30
      }
    },
    {
      title = "\232\191\183\228\189\160\230\177\159\230\185\150",
      id = {
        24,
        23,
        13,
        8
      }
    },
    {
      title = "\230\154\150\232\144\140\229\138\168\231\137\169\229\155\173",
      id = {
        47,
        3,
        4,
        1,
        26,
        5,
        27
      }
    },
    {
      title = "\229\165\135\229\166\153\233\173\148\230\179\149\229\177\139",
      id = {
        37,
        41,
        33,
        32,
        11,
        18,
        19,
        14,
        17,
        39
      }
    },
    {
      title = "\230\156\170\230\157\165\231\167\145\230\138\128",
      id = {
        48,
        44,
        42,
        40,
        28,
        29
      }
    },
    {
      title = "\231\187\143\229\133\184",
      id = {
        49,
        16,
        15,
        6,
        7,
        35,
        36,
        34
      }
    },
    {
      title = "\232\138\130\230\151\165\233\153\144\229\174\154",
      id = {
        50,
        31,
        22,
        10,
        9
      }
    },
    {
      title = "\230\150\176\230\152\165\233\153\144\229\174\154",
      id = {
        25,
        38,
        12,
        2
      }
    }
  }
end

function ShopConfig:InitServerCfg()
  self.serverCfg = ns_shop_config2 and ns_shop_config2.shop_recommend or nil
  self:InitScreenSkinTags()
  self:InitScreenGroupCommendSkins()
  local groupCommendSkins = self:GetCfgByKey("groupCommendSkins")
  for i = 1, #groupCommendSkins do
    local aGroupSkins = groupCommendSkins[i]
    resetLangText(aGroupSkins, "title")
  end
  local skinTags = self:GetCfgByKey("skinTags")
  for i = 1, #skinTags do
    local aSkinTag = skinTags[i]
    resetLangText(aSkinTag, "title")
  end
  local language = get_game_lang()
  language = "," .. language .. ","
  local rollingCommendSkins = self:GetCfgByKey("rollingCommendSkins")
  local tempRollingCommendSkins = {}
  for i = 1, #rollingCommendSkins do
    local aRollingSkin = rollingCommendSkins[i]
    local isPass = check_apiid_ver_conditions(aRollingSkin)
    if isPass then
      table.insert(tempRollingCommendSkins, aRollingSkin)
    end
  end
  if 0 < #tempRollingCommendSkins then
    self:SetCfgByKey("rollingCommendSkins", tempRollingCommendSkins)
  end
  self:InitGiftSwitchConfig()
  self:InitAdvertSwitchConfig()
  self:InitAvatarVIPConfig()
  self:InitNewMiniDianLotteryConfig()
  self:InitNewMiniDianTaskAwardConfig()
  self:InitNewMiniDianWelfareShopConfig()
end

function ShopConfig:InitScreenSkinTags()
  self.skinTagsLimits = {}
  local skinTagsLimits = self:GetCfgByKey("skinTagsLimits")
  if AccountManager and AccountManager.account and AccountManager.account.svrinfo then
    print("get game  country is", AccountManager.account.svrinfo.country)
  end
  print("skinTagsLimits is", skinTagsLimits)
  if skinTagsLimits then
    for i = 1, #skinTagsLimits do
      local aLimit = skinTagsLimits[i]
      local isPass = check_apiid_ver_conditions(aLimit)
      for j = 1, #aLimit.ids do
        local aId = aLimit.ids[j]
        self.skinTagsLimits[aId] = isPass
      end
    end
  end
  local skinTags, haslimitDicountSkin = self:AddNoviceWelfareSkin()
  local index = 1
  if haslimitDicountSkin then
    index = 2
  end
  for i = index, #skinTags do
    local aSkinTag = skinTags[i]
    local tempIds = {}
    for j = 1, #aSkinTag.id do
      local aId = aSkinTag.id[j]
      local aSkinTime = AccountManager:getAccountData():getSkinTime(aId)
      if not self:IsExitLimitSkin(aId) then
        if aSkinTime == 0 then
          if self.skinTagsLimits[aId] == nil then
            table.insert(tempIds, aId)
          elseif self.skinTagsLimits[aId] == true then
            table.insert(tempIds, aId)
          end
        else
          table.insert(tempIds, aId)
        end
      end
    end
    aSkinTag.id = tempIds
  end
end

function ShopConfig:IsExitLimitSkin(skinid)
  local isExit = false
  for i = 1, #self.limitSkin do
    if self.limitSkin[i] == skinid then
      isExit = true
      break
    end
  end
  return isExit
end

function ShopConfig:InitScreenGroupCommendSkins()
  local groupCommendSkins = self:GetCfgByKey("groupCommendSkins")
  local tempGroupCommendSkins = {}
  for i = 1, #groupCommendSkins do
    local aGroupSkins = groupCommendSkins[i]
    local isPass = check_apiid_ver_conditions(aGroupSkins)
    if isPass then
      table.insert(tempGroupCommendSkins, aGroupSkins)
    end
  end
  if 0 < #tempGroupCommendSkins then
    self:SetCfgByKey("groupCommendSkins", tempGroupCommendSkins)
  end
end

function ShopConfig:InitRandomCommendSkins()
  self.randomSkins = {}
  local groupCommendSkins = self:GetCfgByKey("groupCommendSkins")
  for i = 1, #groupCommendSkins do
    local aGroupSkins = groupCommendSkins[i].skins
    for j = 1, #aGroupSkins do
      local aSkin = aGroupSkins[j]
      if aSkin.type == self.define.skinType.customSkin then
        table.insert(self.randomSkins, aSkin)
      end
    end
  end
end

function ShopConfig:GetRandomSkins()
  return self.randomSkins
end

function ShopConfig:GetRollingPicIdByIndex(index)
  local rollingCommendSkins = self:GetCfgByKey("rollingCommendSkins")
  return rollingCommendSkins[index].picId, rollingCommendSkins[index].picUrl
end

function ShopConfig:InitPrizeDraw()
  if not self.serverCfg then
    return
  end
  self.serverCfg.prizeDraw = ns_treasure_chest_config
end

function ShopConfig:InitFragment()
  if not self.serverCfg then
    return
  end
  if ns_treasure_chest_config then
    self.serverCfg.fragment = ns_treasure_chest_config.fragment_exchange
  end
end

function ShopConfig:InitGiftSwitchConfig()
  if not self.serverCfg or not ns_version.gift then
    return
  end
  local giftStat = ns_version.gift
  self.serverCfg.giftConfig = {
    totalSwitch = giftStat.giftpack or 0,
    iconSwitch = giftStat.icon or 0,
    redPointSwitch = giftStat.redpoint or 0,
    giftDataList = {}
  }
end

function ShopConfig:OrganizePropData(newData, cfgData, giftType)
  local MAX_GIFT_ITEM = 5
  if giftType == 0 then
    for i = 1, MAX_GIFT_ITEM do
      local contentKey = "Content" .. i
      local numKey = "Num" .. i
      local oriKey = "Ori" .. i
      local skinKey = "Skin" .. i
      if cfgData[contentKey] and cfgData[numKey] and cfgData[oriKey] and tonumber(cfgData[contentKey]) and tonumber(cfgData[numKey]) and tonumber(cfgData[oriKey]) then
        table.insert(newData.propData, {
          propId = tonumber(cfgData[contentKey]),
          num = tonumber(cfgData[numKey]),
          cost = tonumber(cfgData[oriKey]),
          skinId = tonumber(cfgData[skinKey])
        })
      end
    end
    return
  end
  if giftType == 1 or cfgData.switch_pack and cfgData.switch_pack == 1 then
    local switchData = split(cfgData.switch_id, ",")
    local numData = split(cfgData.switch_id_num, ",")
    local tagData = split(cfgData.switch_tag, ",")
    local skinData = split(cfgData.switch_skin, ",")
    for k, v in ipairs(switchData) do
      table.insert(newData.propData, {
        propId = tonumber(v),
        num = tonumber(numData[k]),
        cost = 0,
        flag = tonumber(tagData[k]),
        skinId = tonumber(skinData[k])
      })
    end
    if cfgData.Progress then
      local framemetsData = split(cfgData.Progress, ",")
      for key, v in ipairs(framemetsData) do
        table.insert(newData.Progress, key, v)
      end
    end
    if cfgData.switch_id then
      local itemIdData = split(cfgData.switch_id, ",")
      for key, v in ipairs(itemIdData) do
        table.insert(newData.switchId, key, tonumber(v))
      end
    end
    if cfgData.switch_id_num then
      local itemIdNumData = split(cfgData.switch_id_num, ",")
      for key, v in ipairs(itemIdNumData) do
        table.insert(newData.switchIdNum, key, tonumber(v))
      end
    end
    if cfgData.probability then
      local itemIdNumData = split(cfgData.probability, ",")
      for key, v in ipairs(itemIdNumData) do
        table.insert(newData.probability, key, tonumber(v))
      end
    end
    return
  end
  if giftType == 2 then
    for i = 1, MAX_GIFT_ITEM do
      local contentKey = "Content" .. i
      local numKey = "Num" .. i
      local oriKey = "Ori" .. i
      local skinKey = "Skin" .. i
      local sliderCfg = split(cfgData[string.format("Sel_configs%d", i)], ",") or {}
      if cfgData[contentKey] and cfgData[numKey] and cfgData[oriKey] and tonumber(cfgData[contentKey]) and tonumber(cfgData[numKey]) and tonumber(cfgData[oriKey]) then
        table.insert(newData.propData, {
          propId = tonumber(cfgData[contentKey]),
          num = tonumber(cfgData[numKey]),
          cost = tonumber(cfgData[oriKey]),
          skinId = tonumber(cfgData[skinKey]),
          min = tonumber(sliderCfg[1]) or 0,
          max = tonumber(sliderCfg[2]) or 0
        })
      end
    end
    return
  end
end

function ShopConfig:InitGiftConfig()
  if not (self.serverCfg and ns_gift_config) or not ns_gift_config.gift then
    return
  end
  local giftData = ns_gift_config.gift
  print("giftData is ", ns_gift_config.gift)
  local giftDataList = {}
  if giftData then
    for _, v in pairs(giftData) do
      local data = {}
      data.title = v.title
      data.title_1 = v.title_1
      data.title_2 = v.title_2
      data.title_3 = v.title_3
      data.title_4 = v.title_4
      data.title_5 = v.title_5
      data.title_6 = v.title_6
      data.title_7 = v.title_7
      data.title_8 = v.title_8
      data.title_9 = v.title_9
      data.title_10 = v.title_10
      data.title_11 = v.title_11
      data.title_12 = v.title_12
      data.title_13 = v.title_13
      data.title_14 = v.title_14
      data.title_15 = v.title_15
      data.title_16 = v.title_16
      data.Condition1 = v.Condition1
      data.Condition2 = v.Condition2
      data.Condition3 = v.Condition3
      data.Condition4 = v.Condition4
      data.Condition5 = v.Condition5
      data.Condition6 = v.Condition6
      data.Condition7 = v.Condition7
      data.iconUrl = v.Cover
      data.ID = tonumber(v.ID) or 1
      data.price = tonumber(v.Cost) or 100
      data.tag = tonumber(v.tag) or 0
      data.ad = tonumber(v.Ads) or 0
      data.discount = tonumber(v.Discount) or 1
      data.beginTime = tonumber(v.BeginTime) or 0
      data.endTime = tonumber(v.EndTime) or 0
      data.limitStatus = tonumber(v.Limit) or 0
      data.limitCount = tonumber(v.Limit) or 0
      data.refreshType = tonumber(v.RefreshType) or 0
      data.refreshDays = tonumber(v.Refreshtime) or 0
      data.costType = tonumber(v.CostType) or 1
      data.itemID = tonumber(v.ItemID) or 1
      data.order = tonumber(v.Order) or 0
      data.isOwned = false
      data.isDisc = false
      data.refreshTime = 0
      data.buyTime = 0
      data.switch_pack = v.switch_pack
      data.Homelevel = v.Homelevel
      data.gift = v.gift
      data.Beitem = v.Beitem
      data.buy_can_add = v.buy_can_add
      data.buy_add = v.buy_add
      data.propData = {}
      data.GiftType = v.GiftType
      data.desc = v.desc
      data.Progress = {}
      data.switchId = {}
      data.switchIdNum = {}
      data.probability = {}
      data.islucky = v.is_lucky or 0
      data.award_skin = v.award_skin
      self:OrganizePropData(data, v, data.GiftType)
      table.insert(giftDataList, data)
    end
  end
  if not self.serverCfg.giftConfig then
    self.serverCfg.giftConfig = {}
  end
  self.serverCfg.giftConfig.giftDataList = giftDataList
end

function ShopConfig:InitAdvertSwitchConfig()
  if not (self.serverCfg and ns_minidian_config) or not ns_minidian_config.Advert then
    return
  end
  self.serverCfg.advertCfg = {}
  self.serverCfg.advertCfg.redDay = ns_minidian_config.RedDay or 0
  self.serverCfg.advertCfg.Display_weight = ns_minidian_config.Display_weight
  local apiId = GetClientInfo():getApiId()
  local advertApiId = false
  if ns_minidian_config.minidian_shop then
    local skinPartDefs = ns_minidian_config.minidian_shop
    for key, value in ipairs(skinPartDefs) do
      local condition = 0
      if value.ApiId then
        local t = type(value.ApiId)
        if t == "number" then
          if value.ApiId == apiId then
            advertApiId = true
          end
        elseif t == "string" then
          local temps = loadstring("return {" .. value.ApiId .. "}")()
          for key, value1 in ipairs(temps) do
            if tonumber(value1) == apiId then
              advertApiId = true
            end
          end
        end
      end
      if advertApiId then
        break
      end
    end
  end
  local isConformingVersion = false
  if ns_minidian_config.CltVersion then
    local clientVersion = GetClientInfo():GetClientVersion()
    local ver = GetClientInfo():clientVersionFromStr(ns_minidian_config.CltVersion)
    if clientVersion >= ver then
      isConformingVersion = true
    end
  end
  local newVersionLimit = false
  if check_apiid_ver_conditions(ns_minidian_config) then
    newVersionLimit = true
  end
  if isConformingVersion and advertApiId and newVersionLimit then
    self.serverCfg.advertCfg.advert = ns_minidian_config.Advert or 0
  else
    self.serverCfg.advertCfg.advert = 0
  end
  self:InitPointSkinConfig()
  local advertCfg = GetInst("ShopConfig"):GetCfgByKey("advertCfg")
  if not (advertCfg and advertCfg.advert) or advertCfg.advert ~= 1 then
    NewRedDotMgr:CancelRedDotItem(NewRedDotConst.E_DataType.Adsdraw)
    NewRedDotMgr:RefreshRedDot(NewRedDotConst.E_DataType.Adsdraw)
    NewRedDotMgr:CancelRedDotItem(NewRedDotConst.E_DataType.Adsshop)
    NewRedDotMgr:RefreshRedDot(NewRedDotConst.E_DataType.Adsshop)
  end
end

function ShopConfig:InitNewMiniDianWelfareShopConfig()
  if not self.serverCfg or not ns_minidian_lottery_config then
    print("error: not self.serverCfg or not ns_minidian_lottery_config!")
    return
  end
  local data = ns_minidian_lottery_config
  if not self.serverCfg.newMinidianLotteryCfg then
    self.serverCfg.newMinidianLotteryCfg = {}
  end
  self.serverCfg.newMinidianLotteryCfg.welfare_weight = data.welfare_weight or 0
  self.serverCfg.newMinidianLotteryCfg.red_spot = data.red_spot or 0
end

function ShopConfig:InitNewMiniDianTaskAwardConfig()
  if not self.serverCfg or not ns_minidian_lottery_config then
    print("error: not self.serverCfg or not ns_minidian_lottery_config!")
    return
  end
  if not ns_minidian_lottery_config.shop_lottery_cfg then
    print("error:  ns_minidian_lottery_config.shop_lottery_cfg!")
    return
  end
  local progressCfg = ns_minidian_lottery_config.shop_lottery_cfg.progress
  if not progressCfg then
    print("error: not ns_minidian_lottery_config.progress!")
    return
  end
  if not progressCfg.base or type(progressCfg.base) ~= "table" then
    print("error: not ns_minidian_lottery_config.progress.base or type(ns_minidian_lottery_config.progress.base) ~= \"table\"!")
    return
  end
  if not progressCfg.award then
    print("error: not ns_minidian_lottery_config.progress.award!")
    return
  end
  if not self.serverCfg.newMinidianLotteryCfg then
    self.serverCfg.newMinidianLotteryCfg = {}
  end
  local task
  for k, v in pairs(progressCfg.base) do
    local now = getServerNow()
    if now >= v.start_time and now < v.end_time then
      local cfgIndex = v.conf
      local taskCfg = progressCfg.conf[cfgIndex]
      task = {}
      task.start_time = v.start_time
      task.end_time = v.end_time
      task.opentype = taskCfg.opentype
      task.taskAwardList = {}
      for i = 1, #taskCfg.award do
        local taskInfo = taskCfg.award[i]
        if taskInfo then
          if not task.taskAwardList[i] then
            task.taskAwardList[i] = {}
          end
          task.taskAwardList[i].needNum = taskInfo[1]
          task.taskAwardList[i].awardid = taskInfo[2]
          task.taskAwardList[i].index = k
        end
      end
      break
    end
  end
  if not task then
    print("error: InitNewMiniDianTaskAwardConfig! available task is empty!")
    return
  end
  task.awardDef = progressCfg.award
  self.serverCfg.newMinidianLotteryCfg.taskCfg = task
end

function ShopConfig:InitNewMiniDianLotteryConfig()
  if not self.serverCfg or not ns_minidian_lottery_config then
    print("error: not self.serverCfg or not ns_minidian_lottery_config!")
    return
  end
  if not ns_minidian_lottery_config.shop_lottery_cfg then
    print("error:  ns_minidian_lottery_config.shop_lottery_cfg2!")
    return
  end
  local lotteryCfg = ns_minidian_lottery_config.shop_lottery_cfg.lottery
  if not lotteryCfg then
    print("error: not ns_minidian_lottery_config.lottery!")
    return
  end
  if not lotteryCfg.base then
    print("error: not ns_minidian_lottery_config.lottery.base!")
    return
  end
  if not self.serverCfg.newMinidianLotteryCfg then
    self.serverCfg.newMinidianLotteryCfg = {}
  end
  local lottery
  for k, v in pairs(lotteryCfg.base) do
    local now = getServerNow()
    if now >= v.start_time and now < v.end_time then
      lottery = {}
      lottery.start_time = v.start_time
      lottery.end_time = v.end_time
      lottery.choose_start_time = v.choose_start_time
      lottery.choose_end_time = v.choose_end_time
      lottery.awardList = v.award
      lottery.chooseAwardList = v.choose
      lottery.buy1Cost = v.one_cost
      lottery.buy10Cost = v.ten_cost
      lottery.choose_cost = v.choose_cost
      lottery.default_choose = v.default_choose
      break
    end
  end
  if not lottery then
    print("error: InitNewMiniDianLotteryConfig! available task is empty!")
    return
  end
  lottery.rewardDef = lotteryCfg.award
  lottery.chooseRewardDef = lotteryCfg.choose
  lottery.awardDef = lotteryCfg.award
  lottery.chooseAwardDef = lotteryCfg.choose
  self.serverCfg.newMinidianLotteryCfg.lottery = lottery
end

function ShopConfig:GetNewMiniDianLotteryConfig()
  return self.serverCfg.newMinidianLotteryCfg or {}
end

function ShopConfig:InitPointSkinConfig()
  if not ns_shop_config2 or not ns_shop_config2.shop_point then
    return
  end
  local pointSkinCfg = ns_shop_config2.shop_point
  if self.serverCfg.advertCfg.advert == 0 then
    self.pointSkinCfg = {}
    return
  end
  local apiId = GetClientInfo():getApiId()
  local list = {}
  for key, value in pairs(pointSkinCfg) do
    if value.apiids then
      local t = type(value.apiids)
      if t == "number" then
        if value.apiids == apiId then
          list[value.skinid] = value
        end
      elseif t == "string" then
        local temps = loadstring("return {" .. value.apiids .. "}")()
        for key, value1 in pairs(temps) do
          if tonumber(value1) == apiId then
            list[value.skinid] = value
          end
        end
      elseif t == "table" then
        for k, v in pairs(value.apiids) do
          if v == apiId then
            list[value.skinid] = value
          end
        end
      end
    end
  end
  self.pointSkinCfg = list
end

function ShopConfig:isShowMiniPoint()
  if GetClientInfo():isPC() then
    return false
  end
  if not ns_shop_config2 or not ns_shop_config2.minidian_btn then
    return false
  end
  if type(ns_shop_config2.minidian_btn.MiniPointIcon) == "number" and ns_shop_config2.minidian_btn.MiniPointIcon ~= 1 then
    return false
  end
  local apiId = tostring(GetClientInfo():getApiId())
  local apiIds = split(ns_shop_config2.minidian_btn.ApiId, ",")
  if apiIds ~= nil then
    if not is_include(apiId, apiIds) then
      return false
    end
  elseif apiId ~= ns_shop_config2.minidian_btn.ApiId then
    return false
  end
  local lang = tostring(get_game_lang())
  local languages = split(ns_shop_config2.minidian_btn.langs, ",")
  if languages ~= nil then
    if not is_include(lang, languages) then
      return false
    end
  elseif nns_shop_config2.minidian_btn.langs ~= lang then
    return false
  end
  local version_max, version_min
  ns_shop_config2.minidian_btn.version_max = nil
  if ns_shop_config2.minidian_btn.version_max then
    version_max = GetClientInfo():clientVersionFromStr(ns_shop_config2.minidian_btn.version_max)
  end
  if ns_shop_config2.minidian_btn.version_min then
    version_min = GetClientInfo():clientVersionFromStr(ns_shop_config2.minidian_btn.version_min)
  end
  local version_now = GetClientInfo():GetClientVersion()
  if version_max and version_max < version_now or version_min and version_min > version_now then
    return false
  end
  return true
end

local test_Store_tag_order = {
  {
    tag_order = {
      "3",
      "1",
      "7",
      "4",
      "11",
      "5",
      "6",
      "8",
      "10",
      "9"
    },
    child_order = {
      [3] = {
        302,
        301,
        303
      },
      [6] = {
        602,
        601,
        603
      },
      [7] = {701, 702},
      [8] = {802, 801},
      [11] = {
        1101,
        1102,
        1103
      }
    },
    version_max = "1.9.0"
  }
}

function ShopConfig:GetStoreTagOrder()
  if ns_shop_config2 and ns_shop_config2.Store_tag_order then
    local orderConfig = ns_shop_config2.Store_tag_order
    print("ShopConfig:GetStoreTagOrder Store_tag_order=", orderConfig)
    for k, v in ipairs(orderConfig) do
      if check_apiid_ver_conditions_shop(v) then
        print("ShopConfig:GetStoreTagOrder choose tag_order = ", v.tag_order)
        return v
      end
    end
  end
  return nil
end

function ShopConfig:GetStoreTagOrderDefault()
  local defaultConfig = {
    tag_order = {
      3,
      1,
      7,
      4,
      6,
      8,
      5,
      10,
      11
    },
    child_order = {
      [3] = {
        301,
        302,
        303
      },
      [6] = {
        601,
        602,
        603
      },
      [11] = {
        1101,
        1102,
        1103
      },
      [8] = {801, 802},
      [7] = {701, 702}
    }
  }
  return defaultConfig
end

function ShopConfig:isShowAdvertRedPoint()
  if not (self.serverCfg and self.serverCfg.advertCfg) or not self.serverCfg.advertCfg.redDay then
    return false
  end
  if type(self.serverCfg.advertCfg.redDay) == "number" then
    if self.serverCfg.advertCfg.redDay <= 0 then
      return false
    end
    local time = os.time()
    local lastRedShowTime = getkv("ShopAdvertRedTime")
    if lastRedShowTime == nil then
      local year_r = tonumber(os.date("%Y", time))
      local month_r = tonumber(os.date("%m", time))
      local day_r = tonumber(os.date("%d", time))
      local saveTime = os.time({
        day = day_r,
        month = month_r,
        year = year_r,
        hour = 0,
        minute = 0,
        second = 0
      })
      setkv("ShopAdvertRedTime", saveTime)
      return true
    end
    local second = 86400 * self.serverCfg.advertCfg.redDay
    if time > lastRedShowTime + second then
      return true
    end
  end
  return false
end

function ShopConfig:UpdateAdvertRedPointTime()
  local time = os.time()
  local year_r = tonumber(os.date("%Y", time))
  local month_r = tonumber(os.date("%m", time))
  local day_r = tonumber(os.date("%d", time))
  local saveTime = os.time({
    day = day_r,
    month = month_r,
    year = year_r,
    hour = 0,
    minute = 0,
    second = 0
  })
  setkv("ShopAdvertRedTime", saveTime)
end

function ShopConfig:isShowRoleRedPoint()
  if ns_shop_config2 and ns_shop_config2.PieceRedDay then
    local redday = ns_shop_config2.PieceRedDay
    if type(redday) == "number" and 0 < redday then
      local time = os.time()
      local second = 86400
      local lastRedShowTime = getkv("ShopRoleRedTime")
      if lastRedShowTime == nil then
        local time = os.time() - second * redday
        self:UpdateRoleRedPointTime(time)
        return true
      elseif time > lastRedShowTime + second * redday then
        return true
      end
    end
  end
  return false
end

function ShopConfig:UpdateRoleRedPointTime(time)
  local time = time or os.time()
  local year_r = tonumber(os.date("%Y", time))
  local month_r = tonumber(os.date("%m", time))
  local day_r = tonumber(os.date("%d", time))
  local saveTime = os.time({
    day = day_r,
    month = month_r,
    year = year_r,
    hour = 0,
    minute = 0,
    second = 0
  })
  setkv("ShopRoleRedTime", saveTime)
end

function ShopConfig:InitAvatarVIPConfig()
  if not self.serverCfg then
    return
  end
  self.serverCfg.avatarVIPCfg = ns_shop_config2.avatar_vip_cfg
end

function ShopConfig:IsShowAvatarVIPRenew()
  if self.serverCfg.avatarVIPCfg and self.serverCfg.avatarVIPCfg.AvatarVIP_Renew == 1 then
    local lastAvatarVIPRenewTime = getkv("AvatarVIPRenewTime")
    if lastAvatarVIPRenewTime == nil then
      return true
    else
      local curDate = os.date("*t")
      local lastDate = os.date("*t", lastAvatarVIPRenewTime)
      if curDate.year == lastDate.year and curDate.month == lastDate.month and curDate.day > lastDate.day or curDate.year == lastDate.year and curDate.month > lastDate.month or curDate.year > lastDate.year then
        return true
      end
    end
  end
  return false
end

function ShopConfig:GetAvatarVIPRenewCost()
  return self.serverCfg.avatarVIPCfg and self.serverCfg.avatarVIPCfg.AvatarVIP_cost or 300
end

function ShopConfig:IsAvatarVIPUse(avatarType, avatarID, costType)
  if self.serverCfg.avatarVIPCfg and self.serverCfg.avatarVIPCfg.notAvailable_Avatar_type then
    for _, typ in ipairs(self.serverCfg.avatarVIPCfg.notAvailable_Avatar_type) do
      if avatarType == typ then
        return false
      end
    end
  end
  if self.serverCfg.avatarVIPCfg and self.serverCfg.avatarVIPCfg.notAvailable_Avatar_ID then
    for _, id in ipairs(self.serverCfg.avatarVIPCfg.notAvailable_Avatar_ID) do
      if avatarID == id then
        return false
      end
    end
  end
  if not costType or costType ~= 2 then
    return false
  end
  return true
end

function ShopConfig:CheckAvatarVIPInApiidsAndVersion()
  if self.serverCfg and self.serverCfg.avatarVIPCfg then
    if self.serverCfg.avatarVIPCfg.AvatarVIP_Apiids and #self.serverCfg.avatarVIPCfg.AvatarVIP_Apiids > 0 then
      local curApiId, isHave = GetClientInfo():getApiId(), false
      for _, apiId in ipairs(self.serverCfg.avatarVIPCfg.AvatarVIP_Apiids) do
        if curApiId == apiId then
          isHave = true
          break
        end
      end
      if not isHave then
        return false
      end
    end
    if self.serverCfg.avatarVIPCfg.AvatarVIP_version_min then
      local curVersion = GetClientInfo():GetClientVersion()
      local version_min = GetClientInfo():clientVersionFromStr(self.serverCfg.avatarVIPCfg.AvatarVIP_version_min)
      if curVersion < version_min then
        return false
      end
    end
  end
  return true
end

function ShopConfig:CommonCheckRedPointCanShowByKey(RedPoint_Key, redDay)
  print("CommonCheckRedPointCanShowByKey: RedPoint_Key:", RedPoint_Key, ", redDay:", redDay)
  if redDay and tonumber(redDay) > 0 then
    local time = os.time()
    local lastRedShowTime = getkv(RedPoint_Key)
    if lastRedShowTime == nil then
      local time = os.time() - 86400 * redDay
      self:CommonSaveRedPointTimeByKey(RedPoint_Key, time)
      return true
    elseif time > lastRedShowTime + 86400 * redDay then
      return true
    end
  end
  return false
end

function ShopConfig:CommonSaveRedPointTimeByKey(RedPoint_Key, time)
  local time = time or os.time()
  print("CommonSaveRedPointTimeByKey: RedPoint_Key = ", RedPoint_Key, ", time = ", time)
  setkv(RedPoint_Key, time)
end

function ShopConfig:CommonSaveRedPointKeyByLogin(RedPoint_LoginKey, nFirst)
  setkv(RedPoint_LoginKey, nFirst)
end

function ShopConfig:CommonCheckRedPointCanShowKeyBylogin(RedPoint_LoginKey)
  local nFirst = getkv(RedPoint_LoginKey)
  if tonumber(nFirst) == 0 then
    return true
  end
  return false
end

function ShopConfig:CommonCheckRedPointCanShow(isMainPageBtn, tabIndex)
  print("CommonCheckRedPointCanShow: tabIndex = ", tabIndex)
  if ns_treasure_chest_config == nil or ns_shop_config2 == nil then
    return false
  end
  local redDay = 0
  local RedPoint_Key
  if isMainPageBtn then
    redDay = ns_shop_config2.ShopRedDay or 0
    RedPoint_Key = "RedPoint_MainPageShopBtn"
  else
    local cfg = {
      [1] = {
        redDay = 0,
        RedPoint_Key = "ShowRedPoint_Recommend"
      },
      [10] = {
        redDay = ns_treasure_chest_config.RedDay or 0,
        RedPoint_Key = "ShowRedPoint_ND"
      },
      [2] = {
        redDay = ns_shop_config2.DressRedDay or 0,
        RedPoint_Key = "ShowRedPoint_Dress"
      },
      [3] = {
        redDay = ns_shop_config2.AvatarRedDay or 0,
        RedPoint_Key = "ShowRedPoint_Avator"
      },
      [4] = {
        redDay = ns_shop_config2.PieceRedDay,
        RedPoint_Key = "ShowRedPoint_Piece"
      },
      [7] = {
        redDay = ns_shop_config2.RechargeRedDay or 0,
        RedPoint_Key = "ShowRedPoint_Recharge"
      },
      [12] = {
        redDay = ns_shop_config2.SaleRedDay or 0,
        RedPoint_Key = "ShowRedPoint_Sale"
      }
    }
    if cfg[tabIndex] then
      redDay = cfg[tabIndex].redDay
      RedPoint_Key = cfg[tabIndex].RedPoint_Key
    else
      return
    end
  end
  if redDay and 0 < redDay and RedPoint_Key then
    local canshow = self:CommonCheckRedPointCanShowByKey(RedPoint_Key, redDay)
    return canshow
  end
  return false
end

function ShopConfig:CommonSaveRedPointTime(isMainPageBtn, tabIndex, time)
  local RedPoint_Key
  if isMainPageBtn then
    RedPoint_Key = "RedPoint_MainPageShopBtn"
  else
    cfg = {
      [1] = "ShowRedPoint_Recommend",
      [10] = "ShowRedPoint_ND",
      [2] = "ShowRedPoint_Dress",
      [3] = "ShowRedPoint_Avator",
      [4] = "ShowRedPoint_Piece",
      [7] = "ShowRedPoint_Recharge",
      [12] = "ShowRedPoint_Sale"
    }
    RedPoint_Key = cfg[tabIndex]
  end
  if RedPoint_Key then
    self:CommonSaveRedPointTimeByKey(RedPoint_Key, time)
  end
end

function ShopConfig:AddNoviceWelfareSkin()
  local skinTags = self:GetCfgByKey("skinTags")
  local isnovice = 0
  local ishasSkinlimitDiscount = false
  if MiniLobby_IsNoviceWelfare then
    isnovice, ishasSkinlimitDiscount = MiniLobby_IsNoviceWelfare()
  end
  self.limitSkin = {}
  if ishasSkinlimitDiscount then
    local skin_discount = ns_shop_config2.newplay_welfare.skin_discount
    if skin_discount then
      local startTime = 0
      local endTime = 0
      local createTime = AccountManager.get_account_create_time and AccountManager:get_account_create_time() or 0
      if isnovice == 1 then
        local cDateCurrectTime = os.date("*t", MiniLobby_NoviceWelfare_GetStartTime())
        if cDateCurrectTime then
          startTime = os.time({
            year = cDateCurrectTime.year,
            month = cDateCurrectTime.month,
            day = cDateCurrectTime.day,
            hour = 0,
            min = 0,
            sec = 0
          })
        end
      elseif isnovice == 2 then
        local cDateCurrectTime = os.date("*t", createTime)
        if cDateCurrectTime then
          startTime = os.time({
            year = cDateCurrectTime.year,
            month = cDateCurrectTime.month,
            day = cDateCurrectTime.day,
            hour = 0,
            min = 0,
            sec = 0
          })
        end
      end
      local curTime = AccountManager:getSvrTime()
      for i = 1, #skin_discount do
        endTime = startTime + skin_discount[i][3] * 86400
        local leftTime = endTime - curTime
        if 0 < leftTime then
          table.insert(self.limitSkin, skin_discount[i][1])
        end
      end
      local skinlimit = {
        title = ns_shop_config2.newplay_welfare.tag_title,
        id = self.limitSkin
      }
      table.insert(skinTags, 1, skinlimit)
    end
  end
  return skinTags, ishasSkinlimitDiscount
end

function ShopConfig:ResetSkinData_NoviceWelfareExpire()
  self.limitSkin = {}
  if ns_shop_config2 and ns_shop_config2.shop_recommend and self.serverCfg then
    self.serverCfg.skinTags = ns_shop_config2.shop_recommend.skinTags
  end
  self:InitScreenSkinTags()
end

function ShopConfig:GetGiftConfig()
  return self.serverCfg.giftConfig.giftDataList or {}
end

function ShopConfig:IsOpenRealNameSubscription()
  local isOpenRealName = false
  if ns_version.BusinessRealNameSwitch then
    local subscribeConfig = ns_version.BusinessRealNameSwitch.Subscription
    local realname = subscribeConfig.realname or 0
    local startTime = YMDToTimestamp1(subscribeConfig.startime) or 0
    local endTime = YMDToTimestamp1(subscribeConfig.endtime) or 0
    if startTime < getServerNow() and endTime > getServerNow() and FunctionLimitClass:IsIncludeCity(subscribeConfig) and check_apiid_ver_conditions(subscribeConfig) and realname == 1 then
      isOpenRealName = true
    end
  end
  return isOpenRealName
end

function ShopConfig:IsOpenRealNameAskFor(cfgName)
  if not cfgName then
    return false
  end
  local isOpenRealName = false
  if ns_version.BusinessRealNameSwitch then
    local cfg = ns_version.BusinessRealNameSwitch[cfgName]
    if cfg then
      local realname = cfg.realname or 0
      local startTime = YMDToTimestamp1(cfg.startime) or 0
      local endTime = YMDToTimestamp1(cfg.endtime) or 0
      if startTime < getServerNow() and endTime > getServerNow() and FunctionLimitClass:IsIncludeCity(cfg) and check_apiid_ver_conditions(cfg) and realname == 1 then
        isOpenRealName = true
      end
    end
  end
  return isOpenRealName
end

function ShopConfig:SetSubTabGashaponRedPointStatus(nFirst)
  self:CommonSaveRedPointKeyByLogin("ShowSubTabGashaponRedPoint_MountsMall", nFirst)
  self:CommonSaveRedPointKeyByLogin("ShowSubTabGashaponRedPoint_Cheap", nFirst)
  self:CommonSaveRedPointKeyByLogin("ShowSubTabGashaponRedPoint_Expensive", nFirst)
end

function ShopConfig:GetSubTabGashaponRedPointData(tabIndex)
  self.TabGashaponCfg = self.TabGashaponCfg or {
    [15] = {
      costItemId = 10012,
      RedPoint_KeyLogin = "ShowSubTabGashaponRedPoint_MountsMall"
    },
    [19] = {
      costItemId = 10010,
      RedPoint_KeyLogin = "ShowSubTabGashaponRedPoint_Cheap"
    },
    [20] = {
      costItemId = 10040,
      RedPoint_KeyLogin = "ShowSubTabGashaponRedPoint_Expensive"
    }
  }
  return self.TabGashaponCfg[tabIndex]
end

function ShopConfig:SubTabGashaponRedPointCanShow(data)
  local RedPoint_KeyLogin = data.RedPoint_KeyLogin
  local itemId = data.costItemId
  local itemNum = AccountManager:getAccountData():getAccountItemNum(itemId)
  local isFirst = self:CommonCheckRedPointCanShowKeyBylogin(RedPoint_KeyLogin)
  if 0 < itemNum and isFirst and if_show_shop_subTabGashapon() then
    return true
  end
  local hasFreeGashon = GetInst("GashponManger"):CanGetFreeGashpon()
  if hasFreeGashon and RedPoint_KeyLogin == "ShowSubTabGashaponRedPoint_Cheap" then
    return true
  end
  local cheapTimes, expensiveTimes = GetInst("GashponManger"):GetCumulativeRewardTiems()
  if 0 < cheapTimes and RedPoint_KeyLogin == "ShowSubTabGashaponRedPoint_Cheap" then
    return true
  elseif 0 < expensiveTimes and RedPoint_KeyLogin == "ShowSubTabGashaponRedPoint_Expensive" then
    return true
  end
  return false
end
