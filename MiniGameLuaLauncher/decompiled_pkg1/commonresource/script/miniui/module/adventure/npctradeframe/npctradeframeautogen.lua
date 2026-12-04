local NpcTradeFrameAutoGen = Class("NpcTradeFrameAutoGen", ClassList.MiniUICommonNodeClass)
local NpcTradeFrameCtrl, NpcTradeFrameModel, NpcTradeFrameView = GetInst("MiniUIManager"):GetMVC("NpcTradeFrameAutoGen")
local t_NpcInfo = {
  [3010] = {descid = 118, iconid = 21},
  [3011] = {descid = 119, iconid = 20},
  [3012] = {descid = 120, iconid = 22},
  [3013] = {descid = 3511, iconid = 23},
  [3014] = {descid = 3512, iconid = 24},
  [3015] = {descid = 3582, iconid = 25},
  [3016] = {descid = 3829, iconid = 26},
  [3017] = {descid = 960, iconid = 27},
  [3018] = {descid = 264, iconid = 28},
  [3019] = {descid = 86004, iconid = 28},
  [3210] = {descid = 86022, iconid = 28},
  [3211] = {descid = 86023, iconid = 28},
  [3222] = {descid = 86030, iconid = 28},
  [3223] = {descid = 86029, iconid = 28},
  [3229] = {descid = 86028, iconid = 28}
}

function NpcTradeFrameAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("NpcTradeFrameAutoGen", {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl:RegisterUIEvents()
    self.ctrl:Start()
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
  self.ctrl.curSelect = 1
  self.ctrl.npcId = OpenedContainerMob:getDef().ID
  self.ctrl:SetHeadIcon(self.ctrl.view.widgets.NpcHead, self.ctrl.npcId)
  self.ctrl.view.widgets.NpcText:setText(GetS(t_NpcInfo[self.ctrl.npcId].descid))
  self.ctrl:FreshAllGoods()
  self.ctrl:FreshSelect(self.ctrl.view.widgets.GoodsL)
  self.ctrl:FreshNeedAndGet()
  self.ctrl:FreshCost()
  self.firstInit = 0
  
  local function _Update()
    self.ctrl:FreshAll()
  end
  
  self.ctrl.m_timer = GetInst("MiniUIScheduler"):regPrivate(self.root, _Update, 0.2, -1, nil, false)
end

function NpcTradeFrameAutoGen:onShow()
  self.ctrl:Refresh()
end

function NpcTradeFrameAutoGen:onHide()
  self:_Unreg()
  self.ctrl:Reset()
end

function NpcTradeFrameAutoGen:onRemove()
  self:_Unreg()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function NpcTradeFrameAutoGen:_Unreg()
  GetInst("MiniUIScheduler"):unreg(self.ctrl.m_timer)
  self.ctrl.m_timer = nil
end

function NpcTradeFrameCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.CloseBTN, UIEventType_Click, function(obj, context)
    GetInst("MiniUIManager"):CloseUI("NpcTradeFrameAutoGen")
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.RefreshBTN, UIEventType_Click, function(obj, context)
    self:NpcTradeFrameRefreshBtn_OnClick()
    self:FreshCost()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.BuyBTN, UIEventType_Click, function(obj, context)
    self:NpcTradeFrame_Exchange()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.GoodsL, UIEventType_Click, function(obj, context)
    self.curSelect = 1
    self:FreshSelect(self.view.widgets.GoodsL)
    self:FreshNeedAndGet()
    self:FreshCost()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.GoodsM, UIEventType_Click, function(obj, context)
    self.curSelect = 2
    self:FreshSelect(self.view.widgets.GoodsM)
    self:FreshNeedAndGet()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.GoodsR, UIEventType_Click, function(obj, context)
    self.curSelect = 3
    self:FreshSelect(self.view.widgets.GoodsR)
    self:FreshNeedAndGet()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.GoodsR, UIEventType_RollOver, function(obj, context)
    self:RollOverTips(obj, context, 3)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.GoodsR, UIEventType_RollOut, function(obj, context)
    self:RollOutTips(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.GoodsM, UIEventType_RollOver, function(obj, context)
    self:RollOverTips(obj, context, 2)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.GoodsM, UIEventType_RollOut, function(obj, context)
    self:RollOutTips(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.GoodsL, UIEventType_RollOver, function(obj, context)
    self:RollOverTips(obj, context, 1)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.GoodsL, UIEventType_RollOut, function(obj, context)
    self:RollOutTips(obj, context)
  end)
end

function NpcTradeFrameCtrl:RollOverTips(obj, context, index)
  self.Time = GetInst("MiniUIScheduler"):regGloabel(function()
    if ClientBackpack == nil then
      return
    end
    local CurChooseIndex = index
    SetNPCGoodsCurChooseIndex(CurChooseIndex)
    local obtain_index = NPCTRADE_START_INDEX + 2 * CurChooseIndex - 1
    local payout_index = NPCTRADE_START_INDEX + 2 * (CurChooseIndex - 1)
    local tradeDef = DefMgr:getNpcTradeDef(ClientBackpack:getGridUserdata(obtain_index))
    if tradeDef == nil then
      return
    end
    local type = tradeDef.TradeType
    local grid_index = obtain_index
    if type == 0 then
      grid_index = payout_index
    end
    local payItemId = ClientBackpack:getGridItem(grid_index)
    if 0 < payout_index and payItemId ~= 14001 then
      local param = {
        id = payItemId,
        index = 0,
        isOutSideCall = false,
        mousePx = 0,
        mousePy = 0
      }
      if not GetClientInfo():isPC() then
        param.isOutSideCall = true
      end
      SetNewTips(param)
    end
  end, 0.5, 0)
end

function NpcTradeFrameCtrl:RollOutTips(obj, context)
  if not self.isAltKeyDown then
    HideMTipsInfo()
  end
  if GetInst("MiniUIManager"):IsShown("newItemTipsFrameAutoGen") and not GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame").altKeyDown then
    GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame"):onClose()
  end
  if self.Time then
    GetInst("MiniUIScheduler"):unreg(self.Time)
    self.Time = nil
  end
end

function NpcTradeFrameView:GetHandleNodes()
  self.widgets = {}
  self.widgets.CloseBTN = self.root:getChildByPath("gp_title.btn_close")
  self.widgets.RefreshBTN = self.root:getChild("btn_refresh")
  self.widgets.BuyBTN = self.root:getChild("btn_buy")
  self.widgets.NpcHead = self.root:getChild("icon_NpcHeda")
  self.widgets.NpcText = self.root:getChild("lbl_NpcText")
  self.widgets.GoodsL = self.root:getChild("gp_goodsL")
  self.widgets.GoodsM = self.root:getChild("gp_goodsM")
  self.widgets.GoodsR = self.root:getChild("gp_goodsR")
  self.widgets.GoodsNeed = self.root:getChild("gp_need")
  self.widgets.GoodsGet = self.root:getChild("gp_get")
  self.widgets.StartText = self.root:getChildByPath("btn_refresh.lbl_count")
end

function NpcTradeFrameCtrl:FreshAll()
  self:FreshAllGoods()
  if self.curSelect == 1 then
    self:FreshSelect(self.view.widgets.GoodsL)
  elseif self.curSelect == 2 then
    self:FreshSelect(self.view.widgets.GoodsM)
  else
    self:FreshSelect(self.view.widgets.GoodsR)
  end
  self:FreshNeedAndGet()
  self:FreshCost()
end

function NpcTradeFrameCtrl:FreshAllGoods()
  self:FreshGoods(self.view.widgets.GoodsL, 1)
  self:FreshGoods(self.view.widgets.GoodsM, 2)
  self:FreshGoods(self.view.widgets.GoodsR, 3)
end

function NpcTradeFrameCtrl:FreshGoods(obj, index)
  if ClientBackpack == nil then
    return
  end
  local i = index
  local obtain_index = NPCTRADE_START_INDEX + 2 * i - 1
  local Id = ClientBackpack:getGridUserdata(obtain_index)
  local tradeDef = DefMgr:getNpcTradeDef(ClientBackpack:getGridUserdata(obtain_index))
  if tradeDef == nil then
    return
  end
  local type = tradeDef.TradeType
  local dur = ClientBackpack:getGridDuration(obtain_index)
  local payout_index = NPCTRADE_START_INDEX + 2 * (i - 1)
  local grid_index = obtain_index
  if type == 0 then
    grid_index = payout_index
  end
  local itemId = ClientBackpack:getGridItem(grid_index)
  if 0 < itemId then
    local num = ClientBackpack:getGridNum(grid_index)
    if type == 0 then
      hightNum = ClientBackpack:getGridUserdata(grid_index)
      num = num + hightNum * 256
    end
    local icon = obj:getChild("icon")
    local numFont = obj:getChild("lbl_count")
    local lock = obj:getChild("icon_ban")
    local name = obj:getChild("lbl_name")
    self:SetIcon(obj, itemId)
    local def = ItemDefCsv:get(itemId)
    local nameText = ""
    if def ~= nil then
      if type == 0 then
        nameText = GetS(535) .. "\239\188\154" .. def.Name
      else
        nameText = def.Name
      end
    end
    if dur == 0 then
      icon:setGrayed(true)
      lock:setVisible(true)
      if type == 0 then
        nameText = def.Name .. GetS(536)
      else
        nameText = def.Name .. GetS(537)
      end
    else
      icon:setGrayed(false)
      lock:setVisible(false)
    end
    numFont:setVisible(true)
    numFont:setText(num)
    name:setText(nameText)
    if dur == 0 then
      name:setColor({
        r = 254,
        g = 85,
        b = 26
      })
    elseif type == 0 then
      name:setColor({
        r = 219,
        g = 129,
        b = 0
      })
    else
      name:setColor({
        r = 0,
        g = 168,
        b = 8
      })
    end
  end
end

function NpcTradeFrameCtrl:FreshSelect(obj)
  self.view.widgets.GoodsL:getController("isSelect"):setSelectedIndex(0)
  self.view.widgets.GoodsM:getController("isSelect"):setSelectedIndex(0)
  self.view.widgets.GoodsR:getController("isSelect"):setSelectedIndex(0)
  obj:getController("isSelect"):setSelectedIndex(1)
end

function NpcTradeFrameCtrl:FreshNeedAndGet()
  if ClientBackpack == nil then
    return
  end
  local i = self.curSelect
  local CurChooseIndex = self.curSelect
  SetNPCGoodsCurChooseIndex(CurChooseIndex)
  local payout_index = NPCTRADE_START_INDEX + 2 * (i - 1)
  local payItemId = ClientBackpack:getGridItem(payout_index)
  local extraInfo = {}
  local needGray = false
  if 0 < payItemId then
    local payIcon = self.view.widgets.GoodsNeed:getChild("icon")
    local payNum = self.view.widgets.GoodsNeed:getChild("lbl_count")
    payNum:setVisible(true)
    local name = self.view.widgets.GoodsNeed:getChild("lbl_name")
    local Lock = self.view.widgets.GoodsNeed:getChild("icon_ban")
    local def = ItemDefCsv:get(payItemId)
    name:setText(def.Name)
    self:SetIconObjIcon(payIcon, payItemId)
    Lock:setVisible(false)
    local hightNum = ClientBackpack:getGridUserdata(payout_index) * 256
    local needNum = ClientBackpack:getGridNum(payout_index) + hightNum
    local hasNum = GetItemNum2Id(payItemId)
    extraInfo.price = needNum
    local text = ""
    if needNum <= hasNum then
      text = "#c1afe1f" .. hasNum .. "#n/" .. needNum
    else
      text = "#cfe551a" .. hasNum .. "#n/" .. needNum
      needGray = true
    end
    text = GenerateUBBStr(text)
    payNum:setText(text)
  end
  local obtain_index = NPCTRADE_START_INDEX + 2 * i - 1
  local obtainItemId = ClientBackpack:getGridItem(obtain_index)
  local tradeDef = DefMgr:getNpcTradeDef(ClientBackpack:getGridUserdata(obtain_index))
  if tradeDef == nil then
    return
  end
  local type = tradeDef.TradeType
  if 0 < obtainItemId then
    local getIcon = self.view.widgets.GoodsGet:getChild("icon")
    local getNum = self.view.widgets.GoodsGet:getChild("lbl_count")
    getNum:setVisible(true)
    local name = self.view.widgets.GoodsGet:getChild("lbl_name")
    local Lock = self.view.widgets.GoodsGet:getChild("icon_ban")
    local def = ItemDefCsv:get(obtainItemId)
    name:setText(def.Name)
    self:SetIconObjIcon(getIcon, obtainItemId)
    Lock:setVisible(false)
    getNum:setText(ClientBackpack:getGridNum(obtain_index))
    if ClientBackpack:getGridDuration(obtain_index) == 0 or needGray and type ~= 1 then
      self.view.widgets.BuyBTN:getChild("icon_EditBookYellow"):setGrayed(true)
    else
      self.view.widgets.BuyBTN:getChild("icon_EditBookYellow"):setGrayed(false)
    end
  end
  local name = self.view.widgets.BuyBTN:getChild("title")
  if type == 0 then
    name:setText(GetS(538))
  elseif type == 1 then
    name:setText(GetS(3059))
  elseif type == 2 then
    name:setText(GetS(539))
  end
end

function NpcTradeFrameCtrl:FreshCost()
  if MainPlayerAttrib == nil then
    return
  end
  local lockNum = GetCurRackLockNum()
  local starNum = math.floor(MainPlayerAttrib:getExp() / EXP_STAR_RATIO)
  local cost = self.view.widgets.RefreshBTN:getChild("lbl_count")
  local needNum = 5 - lockNum
  if needNum < 1 then
    needNum = 1
  end
  cost:setText(needNum)
  if starNum >= needNum then
    cost:setColor({
      r = 26,
      g = 254,
      b = 31
    })
  else
    cost:setColor({
      r = 254,
      g = 85,
      b = 26
    })
  end
end

function NpcTradeFrameCtrl:SetIcon(obj, id)
  local icon = obj:getChild("icon")
  self:SetIconObjIcon(icon, id)
end

function NpcTradeFrameCtrl:SetIconObjIcon(icon, id)
  if icon then
    icon:setVisible(true)
  end
  local tex = MiniuiGetModelIconParams(id)
  if tex then
    icon:setTexture(tex)
  else
    tex = MiniuiGetItemIconTexture(id)
    if tex then
      icon:setTexture(tex)
    end
  end
end

function NpcTradeFrameCtrl:SetHeadIcon(obj, id)
  local icon = obj
  if icon then
    icon:setVisible(true)
  end
  icon:setIcon("ui/roleicons/" .. id .. ".png")
end

function NpcTradeFrameCtrl:SetIconAndText(obj, id, type)
  self:SetIcon(obj, id)
  local text = obj:getChild("lbl_name")
end

function NpcTradeFrameCtrl:NpcTradeFrameRefreshBtn_OnClick()
  if MainPlayerAttrib == nil or CurMainPlayer == nil then
    return
  end
  local lockNum = self:GetCurRackLockNum()
  local starNum = math.floor(MainPlayerAttrib:getExp() / EXP_STAR_RATIO)
  local needNum = 5 - lockNum
  if needNum < 1 then
    needNum = 1
  end
  if starNum >= needNum then
    CurMainPlayer:npcTrade(0, needNum)
    ShowGameTips(GetS(546), 3)
  else
    local lackNum = needNum - starNum
    local lackMiniNum = math.ceil(lackNum / MiniCoin_Star_Ratio)
    local text = GetS(466, lackNum, lackMiniNum)
    StoreMsgBox(5, text, GetS(469), -2, lackMiniNum, needNum)
    GetInst("UGCCommon"):DispatchStoreMsgBoxUI("\229\136\183\230\150\176\232\180\167\231\137\169\230\152\159\230\152\159\228\184\141\232\182\179")
    SetOpenStoreMsgBoxSrc(5002, "RefreshGoods")
  end
  self:FreshAll()
end

function NpcTradeFrameCtrl:GetCurRackLockNum()
  if ClientBackpack == nil then
    return
  end
  local lockNum = 0
  for i = 1, 6 do
    local obtain_index = NPCTRADE_START_INDEX + 2 * i - 1
    local itemId = ClientBackpack:getGridItem(obtain_index)
    local dur = ClientBackpack:getGridDuration(obtain_index)
    if 0 < itemId and dur <= 0 then
      lockNum = lockNum + 1
    end
  end
  return lockNum
end

function NpcTradeFrameCtrl:StatisticsNpcTrade(obtainItemId, payItemId, payNum)
  if ItemDefCsv == nil or OpenedContainerMob == nil or StatisticsTools == nil then
    return
  end
  local def = ItemDefCsv:get(obtainItemId)
  local payDef = ItemDefCsv:get(payItemId)
  if def == nil and payDef ~= nil then
    return
  end
  local npcId = OpenedContainerMob:getDef().ID
  local eventName
  if npcId == 3013 then
    eventName = "\229\156\163\232\175\158\229\149\134\228\186\186-" .. def.Name
  elseif npcId == 3014 then
    eventName = "\229\133\131\230\151\166\229\149\134\228\186\186-" .. def.Name
  elseif npcId == 3015 then
    eventName = "\230\152\165\232\138\130\229\149\134\228\186\186-" .. def.Name
  elseif npcId == 3016 then
    eventName = "\229\145\168\229\185\180\229\149\134\228\186\186-" .. def.Name
  elseif npcId == 3017 then
    eventName = "\229\133\173\228\184\128\229\149\134\228\186\186-" .. def.Name
  elseif npcId == 3018 then
    eventName = "\229\164\150\230\152\159\229\149\134\228\186\186-" .. def.Name
  else
    return
  end
  StatisticsTools:gameEvent(eventName, payDef.Name, payNum)
end

function NpcTradeFrameCtrl:NpcTradeIsGodModeShortcutHasSpace()
  if CurWorld == nil or ClientBackpack == nil then
    return
  end
  if CurWorld and CurWorld:isGodMode() then
    if ClientBackpack then
      local emptyNum = ClientBackpack:getShorCutEmptyGridNum()
      if 0 < emptyNum then
        return true
      end
    end
    return false
  end
  return true
end

function NpcTradeFrameCtrl:NpcTradeMiniCoinRefresh()
  if MainPlayerAttrib == nil or CurMainPlayer == nil then
    return
  end
  local lockNum = self:GetCurRackLockNum()
  local starNum = math.floor(MainPlayerAttrib:getExp() / EXP_STAR_RATIO)
  local needNum = 5 - lockNum
  if starNum < needNum then
    local needMini = math.ceil((needNum - starNum) / MiniCoin_Star_Ratio)
    local hasMini = AccountManager:getAccountData():getMiniCoin()
    if needMini <= hasMini then
      local function callback(success)
        if success then
          CurMainPlayer:npcTrade(0, needNum)
          
          ShowGameTips(GetS(546), 3)
          self:FreshAll()
        end
      end
      
      AccountManager:getAccountData():coinConvertStar(needMini, callback)
    else
      local lackNum = needNum - starNum
      local cost, buyNum = GetPayRealCost(needMini - hasMini)
      local text = GetS(453, cost, buyNum)
      StoreMsgBox(6, text, GetS(456), -1, lackNum, needMini, nil, NotEnoughMiniCoinCharge, cost)
    end
  else
    CurMainPlayer:npcTrade(0, needNum)
    ShowGameTips(GetS(546), 3)
  end
  self:FreshAll()
end

function NpcTradeFrameCtrl:NpcTradeFrame_Exchange()
  if CurWorld == nil or ClientBackpack == nil or OpenedContainerMob == nil or CurMainPlayer == nil then
    return
  end
  local CurChooseIndex = self.curSelect
  SetNPCGoodsCurChooseIndex(CurChooseIndex)
  if not self:NpcTradeIsGodModeShortcutHasSpace() then
    if CurWorld:isCreativeMode() then
      ShowGameTips(GetS(8045), 3)
    elseif CurWorld:isGameMakerMode() then
      ShowGameTips(GetS(6995), 3)
    end
    return
  end
  local grid_index = NPCTRADE_START_INDEX + 2 * CurChooseIndex - 1
  local payItemId = ClientBackpack:getGridItem(grid_index - 1)
  local obtainItemId = ClientBackpack:getGridItem(grid_index)
  if 0 < obtainItemId and 0 < payItemId then
    local hightNum = ClientBackpack:getGridUserdata(grid_index - 1) * 256
    local needNum = ClientBackpack:getGridNum(grid_index - 1) + hightNum
    local hasNum = GetItemNum2Id(payItemId)
    local tradeDef = DefMgr:getNpcTradeDef(ClientBackpack:getGridUserdata(grid_index))
    if tradeDef == nil then
      return
    end
    local type = tradeDef.TradeType
    local dur = ClientBackpack:getGridDuration(grid_index)
    if dur == 0 then
      if type == 0 then
        ShowGameTips(GetS(540), 3)
      else
        ShowGameTips(GetS(541), 3)
      end
    else
      local npcId = OpenedContainerMob:getDef().ID
      if OpenedContainerMob and CurWorld and type == 1 then
        if npcId == 3229 then
          FisherManNpcTradeUseReport(2, 0, "", 0)
        elseif npcId == 3223 then
          NpcTradeUseReport(2, 0, "", 0, "ISLAND_BUSINESSMAN")
        elseif npcId == 3222 then
          NpcTradeUseReport(2, 0, "", 0, "PIRATE_BUSINESSMAN")
        end
      end
      if needNum <= hasNum then
        CurMainPlayer:npcTrade(1, grid_index - 1)
        self:FreshCost()
        local text = ""
        if type == 0 then
          local def = ItemDefCsv:get(payItemId)
          text = GetS(3594, def.Name, needNum)
        else
          local def = ItemDefCsv:get(obtainItemId)
          local num = ClientBackpack:getGridNum(grid_index)
          if type == 1 then
            text = GetS(3595, def.Name, num)
          elseif type == 2 then
            text = GetS(3596, def.Name, num)
          end
        end
        if OpenedContainerMob and CurWorld then
          local npcId = OpenedContainerMob:getDef().ID
          userTaskReportedGlobal(-1, UserTaskReportType_DEAL, npcId, obtainItemId)
          if CurWorld:isRemoteMode() then
            if npcId == 3210 or npcId == 3211 then
              local content = {}
              content.special = false
              content.objId = OpenedContainerMob:getObjId()
              content.itemId = payItemId
              SandboxLuaMsg.sendToHost(SANDBOX_LUAMSG_NAME.Survive.DESERT_BUSSINESSMAN_DEAL, content)
            end
          elseif npcId == 3210 or npcId == 3211 then
            local mob = tolua.cast(OpenedContainerMob, "ActorDesertBusInessMan")
            if not mob then
              return
            end
            mob:setShouldPlayDealAnim(payItemId)
          end
          if type == 1 then
            if npcId == 3229 then
              FisherManNpcTradeUseReport(3, obtainItemId, "item", num)
            elseif npcId == 3223 then
              NpcTradeUseReport(3, obtainItemId, "item", num, "ISLAND_BUSINESSMAN")
            elseif npcId == 3222 then
              NpcTradeUseReport(3, obtainItemId, "item", num, "PIRATE_BUSINESSMAN")
            end
          end
        end
        ShowGameTips(text, 1)
        StatisticsNpcTrade(obtainItemId, payItemId, needNum)
      elseif type == 1 then
        local lackNum = math.ceil((needNum - hasNum) / MiniCoin_Star_Ratio)
        local text = GetS(466, needNum - hasNum, lackNum)
        StoreMsgBox(5, text, GetS(469), -2, lackNum, needNum)
        GetInst("UGCCommon"):DispatchStoreMsgBoxUI("\232\180\173\228\185\176\232\180\167\231\137\169\230\152\159\230\152\159\228\184\141\232\182\179")
        local npcId = OpenedContainerMob:getDef().ID
        if npcId == 3010 then
          local def = ItemDefCsv:get(obtainItemId)
          local str = obtainItemId
          SetOpenStoreMsgBoxSrc(5000, str)
        end
      else
        ShowGameTips(GetS(544), 3)
      end
    end
  end
  self:FreshAll()
end

function NpcTradeFrameCtrl:NpcTradeMiniCoinBuy()
  if CurWorld == nil or ClientBackpack == nil or OpenedContainerMob == nil or CurMainPlayer == nil then
    return
  end
  local CurChooseIndex = self.curSelect
  SetNPCGoodsCurChooseIndex(CurChooseIndex)
  local grid_index = NPCTRADE_START_INDEX + 2 * CurChooseIndex - 1
  local payItemId = ClientBackpack:getGridItem(grid_index - 1)
  local obtainItemId = ClientBackpack:getGridItem(grid_index)
  if 0 < obtainItemId and 0 < payItemId then
    local hightNum = ClientBackpack:getGridUserdata(grid_index - 1) * 256
    local needNum = ClientBackpack:getGridNum(grid_index - 1) + hightNum
    local hasNum = GetItemNum2Id(payItemId)
    local def = ItemDefCsv:get(obtainItemId)
    local num = ClientBackpack:getGridNum(grid_index)
    if needNum <= hasNum then
      CurMainPlayer:npcTrade(1, grid_index - 1)
      self:FreshCost()
      local text = GetS(545) .. def.Name .. "\195\151" .. num
      ShowGameTips(text, 1)
      self:StatisticsNpcTrade(obtainItemId, payItemId, needNum)
      if OpenedContainerMob and CurWorld then
        local npcId = OpenedContainerMob:getDef().ID
        userTaskReportedGlobal(-1, UserTaskReportType_DEAL, npcId, obtainItemId)
        if CurWorld:isRemoteMode() then
          if npcId == 3210 or npcId == 3211 then
            local content = {}
            content.special = false
            content.objId = OpenedContainerMob:getObjId()
            content.itemId = payItemId
            SandboxLuaMsg.sendToHost(SANDBOX_LUAMSG_NAME.Survive.DESERT_BUSSINESSMAN_DEAL, content)
          end
        elseif npcId == 3210 or npcId == 3211 then
          local mob = tolua.cast(OpenedContainerMob, "ActorDesertBusInessMan")
          if not mob then
            return
          end
          mob:setShouldPlayDealAnim(payItemId)
        end
        if npcId == 3229 then
          FisherManNpcTradeUseReport(3, obtainItemId, "item", num)
        elseif npcId == 3223 then
          NpcTradeUseReport(3, obtainItemId, "item", num, "ISLAND_BUSINESSMAN")
        elseif npcId == 3222 then
          NpcTradeUseReport(3, obtainItemId, "item", num, "PIRATE_BUSINESSMAN")
        end
      end
    else
      local lackNum = needNum - hasNum
      local needMini = math.ceil(lackNum / MiniCoin_Star_Ratio)
      local hasMini = AccountManager:getAccountData():getMiniCoin()
      if needMini <= hasMini then
        local function callback(success)
          if not success then
            return
          end
          CurMainPlayer:npcTrade(1, grid_index - 1)
          self:FreshCost()
          local text = GetS(545) .. def.Name .. "\195\151" .. num
          ShowGameTips(text, 1)
          self:StatisticsNpcTrade(obtainItemId, payItemId, needNum)
          if OpenedContainerMob and CurWorld then
            local npcId = OpenedContainerMob:getDef().ID
            userTaskReportedGlobal(-1, UserTaskReportType_DEAL, npcId, obtainItemId)
            if CurWorld:isRemoteMode() then
              if npcId == 3210 or npcId == 3211 then
                local content = {}
                content.special = false
                content.objId = OpenedContainerMob:getObjId()
                content.itemId = payItemId
                SandboxLuaMsg.sendToHost(SANDBOX_LUAMSG_NAME.Survive.DESERT_BUSSINESSMAN_DEAL, content)
              end
            elseif npcId == 3210 or npcId == 3211 then
              local mob = tolua.cast(OpenedContainerMob, "ActorDesertBusInessMan")
              if not mob then
                return
              end
              mob:setShouldPlayDealAnim(payItemId)
            end
            if npcId == 3229 then
              FisherManNpcTradeUseReport(3, obtainItemId, "item", num)
            elseif npcId == 3223 then
              NpcTradeUseReport(3, obtainItemId, "item", num, "ISLAND_BUSINESSMAN")
            elseif npcId == 3222 then
              NpcTradeUseReport(3, obtainItemId, "item", num, "PIRATE_BUSINESSMAN")
            end
          end
          self:FreshAll()
        end
        
        AccountManager:getAccountData():coinConvertStar(needMini, callback)
      else
        local lackMiniNum = needMini - hasMini
        local cost, buyNum = GetPayRealCost(lackMiniNum)
        local text = GetS(453, cost, buyNum)
        StoreMsgBox(6, text, GetS(456), -1, lackNum, needMini, nil, NotEnoughMiniCoinCharge, cost)
      end
    end
  end
  self:FreshAll()
end
