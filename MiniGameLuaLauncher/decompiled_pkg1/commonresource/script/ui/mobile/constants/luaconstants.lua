local LuaConstants = {}
_G.LuaConstants = LuaConstants

function LuaConstants:get()
  return {
    hpmax = 100,
    hpoverflow = 100,
    strengthmax = 100,
    strengthoverflow = 0,
    foodlevel = 100,
    food_beilv = 5,
    kongshou_shanghai_beilv = 5,
    cactus_shanghai_beilv = 3,
    cactus_force = 20,
    yanjiang_shanghai_beilv = 5,
    zhixi_shanghai_beilv = 5,
    nishui_shanghai_beilv = 5,
    xukong_shanghai_beilv = 5,
    falling_shanghai_beilv = 5,
    default_shanghai_beilv = 3,
    default_xieliang_huifu_beilv_old = 5,
    default_xieliang_huifu_beilv = 0,
    default_tili_huifu_beilv = 0,
    hp_recover_per_unit_of_time = 5,
    hp_recover_unit_time = 5,
    min_strength_for_hp_recover = 85,
    max_strength_for_exhaustion = 15,
    max_percentage_of_strength_for_exhaustion = 0.15,
    strengthConsumptionCfg = {
      [1] = {
        strength_consumption_of_attack = 0.3,
        strength_consumption_of_running_jump = 0.35,
        strength_consumption_of_double_jump = 0.15,
        strength_consumption_of_charging_per_second = 1,
        strength_consumption_of_swimming_per_second = 0.1,
        strength_consumption_of_digging_per_second = 0.1,
        strength_consumption_of_running_per_second = 0.5,
        strength_min_overdraw = 1,
        strength_max_overdra = 1,
        strength_consume_walk = 0.04,
        strength_consumption_of_digging_block_min = 0.05,
        strength_consume_fishing = 0.1,
        reduce_strength_per_hp_recover = 0.5,
        actor_revive_in_place_strength_min = 20
      },
      [2] = {
        strength_consumption_of_attack = 0.2,
        strength_consumption_of_running_jump = 0.3,
        strength_consumption_of_double_jump = 0.15,
        strength_consumption_of_charging_per_second = 1,
        strength_consumption_of_swimming_per_second = 0.1,
        strength_consumption_of_digging_per_second = 0.1,
        strength_consumption_of_running_per_second = 0.25,
        strength_min_overdraw = 1,
        strength_max_overdra = 1,
        strength_consume_walk = 0.04,
        strength_consumption_of_digging_block_min = 0.05,
        strength_consume_fishing = 0.1,
        reduce_strength_per_hp_recover = 0.5,
        actor_revive_in_place_strength_min = 20
      }
    },
    be_forbidden_to_run_with_exhaustion = false,
    check_strength_enough = false,
    houtui_yidong_beilv = 0.8,
    sneaking_yidong_beilv = 0.5,
    chongci_yidong_beilv = 1.32,
    swimming_yidong_beilv = 0.25,
    swimming_honey_yidong_beilv = 0.1,
    xuli_yidong_beilv = 0.5,
    chongci_phys_yidong_beilv = 2.3,
    tili_action_walk = 15,
    tili_action_sprint = 75,
    tili_action_swim = 25,
    tili_action_jump = 195,
    tili_action_sprintjump = 960,
    tili_action_destroyblock = 100,
    tili_action_attack = 360,
    tili_action_hurt = 360,
    tili_action_food2hp = 3600,
    kaijing_sensitivity_xishu = 0.3,
    kaijing_yidong_xishu = 0.7,
    planet_gravity_beilv = 0.4,
    planet_oxygenuse_beilv = 0,
    planet_oxygenhurt_beilv = 5,
    planet_safearea_radius = 16,
    planet_tili_beilv = 1.5,
    planet_daynight_beilv = 1,
    planet_lightatten_beilv = 2,
    planet_cloud_genperiod = 25,
    planet_cloud_delperiod = 30,
    planet_cloud_crackperiod = 2,
    planet_totem_activeage = 300,
    planet_totem_pollutionradius = 64,
    planet_totem_pollutionspeed = 4,
    fall_hurt_ext = 5,
    fall_hurt_ext2 = 5,
    effect_maxscale = 10,
    actor_max_extremisval = 100,
    actor_max_hugger = 3000,
    consume_food_by_hugger = 5,
    actor_init_favor = 50,
    actor_max_favor = 100,
    decay_extremis = 1,
    actor_bound_height = 200,
    actor_bound_width = 110,
    number_of_sprinklers = 20,
    check_new_hp_rule = 1,
    actor_perseverance_max = 100,
    actor_armor_max = 100,
    actor_revive_hp = 100,
    actor_revive_strength = 100,
    report_cost_type_coin = 1,
    report_cost_type_bean = 2,
    report_cost_type_point = 3,
    report_cost_type_item = 4,
    weapon_skillpoint_killed = 2,
    weapon_skillpoint_cdskill = 2,
    weapon_skillpoint_cuttree = 1,
    weapon_skillpoint_digblock = 1,
    weapon_skillpoint_plantland = 1,
    sand_duststorm_power = 0,
    sand_duststorm_power_up = 0.5,
    sand_duststorm_speed = 1,
    sand_duststorm_idle = 72000,
    sand_duststorm_up_start = 600,
    sand_duststorm_up_end = 6000,
    sand_duststorm_end = 300,
    sandman_core_hp = 80,
    sandman_absorbsand_max = 10,
    sandman_absorbsand_curehp = 30,
    sandman_absorbsand_scale = 0.2,
    sandman_fakedeath_tick = 1200,
    sandman_sonicboom_tick = 100,
    caravan_camel_packinit = {
      Left = {
        {
          298,
          3,
          100
        },
        {
          12606,
          1,
          50
        },
        {
          484,
          2,
          80
        },
        {
          242,
          2,
          80
        },
        {
          11330,
          2,
          5
        }
      },
      Right = {
        {
          12214,
          1,
          30
        },
        {
          12213,
          1,
          30
        },
        {
          11637,
          3,
          30
        },
        {
          11630,
          1,
          30
        },
        {
          11633,
          1,
          10
        }
      }
    },
    playerExploreFindBiome = 47,
    playerExploreRange = 16,
    inSameOasisRange = 8,
    desertTradeCaravanSaveTime = 1.2,
    desertTradeCaravanSpawnMinx = 10,
    desertTradeCaravanSpawnMaxx = 16,
    desertTradeCaravanSpawnMinz = 10,
    desertTradeCaravanSpawnMaxz = 16,
    desertVillageSpecialBusinessmanSpawnProbab = 120,
    desertVillageNormalBusinessmanSpawnProbab = 50,
    desertVillagerWomanSpawnFourProbab = 50,
    desertVillagerManSpawnFourProbab = 50,
    desertVillagerChildSpawnFourProbab = 50,
    needOpenExploreTerrain = true,
    needGenVillage = true,
    terrainExploreCool = 120,
    maxWarningTick = 10,
    desertReplyHp = 0.05,
    cameraTpsBackPlayerRotationLimitAngle = 180,
    castlesTreasure = {
      n = {
        4000,
        {
          3,
          2,
          4
        },
        {
          480,
          477,
          15,
          242,
          109,
          108,
          478,
          479,
          298,
          19
        }
      },
      r = {
        7000,
        {
          3,
          1,
          2
        },
        {
          12611,
          11630,
          11635,
          11634,
          12594,
          11307,
          599,
          11209,
          12610
        }
      },
      sr = {
        9000,
        {
          2,
          1,
          2
        },
        {
          12606,
          11637,
          11631,
          11632,
          11230,
          12616
        }
      },
      ur = {
        10000,
        {
          1,
          1,
          1
        },
        {
          484,
          11633,
          12211,
          12212,
          12213,
          12214,
          12235,
          12616,
          11111,
          11112,
          11113
        }
      }
    },
    sleeep_check_mob_distance = 8,
    chamberTreasure = {
      n = {
        3000,
        {
          3,
          1,
          2
        },
        {
          477,
          599,
          108,
          817,
          11635,
          11630,
          11307
        }
      },
      r = {
        6500,
        {
          2,
          1,
          2
        },
        {
          11631,
          11569,
          11205,
          11634,
          12594,
          11309
        }
      },
      sr = {
        8500,
        {
          2,
          1,
          2
        },
        {
          11632,
          12606,
          11637,
          11639,
          11633,
          11207,
          1182,
          11638,
          11911,
          12616
        }
      },
      ur = {
        10000,
        {
          1,
          1,
          2
        },
        {
          12246,
          11330,
          11102,
          12616,
          11111,
          11112,
          11113
        }
      }
    },
    oxygen_pack_full_bullet_num = 20,
    air_ball_atk_value_param = 10,
    air_ball_range_value_param = 100,
    air_ball_land_range_value_param = 300,
    air_ball_land_montion_param = 100,
    air_ball_max_range_value_param = 200,
    livingWaterJumpBaseSpeed = 4,
    livingWaterSneakAddSpeed = 2,
    tempest_power = 0,
    tempest_power_up = 0.5,
    tempest_idle = 36000,
    tempest_up_start = 1600,
    tempest_up_end = 4000,
    tempest_end = 600,
    rainbow_probability = 50,
    tempest_probability = 50,
    tempest_add_tick = 36000,
    rainbow_tick = 2400,
    water_pressure_coefficient = 10,
    oxygen_consume_coefficient = 1,
    power_consume_coefficient = 1,
    block_hardness_value = 8,
    block_pressure_value = 4,
    block_scan_liquid_range = 5,
    block_scan_all_range = 30,
    fishingVillageExploreRange = 28,
    HotSpringGenRate = 500,
    HotSpringGenDis = 2,
    CanyonGenRate = 4,
    CanyonDepthMin = 25,
    CanyonDepthMax = 40,
    CanyonLengthMin = 20,
    CanyonLengthMax = 35,
    CanyonUplineAMin = 20,
    CanyonUplineAMax = 25,
    CanyonDownlineAMin = 10,
    CanyonDownlineAMax = 15,
    CanyonUpSlopeB = 0.07,
    CanyonDownSlooeB = 0.03,
    CanyonHeightMax = 75,
    CanyonHeightMin = 68,
    CanyonDegreeMin = 0,
    CanyonDegreeMax = 90,
    VerticalCaveGenRate = 10,
    VerticalCaveLineSlopeMin = 0.8,
    VerticalCaveLineSlopeMax = 1.5,
    VerticalCaveLengthMin = 40,
    VerticalCaveLengthMax = 60,
    VerticalCaveRadiusMin = 7,
    VerticalCaveRadiusMax = 12,
    VerticalCaveRadiusOffsetMin = 5,
    VerticalCaveRadiusOffsetMax = 10,
    VerticalCaveRadiusFrequencyMin = 4,
    VerticalCaveRadiusFrequencyMax = 10,
    VerticalCaveRadiusRateMin = 30,
    VerticalCaveRadiusRateMax = 60,
    VerticalCaveGenHeightMin = 45,
    VerticalCaveGenHeightMax = 80,
    VerticalCaveDegreeMin = 5,
    VerticalCaveDegreeMax = 10,
    VerticalCaveDegreeRate = 10,
    VerticalCaveDegreeFrequency = 50,
    revive_in_place_consume_buff_duration = 270,
    revive_in_place_consume_buff_num_stage1 = 6,
    revive_in_place_consume_buff_num_stage2 = 11,
    revive_in_place_consume_buff_star_extra1 = 1,
    revive_in_place_consume_buff_star_extra2 = 4,
    revive_in_place_consume_buff_duration_extra1 = 90,
    revive_in_place_consume_buff_duration_extra2 = 240,
    revive_in_place_consume_buff_clear_consume = 1,
    revive_in_place_consume_buff_clear_unit = 60,
    GenMossRate = 10,
    redSoilPit = {295},
    redSoilLand = {1194},
    jaggedfernSkip = {
      3400,
      3410,
      3411,
      3421,
      3422,
      3423,
      3424,
      3426,
      3439,
      3440,
      3441,
      3813,
      3817,
      3622
    },
    lightningChainDamageDecPercent = 0.2,
    lightningChainEffectRawLength = 480,
    lightningWeaponEffectScale = 0.5,
    chargeFishingMinDis = 200,
    chargeFishingMaxDis = 700,
    chargeFishingTickStep = 10,
    chargeFishingWaitTime = 1000,
    fishingMinWaterDeep = 2,
    fishingMaxDownOffset = 5,
    fishingStartWaitTicks = 60,
    fishingMiddleWaitTicks = 40,
    fishingFakeBaltTicks = 10,
    fishingFakeBaltSinkDis = 40,
    fishingRealBaltSinkDis = 80,
    fishingRealPickWaitTicks = 10,
    fishingJellyLightningTick = 5,
    fishingJellyLightningDamage = 1,
    smallTorchMaxFireTick = 24000,
    coralEcosyRangXMax = 8,
    coralEcosyRangXMin = 3,
    coralEcosyRangYMax = 8,
    coralEcosyRangYmin = 3,
    coralEcosyRangZMax = 6,
    coralEcosyRangZMin = 3,
    coralEcosyPers = {
      90,
      30,
      25,
      20,
      15,
      10,
      5,
      5
    },
    coralEcosyBubbleNumMax = 3,
    coralEcosyBubbleNumMin = 1,
    coralEcosyWaterWeedPer = 6,
    coralReefRangXMax = 6,
    coralReefRangXMin = 3,
    coralReefRangYMax = 5,
    coralReefRangYmin = 2,
    coralReefRangZMax = 6,
    coralReefRangZMin = 3,
    coralReefPer = 85,
    coralGrowRate = 2,
    crab_create_random_num = 5,
    clamp_click_max = 5,
    bubble_move_max_distance = 12,
    scallops_in_water_tick = 4800,
    scallops_around_fire_tick = 200,
    scallops_after_dispear_tick = 100,
    scallops_born_pearl = 3,
    scallops_born_crap = 8,
    plutonicRockGenProab = 100,
    shipWreckTreasure = {
      n = {
        4000,
        {
          5,
          1,
          4
        },
        {
          1380,
          11307,
          11330,
          11207,
          11605,
          11608,
          11611,
          27
        }
      },
      r = {
        7500,
        {
          4,
          1,
          2
        },
        {
          12521,
          12542,
          11642,
          11643,
          11644,
          11605,
          11608,
          11611,
          27
        }
      },
      sr = {
        9000,
        {
          3,
          1,
          1
        },
        {
          12275,
          11911,
          11209,
          11645,
          11646,
          11647,
          11424,
          11605,
          11608,
          11611,
          27
        }
      },
      ur = {
        10000,
        {
          4,
          2,
          3
        },
        {
          11203,
          11209,
          11330,
          11207,
          11204,
          11511,
          11111,
          11112,
          11113
        }
      }
    },
    treasureProtectorProb = 100,
    treasureProtectorNumber = 6,
    desertIsLandTreasureBox_probability = 70,
    islandBuildCoralIsLandTreasureBox_probablity = 70,
    islandBuildCoralIsLandPirateShop_probablity = 50,
    islandBuildCoralIsLandShop_probablity = 50,
    inSameIslandRange = 10,
    pirateChest_treasure = {
      {
        12275,
        1,
        80
      },
      {
        11642,
        1,
        50
      },
      {
        11643,
        1,
        50
      },
      {
        11644,
        1,
        50
      },
      {
        11655,
        2,
        10
      }
    },
    smallPirateShip_PirateNum = 2,
    middlePirateShip_PirateNum = 3,
    largePirateShip_PirateNum = 5,
    pirateShip_ChangeModel1 = 50,
    pirateShip_ChangeModel2 = 20,
    pirateShip_HpHealing = 5,
    pirateShip_HpHealingCount = 100,
    sandCoverId = {
      737,
      738,
      739
    },
    isLandTreasure = {
      n = {
        4000,
        {
          5,
          1,
          4
        },
        {
          1380,
          206,
          12600,
          11307,
          11330,
          11207,
          11605,
          11608,
          11611,
          27
        }
      },
      r = {
        7500,
        {
          4,
          1,
          4
        },
        {
          12521,
          12542,
          12594,
          11330,
          11207,
          11605,
          11608,
          11611,
          27
        }
      },
      sr = {
        9000,
        {
          3,
          1,
          2
        },
        {
          11329,
          11911,
          11209,
          11642,
          11643,
          11644,
          11424,
          11605,
          11608,
          11611,
          27
        }
      },
      ur = {
        10000,
        {
          4,
          2,
          4
        },
        {
          11203,
          11209,
          11330,
          111207,
          11204,
          11511,
          27,
          11111,
          11112,
          11113
        }
      }
    },
    hotZoneJetSpeed = 160,
    deductHungerTick = 2400,
    spawnPointRangeNum = 50,
    forceGuideOpen = true,
    forceGuideMoveTime = 1,
    botFollowPlayerDist = 200,
    botCtrlPanelDelayTime = 0.5,
    weather_render_range = 5,
    m_ConstMilaTempAtten = 15,
    m_ConstMilaTempAdd = 60,
    m_ConstMengyanTempAtten = 15,
    m_ConstMengyanTempAdd = 60,
    m_ConstPingtanTempAtten = 15,
    m_ConstPingtanTempAdd = 60,
    m_ConstPlantTempChangeVal = 1,
    m_ConstTickTempChangeVal = 0.005,
    m_ConstBaseTempChangeVal = 0.05,
    m_ConstTickTempChangeRate = 10,
    m_ConstTempBurn = 11,
    m_ConstTempTopHeat = 7,
    m_ConstTempHeat = 3,
    m_ConstTempIce = -3,
    m_ConstTempTopIce = -7,
    m_ConstTempFreeze = -11,
    m_ConstWeatherRain = -1,
    m_ConstWeatherSnow = -2,
    m_ConstWeatherTempest = -1,
    m_ConstWeatherTempestUp = -1,
    m_ConstWeatherBlizzard = -2,
    m_ConstWeatherBlizzardUp = -3,
    m_ConstWeatherThunder = -1,
    spawnWaterMobPercent = 20,
    spawnFlyMobPercent = 20,
    blizzard_power = 0,
    blizzard_power_up = 0.5,
    blizzard_speed = 1,
    blizzard_idle = 72000,
    blizzard_up_start = 600,
    blizzard_up_end = 6000,
    blizzard_end = 300,
    iceCrystalShroomGrowRate = 1,
    iceCrystalShroomGrowCrycle = 12000,
    iceCrystalFernGrowRate = 1,
    iceCrystalFernGrowCrycle = 12000,
    largeLarchTallMax = 31,
    largeLarchTallMin = 27,
    largeLarchRadiusMax = 5,
    largeLarchFruitMax = 5,
    largeLarchFruitMin = 3,
    smallLarchTallMax = 20,
    smallLarchTallMin = 16,
    smallLarchRadiusMax = 4,
    smallLarchFruitMax = 3,
    smallLarchFruitMin = 0,
    smallLarchGrowPercent = 70,
    pushSnowBall_Large_Size = 300,
    pushSnowBall_Middle_Size = 200,
    pushSnowBall_Small_Size = 100,
    pushSnowBall_Large_SpeedUp = 100,
    pushSnowBall_Middle_SpeedUp = 100,
    pushSnowBall_Small_SpeedUp = 1,
    pushSnowBall_Large_Speed = 15,
    pushSnowBall_Middle_Speed = 15,
    pushSnowBall_Small_Speed = 10,
    pushSnowBall_Large_Damage = 40,
    pushSnowBall_Middle_Damage = 30,
    pushSnowBall_Small_Damage = 20,
    pushSnowBall_Large_Knockback = 10,
    pushSnowBall_Middle_Knockback = 6,
    pushSnowBall_Small_Knockback = 3,
    pushSnowBall_Size_Change = 10,
    pushSnowBall_Make_Size = 50,
    pushSnowBall_Hit_TemperatureChange = 2,
    temperatureBuffConfig = {
      {
        1029,
        1051,
        0
      },
      {
        1029,
        0,
        0
      },
      {
        1030,
        0,
        50
      },
      {
        0,
        0,
        100
      },
      {
        1031,
        0,
        50
      },
      {
        1032,
        0,
        0
      },
      {
        1032,
        1033,
        0
      }
    },
    waterJumpDistance = 300,
    iceGroundGlissadeSpeed = 100,
    growth_rate_min = 25,
    heat_logic_prop = 5,
    manualEmitterInterval = 200,
    sleepConfig = {
      {
        4,
        6,
        60
      },
      {
        18,
        19,
        60
      },
      {
        23,
        25,
        100
      },
      {
        0,
        4,
        100
      },
      {
        19,
        21,
        100
      },
      {
        21,
        23,
        140
      }
    },
    vortex_smaller_strain = 2,
    vortex_bigger_strain = 5,
    player_actionattrtip = 60,
    magicResistCoefficient = 50,
    isOpenNewHpdecCalculate = true,
    dampingControlA = 3,
    dampingControlB = 2,
    doubleWeaponDurPer = 0.5,
    fusionCageValPer = 5,
    fusionCageTime = 40,
    doubleWeaponNeedValPer = 0.2,
    bonfireCookingTime = 6,
    vacantConfig = {
      common = {
        [200411] = 10
      },
      vegan = {
        [200382] = 10,
        [200383] = 10,
        [200384] = 10,
        [200385] = 10,
        [200386] = 10,
        [200387] = 10,
        [200388] = 10,
        [200389] = 10,
        [200395] = 10,
        [200397] = 10,
        [200417] = 10,
        [200398] = 5,
        [200399] = 5,
        [200400] = 5,
        [200401] = 5,
        [200402] = 5,
        [200403] = 5,
        [200404] = 5,
        [200405] = 5,
        [200406] = 5,
        [200407] = 5,
        [200408] = 5
      },
      nonVegan = {
        [200422] = 10
      },
      vacantVortexEndAnimTick = 10,
      natureChangeHitRate = 50
    },
    vacantVortex_MoveSpeed = 40,
    vacantVortex_maxCostEnergy = 20,
    wowo_minHitBackDis = 2,
    wowo_maxHitBackDis = 15,
    wowo_minHurtPoint = 5,
    wowo_maxHurtPoint = 20,
    wowo_maxRushDis = 700,
    wowo_dizzyTime = 100,
    voidWildElk_maxUpSpeed = 180,
    voidWildElk_maxForwordSpeed = 160,
    voidWildElk_gravityDownRate = 0.7,
    voidWildElk_gravityUpRate = 0.7,
    emitter_speedRate = 1.5,
    aiatk_frist_pre_tick = 15,
    aiatk_interval_tick = 45,
    DungeonsDist = 2,
    DungeonsChest = {
      200423,
      200424,
      200425,
      200426,
      200427,
      200428
    },
    Dungeons = {
      LowRoom = {
        Lounge2 = 0.1,
        Dungeons2 = 0.1,
        Dungeons3 = 0.3,
        Trap = 0.2,
        StarStation = 0.3
      },
      CenterRoom = {
        Lounge1 = 0.1,
        Dungeons1 = 0.1,
        Lounge2 = 0.2,
        Dungeons2 = 0.2,
        Dungeons3 = 0.1,
        Trap = 0.15,
        StarStation = 0.15
      },
      HightRoom = {
        Lounge1 = 0.5,
        Dungeons1 = 0.3,
        Dungeons2 = 0.2
      }
    },
    sensitivity_coef_pc = 0.7,
    sensitivity_coef_mobile = 2
  }
end

function LuaConstants:load()
  if type(LuaInterface.get_lua_const) ~= "function" then
    return
  end
  local t = self:get()
  local c = LuaInterface:get_lua_const()
  if not t or not c then
    return
  end
  for k, v in pairs(t) do
    if type(v) ~= "table" then
      if c[k] ~= nil then
        c[k] = v
      end
    elseif type(k) == "string" then
      if k == "castlesTreasure" or k == "chamberTreasure" or k == "shipWreckTreasure" or k == "isLandTreasure" then
        for j, w in pairs(v) do
          local data = c:createUGPTreasure()
          if type(w) == "table" then
            if type(w[1]) == "number" then
              data.probability = w[1]
            end
            if type(w[2]) == "table" then
              data.maxTypeCount = w[2][1]
              data.perMinCount = w[2][2]
              data.perMaxCount = w[2][3]
            end
            if type(w[3]) == "table" then
              for a, b in pairs(w[3]) do
                data:addTypeId(b)
              end
            end
          end
          if k == "castlesTreasure" then
            c:addCastlesTreasure(data)
          elseif k == "chamberTreasure" then
            c:addChamberTreasure(data)
          elseif k == "shipWreckTreasure" then
            c:addShipWreckTreasure(data)
          elseif k == "isLandTreasure" then
            c:addIslandTreasure(data)
          end
        end
      end
      if k == "caravan_camel_packinit" then
        for j, w in pairs(v.Left) do
          c:addCaravanCamelPack(true, w[1], w[2], w[3])
        end
        for j, w in pairs(v.Right) do
          c:addCaravanCamelPack(false, w[1], w[2], w[3])
        end
      end
      if k == "redSoilPit" then
        for j, w in pairs(v) do
          c:addRedSoilPit(w)
        end
      end
      if k == "redSoilLand" then
        for j, w in pairs(v) do
          c:addRedSoilLand(w)
        end
      end
      if k == "coralEcosyPers" then
        for j, w in pairs(v) do
          c:addCoralEcosyPers(w)
        end
      end
      if k == "pirateChest_treasure" then
        for j, w in pairs(v) do
          c:addPirateChestTreasure(w[1], w[2], w[3])
        end
      end
      if k == "sandCoverId" then
        for j, w in pairs(v) do
          c:addSandCoverId(w)
        end
      end
      if k == "temperatureBuffConfig" then
        for j, w in pairs(v) do
          c:addTemperatureBuffConfig(w[1], w[2], w[3])
        end
      end
      if k == "sleepConfig" then
        for j, w in pairs(v) do
          c:addSleepConfig(w[1], w[2], w[3])
        end
      end
      if k == "strengthConsumptionCfg" and RefreshStrengthConsumptionCfg then
        RefreshStrengthConsumptionCfg()
      end
      if k == "vacantConfig" then
        local jsonStr = JSON:encode2(v)
        if jsonStr and type(jsonStr) == "string" then
          c:addVacantConfig(jsonStr)
        end
      end
      if k == "DungeonsChest" then
        for j, w in pairs(v) do
          c:addDungeonsChest(w)
        end
      end
      if k == "Dungeons" then
        for j, w in pairs(v) do
          for m, l in pairs(w) do
            c:addDungeons(j, m, l)
          end
        end
      end
      if k == "sensitivity_coef_pc" and c.addSensitivityCoefPc then
        c:addSensitivityCoefPc(v)
      end
      if k == "sensitivity_coef_mobile" and c.addSensitivityCoefMobile then
        c:addSensitivityCoefMobile(v)
      end
    end
  end
end

LuaConstants.desertTradeSpecialExchage = {
  specialDeal = {
    {
      sale = 11637,
      saleNum = 2,
      need = 14001,
      needNum = 4,
      weight = 100
    },
    {
      sale = 12309,
      saleNum = 1,
      need = 14001,
      needNum = 10,
      weight = 50
    },
    {
      sale = 12310,
      saleNum = 1,
      need = 14001,
      needNum = 13,
      weight = 50
    },
    {
      sale = 11605,
      saleNum = 5,
      need = 14001,
      needNum = 30,
      weight = 80
    },
    {
      sale = 11608,
      saleNum = 5,
      need = 14001,
      needNum = 30,
      weight = 80
    },
    {
      sale = 11611,
      saleNum = 5,
      need = 14001,
      needNum = 30,
      weight = 80
    }
  },
  camelDeal = {
    {
      need = 11207,
      needNum = 8,
      weight = 80
    },
    {
      need = 11330,
      needNum = 5,
      weight = 80
    },
    {
      need = 11203,
      needNum = 1,
      weight = 80
    }
  }
}
LuaConstants.desertVillagerGossip = {
  group1 = {
    {
      name = "icon484",
      path = "items/icon484"
    },
    {
      name = "icon11912",
      path = "items/icon11912"
    },
    {
      name = "icon11913",
      path = "items/icon11913"
    },
    {
      name = "kun",
      path = "ui/mobile/texture0/emoticon/kun"
    },
    {
      name = "jingya",
      path = "ui/mobile/texture0/emoticon/jingya"
    },
    {
      name = "shaojiao",
      path = "ui/mobile/texture0/emoticon/shaojiao"
    }
  },
  group2 = {
    {
      name = "icon12613",
      path = "items/icon12613"
    },
    {
      name = "3822",
      path = "ui/roleicons/3822"
    },
    {
      name = "3823",
      path = "ui/roleicons/3823"
    },
    {
      name = "xieyanxiao",
      path = "ui/mobile/texture0/emoticon/xieyanxiao"
    },
    {
      name = "keai",
      path = "ui/mobile/texture0/emoticon/keai"
    }
  },
  group3 = {
    {
      name = "icon11421",
      path = "items/icon11421"
    },
    {
      name = "icon12610",
      path = "items/icon12610"
    },
    {
      name = "icon12611",
      path = "items/icon12611"
    },
    {
      name = "icon12606",
      path = "items/icon12606"
    },
    {
      name = "dianzan",
      path = "ui/mobile/texture0/emoticon/dianzan"
    },
    {
      name = "keai",
      path = "ui/mobile/texture0/emoticon/keai"
    }
  },
  group4 = {
    {
      name = "3824",
      path = "ui/roleicons/3824"
    },
    {
      name = "icon11633",
      path = "items/icon11633"
    },
    {
      name = "icon11632",
      path = "items/icon11632"
    },
    {
      name = "shouqibao",
      path = "ui/mobile/texture0/emoticon/shouqibao"
    },
    {
      name = "xianqi",
      path = "ui/mobile/texture0/emoticon/xianqi"
    }
  },
  group5 = {
    {
      name = "3210",
      path = "ui/roleicons/3210"
    },
    {
      name = "3211",
      path = "ui/roleicons/3211"
    },
    {
      name = "3212",
      path = "ui/roleicons/3212"
    },
    {
      name = "icon11637",
      path = "items/icon11637"
    },
    {
      name = "dianzan",
      path = "ui/mobile/texture0/emoticon/dianzan"
    }
  },
  group6 = {
    {
      name = "icon_sandstorm",
      path = "particles/texture/icon_sandstorm"
    },
    {
      name = "icon_sandworm",
      path = "particles/texture/icon_sandworm"
    },
    {
      name = "icon_sunny",
      path = "particles/texture/icon_sunny"
    },
    {
      name = "jingya",
      path = "ui/mobile/texture0/emoticon/jingya"
    }
  }
}
LuaConstants.fishingVillagerGossip = {
  group1 = {
    {
      name = "icon_sandbeach",
      path = "particles/texture/icon_sandbeach"
    },
    {
      name = "icon_wreck",
      path = "particles/texture/icon_wreck"
    },
    {
      name = "icon_treasure",
      path = "particles/texture/icon_treasure"
    },
    {
      name = "xihuan",
      path = "ui/mobile/texture0/emoticon/xihuan"
    },
    {
      name = "xieyanxiao",
      path = "ui/mobile/texture0/emoticon/xieyanxiao"
    }
  },
  group2 = {
    {
      name = "icon_sandbeach",
      path = "particles/texture/icon_sandbeach"
    },
    {
      name = "icon_ship",
      path = "particles/texture/icon_ship"
    },
    {
      name = "icon_uninhabitedisland",
      path = "particles/texture/icon_uninhabitedisland"
    },
    {
      name = "jingya",
      path = "ui/mobile/texture0/emoticon/jingya"
    },
    {
      name = "icon_redsoil",
      path = "particles/texture/icon_redsoil"
    },
    {
      name = "icon_coral",
      path = "particles/texture/icon_coral"
    },
    {
      name = "jingya",
      path = "ui/mobile/texture0/emoticon/jingya"
    }
  },
  group3 = {
    {
      name = "icon_gofishing",
      path = "particles/texture/icon_gofishing"
    },
    {
      name = "icon_fish",
      path = "particles/texture/icon_fish"
    },
    {
      name = "keai",
      path = "ui/mobile/texture0/emoticon/keai"
    },
    {
      name = "icon_dried_fish",
      path = "particles/texture/icon_dried_fish"
    },
    {
      name = "icon_legendfisherman",
      path = "particles/texture/icon_legendfisherman"
    },
    {
      name = "xihuan",
      path = "ui/mobile/texture0/emoticon/xihuan"
    }
  },
  group4 = {
    {
      name = "icon_treasure",
      path = "particles/texture/icon_treasure"
    },
    {
      name = "xihuan",
      path = "ui/mobile/texture0/emoticon/xihuan"
    },
    {
      name = "dianzan",
      path = "ui/mobile/texture0/emoticon/dianzan"
    }
  },
  group5 = {
    {
      name = "icon_seahorses",
      path = "particles/texture/icon_seahorses"
    },
    {
      name = "icon_small_seahorses",
      path = "particles/texture/icon_small_seahorses"
    },
    {
      name = "icon_follow",
      path = "particles/texture/icon_follow"
    },
    {
      name = "xieyanxiao",
      path = "ui/mobile/texture0/emoticon/xieyanxiao"
    },
    {
      name = "keai",
      path = "ui/mobile/texture0/emoticon/keai"
    },
    {
      name = "haixiu",
      path = "ui/mobile/texture0/emoticon/haixiu"
    }
  },
  group6 = {
    {
      name = "icon_rainbow",
      path = "particles/texture/icon_rainbow"
    },
    {
      name = "icon_tempest",
      path = "particles/texture/icon_tempest"
    },
    {
      name = "keai",
      path = "ui/mobile/texture0/emoticon/keai"
    },
    {
      name = "xihuan",
      path = "ui/mobile/texture0/emoticon/xihuan"
    }
  },
  group7 = {
    {
      name = "icon_pirate_ship",
      path = "particles/texture/icon_pirate_ship"
    },
    {
      name = "shouqibao",
      path = "ui/mobile/texture0/emoticon/shouqibao"
    },
    {
      name = "icon_pirate",
      path = "particles/texture/icon_pirate"
    },
    {
      name = "liulei",
      path = "ui/mobile/texture0/emoticon/liulei"
    },
    {
      name = "shaojiao",
      path = "ui/mobile/texture0/emoticon/shaojiao"
    }
  },
  group8 = {
    {
      name = "icon_scallop_off",
      path = "particles/texture/icon_scallop_off"
    },
    {
      name = "icon_scallop_on",
      path = "particles/texture/icon_scallop_on"
    }
  },
  group9 = {
    {
      name = "icon_dive",
      path = "particles/texture/icon_dive"
    },
    {
      name = "dianzhan",
      path = "ui/mobile/texture0/emoticon/dianzhan"
    }
  }
}
