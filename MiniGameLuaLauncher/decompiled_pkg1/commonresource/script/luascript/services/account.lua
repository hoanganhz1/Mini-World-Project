if not class then
  return
end
return class.define("SSAccount", {
  isAccountPlayer = function(self, uin)
    if uin == AccountManager:getUin() then
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  isAccountLogin = function(self)
    if AccountManager:client_ready() then
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  isAccountBind = function(self)
    if AccountManager:isBindAccount() then
      return ErrorCode.OK
    end
    return ErrorCode.FAILED
  end,
  getAccountUin = function(self)
    if not AccountManager:client_ready() then
      return ErrorCode.OK, 1
    else
      local uin = AccountManager:getUin()
      return ErrorCode.OK, uin
    end
  end,
  bindAccountPasswordQuestion = function(self, password, question1, answer1, question2, answer2)
    if AccountManager:isBindAccount() then
      return ErrorCode.FAILED
    end
    password = tostring(password)
    question1 = tostring(question1)
    answer1 = tostring(answer1)
    question2 = tostring(question2)
    answer2 = tostring(answer2)
    if password and question1 and answer1 and question2 and answer2 and AccountManager.auth_set ~= nil then
      local info = {
        {0, password},
        {
          1,
          question1,
          answer1
        },
        {
          2,
          question2,
          answer2
        }
      }
      local result = threadpool:work(AccountManager.auth_set, AccountManager, info)
      if result then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  loginAccountByUin = function(self, mini, password)
    if CheckMinihaoValid(mini) then
      mini = getLongUin(mini)
    end
    if AccountManager.setAccountPasswd ~= nil then
      local result = threadpool:work(AccountManager.setAccountPasswd, AccountManager, mini, password)
      if result then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  loginAccount = function(self, type, password)
    type = tonumber(type) or 0
    if type == 0 then
      local current = AccountManager:load_from_file("current")
      if current then
        if AccountManager:requestEnterGame2New() then
          local code = AccountManager:requestEnterGame()
          if code ~= ErrorCode.OK then
            local result = threadpool:work(AccountManager.get_account_info, AccountManager, 1)
            local result = threadpool:work(AccountManager.requestModifyRole, AccountManager, "minicode", 2, 0)
            local result = threadpool:work(AccountManager.login, AccountManager, 1, password)
            return result and ErrorCode.OK or ErrorCode.FAILED
          end
        end
      else
        local result = threadpool:work(AccountManager.get_account_info, AccountManager, 1)
        local result = threadpool:work(AccountManager.requestModifyRole, AccountManager, "minicode", 2, 0)
        local result = threadpool:work(AccountManager.login, AccountManager, 1, password)
        return result and ErrorCode.OK or ErrorCode.FAILED
      end
    elseif type == 1 then
      local result = threadpool:work(AccountManager.get_account_info, AccountManager, 1)
      local result = threadpool:work(AccountManager.requestModifyRole, AccountManager, "minicode", 2, 0)
      local result = threadpool:work(AccountManager.login, AccountManager, 1, password)
      return result and ErrorCode.OK or ErrorCode.FAILED
    elseif type == 2 and AccountManager:requestEnterGame2New() then
      local code = AccountManager:requestEnterGame()
      return code
    end
    return ErrorCode.FAILED
  end
}, class.ServiceBase)
