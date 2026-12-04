local MinilobbyPupTextMgr = Class("MinilobbyPupTextMgr")
local instance

function MinilobbyPupTextMgr:GetInst()
  if instance == nil then
    instance = ClassList.MinilobbyPupTextMgr.instance()
  end
  return instance
end

function MinilobbyPupTextMgr:Init()
  self.updateTick = 6
  self.updateTickTime = AccountManager:getSvrTime() or 0
  self.widget = {}
  self.widget.ShopTextTip = getglobal("MiniLobbyFrameBottomShopTextTip")
  self.widget.ShopTextTipBkg = getglobal("MiniLobbyFrameBottomShopTextTipBkg")
  self.widget.ShopTextTipContent = getglobal("MiniLobbyFrameBottomShopTextTipContent")
  self.widget.ShopTimeTextTip = getglobal("MiniLobbyFrameBottomShopTimeTextTip")
  self.widget.ShopTimeTextTipContent = getglobal("MiniLobbyFrameBottomShopTimeTextTipContent")
  self.widget.BattlePassTextTip = getglobal("MiniLobbyFrameBottomBattlePassTextTip")
  self.widget.BattlePassTextTipBkg = getglobal("MiniLobbyFrameBottomBattlePassTextTipBkg")
  self.widget.BattlePassTextTipContent = getglobal("MiniLobbyFrameBottomBattlePassTextTipContent")
  self.widget.BattlePassTimeTextTip = getglobal("MiniLobbyFrameBottomBattlePassTimeTextTip")
  self.widget.BattlePassTimeTextTipContent = getglobal("MiniLobbyFrameBottomBattlePassTimeTextTipContent")
  self.widget.HomelandBtnTextTip = getglobal("MiniLobbyFrameTopActivityRoomBoxHomelandBtnTextTip")
  self.widget.HomelandBtnTextTipBkg = getglobal("MiniLobbyFrameTopActivityRoomBoxHomelandBtnTextTipBkg")
  self.widget.HomelandBtnTextTipContent = getglobal("MiniLobbyFrameTopActivityRoomBoxHomelandBtnTextTipContent")
  self.widget.HomelandBtnTimeTextTip = getglobal("MiniLobbyFrameTopActivityRoomBoxHomelandBtnTimeTextTip")
  self.widget.HomelandBtnTimeTextTipContent = getglobal("MiniLobbyFrameTopActivityRoomBoxHomelandBtnTimeTextTipContent")
  self.widget.BuddyBtn = getglobal("MiniLobbyFrameBottomBuddy")
  self.widget.BuddyBtnName = getglobal("MiniLobbyFrameBottomBuddyName")
  self.widget.BuddyBtnTextTip = getglobal("MiniLobbyFrameBottomBuddyTextTip")
  self.widget.BuddyBtnTextTipMark = getglobal("MiniLobbyFrameBottomBuddyTextTipMark")
  self.widget.BuddyBtnTextTipBkg = getglobal("MiniLobbyFrameBottomBuddyTextTipBkg")
  self.widget.BuddyBtnTextTipContent = getglobal("MiniLobbyFrameBottomBuddyTextTipContent")
  self.savePrefix = "lobbyTextTip"
  self.tipsCallPools = {}
  self.tipHideCall = {}
  self.curGoldFruitPool = {}
  self.lastGoldFruitPool = {}
end

function MinilobbyPupTextMgr:CheckShopCfg()
  if not self:CheckCfgEnabled() or not self:CheckPupEnabled() then
    return
  end
  local shopNewestTextTip = self:GetShopNewestCfg()
  if check_apiid_ver_conditions(shopNewestTextTip) then
    self:CheckShopNewest(shopNewestTextTip.show.weight, shopNewestTextTip)
  end
end

function MinilobbyPupTextMgr:CheckShopNewest(seqArray, cfg)
  local array = {
    "skin",
    "avatar",
    "horse",
    "gacha",
    "gift"
  }
  for i = 1, #seqArray do
    if self:tableIndexof(array, seqArray[i]) then
      local itemCfg = cfg[seqArray[i]]
      if itemCfg then
        local key = self.savePrefix .. seqArray[i]
        local enabled, saveCount = self:GetLocalDataCheckEnabled(key, itemCfg)
        
        local function fun_text()
          self.widget.ShopTextTip:Hide()
          if self:CheckTimeEnabled(itemCfg.start_time, itemCfg.end_time) and enabled and not self.tipsCallPools.ShopTextTip then
            function self.tipsCallPools.ShopTextTip(call)
              self:setTextSize(self.widget.ShopTextTipContent, itemCfg.content or itemCfg.contents.text, self.widget.ShopTextTipBkg)
              
              self.widget.ShopTextTip:Show()
              self.widget.ShopTimeTextTip:Hide()
              
              function self.tipHideCall.ShopTextTip()
                setkv(key .. "time", AccountManager:getSvrTime())
                setkv(key .. "count", saveCount + 1)
              end
              
              if call then
                call()
              end
            end
          end
        end
        
        local function fun_time()
          self.widget.ShopTimeTextTip:Hide()
          if self:CheckTimeTextTipEnabled(itemCfg) and not self.tipsCallPools.ShopTextTip then
            function self.tipsCallPools.ShopTextTip(call)
              self:setTimeText(self.widget.ShopTimeTextTipContent, itemCfg.end_time)
              
              self.widget.ShopTimeTextTip:Show()
              self.widget.ShopTextTip:Hide()
              if call then
                call()
              end
            end
          else
            self.widget.ShopTimeTextTip:Hide()
          end
        end
        
        if itemCfg.contents and itemCfg.contents.priority == 0 then
          fun_time()
          fun_text()
        else
          fun_text()
          fun_time()
        end
      end
    end
  end
end

function MinilobbyPupTextMgr:CheckBattlePassTextTip(nType)
  if nType == 0 then
    self.widget.BattlePassTextTip:Hide()
  elseif nType == 1 then
    function self.tipsCallPools.battlePass(call)
      self:setTextSize(self.widget.BattlePassTextTipContent, GetS(32534), self.widget.BattlePassTextTipBkg)
      
      self.widget.BattlePassTextTip:Show()
      self:HidePup()
      if call then
        call()
      end
    end
  elseif nType == 2 then
    function self.tipsCallPools.battlePass(call)
      self:setTextSize(self.widget.BattlePassTextTipContent, GetS(32534), self.widget.BattlePassTextTipBkg)
      
      self.widget.BattlePassTextTip:Show()
      self:HidePup()
      if call then
        call()
      end
    end
  end
end

function MinilobbyPupTextMgr:HidePup()
  self.widget.ShopTextTip:Hide()
  self.widget.ShopTimeTextTip:Hide()
  self.widget.HomelandBtnTextTip:Hide()
  self.widget.HomelandBtnTimeTextTip:Hide()
  self.widget.BattlePassTimeTextTip:Hide()
end

function MinilobbyPupTextMgr:CheckBattlePassTimeTextTip()
  if self.widget.BattlePassTextTip:IsShown() then
    return
  end
  local seasonInfo = GetInst("NewBattlePassDataManager"):GetBPConfBySeasonId()
  if seasonInfo then
    local interval = seasonInfo.EndTime - getServerTime()
    if interval <= 604800 then
      function self.tipsCallPools.battlePass(call)
        local timeStr = self:GetDateFormatAutoFix(interval)
        
        self.widget.BattlePassTimeTextTipContent:SetText(timeStr)
        self.widget.BattlePassTimeTextTip:Show()
        if call then
          call()
        end
      end
    else
      self.widget.BattlePassTimeTextTip:Hide()
    end
  end
end

function MinilobbyPupTextMgr:CheckVipLimitTime()
  if not GetInst("MembersSysMgr"):IsMember() then
    return
  end
  local key = self.savePrefix .. "vipLimitDay"
  local zeroTime = GetInst("TimerUtil"):GetZeroTime()
  local saveTime = getkv(key) or getServerTime()
  if saveTime == zeroTime.day then
    return
  end
  local vipdata = GetInst("MembersSysMgr"):GetMembersData()
  if vipdata and vipdata.repiredtime then
    local leftTime = vipdata.repiredtime - getServerTime()
    if 0 < leftTime and leftTime <= 604800 then
      self.widget.VipBtnTextTip:Show()
      self:setTextSize(self.widget.VipBtnTextTipContent, GetS(70824), self.widget.VipBtnTextTipBkg)
      setkv(key, zeroTime.day)
    end
  end
end

function MinilobbyPupTextMgr:CheckHomelandCfg()
  if not self:CheckCfgEnabled() or not self:CheckPupEnabled() then
    return
  end
  self:CheckFruitCfg()
end

function MinilobbyPupTextMgr:CheckFruitCfg()
  local shopNewestTextTip = self:GetShopNewestCfg()
  if check_apiid_ver_conditions(shopNewestTextTip) then
    local fruitCfg = shopNewestTextTip.fruits
    local key = self.savePrefix .. "fruits"
    local enabled, saveCount = self:GetLocalDataCheckEnabled(key, fruitCfg)
    
    local function fun_text()
      if self:CheckTimeEnabled(fruitCfg.start_time, fruitCfg.end_time) and enabled and not self.tipsCallPools.fruits then
        self.widget.HomelandBtnTextTip:Hide()
        
        function self.tipsCallPools.fruits(call)
          self:HomelandTips(true, fruitCfg.content or fruitCfg.contents.text)
          
          function self.tipHideCall.HomelandBtnTextTip()
            setkv(key .. "time", AccountManager:getSvrTime())
            setkv(key .. "count", saveCount + 1)
          end
          
          if call then
            call()
          end
        end
      end
    end
    
    local function fun_time()
      self.widget.HomelandBtnTimeTextTip:Hide()
      if self:CheckTimeTextTipEnabled(fruitCfg) and not self.tipsCallPools.fruits then
        function self.tipsCallPools.fruits(call)
          self:HomelandTimeTips(true, fruitCfg.end_time)
          
          if call then
            call()
          end
        end
      else
        self.widget.HomelandBtnTimeTextTip:Hide()
      end
    end
    
    if fruitCfg.contents and fruitCfg.contents.priority == 0 then
      fun_time()
      fun_text()
    else
      fun_text()
      fun_time()
    end
  end
end

function MinilobbyPupTextMgr:CheckGoldFruitPrizePoolChange()
  self.lastGoldFruitPool = copy_table(self.curGoldFruitPool)
  self.curGoldFruitPool = {}
  local idx = 1
  local garden = copy_table(ns_garden)
  if not next(garden) then
    return
  end
  while garden[idx] do
    local curFruitInfo = garden[idx]
    if curFruitInfo and check_apiid_ver_conditions(curFruitInfo) and self:CheckTimeEnabled(curFruitInfo.start_time, curFruitInfo.end_time) then
      table.insert(self.curGoldFruitPool, idx)
    end
    idx = idx + 1
  end
  table.sort(self.curGoldFruitPool, function(a, b)
    return a < b
  end)
  local curLength = #self.curGoldFruitPool
  local lastLength = #self.lastGoldFruitPool
  if lastLength == 0 then
    return
  end
  local bChange = false
  local curString = table.concat(self.curGoldFruitPool, ",")
  local lastString = table.concat(self.lastGoldFruitPool, ",")
  bChange = curString ~= lastString
  if bChange and not self.tipsCallPools.fruits then
    function self.tipsCallPools.fruits(call)
      self:HomelandTips(true, GetS(32535))
      
      if call then
        call()
      end
    end
  end
end

function MinilobbyPupTextMgr:CheckHomelandFruit()
  local chestInfosNum = HomeChestMgr:getChestInfosNum()
  local nearTime = 60
  local nearGetCount = 0
  local getCount = 0
  for i = 1, chestInfosNum do
    local chestInfo = HomeChestMgr:getChestInfo(i - 1)
    local time = chestInfo.time - AccountManager:getSvrTime()
    if chestInfo and next(chestInfo) and chestInfo.type == 3 and chestInfo.state == 1 and nearTime >= time then
      if time <= 0 then
        getCount = getCount + 1
      elseif nearTime >= time then
        nearGetCount = nearGetCount + 1
      end
    end
  end
  local nearGetKey = self.savePrefix .. "_fruitNearGet"
  if 0 < nearGetCount then
    local var = getkv(nearGetKey) or 0
    if var == 0 and not self.tipsCallPools.fruits then
      function self.tipsCallPools.fruits(call)
        function self.tipHideCall.HomelandBtnTextTip()
          setkv(nearGetKey, 1)
        end
        
        self:HomelandTips(true, GetS(32536))
        if call then
          call()
        end
      end
    end
  elseif 0 < getCount and not self.tipsCallPools.fruits then
    function self.tipsCallPools.fruits(call)
      self:HomelandTips(true, GetS(32537))
      
      if call then
        call()
      end
    end
  end
end

function MinilobbyPupTextMgr:CheckHomelandBusinessMan()
end

function MinilobbyPupTextMgr:HomelandTips(bShow, text)
  self:setTextSize(self.widget.HomelandBtnTextTipContent, text, self.widget.HomelandBtnTextTipBkg)
  if bShow and text and text ~= "" then
    self.widget.HomelandBtnTextTip:Show()
    self.widget.HomelandBtnTimeTextTip:Hide()
  end
end

function MinilobbyPupTextMgr:HomelandTimeTips(bShow, end_time)
  self:setTimeText(self.widget.HomelandBtnTimeTextTipContent, end_time)
  if bShow then
    self.widget.HomelandBtnTimeTextTip:Show()
    self.widget.HomelandBtnTextTip:Hide()
  end
end

function MinilobbyPupTextMgr:CheckTimeEnabled(sTime, eTime)
  local n_sTime = getTimeByString(sTime)
  local n_eTime = getTimeByString(eTime)
  local serTime = AccountManager:getSvrTime()
  return n_sTime <= serTime and n_eTime >= serTime
end

function MinilobbyPupTextMgr:CheckTimeTextTipEnabled(curFruitInfo)
  local n_eTime = getTimeByString(curFruitInfo.end_time)
  local serTime = AccountManager:getSvrTime()
  local show_time = curFruitInfo.contents and curFruitInfo.contents.countdown or 0
  return serTime >= show_time and n_eTime >= serTime
end

function MinilobbyPupTextMgr:OnUptate()
  if not self:CheckTickEnabled() then
    return
  end
  self.updateTickTime = AccountManager:getSvrTime()
  self:CheckShopCfg()
  self:CheckHomelandCfg()
  self:PupTips()
  self:CheckBattlePassTimeTextTip()
end

function MinilobbyPupTextMgr:ClearPool()
  self.tipsCallPools = {}
end

function MinilobbyPupTextMgr:CheckEmpty()
end

function MinilobbyPupTextMgr:PupTips()
  if not self:CheckCfgEnabled() or not self:CheckPupEnabled() then
    return
  end
  local shopNewest = self:GetShopNewestCfg()
  local show = shopNewest.show
  local curWeight = 0
  local weight = show.weight
  local callPools = copy_table(self.tipsCallPools)
  local fruitsIdx = self:tableIndexof(weight, "fruits")
  local bpIdx = self:tableIndexof(weight, "battlePass")
  local isBPShown = self.widget.BattlePassTextTip:IsShown()
  local seqArray = {
    "battlePass",
    "ShopTextTip",
    "fruits"
  }
  if fruitsIdx == 1 then
    if bpIdx == 2 then
      seqArray = {
        "fruits",
        "battlePass",
        "ShopTextTip"
      }
    else
      seqArray = {
        "fruits",
        "ShopTextTip",
        "battlePass"
      }
    end
  elseif bpIdx == 1 then
    if fruitsIdx == 2 then
      seqArray = {
        "battlePass",
        "fruits",
        "ShopTextTip"
      }
    else
      seqArray = {
        "battlePass",
        "ShopTextTip",
        "fruits"
      }
    end
  elseif fruitsIdx == 2 then
    seqArray = {
      "ShopTextTip",
      "fruits",
      "battlePass"
    }
  else
    seqArray = {
      "ShopTextTip",
      "battlePass",
      "fruits"
    }
  end
  for i = 1, #seqArray do
    if callPools[seqArray[i]] or isBPShown then
      if callPools[seqArray[i]] then
        callPools[seqArray[i]]()
      end
      curWeight = curWeight + 1
    end
    if curWeight >= show.num then
      break
    end
  end
  self:ClearPool()
end

function MinilobbyPupTextMgr:tableIndexof(tab, value)
  for i = 1, #tab do
    if tab[i] and tab[i] == value then
      return i
    end
  end
  return false
end

function MinilobbyPupTextMgr:OnTipsHide(key)
  if not key then
    return
  end
  if self.widget[key] then
    self.widget[key]:Hide()
  end
  if self.tipHideCall[key] then
    self.tipHideCall[key]()
    self.tipHideCall[key] = nil
  end
  self.updateTickTime = AccountManager:getSvrTime()
end

function MinilobbyPupTextMgr:setTextSize(text, string, backTexture)
  if not string or string == "" then
    return
  end
  text:SetText(string)
  local fontSize = 14
  local maxLineWidth = 110
  local width = text:GetTextExtentWidth(string)
  local height = text:GetTextExtentHeight(string)
  local scale = height / fontSize
  local sizeWidth = width / scale
  local lineCount = math.ceil(sizeWidth / maxLineWidth)
  local sizeHeight = height / scale * lineCount
  if 1 < lineCount then
    sizeWidth = maxLineWidth
  end
  backTexture:SetSize(sizeWidth + 20, sizeHeight + 10)
  return width, height
end

function MinilobbyPupTextMgr:setTimeText(text, end_time)
  local n_eTime = getTimeByString(end_time)
  local serTime = AccountManager:getSvrTime()
  local timeStr = self:GetDateFormatAutoFix(n_eTime - serTime)
  text:SetText(timeStr)
end

function MinilobbyPupTextMgr:CheckCfgEnabled()
  return ns_version.ShopNewestTextTip or nil
end

function MinilobbyPupTextMgr:CheckPupEnabled()
  local shopNewestTextTip = self:GetShopNewestCfg()
  if shopNewestTextTip.switch == 0 then
    return false
  else
    return true
  end
end

function MinilobbyPupTextMgr:GetShopNewestCfg()
  return copy_table(ns_version.ShopNewestTextTip)
end

function MinilobbyPupTextMgr:GetLocalDataCheckEnabled(key, cfg)
  local saveVer = getkv(key .. "ver") or 0
  if saveVer ~= cfg.ver then
    setkv(key .. "ver", cfg.ver)
    setkv(key .. "time", 0)
    setkv(key .. "count", 0)
  end
  local curTime = AccountManager:getSvrTime()
  local saveTime = getkv(key .. "time") or 0
  local saveCount = getkv(key .. "count") or 0
  local enabled = false
  if cfg.contents then
    enabled = curTime - saveTime > cfg.contents.cd and saveCount < cfg.contents.count
  else
    enabled = curTime - saveTime > cfg.cd and saveCount < cfg.count
  end
  return enabled, saveCount
end

function MinilobbyPupTextMgr:CheckTickEnabled()
  local curTime = AccountManager:getSvrTime()
  return curTime - self.updateTickTime >= self.updateTick
end

function MinilobbyPupTextMgr:GetDateFormatAutoFix(timestamp)
  local day = math.floor(timestamp / 60 / 60 / 24)
  local hour = math.floor(timestamp / 60 / 60 % 24)
  local min = math.floor(timestamp / 60 % 60)
  local sec = math.floor(timestamp % 60)
  local dayFont = GetS(3118)
  local hourFont = GetS(558)
  local minFont = GetS(4975)
  local secFont = GetS(559)
  local strDay = day
  local strHour = hour
  local strMin = min
  local strSec = sec
  if 1 <= day then
    return strDay .. dayFont
  end
  if 1 <= hour then
    return strHour .. hourFont
  end
  if 1 <= min then
    return strMin .. minFont
  end
  return strSec .. secFont
end

function MinilobbyPupTextMgr:ShowBuddyBubble(txt)
  if not txt or string.len(txt) <= 0 then
    self:HideBuddyBubble()
    return
  end
  self.widget.BuddyBtnTextTip:Show()
  self.widget.BuddyBtnTextTipContent:SetText(txt)
  self:setTextSize(self.widget.BuddyBtnTextTipContent, txt, self.widget.BuddyBtnTextTipBkg)
  local width = self.widget.BuddyBtnTextTipBkg:GetWidth()
  local height = self.widget.BuddyBtnTextTipBkg:GetHeight()
  self.widget.BuddyBtnTextTip:SetSize(width, height)
  self.widget.BuddyBtnTextTip:SetPoint("bottom", self.widget.BuddyBtn:GetName(), "top", 0, -7)
  self.widget.BuddyBtnTextTipMark:SetPoint("bottom", self.widget.BuddyBtnTextTip:GetName(), "bottom", 0, 4)
  self.widget.BuddyBtnTextTipBkg:SetPoint("top", self.widget.BuddyBtnTextTip:GetName(), "top", 0, 0)
end

function MinilobbyPupTextMgr:HideBuddyBubble()
  self.widget.BuddyBtnTextTip:Hide()
end
