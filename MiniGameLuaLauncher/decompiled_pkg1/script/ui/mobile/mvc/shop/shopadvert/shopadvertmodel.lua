local ShopAdvertModel = Class("ShopAdvertModel", ClassList.UIBaseModel)

function ShopAdvertModel:Create(param)
  return ClassList.ShopAdvertModel.new(param)
end

function ShopAdvertModel:Init()
  self.data.AdInfo = {
    adPosition = 26,
    playAdNum = 0,
    playAdMaxNum = 0,
    playAdRemainingNum = 0,
    canPlayAd = false,
    newAdPos = {
      {pos = 26, trigger_priority = 999999999},
      {pos = 16, trigger_priority = 999999999},
      {pos = 14, trigger_priority = 999999999}
    }
  }
  self.data.partViewData = {
    selectTabIndex = 1,
    partTypes = {
      {
        index = 1,
        partType = 1,
        bHide = false,
        nameID = 30104,
        icon = "icon_dress.png"
      },
      {
        index = 2,
        partType = 2,
        bHide = false,
        nameID = 30105,
        icon = "icon_custom.png"
      },
      {
        index = 3,
        partType = 3,
        bHide = false,
        nameID = 30106,
        icon = "icon_pet.png"
      },
      {
        index = 4,
        partType = 4,
        bHide = false,
        nameID = 30107,
        icon = "icon_role.png"
      },
      {
        index = 5,
        partType = 5,
        bHide = false,
        nameID = 30108,
        icon = "icon_prop.png"
      }
    },
    offsetX = -15,
    offsetY = 12,
    tabHeight = 68,
    ListViewParam = {
      width = 608,
      height = 600,
      cellCountOfRow = 3,
      startOffsetX = 5,
      offsetX = 147,
      offsetY = 10,
      cellWidth = 132,
      cellHeight = 180
    }
  }
  self.data.isFilterPartData = false
  self.data.partData = {
    skin = {},
    custom = {},
    mount = {},
    role = {},
    props = {}
  }
  self.data.actorViewParam = {
    cameraWidthFov = 30,
    cameraLookAt = {
      0,
      220,
      -1200,
      0,
      128,
      0
    },
    actorPosition = {
      0,
      25,
      -320
    },
    actorScale = 1.2,
    actorPosition2 = {
      0,
      -10,
      -320
    },
    actorScale2 = 1.6,
    actorId = 6000,
    actorAnimType = 3,
    actorBodyType = 3,
    actorDefaultSkin = {
      {partId = 2, partType = 1},
      {partId = 3, partType = 4},
      {partId = 4, partType = 6}
    },
    randomAnimId1 = 100163,
    randomAnimId2 = 100130,
    actorRotateAngle = -25,
    actorAnimId = 100100,
    actorCompareAngle = 360,
    actorOffsetPosX = 70,
    actorOffsetPosY = 350,
    partAnims = {
      100401,
      nil,
      nil,
      100402,
      100403,
      100404,
      nil,
      100405,
      nil
    }
  }
  self.data.actorRotateParam = {
    isDrag = false,
    isRotate = false,
    x = 0,
    y = 0,
    posX = 0,
    posY = 0,
    isVertical = false,
    firstClick = true,
    initModelViewAngle = nil
  }
  self.data.tagSelectInfos = {
    buyIndex = -1,
    skin = nil,
    custom = {},
    mount = nil,
    role = nil,
    props = nil
  }
  self.data.curTabType = self.define.tabType.default
  self.data.tabOpenList = {}
  self:InitTaskAwardInfo()
  self:InitWefareWeightInfo()
end

function ShopAdvertModel:InitWefareWeightInfo()
  GetInst("ShopConfig"):InitNewMiniDianWelfareShopConfig()
  self.wefareWeight = 0
  local cfg = GetInst("ShopConfig"):GetNewMiniDianLotteryConfig()
  if not cfg then
    print("error:InitTaskAwardInfo cfg is nil!")
    return
  end
  if not cfg.welfare_weight then
    print("error:InitTaskAwardInfo cfg.welfare_weight is nil!")
    return
  end
  self.wefareWeight = cfg.welfare_weight
end

function ShopAdvertModel:InitTaskAwardInfo()
  GetInst("ShopConfig"):InitNewMiniDianTaskAwardConfig()
  self.taskAwardData = {}
  self.taskAwardDb = {}
  self.taskProgressInfo = {}
  local cfg = GetInst("ShopConfig"):GetNewMiniDianLotteryConfig()
  if not cfg then
    print("error:InitTaskAwardInfo cfg is nil!")
    return
  end
  if not cfg.taskCfg then
    print("error:InitTaskAwardInfo cfg.taskCfg is nil!")
    return
  end
  if cfg.taskCfg.awardDef then
    self.taskAwardDb = cfg.taskCfg.awardDef
  end
  self.taskAwardData = {
    start_time = cfg.taskCfg.start_time,
    end_time = cfg.taskCfg.end_time,
    costType = cfg.taskCfg.opentype,
    taskAwardList = cfg.taskCfg.taskAwardList
  }
  if cfg.taskCfg.taskAwardList then
    for k, v in pairs(cfg.taskCfg.taskAwardList) do
      if not self.taskProgressInfo[k] then
        self.taskProgressInfo[k] = {}
      end
      self.taskProgressInfo[k] = {
        awardid = v.awardid,
        curNum = 0,
        needNum = v.needNum,
        state = self.define.taskState.UNFINISH,
        index = v.index
      }
    end
  end
end

function ShopAdvertModel:GetTaskAwardNeedCostType()
  if not self.taskAwardData then
    return
  end
  return self.taskAwardData.costType
end

function ShopAdvertModel:GetTaskAwardProgressData(taskIdx)
  return self.taskProgressInfo[taskIdx]
end

function ShopAdvertModel:GetTaskAwardIDByTaskIdx(taskIdx)
  if not self.taskProgressInfo[taskIdx] then
    return
  end
  return self.taskProgressInfo[taskIdx].awardid
end

function ShopAdvertModel:GetTaskAwardItemIDByTaskIdx(taskIdx)
  if not self.taskProgressInfo[taskIdx] then
    return
  end
  local itemId = self:GetTaskAwardItemID(self.taskProgressInfo[taskIdx].awardid)
  return itemId
end

function ShopAdvertModel:UpdateTaskAwardProgress(data)
  if data and data.num and data.num > 0 then
    for index, info in pairs(self.taskProgressInfo) do
      local curNum = data.num
      if curNum > info.needNum then
        curNum = info.needNum
      end
      self:SetTaskAwardCurNum(index, curNum)
    end
  end
  for index, state in pairs(data.award) do
    self:SetTaskAwardState(index, state)
  end
end

function ShopAdvertModel:HasAwardGet(data)
  for _, info in pairs(self.taskProgressInfo) do
    if info.state == self.define.taskState.UNGET then
      return true
    end
  end
end

function ShopAdvertModel:SetTaskAwardState(taskIdx, state)
  if not self.taskProgressInfo[taskIdx] then
    return
  end
  self.taskProgressInfo[taskIdx].state = state
end

function ShopAdvertModel:SetTaskAwardCurNum(taskIdx, num)
  if not self.taskProgressInfo[taskIdx] then
    return
  end
  self.taskProgressInfo[taskIdx].curNum = num
end

function ShopAdvertModel:GetTaskAwardCurNum(taskIdx)
  return self.taskProgressInfo[taskIdx] and self.taskProgressInfo[taskIdx].curNum or 0
end

function ShopAdvertModel:GetTaskAwardLeftRefreshTime()
  if not self.taskAwardData.end_time then
    return 0
  end
  local time = self.taskAwardData.end_time - getServerNow()
  if time < 0 then
    time = 0
  end
  return time
end

function ShopAdvertModel:GetTaskAwardDataByID(awardid)
  return self.taskAwardDb[awardid]
end

function ShopAdvertModel:GetTaskAwardItemID(awardid)
  local awardDef = self.taskAwardDb[awardid]
  if not awardDef then
    return 0
  end
  return awardDef.itemId
end

function ShopAdvertModel:ResetTabs()
  self.data.partViewData.selectTabIndex = self.wefareWeight ~= 0 and self.wefareWeight or -1
  if #self.data.partData.skin >= 1 then
    self.data.partViewData.partTypes[1].bHide = false
    if self.data.partViewData.selectTabIndex == -1 then
      self.data.partViewData.selectTabIndex = 1
    end
  else
    self.data.partViewData.partTypes[1].bHide = true
  end
  if 1 <= #self.data.partData.custom then
    self.data.partViewData.partTypes[2].bHide = false
    if self.data.partViewData.selectTabIndex == -1 then
      self.data.partViewData.selectTabIndex = 2
    end
  else
    self.data.partViewData.partTypes[2].bHide = true
  end
  if 1 <= #self.data.partData.mount then
    self.data.partViewData.partTypes[3].bHide = false
    if self.data.partViewData.selectTabIndex == -1 then
      self.data.partViewData.selectTabIndex = 3
    end
  else
    self.data.partViewData.partTypes[3].bHide = true
  end
  if 1 <= #self.data.partData.role then
    self.data.partViewData.partTypes[4].bHide = false
    if self.data.partViewData.selectTabIndex == -1 then
      self.data.partViewData.selectTabIndex = 4
    end
  else
    self.data.partViewData.partTypes[4].bHide = true
  end
  if 1 <= #self.data.partData.props then
    self.data.partViewData.partTypes[5].bHide = false
    if self.data.partViewData.selectTabIndex == -1 then
      self.data.partViewData.selectTabIndex = 5
    end
  else
    self.data.partViewData.partTypes[5].bHide = true
  end
end

function ShopAdvertModel:GetMiniPoint()
  local miniPoint = AccountManager:getAccountData():getADPoint()
  if miniPoint and 0 < miniPoint then
    return miniPoint
  end
  return 0
end

function ShopAdvertModel:GetAdInfo()
  local mainId = self.data.AdInfo.adPosition
  if IsAdUseNewLogic(mainId) then
    self.data.AdInfo.newAdPos = {}
    local adPosList = ad_data_new.PriorityAdConfig
    if adPosList[mainId] and adPosList[mainId].adList then
      self.data.AdInfo.newAdPos = ad_data_new.getSortAD(adPosList[mainId].adList)
    end
    self.data.AdInfo.playAdNum = 0
    self.data.AdInfo.playAdMaxNum = 0
    self.data.AdInfo.playAdRemainingNum = 0
    for i = 1, #self.data.AdInfo.newAdPos do
      local t = self.data.AdInfo.newAdPos[i]
      if GetInst("AdService"):GetAdTypeByAdId(t.pos) then
        local ad_info = ad_data_new.GetAdInfoByPosId(t.pos)
        if ad_info and ad_info.finish and ad_info.finish.count and ad_info.num_total then
          print("ShopAdvertModel:GetAdInfo ad_info:", ad_info)
          self.data.AdInfo.playAdNum = self.data.AdInfo.playAdNum + ad_info.finish.count
          self.data.AdInfo.playAdMaxNum = self.data.AdInfo.playAdMaxNum + ad_info.num_total
          self.data.AdInfo.playAdRemainingNum = self.data.AdInfo.playAdMaxNum - self.data.AdInfo.playAdNum
        else
          print("ShopAdvertModel:GetAdInfo ad_info error", t.pos)
        end
      end
    end
  else
    self.data.AdInfo.newAdPos = t_ad_data.getSortAD(self.data.AdInfo.newAdPos)
    self.data.AdInfo.playAdNum = 0
    self.data.AdInfo.playAdMaxNum = 0
    self.data.AdInfo.playAdRemainingNum = 0
    for i = 1, #self.data.AdInfo.newAdPos do
      local t = self.data.AdInfo.newAdPos[i]
      local ad_info
      if AccountManager.ad_position_info2 then
        print("kgq ad_position_info2")
        ad_info = AccountManager:ad_position_info2(t.pos)
      else
        print("kgq ad_position_info")
        ad_info = AccountManager:ad_position_info(t.pos)
      end
      if ad_info and ad_info.finish and ad_info.finish.count and ad_info.num_total then
        print("kgq InitAdInfo ad_info:", ad_info)
        self.data.AdInfo.playAdNum = self.data.AdInfo.playAdNum + ad_info.finish.count
        self.data.AdInfo.playAdMaxNum = self.data.AdInfo.playAdMaxNum + ad_info.num_total
        self.data.AdInfo.playAdRemainingNum = self.data.AdInfo.playAdMaxNum - self.data.AdInfo.playAdNum
      else
        print("kgq InitAdInfo ad_info error", t.pos)
      end
    end
  end
  if self.data.AdInfo.playAdNum > self.data.AdInfo.playAdMaxNum then
    self.data.AdInfo.playAdNum = self.data.AdInfo.playAdMaxNum
  end
  if 0 > self.data.AdInfo.playAdRemainingNum then
    self.data.AdInfo.playAdRemainingNum = 0
  end
  print("ShopAdvertModel:GetAdInfo ad_info", self.data.AdInfo)
  return self.data.AdInfo
end

function ShopAdvertModel:SetPlayAdNum(num, maxNum)
  if maxNum <= num then
    maxNum = num
  end
  self.data.AdInfo.playAdNum = num
  self.data.AdInfo.playAdMaxNum = maxNum
  self.data.AdInfo.playAdRemainingNum = self.data.AdInfo.playAdMaxNum - self.data.AdInfo.playAdNum
end

function ShopAdvertModel:GetActorViewParam()
  return self.data.actorViewParam
end

function ShopAdvertModel:GetPartViewData()
  return self.data.partViewData
end

function ShopAdvertModel:GetListViewParam()
  return self.data.partViewData.ListViewParam
end

function ShopAdvertModel:SetSelectTabIndex(index)
  self.data.partViewData.selectTabIndex = index
end

function ShopAdvertModel:GetAnims(type)
  return self.data.actorViewParam.partAnims[type]
end

function ShopAdvertModel:GetSelectTabIndex()
  return self.data.partViewData.selectTabIndex
end

function ShopAdvertModel:GetTabCellNumber(index)
  local num = 0
  if index == 1 then
    num = #self.data.partData.skin
  elseif index == 2 then
    num = #self.data.partData.custom
  elseif index == 3 then
    num = #self.data.partData.mount
  elseif index == 4 then
    num = #self.data.partData.role
  elseif index == 5 then
    num = #self.data.partData.props
  end
  if self:GetFreeGift() then
    num = num + 1
  end
  return num
end

function ShopAdvertModel:GetPartIndex(index)
  if self:GetFreeGift() then
    if index == 1 then
      return self:GetFreeGift()
    else
      index = index - 1
    end
  end
  local tabIndex = self.data.partViewData.selectTabIndex
  if tabIndex == 1 and index <= #self.data.partData.skin then
    return self.data.partData.skin[index]
  elseif tabIndex == 2 and index <= #self.data.partData.custom then
    return self.data.partData.custom[index]
  elseif tabIndex == 3 and index <= #self.data.partData.mount then
    return self.data.partData.mount[index]
  elseif tabIndex == 4 and index <= #self.data.partData.role then
    return self.data.partData.role[index]
  elseif tabIndex == 5 and index <= #self.data.partData.props then
    return self.data.partData.props[index]
  end
  return
end

function ShopAdvertModel:SetActorRotateParamByKey(key, value)
  self.data.actorRotateParam[key] = value
end

function ShopAdvertModel:GetActorRotateParamByKey(key)
  return self.data.actorRotateParam[key]
end

function ShopAdvertModel:GetActorRotateParam()
  return self.data.actorRotateParam
end

function ShopAdvertModel:InsertPart(index, item)
  if index == 1 or index == 6 then
    table.insert(self.data.partData.skin, item)
    if index == 1 then
      self:SkinSort()
    end
  elseif index == 2 then
    table.insert(self.data.partData.custom, item)
    self:AvatarSort()
  elseif index == 3 then
    table.insert(self.data.partData.mount, item)
  elseif index == 4 then
    table.insert(self.data.partData.role, item)
  elseif index == 5 then
    table.insert(self.data.partData.props, item)
  end
end

function ShopAdvertModel:SkinSort()
  local notOwnedSkin = {}
  local ownedSkin = {}
  for _, value in ipairs(self.data.partData.skin) do
    local skinTime = AccountManager:getAccountData():getSkinTime(value.Skin)
    if skinTime == 0 then
      table.insert(notOwnedSkin, value)
    else
      table.insert(ownedSkin, value)
    end
  end
  self.data.partData.skin = {}
  for key, value in ipairs(notOwnedSkin) do
    table.insert(self.data.partData.skin, key, value)
  end
  local index = #notOwnedSkin + 1
  for _, value in ipairs(ownedSkin) do
    table.insert(self.data.partData.skin, index, value)
    index = index + 1
  end
end

function ShopAdvertModel:AvatarSort()
  local notOwnedAvatar = {}
  local ownedAvatar = {}
  for _, value in ipairs(self.data.partData.custom) do
    local partDef = GetInst("ShopDataManager"):GetSkinPartDefById(value.Avatar)
    if partDef then
      if partDef.ownedTime ~= -1 then
        table.insert(notOwnedAvatar, value)
      else
        table.insert(ownedAvatar, value)
      end
    end
  end
  self.data.partData.custom = {}
  for key, value in ipairs(notOwnedAvatar) do
    table.insert(self.data.partData.custom, key, value)
  end
  local index = #notOwnedAvatar + 1
  for _, value in ipairs(ownedAvatar) do
    table.insert(self.data.partData.custom, index, value)
    index = index + 1
  end
end

function ShopAdvertModel:ClearListPart()
  self.data.partData.skin = {}
  self.data.partData.custom = {}
  self.data.partData.mount = {}
  self.data.partData.role = {}
  self.data.partData.props = {}
end

function ShopAdvertModel:GetTabSelect(tabIndex)
  if tabIndex == 1 then
    return self.data.tagSelectInfos.skin
  elseif tabIndex == 3 then
    return self.data.tagSelectInfos.mount
  elseif tabIndex == 4 then
    return self.data.tagSelectInfos.role
  elseif tabIndex == 5 then
    return self.data.tagSelectInfos.props
  end
end

function ShopAdvertModel:SetTabSelect(tabIndex, info)
  if tabIndex == 1 then
    self.data.tagSelectInfos.skin = info
  elseif tabIndex == 3 then
    self.data.tagSelectInfos.mount = info
  elseif tabIndex == 4 then
    self.data.tagSelectInfos.role = info
  elseif tabIndex == 5 then
    self.data.tagSelectInfos.props = info
  end
end

function ShopAdvertModel:ReSetTabSelect()
  self.data.tagSelectInfos = {
    buyIndex = -1,
    skin = nil,
    custom = {},
    mount = nil,
    role = nil,
    props = nil
  }
end

function ShopAdvertModel:GetTryOnSkinParts()
  return self.data.tagSelectInfos.custom
end

function ShopAdvertModel:SetTryOnSkinPart(isTryOn, partType, partId, tag)
  local shieldPartIndexs = {}
  if isTryOn and partType then
    local aShildPartIndex = self:GetShieldPartIndex(partType)
    if aShildPartIndex then
      table.insert(shieldPartIndexs, aShildPartIndex)
    end
    self.data.tagSelectInfos.custom[partType] = nil
    local partDef = GetInst("ShopDataManager"):GetSkinPartDefById(partId)
    if partDef then
      for k, v in pairs(self.data.tagSelectInfos.custom) do
        if v.partDef then
          local shieldTypes = loadstring("return " .. v.partDef.ShieldID)()
          if shieldTypes and 0 < #shieldTypes then
            for c = 1, #shieldTypes do
              local aShieldType = shieldTypes[c]
              if aShieldType == partDef.Part then
                local aShildPartIndex = self:GetShieldPartIndex(v.Part)
                if aShildPartIndex then
                  table.insert(shieldPartIndexs, aShildPartIndex)
                end
                self.data.tagSelectInfos.custom[k] = nil
              end
            end
          end
        end
      end
      local shieldPartTypes = loadstring("return " .. partDef.ShieldID)()
      if shieldPartTypes and 0 < #shieldPartTypes then
        for i = 1, #shieldPartTypes do
          local aShieldPartType = shieldPartTypes[i]
          local aShildPartIndex = self:GetShieldPartIndex(aShieldPartType)
          if aShildPartIndex then
            table.insert(shieldPartIndexs, aShildPartIndex)
          end
          self.data.tagSelectInfos.custom[aShieldPartType] = nil
        end
      end
      self.data.tagSelectInfos.custom[partType] = {partDef = partDef, tag = tag}
    end
  elseif partType and partId then
    self.data.tagSelectInfos.custom[partType] = nil
  else
    self.data.tagSelectInfos.custom = {}
  end
  return shieldPartIndexs
end

function ShopAdvertModel:GetShieldPartIndex(shieldPartType)
  if self.data.tagSelectInfos.custom[shieldPartType] then
    local shieldPartId = self.data.tagSelectInfos.custom[shieldPartType].partDef.ModelID
    if shieldPartId then
      local skinPartDatas = self.data.partData.custom
      for i = 1, #skinPartDatas do
        local partInfo = skinPartDatas[i]
        local aDef = GetInst("ShopDataManager"):GetSkinPartDefById(partInfo.Avatar)
        if aDef and aDef.Part == shieldPartType and aDef.ModelID == shieldPartId then
          return i
        end
      end
    end
  end
  return nil
end

function ShopAdvertModel:SetBuyIndex(index)
  local number
  if self.data.partViewData.selectTabIndex == 1 then
    number = #self.data.partData.skin
  elseif self.data.partViewData.selectTabIndex == 2 then
    number = #self.data.partData.custom
  elseif self.data.partViewData.selectTabIndex == 3 then
    number = #self.data.partData.mount
  elseif self.data.partViewData.selectTabIndex == 4 then
    number = #self.data.partData.role
  elseif self.data.partViewData.selectTabIndex == 5 then
    number = #self.data.partData.props
  end
  if index <= number then
    self.data.tagSelectInfos.buyIndex = index
  end
end

function ShopAdvertModel:GetBuyIndex()
  local number
  if self.data.partViewData.selectTabIndex == 1 then
    number = #self.data.partData.skin
  elseif self.data.partViewData.selectTabIndex == 2 then
    number = #self.data.partData.custom
  elseif self.data.partViewData.selectTabIndex == 3 then
    number = #self.data.partData.mount
  elseif self.data.partViewData.selectTabIndex == 4 then
    number = #self.data.partData.role
  elseif self.data.partViewData.selectTabIndex == 5 then
    number = #self.data.partData.props
  end
  if number >= self.data.tagSelectInfos.buyIndex then
    return self.data.tagSelectInfos.buyIndex
  end
  return -1
end

function ShopAdvertModel:GetBuyPartInfo()
  local buyIndex = self:GetBuyIndex()
  if buyIndex == -1 then
    return nil
  end
  if self.data.partViewData.selectTabIndex == 1 then
    return self.data.partData.skin[buyIndex]
  elseif self.data.partViewData.selectTabIndex == 2 then
    return self.data.partData.custom[buyIndex]
  elseif self.data.partViewData.selectTabIndex == 3 then
    return self.data.partData.mount[buyIndex]
  elseif self.data.partViewData.selectTabIndex == 4 then
    return self.data.partData.role[buyIndex]
  elseif self.data.partViewData.selectTabIndex == 5 then
    return self.data.partData.props[buyIndex]
  end
  return nil
end

function ShopAdvertModel:GetFreeGift()
  local config = _G.ns_ma.advert_freegift
  self.data.freeGift = config
  if config then
    local task_id = config.id
    if ns_ma.reward_list[task_id] then
      if ns_ma.reward_list[task_id].hide and ns_ma.reward_list[task_id].hide == 4 then
        return nil
      end
      if ns_ma.reward_list[task_id].stat == 2 then
        return nil
      end
    end
  end
  return self.data.freeGift
end

function ShopAdvertModel:GetCurTabType()
  return self.data.curTabType
end

function ShopAdvertModel:SetCurTabType(tabType)
  self.data.curTabType = tabType
end

function ShopAdvertModel:AddTabToOpenList(tabType)
  self.data.tabOpenList[tabType] = true
end

function ShopAdvertModel:DeleteTabFromOpenList(tabType)
  self.data.tabOpenList[tabType] = nil
end

function ShopAdvertModel:GetTabOpenList()
  return self.data.tabOpenList
end

function ShopAdvertModel:ClearTabOpenList()
  self.data.tabOpenList = {}
end

function ShopAdvertModel:SortTabIndex()
  local advertCfg = GetInst("ShopConfig"):GetCfgByKey("advertCfg")
  local tabDisWeight = advertCfg.Display_weight
  if not tabDisWeight then
    return
  end
  local dis_weights = {}
  for k, v in pairs(tabDisWeight) do
    local index = #dis_weights + 1
    dis_weights[index] = {key = k, weight = v}
  end
  table.sort(dis_weights, function(a, b)
    return a.weight > b.weight
  end)
  for index = 1, #dis_weights do
    local weight_info = dis_weights[index]
    self.define.tabType[weight_info.key] = index
  end
  for k, tabInfo in pairs(self.define.tabs) do
    for index = 1, #dis_weights do
      local weight_info = dis_weights[index]
      if tabInfo.weightID == weight_info.key then
        tabInfo.index = index
        break
      end
    end
  end
end

function ShopAdvertModel:SetTaskAwardData()
end

function ShopAdvertModel:GetTaskAwardData()
end
