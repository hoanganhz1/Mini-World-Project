local skin_try_onCtrl = Class("skin_try_onCtrl", ClassList.UIBaseCtrl)
local skinImgConfig = {
  {},
  {},
  {}
}

local function _DebugNewNoviceTask(...)
  if GetClientInfo():isPC() then
    print("MNW\230\150\176\230\137\139\228\187\187\229\138\161V2", ...)
  elseif GetClientInfo():isAndroid() then
    g_ASLog("MNW\230\150\176\230\137\139\228\187\187\229\138\161V2", ...)
  end
end

function skin_try_onCtrl:Create(param)
  return ClassList.skin_try_onCtrl.new(param)
end

function skin_try_onCtrl:Init(param)
  self.super:Init(param)
end

function skin_try_onCtrl:Start()
  self.super:Start()
  self.view:Start()
end

function skin_try_onCtrl:Refresh()
  self.super:Refresh()
  local skins = GetInst("UserTaskDataManager").data.NewNoviceTaskData.try_suit_award
  local skin_urls = GetInst("UserTaskDataManager").data.NewNoviceTaskData.try_suit_award_url
  self.view.widgets.board_welfare:setURL("ui/mobile/texture0/bigtex/board_welfare.png")
  self.view.widgets.n19:setNumItems(#skins)
  self:loadAwardImgs(skin_urls)
  self.selectIndex = nil
  for i = 1, 3 do
    local obj = self.view.widgets.n19:getChildAt(i - 1)
    obj:getChild("n1"):setVisible(false)
  end
  standReportEvent("9906", "LIMITEDSKIN", "-", "view")
  self.view.root:SetFrameStrata(FS_HIGH)
  self.view.root:SetFrameLevel(6100)
end

function skin_try_onCtrl:Reset()
  self.super:Reset()
  if GetInst("ActivityAddFriendsManager") then
    GetInst("ActivityAddFriendsManager"):OnResume()
  end
  if GetInst("BoatFestivalManager") then
    GetInst("BoatFestivalManager"):OnResume()
  end
end

function skin_try_onCtrl:FGUIHandleEvent(eventName)
end

function skin_try_onCtrl:N2N54Click(isClick)
  threadpool:work(function()
    local kv = getkv("skin_try_on") or 0
    if kv == 0 then
      if getglobal("MiniLobbyFrameTopNewNoviceTaskBtnTips"):IsShown() then
        MiniLobbyNewNoviceTask_ShowRewardBubbleTips(false)
      end
      setkv("skin_try_on", 1)
      local _trans = self.view.root:getTransition("effectScale")
      GetInst("MiniUIComponents"):run(_trans, "Transition.play")
      threadpool:wait(0.4)
      GetInst("MiniUIManager"):CloseUI("skin_try_onAutoGen")
      getglobal("MiniLobbyFrameTopNewNoviceTaskBtnTipsBg2"):Show()
      getglobal("MiniLobbyFrameTopNewNoviceTaskBtnTipsBgArrow"):Show()
      getglobal("MiniLobbyFrameTopNewNoviceTaskBtnTips2"):Show()
      local box = getglobal("MiniLobbyFrameTopNewNoviceTaskBtnTipsBg2")
      local text = getglobal("MiniLobbyFrameTopNewNoviceTaskBtnTips2")
      if isClick then
        GetInst("eventMgr"):dispatch(GameEnum.eEvent.ePageClose, {pageName = "NewerTask"})
      end
      box:Hide()
      MiniLobbyNewNoviceTask_DelayTick2FixTextBoundingBox(text, box)
      threadpool:wait(5)
      getglobal("MiniLobbyFrameTopNewNoviceTaskBtnTipsBg2"):Hide()
      getglobal("MiniLobbyFrameTopNewNoviceTaskBtnTipsBgArrow"):Hide()
      getglobal("MiniLobbyFrameTopNewNoviceTaskBtnTips2"):Hide()
    else
      GetInst("MiniUIManager"):CloseUI("skin_try_onAutoGen")
      if isClick then
        GetInst("eventMgr"):dispatch(GameEnum.eEvent.ePageClose, {pageName = "NewerTask"})
      end
    end
  end)
end

function skin_try_onCtrl:N19ItemRenderer(comp, idx, obj)
  local itemObj = tolua.cast(obj, "miniui.GComponent")
  local try_suit_award = GetInst("UserTaskDataManager"):GetNewNoviceTaskStatus().try_suit_award[idx + 1]
  local modelIds = {}
  for k, v in ipairs(try_suit_award) do
    local itemDef = DefMgr:getItemDef(v.itemId)
    if itemDef and itemDef.ShowId then
      table.insert(modelIds, itemDef.ShowId)
    end
  end
  local btn = itemObj:getChild("n8")
  local key = GetInst("MiniUIEventDispatcher"):addEventListener(btn, UIEventType_Click, function(obj, context)
    self.selectIndex = idx + 1
    for i = 1, 3 do
      local obj = self.view.widgets.n19:getChildAt(i - 1)
      if self.selectIndex == i then
        obj:getChild("n1"):setVisible(true)
      else
        obj:getChild("n1"):setVisible(false)
      end
    end
  end)
  local c1 = itemObj:getController("c1")
  c1:setSelectedIndex(idx)
end

function skin_try_onCtrl:BtnGetClick()
  if not self.selectIndex then
    ShowGameTipsWithoutFilter(GetS(1001204))
    standReportEvent("9906", "LIMITEDSKIN", "StartButton", "click", {standby1 = 0, standby2 = 0})
    return
  end
  GetInst("UserTaskDataManager"):ReqAcceptNoviceTask({
    award_select = self.selectIndex
  }, function(ret)
    print("ReqAcceptNoviceTask ", ret)
    if ret.ret == 0 then
      ShowGameTipsWithoutFilter(GetS(50345), nil, nil, nil, nil, 2)
      GetInst("UserTaskDataManager"):RefreshNewNoviceTasks(ret.msg.tasks)
      RefreshNewNoviceTaskBtnRedTag()
      self:N2N54Click(false)
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/newNoviceTask",
        "miniui/miniworld/c_newNoviceTask"
      })
      GetInst("MiniUIManager"):OpenUI("NewNoviceTaskLanding", "miniui/miniworld/newNoviceTask", "NewNoviceTaskLandingAutoGen")
      standReportEvent("9906", "LIMITEDSKIN", "StartButton", "click", {
        standby1 = self.selectIndex,
        standby2 = 1
      })
      
      local function callback_config()
        if GetInst("MiniUIManager"):GetCtrl("NewNoviceTaskLanding") then
          GetInst("MiniUIManager"):GetCtrl("NewNoviceTaskLanding"):Refresh()
        end
      end
      
      GetInst("UserTaskDataManager"):ReqNewNoviceTaskStatus2UpdateConfig(callback_config)
      local try_suit_award = GetInst("UserTaskDataManager").data.NewNoviceTaskData.try_suit_award
      local models = try_suit_award[self.selectIndex]
      local itemIds = {}
      for _, v in ipairs(models) do
        table.insert(itemIds, v.itemId)
      end
      threadpool:delay(1.5, function()
        self:trySkinOn(itemIds)
      end)
    else
      standReportEvent("9906", "LIMITEDSKIN", "StartButton", "click", {
        standby1 = self.selectIndex,
        standby2 = 0
      })
    end
  end)
end

function skin_try_onCtrl:loadAwardImgs(urls)
  if not urls then
    return
  end
  for i = 1, 3 do
    local url = urls[i][1]
    local md5code = gFunc_getmd5(url)
    local tempFilePath = g_download_root .. md5code .. "_temp.png_"
    local doneFilePath = g_download_root .. md5code .. "_done.png_"
    local config = skinImgConfig[i]
    config.tempImgPath = tempFilePath
    config.doneImgPath = doneFilePath
    if not IsFileExist(doneFilePath) then
      _DebugNewNoviceTask("[skin_try_onCtrl:loadAwardImgs]\229\135\134\229\164\135\228\184\139\232\189\189 tempFilePath=", tempFilePath, ",md5code=", md5code, ",url=", url)
      
      local function downloadFinish()
        _DebugNewNoviceTask("[skin_try_onCtrl:loadAwardImgs]\228\184\139\232\189\189\229\174\140\230\136\144 md5code=", md5code)
        if not IsFileExist(tempFilePath) then
          _DebugNewNoviceTask("[skin_try_onCtrl:loadAwardImgs]\229\164\167\229\176\143\228\184\141\231\172\166\229\144\136 \229\188\131\231\148\168 md5code=", md5code)
          return
        end
        gFunc_renameStdioPath(tempFilePath, doneFilePath)
        config.loaded = true
        if GetInst("MiniUIManager"):GetCtrl("skin_try_on") then
          GetInst("MiniUIManager"):GetCtrl("skin_try_on"):refreshListItem(i)
        end
      end
      
      ns_http.func.downloadFile(url, tempFilePath, md5code, downloadFinish)
    else
      _DebugNewNoviceTask("[skin_try_onCtrl:loadAwardImgs]\228\189\191\231\148\168\231\188\147\229\173\152\230\150\135\228\187\182 tempFilePath=", tempFilePath, ",md5code=", md5code, ",url=", url)
      config.loaded = true
      self:refreshListItem(i)
    end
  end
end

function skin_try_onCtrl:refreshListItem(idx)
  local item = self.view.widgets.n19:getChildAt(idx - 1)
  local config = skinImgConfig[idx]
  if not config then
    return
  end
  if config.doneImgPath and config.loaded then
    local node = item:getChild("n13")
    node:setIcon("none")
    node:setIcon(config.doneImgPath)
    for _, uiName in ipairs({
      "n10",
      "n11",
      "n12"
    }) do
      item:getChild(uiName):setVisible(false)
    end
  end
end

function skin_try_onCtrl:trySkinOn(itemIds)
  threadpool:work(function()
    local hasReplace = false
    local seatId = GetInst("ShopDataManager"):FindEmptySeatId(1)
    if not seatId then
      local seatInfo = GetInst("ShopDataManager"):GetSkinSeatInfo(1)
      local saveTsFromCreateRole = getkv("seatInfo_ts_createrole" .. AccountManager:getUin())
      if saveTsFromCreateRole and seatInfo and seatInfo.def and seatInfo.def.ts == saveTsFromCreateRole then
        seatId = 1
        hasReplace = true
      end
    end
    if seatId then
      local seatInfo = {}
      seatInfo = deep_copy_table(GetInst("ShopDataManager"):GetSkinSeatInfo(seatId).def)
      seatInfo = seatInfo or self:GetDefaultSeatInfo(seatId)
      local partIds = {}
      local itemsDef = {}
      for i, id in ipairs(itemIds) do
        local itemDef = ItemDefCsv:get(id)
        if itemDef then
          table.insert(itemsDef, itemDef)
        end
      end
      local ownedData = {}
      for k, v in pairs(itemsDef) do
        local part = -1
        if v.ShowId then
          local ModelDef = GetInst("ShopDataManager"):GetSkinPartDefById(tonumber(v.ShowId))
          if ModelDef then
            part = ModelDef.Part
          end
        end
        if part ~= -1 then
          self:SetTryOnSkinPart(seatInfo, true, part, v.ShowId)
          local aOwnedData = {
            AuthorUin = 1000,
            ModelID = v.ShowId,
            Part = part,
            ExpireTime = -1
          }
          table.insert(ownedData, aOwnedData)
        end
      end
      GetInst("ShopDataManager"):SetSkinPartOwnedFlag(ownedData)
      local code = GetInst("ShopDataManager"):SaveSkinSeatInfo(seatId, seatInfo)
      if code == ErrorCode.OK then
        AccountManager:avatar_seat_use(seatId)
        seatInfo = GetInst("ShopDataManager"):GetSkinSeatInfo(seatId)
        HeadCtrl:UseNewHead(2, seatInfo.def)
        if hasReplace then
          ShowGameTipsWithoutFilter(GetS(50387), nil, nil, nil, nil, 2)
        end
        GetInst("ShopDataManager"):InitSkinSeatInfos_Wear()
        GetInst("ShopDataManager"):UpdatePlayerUsingSeatInfo()
      end
    else
      ShowGameTips(GetS(1001212))
    end
  end)
end

function skin_try_onCtrl:SetTryOnSkinPart(seatInfo, isTryOn, partType, partId)
  if isTryOn and partType then
    seatInfo.skin[partType] = nil
    local partDef = GetInst("ShopDataManager"):GetSkinPartDefById(partId)
    if partDef then
      for k, v in pairs(seatInfo.skin) do
        local shieldTypes = loadstring("return " .. v.cfg.ShieldID)()
        if shieldTypes and 0 < #shieldTypes then
          for c = 1, #shieldTypes do
            local aShieldType = shieldTypes[c]
            if aShieldType == partDef.Part then
              seatInfo.skin[k] = nil
            end
          end
        end
      end
      local shieldPartTypes = loadstring("return " .. partDef.ShieldID)()
      if shieldPartTypes and 0 < #shieldPartTypes then
        for i = 1, #shieldPartTypes do
          local aShieldPartType = shieldPartTypes[i]
          seatInfo.skin[aShieldPartType] = nil
        end
      end
      seatInfo.skin[partType] = {
        cfg = partDef,
        skin = deep_copy_table(partDef.serverData or {})
      }
      seatInfo.skin[partType].skin.ownedTime = os.time()
    end
  elseif partType and partId then
    seatInfo.skin[partType] = nil
  else
    seatInfo.skin = {}
  end
end

function skin_try_onCtrl:GetDefaultSeatInfo(seatId, texture, noSkin)
  local defaultSeatInfo = {
    scale = 1,
    texture = {},
    seatid = 0,
    status = "used",
    name = GetS(9255),
    ts = 0,
    skin = {}
  }
  defaultSeatInfo.seatid = seatId or defaultSeatInfo.seatid
  return defaultSeatInfo
end
