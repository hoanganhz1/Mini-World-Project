local MiniUINewAccountFindSelModel = Class("MiniUINewAccountFindSelModel")

function MiniUINewAccountFindSelModel:init(param, define)
  self.define = define
  self.data = {}
  self.data.curEmailCoolTime = 0
  self.data.curPhoneCoolTime = 0
  self:setIncomingParam(param)
end

function MiniUINewAccountFindSelModel:setIncomingParam(param)
  self.data.incomingParam = param
end

function MiniUINewAccountFindSelModel:getIncomingParam()
  return self.data.incomingParam
end

function MiniUINewAccountFindSelModel:setCurEmailCoolTime(time)
  self.data.curEmailCoolTime = time or 0
end

function MiniUINewAccountFindSelModel:getCurEmailCoolTime()
  return self.data.curEmailCoolTime
end

function MiniUINewAccountFindSelModel:setCurPhoneCoolTime(time)
  self.data.curPhoneCoolTime = time or 0
end

function MiniUINewAccountFindSelModel:getCurPhoneCoolTime()
  return self.data.curPhoneCoolTime
end
