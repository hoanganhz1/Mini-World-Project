local MiniUIMergeBindAccountModel = Class("MiniUIMergeBindAccountModel")

function MiniUIMergeBindAccountModel:init(param)
  self.data = {}
  self.data.account_bindings = {}
  self:setIncomingParam(param)
end

function MiniUIMergeBindAccountModel:setIncomingParam(param)
  self.data.incomingParam = param
end

function MiniUIMergeBindAccountModel:getIncomingParam()
  return self.data.incomingParam
end

function MiniUIMergeBindAccountModel:getAccountBindingDict()
  local merge_service = LoginManager:GetMergeService()
  if merge_service then
    self.data.account_bindings = merge_service:GetAccountBindingDict()
  end
  return self.data.account_bindings
end

function MiniUIMergeBindAccountModel:clearData()
  if self.data then
    self.data.account_bindings = {}
  else
    self.data = {}
  end
end

function MiniUIMergeBindAccountModel:getLoginSafeEmailAthStatus()
  local status = false
  if AccountManager.getloginsafeverify then
    status = AccountManager:getloginsafeverify()
  end
  return status
end

function MiniUIMergeBindAccountModel:enableLoginSafeEmailAth()
  return if_show_acc_logincheck_switch()
end
