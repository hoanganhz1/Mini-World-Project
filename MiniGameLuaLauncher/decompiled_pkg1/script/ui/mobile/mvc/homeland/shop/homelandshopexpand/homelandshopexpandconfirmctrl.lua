local HomelandShopExpandConfirmCtrl = Class("HomelandShopExpandConfirmCtrl", ClassList.UIBaseCtrl)

function HomelandShopExpandConfirmCtrl:Create(param)
  return ClassList.HomelandShopExpandConfirmCtrl.new(param)
end

function HomelandShopExpandConfirmCtrl:Init(param)
end

function HomelandShopExpandConfirmCtrl:Start()
end

function HomelandShopExpandConfirmCtrl:Refresh()
  local params = self.model:GetIncomingParam()
  self.view:InitView(params.data)
  standReportEvent("615", "MINI_MY_HOMELAND_SHOP_EXTENSION_CONFIRM2", "-", "view")
end

function HomelandShopExpandConfirmCtrl:Reset()
  self.model:Reset()
end

function HomelandShopExpandConfirmCtrl:CancelBtn_OnClick()
  GetInst("UIManager"):Close("HomelandShopExpandConfirm")
end

function HomelandShopExpandConfirmCtrl:SureBtn_OnClick()
  local params = self.model:GetIncomingParam()
  local costId = params.data.CostItemID
  local costMaterialNum = params.data.CostItemNum
  local costNum = params.data.CostNum
  local costType = params.data.CostType
  
  local function callback(ret, userdata)
    ShowGameTips(GetS(41478))
    if params.callback then
      params.callback(ret)
      GetInst("UIManager"):Close("HomelandShopExpandConfirm")
    end
  end
  
  local isSatisfy = false
  local hasNum = 0
  local str = ""
  if costType == 0 then
  elseif costType == 1 then
    hasNum = AccountManager:getAccountData():getMiniCoin()
    str = GetS(41011)
  elseif costType == 2 then
    hasNum = GetInst("HomeLandDataManager"):GetMasterHomeCoin()
    str = GetS(41012)
  elseif costType == 3 then
    hasNum = AccountManager:getAccountData():getMiniBean()
    str = GetS(41013)
  elseif costType == 4 then
    hasNum = AccountManager:getAccountData():getADPoint()
    str = GetS(41014)
  end
  if costType ~= 0 then
    if costNum <= hasNum then
      isSatisfy = true
    else
      ShowGameTipsWithoutFilter(str, 3)
      standReportEvent("615", "MINI_MY_HOMELAND_SHOP_EXTENSION_CONFIRM2", "UpGrade", "click", {
        standby1 = tostring(1)
      })
      return
    end
  else
    isSatisfy = true
  end
  if isSatisfy then
    local costItemList = {}
    local ok, costList = GetInst("HomeLandDataManager"):GetBackpackCostList(costId, costMaterialNum)
    if not ok then
      ShowGameTips(GetS(609))
      standReportEvent("615", "MINI_MY_HOMELAND_SHOP_EXTENSION_CONFIRM2", "UpGrade", "click", {
        standby1 = tostring(2)
      })
      return
    end
    for k, v in pairs(costList or {}) do
      table.insert(costItemList, {
        itemId = costId,
        sid = v.sid,
        num = v.num,
        costType = costType
      })
    end
    standReportEvent("615", "MINI_MY_HOMELAND_SHOP_EXTENSION_CONFIRM2", "UpGrade", "click", {
      standby1 = tostring(0)
    })
    GetInst("HomeLandService"):ReqBuildingExtend(costItemList, callback)
  end
end

function HomelandShopExpandConfirmCtrl:HomelandShopExpandConfirmMaterial_OnMouseDown()
  self.view:setMaterialDetails(true)
end

function HomelandShopExpandConfirmCtrl:HomelandShopExpandConfirmMaterial_OnMouseUp()
  self.view:setMaterialDetails(false)
end

function HomelandShopExpandConfirmCtrl:HomelandShopExpandConfirmMaterial_OnMouseEnter_PC()
  self.view:setMaterialDetails(true)
end

function HomelandShopExpandConfirmCtrl:HomelandShopExpandConfirmMaterial_OnMouseLeave_PC()
  self.view:setMaterialDetails(false)
end
