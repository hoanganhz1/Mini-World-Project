local LobbyUIRequire = Class("LobbyUIRequire")

function LobbyUIRequire:Init()
end

function LobbyUIRequire:GetStartUpRequires()
  local list = {
    "miniui/module/mainv2/MainV2Config.lua",
    "miniui/module/mainv2/roleview/MainV2RoleMgr.lua",
    "miniui/module/mainv2/MainLobbyJumpUtils.lua",
    "miniui/module/mainv2/MainLobbyMgr.lua",
    "miniui/module/mainv2/MainV2Constants.lua",
    "miniui/module/mainv2/minilobby/style/MainV3Constants.lua",
    "miniui/module/mainv2/minilobby/style/MainV4Constants.lua",
    "miniui/module/mainv2/minilobby/MainV2LobbyCtrl.lua",
    "miniui/module/mainv2/minilobby/MainV2LobbyView.lua",
    "miniui/module/mainv2/minilobby/style/MainV3LobbyView.lua",
    "miniui/module/mainv2/minilobby/style/MainV4LobbyView.lua",
    "miniui/module/mainv2/minilobby/MainV2LobbyModel.lua",
    "miniui/module/guideu1/GuideConstants.lua",
    "miniui/module/guideu1/GuideConfigTemplate.lua",
    "miniui/module/guideu1/GuideUtils.lua",
    "miniui/module/guideu1/GuideStatus.lua",
    "miniui/module/guideu1/GuideMapDataHandler.lua",
    "miniui/module/guideu1/GuideDataHandler.lua",
    "miniui/module/guideu1/MiniUIGuideMgr.lua",
    "miniui/module/guideu1/GuideStep.lua",
    "miniui/module/guideu1/GuideConfig.lua",
    "miniui/module/guideu1/GuideConfigParser.lua",
    "miniui/module/guideu1/GuideLobbyMask.lua",
    "miniui/module/guideu1/GuideCondition.lua",
    "miniui/module/guideu1/GuideReport.lua",
    "miniui/module/guideu1/guideskipdialog/GuideSkipDialogCtrl.lua",
    "miniui/module/guideu1/guideskipdialog/GuideSkipDialogView.lua",
    "miniui/module/guideu1/createrole/GuideCfg_CreateRole.lua",
    "miniui/module/guideu1/createrole/GuideStepView_CreateRole.lua",
    "miniui/module/guideu1/lobby/GuideCfg_Lobby.lua",
    "miniui/module/guideu1/lobby/GuideStepView_Lobby.lua",
    "miniui/module/guideu1/multi/GuideCfg_MultiLobby.lua",
    "miniui/module/guideu1/multi/GuideStepView_MultiLobby.lua",
    "miniui/module/guideu1/single/GuideCfg_Single.lua",
    "miniui/module/guideu1/single/GuideStepView_Single.lua",
    "miniui/module/guideu1/moregame/GuideStepView_MoreGame.lua",
    "miniui/module/guideu1/component/GuideComponent_Bubble.lua",
    "miniui/module/guideu1/component/GuideComponent_Finger.lua",
    "miniui/module/guideu1/component/GuideComponent_Finger2.lua",
    "miniui/module/guideu1/component/GuideComponent_PopupDialog.lua",
    "miniui/module/guideu1/component/GuideComponent_MapType_PopupDialog.lua",
    "miniui/module/guideu1/component/GuideComponent_ClickArea.lua",
    "miniui/module/guideu1/component/GuideComponent_ClickMask.lua",
    "miniui/module/guideu1/component/GuideComponent_Talk.lua",
    "miniui/module/guideu1/component/GuideComponent_Dialog.lua",
    "miniui/module/guideu1/component/GuideComponent_Unlock.lua",
    "miniui/module/guideu1/component/GuideComponent_DownloadTip.lua",
    "miniui/module/guideu1/component/GuideComponent_Skip.lua",
    "miniui/module/mainv2/reddot/NewRedDotConst.lua",
    "miniui/module/mainv2/reddot/NewRedDotMgr.lua"
  }
  return list
end

function LobbyUIRequire:GetStartLoadingRequires()
  local list = {
    "miniui/module/mainv2/roleview/MainV2RoleCtrl.lua",
    "miniui/module/mainv2/roleview/MainV2RoleView.lua",
    "miniui/module/mainv2/roleview/MainV2RoleModel.lua",
    "miniui/module/mainv2/lobbyactivity/MainV2ActivityCtrl.lua",
    "miniui/module/mainv2/lobbyactivity/MainV2ActivityView.lua",
    "miniui/module/mainv2/lobbyactivity/MainV2ActivityModel.lua",
    "miniui/module/mainv2/lobbyactivity/v3/MainV3ActivityView.lua",
    "miniui/module/mainv2/lobbyactivity/v4/MainV4ActivityView.lua",
    "miniui/module/mainv2/lobbyactivity/v4/MainV4ActivityModel.lua",
    "miniui/module/mainv2/lobbyactivity/v3/MainV3ActivityModel.lua",
    "miniui/module/guideu2/SimpleGuide_GuideTips.lua",
    "miniui/module/guideu2/SimpleGuide_GuideFinger.lua"
  }
  return list
end

function LobbyUIRequire:GetEnterLobbyRequires()
  return nil
end

function LobbyUIRequire:GetMapLoadingRequires()
  return nil
end

function LobbyUIRequire:GetUIModuleRequires()
  local list = {}
  return list
end

function LobbyUIRequire:GetUIModuleExtraRequires()
  return nil
end
