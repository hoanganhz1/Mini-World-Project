local HomeMainModel = Class("HomeMainModel", ClassList.UIBaseModel)

function HomeMainModel:Create(param)
  return ClassList.HomeMainModel.new(param)
end

function HomeMainModel:Init()
  self.data.harvestItemAnimCfg = {
    {
      use = false,
      offsetX = 0,
      offsetY = 0
    },
    {
      use = false,
      offsetX = 0,
      offsetY = 0
    },
    {
      use = false,
      offsetX = 0,
      offsetY = 0
    },
    {
      use = false,
      offsetX = 0,
      offsetY = 0
    },
    {
      use = false,
      offsetX = 0,
      offsetY = 0
    },
    {
      use = false,
      offsetX = 0,
      offsetY = 0
    },
    {
      use = false,
      offsetX = 0,
      offsetY = 0
    },
    {
      use = false,
      offsetX = 0,
      offsetY = 0
    },
    {
      use = false,
      offsetX = 0,
      offsetY = 0
    },
    {
      use = false,
      offsetX = 0,
      offsetY = 0
    }
  }
  self.data.speedX = 0
  self.data.speedY = 0
  self.data.offsetX = 0
  self.data.offsetY = 0
  self.data.isShowWelcomTip = false
  self.data.isFirstEnterHomeLand = true
  self.data.needCloseList = {}
  self.data.isReturnFromFriendHome = false
end

function HomeMainModel:IsReturnFromFriendHome()
  return self.data.isReturnFromFriendHome
end

function HomeMainModel:SetReturnFromFriendHome(status)
  self.data.isReturnFromFriendHome = status
end

function HomeMainModel:isFirstEnterHomeLand()
  return self.data.isFirstEnterHomeLand == true
end

function HomeMainModel:setFirstEnterHomeLand(bFirst)
  self.data.isFirstEnterHomeLand = bFirst
end

function HomeMainModel:getNeedCloseList()
  return self.data.needCloseList or {}
end

function HomeMainModel:addCloseUiWhenQuit(ctrlName)
  if not self.data.needCloseList[ctrlName] then
    self.data.needCloseList[ctrlName] = ctrlName
  end
end

function HomeMainModel:ResetNeedCloseList()
  self.data.needCloseList = {}
end

function HomeMainModel:isShowWelcomeTip()
  return self.data.isShowWelcomTip == true
end

function HomeMainModel:setShowWelcomeTip(b)
  self.data.isShowWelcomTip = b
end

function HomeMainModel:SetIsMaster(isMaster)
  self.data.isMaster = isMaster
end

function HomeMainModel:GetIsMaster()
  return self.data.isMaster
end

function HomeMainModel:SetHarvestItemAnimCfgUse(index, value)
  if self.data.harvestItemAnimCfg[index] then
    self.data.harvestItemAnimCfg[index].use = value
  end
end

function HomeMainModel:SetHarvestItemAnimCfgOffset(index, offsetx, offsety)
  if self.data.harvestItemAnimCfg[index] then
    self.data.harvestItemAnimCfg[index].offsetX = offsetx
    self.data.harvestItemAnimCfg[index].offsetY = offsety
  end
end

function HomeMainModel:SetHarvestItemAnimCfgCallFunc(index, func)
  if self.data.harvestItemAnimCfg[index] then
    self.data.harvestItemAnimCfg[index].callFunc = func
  end
end

function HomeMainModel:GetHarvestItemAnimCfg(index)
  if index and self.data.harvestItemAnimCfg[index] then
    return self.data.harvestItemAnimCfg[index]
  end
  return self.data.harvestItemAnimCfg
end

function HomeMainModel:InitHarvestAnimData(startRect, endRect)
  self.data.offsetX = endRect:GetRight() + endRect:GetWidth() / 2 - startRect:GetRight()
  self.data.offsetY = endRect:GetTop() - startRect:GetTop()
  self.data.speedX = self.data.offsetX / (self.define.harvestAnimTime / self.define.harvestAnimUpateTime)
  self.data.speedY = self.data.offsetY / (self.define.harvestAnimTime / self.define.harvestAnimUpateTime)
end

function HomeMainModel:GetHarvestAnimOffset()
  return self.data.offsetX, self.data.offsetY
end

function HomeMainModel:GetHarvestAnimSpeed()
  return self.data.speedX, self.data.speedY
end
