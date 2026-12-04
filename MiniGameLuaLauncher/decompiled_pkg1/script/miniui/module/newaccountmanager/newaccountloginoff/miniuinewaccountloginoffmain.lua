local MiniUINewAccountLoginOffMain = Class("MiniUINewAccountLoginOffMain", ClassList.MiniUICommonNodeClass)
F12_RELOAD("MiniUINewAccountLoginOffMain")

function MiniUINewAccountLoginOffMain:onLoad()
  if not self.rootNode then
    return
  end
  self.rootNode:makeFullScreen()
  self.rootNode:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.model = ClassList.MiniUINewAccountLoginOffModel:new()
  self.view = ClassList.MiniUINewAccountLoginOffView:new()
  self.view.rootNode = self.rootNode
  self.view:onLoad()
end

function MiniUINewAccountLoginOffMain:init(param)
  if not self.rootNode then
    return
  end
  self.define = {}
  param = param or {}
  if not param.type then
    param.type = NewAccountHelper.LOGIN_OFF_SURE
  end
  if not param.questionList then
    param.questionList = {}
  end
  self.model:init(param, self.define)
  self.view:init(self.model:getIncomingParam())
  self:registerEventCallbacks()
end

function MiniUINewAccountLoginOffMain:Refresh(param)
end

function MiniUINewAccountLoginOffMain:onShow()
  self:setOperateUI(true)
end

function MiniUINewAccountLoginOffMain:onHide()
  self:setOperateUI(false)
end

function MiniUINewAccountLoginOffMain:onRemove()
  self:setOperateUI(false)
  self.view:onRemove()
  NewAccountHelper:RemoveAllViewEventListener(self.className)
end

function MiniUINewAccountLoginOffMain:registerEventCallbacks()
  NewAccountHelper:RemoveAllViewEventListener(self.className)
  NewAccountHelper:addViewEventListener(self.className, self.view.closeBtn, UIEventType_Click, function(obj, context)
    self:onClickButtonClose()
  end)
  NewAccountHelper:addViewEventListener(self.className, self.view.btn_return, UIEventType_Click, function(obj, context)
    self:onClickButtonReturn()
  end)
  NewAccountHelper:addViewEventListener(self.className, self.view.bt_sure, UIEventType_Click, function(obj, context)
    self:onClickButtonSure()
  end)
  NewAccountHelper:addViewEventListener(self.className, self.view.bt_agreement_content, UIEventType_Click, function(obj, context)
    self:onClickButtonAgreement()
  end)
  NewAccountHelper:addViewEventListener(self.className, self.view.bt_eye, UIEventType_Click, function(obj, context)
    self:onClickButtonPasswordHide(obj)
  end)
  NewAccountHelper:addViewEventListener(self.className, self.view.bt_number_password, UIEventType_Click, function(obj, context)
    self:onClickButtonChangeLoginType(NewAccountHelper.LOGIN_OFF_PW_NUMBER)
  end)
  NewAccountHelper:addViewEventListener(self.className, self.view.bt_question_password, UIEventType_Click, function(obj, context)
    self:onClickButtonChangeLoginType(NewAccountHelper.LOGIN_OFF_PW_QUESTION)
  end)
  NewAccountHelper:addViewEventListener(self.className, self.view.bt_key, UIEventType_Changed, function(obj, context)
    self:onClickButtonChanged(obj, context)
  end)
end

function MiniUINewAccountLoginOffMain:onClickButtonSure()
  local curLoginOffType = self.model:getLoginOffType()
  local isAgree = self.view:isAgreeLoginOffAgrement()
  local targetUin = self.model:getLoginOffUin()
  local agreeTxt = self.view:getAgreeTxt()
  local password = self.view:getInputPassword()
  local key = self.model:getQuestionPassword().key
  if curLoginOffType == NewAccountHelper.LOGIN_OFF_SURE then
    if isAgree then
      NewAccountService:GetLogoutStatus(function(data)
        self.model:setDeveloperSts(data.isDeveloper)
        self.model:setFailReason(data)
        if data.safeSt and not data.bindSt and not data.balanceSt then
          self:onClickButtonChangeLoginType(NewAccountHelper.LOGIN_OFF_PW_NUMBER)
        else
          self:onClickButtonChangeLoginType(NewAccountHelper.LOGIN_OFF_FAIL)
          self.view:refreshFailReason(data)
        end
      end)
    else
      ShowGameTipsWithoutFilter(GetS(35525))
    end
  elseif curLoginOffType == NewAccountHelper.LOGIN_OFF_FAIL then
    NewAccountHelper:RemoveDlgOrder(self.className)
    NewAccountHelper:PopDlgOrder()
  elseif curLoginOffType == NewAccountHelper.LOGIN_OFF_PW_NUMBER or curLoginOffType == NewAccountHelper.LOGIN_OFF_PW_QUESTION then
    if curLoginOffType == NewAccountHelper.LOGIN_OFF_PW_QUESTION and not NewAccountHelper:CheckQuestionIdValid(key) then
      ShowGameTipsWithoutFilter(GetS(9016))
      return
    end
    if not self:checkLogoutValid(tostring(targetUin), agreeTxt, password, isAgree) then
      return
    end
    local stringId = 35544
    if self.model:getDeveloperSts() then
      stringId = 35515
    end
    NewAccountManager:NotifyEvent(NewAccountManager.DLG_ACCOUNT_COMMON_TIPS, {
      title = GetS(15385),
      content = {
        normal = GetS(stringId)
      },
      next = {
        func = function()
          self:startLogout(curLoginOffType, targetUin, key, password)
        end,
        title = GetS(3010),
        params = {}
      },
      cancle = {
        event = nil,
        title = GetS(3018),
        params = {}
      }
    })
  end
end

function MiniUINewAccountLoginOffMain:startLogout(type, uin, key, password)
  LoginManager:RunnInThread(function()
    NewAccountService:ReqLogout(function(bSuccess)
      if not bSuccess then
        return
      end
      NewAccountHelper:RemoveDlgOrder(self.className)
      NewAccountHelper:PopDlgOrder()
      local isIos = GetClientInfo():isApple()
      
      local function func()
        MessageBox(isIos and 14 or 26, GetS(isIos and 35505 or 35518, uin), function(btn)
          if btn == "center" then
            func()
            GetClientInfo():gameExit(false)
          end
        end)
      end
      
      func()
    end, type, key, password)
  end)
end

function MiniUINewAccountLoginOffMain:checkLogoutValid(targetUin, agreeTxt, password, isAgree)
  local bContinue = false
  local bRight, stringId = NewAccountHelper:CheckLoginPasswordValid(password)
  if not bRight then
    ShowGameTipsWithoutFilter(GetS(stringId))
    return bContinue
  end
  if agreeTxt ~= GetS(35540) then
    ShowGameTipsWithoutFilter(GetS(35541))
    return bContinue
  end
  if not isAgree then
    ShowGameTipsWithoutFilter(GetS(35525))
    return bContinue
  end
  bContinue = true
  return bContinue
end

function MiniUINewAccountLoginOffMain:onClickButtonAgreement()
  NewAccountHelper:ShowLogoutAgrement()
end

function MiniUINewAccountLoginOffMain:onClickButtonChangeLoginType(loginOffType)
  local curLoginOffType = self.model:getLoginOffType()
  if loginOffType == curLoginOffType then
    return
  end
  self.model:setLoginOffType(loginOffType)
  self.view:updateView(self.model:getIncomingParam())
  self:registerEventCallbacks()
end

function MiniUINewAccountLoginOffMain:onClickButtonPasswordHide(obj)
  self.view:setPasswordDesensitization(not obj:isSelected())
end

function MiniUINewAccountLoginOffMain:onClickButtonChanged(obj, context)
  local selected = obj:isSelected()
  if selected then
    local IDList = self.model:getQuestionList()
    local key = self.model:getQuestionPassword().key or 0
    
    local function callback(obj, context)
      local keydata = obj:getCustomData() or IDList[1]
      if keydata and keydata.key then
        self.model:setQuestionPassword(keydata.key, "")
        self.view:updateSelectKeyItem(keydata.key)
      end
    end
    
    self.view:showPopupMenu(obj, context, IDList, key, callback)
  end
end

function MiniUINewAccountLoginOffMain:onClickButtonClose()
  NewAccountHelper:RemoveDlgOrder(self.className)
  NewAccountHelper:PopDlgToRoot()
end

function MiniUINewAccountLoginOffMain:onClickButtonReturn()
  NewAccountHelper:RemoveDlgOrder(self.className)
  NewAccountHelper:PopDlgOrder()
end
