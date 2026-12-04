_G.DynamicConfigName = {
  task_list = "task_list",
  notice_list = "notice_list",
  dynamic_entry = "dynamic_entry",
  multigame_rank_lua = "multigame_rank_lua",
  exchange_list = "exchange_list",
  activity_list = "activity_list",
  activity_center_json = "activity_center_json",
  gift_config = "gift_config",
  buy_mall = "buy_mall",
  discount_mall = "discount_mall"
}
local config = {
  [DynamicConfigName.discount_mall] = {},
  [DynamicConfigName.gift_config] = {},
  [DynamicConfigName.buy_mall] = {},
  redpoint_list = {
    default_path = "csvdef/utf8/redpoint_list.csv"
  },
  [DynamicConfigName.multigame_rank_lua] = {},
  [DynamicConfigName.dynamic_entry] = {},
  [DynamicConfigName.notice_list] = {},
  [DynamicConfigName.exchange_list] = {},
  [DynamicConfigName.task_list] = {},
  [DynamicConfigName.activity_list] = {},
  [DynamicConfigName.activity_center_json] = {}
}
return config
