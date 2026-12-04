local MiniUIMergeAccountMain = Class("MiniUIMergeAccountMain", ClassList.MiniUICommonNodeClass)
F12_RELOAD("MiniUIMergeAccountMain")

function MiniUIMergeAccountMain:onLoad()
  if not self.rootNode then
    return
  end
  self.rootNode:makeFullScreen()
  self.rootNode:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.model = ClassList.MiniUIMergeAccountMainModel:new()
  self.view = ClassList.MiniUIMergeAccountMainView:new()
  self.view.rootNode = self.rootNode
  self.view.owner = self
  self.view:onLoad()
end

function MiniUIMergeAccountMain:init(param)
  if not self.rootNode then
    return
  end
  self.model:init(param)
  self.view:init(self.model:getIncomingParam())
end

function MiniUIMergeAccountMain:onShow()
end

function MiniUIMergeAccountMain:onHide()
  self:setOperateUI(false)
end

function MiniUIMergeAccountMain:onRemove()
end

function MiniUIMergeAccountMain:onClosePanel(obj, context)
  GetInst("MergeAccountMgr"):CloseMergeUI(EMergeAccountUIType.MergeAccountMain)
end

function MiniUIMergeAccountMain:onSwitchAccount(obj, context)
  G_MergeLogout({
    uiName = "MiniUIMergeAccountMain"
  })
end

function MiniUIMergeAccountMain:onSetPassword(obj, context)
  local merge_service = LoginManager:GetMergeService()
  if not merge_service then
    return
  end
  local account_type = merge_service:GetCurAccountType()
  local has_password = merge_service:HasSetPassword()
  
  local function is_need_bind_email(account_type, has_password)
    if account_type == LoginManager.EAccountType.Mobile then
      return true
    elseif account_type == LoginManager.EAccountType.Third then
      return true
    elseif has_password then
      return true
    end
    return false
  end
  
  if is_need_bind_email(account_type, has_password) then
    if merge_service:IsBindEmail() then
      self:onFindAccount()
    else
      ShowGameTipsWithoutFilter(GetS(32113))
    end
  else
    DebugMergePrint("\230\181\183\229\164\150\230\184\184\229\174\162\232\174\190\231\189\174\229\175\134\231\160\129")
    local param = {}
    param.is_in_game = GetInst("MergeAccountMgr"):IsInGame()
    self:OpenMergeAccountUI(EMergeAccountUIType.MergeResetPassword, param)
  end
end

function MiniUIMergeAccountMain:onFindAccount(obj, context)
  local param = {}
  param.keep = true
  param.is_in_game = GetInst("MergeAccountMgr"):IsInGame()
  self:OpenMergeAccountUI(EMergeAccountUIType.MergeEmailAthOfPwd, param)
end

function MiniUIMergeAccountMain:onBindAccount(obj, context)
  self:OpenMergeAccountUI(EMergeAccountUIType.MergeBindAccount)
end

function MiniUIMergeAccountMain:OpenMergeAccountUI(name, param)
  GetInst("MergeAccountMgr"):OpenMergeAccountUI(name, param)
end
