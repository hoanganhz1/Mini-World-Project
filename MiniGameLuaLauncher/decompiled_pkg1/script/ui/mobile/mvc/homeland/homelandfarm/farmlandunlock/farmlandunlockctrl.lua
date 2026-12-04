local FarmlandUnlockCtrl = Class("FarmlandUnlockCtrl", ClassList.UIBaseCtrl)

function FarmlandUnlockCtrl:Create(param)
  return ClassList.FarmlandUnlockCtrl.new(param)
end

function FarmlandUnlockCtrl:Init(param)
  self.define.standReportViewEventTable = {
    FARMING_AREA = {
      FarmAmount = "FarmlandUnlock",
      FarmAmountUp = "FarmlandUnlockOkBtn",
      Close = "FarmlandUnlockCloseBtn"
    }
  }
end

function FarmlandUnlockCtrl:Start()
  self.view:SetTitleText()
end

function FarmlandUnlockCtrl:Refresh()
  local farmlandId = HomelandCallModuleScript("HomelandFarmModule", "getFarmReclaMationNum")
  self:FreshView(farmlandId)
  self:StandReportView()
end

function FarmlandUnlockCtrl:FreshView(farmlandId)
  self.view:SetUnlockInfo(farmlandId)
end

function FarmlandUnlockCtrl:Update()
  self.view:ScaleAdjust()
end

function FarmlandUnlockCtrl:StandReportView()
  local event = "view"
  for cID, oTable in pairs(self.define.standReportViewEventTable) do
    for oID, frameName in pairs(oTable) do
      if IsUIFrameShown(frameName) then
        if frameName == "FarmlandUnlock" then
          local farmlandId = HomelandCallModuleScript("HomelandFarmModule", "getFarmReclaMationNum")
          Homeland_StandReportSingleEvent(cID, oID, "click", {
            standby1 = tostring(farmlandId)
          })
          Homeland_StandReportSingleEvent(cID, oID, event, {
            standby1 = tostring(farmlandId)
          })
        else
          Homeland_StandReportSingleEvent(cID, oID, event)
        end
      end
    end
  end
end

function FarmlandUnlockCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
  Homeland_StandReportSingleEvent("FARMING_AREA", "Close", "click")
end

function FarmlandUnlockCtrl:OkBtnClicked()
  local checkThrough = true
  local farmlandId = HomelandCallModuleScript("HomelandFarmModule", "getFarmReclaMationNum")
  local farmDef = DefMgr:getFarmInfoDef(farmlandId)
  if farmDef then
    local needHomeLv = farmDef.NeedHomeLv
    local curHomeLv = GetInst("HomeLandDataManager"):GetMasterHomeLevel()
    local costType = farmDef.CostType
    local costNum = farmDef.CostNum
    local costItemId = farmDef.CostItemID
    local costItemNum = farmDef.CostItemNum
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
        elseif costType == 5 and farmDef.CostItemID then
          local def = ItemDefCsv:get(farmDef.CostItemID)
          preText = ""
          if def then
            preText = def.Name
          end
          curNum = GetInst("HomeLandDataManager"):GetBackpackItemTotalNum(farmDef.CostItemID)
        end
        if costNum > curNum then
          local tips = GetS(41485, preText)
          ShowGameTipsWithoutFilter(tips, 3)
          checkThrough = false
        end
      end
    else
      local homeLvTxt = GetS(41104)
      local tips = GetS(41485, homeLvTxt)
      ShowGameTipsWithoutFilter(tips, 3)
      checkThrough = false
    end
  else
    checkThrough = false
  end
  if checkThrough then
    Homeland_StandReportSingleEvent("FARMING_AREA", "FarmAmountUp", "click", {
      standby1 = 1,
      standby2 = farmDef.FarmlandID + 1
    })
    HomelandFarm_requestUnlock()
  else
    Homeland_StandReportSingleEvent("FARMING_AREA", "FarmAmountUp", "click", {
      standby1 = 0,
      standby2 = farmDef.FarmlandID
    })
  end
end

function FarmlandUnlockCtrl:CancelBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
  Homeland_StandReportSingleEvent("FARMING_AREA", "FarmLevelUpCancel", "click")
end

function FarmlandUnlockCtrl:FarmlandUnlockMaterial_OnMouseDown()
  SetMTipsInfo(-1, this:GetName(), true, this:GetClientID())
end

function FarmlandUnlockCtrl:FarmlandUnlockMaterial_OnMouseUp()
  HideMTipsInfo()
end

function FarmlandUnlockCtrl:FarmlandUnlockMaterial_OnMouseEnter_PC()
  SetMTipsInfo(-1, this:GetName(), true, this:GetClientID())
end

function FarmlandUnlockCtrl:FarmlandUnlockMaterial_OnMouseLeave_PC()
  HideMTipsInfo()
end
