local MiniUIMergeChannel = Class("MiniUIMergeChannel", ClassList.MiniUICommonNodeClass)
F12_RELOAD("MiniUIMergeChannel")

function MiniUIMergeChannel:onLoad()
  if not self.rootNode then
    return
  end
  self.enableEscapeClose = true
  self.rootNode:makeFullScreen()
  self.rootNode:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.model = ClassList.MiniUIMergeChannelModel:new()
  self.view = ClassList.MiniUIMergeChannelView:new()
  self.view.rootNode = self.rootNode
  self.view.owner = self
  self.view:onLoad()
end

function MiniUIMergeChannel:init(param)
  if not self.rootNode then
    return
  end
  self.model:init(param)
  self.view:init(self.model:getIncomingParam())
  print("\232\129\154\229\144\136\231\153\187\229\189\149 \230\137\147\229\188\128\231\153\187\229\189\149\233\161\181\233\157\162")
end

function MiniUIMergeChannel:onShow()
  standReportEvent("10000", "SIGN_IN_PAGE", "-", "view")
  standReportEvent("10000", "SIGN_IN_PAGE", "Guest", "view")
  standReportEvent("10000", "SIGN_IN_PAGE", "UidLogin", "view")
  standReportEvent("10000", "SIGN_IN_PAGE", "Register", "view")
  self:setOperateUI(true)
end

function MiniUIMergeChannel:onHide()
  self:setOperateUI(false)
end

function MiniUIMergeChannel:onRemove()
  self:setOperateUI(false)
end

function MiniUIMergeChannel:unRegister()
end

function MiniUIMergeChannel:onClickMobileLogin()
  LoginManager:OpenLoginUI(LoginManager.ELoginUIType.Mobile_Login)
end

function MiniUIMergeChannel:onClickMiniLogin()
  ReportMergeRecord("10000", "tech_login_page", "", "login_click", {
    standby1 = {login_type = 2}
  })
  standReportEvent("10000", "SIGN_IN_PAGE", "UidLogin", "click")
  LoginManager:OpenLoginUI(LoginManager.ELoginUIType.Pwd_Login, param)
end

function MiniUIMergeChannel:onClickFBLogin()
  ReportMergeRecord("10000", "tech_login_page", "", "login_click", {
    standby1 = {login_type = 3}
  })
  standReportEvent("10000", "SIGN_IN_PAGE", "FacebookLogin", "click")
  LoginManager:RunnInThread(function()
    local merge_service = LoginManager:GetMergeService()
    if merge_service then
      local accountInfo = {
        accountType = LoginManager.EAccountType.Third,
        thirdAppInfo = {
          appType = LoginManager.EThirdType.FaceBook
        }
      }
      merge_service:MergeLogin(accountInfo)
    end
  end)
end

function MiniUIMergeChannel:onClickGoogleLogin()
  ReportMergeRecord("10000", "tech_login_page", "", "login_click", {
    standby1 = {login_type = 7}
  })
  LoginManager:RunnInThread(function()
    local merge_service = LoginManager:GetMergeService()
    if merge_service then
      local accountInfo = {
        accountType = LoginManager.EAccountType.Third,
        thirdAppInfo = {
          appType = LoginManager.EThirdType.Google
        }
      }
      merge_service:MergeLogin(accountInfo)
    end
  end)
end

function MiniUIMergeChannel:onClickRegisterAccount()
  ReportMergeRecord("10000", "tech_login_page", "", "login_click", {
    standby1 = {login_type = 5}
  })
  standReportEvent("10000", "SIGN_IN_PAGE", "Register", "click")
  LoginManager:NotifyCustomEvent(LoginManager.EVENT_FLOATLOGIN_DLG_ACTIVATE, param)
end
