local MiniUIMergeMobile = Class("MiniUIMergeMobile", ClassList.MiniUICommonNodeClass)
F12_RELOAD("MiniUIMergeMobile")

function MiniUIMergeMobile:onLoad()
  if not self.rootNode then
    return
  end
  self.rootNode:makeFullScreen()
  self.rootNode:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.model = ClassList.MiniUIMergeMobileModel:new()
  self.view = ClassList.MiniUIMergeMobileView:new()
  self.view.rootNode = self.rootNode
  self.view.owner = self
  self.view:onLoad()
  MergeMobileSupportCsv:getCount()
  standReportEvent("10000", "tech_popup_phone", "", "page_show")
end

function MiniUIMergeMobile:init(param)
  if not self.rootNode then
    return
  end
  self.coolTimerGid = 0
  self.countDownTime = 60
  self.model:init(param)
  self.view:init(self.model:getIncomingParam())
  print("hanwo>>\229\144\136\231\153\187\229\189\149 \230\137\147\229\188\128\230\137\139\230\156\186\231\153\187\229\189\149\233\161\181\233\157\162")
end

function MiniUIMergeMobile:onShow()
  self:setOperateUI(true)
  self:reportMobileStandData("-", "view")
  self:reportMobileStandData("PhoneNumInput", "view")
  self:reportMobileStandData("VeriCodeInput", "view")
  self:reportMobileStandData("VeriCodeSend", "view")
  self:reportMobileStandData("Login", "view")
  self:reportMobileStandData("Back", "view")
end

function MiniUIMergeMobile:onHide()
  self:setOperateUI(false)
end

function MiniUIMergeMobile:onRemove()
  self:closeCoolTimer()
  self:setOperateUI(false)
end

function MiniUIMergeMobile:onClickButtonClose(obj, context)
  LoginManager:ClearReturnEvent()
  GetInst("MiniUIManager"):CloseUI("MiniUIMergeMobile")
end

function MiniUIMergeMobile:onBtnReturnClick(obj, context)
  LoginManager:PopEventHandle()
  GetInst("MiniUIManager"):CloseUI("MiniUIMergeMobile")
end

function MiniUIMergeMobile:onClickGetCode()
  local mobile_str = self.model:getMobileNumber() or ""
  local mobile = tonumber(mobile_str)
  if mobile and 7 <= #mobile_str then
    local merge_service = LoginManager:GetMergeService()
    standReportEvent("10000", "tech_popup_phone", "code_test", "click", {
      standby1 = {
        country = self.model:getArea()
      }
    })
    if merge_service then
      merge_service:SendIdentifyCode(tostring(mobile_str), tostring(self.model:getAreaCode()), EIdentify_Code_Type.Mobile_Reg_Or_Login)
    end
  else
    ShowGameTips(GetS(3419), 3)
  end
end

function MiniUIMergeMobile:onSendIdentifyCode(isOk, msg)
  if isOk then
    self:coolTimeUpdate()
    standReportEvent("10000", "tech_popup_phone", "code_test", "success", {
      standby1 = {
        country = self.model:getArea()
      }
    })
  else
    standReportEvent("10000", "tech_popup_phone", "code_test", "failed", {
      standby1 = {
        country = self.model:getArea(),
        failedMsg = msg or ""
      }
    })
  end
end

function MiniUIMergeMobile:closeCoolTimer()
  if self.coolTimerGid > 0 then
    threadpool:kick(self.coolTimerGid)
    self.coolTimerGid = 0
  end
end

function MiniUIMergeMobile:coolTimeUpdate()
  local time = self.countDownTime
  self.view:setBtnCoolDown(true)
  self:closeCoolTimer()
  self.coolTimerGid = threadpool:timer(self.countDownTime, 1, function()
    time = time - 1
    self.view:setCoolDownTime(time)
    if time <= 0 then
      self:closeCoolTimer()
      self.view:setBtnCoolDown(false)
    end
  end, nil)
end

function MiniUIMergeMobile:onClickAgree()
  ReportMergeRecord("10000", "tech_login_page", "", "login_click", {
    standby1 = {login_type = 8}
  })
  ReportMergeRecord("10000", "tech_popup_phone", "login_click", "click", {
    standby1 = {
      country = self.model:getArea()
    }
  })
  local mobile = self.model:getMobileNumber()
  local code = self.model:getVerCode()
  local isLogin = self.model:GetCurIsLoginType()
  local accountInfo = {
    accountType = LoginManager.EAccountType.Mobile,
    mobileInfo = {
      mobile = mobile,
      areaCode = self.model:getAreaCode(),
      verifyCode = code
    }
  }
  local merge_service = LoginManager:GetMergeService()
  merge_service:MergeLogin(accountInfo)
end

function MiniUIMergeMobile:reportMobileStandData(oID, evCode)
end

function MiniUIMergeMobile:inputArea(areaCode)
  self.model:setAreaCode(areaCode)
end

function MiniUIMergeMobile:inputMobileNumber(number)
  g_ASLog("hanwo>>\232\190\147\229\133\165\230\137\139\230\156\186\229\143\183 number=", number)
  self.model:setMobileNumber(number)
end

function MiniUIMergeMobile:inputVerCode(number)
  self.model:setVerCode(number)
end

function MiniUIMergeMobile:getAreaInfoArr()
  return self.model.area_arr
end

function MiniUIMergeMobile:markMobileEvent(isSuccess, msg)
  ReportMergeRecord("10000", "tech_popup_phone", "login_click", isSuccess and "success" or "failed", {
    standby1 = {
      country = self.model:getArea(),
      fail_msg = msg or ""
    }
  })
end
