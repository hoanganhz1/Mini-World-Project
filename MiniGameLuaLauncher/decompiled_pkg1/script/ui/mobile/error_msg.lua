local setmetatable = _G.setmetatable
local getmetatable = _G.getmetatable
local table = _G.table
local string = _G.string
local tostring = _G.tostring
local tonumber = _G.tonumber
local type = _G.type
local os = _G.os
local next = _G.next
ns_error_msg = {}
ns_error_msg.msg_dict = {
  zip_file_full = 9768,
  error_password = 3115,
  error_expire_time = 9590,
  expire_time = 9590,
  error_params = 9624,
  game_is_online = 9592,
  game_not_online = 9546,
  player_full = 9616,
  error_wid = 9628,
  error_no_wdesc = 9629,
  error_create_zip = 9629,
  error_wid_or_file_id = 9628,
  error_zip_not_exist = 9629,
  error_unzip = 9629,
  error_cleanup_room = 9630,
  error_op = "error_op",
  error_wid_not_set = 9504,
  error_stat_not_RUNNING = 9546,
  error_player_max = 9618,
  error_duration_lg_180 = 9617,
  cost_fail = 709,
  price_error = 9618,
  not_buy_room_before = 9631,
  error_getStartConfig = 9628,
  error_start_game_playernum = 9618,
  error_password_too_long = 3115,
  error_start_game_params = 9628,
  start_fail = 9844,
  start_interval_limit = 9844,
  error_get_available_port = 9844,
  error_worldid = 9844,
  room_name_check_time_out = 9844,
  room_name_dirty = 9844,
  room_memo_check_time_out = 9844,
  room_memo_dirty = 9844,
  passcard_expire_time = 9844,
  no_room = 9844,
  sys_node_error = 9844,
  error_group_server_url_config = 9844,
  error_uin_or_room_id2 = 9844,
  error_uin_or_room_id3 = 9844,
  white_existed = 9619,
  black_existed = 9620,
  not_found = 9621,
  error_m1_full = 9622,
  error_m2_full = 9623,
  error_room_type = 9618,
  error_duration_day = 9618,
  error_update = 9633,
  room_id_limit = 9632,
  error_cost_num = 9618,
  error_cant_buy_room = 9527,
  black_list = 9528,
  not_in_white_list = 9529,
  not_friend = 9646,
  map_added = 3890,
  list_size_limit = 9701,
  not_login1 = 16323,
  file_size_error = 16324,
  error_file_size_large = 16325,
  error_res_list_full = 16326,
  error_res_total_size = 16327,
  res_is_using = 16329,
  res_not_found = 16330,
  error_goods_type = 16331,
  error_goods_name_empty = 16332,
  goods_list_full = 16333,
  error_src_list = 16334,
  error_res_is_using = 16335,
  error_empty_list_detail = 16336,
  error_uin_goods_id = 16337,
  error_goods_not_exist = 16338,
  error_goods_not_retry = 16339,
  error_goods_not_belong = 16340,
  error_uin = 16341,
  error_op = 16342,
  error_self_goods = 16343,
  error_already_pdc = 16344,
  error_goods_name_nil = 16345,
  error_goods_main_nil = 16346,
  sys_error = 16347,
  error_system = 16348,
  goods_name_check_time_out = 16355,
  goods_name_dirty = 16356,
  goods_desc_check_time_out = 16357,
  goods_desc_dirty = 16358,
  error_res_id = 16363,
  down_count_empty = 16366,
  goods_off = 16367,
  goods_fail_fate = 16368,
  goods_down_forbid = 16369,
  error_goods_retry_fail = 16370,
  sys_cm_ban = 16371,
  forbid_add_goods = 4746,
  game_ver_low = 158,
  black_stat = 10650,
  noRealNameMobile00 = 100218,
  noRealNameMobile01 = 10643,
  noRealNameMobile10 = 22037,
  error_max_buy = 9773,
  error_this_mapid_not_bind_mapid = 9774,
  not_template = 34439,
  not_buy = 9271,
  not_checked = 34438,
  temptype_error = 34440,
  not_self_map = 34643,
  params_error = 16314,
  maintain_not_m1 = 9547,
  no_node_url = 9590,
  error_goods_is_checking_not_del = 33219,
  error_goods_is_fail_fate = 33220,
  success = 41373,
  param_error = 41374,
  sign_error = 41375,
  item_less_error = 41376,
  item_xls_error = 41377,
  item_config_error = 41378,
  item_id_error = 41379,
  manor_coin_less = 41012,
  manor_level_less = 41381,
  manor_not_owner_op = 41435,
  manor_banned_error = 3632,
  manor_costtype_not_exist_error = 41380,
  cooking_bench_has_learn = 41583,
  playing_data_error = 41436,
  playing_mult_goods_error = 41437,
  playing_goods_id_error = 41438,
  playing_goods_num_not_enough = 41382,
  building_bag_read_bag_error = 41383,
  building_bag_param_costitems_error = 4028,
  building_bag_item_locked = 41059,
  building_bag_item_notneed_unlock = 41439,
  building_bag_item_unlocked = 41385,
  building_bag_unlock_groupreward_not_available = 41386,
  building_bag_unlock_groupreward_available = 41387,
  building_bag_unlock_groupreward_received = 41388,
  farmlandid_error = 41440,
  farm_unlock_failed = 41389,
  farm_unlock_level_failed = 41390,
  farm_is_unlock_error = 41441,
  farm_is_use_error = 41391,
  farm_seed_info_error = 41442,
  farm_seed_state_error = 41443,
  farm_seed_tree_pos_error = 41495,
  breed_Ranch_level_error = 41444,
  breed_next_level_error = 41392,
  breed_animal_seed_info_error = 41393,
  breed_unlock_level_failed = 41390,
  breed_animal_seed_id_error = 41445,
  breed_animal_info_error = 41395,
  breed_animal_food_id_error = 41396,
  breed_animal_hunger_error = 41397,
  breed_animal_hunger_time_error = 41398,
  breed_animal_maturity_error = 41399,
  breed_animal_growing_error = 41400,
  breed_animal_not_hunger_error = 41401,
  breed_animal_growth_time_error = 41402,
  breed_animal_unkown_error = 41403,
  breed_animal_childhood_error = 41404,
  breed_Ranch_not_info_error = 41405,
  breed_Ranch_upper_limit_error = 41406,
  prayer_tree_info_error = 41407,
  prayer_open_info_error = 41408,
  prayer_ballot_time_error = 41409,
  prayer_Random_time_error = 41410,
  prayer_tree_not_create_error = 41411,
  prayer_data_error = 41412,
  prayer_tree_exist = 41413,
  prayer_tree_grown_error = 41414,
  prayer_tree_wish_start_error = 41415,
  prayer_tree_config_error = 41416,
  prayer_tree_wish_time_error = 41417,
  prayer_tree_not_owner_error = 41446,
  prayer_tree_have_wish_error = 41418,
  prayer_tree_reuse_open_error = 41419,
  pet_grid_config_error = 41447,
  pet_info_not_exist_error = 41448,
  pet_config_not_exist_error = 41449,
  pet_exp_not_enough_error = 41420,
  pet_item_num_not_enough_error = 41421,
  pet_grid_has_unlocak_error = 41422,
  pet_max_state_error = 41423,
  pet_create_data_failed_error = 41450,
  pet_explore_config_error = 41424,
  pet_event_config_error = 41425,
  pet_event_pack_config_error = 41426,
  pet_explore_maxpetnum_error = 41427,
  pet_grid_max_error = 41428,
  pet_is_fatigue_state_error = 41429,
  pet_explore_not_exist_error = 41451,
  pet_explore_is_start_error = 41430,
  pet_is_explore_state_error = 41555,
  pet_is_feed_weight_error = 41688,
  pet_is_specialskill_error = 41684,
  pet_not_temp_training_attr = 101038,
  pet_training_action_error = 101039,
  draw_open_time_error = 41452,
  draw_ver_less_error = 41453,
  draw_env_debug_error = 41454,
  draw_param_costitems_error = 4028,
  draw_xls_error = 41464,
  draw_open_time_begin_error = 41079,
  draw_open_time_end_error = 41080,
  manor_lv_config_error = 41456,
  manor_max_lv = 41431,
  craft_has_unlocked = 41432,
  craft_locked = 41433,
  craft_not_need_unlock = 41457,
  building_max_level = 41434,
  building_param_costitems_error = 4028,
  account_bag_item_less = 41459,
  account_query_error = 41460,
  account_minicoin_less = 456,
  account_minibean_less = 41013,
  account_minidian_less = 30123,
  account_coin_cant_add = 41479,
  lua_config_error_ver = 158,
  lua_config_error_apiid = 3479,
  shop_sell_uplimit_error = 3293,
  shop_trade_info_error = 41378,
  item_coin_id_error = 40950,
  playing_not_item_type_error = 40951,
  building_bag_not_item_type_error = 40952,
  farm_land_has_open_error = 41516,
  farm_land_has_close_error = 41517,
  farm_land_num_is_not_enough = 41518,
  farm_breed_use_manure_has_ing = 41521,
  farm_use_manure_type_error = 41514,
  breed_has_been_harvested_error = 41524,
  task_not_allowed_giveup = 101100,
  task_is_giveup = 101101,
  task_daily_completed_limit = 101102,
  task_giveup_times_limit = 101103,
  ["\230\147\141\228\189\156\232\191\135\229\191\171,\232\175\183\231\168\141\229\144\142\229\134\141\232\175\149"] = 70723
}

function ns_error_msg.show(msg_, p_second_, withoutFilter)
  local second_ = p_second_ or 5
  local errorStr = ""
  if type(msg_) == "table" then
    if type(msg_.msg) == "string" then
      if msg_.flag and type(msg_.flag) == "string" then
        if msg_.flag == "01" or msg_.flag == "10" or msg_.flag == "00" then
          errorStr = ns_error_msg.GetS(msg_.msg .. msg_.flag)
          ShowGameTipsWithoutFilter(errorStr, second_)
        else
          errorStr = ns_error_msg.GetS(msg_.msg)
          ShowGameTips(errorStr, second_)
        end
      else
        errorStr = ns_error_msg.GetS(msg_.msg, msg_.ret)
        if withoutFilter then
          ShowGameTipsWithoutFilter(errorStr)
        else
          ShowGameTips(errorStr, second_)
        end
      end
    elseif msg_.ret then
      errorStr = "error_ret:" .. msg_.ret
      ShowGameTips(errorStr, second_)
    else
      errorStr = uu.to_str(msg_)
      ShowGameTips(errorStr, second_)
    end
  elseif type(msg_) == "string" then
    errorStr = ns_error_msg.GetS(msg_)
    ShowGameTips(errorStr, second_)
  else
    errorStr = uu.to_str(msg_)
    ShowGameTips(errorStr, second_)
  end
  return errorStr
end

function ns_error_msg.GetS(msg_, ret)
  local msg_find_ = ns_error_msg.msg_dict[msg_]
  if msg_find_ then
    if type(msg_find_) == "number" then
      if type(ret) == "number" or type(ret) == "string" then
        return GetS(msg_find_, ret)
      end
      return GetS(msg_find_)
    elseif type(msg_find_) == "string" then
      return msg_find_
    end
  end
  return msg_
end
