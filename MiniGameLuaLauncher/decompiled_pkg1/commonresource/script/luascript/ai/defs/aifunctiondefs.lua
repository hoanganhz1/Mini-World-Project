local AIFunctionDefs = Class("AIFunctionDefs")
local instance

function AIFunctionDefsGetDefByKey(key)
  return GetInst("AIFunctionDefs"):GetDefByKey(key)
end

function AIFunctionDefs:GetInst()
  if instance == nil then
    instance = ClassList.AIFunctionDefs.instance()
  end
  return instance
end

function AIFunctionDefs:Init()
  self.define = {
    plantTreeRangeWithWorkpos = 7,
    plantTreeRangeWithoutWorkpos = 16,
    plantCropsRangeWithWorkpos = 4,
    plantCropsRangeWithoutWorkpos = 16,
    interactDisToActor = 2,
    interactDisToBlock = 3,
    interactDisToItem = 4,
    searchRange = 16,
    dropRange = 8,
    pickDis = 2,
    oncePatrolTime = 100,
    workRange = 32,
    bpWorkRange = 100,
    guardStrollRange = 10,
    guardStrollPlayerAroundRange = 2,
    villageRange = 32,
    villageStoreRange = 11,
    longRangeAttackSearch = 16,
    StrollRange = 10,
    StrollLimitRange = 7,
    rangeType = {
      none = 0,
      work = 1,
      village = 2,
      villageStore = 3,
      view = 4,
      bpWork = 5
    },
    compareType = {
      none = 0,
      less = 1,
      equal = 2,
      more = 3,
      lessEqual = 4,
      moreEqual = 5,
      notequal = 6
    },
    judgeType = {
      none = 0,
      sleepTime = 1,
      isSleeping = 2,
      stayUpLateTime = 3,
      isStayUpLate = 4,
      getUpTime = 5,
      fullUp = 6,
      huggerStatus = 7,
      fatigueStatus = 8,
      isDefection = 9,
      professionType = 10,
      professionCount = 11,
      bagItemCount = 12,
      isCooling = 13,
      isHaveBindPoint = 14,
      targetDis = 16,
      isBlockOccupyed = 17,
      disposition = 18,
      favor = 19,
      extremisVal = 20,
      isTamed = 21,
      emptygrid = 22,
      demand = 23,
      foodByTamed = 24,
      hairId = 25,
      hairColor = 26,
      faceId = 27,
      bedBindPos = 28,
      workBindPos = 29,
      hugger = 30,
      speedOfBreakingBlock = 31,
      moveSpeed = 32,
      maxHp = 33,
      curHp = 34,
      shortRangeAttack = 35,
      longRangeAttack = 36,
      shortRangeDefense = 37,
      longRangeDefense = 38,
      modelScale = 39,
      handItem = 40,
      sitstate = 41,
      isBindWithBedPoint = 42,
      isBindWithWorkPoint = 43,
      isBindWithVillagePoint = 44,
      isReachTime = 45,
      isBedBindWithOthers = 46,
      randomValue = 47,
      isInRange = 48,
      isHelperWorking = 49,
      isActorExist = 50,
      handItemType = 51,
      isInWater = 52,
      handItemIsSapling = 53,
      handItemIsCropSeed = 54,
      stayBiome = 55,
      isGuardForPlayer = 56,
      isIceVillage = 57,
      temperature = 58,
      equipItemId = 59,
      cdDuration = 60,
      bufferDuration = 61,
      isFreezing = 62,
      isOtherFreezing = 63,
      value = 100
    },
    valueType = {
      none = 0,
      demand = 1,
      foodByTamed = 2,
      disposition = 3,
      favor = 4,
      hairId = 5,
      hairColor = 6,
      faceId = 7,
      profession = 8,
      bedBindPos = 9,
      workBindPos = 10,
      hugger = 11,
      fullUp = 12,
      huggerStatus = 13,
      getUpTime = 14,
      sleepTime = 15,
      stayUpLateTime = 16,
      isStayUpLate = 17,
      fatigueStatus = 18,
      speedOfBreakingBlock = 19,
      extremisVal = 20,
      isTraitor = 21,
      coolingTime = 22,
      moveSpeed = 23,
      maxHp = 24,
      curHp = 25,
      shortRangeAttack = 26,
      longRangeAttack = 27,
      shortRangeDefense = 28,
      longRangeDefense = 29,
      modelScale = 30,
      loopAction = 31,
      saveCdTick = 32,
      saveBufferTick = 33,
      isHaveWorshipBlock = 34,
      value = 100
    },
    findTargetType = {
      none = 0,
      block = 1,
      actor = 2,
      player = 3
    },
    attackEnemyIds = {
      3101,
      3102,
      3105,
      3107,
      3103,
      3110,
      3112,
      3113,
      3114,
      3115,
      3116,
      3117,
      3118,
      3130,
      3131,
      3132,
      3413,
      3600,
      3107,
      3873,
      3874,
      3875,
      3876,
      3877,
      3872,
      3915
    },
    hunterAttackEnemyIds = {
      3101,
      3102,
      3105,
      3107,
      3103,
      3110,
      3112,
      3113,
      3114,
      3115,
      3116,
      3117,
      3118,
      3130,
      3131,
      3132,
      3413,
      3600,
      3107,
      3873,
      3874,
      3875,
      3876,
      3877,
      3872,
      3400,
      3401,
      3402,
      3403,
      3407,
      3409,
      3910,
      3912,
      3915
    },
    escapeEnemyIds = {
      3101,
      3102,
      3105,
      3107,
      3103,
      3110,
      3112,
      3113,
      3114,
      3115,
      3116,
      3117,
      3118,
      3130,
      3131,
      3132,
      3413,
      3600,
      3107,
      3873,
      3874,
      3875,
      3876,
      3877,
      3872,
      3915
    },
    escapeEnemyBossIds = {3517},
    timeType = {
      none = 0,
      wakeUp = 1,
      offWork = 2,
      sleep = 3,
      stayUpLate = 4,
      work = 5
    },
    playerAnimType = {
      none = 0,
      wave = 1,
      question = 2,
      cry = 3,
      angry = 4,
      stretch = 5,
      success = 6,
      thanks = 7,
      idle = 8,
      fallDown = 9,
      pose = 10
    },
    actorAnimType = {
      none = 0,
      wave = 100140,
      question = 100162,
      hug = 200103,
      stretch = 100163,
      clap = 200106,
      thanks = 100131,
      idle = 100130,
      fallDown = 100157
    },
    foodsList = {},
    toolsList = {
      200,
      201,
      202,
      203,
      204,
      205,
      251,
      254,
      212,
      213,
      214,
      215,
      216,
      217,
      253,
      256,
      229,
      230,
      234,
      236,
      239,
      241,
      11400,
      11404,
      378,
      386,
      380,
      383,
      382,
      579,
      11595,
      11596,
      11601,
      12500,
      12601,
      12602,
      12603,
      12604,
      12503,
      12607,
      332,
      333,
      334,
      335,
      336,
      337,
      338,
      339,
      340,
      341,
      342,
      343,
      11323,
      710,
      12508
    },
    famerToolsList = {
      229,
      230,
      234,
      236,
      239,
      241,
      11400,
      11404
    },
    cutterToolsList = {
      200,
      201,
      202,
      203,
      204,
      205,
      251,
      254,
      212,
      213,
      214,
      215,
      216,
      217,
      253,
      256,
      378,
      386,
      380,
      383,
      382,
      579,
      11595,
      11596,
      11601,
      12500,
      12601,
      12602,
      12603,
      12604,
      12503,
      12607,
      332,
      333,
      334,
      335,
      336,
      337,
      338,
      339,
      340,
      341,
      342,
      343,
      11323
    },
    hunterToolsList = {
      12532,
      12623,
      12516,
      11307,
      12497,
      12710,
      12518,
      11303,
      12516,
      11307,
      12522,
      12530,
      12520,
      12521
    },
    fishermanToolsList = {13621},
    operationType = {
      none = 0,
      add = 1,
      reduce = 2,
      multi = 3,
      division = 4
    },
    interactActionDef = {
      [1] = {
        animID = 100164,
        effectName = "mob_3200_hungery",
        soundName = "npc.hungry"
      },
      [2] = {
        animID = 200202,
        effectName = "mob_3402_1",
        soundName = "ent.3402.sleep"
      },
      [3] = {
        animID = 100163,
        effectName = "",
        soundName = "ent.3421.tired"
      },
      [4] = {
        effectName = "mob_3200_music",
        soundName = "dance",
        bComposeSound = true
      },
      [5] = {
        effectName = "mob_3200_music",
        soundName = "sing",
        bComposeSound = true
      },
      [6] = {
        animID = 100155,
        effectName = "InteractTure",
        soundName = "ent.3233.happy",
        bComposeSound = true,
        faceId = 4
      },
      [7] = {
        animID = 200210,
        effectName = "InteractTure",
        soundName = "ent.3233.applaud",
        bComposeSound = true,
        faceId = 4
      },
      [8] = {
        animID = 200210,
        effectName = "InteractTure",
        soundName = "ent.3233.applaud",
        bComposeSound = true,
        faceId = 4
      },
      [9] = {
        animID = 200213,
        effectName = "",
        soundName = "ent.3200.freeze",
        bComposeSound = true
      },
      [1001] = {
        animID = 200204,
        effectName = "InteractFalse",
        soundName = "refuse",
        bComposeSound = true,
        faceId = 1
      },
      [1002] = {
        animID = 200103,
        effectName = "InteractTure",
        soundName = "happy",
        bComposeSound = true,
        faceId = 1
      },
      [1003] = {
        animID = 200103,
        effectName = "clear_prop",
        soundName = "happy",
        bComposeSound = true,
        faceId = 4
      },
      [1004] = {
        animID = 200159,
        effectName = "anim_100159",
        soundName = "cry",
        bComposeSound = true,
        faceId = 5
      },
      [1005] = {
        animID = 100131,
        effectName = "item_12002_2",
        soundName = "happy",
        bComposeSound = true,
        faceId = 4
      },
      [1006] = {
        animID = 100131,
        effectName = "item_12002_2",
        soundName = "happy",
        bComposeSound = true,
        faceId = 4
      },
      [1007] = {
        animID = 100131,
        effectName = "item_12002_2",
        soundName = "happy",
        bComposeSound = true,
        faceId = 4
      },
      [1008] = {
        animID = 100155,
        effectName = "BUFF_HP_R",
        soundName = "happy",
        bComposeSound = true,
        faceId = 4
      },
      [1009] = {
        animID = 100131,
        effectName = "mob_3110_joint",
        soundName = "happy",
        bComposeSound = true,
        faceId = 4
      },
      [1010] = {
        animID = 100131,
        effectName = "mob_3110_joint",
        soundName = "happy",
        bComposeSound = true,
        faceId = 4
      },
      [1011] = {
        animID = 100131,
        effectName = "mob_3110_joint",
        soundName = "happy",
        bComposeSound = true,
        faceId = 4
      },
      [1012] = {
        animID = 100131,
        effectName = "mob_3110_joint",
        soundName = "happy",
        bComposeSound = true,
        faceId = 4
      }
    },
    hungryReduceDef = {
      destory = 30,
      plant = 30,
      compound = 100,
      beHurt = 360,
      attack = 360,
      swim = 25,
      walk = 5
    },
    itemType = {
      {
        11001,
        11002,
        11003,
        11004
      },
      {
        11022,
        11023,
        11024
      },
      {
        11031,
        11032,
        11033,
        11034
      },
      {
        12001,
        12002,
        12003,
        12004,
        12005,
        11230,
        11569,
        12009,
        12010
      },
      {
        12002,
        12050,
        12281,
        12068
      },
      {
        12502,
        12540,
        12543
      }
    },
    itemTransformList = {
      [12500] = 11405,
      [12601] = 11409,
      [12602] = 11412,
      [12603] = 11411,
      [12604] = 11410,
      [12503] = 11406,
      [12607] = 11408
    },
    changeType = {
      add = 1,
      reduce = 2,
      change = 3
    }
  }
  self:initFoodsList()
end

function AIFunctionDefs:GetItemType(itemId, profession)
  if itemId == 12002 then
    if profession == 4 or profession == 6 then
      return 5
    else
      return 4
    end
  else
    local itemTypes = AIFunctionDefsGetDefByKey("itemType")
    for i = 1, #itemTypes do
      local aItemType = itemTypes[i]
      local isFind = false
      for j = 1, #aItemType do
        local aItemId = aItemType[j]
        if aItemId == itemId then
          isFind = true
          break
        end
      end
      if isFind then
        return i
      end
    end
  end
  return 0
end

function AIFunctionDefs:GetToolCfg(itemtype)
  local datas = AIFunctionDefsGetDefByKey("itemType")
  if not datas then
    return {}
  end
  local list = itemtype and datas[itemtype]
  if not list then
    return {}
  end
  local iteminfos = {}
  for _, itemid in ipairs(list) do
    table.insert(iteminfos, {itemid = itemid, num = 1})
  end
  return iteminfos
end

function AIFunctionDefs:GetDefByKey(key)
  return self.define[key]
end

function AIFunctionDefs:GetAnimIDByPlayer(playerAnimType)
  local playerAnimTypeEnum = self:GetDefByKey("playerAnimType")
  local actorAnimTypeEnum = self:GetDefByKey("actorAnimType")
  if playerAnimType == playerAnimTypeEnum.wave then
    return actorAnimTypeEnum.wave
  elseif playerAnimType == playerAnimTypeEnum.question then
    return actorAnimTypeEnum.question
  elseif playerAnimType == playerAnimTypeEnum.cry then
    return actorAnimTypeEnum.hug
  elseif playerAnimType == playerAnimTypeEnum.angry then
    return actorAnimTypeEnum.question
  elseif playerAnimType == playerAnimTypeEnum.stretch then
    return actorAnimTypeEnum.stretch
  elseif playerAnimType == playerAnimTypeEnum.success then
    return actorAnimTypeEnum.clap
  elseif playerAnimType == playerAnimTypeEnum.thanks then
    return actorAnimTypeEnum.thanks
  elseif playerAnimType == playerAnimTypeEnum.idle then
    return actorAnimTypeEnum.idle
  elseif playerAnimType == playerAnimTypeEnum.fallDown then
    return actorAnimTypeEnum.fallDown
  elseif playerAnimType == playerAnimTypeEnum.pose then
    return actorAnimTypeEnum.wave
  end
  return actorAnimTypeEnum.idle
end

function AIFunctionDefs:initFoodsList()
  local num = DefMgr:getFoodNum() - 1
  for i = 0, num do
    local foodDef = DefMgr:getFoodDefByIndex(i)
    if foodDef and foodDef.ChoosePriority and 0 < foodDef.ChoosePriority then
      table.insert(self.define.foodsList, foodDef.ID)
    end
  end
end

function AIFunctionDefs_GetHungryReduceByType(type)
  local instance = GetInst("AIFunctionDefs")
  if instance.define.hungryReduceDef and instance.define.hungryReduceDef[type] then
    return instance.define.hungryReduceDef[type]
  end
  return 0
end
