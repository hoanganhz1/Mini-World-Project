local HomelandRankUpgradeCtrl = Class("HomelandRankUpgradeCtrl", ClassList.UIBaseCtrl)

function HomelandRankUpgradeCtrl:Create(param)
  return ClassList.HomelandRankUpgradeCtrl.new(param)
end

function HomelandRankUpgradeCtrl:Init(param)
  self.define.CostType = {
    Free = 0,
    MiniCoin = 1,
    HomeCoin = 2,
    HomeBean = 3,
    MiniPoint = 4,
    Item = 5
  }
  self.define.standReportViewEventTable = {
    BREEDING_AREA = {
      BreedingLevel = "HomelandRankUpgrade",
      BreedingLevelUp = "HomelandRankUpgradeBodyUpgradeBtn",
      Close = "HomelandRankUpgradeBodyCloseBtn"
    }
  }
end

function HomelandRankUpgradeCtrl:Start()
end

function HomelandRankUpgradeCtrl:Refresh()
  local nextrank = GetInst("HomeLandDataManager"):GetNextRankInfo()
  local currentrank = GetInst("HomeLandDataManager"):getCurrentRankInfo()
  local viewdata = {
    Level = currentrank.Level,
    AnimalNum = currentrank.AnimalNum,
    AnimalMaxNum = currentrank.AnimalMaxNum,
    ConditionHomeLv = nextrank.NeedHomeLv,
    CostType = nextrank.CostType,
    CostNum = nextrank.CostNum,
    NextLevel = nextrank.PastureLv,
    CostItemID = nextrank.CostItemID,
    CostItemNum = nextrank.CostItemNum
  }
  self.model:SetByKey("upData", viewdata)
  local nextData = {
    Level = nextrank.PastureLv,
    AnimalNum = nextrank.RaiseNum
  }
  self.view:UpdateFrameInfo(viewdata, nextData)
  self.model:SetByKey("NextLevel", nextrank.PastureLv)
  self:StandReportView()
end

function HomelandRankUpgradeCtrl:Reset()
end

function HomelandRankUpgradeCtrl:HandleEvent()
end

function HomelandRankUpgradeCtrl:OnHide()
end

function HomelandRankUpgradeCtrl:StandReportView()
  local event = "view"
  for cID, oTable in pairs(self.define.standReportViewEventTable) do
    for oID, frameName in pairs(oTable) do
      if IsUIFrameShown(frameName) then
        if frameName == "HomelandRankUpgrade" then
          local upData = self.model:GetByKey("upData")
          local currentLevel = upData.Level
          Homeland_StandReportSingleEvent(cID, oID, "click", {
            standby1 = tostring(currentLevel)
          })
          Homeland_StandReportSingleEvent(cID, oID, event, {
            standby1 = tostring(currentLevel)
          })
        else
          Homeland_StandReportSingleEvent(cID, oID, event)
        end
      end
    end
  end
end

function HomelandRankUpgradeCtrl:HomelandRankUpgradeCloseBtn_OnClick()
  GetInst("UIManager"):Close("HomelandRankUpgrade")
  Homeland_StandReportSingleEvent("BREEDING_AREA", "Close", "click")
end

function HomelandRankUpgradeCtrl:UpgradeClicked()
  local checkThrough = true
  local upData = self.model:GetByKey("upData")
  local needHomeLv = upData.ConditionHomeLv
  local curHomeLv = GetInst("HomeLandDataManager"):GetMasterHomeLevel()
  local costType = upData.CostType
  local costNum = upData.CostNum
  local costItemId = upData.CostItemID
  local costItemNum = upData.CostItemNum
  if needHomeLv <= curHomeLv then
    local costItemList = {}
    local ok, costList = GetInst("HomeLandDataManager"):GetBackpackCostList(costItemId, costItemNum)
    if not ok then
      ShowGameTips(GetS(609))
      checkThrough = false
    end
    if costType ~= 0 and checkThrough then
      local preText, curNum = "", 0
      if costType == 1 then
        preText = GetS(74)
        curNum = AccountManager:getAccountData():getMiniCoin()
      elseif costType == 2 then
        preText = GetS(41016)
        curNum = GetInst("HomeLandDataManager"):GetMasterHomeCoin()
      elseif costType == 3 then
        preText = GetS(372)
        curNum = AccountManager:getAccountData():getMiniBean()
      elseif costType == 4 then
        preText = GetS(23042)
        curNum = AccountManager:getAccountData():getADPoint()
      elseif costType == 5 and costItemId then
        local def = ItemDefCsv:get(costItemId)
        preText = ""
        if def then
          preText = def.Name
        end
        curNum = GetInst("HomeLandDataManager"):GetBackpackItemTotalNum(costItemId)
      end
      if costNum > curNum then
        local tips = GetS(41582, preText)
        ShowGameTipsWithoutFilter(tips, 3)
        checkThrough = false
      end
    end
  else
    local homeLvTxt = GetS(41104)
    local tips = GetS(41582, homeLvTxt)
    ShowGameTipsWithoutFilter(tips, 3)
    checkThrough = false
  end
  if checkThrough then
    local params = {
      act = "breed_unlock",
      next_level = self.model:GetByKey("NextLevel")
    }
    
    local function cb(ret, userdata)
      MessageBox(5, GetS(41572), function(btn)
        if btn == "left" then
          EnterHomeLandInfo = {
            step = HomeLandInterativeStep.RELOAD_OWN_HOME_LAND
          }
          ExitHomeLandAndTurnToNextOperate()
        end
      end)
      GetInst("UIManager"):Close("HomelandRankUpgrade")
    end
    
    local nextLevel = self.model:GetByKey("NextLevel")
    Homeland_StandReportSingleEvent("BREEDING_AREA", "BreedingLevelUp", "click", {standby1 = 1, standby2 = nextLevel})
    GetInst("HomeLandService"):RequestHomeNetwork(params, "Homeland_Rank_Next_Unlock", {callback = cb})
  else
    local upData = self.model:GetByKey("upData")
    local currentLevel = upData.Level
    Homeland_StandReportSingleEvent("BREEDING_AREA", "BreedingLevelUp", "click", {standby1 = 0, standby2 = currentLevel})
  end
end

function HomelandRankUpgradeCtrl:HomelandRankUpgradeMaterial_OnMouseDown()
  SetMTipsInfo(-1, this:GetName(), true, this:GetClientID())
end

function HomelandRankUpgradeCtrl:HomelandRankUpgradeMaterial_OnMouseUp()
  HideMTipsInfo()
end

function HomelandRankUpgradeCtrl:HomelandRankUpgradeMaterial_OnMouseEnter_PC()
  SetMTipsInfo(-1, this:GetName(), true, this:GetClientID())
end

function HomelandRankUpgradeCtrl:HomelandRankUpgradeMaterial_OnMouseLeave_PC()
  HideMTipsInfo()
end
