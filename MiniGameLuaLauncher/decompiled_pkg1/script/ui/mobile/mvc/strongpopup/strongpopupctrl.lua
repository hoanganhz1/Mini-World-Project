local action_behaviors = {
  [1] = {
    func = function(popupInfo)
      ActivityMainFrame:Close()
      g_jump_ui_switch[1](1)
    end,
    toMainPageName = "ShopCtrl"
  },
  [2] = {
    func = function(popupInfo)
      ActivityMainFrame:Close()
      g_jump_ui_switch[2](1)
    end,
    toMainPageName = "ShopCtrl"
  },
  [3] = {
    func = function(popupInfo)
      ActivityMainFrame:Close()
      g_jump_ui_switch[3]()
    end,
    toMainPageName = "ShopCtrl"
  },
  [4] = {
    func = function(popupInfo)
      ActivityMainFrame:Close()
      g_jump_ui_switch[4]()
    end,
    toMainPageName = "ShopCtrl"
  },
  [6] = {
    func = function(popupInfo)
      ActivityMainFrame:Close()
      g_jump_ui_switch[6]()
    end,
    toMainPageName = ""
  },
  [8] = {
    func = function(popupInfo)
      ActivityMainFrame:Close()
      g_jump_ui_switch[8](popupInfo)
    end,
    toMainPageName = "ActivityMainFrame"
  },
  [9] = {
    func = function(popupInfo)
      g_jump_ui_switch[9](popupInfo)
    end,
    toMainPageName = "ActivityMainFrame"
  },
  [10] = {
    func = function(popupInfo)
      g_jump_ui_switch[10](popupInfo)
    end,
    toMainPageName = "MiniWorksFrame"
  },
  [11] = {
    func = function(popupInfo)
      g_jump_ui_switch[11](popupInfo)
    end,
    toMainPageName = "RoomFrame"
  },
  [13] = {
    func = function(popupInfo)
      g_jump_ui_switch[13](popupInfo)
    end,
    toMainPageName = ""
  },
  [17] = {
    func = function(popupInfo)
      g_jump_ui_switch[17](popupInfo)
    end,
    toMainPageName = "MiniUIAccountVerify"
  },
  [18] = {
    func = function(popupInfo)
      g_jump_ui_switch[18]()
    end,
    toMainPageName = "miniworks"
  },
  [21] = {
    func = function(popupInfo)
      g_jump_ui_switch[21]()
    end,
    toMainPageName = "miniworks"
  },
  [23] = {
    func = function(action_url)
      if action_url then
        g_jump_ui_switch[23](action_url)
      end
    end,
    toMainPageName = ""
  },
  [25] = {
    func = function(action_url)
      g_jump_ui_switch[25](action_url)
    end,
    toMainPageName = "ArchiveInfoFrameExCtrl"
  },
  [26] = {
    func = function(popupInfo)
      ActivityMainFrame:Close()
      g_jump_ui_switch[26]()
    end,
    toMainPageName = "ShopCtrl"
  },
  [29] = {
    func = function(action_url, id)
      ActivityMainFrame:Close()
      g_jump_ui_switch[29](id)
    end,
    toMainPageName = "ActivityMainFrame"
  },
  [31] = {
    func = function(popupInfo)
      g_jump_ui_switch[31](popupInfo)
    end,
    toMainPageName = "ShopCtrl"
  },
  [32] = {
    func = function(popupInfo)
      ActivityMainFrame:Close()
      g_jump_ui_switch[32]()
    end,
    toMainPageName = "ShopCtrl"
  },
  [33] = {
    func = function(popupInfo)
      ActivityMainFrame:Close()
      g_jump_ui_switch[33]()
    end,
    toMainPageName = "ShopCtrl"
  },
  [34] = {
    func = function(popupInfo)
      ActivityMainFrame:Close()
      g_jump_ui_switch[34]()
    end,
    toMainPageName = "ComeBackEntranceCtrl"
  },
  [36] = {
    func = function(popupInfo)
      g_jump_ui_switch[36](popupInfo)
    end,
    toMainPageName = "ShopCtrl"
  },
  [98] = {
    func = function(popupInfo)
      g_jump_ui_switch[98](popupInfo)
    end,
    toMainPageName = "shareView"
  },
  [50] = {
    func = function(popupInfo)
      ActivityMainFrame:Close()
      g_jump_ui_switch[50]()
    end,
    toMainPageName = "ActivityMainFrame"
  },
  [52] = {
    func = function(popupInfo)
      g_jump_ui_switch[52](popupInfo)
    end,
    toMainPageName = "ShopCtrl"
  },
  [1085] = {
    func = function(popupInfo)
      ActivityMainFrame:Close()
      g_jump_ui_switch[1085](popupInfo)
    end,
    toMainPageName = "ActivityTimeLimitRecharge"
  },
  [51] = {
    func = function(popupInfo)
      ActivityMainFrame:Close()
      g_jump_ui_switch[51]()
    end,
    toMainPageName = ""
  },
  [72] = {
    func = function(action_url)
      ActivityMainFrame:Close()
      GetInst("PvpCompetitionManager"):openPvpEventByNotice(action_url)
    end,
    toMainPageName = "PvpCompetitionCtrl"
  },
  [92] = {
    func = function(popupInfo)
      ActivityMainFrame:Close()
      g_jump_ui_switch[92]()
    end,
    toMainPageName = "HideIdentityNameAuthFrame"
  },
  [99] = {
    func = function(action_url)
      open_http_link(action_url)
    end,
    toMainPageName = ""
  },
  [94] = {
    func = function(url_)
      g_openBrowserUrlNoAuth(url_, 1)
    end,
    toMainPageName = ""
  },
  [101] = {
    func = function(popupInfo)
      AtivityRoomWelfareBtn_OnClick()
    end,
    toMainPageName = "ActivityMainFrame"
  },
  [102] = {
    func = function(popupInfo)
      AtivityRoomWelfareBtn_OnClick()
      MAFFuli_OnClick(2)
    end,
    toMainPageName = "ActivityMainFrame"
  },
  [103] = {
    func = function(popupInfo)
      AtivityRoomWelfareBtn_OnClick()
      MAFFuli_OnClick(3)
    end,
    toMainPageName = "ActivityMainFrame"
  },
  [104] = {
    func = function(popupInfo)
      AtivityRoomWelfareBtn_OnClick()
      MAFFuli_OnClick(4)
    end,
    toMainPageName = "ActivityMainFrame"
  },
  [105] = {
    func = function(popupInfo)
      AtivityRoomWelfareBtn_OnClick()
      MAFFuli_OnClick(5)
    end,
    toMainPageName = "ActivityMainFrame"
  },
  [106] = {
    func = function(popupInfo)
      AtivityRoomWelfareBtn_OnClick()
      MAFFuli_OnClick(6)
    end,
    toMainPageName = "ActivityMainFrame"
  },
  [107] = {
    func = function(popupInfo)
      AtivityRoomWelfareBtn_OnClick()
      MAFFuli_OnClick(7)
    end,
    toMainPageName = "ActivityMainFrame"
  },
  [108] = {
    func = function(popupInfo)
      AtivityRoomWelfareBtn_OnClick()
      MAFFuli_OnClick(8)
    end,
    toMainPageName = "ActivityMainFrame"
  },
  [109] = {
    func = function(popupInfo)
      AtivityRoomWelfareBtn_OnClick()
      MAFFuli_OnClick(9)
    end,
    toMainPageName = "ActivityMainFrame"
  },
  [110] = {
    func = function(popupInfo)
      AtivityRoomWelfareBtn_OnClick()
      MAFFuli_OnClick(10)
    end,
    toMainPageName = "ActivityMainFrame"
  },
  [1001] = {
    func = function(popupInfo)
      ActivityMainFrame:Close()
      global_jump_ui(1001)
    end,
    toMainPageName = "WholeCreateMainView"
  },
  [1082] = {
    func = function(action_url)
      ActivityMainFrame:Close()
      GetInst("CommonCompetitionManager"):openPvpEventByNotice(action_url)
    end,
    toMainPageName = "CommonCompetitionCtrl"
  },
  [1088] = {
    func = function(popupInfo)
      global_jump_ui(1088, popupInfo)
    end,
    toMainPageName = "ShopCtrl"
  },
  [1094] = {
    func = function(popupInfo)
      MiniLobbyFrameCenterMiniWorks_OnClick(true)
    end,
    toMainPageName = ""
  },
  [1095] = {
    func = function(popupInfo)
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/common",
        "miniui/miniworld/guideu1"
      })
      GetInst("MiniUIManager"):OpenUI("MisraDiscountMallMain", "miniui/miniworld/MisraDiscountMall", "MisraDiscountMallAutoGen", {})
    end,
    toMainPageName = ""
  }
}
local StrongPopupCtrl = Class("StrongPopupCtrl", ClassList.UIBaseCtrl)

function StrongPopupCtrl:Create(param)
  return ClassList.StrongPopupCtrl.new(param)
end

function StrongPopupCtrl:Init(param)
  self.enableEscapeClose = true
end

function StrongPopupCtrl:Start()
  print("\231\172\172\228\184\128\230\172\161\230\137\147\229\188\128\231\149\140\233\157\162\233\156\128\232\166\129\229\164\132\231\144\134\231\154\132\229\183\165\228\189\156")
end

function StrongPopupCtrl:OnShow()
  self.mIsJumpedOrClosed = false
  GetInst("eventMgr"):register(GameEnum.eEvent.eImageDownloaded, self.onEvent, self)
end

function StrongPopupCtrl:OnHide()
  if not self.mIsJumpedOrClosed then
  end
  GetInst("eventMgr"):unRegister(GameEnum.eEvent.eImageDownloaded, self.onEvent, self)
end

function StrongPopupCtrl:Refresh()
  print("\230\175\143\230\172\161\230\137\147\229\188\128\231\149\140\233\157\162\233\156\128\232\166\129\229\164\132\231\144\134\231\154\132\229\183\165\228\189\156")
  self.define.popupInfo = self.model:GetIncomingParam()
  if not self.view:checkLocalPicPathIsExist() then
    local pic_url = CanViewNotice:GetImgUrl(self.define.popupInfo)
    GetInst("imageDownloadMgr"):downImage(pic_url)
  end
  self.view:RefreshPicture()
  if self.define.popupInfo and self.view.root:IsShown() then
    statisticsGameEventNew(810, get_game_lang(), self.define.popupInfo.id)
    standReportEvent("46", "FACE_POPUP", "-", "view", self:GetStandByInfo())
    standReportEvent("46", "FACE_POPUP", "Close", "view", self:GetStandByInfo())
    standReportEvent("46", "FACE_POPUP", "ActivityButton", "view", self:GetStandByInfo())
  end
end

function StrongPopupCtrl:GetStandByInfo()
  local popCfg = self.define.popupInfo
  local jumpAction = popCfg.properties.jump.buttonLinkCode
  local jumpUrl = popCfg.properties.jump.buttonLinkUrl
  local standByInfo = {
    extra_id = self.define.popupInfo.id,
    extra_id_type = "face_id",
    act_id = jumpAction
  }
  if jumpAction == 1081 or jumpAction == 25 then
    standByInfo.cid = jumpUrl
  end
  return standByInfo
end

function StrongPopupCtrl:Reset()
end

function StrongPopupCtrl:HandleEvent()
  local eventData = GameEventQue:getCurEvent()
  local eventName = arg1
end

function StrongPopupCtrl:CloseBtnClicked()
  self.mIsJumpedOrClosed = true
  GetInst("UIManager"):Close(self.define.uiName)
  standReportEvent("46", "FACE_POPUP", "Close", "click", self:GetStandByInfo())
  GetInst("eventMgr"):dispatch(GameEnum.eEvent.ePageClose, {
    pageName = "StrongPopup"
  })
end

function StrongPopupCtrl:PictureOnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
  local popCfg = self.define.popupInfo
  local jumpAction = popCfg.properties.jump.buttonLinkCode
  local jumpUrl = popCfg.properties.jump.buttonLinkUrl
  if jumpAction then
    local action = jumpAction
    local id = 0
    if 290 < action and action < 300 then
      action = math.modf(action / 10)
      id = math.mod(action, 10)
    end
    local action_func = action_behaviors[action]
    if action_func and action_func.func then
      self.mIsJumpedOrClosed = true
      local newJumpUrl = GetInst("MutualParamsMgr"):ConvertUrl(jumpUrl) or jumpUrl
      print("[MiniMutualParams]\230\139\141\232\132\184H5\232\183\179\232\189\172 newJumpUrl=", newJumpUrl)
      action_func.func(newJumpUrl, id)
      statisticsGameEventNew(811, get_game_lang(), self.define.popupInfo.id)
      standReportEvent("46", "FACE_POPUP", "ActivityButton", "click", self:GetStandByInfo())
      MiniLog("action_func.toMainPageName is", action_func.toMainPageName)
      if action_func.toMainPageName == "" then
        GetInst("eventMgr"):dispatch(GameEnum.eEvent.ePageClose, {
          pageName = "StrongPopup"
        })
      else
        GetInst("eventMgr"):dispatch(GameEnum.eEvent.eJumpToOther, {
          pageName = action_func.toMainPageName
        })
      end
      return
    end
    standReportEvent("46", "FACE_POPUP", "ActivityButton", "click", self:GetStandByInfo())
    global_jump_ui(action, jumpUrl)
  else
    self.mIsJumpedOrClosed = true
    GetInst("eventMgr"):dispatch(GameEnum.eEvent.ePageClose, {
      pageName = "StrongPopup"
    })
  end
end

function StrongPopupCtrl:onEvent(eventName, param)
  local path = param.imagePath
  if self.view:checkLocalPicPathValid(path) then
    self.view:RefreshPicture(path)
  end
end
