local HomelandStoveCtrl = Class("HomelandStoveCtrl", ClassList.UIBaseCtrl)

function HomelandStoveCtrl:Create(param)
  return ClassList.HomelandStoveCtrl.new(param)
end

function HomelandStoveCtrl:Init(param)
  self.define.maxShortcutNum = 8
  self.define.GoodsGridColumn = 6
  self.define.typeMaxNum = 3
  self.define.subTypeMaxNum = 6
  self.define.maxTypeNum = 5
  self.define.maxMaterialType = 10
  self.define.moneyPath = {
    "ui/mobile/texture2/common_icon/minicoin.png",
    "ui/mobile/texture2/common_icon/icon10012.png",
    "ui/mobile/texture2/common_icon/minibean.png",
    "ui/mobile/texture2/common_icon/icon10009.png"
  }
  self.define.MineralType = 1
  self.define.CreateTypeInfo = {}
  self.define.CreateGoodsInfo = {}
  self.define.TabInfo = {}
  self.define.minListNum = 30
  self.define.reportData = {
    {
      name = "DishesAndDessert",
      key = "MINI_MY_HOMELAND_COOKING_BENCH_DISHES_AND_DESSERT"
    },
    {
      name = "Dessert",
      key = "MINI_MY_HOMELAND_COOKING_BENCH_DESSERT"
    },
    {
      name = "Drink",
      key = "MINI_MY_HOMELAND_COOKING_BENCH_DRINK"
    },
    {
      name = "Food",
      key = "MINI_MY_HOMELAND_COOKING_BENCH_FOOD"
    }
  }
  self.define.hearthLevel = {
    [1406] = 1,
    [1687] = 2,
    [1688] = 3,
    [1689] = 4,
    [1759] = 5
  }
end

function HomelandStoveCtrl:Start()
  self:Register()
end

function HomelandStoveCtrl:InitTabData()
  self.define.CreateTypeInfo = {}
  self.define.CreateGoodsInfo = {}
  self:getInfo(GetInst("HomeLandConfig").define.interfaceIdCfg.Stove)
end

function HomelandStoveCtrl:getInfo(type)
  local info = GetInst("HomeLandConfig"):GetHomeItemTab(type)
  self.define.CreateTypeInfo = {}
  local ret = {}
  for k, v in ipairs(info) do
    for m, n in ipairs(v.subTab) do
      ret[#ret + 1] = n
    end
  end
  for key, value in ipairs(ret) do
    local t = {
      name = GetS(value.nameid),
      id = value.id
    }
    self.define.CreateTypeInfo[#self.define.CreateTypeInfo + 1] = t
  end
  for k, v in ipairs(self.define.CreateTypeInfo) do
    self:getInfoByType(v)
  end
end

function HomelandStoveCtrl:getInfoByType(t, index)
  local createGoodsData = GetInst("HomeLandConfig"):GetHomeProducerItemDef(t.id)
  if index then
    self.define.CreateGoodsInfo[index] = createGoodsData
  else
    self.define.CreateGoodsInfo[#self.define.CreateGoodsInfo + 1] = createGoodsData
  end
end

function HomelandStoveCtrl:Refresh()
  standReportEvent(604, "MINI_MY_HOMELAND_COOKING_BENCH_CONTAINER", "-", "view")
  standReportEvent(604, "MINI_MY_HOMELAND_COOKING_BENCH_CONTAINER", "CookingBenchTop", "view")
  for k, v in ipairs(self.define.reportData) do
    standReportEvent(604, "MINI_MY_HOMELAND_COOKING_BENCH_CONTAINER", v.name, "view")
  end
  standReportEvent(604, "MINI_MY_HOMELAND_COOKING_BENCH_TOP", "-", "view")
  standReportEvent(604, "MINI_MY_HOMELAND_COOKING_BENCH_TOP", "Coin", "view")
  standReportEvent(604, "MINI_MY_HOMELAND_COOKING_BENCH_TOP", "Close", "view")
  self:initAllTabTypeInfo()
  self:InitTabData()
  self.model:Reset()
  self.view:Refresh()
  self:onHandleTypeChange(1)
  self:DoGuideTask()
end

function HomelandStoveCtrl:DoGuideTask()
  if not IsMyHomeMap() then
    return
  end
  if HomeLandGuideTaskCall("IsGuideTaskEnd") then
    return
  end
  self.curSelectItemId = nil
  self.isCurSelectTouch = nil
  self.curTaskId = nil
  self.curTaskItemId = nil
  self.curTaskCurType = nil
  local task = HomeLandGuideTaskCall("getCurTaskInfo")
  local taskid13 = 13
  HomeLandGuideTaskCall("HideLightEffect", taskid13)
  if self.model:GetByKey("curSelectType") ~= 1 then
    return
  end
  if task and task:getTaskId() == taskid13 and task:isInExecution() then
    self.curTaskId = taskid13
    self.curTaskCurType = 1
    self.curTaskItemId = 64007
  end
end

function HomelandStoveCtrl:Reset()
  UIEndDrag("MousePickItem")
end

function HomelandStoveCtrl:HandleEvent()
end

function HomelandStoveCtrl:OnHide()
  local blockPos = self.model:GetIncomingParam().blockPos
  HomelandCallModuleScript("HomelandNpcModule", "closeHearthFrame", blockPos.x, blockPos.y, blockPos.z)
end

function HomelandStoveCtrl:OnClick()
end

function HomelandStoveCtrl:HomelandStoveCloseBtn_OnClick(notClick)
  if not notClick then
    standReportEvent(604, "MINI_MY_HOMELAND_COOKING_BENCH_TOP", "Close", "click")
  end
  GetInst("UIManager"):Close("HomelandStove")
end

function HomelandStoveCtrl:initAllTabTypeInfo()
  local ret = {}
  local num = DefMgr:getHomeTabDefNum()
  for i = 1, num do
    local def = DefMgr:getHomeTabDefByIndex(i - 1)
    if def then
      local param = {}
      param.firstTab = def.FirstTab_ID
      param.firstTabIcon = def.FirstTab_Icon
      param.firstTabName = def.FirstTab_Name or 0
      param.secondTabType = def.SecondTabType or 0
      param.subTab = {}
      for j = 1, 5 do
        if 0 < def["SecondTab" .. j .. "_TypeID"] then
          table.insert(param.subTab, {
            id = def["SecondTab" .. j .. "_TypeID"],
            icon = def["SecondTab" .. j .. "_Icon"],
            nameid = def["SecondTab" .. j .. "_Name"] or 0
          })
        end
      end
      table.insert(ret, param)
    end
  end
  self.define.TabInfo = ret
end

function HomelandStoveCtrl:sortGoods(idx)
  local retCan = {}
  local retNot = {}
  local retLock = {}
  local newRet = {}
  for k, v in ipairs(self.define.CreateGoodsInfo[idx] or {}) do
    if v.UnlockType ~= 2 or v.lock == 0 then
      newRet[#newRet + 1] = v
    end
  end
  self.define.CreateGoodsInfo[idx] = newRet
  for k, v in ipairs(self.define.CreateGoodsInfo[idx] or {}) do
    local state = 0
    if self.view:IsItemUnLock(v) then
      for i = 1, self.define.maxMaterialType do
        local IDKey = "Material" .. i .. "_ID"
        local numKey = "Material" .. i .. "_NUM"
        if v[IDKey] and 0 < v[IDKey] and v[numKey] and 0 < v[numKey] then
          local nowNum = GetInst("HomeLandDataManager"):GetBackpackItemTotalNum(v[IDKey])
          if nowNum < v[numKey] then
            state = 1
            break
          end
        end
      end
    else
      state = 2
    end
    v.state = state
    if state == 0 then
      retCan[#retCan + 1] = v
    elseif state == 1 then
      retNot[#retNot + 1] = v
    elseif state == 2 then
      retLock[#retLock + 1] = v
    end
  end
  self.define.CreateGoodsInfo[idx] = {}
  for k, v in ipairs(retCan) do
    self.define.CreateGoodsInfo[idx][#self.define.CreateGoodsInfo[idx] + 1] = v
  end
  for k, v in ipairs(retNot) do
    self.define.CreateGoodsInfo[idx][#self.define.CreateGoodsInfo[idx] + 1] = v
  end
  for k, v in ipairs(retLock) do
    self.define.CreateGoodsInfo[idx][#self.define.CreateGoodsInfo[idx] + 1] = v
  end
  local num = #self.define.CreateGoodsInfo[idx]
  if 0 < num and num < self.define.minListNum then
    for i = num + 1, self.define.minListNum do
      self.define.CreateGoodsInfo[idx][#self.define.CreateGoodsInfo[idx] + 1] = {}
    end
  end
  for k, v in ipairs(self.define.CreateGoodsInfo) do
    for key, value in ipairs(v) do
      value.createNum = self:canCreate(v, key)
    end
  end
end

function HomelandStoveCtrl:GoodsType_OnClick()
  local typeIndex = this:GetClientID()
  print("HomelandStoveCtrl:GoodsType_OnClick() typeIndex = " .. typeIndex .. "   curSelectType = " .. self.model:GetByKey("curSelectType"))
  if typeIndex == self.model:GetByKey("curSelectType") then
    return
  end
  UIEndDrag("MousePickItem")
  self:onHandleTypeChange(typeIndex)
end

function HomelandStoveCtrl:onHandleTypeChange(idx)
  standReportEvent(604, "MINI_MY_HOMELAND_COOKING_BENCH_CONTAINER", self.define.reportData[idx].name, "click")
  self.view:resetGoodsList()
  self.model:SetByKey("batchNum", 1)
  self.view:updateBatchNum(1)
  self.model:SetByKey("curSelectType", idx)
  self.model:SetByKey("curSelectItemIdx", 1)
  self.view:updateTypeBtnState(idx)
  if self.model:isGetLockStatus(idx) then
    self:ShowGoodsList()
  else
    self:getGoodsUnlockData()
  end
  self:DoGuideTask()
end

function HomelandStoveCtrl:ShowGoodsList()
  local idx = self.model:GetByKey("curSelectType")
  standReportEvent(604, self.define.reportData[idx].key, "-", "view")
  standReportEvent(604, self.define.reportData[idx].key, "Menu", "view")
  local data = self.model:getSelectGoodsData()
  self.view:updateGoodsGrid(data)
  if data and next(data) then
    self:onHandleGridClick(1, true)
  else
    self:onHandleGridClick(0, true)
  end
end

function HomelandStoveCtrl:HomelandNormalGridButton_OnClick()
  local itemIdx = this:GetClientID()
  self:onHandleGridClick(itemIdx + 1)
end

function HomelandStoveCtrl:onHandleGridClick(id, ignoreSame)
  local oldItemIdx = self.model:GetByKey("curSelectIndex")
  local curShowData = self.model:getSelectGoodsData()
  local data = curShowData[id] or {}
  if data and data.createNum == -1 then
    return
  end
  if oldItemIdx == id and not ignoreSame then
    return
  elseif oldItemIdx ~= id then
    self.model:SetByKey("batchNum", 1)
    self.view:updateBatchNum(1)
  end
  if data then
    if 0 < id then
      local idx = self.model:GetByKey("curSelectType")
      standReportEvent(604, self.define.reportData[idx].key, "Make", "view")
      standReportEvent(604, self.define.reportData[idx].key, "Menu", "click", {
        standby1 = tostring(data.ItemID or "")
      })
    end
    self.model:SetByKey("curSelectIndex", id)
    self.view:showSelectGoods(data, id, oldItemIdx, self.model:GetByKey("batchNum"))
    self.view:UpdateOwnNum(data.ItemID)
  end
end

function HomelandStoveCtrl:HomelandStoveGrid_tableCellAtIndex(tableView, index)
  local showData = self.model:getSelectGoodsData() or {}
  local data = showData[index + 1]
  local itemIdx = self.model:GetByKey("curSelectIndex")
  local cell = self.view:UpdateGoodsGridCell_UI(index, itemIdx, data)
  if self:IsDoingGuidTask() then
    HomeLandGuideTaskCall("HideLightEffect", nil, cell:GetName())
    if not self.isCurSelectTouch and self.curTaskCurType == self.model:GetByKey("curSelectType") then
      HomeLandGuideTaskCall("AddSelectEffect", cell, data, self.curTaskId, self.curSelectItemId, self.curTaskItemId, 100, 100, true)
    end
  end
  return cell
end

function HomelandStoveCtrl:HomelandStoveGrid_numberOfCellsInTableView(tableView)
  return #(self.model:getSelectGoodsData() or {})
end

function HomelandStoveCtrl:HomelandStoveGrid_tableCellSizeForIndex(tableView, index)
  local colidx = math.mod(index, self.define.GoodsGridColumn)
  return colidx * 84, 5, 78, 78
end

function HomelandStoveCtrl:HomelandStoveGrid_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function HomelandStoveCtrl:HomelandNormalGridButtonTemplate_OnClick(btnObj)
  if btnObj then
    this = btnObj
  end
  local itemIdx = this:GetClientID()
  self:onHandleGridClick(itemIdx + 1)
  if self:IsDoingGuidTask() then
    if self.curTaskCurType ~= self.model:GetByKey("curSelectType") then
      return
    end
    local curShowData = self.model:getSelectGoodsData()
    local data = curShowData[itemIdx + 1] or {}
    HomeLandGuideTaskCall("HideLightEffect", nil, this:GetName())
    if not self.isCurSelectTouch then
      local function effectCreate()
        local parentName = "HomelandStoveContentCreateBtn"
        
        HomeLandGuideTaskCall("HideLightEffect", nil, parentName)
        local effect = HomeLandGuideTaskCall("CreateLighgtEffect", parentName, parentName, function()
          HomeLandGuideTaskCall("HideLightEffect", nil, parentName)
          local ctrl = GetInst("UIManager"):GetCtrl("HomelandStove")
          if ctrl then
            ctrl:OnCreateBtnClick()
          end
        end, 13)
        effect:SetSize(240, 80)
      end
      
      if data.ItemID == self.curTaskItemId then
        effectCreate()
      end
    end
    self.isCurSelectTouch = data.ItemID == self.curTaskItemId
    self.curSelectItemId = not self.isCurSelectTouch and data.ItemID or self.curTaskItemId
    if not self.isCurSelectTouch then
      HomeLandGuideTaskCall("AddSelectEffect", this, data, self.curTaskId, self.curSelectItemId, self.curTaskItemId, 100, 100, true)
    end
  end
end

function HomelandStoveCtrl:HomelandNormalGridButtonTemplate_OnMouseDown_PC()
  UIEndDrag("MousePickItem")
end

function HomelandStoveCtrl:HomelandNormalGridButtonTemplate_OnMouseDown()
end

function HomelandStoveCtrl:HomelandNormalGridButtonTemplate_OnMouseUp()
end

function HomelandStoveCtrl:HomelandNormalGridButtonTemplate_OnMouseDownUpdate()
end

function HomelandStoveCtrl:HomelandNormalGridButtonTemplate_OnMouseUp_PC()
end

function HomelandStoveCtrl:HomelandNormalGridButtonTemplate_OnMouseEnter_PC()
end

function HomelandStoveCtrl:HomelandNormalGridButtonTemplate_OnMouseLeave_PC()
end

function HomelandStoveCtrl:OnCreateBtnClick()
  local t = self.model:GetByKey("curSelectType")
  local data = self.model:getSelectGoodsData()
  local idx = self.model:GetByKey("curSelectIndex")
  local batchNum = self.model:GetByKey("batchNum")
  if batchNum <= self:canCreate(data, idx) then
    local data = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeProducerDef", data[idx].ItemID)
    if data == nil then
      return
    end
    local costNum = data.CostNum * batchNum
    local costType = data.CostType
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
        standReportEvent(604, self.define.reportData[t].key, "Make", "click", {
          standby1 = "0",
          standby2 = tostring(data.ProduceNUM * batchNum),
          standby3 = tostring(data.ItemID)
        })
        return
      end
    else
      isSatisfy = true
    end
    if isSatisfy then
      local items = self:getMaterialData(data, batchNum)
      local costitems_list = ""
      local removeItems = {}
      for k, v in pairs(items) do
        local ok, list = GetInst("HomeLandDataManager"):GetBackpackCostList(v.id, v.num)
        if 0 < #list then
          local backpackType = GetInst("HomeLandDataManager"):GetBackpackTypeInByItemId(v.id)
          for k, v in pairs(list or {}) do
            if backpackType == GetInst("HomeLandDataManager").define.backpackType.CreateType then
              table.insert(removeItems, {
                id = v.itemid,
                num = v.num,
                sid = v.sid
              })
            else
              table.insert(removeItems, {
                item_id = v.itemid,
                goods_num = v.num,
                goods_id = v.sid
              })
            end
            if costitems_list == "" then
              costitems_list = v.sid .. "," .. v.itemid .. "," .. v.num
            else
              costitems_list = costitems_list .. "," .. v.sid .. "," .. v.itemid .. "," .. v.num
            end
          end
        end
      end
      resetLogIdAndSceneId()
      local blockId = self.model:GetIncomingParam().blockId
      local level = self.define.hearthLevel[blockId] or 1
      GetInst("HomeLandService"):ReqProducerAsk(data.ItemID, costitems_list, removeItems, "stove", costType, costNum, batchNum, level)
    end
  else
    local data = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeProducerDef", data[idx].ItemID)
    if data == nil then
      return
    end
    ShowGameTipsWithoutFilter(GetS(41058))
    standReportEvent(604, self.define.reportData[t].key, "Make", "click", {
      standby1 = "0",
      standby2 = tostring(data.ProduceNUM * batchNum),
      standby3 = tostring(data.ItemID)
    })
  end
end

function HomelandStoveCtrl:canCreate(data, idx)
  local createNum = -1
  if data and idx and data[idx] then
    data = data[idx]
    for i = 1, self.define.maxMaterialType do
      local IDKey = "Material" .. i .. "_ID"
      local numKey = "Material" .. i .. "_NUM"
      if data[IDKey] and 0 < data[IDKey] and data[numKey] and 0 < data[numKey] then
        local nowNum = GetInst("HomeLandDataManager"):GetBackpackItemTotalNum(data[IDKey])
        local num = math.floor(nowNum / data[numKey])
        if createNum > num or createNum == -1 then
          createNum = num
        end
      end
    end
  end
  return createNum
end

function HomelandStoveCtrl:getMaterialData(data, batchNum)
  local ret = {}
  for i = 1, self.define.maxMaterialType do
    local IDKey = "Material" .. i .. "_ID"
    local numKey = "Material" .. i .. "_NUM"
    if data[IDKey] and 0 < data[IDKey] and data[numKey] and 0 < data[numKey] then
      ret[#ret + 1] = {
        id = data[IDKey],
        num = data[numKey] * batchNum
      }
    end
  end
  return ret
end

function HomelandStoveCtrl:OnNotifyProducerSucceed(data, userdata)
  local t_GetItems = {}
  for k, v in pairs(data.building_bag_items) do
    table.insert(t_GetItems, {
      id = v.id,
      num = v.num
    })
  end
  for k, v in pairs(data.playing_bag_items) do
    table.insert(t_GetItems, {
      id = v.item_id,
      num = v.goods_num
    })
  end
  local succ = "0"
  if 0 < #t_GetItems then
    succ = "1"
    for k, v in ipairs(t_GetItems) do
      local itemDef = ItemDefCsv:get(v.id)
      local homeItemDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemDef", v.id)
      if itemDef and homeItemDef and homeItemDef.Quality then
        local stringId = 0
        if homeItemDef.Quality == -1 or homeItemDef.Quality == 0 then
          stringId = 43303
        elseif homeItemDef.Quality == 1 then
          stringId = 43304
        elseif homeItemDef.Quality == 2 then
          stringId = 43305
        elseif homeItemDef.Quality == 3 then
          stringId = 43306
        end
        ShowGameTipsWithoutFilter(GetS(stringId, itemDef.Name, v.num or 0), 3)
      end
    end
  end
  local t = self.model:GetByKey("curSelectType")
  for k, v in ipairs(t_GetItems) do
    standReportEvent(604, self.define.reportData[t].key, "Make", "click", {
      standby1 = succ,
      standby2 = tostring(v.num),
      standby3 = tostring(v.id)
    })
  end
  self:UpdateManorCoin()
  self:getInfo(GetInst("HomeLandConfig").define.interfaceIdCfg.Stove)
  for i = 1, #self.define.CreateTypeInfo do
    self:sortGoods(i)
  end
  local data = self.model:getSelectGoodsData()
  local idx = self.model:GetByKey("curSelectIndex")
  if data and data[idx] then
    self.view:updateGoodsGrid(data)
    self:onHandleGridClick(idx, true)
  end
end

function HomelandStoveCtrl:getGoodsUnlockData()
  local data = self.model:getSelectGoodsData()
  local idx = self.define.CreateTypeInfo and self.define.CreateTypeInfo[self.model:GetByKey("curSelectType")]
  if 0 < #data and idx then
    GetInst("HomeLandService"):ReqProducerInfo(idx.id, "stove")
  else
    self:sortGoods(idx)
    self:ShowGoodsList()
  end
end

function HomelandStoveCtrl:OnNotifyUnlockDataComplete(data, userdata)
  if not data or not userdata.subType then
    return
  end
  local idx = -1
  for k, v in ipairs(self.define.CreateTypeInfo) do
    if v.id == userdata.subType then
      idx = k
      break
    end
  end
  if 0 < idx then
    self.model:setGetLockStatus(idx)
    for m, n in ipairs(self.define.CreateGoodsInfo[idx] or {}) do
      if n.UnlockType == 2 then
        local isFind = false
        for x, y in ipairs(data[userdata.subType] or {}) do
          if n.ItemID == y then
            isFind = true
            break
          end
        end
        if isFind then
          n.lock = 0
        else
          n.lock = 1
        end
      else
        n.lock = 0
      end
    end
    self:sortGoods(idx)
    self:ShowGoodsList()
  end
end

function HomelandStoveCtrl:HomelandStoveMaterial_OnMouseDown()
  local data = self.model:getSelectGoodsData()
  local idx = self.model:GetByKey("curSelectIndex")
  if data and data[idx] then
    local id = this:GetClientID()
    local producerDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeProducerDef", data[idx].ItemID)
    local materialID = producerDef["Material" .. id .. "_ID"]
    SetMTipsInfo(-1, this:GetName(), true, materialID)
  end
end

function HomelandStoveCtrl:HomelandStoveMaterial_OnMouseUp()
  local data = self.model:getSelectGoodsData()
  if data then
    HideMTipsInfo()
  end
end

function HomelandStoveCtrl:HomelandStoveMaterial_OnMouseEnter_PC()
  local data = self.model:getSelectGoodsData()
  local idx = self.model:GetByKey("curSelectIndex")
  if data and data[idx] then
    local id = this:GetClientID()
    local producerDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeProducerDef", data[idx].ItemID)
    local materialID = producerDef["Material" .. id .. "_ID"]
    SetMTipsInfo(-1, this:GetName(), true, materialID)
  end
end

function HomelandStoveCtrl:HomelandStoveMaterial_OnMouseLeave_PC()
  local data = self.model:getSelectGoodsData()
  if data then
    HideMTipsInfo()
  end
end

function HomelandStoveCtrl:HomelandStoveMaterial_OnClick_PC()
end

function HomelandStoveCtrl:Register()
  self:AddGameEvent()
end

function HomelandStoveCtrl:AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.MiniCoinChange, function(context)
    NewEventBridgeOldEvent(GameEventType.MiniCoinChange, context)
    arg1 = GameEventType.MiniCoinChange
    self:HandleEvent()
  end)
end

function HomelandStoveCtrl:HandleEvent()
  local eventData = GameEventQue:getCurEvent()
  local eventName = arg1
  if eventName == "GIE_MINICOIN_CHANGE" then
    self.view:ShowMiniCoinAnim()
    self.view:SetMiniCoinText(AccountManager:getAccountData():getMiniCoin())
  end
end

function HomelandStoveCtrl:UpdateManorCoin()
  self.view:ShowManorCoinAnim()
  self.view:SetManorCoinText(GetInst("HomeLandDataManager"):GetMasterHomeCoin())
end

function HomelandStoveCtrl:OnSubNumClick()
  local nowNum = self.model:GetByKey("batchNum")
  if 1 < nowNum then
    nowNum = nowNum - 1
    self.model:SetByKey("batchNum", nowNum)
    self.view:updateBatchNum(nowNum)
    local oldItemIdx = self.model:GetByKey("curSelectIndex")
    self:onHandleGridClick(oldItemIdx, true)
  end
end

function HomelandStoveCtrl:OnAddNumClick()
  local nowNum = self.model:GetByKey("batchNum")
  nowNum = nowNum + 1
  self.model:SetByKey("batchNum", nowNum)
  self.view:updateBatchNum(nowNum)
  local oldItemIdx = self.model:GetByKey("curSelectIndex")
  self:onHandleGridClick(oldItemIdx, true)
end

function HomelandStoveCtrl:Edit_OnFocusLost()
  local nowNum = self.view:UpdateEdit()
  self.model:SetByKey("batchNum", nowNum)
  local oldItemIdx = self.model:GetByKey("curSelectIndex")
  self:onHandleGridClick(oldItemIdx, true)
end

function HomelandStoveCtrl:OnMaxBtnClick()
  local curShowData = self.model:getSelectGoodsData()
  local id = self.model:GetByKey("curSelectIndex")
  local data = curShowData[id] or {}
  if data then
    local maxNum = data.createNum
    if not maxNum or maxNum < 1 then
      maxNum = 1
    end
    self.model:SetByKey("batchNum", maxNum)
    self.view:updateBatchNum(maxNum)
    self:onHandleGridClick(id, true)
  end
end

function HomelandStoveCtrl:OwnNumLayer_OnClick()
  local oldItemIdx = self.model:GetByKey("curSelectIndex")
  local curShowData = self.model:getSelectGoodsData()
  local data = curShowData[oldItemIdx] or {}
  if data then
    local itemDef = ItemDefCsv:get(data.ItemID)
    local ownNum = GetInst("HomeLandDataManager"):GetBackpackItemTotalNum(data.ItemID)
    if itemDef then
      ShowGameTipsWithoutFilter(GetS(41574, itemDef.Name, ownNum))
    end
  end
end

function HomelandStoveCtrl:getMaterialTypeStr(itemID)
  if type(itemID) == "number" and 0 < itemID then
    local homeItemDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemDef", itemID)
    if homeItemDef then
      local materialType = homeItemDef.ItemType or 0
      for _, v in ipairs(self.define.TabInfo) do
        for _, value in ipairs(v.subTab or {}) do
          if value.id and value.id == materialType then
            return GetS(value.nameid or 0) or ""
          end
        end
      end
    end
  end
  return ""
end

function HomelandStoveCtrl:MiniCoinBtnClicked()
  local shoptabDta = GetInst("ShopDataManager"):getTabData()
  ShopJumpTabView(shoptabDta.recharge)
end

function HomelandStoveCtrl:IsDoingGuidTask()
  if HomeLandGuideTaskCall("IsDoingGuidTask", 13) then
    return true
  end
  return false
end
