local MiniUIMergeResetPassword = Class("MiniUIMergeResetPassword", ClassList.MiniUICommonNodeClass)
F12_RELOAD("MiniUIMergeResetPassword")

function MiniUIMergeResetPassword:onLoad()
  if not self.rootNode then
    return
  end
  self.rootNode:makeFullScreen()
  self.rootNode:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.model = ClassList.MiniUIMergeResetPasswordModel:new()
  self.view = ClassList.MiniUIMergeResetPasswordView:new()
  self.view.rootNode = self.rootNode
  self.view.owner = self
  self.view:onLoad()
end

function MiniUIMergeResetPassword:init(param)
  if not self.rootNode then
    return
  end
  self.model:init(param)
  self.view:init(self.model:getIncomingParam())
end

function MiniUIMergeResetPassword:onShow()
end

function MiniUIMergeResetPassword:onHide()
end

function MiniUIMergeResetPassword:onRemove()
end

function MiniUIMergeResetPassword:onClosePanel(obj, context)
  GetInst("MergeAccountMgr"):CloseMergeUI(EMergeAccountUIType.MergeResetPassword)
end

function MiniUIMergeResetPassword:onConfirm(obj, context)
  local password = self.model:getPassword()
  local confirm_pwd = self.model:getConfirmPassword()
  local code_1, code_2, tips_id = self:CheckPasswordValid(password, true)
  if code_1 ~= 0 or code_2 ~= 0 then
    return
  end
  local merge_service = LoginManager:GetMergeService()
  if merge_service then
    local uin = AccountManager:getUin()
    local is_in_game = self.model:getIsInGame()
    if is_in_game then
      merge_service:MergeResetPassword(uin, self.model:getBindEmail(), password)
    else
      merge_service:MergeRecoverPassword(self.model:getBindEmail(), password)
    end
  end
end

function MiniUIMergeResetPassword:CheckPasswordValid(password, is_showTips)
  is_showTips = is_showTips or false
  local pwd = self.model:getPassword()
  local confirm_pwd = self.model:getConfirmPassword()
  local is_diff = pwd ~= confirm_pwd
  local is_empty_one = confirm_pwd == "" or self.model:getPassword() == ""
  self.view:displayErrorTips(1, false)
  self.view:displayErrorTips(2, false)
  local code_1 = 0
  local code_2 = 0
  if is_empty_one or is_diff then
    code_1 = -1
    self.view:displayErrorTips(2, is_diff)
    if is_showTips then
      ShowGameTips(GetS(3102), 3)
    end
  end
  code_2, tips_id = LoginManager:CheckPasswordValid(password)
  if code_2 ~= 0 then
    self.view:displayErrorTips(1, true, tips_id)
    if is_showTips then
      ShowGameTips(GetS(tips_id), 3)
    end
  end
  return code_1, code_2, tips_id
end

function MiniUIMergeResetPassword:onInputPassword(password)
  self.model:setPassword(password)
end

function MiniUIMergeResetPassword:onInputConfirmPassword(password)
  self.model:setConfirmPassword(password)
end

function MiniUIMergeResetPassword:clearSelf()
  self.model:clearData()
  self.view:clearData()
end
