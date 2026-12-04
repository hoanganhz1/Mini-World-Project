local MiniUINewAccountLoginSwitchModel = Class("MiniUINewAccountLoginSwitchModel")

function MiniUINewAccountLoginSwitchModel:init(param, define)
  self.define = define
  self.data = {}
  self.data.curSelData = {}
  self:setIncomingParam(param)
  self:setCurSelData(self:getCurrentAccount())
end

function MiniUINewAccountLoginSwitchModel:setIncomingParam(param)
  self.data.incomingParam = param
end

function MiniUINewAccountLoginSwitchModel:getIncomingParam()
  return self.data.incomingParam
end

function MiniUINewAccountLoginSwitchModel:getCurrentAccount()
  return self.data.incomingParam.current
end

function MiniUINewAccountLoginSwitchModel:setCurrentAccount(data)
  self.data.incomingParam.current = data or {}
end

function MiniUINewAccountLoginSwitchModel:getHistoryAccount()
  return self.data.incomingParam.history
end

function MiniUINewAccountLoginSwitchModel:setHistoryAccount(datas)
  self.data.incomingParam.history = datas or {}
end

function MiniUINewAccountLoginSwitchModel:setCurSelData(data)
  self.data.curSelData = data or {}
end

function MiniUINewAccountLoginSwitchModel:getCurSelData()
  return self.data.curSelData
end
