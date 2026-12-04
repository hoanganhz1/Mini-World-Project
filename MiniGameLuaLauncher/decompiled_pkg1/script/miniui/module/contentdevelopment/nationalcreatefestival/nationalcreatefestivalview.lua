local NationalCreateFestivalView = Class("NationalCreateFestivalView", ClassList.UIBaseView)

function NationalCreateFestivalView:Create(param)
  return ClassList.NationalCreateFestivalView.new(param)
end

function NationalCreateFestivalView:Init(param)
  self.super:Init(param)
  if self.root then
    self.root:makeFullScreen()
    self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  end
  self.exchangeNum = 0
end

function NationalCreateFestivalView:InitView()
  self.widgets.loader_bg:setURL("ui/mobile/texture0/bigtex/bg_festival_of_creation.png")
  self.widgets.loader_spBg:setURL("ui/mobile/texture0/bigtex/img_book_task.png")
  self:ChangeStage()
  self:TestChangeStage()
end

function NationalCreateFestivalView:ChangeStage()
  self.widgets.spreadPanel:setVisible(false)
  self.widgets.rulePanel:setVisible(false)
  self.widgets.gainAwardPanel:setVisible(false)
  local param = GetInst("NationalCreateFestivalMgr"):GetStageInfo()
  local stage = param.stage
  local showPic = param.pic
  self.widgets.partPanel1:setVisible(stage <= 3)
  self.widgets.spreadBtn:setVisible(stage <= 3)
  self.widgets.partPanel2:setVisible(3 < stage)
  self.widgets.resultPanel:setVisible(stage == 4)
  self.widgets.broadcastPanel:setVisible(stage == 5)
  self.widgets.timeCtrl:setSelectedIndex(stage - 1)
  if showPic and stage <= 3 then
    local time = os.time({
      year = 2022,
      month = 8,
      day = 15,
      hour = 0,
      min = 0,
      sec = 0
    })
    local now = getServerTime()
    if stage == 3 and time > now then
      local picList = GetInst("NationalCreateFestivalMgr").picList
      showPic = picList[2]
    end
    for i = 1, 2 do
      local url = showPic["pic_" .. i]
      if url then
        local btnChannel = self.widgets["btnChannel" .. i]
        local icon = btnChannel:getChild("icon")
        GetInst("NationalCreateFestivalService"):DownloadPng(icon, url)
      end
    end
  end
  self.define.CurUiStage = stage
end

function NationalCreateFestivalView:GetMyCtrl()
  local ctrl = GetInst("MiniUIManager"):GetCtrl("NationalCreateFestival")
  if ctrl and GetInst("MiniUIManager"):IsShown("NationalCreateFestival") then
    return ctrl
  end
  return
end

function NationalCreateFestivalView:showRulePanel(isShow)
  self.widgets.rulePanel:setVisible(isShow)
end

function NationalCreateFestivalView:showSpreadPanel(isShow)
  self.widgets.spreadPanel:setVisible(isShow)
  self.widgets.role:setVisible(not isShow)
end

function NationalCreateFestivalView:showGainAwardPanel(isShow)
  self.widgets.gainAwardPanel:setVisible(isShow)
end

function NationalCreateFestivalView:SetMyExchangeNum(num)
  self.exchangeNum = num
  self.widgets.txtPay:setText(num)
end

function NationalCreateFestivalView:UpdateTaskItem(objItem, itemData, idx)
  local configTask = self.define.config_task[idx]
  objItem:getController("c1"):setSelectedIndex(0)
  if configTask.taskId > 3 then
    objItem:getController("c1"):setSelectedIndex(1)
  end
  local title = objItem:getChild("title")
  title:setText(configTask.name)
  local txtGain = objItem:getChild("txtGain")
  txtGain:setText("x" .. configTask.bonus[1].num)
  local txtPro = objItem:getChild("txtPro")
  local showTxt = "(" .. itemData.progress .. "/" .. configTask.target .. ")"
  if configTask.event == 31 then
    showTxt = itemData.status == 0 and "(0/1)" or "(1/1)"
  end
  txtPro:setText(showTxt)
  local txtType = objItem:getChild("txtType")
  txtType:setText(configTask.daily and GetS(800544) or GetS(800543))
  local btnGain = objItem:getChild("btnGain")
  local stateCtrl = btnGain:getController("stateCtrl")
  stateCtrl:setSelectedIndex(itemData.status)
  btnGain:setTouchable(itemData.status ~= 2)
  if btnGain.keyClick then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btnGain, btnGain.keyClick)
    btnGain.keyClick = nil
  end
  if itemData.status ~= 2 then
    btnGain.keyClick = GetInst("MiniUIEventDispatcher"):addEventListener(btnGain, UIEventType_Click, function(obj, context)
      local ctrl = self:GetMyCtrl()
      if ctrl and ctrl.ClickBtnGain then
        ctrl:ClickBtnGain(itemData.status, idx)
      end
    end)
  else
    local exData = {
      standby1 = idx,
      standby2 = configTask.daily and 1 or 2
    }
    standReportEvent(9813, "MINI_COMPETION_TASK", "Done", "view", exData)
  end
end

function NationalCreateFestivalView:UpdateGoodItem(item, itemData, idx)
  if not (self.define.config_store and itemData) or not item then
    return
  end
  local config = self.define.config_store[idx]
  if not config then
    return
  end
  local label_name = item:getChild("label_name")
  local icon_loader = item:getChild("icon_loader")
  local btnIcon = item:getChild("btnIcon")
  local btnExchange = item:getChild("btnExchange")
  local stateCtrl = btnExchange:getController("stateCtrl")
  stateCtrl:setSelectedIndex(0)
  local itemDef = ItemDefCsv:get(config.id)
  label_name:setText(itemDef.Name)
  if config.id == 49017 or config.id == 49018 then
    label_name:setFontSize(16)
  end
  if config.id == 20244 then
    label_name:setText(GetS(800540))
  end
  icon_loader:setTexture(MiniuiGetItemIconTexture(config.id))
  btnExchange:setTitle(config.price)
  if btnExchange.keyClick then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btnExchange, btnExchange.keyClick)
    btnExchange.keyClick = nil
  end
  
  local function enableBtnBuy()
    if tolua.isnull(btnExchange) then
      return
    end
    if itemData.num <= 0 then
      stateCtrl:setSelectedIndex(1)
      return
    end
    stateCtrl:setSelectedIndex(0)
    btnExchange.keyClick = GetInst("MiniUIEventDispatcher"):addEventListener(btnExchange, UIEventType_Click, function(obj, context)
      local param = {}
      param.itemId = idx
      param.itemNum = 1
      if self.exchangeNum >= config.price then
        local ctrl = self:GetMyCtrl()
        if ctrl and ctrl.ClickBtnExchange then
          ctrl:ClickBtnExchange(param)
        end
      else
        ShowGameTips(GetS(800542))
      end
    end)
  end
  
  stateCtrl:setSelectedIndex(1)
  if itemDef.ShowType == 8 then
    local count = AccountManager:getAccountData():getBagSize()
    for i = 1, count do
      local accountItem = AccountManager:getAccountData():getAccountItem(i - 1)
      if accountItem.itemId == config.id then
        return
      end
    end
    if t_exhibition.playerinfo and t_exhibition.playerinfo.head_frames then
      if not t_exhibition.playerinfo.head_frames[config.id] then
        enableBtnBuy()
      end
    else
      t_exhibition.init(AccountManager:getUin())
      t_exhibition:GetPlayerProfileByUin(AccountManager:getUin(), function(ret)
        if ret and ret.ret then
          local profile = ret.profile
          if profile and (not profile.head_frames or not profile.head_frames[config.id]) then
            enableBtnBuy()
          end
        end
      end)
    end
    return
  elseif itemDef.ShowType == 3 and itemDef.ShowQuality ~= 5 and ItemUseSkinDefTools:isAvatarItem(itemDef.ID) and ItemUseSkinDefTools:checkAvatarOwned(itemDef.ID, true) then
    return
  end
  enableBtnBuy()
end

function NationalCreateFestivalView:SetGainAwardPanelData(rewardId, rewardNum, isExchange)
  if isExchange then
    local itemId = rewardId
    local tex = MiniuiGetItemIconTexture(itemId)
    if tex then
      self.widgets.loader_reward:setTexture(tex)
    end
    local itemDef = ItemDefCsv:get(itemId)
    if itemDef then
      self.widgets.title_name:setText(itemDef.Name)
    end
    self.widgets.icon_money:setVisible(false)
  end
  self.widgets.title_no:setText("x" .. rewardNum)
end

function NationalCreateFestivalView:TestChangeStage()
  local t = 27
  for i = 1, 5 do
    local btn = self.widgets.timePanel:getChild("n" .. t + i)
    if btn then
      btn:setVisible(false)
    end
  end
end
