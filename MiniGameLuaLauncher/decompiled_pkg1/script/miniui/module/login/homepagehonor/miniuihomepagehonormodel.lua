local MiniUIHomepageHonorModel = Class("MiniUIHomepageHonorModel")

function MiniUIHomepageHonorModel:init(param)
  self.data = {}
  self.data.currentUin = 0
  self.data.uinList = {}
  self:setIncomingParam(param)
end

function MiniUIHomepageHonorModel:setIncomingParam(param)
  self.data.incomingParam = param
end

function MiniUIHomepageHonorModel:getIncomingParam()
  return self.data.incomingParam
end

function MiniUIHomepageHonorModel:setCurrentUin(currentUin)
  self.data.currentUin = currentUin
end

function MiniUIHomepageHonorModel:getCurrentUin()
  return self.data.currentUin
end

function MiniUIHomepageHonorModel:setUinList(list)
  self.data.uinList = list
end

function MiniUIHomepageHonorModel:getUinList()
  return self.data.uinList
end

function MiniUIHomepageHonorModel:isHonorChanelUin(uin)
  for key, var in pairs(self.data.uinList) do
    if uin == var.uin and var.loginType == GameEnum.eLoginType.eHonorChannel then
      return true
    end
  end
  return false
end
