function isEnableNewLobby()
  if MapConvertManager and MapConvertManager.ToolIsOpen and MapConvertManager:ToolIsOpen() then
    return false
  end
  return true
end

local checkNewbieWorldTimes = 0

function CheckAndDeleteNewbieWorld()
  if 1 < checkNewbieWorldTimes then
    return
  end
  checkNewbieWorldTimes = checkNewbieWorldTimes + 1
  repeat
    local bFoundNewbieWorld = false
    for i = 1, AccountManager:getMyWorldList():getNumWorld() do
      local worldInfo = AccountManager:getMyWorldList():getWorldDesc(i - 1)
      if IsNewbieWorld(worldInfo.worldid) then
        AccountManager:requestDeleteWorld(worldInfo.worldid)
        bFoundNewbieWorld = true
        break
      end
    end
  until bFoundNewbieWorld == false
end

function ShowLobby(param)
  if not GameLoadingSystem.loadLuafinish then
    ShowLoadingIndicator()
    threadpool:work(function()
      threadpool:wait(0.01)
      while true do
        if GameLoadingSystem.loadLuafinish then
          break
        end
        threadpool:wait(0.01)
      end
      HideLoadingIndicator()
    end)
  end
  ReportTraceidMgr:setTraceid("startgame")
  local inst = GetInst("OverseaGuideMgr")
  if inst then
    inst:CheckGuideState()
    inst:CheckGuideMapProgress()
  end
  param = param or {}
  if IsUIStageEnable then
    if isEnableNewLobby and isEnableNewLobby() then
      param.UpdateView = true
      param.fullScreen = {Type = "Normal", bkgName = "bgimage"}
      if GetInst("MainV2Config"):isUseMainV2Module(G_V2LobbyConstants.EUIType.Survival) then
        GetInst("MiniUIManager"):AddPackage({
          "miniui/miniworld/mainv2maparchivelist",
          "miniui/miniworld/common_universe"
        })
        GetInst("MiniUIManager"):OpenUI("ArchiveList", "miniui/miniworld/mainv2maparchivelist", "MapArchiveListAutoGen", param)
      else
        UIStageDirector:openStage("lobbyMapArchiveList", param, UIStageOpenWay.UI_STAGE_OPEN_WAY_PUSH, {
          ui_type = UIFrameType.UI_FRAME_MVC
        }, true, nil)
      end
    else
      UIStageDirector:openStage("LobbyFrame", nil, UIStageOpenWay.UI_STAGE_OPEN_WAY_PUSH, {
        ui_type = UIFrameType.UI_FRAME_NORMAL
      }, true, nil)
    end
    return
  end
  if isEnableNewLobby and isEnableNewLobby() then
    param = param or {}
    param.UpdateView = true
    GetInst("UIManager"):Open("lobbyMapArchiveList", param)
  else
    getglobal("LobbyFrame"):Show()
  end
end

function HideLobby()
  if IsUIStageEnable then
    if isEnableNewLobby and isEnableNewLobby() then
      if GetInst("MiniUIManager"):GetCtrl("NewMapDetail") then
        GetInst("MiniUIManager"):CloseUI("NewMapDetailAutoGen")
        GetInst("MiniUIManager"):CloseUI("MapArchiveListAutoGen")
      end
      UIStageDirector:closeStage("lobbyMapArchiveList")
    else
      UIStageDirector:closeStage("LobbyFrame")
    end
    return
  end
  local ctrl = GetInst("UIManager"):GetCtrl("lobbyMapArchiveList", "uiCtrlOpenList")
  if ctrl then
    GetInst("UIManager"):Close("lobbyMapArchiveList")
  end
  if GetInst("UIManager"):GetCtrl("MapDetailInfo", "uiCtrlOpenList") then
    GetInst("UIManager"):Close("MapDetailInfo")
  end
  if IsUIFrameShown("LobbyFrame") then
    getglobal("LobbyFrame"):Hide()
  end
end

function IsLobbyShown()
  if isEnableNewLobby and isEnableNewLobby() then
    return IsUIFrameShown("lobbyMapArchiveList")
  else
    return IsUIFrameShown("LobbyFrame")
  end
end

function ShowMapDetailInfo()
  if isEnableNewLobby and isEnableNewLobby() then
    if GetInst("UIManager"):GetCtrl("MapDetailInfo", "uiCtrlOpenList") then
      GetInst("UIManager"):GetCtrl("MapDetailInfo"):Refresh()
    else
      GetInst("UIManager"):Open("MapDetailInfo")
    end
  else
    getglobal("ArchiveInfoFrame"):Show()
  end
end

function HideMapDetailInfo()
  if GetInst("UIManager"):GetCtrl("MapDetailInfo", "uiCtrlOpenList") then
    GetInst("UIManager"):Close("MapDetailInfo")
  end
  if IsUIFrameShown("ArchiveInfoFrame") then
    getglobal("ArchiveInfoFrame"):Hide()
  end
end

function IsMapDetailInfoShown()
  if isEnableNewLobby and isEnableNewLobby() then
    return IsUIFrameShown("MapDetailInfo")
  else
    return IsUIFrameShown("ArchiveInfoFrame")
  end
end
