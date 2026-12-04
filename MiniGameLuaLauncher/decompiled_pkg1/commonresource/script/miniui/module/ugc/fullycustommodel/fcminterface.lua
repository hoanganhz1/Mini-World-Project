function FCM_OnEvent(arg1)
  local function openFCMLoadingView(params)
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/common"
    })
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/common_comp"
    })
    GetInst("MiniUIManager"):OpenUI("FullyCustomLoading", "miniui/miniworld/ugc_fullyCustomModel", "FCMLoadingAutoGen", params)
  end
  
  local function openFCMSelectView()
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/common"
    })
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/common_comp"
    })
    GetInst("MiniUIManager"):OpenUI("FullyCustomModelSelect", "miniui/miniworld/ugc_fullyCustomModel", "FCMSelectAutoGen")
  end
  
  local function openFCMEditorView()
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/common"
    })
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/common_comp"
    })
    GetInst("MiniUIManager"):OpenUI("FullyCustomModelEditor", "miniui/miniworld/ugc_fullyCustomModel", "FCMEditorAutoGen")
  end
  
  local ugcMsgHandler = GetInst("UgcMsgHandler"):GetGameUI()
  local eventData = GameEventQue:getCurEvent()
  if not eventData then
    return
  end
  local eventName = arg1
  if eventName == "GE_PRE_OPEN_EDIT_FCM_UI" then
    local state = eventData.body.preOpenEditFCMUIInfo.state
    local isShow = GetInst("MiniUIManager"):IsShown("FCMLoadingAutoGen")
    if state == PRE_OPEN_UPLOADING or state == PRE_OPEN_DOWNLOADING then
      if isShow then
        ugcMsgHandler:dispatcher(UgcGameUIDef.common.loading_run_progressbar)
      else
        openFCMLoadingView({type = 1})
        ugcMsgHandler:dispatcher(UgcGameUIDef.common.loading_run_progressbar)
      end
    elseif (state == PRE_OPEN_UPLOAD_FAIL or state == PRE_OPEN_DOWNLOAD_FAIL) and isShow then
      ugcMsgHandler:dispatcher(UgcGameUIDef.common.loading_stop_progressbar)
      ShowGameTips(GetS(12605))
      GetInst("MiniUIManager"):CloseUI("FCMLoadingAutoGen")
    end
  end
  if eventName == "GE_OPEN_EDIT_FULLYCUSTOMMODEL" then
    GetInst("MiniUIManager"):CloseUI("FCMLoadingAutoGen")
    local edited = eventData.body.openFullyModelEditInfo.edited
    if edited then
      openFCMEditorView()
    else
      openFCMSelectView()
    end
  elseif eventName == "GE_CLOSE_EDIT_FULLYCUSTOMMODEL" then
    if CurMainPlayer then
      CurMainPlayer:setAllKeyBindState(true)
    end
    GetInst("MiniUIManager"):CloseUI("FCMLoadingAutoGen")
    local result = eventData.body.closeFullyModelEditInfo.result
    if result == ONLY_CLOSE_FCM_UI_SUCCESS then
      GetInst("MiniUIManager"):CloseUI("FCMEditorAutoGen")
      GetInst("MiniUIManager"):CloseUI("FCMSelectAutoGen")
    elseif result == SAVE_CLOSE_FCM_UI_SUCCESS then
      ShowGameTips(GetS(12600))
      GetInst("MiniUIManager"):CloseUI("FCMEditorAutoGen")
      GetInst("MiniUIManager"):CloseUI("FCMSelectAutoGen")
    elseif result >= CLOSE_FCM_UI_ERR and result <= SAVE_CLOSE_FCM_UI_HOST_LOAD_FAIL then
      if not GetInst("MiniUIManager"):IsShown("FCMLoadingAutoGen") then
        openFCMLoadingView()
        GetInst("MiniUIManager"):HideUI("FCMLoadingAutoGen")
      end
      ugcMsgHandler:dispatcher(UgcGameUIDef.common.loading_set_timeout, result)
    end
  end
end
