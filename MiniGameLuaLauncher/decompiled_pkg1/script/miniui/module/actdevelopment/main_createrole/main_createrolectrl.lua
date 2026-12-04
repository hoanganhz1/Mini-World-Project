local main_createroleCtrl = Class("main_createroleCtrl", ClassList.UIBaseCtrl)

function main_createroleCtrl:Create(param)
  return ClassList.main_createroleCtrl.new(param)
end

function main_createroleCtrl:Init(param)
  self.define.createRoleInfo = {
    {
      Indices = {
        index = 1,
        roleName = "player02xiaonanhai"
      },
      nameDesc = "kaka"
    },
    {
      Indices = {
        index = 7,
        roleName = "player08xiaonvhai"
      },
      nameDesc = "nini"
    }
  }
end

function main_createroleCtrl:Start()
  self.view.widgets.loader_blackmask_hpm:setURL("ui/mobile/texture0/bigtex/img_blackmask_hpm.png")
end

function main_createroleCtrl:Refresh()
  self:initExtra()
  self.nickname = ""
  self.index = 0
  self.nickname = DefMgr:getRandomName(0)
  self.view.widgets.txtName:setText(self.nickname)
  self.view.widgets.txtMale:setText(GetS(820))
  self.view.widgets.txtMaleDesc:setText(GetS(100731))
  self.view.widgets.txtFemale:setText(GetS(821))
  self.view.widgets.txtFemaleDesc:setText(GetS(100732))
  self:ReportCreateRoleStandData("NEWPLAYER_NAME_CANTAINER", "-", "view")
  self:ReportCreateRoleStandData("NEWPLAYER_NAME_CANTAINER", "RandomName", "view")
  self:ReportCreateRoleStandData("NEWPLAYER_NAME_CANTAINER", "InputName", "view")
  self:ReportCreateRoleStandData("NEWPLAYER_NAME_CANTAINER", "Next", "view")
end

function main_createroleCtrl:Reset()
end

function main_createroleCtrl:FGUIHandleEvent(eventName)
end

function main_createroleCtrl:UpdateNameDesc()
  self.index = ClientCurGame:getSelectRoleIndex()
  self.view.widgets.tpRoles:setSelectedIndex(self.index)
end

function main_createroleCtrl:initExtra()
  GetIWorldConfig():setGameData("physxparam", 0)
  DebugMgr:setRenderInfoPhysx(false)
  local isLoadBgWorld = false
  threadpool:work(function()
    while not isLoadBgWorld do
      if ClientCurGame then
        if ClientCurGame.unloadBGWorld then
          ClientCurGame:unloadBGWorld()
        end
        ClientCurGame:loadBGWorld()
        isLoadBgWorld = true
      end
      threadpool:wait(0.1)
    end
  end)
end

function main_createroleCtrl:Btn_dice_hpmClick()
  self.nickname = DefMgr:getRandomName(0)
  self.view.widgets.txtName:setText(self.nickname)
  self:ReportCreateRoleStandData("NEWPLAYER_NAME_CANTAINER", "RandomName", "click")
end

function main_createroleCtrl:CloseView()
  if ClientCurGame and ClientCurGame.unloadBGWorld ~= nil then
    ClientCurGame:unloadBGWorld()
  end
  GetInst("MiniUIManager"):CloseUI("main_createroleAutoGen")
end

function main_createroleCtrl:Btn_createroleClick()
  self:ReportCreateRoleStandData("NEWPLAYER_NAME_CANTAINER", "Next", "click", {
    standby1 = self.define.createRoleInfo[self.index + 1].nameDesc
  })
  local createSuccessFlag = AccountManager:requestModifyRole(self.nickname, self.define.createRoleInfo[self.index + 1].Indices.index + 1, self.define.createRoleInfo[self.index + 1].Indices.index + 1)
  if createSuccessFlag then
    if gIsSingleGame then
      local uin = AccountManager:getUin()
      local nickName = AccountManager:getNickName()
      StatisticsTools:chooseRole(self.define.createRoleInfo[self.index + 1].Indices.roleName, nickName, uin)
      readStatisticsData()
      StatisticsTools:gameEvent("EnterLobby")
      local GoogleAnalytics = _G.GoogleAnalytics
      GoogleAnalytics:CreatePostBuilder():SetAction(GoogleAnalytics.Actions.CREATE_ROLE):Post()
    end
    t_exhibition.net_ok = true
    WWW_setPlayerGender(t_exhibition.gender_select)
    t_exhibition.net_ok = false
    self:CloseView()
    GetInst("mainDataMgr"):SetNewUser(true)
    GetInst("UserTaskInterface"):SetNewbieGuideStatu(1)
    ShowMiniLobby()
  else
    ShowGameTips(GetS(583), 3)
  end
end

function main_createroleCtrl:ReportCreateRoleStandData(cID, oID, evCode, evTb)
  standReportEvent("3701", cID, oID, evCode, evTb)
end
