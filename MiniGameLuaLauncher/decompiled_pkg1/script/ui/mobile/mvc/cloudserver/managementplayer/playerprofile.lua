PlayerProfileCtrl = {
  ReqState = false,
  ReqQueue = {},
  EveryReqSum = 10,
  ErrorCount = 0,
  ErrorMax = 30,
  Profile = {}
}

function PlayerProfileCtrl:GetProfileUinAdd(uin)
  if uin and self.Profile[uin] then
    return deep_copy_table(self.Profile[uin])
  end
  self:AddReqQueue(uin)
  return nil
end

function PlayerProfileCtrl:GetProfileUin(uin)
  if uin and self.Profile[uin] then
    return deep_copy_table(self.Profile[uin])
  end
  return nil
end

function PlayerProfileCtrl:SetProfileUin(uin, info)
  uin = tonumber(uin)
  self.Profile[uin] = info
end

function PlayerProfileCtrl:AddReqQueue(uins)
  print("PlayerProfileCtrl:AddReqQueue", uins)
  if type(uins) == "table" then
    for i = 1, #uins do
      table.insert(self.ReqQueue, uins[i])
    end
  else
    table.insert(self.ReqQueue, uins)
  end
  if self.ReqState == false then
    threadpool:work(function()
      self:StartReqQueuePlayerProfile()
    end)
  end
end

function PlayerProfileCtrl:ClearQueue()
  self.ReqQueue = nil
  self.ReqQueue = {}
end

function PlayerProfileCtrl:StartReqQueuePlayerProfile()
  self.ReqState = true
  while self.ReqState do
    local erq = {}
    local count = 0
    for i = 1, #self.ReqQueue do
      if self:GetProfileUin() then
        table.remove(self.ReqQueue, i)
      else
        count = count + 1
        table.insert(erq, self.ReqQueue[i])
        if count >= self.EveryReqSum then
          break
        end
      end
    end
    local code, ret = self:ReqPlayerProfile(erq)
    if code == 0 and ret and type(ret) == "table" then
      for i = 1, #ret do
        for j = 1, self.EveryReqSum do
          if self.ReqQueue[j] == ret[i].uin then
            self:SetProfileUin(ret[i].uin, ret[i])
            table.remove(self.ReqQueue, j)
          end
        end
      end
      self.ErrorCount = self.ErrorCount + self.EveryReqSum - #ret
    else
      self.ErrorCount = self.ErrorCount + 5
    end
    if 0 >= #self.ReqQueue or self.ErrorCount > self.ErrorMax then
      self.ErrorCount = 0
      self.ReqState = false
      return
    end
    threadpool:wait(1)
  end
end

function PlayerProfileCtrl:ReqUinPlayerProfile(uin)
end

function PlayerProfileCtrl:ReqPlayerProfile(uins)
  if uins == nil then
    return
  end
  local uinlist = ""
  if type(uins) == "table" then
    uinlist = table.concat(uins, ",")
  else
    uinlist = uins
  end
  local myuin = AccountManager:getUin()
  local url = g_http_root_map .. "miniw/profile/?act=getProfileBatch&op_uin_list=" .. uinlist .. "&" .. http_getS1Map(myuin)
  while not ns_http do
    threadpool:wait(0)
  end
  local timeout = timeout or config and config.timeout or 30
  local seq = gen_gid()
  ns_http.func.rpc(url, function(ret)
    threadpool:notify(seq, ErrorCode.OK, ret)
  end, nil, nil, true)
  return threadpool:wait(seq, timeout)
end
