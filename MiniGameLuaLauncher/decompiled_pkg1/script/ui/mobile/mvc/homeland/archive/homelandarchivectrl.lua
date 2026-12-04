local HomelandArchiveCtrl = Class("HomelandArchiveCtrl", ClassList.UIBaseCtrl)

function HomelandArchiveCtrl:Create(param)
  return ClassList.HomelandArchiveCtrl.new(param)
end

function HomelandArchiveCtrl:Init(param)
  self.define.maxTabBtnNum = 5
  self.define.archiveListCol = 5
  self.define.maxSortType = 3
  self.define.maxPetSkillNum = 10
  self.define.hookData = {}
  self.define.TabType = {
    RESOURCE = 1,
    PET = 2,
    FURNITURE = 3
  }
  local suffix
  self.define.imgPath = ".png"
  self.define.quality = {
    {
      id = 0,
      color = "#c4D7074",
      bg = "img_grade_title_n",
      bkg = "label_map_gray",
      nameid = GetS(41005)
    },
    {
      id = 1,
      color = "#c0AAFFF",
      bg = "img_grade_title_b",
      bkg = "label_map_blue",
      nameid = GetS(41006)
    },
    {
      id = 2,
      color = "#cDA6FFF",
      bg = "img_grade_title_v",
      bkg = "label_map_purple",
      nameid = GetS(41007)
    },
    {
      id = 3,
      color = "#cFA7A0F",
      bg = "img_grade_title_o",
      bkg = "label_map_orange",
      nameid = GetS(41008)
    }
  }
  self.define.viewChild = {
    Resource = {
      "View",
      "Icon",
      "Name",
      "Type",
      "PriceTitle",
      "PriceMoney",
      "Price",
      "Desc",
      "Access"
    },
    Pet = {
      "View",
      "NormalBkg",
      "IconBkg",
      "Icon",
      "Name",
      "QualityBkg",
      "QualityName",
      "Level",
      "Power",
      "Speed",
      "Luck",
      "Feature",
      "FeatureIcon",
      "Access"
    },
    Furniture = {
      "View",
      "NormalBkg",
      "IconBkg",
      "Icon",
      "BrandIcon",
      "Score",
      "Size",
      "SizeIcon",
      "Name",
      "Series",
      "Quality",
      "BrandTxt",
      "Desc",
      "Access"
    }
  }
  self.define.moneyPath = {
    "ui/mobile/texture2/common_icon/minicoin.png",
    "ui/mobile/texture2/common_icon/icon10012.png",
    "ui/mobile/texture2/common_icon/minibean.png",
    "ui/mobile/texture2/common_icon/icon10009.png"
  }
  self.define.tabCheckRes = {
    "icon_furniture_tab_o",
    "icon_resource_tab_o",
    "icon_pet_tab_o",
    "icon_prop_tab_o"
  }
  self.define.tabNormalRes = {
    "icon_furniture_tab_g",
    "icon_resource_tab_g",
    "icon_pet_tab_g",
    "icon_prop_tab_g"
  }
  self.define.sortIconPath = {
    "icon_whole_w",
    "icon_quality_w",
    "icon_details_w"
  }
  self.define.sortType = {
    COMPLEX = 1,
    QUALITY = 2,
    SERIES = 3
  }
  self.define.sortIconBkg = {
    "img_icon_lignt_b.png",
    "img_icon_lignt_v.png",
    "img_icon_lignt_o.png"
  }
  self.define.qualityShowBkg = {
    "board_tips_icon_b",
    "board_tips_icon_v",
    "board_tips_icon_o"
  }
  self.define.totalPercent = 0
  self.define.totalScore = 0
  self.define.unlockPercent = {}
  self.define.sortName = {
    GetS(41001),
    GetS(41003),
    GetS(41002)
  }
  self.define.maxDropDownListItemNum = 10
  self.define.PetTab = 3
  self.define.AnimalsTab = 2
  self.define.AnimalsSub = 5006
  self.define.FunctionID = {BUY = 13}
end

function HomelandArchiveCtrl:Start()
end

function HomelandArchiveCtrl:Refresh()
  self.model:Reset()
  self.view:Refresh()
  local param = {
    list = {
      GetS(41001),
      GetS(41003),
      GetS(41002)
    }
  }
  local tSize = {w = 201, h = 46}
  self.view:initSortDropDownList(param, self.model:GetByKey("sortType"), tSize)
  self:getArchiveType()
  if IsMyHomeMap() then
    GetInst("HomeLandService"):ReqCollectUnlockInfo()
  else
    local uin = GetInst("HomeLandDataManager"):GetCurVisiteHomeMapUin()
    GetInst("HomeLandService"):ReqCollectUnlockInfo(uin)
  end
  standReportEvent("618", "MINI_MY_HOMELAND_ILLUSTRATED_BOOK", "-", "view")
end

function HomelandArchiveCtrl:Reset()
  UIEndDrag("MousePickItem")
end

function HomelandArchiveCtrl:getArchiveType()
  self.define.hookData = GetInst("HomeLandConfig"):GetHomeItemTab(GetInst("HomeLandConfig").define.interfaceIdCfg.Handbook)
end

function HomelandArchiveCtrl:getArchiveData(tabID, subID, isNotSort)
  local tab = tabID or self.model:GetByKey("curSelectTab")
  local sub = subID or self.model:GetByKey("curSelectSub")
  if self.define.hookData and self.define.hookData[tab] and self.define.hookData[tab] and self.define.hookData[tab].subTab and self.define.hookData[tab].subTab[sub] then
    local data = {}
    local isIgnoreScore = false
    if tab == self.define.AnimalsTab and self.define.hookData[tab].subTab[sub].id == self.define.AnimalsSub then
      local num = MonsterCsv:getNum()
      for i = 1, num do
        local def = MonsterCsv:getByIndex(i - 1)
        if def then
          local d = DefMgr:getHomeAnimalDef(def.ID + 10000)
          if d then
            def.Quality = d.Quality or 0
            def.Series = d.Series or 0
            def.HandBookScore = d.HandBookScore
            def.AnimalSeedID = d.AnimalSeedID
            data[#data + 1] = def
          end
        end
      end
    elseif tab == self.define.PetTab then
      data = GetInst("HomeLandConfig"):GetPetDef()
      for k, v in ipairs(data) do
        v.Series = v.Series or 0
        local mDef = MonsterCsv:get(v.MonsterID)
        if mDef then
          v.Icon = "ui/" .. string.gsub(v.HeadIcon, "%p", "/") .. self.define.imgPath
        end
      end
    else
      data = GetInst("HomeLandConfig"):GetHomeItemDefByItemType(self.define.hookData[tab].subTab[sub].id)
      local ret = {}
      for k, v in ipairs(data) do
        local isFind = false
        for m, n in ipairs(ret) do
          if v.ItemID < n.ItemID then
            isFind = true
            table.insert(ret, m, v)
            break
          end
        end
        if not isFind then
          ret[#ret + 1] = v
        end
      end
      data = ret
    end
    if data then
      if not isIgnoreScore then
        data = self:checkArchive(data)
      end
      self:checkUnlockData(data)
      if not isNotSort then
        self.model:SetByKey("archiveData", data)
        self:sortArchiveData()
      end
      return data
    end
  end
  return {}
end

function HomelandArchiveCtrl:calUnlockPercent(data)
  local unlockNum = 0
  local totalNum = 0
  self.define.totalPercent = 0
  self.define.totalScore = 0
  local unlockData = data.items or {}
  local petUnlockData = data.pets or {}
  local animalsUnlockData = data.animals or {}
  self.model:SetByKey("unlock", unlockData)
  self.model:SetByKey("petUnlock", petUnlockData)
  self.model:SetByKey("animalsUnlock", animalsUnlockData)
  if unlockData then
    for k, v in ipairs(self.define.hookData or {}) do
      local un = 0
      local tn = 0
      for key, value in ipairs(v.subTab or {}) do
        local data = self:getArchiveData(v.firstTab, key, true)
        for m, n in ipairs(data or {}) do
          local state = false
          if k == self.define.PetTab then
            state = petUnlockData[self:getUnlockID(n)]
          elseif k == self.define.AnimalsTab and value and value.id == self.define.AnimalsSub then
            state = animalsUnlockData[self:getUnlockID(n)]
          else
            state = unlockData[self:getUnlockID(n)]
          end
          totalNum = totalNum + 1
          tn = tn + 1
          if state then
            unlockNum = unlockNum + 1
            un = un + 1
            if n.HandBookScore then
              self.define.totalScore = self.define.totalScore + n.HandBookScore
            end
          end
        end
      end
      self.define.unlockPercent[v.firstTab] = math.floor(un * 100 / tn)
    end
  end
  self.define.totalPercent = math.floor(unlockNum * 100 / totalNum)
end

function HomelandArchiveCtrl:checkArchive(data)
  local ret = {}
  for m, n in ipairs(data or {}) do
    if n.HandBookScore and n.HandBookScore > 0 then
      ret[#ret + 1] = n
    end
  end
  return ret
end

function HomelandArchiveCtrl:checkUnlockData(showData)
  local unlockData = self.model:GetByKey("unlock")
  local petUnlockData = self.model:GetByKey("petUnlock")
  local animalsUnlockData = self.model:GetByKey("animalsUnlock")
  local tab = self.model:GetByKey("curSelectTab")
  local sub = self.model:GetByKey("curSelectSub")
  for m, n in ipairs(showData or {}) do
    local state = false
    if tab == self.define.PetTab then
      state = petUnlockData[self:getUnlockID(n)]
    elseif tab == self.define.AnimalsTab and self.define.hookData[tab] and self.define.hookData[tab].subTab and self.define.hookData[tab].subTab[sub] and self.define.hookData[tab].subTab[sub].id == self.define.AnimalsSub then
      state = animalsUnlockData[self:getUnlockID(n)]
    else
      state = unlockData[self:getUnlockID(n)]
    end
    if state then
      n.lock = 0
    else
      n.lock = 1
    end
  end
end

function HomelandArchiveCtrl:sortArchiveData()
  local sortType = self.model:GetByKey("sortType")
  local showData = self.model:GetByKey("archiveData")
  local ret = {}
  if sortType == self.define.sortType.COMPLEX then
    local t = self:sortByKey(showData)
    local st = {}
    for k, v in ipairs(t) do
      for key, value in ipairs(v) do
        st[#st + 1] = value
      end
    end
    ret = self:cutSortData(st)
  elseif sortType == self.define.sortType.QUALITY then
    local sortData, realKey = self:sortByKey(showData, "Quality")
    for k, v in pairs(sortData) do
      ret[#ret + 1] = v[1][realKey]
      local t = self:cutSortData(v)
      for key, value in ipairs(t) do
        ret[#ret + 1] = value
      end
    end
  elseif sortType == self.define.sortType.SERIES then
    local sortData, realKey = self:sortByKey(showData, "Series")
    for k, v in pairs(sortData) do
      ret[#ret + 1] = v[1][realKey]
      local t = self:cutSortData(v)
      for key, value in ipairs(t) do
        ret[#ret + 1] = value
      end
    end
  end
  self.model:SetByKey("sortData", ret)
  for k, v in ipairs(ret) do
    if v and type(v) == "table" and v[1] then
      self.model:SetByKey("curSelectIdx", self.view:getItemID(v[1]))
      break
    end
  end
end

function HomelandArchiveCtrl:sortByKey(data, key)
  local ret = {}
  if not key then
    ret[1] = {}
    ret[2] = {}
  end
  local isNeedReSort = key == "Quality" and true or false
  key = key and self:getSortKey(data, key)
  for k, v in ipairs(data) do
    if key then
      if not ret[v[key]] then
        ret[v[key]] = {}
      end
      ret[v[key]][#ret[v[key]] + 1] = v
    elseif v.lock == 0 then
      ret[1][#ret[1] + 1] = v
    else
      ret[2][#ret[2] + 1] = v
    end
  end
  if isNeedReSort then
    local newRet = {}
    for k, v in pairs(ret) do
      newRet[#newRet + 1] = v
    end
    for i = 1, #newRet - 1 do
      for j = i + 1, #newRet do
        if newRet[i][1][key] > newRet[j][1][key] then
          local temp = newRet[i]
          newRet[i] = newRet[j]
          newRet[j] = temp
        end
      end
    end
    ret = newRet
  end
  if key then
    local newRet = {}
    for k, v in pairs(ret) do
      if v and next(v) then
        newRet[k] = self:sortByKey(v)
        local newSt = {}
        for m, n in ipairs(newRet[k]) do
          for x, y in ipairs(n) do
            newSt[#newSt + 1] = y
          end
        end
        newRet[k] = newSt
      end
    end
    ret = newRet
  end
  return ret, key
end

function HomelandArchiveCtrl:cutSortData(data)
  local ret = {}
  local t = {}
  local num = #data
  for k, v in ipairs(data) do
    t[#t + 1] = v
    if k % self.define.archiveListCol == 0 or k == num then
      ret[#ret + 1] = t
      t = {}
    end
  end
  return ret
end

function HomelandArchiveCtrl:HandleEvent()
  if arg1 == "GIE_LEAVE_WORLD" then
    UIEndDrag("MousePickItem")
  end
end

function HomelandArchiveCtrl:OnHide()
  UIEndDrag("MousePickItem")
end

function HomelandArchiveCtrl:OnClick()
end

function HomelandArchiveCtrl:HomelandArchiveCloseBtn_OnClick()
  GetInst("UIManager"):Close("HomelandArchive")
end

function HomelandArchiveCtrl:TypeSelectOnClick()
  self.view:setSortDropDownListVisible(true)
end

function HomelandArchiveCtrl:TabType_OnClick()
  local typeIndex = this:GetClientID()
  local tab = this:GetClientUserData(0)
  if tab == self.model:GetByKey("curSelectTub") then
    return
  end
  self:onHandleTabClick(typeIndex, tab)
end

function HomelandArchiveCtrl:onHandleTabClick(idx, tab)
  self.model:SetByKey("curSelectTab", tab)
  self.view:updateTabTypeBtn(idx)
  self:onHandleSubClick(1)
end

function HomelandArchiveCtrl:onHandleSubClick(idx)
  local tab = self.model:GetByKey("curSelectTab")
  self.model:SetByKey("curSelectSub", idx)
  self.model:SetByKey("curNameID", self.define.hookData[tab].subTab[idx].nameid)
  if tab and self.define.unlockPercent and self.define.unlockPercent[tab] and self.define.unlockPercent[tab] then
    self.view:updateTypeProgress(tab, self.define.unlockPercent[tab])
  end
  self.view:updateSubListView(self.define.hookData[self:getTabIdx()].subTab)
  self.view:updateSubTypeBtn(idx, self:HomelandArchiveSubTypeList_numberOfCellsInTableView(self.view.subList))
  self:getArchiveData()
  self.view:updateListView(self.model:GetByKey("sortData") or {}, 1)
  self:onHandleArchiveItemClick(self.model:GetByKey("curSelectIdx"))
end

function HomelandArchiveCtrl:onHandleArchiveItemClick(id, lv, extraID, quality)
  self.model:SetByKey("curSelectIdx", id)
  local tab = self.model:GetByKey("curSelectTab")
  local archiveData = self.model:GetByKey("archiveData")
  local curNameID = self.model:GetByKey("curNameID") or -1
  if tab == self.define.PetTab then
    if not lv then
      local sortData = self.model:GetByKey("sortData")
      local findData
      for k, v in ipairs(sortData) do
        if type(v) == "table" then
          findData = v[1]
          break
        end
      end
      if findData then
        lv = findData.Stage
        extraID = findData.PetID
        quality = findData.PetQuality
      end
    end
    self.model:SetByKey("curSelectLv", lv)
    self.model:SetByKey("curSelectExtraID", extraID)
    self.model:SetByKey("curSelectQuality", quality)
  end
  for k, v in ipairs(archiveData) do
    if self.view:getItemID(v) == id and (tab ~= 3 or v.Stage == lv and v.PetID == extraID and v.PetQuality == quality) then
      v.nameid = curNameID
      self.view:updateArchiveItemCheck(id, self:HomelandArchiveList_numberOfCellsInTableView(self.view.archiveList), self.model:GetByKey("curSelectTab"), lv, extraID, quality)
      self.view:updateArchiveDetails(v, self:getSelectArchiveType())
      return
    end
  end
  self.view:updateArchiveItemCheck(-1, self:HomelandArchiveList_numberOfCellsInTableView(self.view.archiveList))
  self.view:updateArchiveDetails(nil, -1)
end

function HomelandArchiveCtrl:CheckLast_OnClick()
  local newItemID, lv, extraID, quality = self:getNextIdx(-1)
  if newItemID then
    self:onHandleArchiveItemClick(newItemID, lv, extraID, quality)
  end
end

function HomelandArchiveCtrl:CheckNext_OnClick()
  local newItemID, lv, extraID, quality = self:getNextIdx(1)
  if newItemID then
    self:onHandleArchiveItemClick(newItemID, lv, extraID, quality)
  end
end

function HomelandArchiveCtrl:getNextIdx(step)
  if not step or step ~= 1 and step ~= -1 then
    return nil
  end
  local tab = self.model:GetByKey("curSelectTab")
  local itemID = self.model:GetByKey("curSelectIdx")
  local oldLv = self.model:GetByKey("curSelectLv")
  local oldExtraID = self.model:GetByKey("curSelectExtraID")
  local oldQuality = self.model:GetByKey("curSelectQuality")
  local sortData = self.model:GetByKey("sortData") or {}
  local maxNum = #sortData
  local idx = 0
  local newItemID = 0
  local lv = -1
  local extraID = -1
  local quality = -1
  for k, v in ipairs(sortData) do
    if type(v) == "table" then
      for key, value in ipairs(v) do
        idx = idx + 1
        if self.view:getItemID(value) == itemID and (tab ~= 3 or value.Stage == oldLv and value.PetID == oldExtraID and value.PetQuality == oldQuality) then
          idx = key + step
          local c = v
          local i = k
          if idx > #v then
            i = i + 1
            if maxNum < i then
              i = 1
            end
            c = sortData[i]
            while type(c) ~= "table" do
              i = i + 1
              if maxNum < i then
                i = 1
              end
              c = sortData[i]
            end
            idx = 1
          elseif idx < 1 then
            i = i - 1
            if i < 0 then
              i = maxNum
            end
            c = sortData[i]
            while type(c) ~= "table" do
              i = i - 1
              if i < 1 then
                i = maxNum
              end
              c = sortData[i]
            end
            idx = #v
          end
          newItemID = self.view:getItemID(c[idx])
          lv = c[idx].Stage or -1
          extraID = c[idx].PetID or -1
          quality = c[idx].PetQuality or -1
          break
        end
      end
      if 0 < newItemID then
        return newItemID, lv, extraID, quality
      end
    end
  end
  return nil
end

function HomelandArchiveCtrl:HomelandArchiveList_tableCellAtIndex(tableView, index)
  local showData = self.model:GetByKey("sortData") or {}
  local data = showData[index + 1]
  local itemIdx = self.model:GetByKey("curSelectIdx")
  return self.view:updateArchiveListCell(index, itemIdx, data, self.model:GetByKey("sortType"), self.model:GetByKey("curSelectTab"), self.model:GetByKey("curSelectLv"), self.model:GetByKey("curSelectExtraID"), self.model:GetByKey("curSelectQuality"))
end

function HomelandArchiveCtrl:HomelandArchiveList_numberOfCellsInTableView(tableView)
  return #(self.model:GetByKey("sortData") or {})
end

function HomelandArchiveCtrl:HomelandArchiveList_tableCellSizeForIndex(tableView, index)
  local showData = self.model:GetByKey("sortData") or {}
  local data = showData[index + 1]
  if type(data) == "table" then
    return 8, 6, 430, 78
  else
    return 8, 2, 430, 40
  end
end

function HomelandArchiveCtrl:HomelandArchiveList_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function HomelandArchiveCtrl:HomelandArchiveSubTypeList_tableCellAtIndex(tableView, index)
  local showData = self.define.hookData and self.define.hookData[self.model:GetByKey("curSelectTab")] or {}
  showData = showData.subTab or {}
  local data = showData[index + 1]
  local itemIdx = self.model:GetByKey("curSelectSub")
  return self.view:updateSubListCell(index, itemIdx, data)
end

function HomelandArchiveCtrl:HomelandArchiveSubTypeList_numberOfCellsInTableView(tableView)
  local selectData = self.define.hookData and self.define.hookData[self.model:GetByKey("curSelectTab")] or {}
  return #(selectData.subTab or {})
end

function HomelandArchiveCtrl:HomelandArchiveSubTypeList_tableCellSizeForIndex(tableView, index)
  return index * 109 + 1, 0, 97, 49
end

function HomelandArchiveCtrl:HomelandArchiveSubTypeList_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function HomelandArchiveCtrl:HomelandArchiveList_OnClick()
  local itemId = this:GetClientUserData(0)
  local lv = this:GetClientUserData(1)
  local extraID = this:GetClientUserData(2)
  local quality = this:GetClientUserData(3)
  self:onHandleArchiveItemClick(itemId, lv, extraID, quality)
end

function HomelandArchiveCtrl:HomelandArchiveList_OnClick_PC()
  local itemId = this:GetClientUserData(0)
  local itemId = this:GetClientUserData(0)
  local lv = this:GetClientUserData(1)
  local extraID = this:GetClientUserData(2)
  local quality = this:GetClientUserData(3)
  self:onHandleArchiveItemClick(itemId, lv, extraID, quality)
end

function HomelandArchiveCtrl:HomelandArchiveList_OnMouseDown_PC()
  UIEndDrag("MousePickItem")
end

function HomelandArchiveCtrl:HomelandArchiveList_OnMouseDown()
end

function HomelandArchiveCtrl:HomelandArchiveList_OnMouseUp()
end

function HomelandArchiveCtrl:HomelandArchiveList_OnMouseDownUpdate()
end

function HomelandArchiveCtrl:HomelandArchiveList_OnMouseUp_PC()
end

function HomelandArchiveCtrl:HomelandArchiveList_OnMouseEnter_PC()
end

function HomelandArchiveCtrl:HomelandArchiveList_OnMouseLeave_PC()
end

function HomelandArchiveCtrl:HomelandArchiveSubTypeList_OnClick()
  local idx = this:GetClientUserData(0)
  if idx == self.model:GetByKey("curSelectSub") then
    return
  end
  self:onHandleSubClick(idx)
end

function HomelandArchiveCtrl:getSelectArchiveType()
  local tab = self.model:GetByKey("curSelectTab")
  if self.model:GetByKey("curSelectTab") == self.define.PetTab then
    return self.define.TabType.PET
  end
  local sub = self.model:GetByKey("curSelectSub")
  local id = self.define.hookData[tab].subTab[sub].id
  if tab == 1 and self.define.hookData and self.define.hookData[tab] and self.define.hookData[tab].subTab and self.define.hookData[tab].subTab[sub] and self.define.hookData[tab].subTab[sub].id == 1001 then
    return self.define.TabType.FURNITURE
  end
  return self.define.TabType.RESOURCE
end

function HomelandArchiveCtrl:getTabIdx()
  local tab = self.model:GetByKey("curSelectTab")
  for k, v in ipairs(self.define.hookData or {}) do
    if v.firstTab == tab then
      return k
    end
  end
  return 0
end

function HomelandArchiveCtrl:getSortKey(data, key)
  if data and next(data) then
    data = data[1]
    if key == "Quality" then
      return data.Quality and "Quality" or data.PetQuality and "PetQuality" or key
    end
    if key == "Series" then
      return "Series"
    end
  end
  return ""
end

function HomelandArchiveCtrl:getArchiveInfoCallback(data)
  self:calUnlockPercent(data)
  self.view:initView()
  self:onHandleTabClick(1, self.define.hookData[1].firstTab)
end

function HomelandArchiveCtrl:onSortListItemClick()
  local index = this:GetClientID()
  self.model:SetByKey("sortType", index)
  if self.view.archiveList:IsShown() then
    self:sortArchiveData()
    self.view:updateSortDropDownItem(index)
    self.view:updateSortIcon(index)
    self.view:updateSortName(index)
    self.view:updateListView(self.model:GetByKey("sortData") or {}, 1)
    self:onHandleArchiveItemClick(self.model:GetByKey("curSelectIdx"))
  end
  self:closeSortDropDownList()
end

function HomelandArchiveCtrl:closeSortDropDownList()
  self.view:setSortDropDownListVisible(false)
end

function HomelandArchiveCtrl:getUnlockID(data)
  return data.ItemID or data.AnimalSeedID or data.PetID * 100000 + data.Stage * 100 + data.PetQuality
end
