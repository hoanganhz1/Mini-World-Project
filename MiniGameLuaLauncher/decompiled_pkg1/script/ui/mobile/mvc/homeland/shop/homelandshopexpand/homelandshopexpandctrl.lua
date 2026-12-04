local HomelandShopExpandCtrl = Class("HomelandShopExpandCtrl", ClassList.UIBaseCtrl)

function HomelandShopExpandCtrl:Create(param)
  return ClassList.HomelandShopExpandCtrl.new(param)
end

function HomelandShopExpandCtrl:Init(param)
end

function HomelandShopExpandCtrl:Refresh()
  self.view:InitView()
  self:ReqHomeExpandInfo()
  standReportEvent("615", "MINI_MY_HOMELAND_SHOP_EXTENSION", "-", "view")
end

function HomelandShopExpandCtrl:Reset()
end

function HomelandShopExpandCtrl:Show()
end

function HomelandShopExpandCtrl:UpdatePanel(ret)
  local curLvData = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeBuildDef", ret.data.level)
  local nextLvData = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeBuildDef", ret.data.level + 1)
  local isFullLv = ret.data.max_level_flag or false
  self.model:SetByKey("nextLvData", nextLvData)
  self.view:UpdatePanel(curLvData, nextLvData, isFullLv)
end

function HomelandShopExpandCtrl:ReqHomeExpandInfo()
  local function callback(ret, userdata)
    self:UpdatePanel(ret)
    
    GetInst("UIManager"):GetCtrl("HomelandShop"):UpdateManorCoin()
  end
  
  GetInst("HomeLandService"):ReqBuildingInfo(callback)
end

function HomelandShopExpandCtrl:UpgradeBtn_OnClick()
  local homeLv = GetInst("HomeLandDataManager"):GetMasterHomeLevel()
  local nextLvData = self.model:GetByKey("nextLvData")
  print("HomelandShopExpandCtrl = homeLv = " .. homeLv .. " nextLvData.NeedHomeLv = " .. nextLvData.NeedHomeLv)
  if homeLv < nextLvData.NeedHomeLv then
    ShowGameTips(GetS(41095, nextLvData.NeedHomeLv))
    standReportEvent("615", "MINI_MY_HOMELAND_SHOP_EXTENSION", "Extension", "click", {standby1 = "0"})
    return
  end
  local tips = GetS(41096, GetS(nextLvData.BuildSize))
  
  local function cb(ret, userdata)
    self:UpdatePanel(ret)
    GetInst("UIManager"):Open("SuccBox", {data = nextLvData})
  end
  
  GetInst("UIManager"):Open("HomelandShopExpandConfirm", {data = nextLvData, callback = cb})
  standReportEvent("615", "MINI_MY_HOMELAND_SHOP_EXTENSION", "Extension", "click", {standby1 = "1"})
end
