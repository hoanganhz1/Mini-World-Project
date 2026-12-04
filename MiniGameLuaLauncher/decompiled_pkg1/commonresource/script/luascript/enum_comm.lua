local enum_comm = {
  Developer = {
    TagType = {
      None = 1,
      Hot = 2,
      New = 3,
      Recommend = 4,
      Popular = 5,
      Timelimit = 6,
      Discount = 7
    },
    CurrencyType = {
      Money = 1,
      Coin = 2,
      MiniPoint = 3,
      MiniPointAndMiniCoin = 4
    },
    PassPortItemID = 10113,
    ShopNormalGroupID = 7
  },
  homechest = {GolderFruitUIIndex = 100},
  smscodetype = {
    bindphone = 1,
    unbindphone = 2,
    safelogin = 3,
    setsafestate = 4,
    passwd = 5,
    uploadmap = 6,
    getbackuin = 7,
    lookdevice = 8,
    write_off = 9
  },
  smsTemplateid = {
    bindphone = 607797,
    unbindphone = 892451,
    safelogin = 461053,
    setsafestate = 478582,
    passwd = 489165,
    uploadmap = 604458,
    phonelogin = 1107762,
    phonereg = 1107761,
    lookdevice = 1405543,
    write_off = 1740027
  },
  emailcodetype = {
    bindemail = 1,
    unbindemail = 2,
    safelogin = 3,
    setsafestate = 4,
    passwd = 5,
    uploadmap = 6,
    getbackuin = 7,
    lookdevice = 8,
    write_off = 9
  },
  identityauth = {
    idtype = {
      idcard = 1,
      armyman = 2,
      hkmopermit = 3,
      passport = 4,
      other = 5
    }
  },
  email_comm_type = {
    normal = 0,
    sendpresent = 1,
    renameresult = 2,
    wantgift = 3,
    sharewantgift = 4,
    InvitationToEvaluate = 5,
    giveLikePush = 6,
    attentionCommentMap = 7,
    atPush = 8,
    newComment = 9,
    weaponskin = 10,
    vipcard_present = 11,
    vipcard_demand = 12,
    XQlabelresult = 13,
    weeklyreport = 14,
    feedback = 15,
    workSpace = 20,
    demandItem = 21,
    sendItem = 22,
    demandItemReplay = 23,
    mapReportResult = 24,
    sendFriendGift = 25,
    sendRedPocket = 26
  },
  Present = {
    Limit = {
      DAY_MAX_TIMES = 20,
      TARGET_MAX_TIMES = 5,
      CHESTTREE_LEVEL_LIMIT = 0
    }
  },
  FriendGiftType = {
    NULL = 0,
    SKIN = 1,
    CUSTOM_SKIN = 2,
    ITEM_SHOP = 3,
    LOTTERT_GIFT = 4,
    WEAPON_SKIN = 5,
    VIPCARD = 6,
    SPRAY_PAINT = 7,
    ITEM_SPEC = 8,
    ACTION = 9
  },
  ResCenter = {
    ResType = {
      CUSTOM_MODEL_TYPE = 1,
      ANIMATION_TYPE = 2,
      BLUE_PRINT_TYPE = 3,
      MECHANICAL_TYPE = 4,
      TEXTURE_TYPE = 5,
      EFFECT_TYPE = 6,
      SOUND_TYPE = 7,
      PROGRAM_TYPE = 8
    },
    MotionFrom = {
      AR_CAPTURE = 1,
      CUSTOM_MODEL = 2,
      OFFICIAL = 3
    }
  },
  MotionType = {
    CUSTOM = 0,
    STAND = 1,
    RUN = 2,
    SIT_DOWN = 3,
    LIE_DOWN = 4,
    SWIMMING = 5,
    ATTACK = 6,
    DIE = 7,
    BEAR_ATTACK = 8,
    SAY_HELLO = 9,
    THINK_DOWN = 10,
    WEEP = 11,
    GET_ANGRY = 12,
    STRETCH_ONESELF = 13,
    VICTORY = 14,
    THANKS = 15,
    LEISURE_ACTION = 16,
    FALL_GROUND = 17,
    POSE = 18,
    TRANSFER = 19
  },
  Rename = {
    NULL = 0,
    SUCCESS = 1,
    FAILED = 2,
    REVIEWING = 3
  },
  Business = {NULL = 0, SUBSCRIBE_MINIB = 1},
  shop_standby_type1 = {
    from1 = 1,
    from2 = 2,
    from3 = 3,
    from4 = 4,
    from5 = 5,
    from6 = 6,
    from7 = 7,
    from8 = 8
  },
  shop_standby_type2 = {
    from1 = 1,
    from2 = 2,
    from3 = 3,
    from4 = 4,
    from5 = 5,
    from6 = 6,
    from7 = 7,
    from8 = 8
  },
  SensitiveWords_Replace = {
    mood = "mood",
    mapcomment = "mapcomment",
    dynamics = "dynamics",
    dynamicscomment = "dynamicscomment",
    maprecommendation = "maprecommendation",
    driftbottle = "driftbottle"
  }
}
local vk

function vk(t)
  if type(t) == "table" then
    local tt = {}
    for k, v in pairs(t) do
      if type(v) == "table" then
        tt[k] = vk(v)
      else
        tt[v] = k
      end
    end
    return tt
  else
    return t
  end
end

if table.merge then
  table.merge(enum_comm, vk(enum_comm))
end
_G.g_enum_comm = enum_comm
return enum_comm
