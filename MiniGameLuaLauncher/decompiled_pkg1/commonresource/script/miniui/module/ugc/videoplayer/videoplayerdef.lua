VideoplayerDef = {}
VideoplayerDef.ui_event = {
  show_full_screen_event = "show_full_screen_event",
  show_middle_frame_event = "show_middle_frame_event",
  show_small_frame_event = "show_small_frame_event",
  refresh_search_schedule = "refresh_search_schedule",
  enable_drag_event = "enable_drag_event",
  show_replay_event = "show_replay_event",
  show_loading_event = "show_loading_event",
  show_network_error_event = "show_network_error_event",
  update_video_time = "update_video_time"
}
VideoplayerDef.mediaSize_type = {
  nothing = -1,
  video_small = 3,
  video_middle = 4,
  video_full = 5
}
VideoplayerDef.mediaSize = {
  small = {width = 394, height = 300},
  middle = {width = 640, height = 480}
}
VideoplayerDef.video_const_data = {id = 100001, time = 15}
VideoplayerDef.video_event = {
  resume_video_event = "resume_video_event",
  pause_video_event = "pause_video_event",
  fast_backward = "fast_backward",
  fast_forward = "fast_forward",
  time_over = "time_over",
  reset_play = "reset_play",
  slider_change = "slider_change"
}
VideoplayerDef.video_status = {
  play = 0,
  pause = 1,
  stop = 2,
  loading = 3,
  network_error = 4,
  over = 5
}
