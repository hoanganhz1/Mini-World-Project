local GoldenFruitDetailCtrl = Class("GoldenFruitDetailCtrl", ClassList.UIBaseCtrl)

function GoldenFruitDetailCtrl:Create(param)
  return ClassList.GoldenFruitDetailCtrl.new(param)
end

function GoldenFruitDetailCtrl:Init(param)
  self.define.OPENTYPE = {}
  self.define.OPENTYPE.TEN = 10
  self.define.OPENTYPE.ONE = 1
  self.define.previewFrame = {}
  self.define.previewFrame.maxGridNum = 50
  self.define.previewFrame.column = 4
  self.define.previewFrame.gridW = 150
  self.define.previewFrame.gridH = 200
  self.define.previewFrame.offsetY = 20
  self.define.effectDuration = 1.5
  self.define.effectdef = {
    [GOLDENFRUIT_ENUM.PRIZE_RANK.HIGH] = {
      path = "particles/jin.ent",
      posX = 0,
      posY = 100,
      posZ = 150,
      w = 600,
      h = 360
    },
    [GOLDENFRUIT_ENUM.PRIZE_RANK.MIDDLE] = {
      path = "particles/zi.ent",
      posX = 0,
      posY = 100,
      posZ = 150,
      w = 600,
      h = 360
    },
    [GOLDENFRUIT_ENUM.PRIZE_RANK.NORMAL] = {
      path = "particles/lan.ent",
      posX = 0,
      posY = 100,
      posZ = 150,
      w = 600,
      h = 360
    }
  }
  self.define.OpenEffectDef = {
    path = "particles/ui_fruit_activity.ent",
    posX = 0,
    posY = 100,
    posZ = 150,
    w = 600,
    h = 360
  }
  self.define.OpenEffectDef_Real = {
    path = "particles/ui_fruit_activity%d.ent",
    posX = 0,
    posY = 100,
    posZ = 150,
    w = 600,
    h = 360
  }
  self.define.previewFrameEffectdef = {
    [GOLDENFRUIT_ENUM.PRIZE_RANK.HIGH] = {
      path = "ui/mobile/effect/plant_item_lv33.png"
    },
    [GOLDENFRUIT_ENUM.PRIZE_RANK.MIDDLE] = {
      path = "ui/mobile/effect/plant_item_lv22.png"
    },
    [GOLDENFRUIT_ENUM.PRIZE_RANK.NORMAL] = {
      path = "ui/mobile/effect/plant_item_lv11.png"
    }
  }
  self.define.prizeframeEffectdef = {
    [GOLDENFRUIT_ENUM.PRIZE_RANK.HIGH] = {
      path = "ui/mobile/effect/plant_item_lv33.png"
    },
    [GOLDENFRUIT_ENUM.PRIZE_RANK.MIDDLE] = {
      path = "ui/mobile/effect/plant_item_lv22.png"
    },
    [GOLDENFRUIT_ENUM.PRIZE_RANK.NORMAL] = {
      path = "ui/mobile/effect/plant_item_lv11.png"
    }
  }
  self.data = {}
  self.data.goldenfruitConfig = {}
  self.data.openType = self.define.OPENTYPE.one
  self.data.prizeList = {}
  self.data.isStepBtnClicked = false
  self.data.EffectData = {}
  self.data.timer_gid = 0
  self.data.gid_waitClickOpenFruit = 0
  self.data.gid_wiatEffectEnd = 0
  self.data.curModelViewAngle = 0
  self.enableEscapeClose = true
end

function GoldenFruitDetailCtrl:Start()
  getglobal("GoldenFruitEffectFrame"):setUpdateTime(0.05)
  self.model:OrganizePrizeData()
  local goldenfruitConfig = self.model:GetGoldenFruitConfig()
  local endTime = goldenfruitConfig.endTime
  local needShowProbability, probabilityList = self.model:GetProbabilityInfo()
  self.data.goldenfruitConfig = goldenfruitConfig
  self.view:UpdateDetailFrame(goldenfruitConfig, needShowProbability)
  if goldenfruitConfig and goldenfruitConfig.IconId > 0 then
    self.define.OpenEffectDef_Real.path = string.format(self.define.OpenEffectDef_Real.path, goldenfruitConfig.IconId)
    if not gFunc_isStdioDirExist(self.define.OpenEffectDef_Real.path) then
      print("GoldenFruitDetailCtrl:\231\137\185\230\149\136\230\150\135\228\187\182\228\184\141\229\173\152\229\156\168:", self.define.OpenEffectDef_Real.path)
      self.define.OpenEffectDef_Real.path = self.define.OpenEffectDef.path
    end
  else
    self.define.OpenEffectDef_Real.path = self.define.OpenEffectDef.path
  end
  
  local function func()
    self.view:UpdateCountDown(endTime)
  end
  
  self.data.timer_gid = 0
  self.data.timer_gid = threadpool:timer(800000, 1, func, nil)
end

function GoldenFruitDetailCtrl:Refresh()
  local config = self.data.goldenfruitConfig
  self.view:ShowModeView(config.highestItemType, config.highestItemDefID, config.highestItemHorseLevel)
end

function GoldenFruitDetailCtrl:Reset()
  local config = self.data.goldenfruitConfig
  self.view:DetachModelView(config.highestItemType, config.highestItemDefID, config.highestItemHorseLevel)
end

function GoldenFruitDetailCtrl:CloseBtnClicked()
  ShowLoadLoopFrame(false)
  self.view:CloseProbabilityFrame()
  GetInst("UIManager"):Close(self.define.uiName)
end

function GoldenFruitDetailCtrl:OpenPreviewFrame()
  local previewPrizeList = self.model:GetPreviewPrizeList()
  local probabilityParam = {}
  self.view:OpenPreviewFrame(previewPrizeList)
end

function GoldenFruitDetailCtrl:ClosePreviewFrame()
  self.view:ClosePreviewFrame()
end

function GoldenFruitDetailCtrl:ProbabilityOnClick()
  local needShowProbability, probabilityList = self.model:GetProbabilityInfo()
  self.view:OpenProbabilityFrame(probabilityList)
end

function GoldenFruitDetailCtrl:OpenFruitBtnOnClick(openType)
  local openType = openType or this:GetClientID()
  self:CloseBtnClicked()
  if not self:CheckCanOpenFruit(openType) then
    return
  end
  self:OpenFruitRequire(openType)
end

function GoldenFruitDetailCtrl:OpenFruitRequire(openType)
  local isTest = false
  self.data.openType = openType
  self.data.prizeList = {}
  
  local function callback(ret)
    print("OpenFruitBtnOnClick:callback:")
    print(ret)
    ShowLoadLoopFrame(false)
    if ret and ret.ret == 0 then
      local textPrizeList = {}
      self.data.EffectData = {}
      self.data.EffectData = {}
      if openType == self.define.OPENTYPE.ONE then
        local taskMgr = GetInst("UserTaskTriggerManager")
        taskMgr:TriggerUserTask(UserTaskReportType.UserTaskReportType_LotteryMountOnce, nil, 1)
      elseif openType == self.define.OPENTYPE.TEN then
        local taskMgr = GetInst("UserTaskTriggerManager")
        taskMgr:TriggerUserTask(UserTaskReportType.UserTaskReportType_LotteryMountTen, nil, 1)
      end
      if isTest then
      else
        local function funcOrginaseData(httpData)
          local node = {}
          
          node.itemId = httpData.itemid
          node.itemNum = httpData.num
          node.probability = httpData.probability
          node.rank = httpData.level
          return node
        end
        
        local _rank = 0
        local _itemId = 0
        local rewards = ret.rewards
        for i = 1, #rewards do
          local httpData = rewards[i]
          local node = funcOrginaseData(httpData)
          table.insert(textPrizeList, node)
          if _rank < httpData.level then
            _rank = httpData.level
            _itemId = httpData.itemid
          end
        end
        GoldenFruitDetailInterface:SortPriseList(textPrizeList)
        if textPrizeList[1] then
          self.data.EffectData.itemId = textPrizeList[1].itemId
          self.data.EffectData.rank = textPrizeList[1].rank
        end
      end
      GoldenFruitDetailInterface:InsertMyPrizeInfo("lobby", textPrizeList[1])
      GoldenFruitDetailInterface:InsertMyPrizeInfo("home", textPrizeList[1])
      print("OpenFruitBtnOnClick:")
      print("**********************************")
      print(textPrizeList)
      print(self.data.EffectData)
      self.data.prizeList = textPrizeList
      self:OpenEffectFrame()
    end
  end
  
  print("OpenFruitBtnOnClick:")
  local nickname = getglobal("HomeChestFrameRoleInfoName"):GetText()
  local _nickname = gFunc_urlEscape(nickname)
  print("nickname = ", nickname)
  print("_nickname = ", _nickname)
  local url_ = g_http_root_map .. "/miniw/php_cmd?act=home_use_fruit" .. "&name=" .. _nickname
  if openType == self.define.OPENTYPE.ONE then
    url_ = url_ .. "&pay_type=pay_one" .. "&" .. http_getS1()
  elseif openType == self.define.OPENTYPE.TEN then
    url_ = url_ .. "&pay_type=pay_ten" .. "&" .. http_getS1()
  end
  local nFruitsID = GoldenFruitDetailInterface:GetCurEnabledFruitsID()
  if 0 < nFruitsID then
    url_ = url_ .. "&id=fruits" .. nFruitsID
  end
  print("url_ = ", url_)
  ShowLoadLoopFrame(true, "file:goldenfruitCtrl -- func:OpenFruitRequire")
  if isTest then
    callback({ret = 0})
  else
    ns_http.func.rpc(url_, callback, nil, nil, true)
  end
end

function GoldenFruitDetailCtrl:CheckCanOpenFruit(openType)
  print("GoldenFruitDetailCtrl:CheckCanOpenFruit: openType = ", openType)
  local coinNum = AccountManager:getAccountData():getMiniCoin()
  local goldenfruitConfig = self.model:GetGoldenFruitConfig()
  local needNum = 0
  if openType == self.define.OPENTYPE.ONE then
    needNum = goldenfruitConfig.price
  elseif openType == self.define.OPENTYPE.TEN then
    needNum = goldenfruitConfig.price10
  end
  if coinNum < needNum then
    ShowGameTips(GetS(456), 3)
    local lackNum = needNum - coinNum
    local cost, buyNum = GetPayRealCost(lackNum)
    local text = GetS(453, cost, buyNum)
    StoreMsgBox(6, text, GetS(456), -3, lackNum, needNum, nil, NotEnoughMiniCoinCharge, cost)
    return false
  end
  if AccountManager.is_iteminfo_full and AccountManager:is_iteminfo_full() then
    StashIsFullTips_Homechest()
    return false
  end
  return true
end

function GoldenFruitDetailCtrl:OpenEffectFrame()
  local effectdata = self.data.EffectData
  self.view:OpenEffectFrame()
  self.view:PlayRankEffect(effectdata)
  self.data.gid_waitClickOpenFruit = gen_gid()
  threadpool:wait(self.data.gid_waitClickOpenFruit, 5)
  self.data.gid_waitClickOpenFruit = 0
  if self.data.isStepBtnClicked then
    self.data.isStepBtnClicked = false
  else
    self:PlayEffect()
  end
  self:OpenPrizeFrame()
end

function GoldenFruitDetailCtrl:EffectFrameIconOnClick()
  threadpool:notify(self.data.gid_waitClickOpenFruit)
end

function GoldenFruitDetailCtrl:PlayEffect()
  self.view:PlayEffect()
  self.data.gid_wiatEffectEnd = gen_gid()
  threadpool:wait(self.data.gid_wiatEffectEnd, self.define.effectDuration)
  self.data.gid_wiatEffectEnd = 0
end

function GoldenFruitDetailCtrl:StepBtnOnClick()
  if self.data.gid_wiatEffectEnd > 0 then
    threadpool:notify(self.data.gid_wiatEffectEnd)
  elseif 0 < self.data.gid_waitClickOpenFruit then
    self.data.isStepBtnClicked = true
    threadpool:notify(self.data.gid_waitClickOpenFruit)
  end
end

function GoldenFruitDetailCtrl:EffectFrameUpdate()
  self.view:EffectFrameUpdate()
end

function GoldenFruitDetailCtrl:OpenPrizeFrame()
  local prizeList = self.data.prizeList
  local param = {}
  param.openType = self.data.openType
  param.price = self.model:GetPrice()
  self.view:OpenPrizeFrame(param, prizeList)
end

function GoldenFruitDetailCtrl:PrizeFrameOkBtnOnClick()
  self.view:ClosePrizeFrame()
  self.view:CloseEffectFrame()
  self.view:PlayFruitAction()
  GoldenFruitDetailInterface:ResetTimer_Home()
  GoldenFruitDetailInterface:PlayNextPrizeInfo_Home()
  GameEventQue:postMiniCoinChange()
end

function GoldenFruitDetailCtrl:PrizeFrameAgainBtnOnClick()
  self.view:ClosePrizeFrame()
  if not self:CheckCanOpenFruit(self.data.openType) then
    self.view:CloseEffectFrame()
    return
  end
  self:OpenFruitRequire(self.data.openType)
end

function GoldenFruitDetailCtrl:ModelRotateBtn_OnClick()
end

function GoldenFruitDetailCtrl:ModelRotateBtn_OnMouseDown()
  self.data.curModelViewAngle = getglobal("GoldenFruitDetailModelView"):getRotateAngle()
end

function GoldenFruitDetailCtrl:ModelRotateBtn_OnMouseMove()
  local angle = arg1 - arg3
  if 360 < angle then
    angle = angle - 360
  end
  if angle < -360 then
    angle = angle + 360
  end
  angle = angle + self.data.curModelViewAngle
  getglobal("GoldenFruitDetailModelView"):setRotateAngle(angle)
end

function GoldenFruitDetailCtrl:ModelRotateBtn_OnClick()
  local def_id = self.data.goldenfruitConfig.highestItemDefID
  local nType = self.data.goldenfruitConfig.highestItemType
  self:CloseBtnClicked()
  local shoptabDta = GetInst("ShopDataManager"):getTabData()
  if nType == 2 then
    ShopJumpTabView(shoptabDta.skinLib, 4)
    GetInst("UIManager"):Open("ShopSkinDisplay", {skinId = def_id, tabType = 2})
  elseif nType == 3 then
    ShopJumpTabView(shoptabDta.mounts, 4)
    GetInst("UIManager"):GetCtrl("ShopMounts"):SelectRide(def_id, nil, true)
  end
end

function GoldenFruitPrizeFrame_ItemTempClick()
  local MItemTipsFrame = getglobal("MItemTipsFrame")
  if MItemTipsFrame:IsShown() then
    MItemTipsFrame:Hide()
  else
    local itemId = this:GetClientUserData(0)
    if 0 < itemId then
      SetMTipsInfo(-1, this:GetName(), false, itemId)
    end
  end
end

function GoldenFruitPrizeFrame_OnMouseEnter_PCShow()
  local itemId = this:GetClientUserData(0)
  if 0 < itemId then
    SetMTipsInfo(-1, this:GetName(), true, itemId)
  end
end

function GoldenFruitPrizeFrame_OnMouseLeave_PCShow()
  local MItemTipsFrame = getglobal("MItemTipsFrame")
  if MItemTipsFrame:IsShown() then
    MItemTipsFrame:Hide()
  end
end
