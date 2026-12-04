local TeamupPreSetMainCtrl = Class("TeamupPreSetMainCtrl", ClassList.UIBaseCtrl)

function TeamupPreSetMainCtrl:Create(param)
  return ClassList.TeamupPreSetMainCtrl.new(param)
end

function TeamupPreSetMainCtrl:Init(param)
  self.super:Init(param)
end

function TeamupPreSetMainCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self.clickLimit = {flash_click = false, search_click = false}
  if self.view.widgets.sUi_inputSearch then
    GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.sUi_inputSearch, UIEventType_KeyReturn, function(obj, context)
      self:doSearch()
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.sUi_inputSearch, UIEventType_LostFocus, function(obj, context)
      self:reSetFrameSt(false)
      if not GetClientInfo():isMobile() then
        return
      end
      self:doSearch(true)
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.sUi_inputSearch, UIEventType_GainFocus, function(obj, context)
      standReportEvent("1007", "TEAM_SEARCH", "SearchBox", "click")
      self:reSetFrameSt(true)
    end)
  end
  self.view:setCreateTeamName(self.model.defaultTeamName)
  if self.view.widgets.cUi_inputTeamName then
    local bEnableChangeText = true
    GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.cUi_inputTeamName, UIEventType_GainFocus, function(obj, context)
      threadpool:work(function()
        standReportEvent("1008", "TEAM_SETTINGS", "TeamName", "click")
        if GetInst("CreditScoreService"):CheckLimitAction(GetInst("CreditScoreService"):GetTypeTbl().teamup_name) then
          self.view.widgets.cUi_inputTeamName:setFocus(false)
          self.view.widgets.cUi_inputTeamName:setText(self.model.defaultTeamName)
          bEnableChangeText = false
        else
          bEnableChangeText = true
        end
      end)
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.cUi_inputTeamName, UIEventType_TextChange, function(obj, context)
      if self.view.widgets.cUi_inputTeamName then
        local text = self.view.widgets.cUi_inputTeamName:getText()
        self.view.widgets.m_CreateTeamUiCUi_createBtn:setTouchable(text ~= "")
        self.view.widgets.m_CreateTeamUiCUi_createBtn:setGrayed(text == "")
        if not bEnableChangeText then
          self.view.widgets.cUi_inputTeamName:setText(self.model.defaultTeamName)
        end
      end
    end)
  end
  self:gainTeamsList()
end

function TeamupPreSetMainCtrl:Refresh()
  self.super:Refresh()
  if GetInst("TeamupPreSetService"):GetAutoClickCreatTeam() then
    self:M_createTeamUiBtnClick()
  end
  if RoomInteractiveData:IsSocialHallRoom() then
    standReportEvent("1007", "TEAM_LIST_TOP", "-", "view", {standby1 = 1})
  else
    standReportEvent("1007", "TEAM_LIST_TOP", "-", "view", {standby1 = 2})
  end
  standReportEvent("1007", "TEAM_LIST_TOP", "Return", "view")
end

function TeamupPreSetMainCtrl:Reset()
  self.super:Reset()
end

function TeamupPreSetMainCtrl:FGUIHandleEvent(eventName)
end

function TeamupPreSetMainCtrl:M_listTeamClickItem(obj, context)
  print(obj, context)
end

function TeamupPreSetMainCtrl:M_refreshBtnClick(obj, context)
  if self.clickLimit.flash_click then
    ShowGameTips(GetS(31028))
    return
  end
  standReportEvent("1007", "TEAM_LIST_CONTAINER", "RefreshButton", "click")
  self:gainTeamsList()
  self.clickLimit.flash_click = true
  threadpool:work(function()
    threadpool:wait(1)
    self.clickLimit.flash_click = false
  end)
end

function TeamupPreSetMainCtrl:gainTeamsList()
  local TeamupPreSetService = GetInst("TeamupPreSetService")
  if TeamupPreSetService then
    TeamupPreSetService:ReqTeamupTeamList()
  end
end

function TeamupPreSetMainCtrl:ReqReback()
  local TeamupPreSetService = GetInst("TeamupPreSetService")
  if TeamupPreSetService then
    TeamupPreSetService:ReqTeamReback()
  end
end

function TeamupPreSetMainCtrl:M_backBtnClick(obj, context)
  standReportEvent("1007", "TEAM_LIST_TOP", "Return", "click")
  self:reSetFrameSt(false)
  self:ReqReback()
  GetInst("MiniUIManager"):CloseUI("TeamupPreSetMainAutoGen")
end

function TeamupPreSetMainCtrl:M_searchUiBtnClick(obj, context)
  standReportEvent("1007", "TEAM_LIST_CONTAINER", "SearchButton", "click")
  standReportEvent("1007", "TEAM_SEARCH", "-", "view")
  standReportEvent("1007", "TEAM_SEARCH", "SearchBox", "view")
  standReportEvent("1007", "TEAM_SEARCH", "SearchButton", "view")
  standReportEvent("1007", "TEAM_SEARCH", "Return", "view")
  if self.view.setSearchUiVisable then
    self.view:setSearchUiVisable(true)
  end
end

function TeamupPreSetMainCtrl:M_SearchUiSUi_topSUi_backBtnClick(obj, context)
  standReportEvent("1007", "TEAM_SEARCH", "Return", "click")
  if self.view.setSearchUiVisable then
    self.view:setSearchUiVisable(false)
    self:reSetFrameSt(false)
  end
end

function TeamupPreSetMainCtrl:M_SearchUiSUi_topSUi_searchBtnClick(obj, context)
  standReportEvent("1007", "TEAM_SEARCH", "SearchButton", "click")
  self:doSearch()
end

function TeamupPreSetMainCtrl:M_SearchUiSUi_topSUi_deleteSearchClick(obj, context)
  if self.view.deleteSearchWord then
    self.view:deleteSearchWord()
  end
end

function TeamupPreSetMainCtrl:M_createTeamUiBtn1Click(obj, context)
  standReportEvent("1007", "EMPTY_STATE", "CreatTeam", "click")
  self:showCreateTeamUi()
end

function TeamupPreSetMainCtrl:M_createTeamUiBtnClick(obj, context)
  standReportEvent("1007", "TEAM_LIST_CONTAINER", "CreatTeam", "click")
  self:showCreateTeamUi()
end

function TeamupPreSetMainCtrl:showCreateTeamUi()
  if RoomInteractiveData:IsSocialHallRoom() then
    if GetInst("TeamupInterface") then
      GetInst("TeamupInterface"):OpenTeamupCreatePanel(0, 4)
    end
  elseif GetInst("TeamupInterface") then
    GetInst("TeamupInterface"):OpenTeamupCreatePanel(0, 2)
  end
end

function TeamupPreSetMainCtrl:refreshTeamList(teamListData)
  if teamListData and #teamListData == 0 then
    standReportEvent("1007", "EMPTY_STATE", "-", "view")
    standReportEvent("1007", "EMPTY_STATE", "CreatTeam", "view")
  else
    standReportEvent("1007", "TEAM_LIST_CONTAINER", "-", "view")
    standReportEvent("1007", "TEAM_LIST_CONTAINER", "CreatTeam", "view")
    standReportEvent("1007", "TEAM_LIST_CONTAINER", "SearchButton", "view")
    standReportEvent("1007", "TEAM_LIST_CONTAINER", "RefreshButton", "view")
    standReportEvent("1007", "TEAM_LIST", "-", "view")
  end
  self.view:refreshTeamList(teamListData)
end

function TeamupPreSetMainCtrl:UpdateTeamList(info)
  if not info then
    return
  end
  self.view:UpdateTeamList(info)
end

function TeamupPreSetMainCtrl:refreshSearchTeamList(searchTeamListData)
  standReportEvent("1007", "SEARCH_RESULT", "-", "view")
  self.view:refreshSearchTeamList(searchTeamListData)
end

function TeamupPreSetMainCtrl:checkInputContent(input)
  if input == nil or input == "" then
    return false
  end
  if DefMgr:checkFilterString(input) then
    ShowGameTips(GetS(121), 3)
    return false
  end
  if not CanUseNet() then
    ShowGameTips(GetS(3516), 3)
    return false
  end
  return true
end

function TeamupPreSetMainCtrl:doSearch(isFocusLost)
  if self.clickLimit.search_click then
    ShowGameTips(GetS(31028))
    return
  end
  local input = self.view.widgets.sUi_inputSearch:getText()
  if input == nil or input == "" then
    if not isFocusLost then
      ShowGameTips(GetS(21739), 3)
    end
    return false
  end
  local param = {
    target_uin = getLongUin(input)
  }
  GetInst("TeamupPreSetService"):ReqSearchTeamList(param)
  self.clickLimit.search_click = true
  threadpool:work(function()
    threadpool:wait(1)
    self.clickLimit.search_click = false
  end)
end

function TeamupPreSetMainCtrl:reSetFrameSt(gainFocus)
  self.view:reSetFrameSt(gainFocus)
end

function TeamupPreSetMainCtrl:OpenFaceGamekeyBoard()
  if GetInst("NearbyFriendInterface") then
    GetInst("NearbyFriendInterface"):ForceCheckCurLocationState()
    if not GetInst("NearbyFriendInterface"):CheckCurLocationState() then
      GetInst("NearbyFriendInterface"):GetLocationState()
      return
    end
    GetInst("NearbyFriendInterface"):DoReshLocation(true)
  end
  local input = self.model.defaultTeamName
  if "string" == type(input) then
    input = LuaReomve(input, " ")
    input = LuaReomve(input, "\r")
    input = LuaReomve(input, "\n")
  end
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common",
    "miniui/miniworld/common_comp"
  })
  GetInst("MiniUIManager"):OpenUI("FaceGameKeyboard", "miniui/miniworld/TeamupPreSet", "FaceGameKeyboardAutoGen")
end

function TeamupPreSetMainCtrl:Btn_FaceGameClick()
  threadpool:work(function()
    standReportEvent("1007", "TEAM_LIST_CONTAINER", "FaceToFaceTeam", "click", {
      standby1 = self.view.isBubbleShow and 1 or 2
    })
    if self.view.isBubbleShow then
      local now = getServerTime()
      setkv("teamup-pre-face2face-tips-show-time", now)
      self.view:SetFace2FaceTipsShow()
    end
    local teamServer = GetInst("TeamupService")
    if teamServer then
      teamServer:reqTeamDetail(function(bOk, ret)
        if bOk then
          if ret.data then
            teamServer:backToTeam()
          else
            self:OpenFaceGamekeyBoard()
          end
        end
      end)
    end
  end)
end

return TeamupPreSetMainCtrl
