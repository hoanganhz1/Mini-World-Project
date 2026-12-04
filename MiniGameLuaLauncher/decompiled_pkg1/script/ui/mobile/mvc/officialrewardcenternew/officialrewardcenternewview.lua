local OfficialRewardCenterNewView = Class("OfficialRewardCenterNewView", ClassList.UIBaseView)

function OfficialRewardCenterNewView:Create(param)
  return ClassList.OfficialRewardCenterNewView.new(param)
end

function OfficialRewardCenterNewView:Init()
  self.PreDeveloperServerGift = self:GetChild("ContentBox")
  self.PreDeveloperServerGift:Hide()
end

function OfficialRewardCenterNewView:FreshLeftLables(allData, curSelectedIndex, everyDayGiftTitle, miniBoxTitle, developerTitle)
  local start_pos = 31
  local cell_height = 100
  for i = 1, 3 do
    local item = getglobal("OfficialRewardCenterNewFrameFuli" .. i)
    local itemNormalBg = getglobal("OfficialRewardCenterNewFrameFuli" .. i .. "Normal")
    local itemCheckBg = getglobal("OfficialRewardCenterNewFrameFuli" .. i .. "CheckedBG")
    item:Show()
    if GetClientInfo():isApple() and i == 3 then
      item:Hide()
      break
    end
    if i == 1 then
      self:GetChild("Title", item):SetText(everyDayGiftTitle)
    elseif i == 2 then
      self:GetChild("Title", item):SetText(miniBoxTitle)
    else
      self:GetChild("Title", item):SetText(developerTitle)
    end
    if i ~= 3 then
      local redFlag = self:FreshRedTags(allData[i])
      if redFlag == 1 then
        self:GetChild("RedTag", item):Show()
      else
        self:GetChild("RedTag", item):Hide()
      end
    end
    if i == curSelectedIndex then
      item:Disable(false)
      itemNormalBg:SetGray(false)
      itemCheckBg:Show()
    else
      item:Enable(false)
      itemNormalBg:SetGray(false)
      itemCheckBg:Hide()
    end
    item:SetPoint("topleft", self:GetChild("FuliSliderBox"):GetName() .. "PlaneFuli", "topleft", 9, start_pos + (i - 1) * cell_height)
    item:Show()
  end
end

function OfficialRewardCenterNewView:FreshCommon(fresh_data)
  local PSliderFrame = self:GetChild("ContentSliderBox")
  PSliderFrame:Show()
  local high_ = 150 + #fresh_data * ns_ma.CELL_HEIGHT
  if high_ < 482 then
    high_ = 482
  end
  self:GetChild("Plane", PSliderFrame):SetSize(752, high_)
  local start_pos = 0
  for i = 1, 20 do
    local item = getglobal("ORCCSlideCellNew" .. i)
    if i <= #fresh_data then
      local itemdata = fresh_data[i]
      self:GetChild("Get", item):SetChecked(true)
      self:GetChild("Get", item):Disable()
      local getBtnName = self:GetChild("GetText", item)
      local getBtnNormal = self:GetChild("GetNormal", item)
      local ordata = ns_ma.reward_list[itemdata.id]
      if itemdata.action and itemdata.action_txt then
        self:GetChild("GotoText", item):SetText(itemdata.action_txt)
        self:GetChild("Goto", item):SetClientUserData(ns_ma._GOTO_BTN_TYPE_, itemdata.action)
        self:GetChild("Goto", item):SetClientID(itemdata.id)
        self:GetChild("Goto", item):Show()
        if itemdata.action == 99 or itemdata.action == 98 then
          local url_ = itemdata.action_url or ""
          self:GetChild("Goto", item):SetClientString(url_)
        elseif itemdata.action == 23 then
          local info_ = itemdata.action_url or ""
          self:GetChild("Goto", item):SetClientString(info_)
        elseif itemdata.action_url then
          self:GetChild("Goto", item):SetClientString(itemdata.action_url)
        end
      else
        self:GetChild("Goto", item):Hide()
      end
      local time_out_ = false
      local end_time_ = uu.get_time_stamp(itemdata.end_time)
      if end_time_ < os.time() then
        getBtnName:SetText(StringDefCsv:get(3412))
        time_out_ = true
      elseif ordata and ordata.stat == 1 then
        self:GetChild("Get", item):SetChecked(false)
        self:GetChild("Get", item):Enable()
        if itemdata.get_txt then
          getBtnName:SetText(itemdata.get_txt)
        else
          getBtnName:SetText(StringDefCsv:get(3028))
        end
        getBtnNormal:SetGray(false)
        self:GetChild("Get", item):SetClientUserData(ns_ma._GET_BTN_TASK_ID_, itemdata.id)
      elseif ordata and ordata.stat == 2 then
        getBtnName:SetText(StringDefCsv:get(3029))
        getBtnNormal:SetGray(true)
      else
        getBtnName:SetText(StringDefCsv:get(3703))
        getBtnNormal:SetGray(true)
      end
      self:GetChild("Title", item):SetText(itemdata.title)
      self:GetChild("Date", item):SetText(ns_ma.func.getTimeFormat(itemdata))
      for kk = 1, 5 do
        local giftItem = self:GetChild("Reward" .. kk, item)
        if kk > #itemdata.gift then
          giftItem:Hide()
        else
          local giftData = itemdata.gift[kk]
          local ItemNum = self:GetChild("Num", giftItem)
          local ItemName = self:GetChild("Name", giftItem)
          local ItemIcon = self:GetChild("Icon", giftItem)
          local ItemChip = self:GetChild("IconChip", giftItem)
          local itemDef = ItemDefCsv:get(giftData.id)
          if itemDef then
            ItemName:SetText(itemDef.Name)
            ItemNum:SetText(giftData.num)
          end
          if itemDef and itemDef.Chip == 1 then
            ItemChip:Show()
          else
            ItemChip:Hide()
          end
          g_SetItemTexture(ItemIcon, giftData.id)
          giftItem:Show()
          giftItem:SetClientUserData(1, giftData.id)
          giftItem:SetClientUserData(2, itemdata.id)
          giftItem:SetPoint("topleft", item:GetName(), "topleft", (kk - 1) * 104 + 19, 56)
        end
      end
      item:SetPoint("top", self:GetChild("ContentSliderBox"):GetName() .. "Plane", "top", 0, start_pos + (i - 1) * ns_ma.CELL_HEIGHT)
      item:Show()
    else
      item:Hide()
    end
  end
end

function OfficialRewardCenterNewView:FreshGuanBanEveryDayGift(fresh_data)
  self.PreDeveloperServerGift:Hide()
  self:FreshCommon(fresh_data)
end

function OfficialRewardCenterNewView:FreshMiniBoxGift(fresh_data)
  self.PreDeveloperServerGift:Hide()
  self:FreshCommon(fresh_data)
end

function OfficialRewardCenterNewView:FreshDeveloperServerAccesssRequest(fresh_data)
  self:GetChild("ContentSliderBox"):Hide()
  self.PreDeveloperServerGift:Show()
  self:GetChild("DescTitle", self.PreDeveloperServerGift):SetText(fresh_data.txt1)
  self:GetChild("Desc", self.PreDeveloperServerGift):SetText(fresh_data.txt2)
  self:GetChild("Note", self.PreDeveloperServerGift):SetText(fresh_data.txt3)
  local getBtn = self:GetChild("GetBtn", self.PreDeveloperServerGift)
  if GetClientInfo():isAndroid() then
    getBtn:SetClientString(fresh_data.url_list.mb)
  end
  if GetClientInfo():isPC() then
    getBtn:SetClientString(fresh_data.url_list.pc)
  end
  self:GetChild("Name", getBtn):SetText(GetS(24001))
end

function OfficialRewardCenterNewView:FreshRedTags(fresh_data)
  for i = 1, #fresh_data do
    local reward_item = fresh_data[i]
    local ret = self:getRewardStat(reward_item.id)
    if ret == 1 then
      return 1
    end
  end
  return 0
end

function OfficialRewardCenterNewView:getRewardStat(reward_id)
  local r = ns_ma.reward_list[reward_id]
  if r ~= nil and r.stat ~= nil then
    Log("reward state[" .. reward_id .. "] = " .. r.stat)
    return r.stat
  else
    return 0
  end
end
