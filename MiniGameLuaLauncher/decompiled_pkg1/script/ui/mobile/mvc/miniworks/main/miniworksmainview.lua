local MiniWorksMainView = Class("MiniWorksMainView", ClassList.UIBaseView)

function MiniWorksMainView:Create(param)
  return ClassList.MiniWorksMainView.new(param)
end

function MiniWorksMainView:Init()
  self.listframe = getglobal("MiniWorksMainListFrame")
  self.emptyframe = getglobal("MiniWorksMainLoadErrorFrame")
  self.statistics_403 = {}
end

function MiniWorksMainView:InitTopFrame()
  local size, name, btn = self.define.listItems[1].size, self.define.listItems[1].tag
  for i = 1, size do
    btn = getglobal(name .. "Btn" .. i)
    btn:SetPoint("topleft", name, "topleft", 23 + (btn:GetWidth() + 3) * (i - 1), 0)
  end
end

function MiniWorksMainView:InitCommendFrame(listitemidx, func)
  local listdata = GetInst("MiniWorksService"):GetMainCommendRandom(listitemidx)
  if #listdata == 0 then
    return 0
  end
  local maps = mapservice.mapInfoCache
  listitemidx = listitemidx + 1
  local size, name, item, index = math.min(self.define.listItems[listitemidx].size, #listdata), self.define.listItems[listitemidx].tag
  getglobal(name):Show()
  local txt = getglobal(name .. "EnterDetailBtnText")
  local strtxt = GetS(self.define.listItems[listitemidx].nameID)
  txt:SetText(strtxt)
  local scale = UIFrameMgr:GetScreenScale()
  local more = getglobal(name .. "EnterDetailBtnMore")
  more:SetPoint("left", name .. "EnterDetailBtnText", "left", txt:GetTextExtentWidth(strtxt) / scale + 8, -4)
  local moreBtn = getglobal(name .. "EnterDetailBtn")
  local seeMoreBtn = getglobal(name .. "SeeMoreBtn")
  getglobal(name .. "SeeMoreBtnText"):SetText(GetS(25215) .. ">>")
  if ABTestMgr.IsABHitExpAccount("exp_gf_home_xiaolong") then
    getglobal(name .. "SeeAllBtn"):Hide()
    local RefreshBtn = getglobal(name .. "RefreshBtn")
    RefreshBtn:SetPoint("left", name .. "SeeMoreBtnText", "left", 0, 0)
    more:Hide()
    moreBtn:Disable()
    seeMoreBtn:Hide()
  else
    getglobal(name .. "SeeAllBtn"):Show()
    local RefreshBtn = getglobal(name .. "RefreshBtn")
    RefreshBtn:SetPoint("center", name .. "BottomBg", "center", 476, 0)
    more:Show()
    moreBtn:Enable()
    seeMoreBtn:Show()
  end
  local rect = self.listframe:getAbsRect()
  local listPanel, listFrame = getglobal("MiniWorksMainListFramePlane")
  local height, shownum, offsetY = 185, 0, 185
  for i = 2, #self.define.listItems do
    listFrame = getglobal(self.define.listItems[i].tag)
    if listFrame and listFrame:IsShown() then
      height = height + listFrame:GetHeight() + 60
      shownum = shownum + 1
      if shownum == 2 then
        offsetY = 1112
      elseif shownum == 3 then
        offsetY = 2042
      end
      listFrame:SetPoint("top", "MiniWorksMainListFramePlane", "top", 0, offsetY + 45)
    end
  end
  if shownum == 3 then
    height = 2950
  end
  listPanel:SetWidth(rect and rect:getWidth() or 1099)
  listPanel:SetHeight(height)
  if ABTestMgr.IsABHitExpAccount("exp_gf_home_xiaolong") then
    listPanel:SetHeight(height - 300)
  end
  
  local function listviewCallBack(idx, name)
    local listitem = getglobal(name)
    if idx > size then
      listitem:Hide()
      return
    end
    local w, h, offsetx, offsety = 10, 18, 19, 10
    if listitemidx == self.define.listItemType.connoisseur then
      listitem:SetHeight(334)
      h = 28
    end
    local loadnum = idx - 1
    local itemwidth, itemheight = listitem:GetWidth(), listitem:GetHeight()
    local itemdata = maps[tonumber(listdata[idx])]
    local width = (getglobal("MiniWorksMainListFramePlane"):GetRealWidth() - 1100) / 2
    listitem:SetPoint("topleft", listitem:GetParent() .. "Bkg", "top", (loadnum % 4 - 2) * (w + itemwidth), offsety + math.floor(loadnum / 4) * (h + itemheight))
    listitem:Show()
    local temp = getglobal(name .. "StatusBtn")
    if ABTestMgr.IsABHitExpAccount("exp_gf_home_xiaolong") then
      if temp then
        temp:Hide()
      end
      if not self.define.newVersion[name] then
        self.define.newVersion[name] = true
        temp = getglobal(name .. "Bg")
        temp:SetHeightEx(0.8)
      end
      listitem:SetPoint("topleft", listitem:GetParent() .. "Bkg", "top", (loadnum % 4 - 2) * (w + itemwidth), offsety + math.floor(loadnum / 4) * (itemheight - 35))
    else
      if temp then
        temp:Show()
      end
      if self.define.newVersion[name] then
        self.define.newVersion[name] = nil
        temp = getglobal(name .. "Bg")
        temp:SetHeightEx(1)
      end
      listitem:SetPoint("topleft", listitem:GetParent() .. "Bkg", "top", (loadnum % 4 - 2) * (w + itemwidth), offsety + math.floor(loadnum / 4) * (h + itemheight))
    end
    if not GetMapShieldConfig() then
      local shieldBtn = getglobal(name .. "MapShieldBtn")
      shieldBtn:Hide()
    elseif not IsInShieldList(listdata[idx]) then
      GetInst("UIManager"):GetCtrl("MiniWorksMain"):HideShieldCover(name)
    end
    SetMiniWorksMainListMapItemInfo(listitemidx - 1, name, itemdata, {
      owid = listdata[idx]
    })
    if func then
      func(listitemidx - 1, name)
    end
  end
  
  local onceload, functab = 4, {}
  for i = 1, size do
    table.insert(functab, {
      name = name .. "Item" .. i,
      tmpname = "MiniWorksMainListMapItem",
      parentname = name,
      clientid = i,
      idx = i,
      func = listviewCallBack
    })
    if i % onceload == 0 or i == size then
      listviewMgr:createListItemsAsync(functab)
      functab = {}
    end
  end
  return size
end

function MiniWorksMainView:SetPic(idx, fromUI)
  local def = GetInst("MiniWorksService"):GetDef()
  local picList = GetInst("MiniWorksService"):GetDetailDataInfo("picInfoData", "picList")
  if not picList or #picList == 0 then
    return
  end
  local size, count, picPath, uiname, picInfo = self.define.listItems[1].size, #picList
  local uinamelist = {
    "Btn1Pic",
    "Btn2Pic",
    "Btn3Pic"
  }
  local dataidx, index = {
    idx,
    idx % count + 1,
    (idx + 1) % count + 1
  }
  for i = 1, size do
    uiname = "MiniWorksMainListFrameTopFrame" .. uinamelist[i]
    index = dataidx[i]
    picInfo = picList[index]
    if picInfo then
      getglobal(uiname):Show()
      getglobal(uiname):SetTexture("ui/mobile/texture2/bigtex/ckjm_diban04.png")
      picPath = "data/http/thumbs/" .. GetCacheFileNameFromUrl(picInfo.url)
      DownloadThumbnail({
        picInfo.url
      }, picPath, uiname)
      if not self.statistics_403[index] then
        statisticsGameEvent(403, "%d", index)
        self.statistics_403[index] = 1
      end
    else
      getglobal(uiname):Hide()
    end
  end
end

function MiniWorksMainView:ShowErrorFrame(bShow)
  if bShow then
    self.listframe:Hide()
    self.emptyframe:Show()
  else
    self.listframe:Show()
    self.emptyframe:Hide()
  end
end

function MiniWorksMainView:UpdateRefreshBtnedTagState(strType, state)
  local uiList = {
    choice = "MiniWorksMainListFrameChoiceCommendFrameRefreshBtnRedTag",
    toyou = "MiniWorksMainListFrameToYouCommendFrameRefreshBtnRedTag",
    jsj = "MiniWorksMainListFrameConnoisseurCommendFrameRefreshBtnRedTag"
  }
  if strType then
    local redtagUI = uiList[strType]
    if redtagUI then
      local redtag = getglobal(redtagUI)
      if state then
        redtag:Show()
      else
        redtag:Hide()
      end
    end
  end
end

function MiniWorksMainView:UpdateMoreBtnRedTagState(strType, state)
  local uiList = {
    choice = "MiniWorksMainListFrameChoiceCommendFrameSeeMoreBtnRedTag",
    toyou = "MiniWorksMainListFrameToYouCommendFrameSeeMoreBtnRedTag",
    jsj = "MiniWorksMainListFrameConnoisseurCommendFrameSeeMoreBtnRedTag"
  }
  if strType then
    local redtagUI = uiList[strType]
    if redtagUI then
      local redtag = getglobal(redtagUI)
      if state then
        redtag:Hide()
      else
        redtag:Show()
      end
    end
  end
end

function MiniWorksMainView:UpdateUI_WaterMark_UI()
  local time = AccountManager:getSvrTime()
  local timeText = "N/A"
  if 0 < time then
    timeText = "[" .. os.date("%m", time) .. "/" .. os.date("%d", time) .. "]" .. os.date("%H", time) .. ":" .. os.date("%M", time) .. "#n"
  end
  local text = GetMyUin() .. "    " .. timeText .. " " .. get_game_env() .. "   [" .. GetClientInfo():GetAppId() .. "]" .. GetClientInfo():clientVersionToStr(GetClientInfo():GetClientVersion()) .. getPatchVerStr() .. "#n"
  local isOversea = get_game_env() >= 10
  if isOversea then
    text = GetMyUin() .. "    " .. timeText .. " " .. get_game_env() .. "  [" .. "Global" .. "]" .. "[" .. GetClientInfo():GetAppId() .. "]" .. GetClientInfo():clientVersionToStr(GetClientInfo():GetClientVersion()) .. "#n"
  end
  getglobal("MiniWorksMainWaterMarkFrameRightFont"):SetText(text)
end

function MiniWorksMainView:UpdateSearchInput(roleMaxCount, mapMaxCount)
  local input = getglobal("MiniWorksMainListFrameInputEdit"):GetText()
  if input == nil or input == "" then
    ShowGameTips(GetS(21739), 3)
    return
  end
  input = LuaReomve(input, " ")
  input = LuaReomve(input, "\r")
  input = LuaReomve(input, "\n")
  if CheckFilterString(input) and not getglobal("MiniWorksSetBlackBtn"):IsShown() then
    return
  end
  if not CanUseNet() then
    return
  end
  self.define.curSearchKey = input
  self.define.curIsRecord = false
  ReqSearchMapsByType(input)
end

function MiniWorksMainView:UpdateFilter()
  local typeName = getglobal("MiniWorksMainListFrameSwitchBtnType")
  local switchBtn = getglobal("MiniWorksMainListFrameFilter")
  local filter = getglobal("ArchiveFilterFrame")
  local default = getglobal("MiniWorksMainListFrameInputEdit")
  if mapservice.searchType == 1 then
    typeName:SetText(GetS(21818))
    switchBtn:Show()
    default:SetDefaultText(GetS(21820))
  elseif if_open_word_search() then
    typeName:SetText(GetS(21817))
    switchBtn:Hide()
    filter:Hide()
    default:SetDefaultText(GetS(21819))
  end
end

function MiniWorksMainView:ShowShieldCover(parentname, shieldReason)
  getglobal(parentname .. "MapShieldBkg"):Show()
  getglobal(parentname .. "MapShieldIcon"):Show()
  local reason = getglobal(parentname .. "ShieldReason")
  getglobal(parentname .. "ShieldDesc"):Show()
  getglobal(parentname .. "CancleBtn"):Show()
  getglobal(parentname .. "MapShieldBtn"):Hide()
  reason:Show()
  reason:SetText(shieldReason)
end

function MiniWorksMainView:HideShieldCover(parentname)
  getglobal(parentname .. "MapShieldBkg"):Hide()
  getglobal(parentname .. "MapShieldIcon"):Hide()
  getglobal(parentname .. "ShieldReason"):Hide()
  getglobal(parentname .. "ShieldDesc"):Hide()
  getglobal(parentname .. "CancleBtn"):Hide()
  getglobal(parentname .. "MapShieldBtn"):Show()
end
