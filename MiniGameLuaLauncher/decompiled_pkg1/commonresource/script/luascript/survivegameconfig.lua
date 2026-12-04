_G.defaultCustomMarkerConfig = {
  {
    name = GetS(80217),
    iconName = "ui://c_ingame/icon_home"
  },
  {
    name = GetS(80212),
    iconName = "ui://c_ingame/icon_food"
  },
  {
    name = GetS(80216),
    iconName = "ui://c_ingame/icon_bed"
  },
  {
    name = GetS(80214),
    iconName = "ui://c_ingame/icon_crop"
  },
  {
    name = GetS(80211),
    iconName = "ui://c_ingame/icon_cave"
  },
  {
    name = GetS(80213),
    iconName = "ui://c_ingame/icon_tes"
  },
  {
    name = GetS(80215),
    iconName = "ui://c_ingame/icon_ore"
  }
}
_G.OfficialMakerConfig = {
  Birth = {
    name = GetS(80223),
    iconName = "ui://c_ingame/lzy_07",
    zoomMin = 0,
    zoomMax = 100,
    isTrace = true,
    isRadarTrace = false,
    appearInBlockFog = true,
    isCanUI = true,
    desc = GetS(80236),
    level = 1
  },
  Death = {
    name = GetS(80237),
    iconName = "ui://c_ingame/lzy_08",
    zoomMin = 0,
    zoomMax = 100,
    isTrace = false,
    isRadarTrace = false,
    appearInBlockFog = false,
    isCanUI = false,
    desc = GetS(80224),
    level = 2
  },
  StarStation = {
    name = GetS(80225),
    iconName = "ui://c_ingame/lzy_startrans",
    zoomMin = 0,
    zoomMax = 100,
    isTrace = false,
    isRadarTrace = false,
    appearInBlockFog = false,
    isCanUI = false,
    desc = GetS(80238),
    level = 3
  },
  Totem = {
    name = GetS(80226),
    iconName = "ui://c_ingame/lzy_59",
    zoomMin = 1.5,
    zoomMax = 100,
    isTrace = false,
    isRadarTrace = false,
    appearInBlockFog = true,
    isCanUI = false,
    desc = GetS(80226),
    level = 9
  },
  Boss = {
    name = GetS(80239),
    iconName = "ui://c_ingame/lzy_09",
    zoomMin = 0,
    zoomMax = 100,
    isTrace = false,
    isRadarTrace = false,
    appearInBlockFog = true,
    isCanUI = false,
    desc = GetS(80240),
    level = 5
  },
  Portal = {
    name = GetS(80228),
    iconName = "ui://c_ingame/lzy_porter",
    zoomMin = 1.5,
    zoomMax = 100,
    isTrace = false,
    isRadarTrace = false,
    appearInBlockFog = false,
    isCanUI = false,
    desc = GetS(80241),
    level = 6
  },
  BossSword = {
    name = GetS(80242),
    iconName = "ui://c_ingame/lzy_altar",
    zoomMin = 0,
    zoomMax = 100,
    isTrace = false,
    isRadarTrace = false,
    appearInBlockFog = true,
    isCanUI = false,
    desc = GetS(80243),
    level = 7
  },
  OtherPlayer = {
    name = "OtherPlayer",
    iconName = "ui://c_ingame/lzy_51",
    zoomMin = 0,
    zoomMax = 100,
    isTrace = false,
    isRadarTrace = true,
    appearInBlockFog = true,
    isCanUI = false,
    desc = "\232\175\183\231\173\150\229\136\146\233\133\141\231\189\174\230\143\143\232\191\176",
    level = 8
  },
  CustomMark = {
    name = defaultCustomMarkerConfig[1].name,
    iconName = defaultCustomMarkerConfig[1].iconName,
    zoomMin = 0,
    zoomMax = 100,
    isTrace = false,
    isRadarTrace = false,
    appearInBlockFog = true,
    isCanUI = false,
    desc = "",
    level = 4
  },
  DeathJar = {
    name = GetS(80244),
    iconName = "ui://c_ingame/lzy_08",
    zoomMin = 0,
    zoomMax = 100,
    isTrace = false,
    isRadarTrace = false,
    appearInBlockFog = false,
    isCanUI = true,
    desc = GetS(80245),
    level = 2
  },
  DeathJarNewest = {
    name = GetS(80244),
    iconName = "ui://5c8o71gsq98t19o",
    zoomMin = 0,
    zoomMax = 100,
    isTrace = true,
    isRadarTrace = false,
    appearInBlockFog = false,
    isCanUI = true,
    desc = GetS(80245),
    level = 2
  }
}
_G.basketball_config = {
  blockShot_cd_tick = 5,
  steal_cd_tick = 23,
  blockShot_height = 65,
  bolckShot_special_height = 80,
  blockShot_special_cd_tick = 0.7,
  phys_linear_damping = 0.5,
  phys_Angular_damping = 0.4,
  phys_static_friciton = 0.5,
  phys_dynamic_friciton = 0.5,
  phys_restitution = 0.9,
  phys_mass = 1500,
  basketball_way_move_ratio = 1.2,
  dribbing_move_ratio = 0.9,
  charge_move_ratio = 0.4,
  obstruct_move_ratio = 0.7,
  catch_ball_range = 230,
  catch_cd_tick = 23,
  normal_catch_maxv = 800,
  invalid_catch_tick = 20,
  basketframe_radius = 40,
  rush_cd_tick = 2,
  rush_speed = 1.3,
  pb_full_charge_time = 0.9,
  pb_keep_full_charge_time = 0.5,
  aim_adjust_region_distance = 32,
  aim_max_distance = 32,
  pass_ball_uint = 270,
  pass_ball_uintY = 180,
  pb_initial_motionY = 30,
  pb_initial_minV = 170,
  pass_hit_uintXZ = 25,
  shoot_uint = 2.3,
  shoot_uintY = 5.6,
  shoot_initial_motionY = 95,
  shoot_initial_minV = 90,
  shoot_hit_uintXZ = 10,
  shoot_hold_time = 0.3,
  play_ball_angularX_v = 10,
  play_ball_angularY_v = 0,
  play_ball_angularZ_v = 0,
  play_ball_hold_time = 0.3,
  can_knock_up_motion = 80,
  ball_knock_up_motionX = 0.18,
  ball_knock_up_motionY = 0.18,
  ball_knock_up_motionZ = 0.18,
  grab_catch_maxv = 70,
  grab_stop_motion = 40,
  grab_initial_v = 140,
  grab_box_ex_size = 45,
  grab_box_ex_height = 0,
  grab_move_time = 0.3,
  grab_before_time = 0.25,
  grab_cd_tick = 33,
  dribbing_offset_angle = 40,
  dribbing_offset_xz_fac = 0.28,
  dribble_rush_stop_motion = 40,
  min_aim_region_unit = 7,
  aim_region_adjust_multiple = 4,
  dribble_rush_cd = 2,
  dribble_sound_tick = 8,
  threshold = 450,
  select_range = 130
}
_G.ball_config = {
  catch_ball_range = 230,
  catch_cd_tick = 23,
  normal_catch_maxv = 70,
  invalid_catch_tick = 20,
  tackle_catch_maxv = 70,
  tackle_cd_tick = 23,
  tackle_stop_motion = 40,
  tackle_initial_v = 200,
  not_onground_tackle_radio = 0.4,
  tackle_box_ex_size = 45,
  tackle_box_ex_height = 0,
  pass_ball_uint = 1.4,
  pass_ball_uintY = 0.8,
  pb_initial_motionY = 0,
  pb_jump_initial_motionY = 12,
  pb_offset_motionY = 20,
  pb_initial_minV = 170,
  pb_jump_initial_minV = 80,
  pb_full_charge_time = 0.5,
  pb_keep_full_charge_time = 0.2,
  shoot_uint = 1.8,
  shoot_uintY = 0.5,
  shoot_initial_motionY = 95,
  shoot_jump_initial_motionY = 135,
  shoot_offset_motionY = 150,
  shoot_initial_minV = 90,
  shoot_jump_initial_minV = 30,
  shoot_full_charge_time = 0.7,
  shoot_keep_full_charge_time = 0.2,
  ignore_delay_max_charge = 85,
  strength_charge = 85,
  kick_ball_angularX_v = 10,
  kick_ball_angularY_v = 0,
  kick_ball_angularZ_v = 0,
  physXscene_gravity = -980,
  phys_linear_damping = 0.5,
  phys_Angular_damping = 0.4,
  phys_static_friciton = 0.5,
  phys_dynamic_friciton = 0.5,
  phys_restitution = 0.9,
  phys_mass = 1500,
  section_static_friciton = 0.35,
  section_dynamic_friciton = 0.35,
  section_restitution = 0.4,
  hit_ball_motionX = 130,
  hit_ball_motionY = 300,
  hit_ball_motionZ = 130,
  threshold = 700,
  can_knock_up_motion = 80,
  ball_knock_up_motionX = 0.18,
  ball_knock_up_motionY = 0.18,
  ball_knock_up_motionZ = 0.18,
  football_way__move_ratio = 1.4,
  catch_ball_move_ratio = 0.9,
  charge_move_speed_ratio = 0.4,
  soundrange = 400,
  weidgt = 1
}
_G.rocket_config = {
  flying_v = 25,
  drop_v = -120,
  landing_v = -15,
  add_v = 1,
  add_max_v = 60,
  rotate = 0.5,
  landing_height = 100,
  flying_ticks = 1000,
  dismount_state = 31
}
_G.npc_config = {namedisplay_dist = 1600, namedisplay_offset_y = 50}
_G.physx_config = {
  enable = true,
  mass_limit = 15,
  force_collide = 63000,
  force_interact = 36000,
  mass_scale = 1.0E-4,
  hotcrystal_fly_velocity = 3000000,
  spring_gold_velocity = 6000000,
  spring_iron_velocity = 4000000,
  catapult_velocity = 5000000,
  explosion_velocity = 50000,
  spring_gold_push_force = 30000,
  spring_iron_push_force = 30000,
  spring_gold_push_force_enlarge = 500,
  spring_iron_push_force_enlarge = 250
}
_G.vehicle_config = {
  drive_direction = 0,
  steering_direction = 0,
  steering_rate = 50,
  recover_mode = 1,
  wheeltravel_sound = "phy.wheeltravel",
  wheeltravel_sound_volume = 1.2,
  wheeltravel_val1 = 0.8,
  wheeltravel_val2 = 0.2,
  wheeltravel_sound_speed = 2000,
  brake_tick_limit = 1,
  brake_sound = "phy.brake",
  brake_sound_volume = 0.8,
  brake_sound_threshold = 3000,
  tire_friction = 0.9,
  update_mode = 1,
  chassis_high = 5,
  propeller_lens_tensile = 13,
  max_torque = 600000,
  max_omega = 600000,
  max_speed = 7500,
  startup_sound = "phy.engineignition",
  startup_sound_volume = 0.1,
  startup_sound_threshold = 1500,
  work_sound = "phy.enginework",
  work_sound_volume = 1,
  work_sound_pitch = 1,
  work_sound_val1 = 0.9,
  work_sound_val2 = 0.1,
  engine_sound_speed = 3000,
  engine_sound_delayspeed = 2000,
  engine_sound_delaytime = 3,
  left_key = 65,
  right_key = 68,
  icon_wheel = 0,
  forward_key = 87,
  backward_key = 83,
  engine_icon = 0,
  leave_key = 16,
  seat_icon = 0,
  reset_key = 82,
  reset_icon = 0,
  linear_damping = 0.3,
  angular_damping = 0.9,
  speed1 = 0,
  steer1 = 1,
  speed2 = 3000,
  steer2 = 1,
  speed3 = 6000,
  steer3 = 1,
  speed4 = 10000,
  steer4 = 1,
  attack_rate = 1.0E-7,
  collide_role_ratio = 0.001,
  collide_effect_speed = 800,
  collide_effect = "particles/phy_Collision.ent",
  collide_sound = "phy.collision",
  mass_component = 5,
  mass_scale = 1.0E-4,
  mass_role = 5,
  mass_display_ratio = 0.001,
  inv_inertia_scale = 2,
  inv_mass_scale = 2,
  joint_mass = 10,
  revolute_stiffness = 1000000000,
  revolute_damping = 0,
  prismatic_stiffness = 1000000000,
  prismatic_damping = 0,
  arm_prismatic_stiffness = 1000,
  arm_prismatic_damping = 0,
  energy_destroy_effect = "particles/rocket_boom.ent",
  energy_destroy_sound = "phy.partsexplode",
  create_effect = "particles/acchorse.ent",
  create_effect_range = 50,
  create_sound = "phy.createmachine",
  create_sound_volume = 0.5,
  vehicle_liner_max_speed = 2000,
  vehicle_liner_add_speed = 100,
  vehicle_s_liner_add_speed = 150,
  vehicle_reference_mass = 75000,
  vehicle_curve = 0.5,
  wing_force_ratio = 0.05,
  wing_force_ratio_car = 0.2,
  wing_height_limit_min = 6000,
  wing_height_limit_max = 18000,
  wing_height_ratio_min = 0.2,
  emp_force_ratio = 0.24,
  emp_force_ratio_car = 0.3,
  staticFriction_no_wheel = 0.1,
  dynamicFriction_no_wheel = 0.1,
  restitution_no_wheel = 0.3,
  staticFriction = 0.5,
  dynamicFriction = 0.5,
  restitution = 0.6
}
_G.custommodel_config = {
  fpp_scale = 1,
  fpp_x = -200,
  fpp_y = -1300,
  fpp_z = -1000,
  tpp_scale = 1,
  tpp_x = -450,
  tpp_y = -1000,
  tpp_z = -1700,
  hand_y = 20
}
_G.edit_actormodel_config = {
  human_Head = {
    scale = 0.6,
    yaw = 90,
    pitch = 90,
    offset_x = 0,
    offset_y = 30,
    offset_z = 0,
    roll = 0
  },
  human_Body1 = {
    scale = 0.6,
    yaw = 90,
    pitch = 90,
    offset_x = 0,
    offset_y = 15,
    offset_z = 0,
    roll = 0
  },
  human_Body2 = {
    scale = 0.6,
    yaw = 90,
    pitch = 90,
    offset_x = 0,
    offset_y = 0,
    offset_z = 0,
    roll = 0
  },
  human_Body3 = {
    scale = 0.6,
    yaw = 90,
    pitch = 90,
    offset_x = 0,
    offset_y = -5,
    offset_z = 0,
    roll = 0
  },
  human_Arm_left1 = {
    scale = 0.5,
    yaw = 90,
    pitch = -90,
    offset_x = 0,
    offset_y = 10,
    offset_z = 0,
    roll = 0
  },
  human_Arm_left2 = {
    scale = 0.5,
    yaw = 90,
    pitch = -90,
    offset_x = 0,
    offset_y = 10,
    offset_z = 0,
    roll = 0
  },
  human_Arm_left3 = {
    scale = 0.5,
    yaw = 0,
    pitch = 180,
    offset_x = 0,
    offset_y = 10,
    offset_z = 0,
    roll = 90
  },
  human_Arm_right1 = {
    scale = 0.5,
    yaw = -90,
    pitch = 90,
    offset_x = 0,
    offset_y = 10,
    offset_z = 0,
    roll = 0
  },
  human_Arm_right2 = {
    scale = 0.5,
    yaw = -90,
    pitch = 90,
    offset_x = 0,
    offset_y = 10,
    offset_z = 0,
    roll = 0
  },
  human_Arm_right3 = {
    scale = 0.5,
    yaw = 0,
    pitch = 180,
    offset_x = 0,
    offset_y = 10,
    offset_z = 0,
    roll = 90
  },
  human_Leg_left1 = {
    scale = 0.5,
    yaw = 0,
    pitch = 90,
    offset_x = 0,
    offset_y = 5,
    offset_z = 0,
    roll = 90
  },
  human_Leg_left2 = {
    scale = 0.5,
    yaw = 90,
    pitch = -90,
    offset_x = 0,
    offset_y = 5,
    offset_z = 0,
    roll = 0
  },
  human_Leg_left3 = {
    scale = 0.5,
    yaw = 90,
    pitch = -90,
    offset_x = 0,
    offset_y = 5,
    offset_z = 0,
    roll = 0
  },
  human_Leg_right1 = {
    scale = 0.5,
    yaw = 90,
    pitch = -90,
    offset_x = 0,
    offset_y = 5,
    offset_z = 0,
    roll = 0
  },
  human_Leg_right2 = {
    scale = 0.5,
    yaw = 90,
    pitch = -90,
    offset_x = 0,
    offset_y = 5,
    offset_z = 0,
    roll = 0
  },
  human_Leg_right3 = {
    scale = 0.5,
    yaw = 90,
    pitch = -90,
    offset_x = 0,
    offset_y = 5,
    offset_z = 0,
    roll = 0
  },
  quadruped_Head = {
    scale = 0.7,
    yaw = 180,
    pitch = 90,
    offset_x = 0,
    offset_y = 20,
    offset_z = 0,
    roll = 0
  },
  quadruped_Body1 = {
    scale = 0.6,
    yaw = 90,
    pitch = 90,
    offset_x = 0,
    offset_y = 20,
    offset_z = 0,
    roll = 0
  },
  quadruped_Body2 = {
    scale = 0.6,
    yaw = 0,
    pitch = 90,
    offset_x = 0,
    offset_y = 0,
    offset_z = 0,
    roll = 0
  },
  quadruped_Body3 = {
    scale = 0.6,
    yaw = 0,
    pitch = 0,
    offset_x = 0,
    offset_y = 20,
    offset_z = 0,
    roll = 90
  },
  quadruped_Arm_left1 = {
    scale = 0.5,
    yaw = 90,
    pitch = -90,
    offset_x = 0,
    offset_y = 10,
    offset_z = 0,
    roll = 0
  },
  quadruped_Arm_left2 = {
    scale = 0.5,
    yaw = 90,
    pitch = -90,
    offset_x = 0,
    offset_y = 10,
    offset_z = 0,
    roll = 0
  },
  quadruped_Arm_left3 = {
    scale = 0.5,
    yaw = -90,
    pitch = 90,
    offset_x = 0,
    offset_y = 5,
    offset_z = 0,
    roll = 0
  },
  quadruped_Arm_right1 = {
    scale = 0.5,
    yaw = -90,
    pitch = 90,
    offset_x = 0,
    offset_y = 10,
    offset_z = 0,
    roll = 0
  },
  quadruped_Arm_right2 = {
    scale = 0.5,
    yaw = -90,
    pitch = 90,
    offset_x = 0,
    offset_y = 10,
    offset_z = 0,
    roll = 0
  },
  quadruped_Arm_right3 = {
    scale = 0.5,
    yaw = -90,
    pitch = 90,
    offset_x = 0,
    offset_y = 5,
    offset_z = 0,
    roll = 0
  },
  quadruped_Leg_left1 = {
    scale = 0.5,
    yaw = -90,
    pitch = 90,
    offset_x = 0,
    offset_y = 5,
    offset_z = 0,
    roll = 0
  },
  quadruped_Leg_left2 = {
    scale = 0.5,
    yaw = -90,
    pitch = 90,
    offset_x = 0,
    offset_y = 5,
    offset_z = 0,
    roll = 0
  },
  quadruped_Leg_left3 = {
    scale = 0.5,
    yaw = 90,
    pitch = -90,
    offset_x = 0,
    offset_y = 5,
    offset_z = 0,
    roll = 0
  },
  quadruped_Leg_right1 = {
    scale = 0.5,
    yaw = 90,
    pitch = -90,
    offset_x = 0,
    offset_y = 5,
    offset_z = 0,
    roll = 0
  },
  quadruped_Leg_right2 = {
    scale = 0.5,
    yaw = 90,
    pitch = -90,
    offset_x = 0,
    offset_y = 5,
    offset_z = 0,
    roll = 0
  },
  quadruped_Leg_right3 = {
    scale = 0.5,
    yaw = 90,
    pitch = -90,
    offset_x = 0,
    offset_y = 5,
    offset_z = 0,
    roll = 0
  },
  single_Body1 = {
    scale = 1,
    yaw = 90,
    pitch = 90,
    offset_x = 0,
    offset_y = 50,
    offset_z = 0,
    roll = 0
  }
}
_G.edit_fullycustommodel_config = {
  outermost = {
    offset_x = 0,
    offset_y = 100,
    offset_z = 0,
    roll = 0,
    yaw = -90,
    pitch = 0,
    scale = 1
  },
  normal = {
    offset_x = 0,
    offset_y = 0,
    offset_z = 0,
    roll = 0,
    yaw = 0,
    pitch = 0,
    scale = 1
  },
  example = {
    {
      tabName = 12675,
      example = {
        {
          20389,
          "fcmexample1"
        },
        {
          12679,
          "fcmexample2"
        }
      }
    },
    {
      tabName = 12676,
      example = {
        {
          12680,
          "fcmexample3"
        },
        {
          12681,
          "fcmexample4"
        },
        {
          12682,
          "fcmexample5"
        }
      }
    },
    {
      tabName = 12677,
      example = {
        {
          12683,
          "fcmexample6"
        },
        {
          12684,
          "fcmexample7"
        }
      }
    }
  }
}
_G.taming_savage_config = {
  heatvalue_small = 1,
  heatvalue_medium = 31,
  heatvalue_big = 71,
  heatvalue_max = 100,
  heatvalue_initial = 50,
  heatvalue_weak_rate = 200,
  raw_to_cooked = 200,
  cooked_to_burnt = 2400,
  tick_rate_small = 50,
  tick_rate_medium = 100,
  tick_rate_big = 200,
  dance_tick = 300,
  dance_pause_tick = 100,
  eat_tick = 200,
  eat_pause_tick = 100,
  dance_range = 3,
  awake_range = 10,
  max_attract_num = 6,
  playing_range = 20
}
_G.holy_tree_config = {growth_tick = 1500}
_G.StarList = {
  STAR_EARTH = 0,
  STAR_LIEYAN = 1,
  STAR_MENGYAN = 2
}
_G.StarInfoList = {
  {
    id = StarList.STAR_EARTH,
    name = 80003,
    level = 1,
    bkgfile = "ui/mobile/texture0/bigtex/pic_star_earth.png",
    tip = 80008
  },
  {
    id = StarList.STAR_LIEYAN,
    name = 80004,
    level = 2,
    bkgfile = "ui/mobile/texture0/bigtex/pic_star_fire.png",
    tip = 80009
  },
  {
    id = StarList.STAR_MENGYAN,
    name = 80005,
    level = 2,
    bkgfile = "ui/mobile/texture0/bigtex/pic_star_eyes.png",
    tip = 80010
  }
}
_G.StarStationTransferCost = {
  TRANSFERCOST_SAMESTAR = 1,
  TRANSFERCOST_CROSSSTAR_DEST_EARTH = 2,
  TRANSFERCOST_CROSSSTAR_DEST_LIEYAN = 5,
  TRANSFERCOST_CROSSSTAR_DEST_MENGYAN = 5
}

function ApplyBasketballConfig(config)
  if config then
    config.blockShot_cd_tick = basketball_config.blockShot_cd_tick
    config.steal_cd_tick = basketball_config.steal_cd_tick
    config.blockShot_height = basketball_config.blockShot_height
    config.bolckShot_special_height = basketball_config.bolckShot_special_height
    config.blockShot_special_cd_tick = basketball_config.blockShot_special_cd_tick
    config.phys_linear_damping = basketball_config.phys_linear_damping
    config.phys_Angular_damping = basketball_config.phys_Angular_damping
    config.phys_static_friciton = basketball_config.phys_static_friciton
    config.phys_dynamic_friciton = basketball_config.phys_dynamic_friciton
    config.phys_restitution = basketball_config.phys_restitution
    config.phys_mass = basketball_config.phys_mass
    config.basketball_way_move_ratio = basketball_config.basketball_way_move_ratio
    config.dribbing_move_ratio = basketball_config.dribbing_move_ratio
    config.charge_move_ratio = basketball_config.charge_move_ratio
    config.obstruct_move_ratio = basketball_config.obstruct_move_ratio
    config.basketframe_radius = basketball_config.basketframe_radius
    config.catch_ball_range = basketball_config.catch_ball_range
    config.catch_cd_tick = basketball_config.catch_cd_tick
    config.normal_catch_maxv = basketball_config.normal_catch_maxv
    config.invalid_catch_tick = basketball_config.invalid_catch_tick
    config.rush_cd_tick = basketball_config.rush_cd_tick
    config.rush_speed = basketball_config.rush_speed
    config.pb_full_charge_time = basketball_config.pb_full_charge_time
    config.pb_keep_full_charge_time = basketball_config.pb_keep_full_charge_time
    config.aim_adjust_region_distance = basketball_config.aim_adjust_region_distance
    config.aim_max_distance = basketball_config.aim_max_distance
    config.pass_ball_uint = basketball_config.pass_ball_uint
    config.pass_ball_uintY = basketball_config.pass_ball_uintY
    config.pb_initial_motionY = basketball_config.pb_initial_motionY
    config.pb_initial_minV = basketball_config.pb_initial_minV
    config.pass_hit_uintXZ = basketball_config.pass_hit_uintXZ
    config.shoot_uint = basketball_config.shoot_uint
    config.shoot_uintY = basketball_config.shoot_uintY
    config.shoot_initial_motionY = basketball_config.shoot_initial_motionY
    config.shoot_initial_minV = basketball_config.shoot_initial_minV
    config.shoot_hit_uintXZ = basketball_config.shoot_hit_uintXZ
    config.shoot_hold_time = basketball_config.shoot_hold_time
    config.play_ball_angularX_v = basketball_config.play_ball_angularX_v
    config.play_ball_angularY_v = basketball_config.play_ball_angularY_v
    config.play_ball_angularZ_v = basketball_config.play_ball_angularZ_v
    config.play_ball_hold_time = basketball_config.play_ball_hold_time
    config.can_knock_up_motion = basketball_config.can_knock_up_motion
    config.ball_knock_up_motionX = basketball_config.ball_knock_up_motionX
    config.ball_knock_up_motionY = basketball_config.ball_knock_up_motionY
    config.ball_knock_up_motionZ = basketball_config.ball_knock_up_motionZ
    config.grab_catch_maxv = basketball_config.grab_catch_maxv
    config.grab_stop_motion = basketball_config.grab_stop_motion
    config.grab_initial_v = basketball_config.grab_initial_v
    config.grab_box_ex_size = basketball_config.grab_box_ex_size
    config.grab_box_ex_height = basketball_config.grab_box_ex_height
    config.grab_move_time = basketball_config.grab_move_time
    config.grab_before_time = basketball_config.grab_before_time
    config.grab_cd_tick = basketball_config.grab_cd_tick
    config.dribbing_offset_angle = basketball_config.dribbing_offset_angle
    config.dribbing_offset_xz_fac = basketball_config.dribbing_offset_xz_fac
    config.dribble_rush_stop_motion = basketball_config.dribble_rush_stop_motion
    config.min_aim_region_unit = basketball_config.min_aim_region_unit
    config.aim_region_adjust_multiple = basketball_config.aim_region_adjust_multiple
    config.dribble_rush_cd = basketball_config.dribble_rush_cd
    config.dribble_sound_tick = basketball_config.dribble_sound_tick
    config.threshold = basketball_config.threshold
    config.select_range = basketball_config.select_range
  end
end

function ApplyBallConfig(config)
  if config then
    config.catch_ball_range = ball_config.catch_ball_range
    config.catch_cd_tick = ball_config.catch_cd_tick
    config.normal_catch_maxv = ball_config.normal_catch_maxv
    config.invalid_catch_tick = ball_config.invalid_catch_tick
    config.tackle_catch_maxv = ball_config.tackle_catch_maxv
    config.tackle_cd_tick = ball_config.tackle_cd_tick
    config.tackle_stop_motion = ball_config.tackle_stop_motion
    config.tackle_initial_v = ball_config.tackle_initial_v
    config.not_onground_tackle_radio = ball_config.not_onground_tackle_radio
    config.tackle_box_ex_size = ball_config.tackle_box_ex_size
    config.tackle_box_ex_height = ball_config.tackle_box_ex_height
    config.pass_ball_uint = ball_config.pass_ball_uint
    config.pass_ball_uintY = ball_config.pass_ball_uintY
    config.pb_initial_motionY = ball_config.pb_initial_motionY
    config.pb_jump_initial_motionY = ball_config.pb_jump_initial_motionY
    config.pb_offset_motionY = ball_config.pb_offset_motionY
    config.pb_initial_minV = ball_config.pb_initial_minV
    config.pb_jump_initial_minV = ball_config.pb_jump_initial_minV
    config.pb_full_charge_time = ball_config.pb_full_charge_time
    config.pb_keep_full_charge_time = ball_config.pb_keep_full_charge_time
    config.shoot_uint = ball_config.shoot_uint
    config.shoot_uintY = ball_config.shoot_uintY
    config.shoot_initial_motionY = ball_config.shoot_initial_motionY
    config.shoot_jump_initial_motionY = ball_config.shoot_jump_initial_motionY
    config.shoot_offset_motionY = ball_config.shoot_offset_motionY
    config.shoot_initial_minV = ball_config.shoot_initial_minV
    config.shoot_jump_initial_minV = ball_config.shoot_jump_initial_minV
    config.shoot_full_charge_time = ball_config.shoot_full_charge_time
    config.shoot_keep_full_charge_time = ball_config.shoot_keep_full_charge_time
    config.ignore_delay_max_charge = ball_config.ignore_delay_max_charge
    config.strength_charge = ball_config.strength_charge
    config.kick_ball_angularX_v = ball_config.kick_ball_angularX_v
    config.kick_ball_angularY_v = ball_config.kick_ball_angularY_v
    config.kick_ball_angularZ_v = ball_config.kick_ball_angularZ_v
    config.physXscene_gravity = ball_config.physXscene_gravity
    config.phys_linear_damping = ball_config.phys_linear_damping
    config.phys_Angular_damping = ball_config.phys_Angular_damping
    config.phys_static_friciton = ball_config.phys_static_friciton
    config.phys_dynamic_friciton = ball_config.phys_dynamic_friciton
    config.phys_restitution = ball_config.phys_restitution
    config.phys_mass = ball_config.phys_mass
    config.section_static_friciton = ball_config.section_static_friciton
    config.section_dynamic_friciton = ball_config.section_dynamic_friciton
    config.section_restitution = ball_config.section_restitution
    config.hit_ball_motionX = ball_config.hit_ball_motionX
    config.hit_ball_motionY = ball_config.hit_ball_motionY
    config.hit_ball_motionZ = ball_config.hit_ball_motionZ
    config.threshold = ball_config.threshold
    config.soundrange = ball_config.soundrange
    config.can_knock_up_motion = ball_config.can_knock_up_motion
    config.ball_knock_up_motionX = ball_config.ball_knock_up_motionX
    config.ball_knock_up_motionY = ball_config.ball_knock_up_motionY
    config.ball_knock_up_motionZ = ball_config.ball_knock_up_motionZ
    config.football_way__move_ratio = ball_config.football_way__move_ratio
    config.catch_ball_move_ratio = ball_config.catch_ball_move_ratio
    config.charge_move_speed_ratio = ball_config.charge_move_speed_ratio
    config.weidgt = ball_config.weidgt
  else
    print("kekeke BallConfig nil")
  end
end

function ApplyRocketConfig(config)
  if config then
    config.flying_v = rocket_config.flying_v
    config.drop_v = rocket_config.drop_v
    config.landing_v = rocket_config.landing_v
    config.add_v = rocket_config.add_v
    config.add_max_v = rocket_config.add_max_v
    config.rotate = rocket_config.rotate
    config.landing_height = rocket_config.landing_height
    config.flying_ticks = rocket_config.flying_ticks
    config.dismount_state = rocket_config.dismount_state
  else
    print("kekeke RocketConfig nil")
  end
end

function ApplyNpcConfig(config)
  if config then
    config.namedisplay_dist = npc_config.namedisplay_dist
    config.namedisplay_offset_y = npc_config.namedisplay_offset_y
  else
    print("kekeke ApplyNpcConfig nil")
  end
end

function ApplyHPProgressConfig(config)
  if config then
    config.color_self_r = 255
    config.color_self_g = 255
    config.color_self_b = 255
    config.color_self_a = 255
    config.color_teammate_r = 255
    config.color_teammate_g = 255
    config.color_teammate_b = 255
    config.color_teammate_a = 255
    config.color_enemy_r = 255
    config.color_enemy_g = 255
    config.color_enemy_b = 255
    config.color_enemy_a = 255
    config.progress_display_dist = 3200
    config.text_display_dist = 1600
    config.interval_to_name = 15
    config.min_width = 60
    config.max_width = 200
    config.max_hight = 20
  else
    print("kekeke ApplyHPProgressConfig nil")
  end
end

function ApplyArmorProgressConfig(config)
  if config then
    config.color_self_r = 255
    config.color_self_g = 255
    config.color_self_b = 255
    config.color_self_a = 255
    config.color_teammate_r = 255
    config.color_teammate_g = 255
    config.color_teammate_b = 255
    config.color_teammate_a = 255
    config.color_enemy_r = 255
    config.color_enemy_g = 255
    config.color_enemy_b = 255
    config.color_enemy_a = 255
    config.progress_display_dist = 3200
    config.text_display_dist = 1600
    config.interval_to_name = 3
    config.min_width = 60
    config.max_width = 200
    config.max_hight = 3
  else
    print("kekeke ApplyHPProgressConfig nil")
  end
end

function ApplyHPChangeEffectConfig(config)
  if config then
    config.per_actor_font_limit = 20
    config.font_size = 16
    config.font_size_critical = 24
    config.offset_eye = 20
    config.offset_y_rate = 1
    config.first_view_offset_y_rate = 0.5
    config.over_view_offset_y_rate = 0.5
    config.alhpa_end = 100
    config.main_angle = 90
    config.mob_angle = 90
    config.move_distance = 150
    config.time = 1
    config.display_dist = 6400
    config.ZTest = false
    config.color_self_r = 255
    config.color_self_g = 61
    config.color_self_b = 43
    config.color_self_a = 255
    config.color_critical_r = 255
    config.color_critical_g = 218
    config.color_critical_b = 10
    config.color_critical_a = 255
    config.color_add_r = 74
    config.color_add_g = 218
    config.color_add_b = 10
    config.color_add_a = 255
    config.color_else_r = 255
    config.color_else_g = 255
    config.color_else_b = 255
    config.color_else_a = 255
  else
    print("kekeke ApplyHPChangeEffectConfig nil")
  end
end

function ApplyHolyTreeConfig(config)
  if config then
    config.growth_tick = holy_tree_config.growth_tick
  else
    print("kekeke ApplyHolyTreeConfig nil")
  end
end

function ApplyCanvasConfig(config)
  if config then
    config.rate = 0.2
    config.interval = 120
  else
    print("kekeke ApplyCanvasConfig nil")
  end
end

function ApplyPhysXConfig(config)
  if config then
    config.enable = physx_config.enable
    config.mass_limit = physx_config.mass_limit
    config.force_collide = physx_config.force_collide
    config.force_interact = physx_config.force_interact
    config.mass_scale = physx_config.mass_scale
    config.hotcrystal_fly_velocity = physx_config.hotcrystal_fly_velocity
    config.spring_gold_velocity = physx_config.spring_gold_velocity
    config.spring_iron_velocity = physx_config.spring_iron_velocity
    config.catapult_velocity = physx_config.catapult_velocity
    config.explosion_velocity = physx_config.explosion_velocity
    config.spring_gold_push_force = physx_config.spring_gold_push_force
    config.spring_iron_push_force = physx_config.spring_iron_push_force
    config.spring_gold_push_force_enlarge = physx_config.spring_gold_push_force_enlarge
    config.spring_iron_push_force_enlarge = physx_config.spring_iron_push_force_enlarge
  else
    print("kekeke ApplyPhysXConfig nil")
  end
end

function ApplyVehicleConfig(config)
  if config then
    config.drive_direction = vehicle_config.drive_direction
    config.steering_direction = vehicle_config.steering_direction
    config.steering_rate = vehicle_config.steering_rate
    config.recover_mode = vehicle_config.recover_mode
    config.left_key = vehicle_config.left_key
    config.right_key = vehicle_config.right_key
    config.icon_wheel = vehicle_config.icon_wheel
    config.wheeltravel_sound = vehicle_config.wheeltravel_sound
    config.wheeltravel_sound_volume = vehicle_config.wheeltravel_sound_volume
    config.wheeltravel_val1 = vehicle_config.wheeltravel_val1
    config.wheeltravel_val2 = vehicle_config.wheeltravel_val2
    config.wheeltravel_sound_speed = vehicle_config.wheeltravel_sound_speed
    config.max_torque = vehicle_config.max_torque
    config.max_omega = vehicle_config.max_omega
    config.max_speed = vehicle_config.max_speed
    config.chassis_high = vehicle_config.chassis_high
    config.startup_sound = vehicle_config.startup_sound
    config.startup_sound_volume = vehicle_config.startup_sound_volume
    config.startup_sound_threshold = vehicle_config.startup_sound_threshold
    config.work_sound = vehicle_config.work_sound
    config.work_sound_volume = vehicle_config.work_sound_volume
    config.work_sound_pitch = vehicle_config.work_sound_pitch
    config.work_sound_val1 = vehicle_config.work_sound_val1
    config.work_sound_val2 = vehicle_config.work_sound_val2
    config.engine_sound_speed = vehicle_config.engine_sound_speed
    config.engine_sound_delayspeed = vehicle_config.engine_sound_delayspeed
    config.engine_sound_delaytime = vehicle_config.engine_sound_delaytime
    config.brake_sound = vehicle_config.brake_sound
    config.brake_sound_volume = vehicle_config.brake_sound_volume
    config.brake_sound_threshold = vehicle_config.brake_sound_threshold
    config.forward_key = vehicle_config.forward_key
    config.backward_key = vehicle_config.backward_key
    config.engine_icon = vehicle_config.engine_icon
    config.leave_key = vehicle_config.leave_key
    config.seat_icon = vehicle_config.seat_icon
    config.reset_key = vehicle_config.reset_key
    config.reset_icon = vehicle_config.reset_icon
    config.linear_damping = vehicle_config.linear_damping
    config.angular_damping = vehicle_config.angular_damping
    config.speed1 = vehicle_config.speed1
    config.steer1 = vehicle_config.steer1
    config.speed2 = vehicle_config.speed2
    config.steer2 = vehicle_config.steer2
    config.speed3 = vehicle_config.speed3
    config.steer3 = vehicle_config.steer3
    config.speed4 = vehicle_config.speed4
    config.steer4 = vehicle_config.steer4
    config.brake_tick_limit = vehicle_config.brake_tick_limit
    config.attack_rate = vehicle_config.attack_rate
    config.collide_role_ratio = vehicle_config.collide_role_ratio
    config.update_mode = vehicle_config.update_mode
    config.tire_friction = vehicle_config.tire_friction
    config.mass_component = vehicle_config.mass_component
    config.mass_scale = vehicle_config.mass_scale
    config.inv_inertia_scale = vehicle_config.inv_inertia_scale
    config.inv_mass_scale = vehicle_config.inv_mass_scale
    config.energy_destroy_effect = vehicle_config.energy_destroy_effect
    config.energy_destroy_sound = vehicle_config.energy_destroy_sound
    config.mass_role = vehicle_config.mass_role
    config.collide_effect_speed = vehicle_config.collide_effect_speed
    config.collide_effect = vehicle_config.collide_effect
    config.collide_sound = vehicle_config.collide_sound
    config.create_effect = vehicle_config.create_effect
    config.create_effect_range = vehicle_config.create_effect_range
    config.create_sound = vehicle_config.create_sound
    config.create_sound_volume = vehicle_config.create_sound_volume
    config.propeller_lens_tensile = vehicle_config.propeller_lens_tensile
    config.joint_mass = vehicle_config.joint_mass
    config.revolute_stiffness = vehicle_config.revolute_stiffness
    config.revolute_damping = vehicle_config.revolute_damping
    config.prismatic_stiffness = vehicle_config.prismatic_stiffness
    config.prismatic_damping = vehicle_config.prismatic_damping
    config.arm_prismatic_stiffness = vehicle_config.arm_prismatic_stiffness
    config.arm_prismatic_damping = vehicle_config.arm_prismatic_damping
    config.vehicle_liner_max_speed = vehicle_config.vehicle_liner_max_speed
    config.vehicle_liner_add_speed = vehicle_config.vehicle_liner_add_speed
    config.vehicle_s_liner_add_speed = vehicle_config.vehicle_s_liner_add_speed
    config.vehicle_reference_mass = vehicle_config.vehicle_reference_mass
    config.vehicle_curve = vehicle_config.vehicle_curve
    config.wing_force_ratio = vehicle_config.wing_force_ratio
    config.wing_force_ratio_car = vehicle_config.wing_force_ratio_car
    config.wing_height_limit_min = vehicle_config.wing_height_limit_min
    config.wing_height_limit_max = vehicle_config.wing_height_limit_max
    config.wing_height_ratio_min = vehicle_config.wing_height_ratio_min
    config.emp_force_ratio = vehicle_config.emp_force_ratio
    config.emp_force_ratio_car = vehicle_config.emp_force_ratio_car
    config.staticFriction_no_wheel = vehicle_config.staticFriction_no_wheel
    config.dynamicFriction_no_wheel = vehicle_config.dynamicFriction_no_wheel
    config.restitution_no_wheel = vehicle_config.restitution_no_wheel
    config.staticFriction = vehicle_config.staticFriction
    config.dynamicFriction = vehicle_config.dynamicFriction
    config.restitution = vehicle_config.restitution
  else
    print("kekeke ApplyVehicleConfig nil")
  end
end

function ApplyCustomModelConfig(config)
  if config then
    config.fpp_scale = custommodel_config.fpp_scale
    config.fpp_x = custommodel_config.fpp_x
    config.fpp_y = custommodel_config.fpp_y
    config.fpp_z = custommodel_config.fpp_z
    config.tpp_scale = custommodel_config.tpp_scale
    config.tpp_x = custommodel_config.tpp_x
    config.tpp_y = custommodel_config.tpp_y
    config.tpp_z = custommodel_config.tpp_z
    config.hand_y = custommodel_config.hand_y
  else
    print("kekeke ApplyCustomModelConfig nil")
  end
end

function ApplyEditActorModelConfig(config)
  if config then
    for k, v in pairs(edit_actormodel_config) do
      local info = config:getEditActorModelConfigInfo(k, true)
      if info then
        info.scale = v.scale
        info.yaw = v.yaw
        info.pitch = v.pitch
        info.offset_x = v.offset_x
        info.offset_y = v.offset_y
        info.offset_z = v.offset_z
        info.roll = v.roll
      end
    end
  else
    print("kekeke ApplyEditActorModelConfig nil")
  end
end

function ApplyEditFullyCustomModelConfig(config)
  if config then
    config.offset_x = edit_fullycustommodel_config.offset_x
    config.offset_y = edit_fullycustommodel_config.offset_y
    config.offset_z = edit_fullycustommodel_config.offset_z
    config.roll = edit_fullycustommodel_config.roll
    config.yaw = edit_fullycustommodel_config.yaw
    config.pitch = edit_fullycustommodel_config.pitch
    config.scale = edit_fullycustommodel_config.scale
  else
    print("kekeke ApplyEditFullyCustomModelConfig nil")
  end
end

function ApplyTamingSavageConfig(config)
  if config then
    config.heatvalue_small = taming_savage_config.heatvalue_small
    config.heatvalue_medium = taming_savage_config.heatvalue_medium
    config.heatvalue_big = taming_savage_config.heatvalue_big
    config.heatvalue_max = taming_savage_config.heatvalue_max
    config.heatvalue_initial = taming_savage_config.heatvalue_initial
    config.heatvalue_weak_rate = taming_savage_config.heatvalue_weak_rate
    config.raw_to_cooked = taming_savage_config.raw_to_cooked
    config.cooked_to_burnt = taming_savage_config.cooked_to_burnt
    config.tick_rate_small = taming_savage_config.tick_rate_small
    config.tick_rate_medium = taming_savage_config.tick_rate_medium
    config.tick_rate_big = taming_savage_config.tick_rate_big
    config.dance_tick = taming_savage_config.dance_tick
    config.dance_pause_tick = taming_savage_config.dance_pause_tick
    config.eat_tick = taming_savage_config.eat_tick
    config.eat_pause_tick = taming_savage_config.eat_pause_tick
    config.dance_range = taming_savage_config.dance_range
    config.awake_range = taming_savage_config.awake_range
    config.max_attract_num = taming_savage_config.max_attract_num
    config.playing_range = taming_savage_config.playing_range
  end
end

function ApplyPixelMapConfig(config)
  if config then
    config.isEnable = 1
    config.normalLight = 0.8
    config.edgeFaceLight = 1.1
    config.edgeFaceLight1 = 0.9
    config.edgeBackLight = 0.5
    config.edgeBackLight1 = 0.6
    config.viewRadius = 8
    config.createShape = 0
    config.unitMax = 40
  else
    print("kekeke ApplyPixelMapConfig nil")
  end
end

function ApplyBirthBuilderConfig(config)
  if config then
    config.useClipSurround = true
    config.useBuildFoundation = true
    config.clipBlockId = 101
    config.useBiomeBlock = true
    config.maxClipRange = 5
    config.fillBlockId = 101
    config.maxFillDepth = 20
    config.waterFill = false
    config.distance = 20
    config.dir = 3
    config.filePath = "voxel/XSJX.vmo"
  else
    print("kekeke ApplyBirthBuilderConfig nil")
  end
end

function ApplyBirthBuilderConfig(config)
  if config then
    config.useClipSurround = true
    config.useBuildFoundation = true
    config.clipBlockId = 101
    config.useBiomeBlock = true
    config.maxClipRange = 7
    config.fillBlockId = 101
    config.maxFillDepth = 20
    config.waterFill = false
    config.distance = 20
    config.dir = 3
    config.filePath = "voxel/XSJX.vmo"
  else
    print("kekeke ApplyBirthBuilderConfig nil")
  end
end

function ApplySurviveGameConfig()
  if WorldMgr and WorldMgr.getSurviveGameConfig then
    local config = WorldMgr:getSurviveGameConfig()
    if config then
      if config.basketballConfig then
        ApplyBasketballConfig(config.basketballConfig)
      end
      if config.ballconfig then
        ApplyBallConfig(config.ballconfig)
      end
      if config.rocketconfig then
        ApplyRocketConfig(config.rocketconfig)
      end
      if config.npcconfig then
        ApplyNpcConfig(config.npcconfig)
      end
      if config.physxconfig then
        ApplyPhysXConfig(config.physxconfig)
      end
      if config.vehicleconfig then
        ApplyVehicleConfig(config.vehicleconfig)
      end
      if config.custommodelconfig then
        ApplyCustomModelConfig(config.custommodelconfig)
      end
      if config.editactormodelcfg then
        ApplyEditActorModelConfig(config.editactormodelcfg)
      end
      if config.tamingsavagecfg then
        ApplyTamingSavageConfig(config.tamingsavagecfg)
      end
      if config.hpprogresscfg then
        ApplyHPProgressConfig(config.hpprogresscfg)
      end
      if config.hpchangeeffectcfg then
        ApplyHPChangeEffectConfig(config.hpchangeeffectcfg)
      end
      if config.holytreecfg then
        ApplyHolyTreeConfig(config.holytreecfg)
      end
      if config.armorprogresscfg then
        ApplyArmorProgressConfig(config.armorprogresscfg)
      end
      if config.canvasconfig then
        ApplyCanvasConfig(config.canvasconfig)
      end
      if config.pixelMapConfig then
        ApplyPixelMapConfig(config.pixelMapConfig)
      end
      if config.birthPointBuilderConfig then
        ApplyBirthBuilderConfig(config.birthPointBuilderConfig)
      end
    else
      print("kekeke getSurviveGameConfig nil")
    end
  else
    print("kekeke CurWorld nil or getSurviveGameConfig nil")
  end
end
