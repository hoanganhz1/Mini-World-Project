g_tblCameraOptions = {
  [0] = {
    title = 0,
    options = {
      {option = 6096, value = CCG_BACKVIEW},
      {option = 6097, value = CCG_FLATVIEW},
      {option = 6098, value = CCG_TOPVIEW}
    }
  },
  [1] = {
    title = 6099,
    options = {
      {option = 6100, value = CCT_SCREEN_CENTER},
      {option = 6101, value = CCT_BODY_EYES}
    }
  },
  [2] = {
    title = 6102,
    options = {
      {option = 6106, value = CML_NO_LIMIT},
      {option = 6103, value = CML_ONLY_X},
      {option = 6104, value = CML_ONLY_Y},
      {option = 6105, value = CML_ONLY_XY}
    }
  },
  [3] = {
    title = 6107,
    options = {
      {option = 6108, value = CAR_FOLLOWED_CAMERA},
      {option = 6109, value = CAR_FIXED_CAMERA}
    }
  },
  [4] = {
    title = 6110,
    options = {
      {option = 6111, value = CRT_CAMERA_AND_BODY},
      {option = 6112, value = CRT_NOTHING},
      {option = 6113, value = CRT_ONLY_BODY},
      {option = 6114, value = CRT_ONLY_CAMERA}
    }
  },
  [5] = {
    title = 6115,
    options = {
      {option = 6106, value = CRL_NO_LIMIT},
      {option = 6103, value = CRL_ONLY_X},
      {option = 6104, value = CRL_ONLY_Y}
    }
  },
  [6] = {
    title = 6116,
    options = {
      {option = 6117, value = CFBD_NO_TURN_FACE},
      {option = 6118, value = CFBD_YES_TURN_FACE}
    }
  },
  [7] = {
    title = 6218,
    options = {
      {option = 6220, value = CAZ_AUTO_ZOOM_NO},
      {option = 6219, value = CAZ_AUTO_ZOOM_YES}
    }
  }
}
g_tblDefaultSet = {
  [0] = {
    [0] = 0,
    [1] = 1,
    [2] = 1,
    [3] = 1,
    [4] = 1,
    [5] = 1,
    [6] = 1,
    [7] = 2,
    fov = 75
  },
  [1] = {
    [0] = 1,
    [1] = 1,
    [2] = 1,
    [3] = 1,
    [4] = 1,
    [5] = 1,
    [6] = 1,
    [7] = 2,
    fov = 75
  },
  [2] = {
    [0] = 2,
    [1] = 2,
    [2] = 3,
    [3] = 1,
    [4] = 3,
    [5] = 3,
    [6] = 2,
    [7] = 1,
    fov = 75
  },
  [3] = {
    [0] = 3,
    [1] = 2,
    [2] = 1,
    [3] = 1,
    [4] = 3,
    [5] = 2,
    [6] = 1,
    [7] = 1,
    fov = 75
  }
}

local function CanShow()
  if not CurWorld:isGameMakerMode() then
    return false
  end
  local worldDesc = AccountManager:findWorldDesc(CurWorld:getOWID())
  if worldDesc ~= nil and worldDesc.realowneruin ~= 0 and worldDesc.owneruin ~= worldDesc.realowneruin then
    return false
  end
  return true
end

function CameraFrameShow()
  if not CanShow() then
    return
  end
  local foldAll
  if IsUGCEditing() then
    foldAll = false
  end
  SceneEditorUIInterface:OpenUI("CameraFrameMain", "miniui/miniworld/cameraFrame", "CameraFrameAutoGen", {foldAll = foldAll, isFromUGCCameraSetting = false})
end

function CameraFrameShowForUGCCameraSetting()
  if not CanShow() then
    return
  end
  local foldAll = false
  SceneEditorUIInterface:OpenUI("CameraFrameMain", "miniui/miniworld/cameraFrame", "CameraFrameAutoGen", {foldAll = foldAll, isFromUGCCameraSetting = true})
end

function CameraFrameCloseBtn_OnClick()
  GetInst("MiniUIManager"):CloseUI("CameraFrameAutoGen")
end

function GetDefaultCameraConfig(config, config_index)
  config:setOption(CAMERA_OPTION_INDEX_CONFIG_SET, config_index)
  config:setOption(CAMERA_OPTION_INDEX_CROSSHAIR, g_tblCameraOptions[CAMERA_OPTION_INDEX_CROSSHAIR].options[g_tblDefaultSet[config_index][CAMERA_OPTION_INDEX_CROSSHAIR]].value)
  config:setOption(CAMERA_OPTION_INDEX_MOVEMENT_LIMIT, g_tblCameraOptions[CAMERA_OPTION_INDEX_MOVEMENT_LIMIT].options[g_tblDefaultSet[config_index][CAMERA_OPTION_INDEX_MOVEMENT_LIMIT]].value)
  config:setOption(CAMERA_OPTION_INDEX_CAMERA_MOTION, g_tblCameraOptions[CAMERA_OPTION_INDEX_CAMERA_MOTION].options[g_tblDefaultSet[config_index][CAMERA_OPTION_INDEX_CAMERA_MOTION]].value)
  config:setOption(CAMERA_OPTION_INDEX_ROTATING, g_tblCameraOptions[CAMERA_OPTION_INDEX_ROTATING].options[g_tblDefaultSet[config_index][CAMERA_OPTION_INDEX_ROTATING]].value)
  config:setOption(CAMERA_OPTION_INDEX_ROTATING_LIMIT, g_tblCameraOptions[CAMERA_OPTION_INDEX_ROTATING_LIMIT].options[g_tblDefaultSet[config_index][CAMERA_OPTION_INDEX_ROTATING_LIMIT]].value)
  config:setOption(CAMERA_OPTION_INDEX_FACE, g_tblCameraOptions[CAMERA_OPTION_INDEX_FACE].options[g_tblDefaultSet[config_index][CAMERA_OPTION_INDEX_FACE]].value)
  config:setOption(CAMERA_OPTION_INDEX_AUTO_ZOOM, g_tblCameraOptions[CAMERA_OPTION_INDEX_AUTO_ZOOM].options[g_tblDefaultSet[config_index][CAMERA_OPTION_INDEX_AUTO_ZOOM]].value)
  config:setFov(g_tblDefaultSet[config_index].fov)
end
