_G.IsUIStageEnable = true
_G.UIStageState = {UI_STAGE_STATE_ACTIVE = 1, UI_STAGE_STATE_PAUSE = 2}
_G.UIStageLoadResult = {
  UI_STAGE_LOAD_ERROR = -1,
  UI_STAGE_LOAD_CONTINUE = 0,
  UI_STAGE_LOAD_FINISH = 1
}
_G.UIStageOpenWay = {
  UI_STAGE_OPEN_WAY_REPLACE = 1,
  UI_STAGE_OPEN_WAY_PUSH = 2,
  UI_STAGE_OPEN_WAY_CLEAR = 3
}
_G.UILoadingStyle = {UI_LOADING_STYLE_NO = 0}
_G.UIFrameType = {
  UI_FRAME_NONE = 0,
  UI_FRAME_NORMAL = 1,
  UI_FRAME_MVC = 2,
  UI_FRAME_MINIUI = 3
}

function UIStageGetNewStage(stageName)
  return SandboxClass.UIStageBase:new()
end
