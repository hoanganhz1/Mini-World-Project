SearchMgr = {}
local getglobal = _G.getglobal
SearchAlgorithm = {}
local BackPackData = {}
local StashData = {}
local BackPackView = {}
local StashView = {}
local delegateDefine = {}
local isTest = true
local closeSearch = false
local closePinyinSearch = true
delegateDefine = {
  CreateBackPackSearch = "CreateBackPackSearch",
  ShowCreateBackPackSearchPanel = "ShowCreateBackPackSearchPanel",
  StoreFrameStashSearch = "StoreFrameStashSearch",
  ShowStoreFrameStashSearchPanel = "ShowStoreFrameStashSearchPanel",
  HideStoreFrameStashSearchPanel = "HideStoreFrameStashSearchPanel"
}
BackPackView = {
  funcTable = {},
  itemdatalist = {},
  datasize = 0,
  showSearchContent = function(self, itemList)
    local print = Android:Localize()
    print(" BackPackView:showSearchContent(): itemList = ", itemList)
    local lastloadnum = self.datasize
    self.itemdatalist = itemList or {}
    self.datasize = #self.itemdatalist
    if self.datasize <= 0 then
      getglobal("CreateBackpackFrameSearchContentNull"):Show()
      getglobal("CreateBackpackFrameSearchContentNullTitle"):Show()
    else
      getglobal("CreateBackpackFrameSearchContentNull"):Hide()
      getglobal("CreateBackpackFrameSearchContentNullTitle"):Hide()
    end
    
    local function listviewCallBack(idx, name)
      local listitem = getglobal(name)
      if idx > self.datasize then
        listitem:Hide()
        return
      end
      local w, h, offsetx, offsety = 8, 8, 8, 10
      local loadnum = idx - 1
      local itemwidth, itemheight = listitem:GetWidth(), listitem:GetHeight()
      local itemdata = self.itemdatalist[idx]
      listitem:SetPoint("topleft", "BPSearchBoxPlane", "topleft", offsetx + loadnum % 12 * (itemwidth + w), offsety + math.floor(loadnum / 12) * (itemheight + h))
      listitem:Show()
      self:showOneItem(itemdata, idx)
      listitem:SetClientID(itemdata.ID)
      if idx == self.datasize then
        local listFrame = getglobal("BPSearchBox")
        local listPanel = getglobal("BPSearchBoxPlane")
        local height = offsety + math.ceil(loadnum / 12) * (itemheight + h)
        if height < listFrame:GetHeight() then
          height = listFrame:GetHeight()
        end
        listPanel:SetHeight(height)
        self.itemdatalist = {}
      end
    end
    
    lastloadnum = math.max(self.datasize, lastloadnum)
    local onceload, functab = 3, {}
    if 50 < lastloadnum then
      onceload = 12
    elseif 20 < lastloadnum then
      onceload = 6
    end
    for i = 1, lastloadnum do
      table.insert(functab, {
        name = "BPSearchBoxItem" .. i,
        tmpname = "GridButtonTemplate2",
        parentname = "BPSearchBox",
        clientid = i,
        idx = i,
        func = listviewCallBack
      })
      if i % onceload == 0 or i == lastloadnum then
        listviewMgr:createListItemsAsync(functab)
        functab = {}
      end
    end
  end,
  showOneItem = function(self, itemDef, index)
    if itemDef == nil then
      return
    end
    local ui_itemGrid = getglobal("BPSearchBoxItem" .. index)
    local ui_itemIcon = getglobal("BPSearchBoxItem" .. index .. "Icon")
    local ui_bkg = getglobal("BPSearchBoxItem" .. index .. "Bkg")
    local ui_unlock = getglobal("BPSearchBoxItem" .. index .. "Unlock")
    local ui_ban = getglobal("BPSearchBoxItem" .. index .. "Ban")
    local ui_newTag = getglobal("BPSearchBoxItem" .. index .. "NewTag")
    local ui_newTagBg = getglobal("BPSearchBoxItem" .. index .. "NewTagBG")
    local ui_redTag = getglobal("BPSearchBoxItem" .. index .. "RedTag")
    ui_itemGrid:Show()
    SetItemIcon(ui_itemIcon, itemDef.ID)
    ui_itemIcon:SetGray(false)
    ui_itemGrid:SetClientID(itemDef.ID)
    if itemDef.UnlockFlag > 0 then
      if isItemUnlockByItemId(itemDef.ID) then
        ui_unlock:Hide()
      else
        ui_itemIcon:SetGray(true)
        ui_unlock:Show()
        local proBkg = getglobal(ui_unlock:GetName() .. "ProBkg")
        local pro = getglobal(ui_unlock:GetName() .. "Pro")
        local lock = getglobal(ui_unlock:GetName() .. "Lock")
        local count = getglobal(ui_unlock:GetName() .. "Count")
        local hasNum = AccountManager:getAccountData():getAccountItemNum(itemDef.InvolvedID)
        if 0 < hasNum then
          local needNum = itemDef.ChipNum
          local radio = hasNum / needNum
          if hasNum > needNum then
            radio = 1
          end
          pro:ChangeTexUVWidth(75 * radio)
          pro:SetSize(75 * radio, 18)
          lock:Hide()
          proBkg:Show()
          pro:Show()
          local text = hasNum .. "/" .. needNum
          count:SetText(text)
        else
          proBkg:Hide()
          pro:Hide()
          lock:Hide()
          count:SetText("")
        end
      end
    else
      ui_unlock:Hide()
    end
    if itemDef.ID > 0 then
      if itemDef.ID == 11055 then
        local debug = 0
      end
      if CheckAllServerBan(itemDef.ID) and 0 < AccountManager:getMultiPlayer() then
        ui_ban:Show()
        ui_itemIcon:SetGray(true)
      else
        ui_ban:Hide()
      end
    end
    if 0 < itemDef.CopyID and not InCreateNewItemTag(itemDef.ID) and not AccountManager:getNoviceGuideState("guidenewitem") then
      table.insert(t_CreateNewItemTag, itemDef.ID)
      ui_redTag:Show()
    elseif not InClickItemVersionTag(itemDef.ID) and itemDef.Version ~= "" then
      if IsShowNewItemTag(tonumber(itemDef.Version)) then
        ui_newTag:Show()
        ui_newTagBg:Show()
        if get_game_lang() == 4 then
          ui_newTagBg:SetSize(65, 25)
          ui_newTag:SetSize(50, 19)
        end
      end
    else
      ui_newTagBg:Hide()
      ui_newTag:Hide()
      ui_redTag:Hide()
    end
  end,
  searchFocusLost = function(self)
    if GetClientInfo():isMobile() == false then
      return
    end
    local text = self:getSearchEditInput()
    if text == "" then
      return
    end
    self:openSearchPanel()
    if self.funcTable and self.funcTable[delegateDefine.CreateBackPackSearch] ~= nil then
      self.funcTable[delegateDefine.CreateBackPackSearch](text)
    end
  end,
  searchEnterPressed = function(self)
    local print = Android:Localize()
    print("BackPackView.searchEnterPressed():")
    UIFrameMgr:setCurEditBox(nil)
    BackpackTabBtnTemplate_OnClick(0)
    local text = self:getSearchEditInput()
    print("BackPackView.searchEnterPressed(): text = ", text)
    if text == "" or text == nil then
      return
    end
    self:openSearchPanel()
    if self.funcTable and self.funcTable[delegateDefine.CreateBackPackSearch] ~= nil then
      self.funcTable[delegateDefine.CreateBackPackSearch](text)
    end
  end,
  getSearchEditInput = function(self)
    print("BackPackView.getSearchEditInput()")
    local text = getglobal("CreateBackpackFrameSearchEdit"):GetText()
    if text == "" or text == nil then
      ShowGameTips(GetS(21739))
      return
    end
    if string.len(text) > 45 then
      text = string.sub(text, 1, 45)
    end
    self:ShowSearchText(text)
    return text
  end,
  ShowSearchText = function(self, inputText)
    local uiName = "CreateBackpackFrameSearchContent"
    local ui_title1 = getglobal(uiName .. "Title1")
    local ui_title2 = getglobal(uiName .. "Title2")
    local ui_content = getglobal(uiName .. "SearchContent")
    PEC_Tools.SetUiTextSelfAdaptionWidth(ui_title1, GetS(21737, inputText))
    ui_title1:Show()
    ui_title2:Hide()
    ui_content:Hide()
  end,
  openSearchPanel = function()
    local ui_backpackContent = getglobal("CreateBackpackFrameContent")
    local ui_searchContent = getglobal("CreateBackpackFrameSearchContent")
    ui_backpackContent:Hide()
    ui_searchContent:Show()
    UpdateCreateBackpackLabelBtnState("")
  end,
  closeSearchPanel = function()
    local ui_backpackContent = getglobal("CreateBackpackFrameContent")
    local ui_searchContent = getglobal("CreateBackpackFrameSearchContent")
    if ui_backpackContent:IsShown() == false then
      ui_backpackContent:Show()
    end
    if ui_searchContent:IsShown() then
      ui_searchContent:Hide()
    end
  end,
  Show = function()
    local this = BackPackView
    if this.funcTable and this.funcTable[delegateDefine.ShowCreateBackPackSearchPanel] ~= nil then
      this.funcTable[delegateDefine.ShowCreateBackPackSearchPanel]()
    end
  end
}
BackPackData = {
  ItemNum = 0,
  ItemNameList = {},
  ItemDescList = {},
  ItemGetWayList = {},
  ItemNamePinyinList = {},
  ItemDescPinyinList = {},
  ItemNamePinyinInitialsList = {},
  ItemDescPinyinInitialsList = {},
  load = function()
    local this = BackPackData
    if isTest then
      this:loadFromDef()
      return
    end
    local data = container:load_from_file("search_backpack_" .. AccountManager:getUin())
    if data then
      print("\230\181\139\232\175\149\229\138\160\232\189\189\230\149\176\230\141\174")
      this.ItemNameList = data.ItemNameList or {}
      this.ItemDescList = data.ItemDescList or {}
      this.ItemGetWayList = data.ItemGetWayList or {}
      this.ItemNamePinyinList = data.ItemNamePinyinList or {}
      this.ItemDescPinyinList = data.ItemDescPinyinList or {}
      this.ItemNamePinyinInitialsList = data.ItemNamePinyinInitialsList or {}
      this.ItemDescPinyinInitialsList = data.ItemDescPinyinInitialsList or {}
      this.ItemNum = data.ItemNum or 0
      this.loadIncrementDef(this.ItemNameList)
    else
      this:loadFromDef()
    end
  end,
  save = function()
    local this = BackPackData
    local data = {}
    data.ItemNameList = this.ItemNameList or {}
    data.ItemDescList = this.ItemDescList or {}
    data.ItemGetWayList = this.ItemGetWayList or {}
    data.ItemNamePinyinList = this.ItemNamePinyinList or {}
    data.ItemDescPinyinList = this.ItemDescPinyinList or {}
    data.ItemNamePinyinInitialsList = this.ItemNamePinyinInitialsList or {}
    data.ItemDescPinyinInitialsList = this.ItemDescPinyinInitialsList or {}
    data.ItemNum = this.ItemNum
    return container:save_to_file("search_backpack_" .. AccountManager:getUin(), data)
  end,
  loadFromDef = function(self)
    local descData = {}
    local this = BackPackData
    local n = ItemDefCsv:getNum()
    for i = 1, n do
      local itemDef = ItemDefCsv:get(i - 1)
      if itemDef and string.find(itemDef.Name, "\230\184\184\230\136\143\231\137\136\230\156\172\232\191\135\228\189\142") == nil and itemDef.CreateType > 0 and check_item_can_load(itemDef) then
        this.ItemNameList[itemDef.ID] = itemDef.Name
        this.ItemDescList[itemDef.ID] = itemDef.Desc
        this.ItemGetWayList[itemDef.ID] = itemDef.GetWay
        if (get_game_lang() == 0 or get_game_lang() == 2) and closePinyinSearch == false then
          this.ItemNamePinyinList[itemDef.ID], this.ItemNamePinyinInitialsList[itemDef.ID] = SearchAlgorithm.chineseToPinyin(itemDef.Name)
          this.ItemDescPinyinList[itemDef.ID], this.ItemDescPinyinInitialsList[itemDef.ID] = SearchAlgorithm.chineseToPinyin(itemDef.Desc)
        end
      end
    end
    local foldersNum = ResourceCenter:getResClassNum(MAP_LIB, CUSTOM_MODEL_TYPE)
    for i = 1, foldersNum do
      local data = ResourceCenter:getClassInfo(MAP_LIB, i - 1, CUSTOM_MODEL_TYPE)
      local resNum = data:getModelNum()
      for j = 1, resNum do
        local fileName = data:getModelName(j - 1)
        local ID = GetResourceModelGridClientID(fileName, MAP_MODEL_CLASS, CUSTOM_MODEL_TYPE, i - 1, false)
        local itemDef = ItemDefCsv:get(ID)
        if itemDef then
          this.ItemNameList[itemDef.ID] = itemDef.Name
          this.ItemDescList[itemDef.ID] = itemDef.Desc
          this.ItemGetWayList[itemDef.ID] = itemDef.GetWay
          this.ItemNamePinyinList[itemDef.ID], this.ItemNamePinyinInitialsList[itemDef.ID] = SearchAlgorithm.chineseToPinyin(itemDef.Name)
          this.ItemDescPinyinList[itemDef.ID], this.ItemDescPinyinInitialsList[itemDef.ID] = SearchAlgorithm.chineseToPinyin(itemDef.Desc)
        end
      end
    end
    self.ItemNum = n
  end,
  loadIncrementDef = function(compareList)
    print("BackPackData.loadIncrementDef()")
    if compareList == nil or next(compareList) == nil then
      return
    end
    local this = BackPackData
    local n = ItemDefCsv:getNum()
    for i = 1, n do
      local itemDef = ItemDefCsv:get(i - 1)
      if itemDef and string.find(itemDef.Name, "\230\184\184\230\136\143\231\137\136\230\156\172\232\191\135\228\189\142") == nil and itemDef.CreateType > 0 then
        this.ItemNameList[itemDef.ID] = itemDef.Name
        this.ItemDescList[itemDef.ID] = itemDef.Desc
        this.ItemGetWayList[itemDef.ID] = itemDef.GetWay
        this.ItemNamePinyinList[itemDef.ID], this.ItemNamePinyinInitialsList[itemDef.ID] = SearchAlgorithm.chineseToPinyin(itemDef.Name)
        this.ItemDescPinyinList[itemDef.ID], this.ItemDescPinyinInitialsList[itemDef.ID] = SearchAlgorithm.chineseToPinyin(itemDef.Desc)
      end
    end
    local foldersNum = ResourceCenter:getResClassNum(MAP_MODEL_CLASS, CUSTOM_MODEL_TYPE)
    for i = 1, foldersNum do
      local data = ResourceCenter:getClassInfo(MAP_LIB, i - 1, CUSTOM_MODEL_TYPE)
      local resNum = data:getModelNum()
      for j = 1, resNum do
        local fileName = data:getModelName(j - 1)
        local ID = GetResourceModelGridClientID(fileName, MAP_MODEL_CLASS, CUSTOM_MODEL_TYPE, i - 1, false)
        local itemDef = ItemDefCsv:get(ID)
        this.ItemNameList[itemDef.ID] = itemDef.Name
        this.ItemDescList[itemDef.ID] = itemDef.Desc
        this.ItemGetWayList[itemDef.ID] = itemDef.GetWay
        this.ItemNamePinyinList[itemDef.ID], this.ItemNamePinyinInitialsList[itemDef.ID] = SearchAlgorithm.chineseToPinyin(itemDef.Name)
        this.ItemDescPinyinList[itemDef.ID], this.ItemDescPinyinInitialsList[itemDef.ID] = SearchAlgorithm.chineseToPinyin(itemDef.Desc)
      end
    end
  end,
  reset = function()
    print("BackPackData.reset()")
    local this = BackPackData
    this.ItemNum = 0
    this.ItemNameList = {}
    this.ItemDescList = {}
    this.ItemGetWayList = {}
    this.ItemNamePinyinList = {}
    this.ItemDescPinyinList = {}
    this.ItemNamePinyinInitialsList = {}
    this.ItemDescPinyinInitialsList = {}
  end,
  NeedLoadDef = function()
    local this = BackPackData
    if next(this.ItemNameList) == nil and next(this.ItemDescList) == nil and next(this.ItemGetWayList) == nil then
      return true
    else
      return false
    end
  end
}
StashView = {
  funcTable = {},
  isShowNoItemTips = false,
  Show = function()
    local this = StashView
    if this.funcTable and this.funcTable[delegateDefine.ShowStoreFrameStashSearchPanel] ~= nil then
      this.funcTable[delegateDefine.ShowStoreFrameStashSearchPanel]()
    end
    getglobal("StoreFrameStashSearchEdit"):Clear()
  end,
  searchFocusLost = function()
    local this = StashView
    if GetClientInfo():isMobile() == false then
      return
    end
    local text = this.getSearchEditInput()
    if text == nil or text == "" then
      return
    end
    this.openSearchPanel()
    if this.funcTable and this.funcTable[delegateDefine.StoreFrameStashSearch] ~= nil then
      this.funcTable[delegateDefine.StoreFrameStashSearch](text)
    end
  end,
  searchEnterPressed = function()
    local this = StashView
    UIFrameMgr:setCurEditBox(nil)
    local text = this.getSearchEditInput()
    if text == nil or text == "" then
      return
    end
    this.openSearchPanel()
    if this.funcTable and this.funcTable[delegateDefine.StoreFrameStashSearch] ~= nil then
      this.funcTable[delegateDefine.StoreFrameStashSearch](text)
    end
  end,
  getSearchEditInput = function()
    local this = StashView
    local text = getglobal("StoreFrameStashSearchEdit"):GetText()
    if text == nil or text == "" then
      ShowGameTips(GetS(21739))
      return
    end
    if string.len(text) > 45 then
      text = string.sub(text, 1, 45)
    end
    this.ShowSearchText(text)
    return text
  end,
  openSearchPanel = function()
    local this = StashView
    local uiName = "StoreFrameStash"
    local ui_searchContent = getglobal(uiName .. "SearchContent")
    local ui_stashBox = getglobal("StashBox")
    local ui_noItemIcon = getglobal(uiName .. "NoItemIcon")
    local ui_noItemTips = getglobal(uiName .. "NoItemTips")
    if ui_noItemIcon:IsShown() and ui_noItemTips:IsShown() then
      this.isShowNoItemTips = true
      ui_noItemTips:Hide()
      ui_noItemIcon:Hide()
    end
    ui_searchContent:Show()
    ui_stashBox:SetPoint("top", "StoreFrameStashChenDi", "top", 0, 47)
    ui_stashBox:SetHeight(385)
  end,
  closeSearchPanel = function(isCloseBtn)
    local this = StashView
    local uiName = "StoreFrameStash"
    local ui_searchContent = getglobal(uiName .. "SearchContent")
    local ui_stashBox = getglobal("StashBox")
    local ui_noItemIcon = getglobal(uiName .. "NoItemIcon")
    local ui_noItemTips = getglobal(uiName .. "NoItemTips")
    ui_searchContent:Hide()
    ui_stashBox:SetPoint("top", "StoreFrameStashChenDi", "top", 0, 12)
    ui_stashBox:SetHeight(510)
    this.ShowNoneItem(false)
    if this.isShowNoItemTips == true then
      this.isShowNoItemTips = false
      ui_noItemIcon:Show()
      ui_noItemTips:Show()
    end
    if isCloseBtn == nil or isCloseBtn == false then
      return
    end
    if this.funcTable and this.funcTable[delegateDefine.HideStoreFrameStashSearchPanel] ~= nil then
      this.funcTable[delegateDefine.HideStoreFrameStashSearchPanel]()
    end
  end,
  ShowSearchText = function(inputText)
    local uiName = "StoreFrameStashSearchContent"
    local ui_title1 = getglobal(uiName .. "Title1")
    local ui_title2 = getglobal(uiName .. "Title2")
    local ui_content = getglobal(uiName .. "SearchContent")
    local text
    text = ui_title1:GetText()
    PEC_Tools.SetUiTextSelfAdaptionWidth(ui_title1, GetS(21737, inputText))
    ui_title2:Hide()
    ui_content:Hide()
  end,
  ShowNoneItem = function(isShow)
    local ui_StashBox = getglobal("StashBox")
    local ui_nullPic = getglobal("StoreFrameStashSearchContentNull")
    local ui_nullPicTitle = getglobal("StoreFrameStashSearchContentNullTitle")
    if isShow == false then
      ui_StashBox:Show()
      ui_nullPic:Hide()
      ui_nullPicTitle:Hide()
    else
      ui_StashBox:Hide()
      ui_nullPicTitle:Show()
      ui_nullPic:Show()
    end
  end,
  SetStashBoxPanelSizeByNum = function(num)
    local ui_panel = getglobal("StashBoxPlane")
    if num <= 6 then
      ui_panel:SetHeight(380)
    else
      local row = math.ceil(num / 2)
      ui_panel:SetHeight(133 * row)
    end
  end
}
StashData = {
  ItemNum = 0,
  ItemNameList = {},
  ItemDescList = {},
  ItemNamePinyinList = {},
  ItemDescPinyinList = {},
  ItemNamePinyinInitialsList = {},
  ItemDescPinyinInitialsList = {},
  AccountItemList = {},
  loadFromDef = function()
    local this = StashData
    local num = AccountManager:getAccountData():getBagSize()
    for i = 1, num do
      local accountItem = AccountManager:getAccountData():getAccountItem(i - 1)
      if accountItem ~= nil then
        local itemDef = ItemDefCsv:get(accountItem.itemId)
        if itemDef ~= nil and accountItem.num > 0 and itemDef.ID ~= 10001 and check_item_can_load(itemDef) then
          this.AccountItemList[accountItem.itemId] = accountItem
          this.ItemNameList[itemDef.ID] = itemDef.Name
          this.ItemDescList[itemDef.ID] = itemDef.Desc
          if (get_game_lang() == 0 or get_game_lang() == 2) and closePinyinSearch == false then
            this.ItemNamePinyinList[itemDef.ID], this.ItemNamePinyinInitialsList[itemDef.ID] = SearchAlgorithm.chineseToPinyin(itemDef.Name)
            this.ItemDescPinyinList[itemDef.ID], this.ItemDescPinyinInitialsList[itemDef.ID] = SearchAlgorithm.chineseToPinyin(itemDef.Desc)
          end
        end
      end
    end
  end,
  UseStashItem = function(item_def)
    local this = StashData
    this.reset()
    this.loadFromDef()
  end,
  getAccountItemByIdList = function(idList)
    local this = StashData
    if idList == nil or type(idList) ~= "table" or next(idList) == nil then
      return
    end
    local accountItemList = {}
    for k, v in pairs(idList) do
      local accountItem = this.AccountItemList[v]
      if accountItem then
        table.insert(accountItemList, accountItem)
      end
    end
    return accountItemList
  end,
  reset = function()
    local this = StashData
    this.ItemNum = 0
    this.ItemNameList = {}
    this.ItemDescList = {}
    this.ItemNamePinyinList = {}
    this.ItemDescPinyinList = {}
    this.ItemNamePinyinInitialsList = {}
    this.ItemDescPinyinInitialsList = {}
    this.AccountItemList = {}
    getglobal("StoreFrameStashSearchEdit"):Clear()
  end,
  NeedLoadDef = function()
    local this = StashData
    if next(this.ItemNameList) == nil and next(this.ItemDescList) == nil then
      return true
    else
      return false
    end
  end
}
SearchAlgorithm = {
  t_pyValue = {
    "a",
    "ai",
    "an",
    "ang",
    "ao",
    "ba",
    "bai",
    "ban",
    "bang",
    "bao",
    "bei",
    "ben",
    "beng",
    "bi",
    "bian",
    "biao",
    "bie",
    "bin",
    "bing",
    "bo",
    "bu",
    "ca",
    "cai",
    "can",
    "cang",
    "cao",
    "ce",
    "cen",
    "ceng",
    "cha",
    "chai",
    "chan",
    "chang",
    "chao",
    "che",
    "chen",
    "cheng",
    "chi",
    "chong",
    "chou",
    "chu",
    "chuai",
    "chuan",
    "chuang",
    "chui",
    "chun",
    "chuo",
    "ci",
    "cong",
    "cou",
    "cu",
    "cuan",
    "cui",
    "cun",
    "cuo",
    "da",
    "dai",
    "dan",
    "dang",
    "dao",
    "de",
    "dei",
    "deng",
    "di",
    "dia",
    "dian",
    "diao",
    "die",
    "ding",
    "diu",
    "dong",
    "dou",
    "du",
    "duan",
    "dui",
    "dun",
    "duo",
    "e",
    "ei",
    "en",
    "er",
    "fa",
    "fan",
    "fang",
    "fei",
    "fen",
    "feng",
    "fo",
    "fou",
    "fu",
    "ga",
    "gai",
    "gan",
    "gang",
    "gao",
    "ge",
    "gei",
    "gen",
    "geng",
    "gong",
    "gou",
    "gu",
    "gua",
    "guai",
    "guan",
    "guang",
    "gui",
    "gun",
    "guo",
    "ha",
    "hai",
    "han",
    "hang",
    "hao",
    "he",
    "hei",
    "hen",
    "heng",
    "hng",
    "hong",
    "hou",
    "hu",
    "hua",
    "huai",
    "huan",
    "huang",
    "hui",
    "hun",
    "huo",
    "ji",
    "jia",
    "jian",
    "jiang",
    "jiao",
    "jie",
    "jin",
    "jing",
    "jiong",
    "jiu",
    "ju",
    "juan",
    "jue",
    "jun",
    "ka",
    "kai",
    "kan",
    "kang",
    "kao",
    "ke",
    "ken",
    "keng",
    "kong",
    "kou",
    "ku",
    "kua",
    "kuai",
    "kuan",
    "kuang",
    "kui",
    "kun",
    "kuo",
    "la",
    "lai",
    "lan",
    "lang",
    "lao",
    "le",
    "lei",
    "leng",
    "li",
    "lia",
    "lian",
    "liang",
    "liao",
    "lie",
    "lin",
    "ling",
    "liu",
    "lo",
    "long",
    "lou",
    "lu",
    "luan",
    "lun",
    "luo",
    "lue",
    "lv",
    "m",
    "ma",
    "mai",
    "man",
    "mang",
    "mao",
    "me",
    "mei",
    "men",
    "meng",
    "mi",
    "mian",
    "miao",
    "mie",
    "min",
    "ming",
    "miu",
    "mo",
    "mou",
    "mu",
    "n",
    "na",
    "nai",
    "nan",
    "nang",
    "nao",
    "ne",
    "nei",
    "nen",
    "neng",
    "ng",
    "ni",
    "nian",
    "niang",
    "niao",
    "nie",
    "nin",
    "ning",
    "niu",
    "nong",
    "nou",
    "nu",
    "nuan",
    "nuo",
    "nue",
    "nv",
    "o",
    "ou",
    "pa",
    "pai",
    "pan",
    "pang",
    "pao",
    "pei",
    "pen",
    "peng",
    "pi",
    "pian",
    "piao",
    "pie",
    "pin",
    "ping",
    "po",
    "pou",
    "pu",
    "qi",
    "qia",
    "qian",
    "qiang",
    "qiao",
    "qie",
    "qin",
    "qing",
    "qiong",
    "qiu",
    "qu",
    "quan",
    "que",
    "qun",
    "ran",
    "rang",
    "rao",
    "re",
    "ren",
    "reng",
    "ri",
    "rong",
    "rou",
    "ru",
    "ruan",
    "rui",
    "run",
    "ruo",
    "sa",
    "sai",
    "san",
    "sang",
    "sao",
    "se",
    "sen",
    "seng",
    "sha",
    "shai",
    "shan",
    "shang",
    "shao",
    "she",
    "shei",
    "shen",
    "sheng",
    "shi",
    "shou",
    "shu",
    "shua",
    "shuai",
    "shuan",
    "shuang",
    "shui",
    "shun",
    "shuo",
    "si",
    "song",
    "sou",
    "su",
    "suan",
    "sui",
    "sun",
    "suo",
    "ta",
    "tai",
    "tan",
    "tang",
    "tao",
    "te",
    "tei",
    "teng",
    "ti",
    "tian",
    "tiao",
    "tie",
    "ting",
    "tong",
    "tou",
    "tu",
    "tuan",
    "tui",
    "tun",
    "tuo",
    "wa",
    "wai",
    "wan",
    "wang",
    "wei",
    "wen",
    "weng",
    "wo",
    "wu",
    "xi",
    "xia",
    "xian",
    "xiang",
    "xiao",
    "xie",
    "xin",
    "xing",
    "xiong",
    "xiu",
    "xu",
    "xuan",
    "xue",
    "xun",
    "ya",
    "yan",
    "yang",
    "yao",
    "ye",
    "yi",
    "yin",
    "ying",
    "yo",
    "yong",
    "you",
    "yu",
    "yuan",
    "yue",
    "yun",
    "za",
    "zai",
    "zan",
    "zang",
    "zao",
    "ze",
    "zei",
    "zen",
    "zeng",
    "zha",
    "zhai",
    "zhan",
    "zhang",
    "zhao",
    "zhe",
    "zhei",
    "zhen",
    "zheng",
    "zhi",
    "zhong",
    "zhou",
    "zhu",
    "zhua",
    "zhuai",
    "zhuan",
    "zhuang",
    "zhui",
    "zhun",
    "zhuo",
    "zi",
    "zong",
    "zou",
    "zu",
    "zuan",
    "zui",
    "zun",
    "zuo"
  },
  t_pyStr = {
    "\233\152\191\229\149\138\229\145\181\232\133\140\229\144\150\233\148\149\229\149\138\229\145\181\229\151\132\229\149\138\229\145\181\229\149\138\229\145\181\233\152\191\229\149\138\229\145\181",
    "\229\147\128\230\140\168\229\159\131\229\148\137\229\147\142\230\141\177\233\148\191\230\140\168\231\153\140\231\154\145\230\141\177\231\159\174\229\147\142\232\148\188\233\156\173\229\151\179\231\136\177\231\162\141\232\137\190\229\148\137\229\147\142\233\154\152\230\154\167\229\151\179\231\145\183\229\151\140\229\171\146\231\160\185",
    "\229\174\137\232\176\153\233\158\141\230\176\168\229\186\181\230\161\137\233\185\140\229\185\191\229\142\130\228\191\186\233\147\181\230\143\158\229\159\175\230\161\136\230\140\137\230\154\151\229\178\184\233\187\175\232\131\186\231\138\180",
    "\232\130\174\230\152\130\231\155\142",
    "\231\134\172\229\135\185\231\134\172\230\149\150\229\154\163\229\151\183\233\143\150\233\179\140\231\191\177\231\141\146\232\129\177\232\158\175\229\187\146\233\129\168\232\162\132\230\139\151\229\170\170\229\165\165\230\190\179\229\130\178\230\135\138\229\157\179\230\139\151\233\170\156\229\178\153\233\143\138",
    "\229\133\171\229\144\167\229\183\180\229\143\173\232\138\173\230\137\146\231\150\164\231\172\134\231\178\145\229\178\156\230\141\140\229\133\171\230\139\148\232\183\139\232\140\135\232\143\157\233\173\131\230\138\138\233\157\182\233\146\175\230\138\138\231\136\184\231\189\162\233\156\184\229\157\157\232\128\153\231\129\158\233\178\133\229\144\167\231\189\162",
    "\230\142\176\231\153\189\231\153\190\230\145\134\228\188\175\230\159\143\228\189\176\230\141\173\232\180\165\230\139\156\229\145\151\231\168\151",
    "\232\136\172\231\143\173\230\144\172\230\150\145\233\162\129\230\137\179\231\152\162\231\153\141\231\137\136\230\157\191\233\152\170\229\157\130\233\146\163\232\136\168\229\138\158\229\141\138\228\188\180\230\137\174\231\147\163\230\139\140\231\187\138",
    "\229\184\174\233\130\166\230\181\156\230\162\134\232\134\128\230\166\156\231\187\145\230\163\146\232\134\128\229\130\141\231\163\133\232\176\164\233\149\145\232\154\140\232\146\161",
    "\229\140\133\232\131\158\231\130\174\229\137\165\232\164\146\232\139\158\229\173\162\231\133\178\233\190\133\232\150\132\233\155\185\228\191\157\229\174\157\233\165\177\229\160\161\232\145\134\232\164\147\233\184\168\230\138\165\230\154\180\230\138\177\231\136\134\233\178\141\230\155\157\229\136\168\231\128\145\232\177\185\232\182\181",
    "\232\131\140\230\130\178\230\157\175\231\162\145\229\141\145\233\153\130\229\159\164\232\144\134\233\185\142\229\140\151\232\162\171\229\164\135\232\131\140\232\190\136\229\128\141\232\180\157\232\147\147\230\131\171\230\130\150\231\139\136\231\132\153\233\130\182\233\146\161\229\173\155\231\162\154\232\164\153\233\144\190\233\158\180\232\135\130\229\145\151",
    "\229\165\148\232\180\178\233\148\155\230\156\172\232\139\175\231\149\154\229\165\148\231\172\168\229\164\175\229\157\140",
    "\229\180\169\231\187\183\229\152\163\231\148\173\231\187\183\231\187\183\232\185\166\232\191\184\231\148\143\230\179\181\232\154\140",
    "\233\128\188\233\188\187\232\141\184\230\175\148\231\172\148\229\189\188\233\132\153\229\140\149\228\191\190\229\166\163\229\144\161\231\167\149\232\136\173\229\191\133\230\175\149\229\184\129\231\167\152\233\129\191\233\151\173\229\163\129\232\135\130\229\188\138\232\190\159\231\162\167\230\139\130\230\175\153\232\148\189\229\186\135\231\146\167\230\149\157\230\179\140\233\153\155\229\188\188\231\175\166\229\169\162\230\132\142\231\151\185\233\147\139\232\163\168\230\191\158\233\171\128\229\186\179\230\175\150\230\187\151\232\147\150\229\159\164\232\138\152\229\172\150\232\141\156\232\180\178\231\149\128\232\144\134\232\150\156\231\173\154\231\174\133\229\147\148\232\165\158\232\183\184\231\139\180",
    "\231\188\150\232\190\185\233\158\173\231\160\173\231\133\184\232\157\153\231\172\190\233\179\138\232\180\172\230\137\129\229\140\190\231\162\165\231\170\134\232\164\138\228\190\191\229\143\152\233\129\141\232\190\169\232\190\168\232\190\171\229\141\158\232\139\132\230\177\180\229\191\173\229\188\129\231\188\143\232\190\185",
    "\230\160\135\229\189\170\229\139\186\233\149\150\232\134\152\233\170\160\233\149\179\230\157\147\233\163\154\233\163\145\233\163\153\231\152\173\233\171\159\232\161\168\232\163\177\229\169\138\233\179\148",
    "\230\134\139\231\152\170\233\179\150\229\136\171\232\185\169\231\152\170\229\136\171",
    "\229\174\190\230\187\168\229\189\172\230\150\140\231\188\164\230\191\146\230\167\159\229\130\167\231\142\162\232\177\179\233\149\148\233\172\147\230\174\161\230\145\136\232\134\145\233\171\140",
    "\229\185\182\229\133\181\229\134\176\230\167\159\233\165\188\229\177\143\228\184\153\230\159\132\231\167\137\231\130\179\231\166\128\233\130\180\229\185\182\231\151\133\230\145\146",
    "\232\136\172\230\179\162\230\146\173\230\139\168\229\137\165\231\142\187\233\165\189\232\143\160\233\146\181\232\182\181\231\153\190\229\141\154\228\188\175\229\139\131\232\150\132\230\179\138\230\159\143\233\169\179\233\173\132\232\132\150\230\144\143\232\134\138\232\136\182\231\164\180\229\184\155\233\147\130\231\174\148\230\184\164\233\146\185\229\173\155\228\186\179\233\185\129\232\184\163\231\176\184\232\183\155\232\150\132\230\159\143\231\176\184\230\142\176\230\147\152\230\170\151\229\141\156\229\149\181",
    "\233\128\139\230\153\161\233\146\184\228\184\141\233\134\173\232\161\165\230\141\149\229\160\161\229\141\156\229\147\186\229\141\159\228\184\141\233\131\168\229\184\131\230\173\165\230\128\150\231\176\191\229\159\148\229\159\160\231\147\191\233\146\154",
    "\230\147\166\230\139\134\229\154\147\231\164\164",
    "\231\140\156\230\137\141\232\180\162\230\157\144\232\163\129\233\135\135\229\189\169\232\184\169\231\157\172\233\135\135\232\143\156\232\148\161",
    "\229\143\130\233\164\144\233\170\150\230\174\139\230\131\173\232\154\149\230\131\168\233\187\170\230\131\168\231\129\191\230\142\186\231\146\168\229\173\177\231\178\178",
    "\232\139\141\228\187\147\230\178\167\232\136\177\228\188\167\232\151\143",
    "\230\147\141\231\179\153\230\155\185\230\167\189\229\152\136\230\188\149\232\158\172\232\137\154\232\141\137",
    "\231\173\150\230\181\139\228\190\167\229\142\149\229\134\140\230\129\187",
    "\229\143\130\229\178\145\230\182\148",
    "\229\153\140\229\177\130\232\185\173",
    "\229\183\174\230\143\146\229\143\137\231\162\180\229\150\179\229\154\147\230\157\136\233\166\135\233\148\184\230\159\165\229\175\159\232\140\182\229\143\137\232\140\172\231\162\180\230\165\130\231\140\185\230\144\189\230\167\142\230\170\171\229\143\137\232\161\169\233\149\178\229\183\174\229\136\185\229\143\137\232\175\167\229\178\148\232\161\169\230\157\136\230\177\138\229\167\185",
    "\229\183\174\230\139\134\233\146\151\230\159\180\232\177\186\228\190\170\232\153\191\231\152\165",
    "\230\144\128\230\142\186\232\167\135\229\141\149\231\188\160\231\166\133\232\157\137\233\166\139\230\189\186\232\159\190\229\169\181\232\176\151\229\187\155\229\173\177\233\149\161\230\190\182\232\186\148\228\186\167\233\147\178\233\152\144\232\176\132\229\134\129\232\146\135\233\170\163\233\162\164\229\191\143\231\190\188",
    "\230\152\140\229\168\188\231\140\150\228\188\165\233\152\138\232\143\150\233\178\179\233\149\191\229\156\186\229\184\184\229\176\157\232\130\160\229\129\191\229\128\152\232\163\179\229\171\166\229\190\156\232\139\140\229\156\186\229\142\130\230\149\158\230\176\133\230\152\182\230\131\157\229\148\177\231\149\133\229\128\161\230\128\133\233\172\175",
    "\232\182\133\230\138\132\229\144\181\233\146\158\231\187\176\229\137\191\231\132\175\230\128\138\230\156\157\230\189\174\229\152\178\229\183\162\230\153\129\231\130\146\229\144\181\232\128\150",
    "\232\189\166\231\160\151\229\176\186\230\137\175\229\189\187\230\146\164\230\190\136\230\142\163\229\157\188",
    "\233\131\180\231\144\155\229\151\148\230\138\187\233\153\136\230\178\137\230\153\168\230\178\136\229\176\152\232\135\163\232\190\176\230\169\153\229\191\177\232\176\140\229\174\184\231\162\156\231\167\176\232\182\129\232\161\172\231\167\164\232\176\182\230\166\135\233\190\128\228\188\167",
    "\231\167\176\230\146\145\231\167\164\231\158\160\229\153\140\233\147\155\230\159\189\232\155\143\230\136\144\229\159\142\231\168\139\230\137\191\232\175\154\231\155\155\228\185\152\229\145\136\230\131\169\230\190\132\230\169\153\228\184\158\229\159\149\230\158\168\229\161\141\233\147\150\232\163\142\233\133\178\233\128\158\233\170\139\232\163\142\231\167\176\231\167\164",
    "\229\144\131\231\151\180\229\147\167\229\151\164\232\154\169\231\172\158\233\184\177\229\170\184\232\158\173\231\156\181\233\173\145\230\140\129\232\191\159\230\177\160\233\169\176\229\140\153\229\188\155\232\184\159\229\162\128\232\140\140\231\175\170\229\157\187\229\176\186\233\189\191\232\128\187\228\190\136\232\164\171\232\177\137\232\181\164\230\150\165\231\191\133\229\149\187\231\130\189\230\149\149\229\143\177\233\165\172\229\130\186\229\189\179\231\152\155",
    "\229\134\178\229\133\133\230\182\140\230\134\167\229\191\161\232\137\159\232\136\130\232\140\186\229\180\135\232\153\171\229\174\160\229\134\178\233\147\179",
    "\230\138\189\231\152\179\230\132\129\228\187\135\231\173\185\233\133\172\231\187\184\232\184\140\230\131\134\231\149\180\231\168\160\229\184\177\228\191\166\233\155\160\228\184\145\231\158\133\232\135\173",
    "\229\135\186\229\136\157\230\168\151\233\153\164\229\142\168\232\186\135\230\169\177\233\155\143\233\148\132\232\156\141\229\136\141\230\187\129\232\185\176\229\164\132\230\165\154\229\130\168\231\161\128\230\157\181\232\164\154\230\165\174\229\164\132\232\167\166\231\149\156\231\159\151\230\128\181\230\144\144\231\187\140\233\187\156\228\186\141\230\134\183",
    "\230\143\163\230\144\139\230\143\163\230\143\163\229\149\156\232\184\185\229\152\172\232\134\170",
    "\231\169\191\229\183\157\229\183\155\230\176\154\228\188\160\232\136\185\233\129\132\230\164\189\232\136\161\229\150\152\232\136\155\228\184\178\233\146\143",
    "\229\136\155\231\170\151\231\150\174\229\186\138\229\185\162\233\151\175\229\136\155\230\128\134",
    "\229\144\185\231\130\138\229\158\130\233\148\164\230\141\182\233\153\178\230\164\142\230\167\140\230\163\176",
    "\230\152\165\230\164\191\232\157\189\231\186\175\229\148\135\233\134\135\230\183\179\233\185\145\232\142\188\232\160\162",
    "\230\136\179\232\184\148\231\187\176\229\149\156\232\190\141\233\190\138",
    "\229\183\174\229\136\186\231\150\181\229\145\178\232\175\141\232\190\158\230\133\136\231\163\129\231\147\183\229\133\185\232\140\168\233\155\140\231\165\160\232\140\136\233\185\154\231\179\141\230\173\164\230\172\161\229\136\186\232\181\144\228\188\186",
    "\228\187\142\229\140\134\232\129\170\232\145\177\229\155\177\232\139\129\233\170\162\231\146\129\230\158\158\228\187\142\228\184\155\231\144\174\230\183\153",
    "\229\135\145\230\165\177\232\190\143\232\133\160",
    "\231\178\151\229\190\130\230\174\130\228\191\131\231\176\135\233\134\139\229\141\146\231\140\157\232\185\180\232\185\153\232\148\159\233\133\162",
    "\232\185\191\230\146\186\230\177\134\233\149\169\230\148\146\231\170\156\231\175\161\231\136\168",
    "\232\161\176\229\130\172\230\145\167\229\180\148\233\154\185\230\166\177\231\146\128\232\132\134\231\178\185\232\144\131\231\191\160\231\152\129\230\130\180\230\183\172\230\175\179\229\149\144",
    "\230\157\145\231\154\180\229\173\152\232\185\178\229\191\150\229\175\184",
    "\230\144\147\230\146\174\231\163\139\232\185\137\229\181\175\231\159\172\231\151\164\231\152\165\233\185\190\230\146\174\232\132\158\233\148\153\230\142\170\230\140\171\229\142\157\233\148\137",
    "\231\173\148\230\144\173\229\151\146\232\128\183\232\164\161\229\147\146\230\137\147\232\190\190\231\173\148\231\152\169\230\178\147\233\158\145\230\128\155\231\172\170\233\157\188\229\166\178\230\137\147\229\164\167\229\161\148\231\150\184",
    "\229\190\133\229\145\134\229\145\148\233\128\174\230\173\185\229\130\163\229\164\167\228\187\163\229\184\166\229\190\133\230\136\180\232\162\139\232\180\183\233\128\174\230\174\134\233\187\155\230\128\160\231\142\179\229\178\177\232\191\168\233\170\128\231\187\144\229\159\173\231\148\153",
    "\229\141\149\230\139\133\228\184\185\232\128\189\231\156\136\230\174\154\231\174\170\229\132\139\231\152\133\232\129\131\233\131\184\230\139\133\232\131\134\230\142\184\232\181\149\231\150\184\231\152\133\228\189\134\230\139\133\229\188\185\230\183\161\230\151\166\232\155\139\232\175\158\230\131\174\229\149\150\230\190\185\230\176\174\232\144\143\231\152\133",
    "\229\189\147\232\163\134\233\147\155\229\133\154\230\140\161\232\176\160\229\189\147\232\141\161\230\161\163\230\140\161\229\174\149\232\143\170\229\135\188\231\160\128",
    "\229\136\128\229\143\168\229\191\137\230\176\152\229\143\168\229\175\188\229\128\146\229\178\155\232\185\136\230\141\163\231\165\183\229\136\176\233\129\147\229\128\146\230\130\188\231\155\151\231\168\187\231\132\152\229\184\177\231\186\155",
    "\229\190\151\229\190\183\233\148\157\231\154\132\229\190\151\229\186\149",
    "\229\190\151",
    "\231\153\187\231\129\175\232\185\172\229\153\148\231\176\166\231\173\137\230\136\165\233\130\147\229\135\179\231\158\170\230\190\132\232\185\172\231\163\180\233\149\171\229\182\157",
    "\230\143\144\228\189\142\230\187\180\229\160\164\229\152\128\230\176\144\233\149\157\231\190\157\231\154\132\230\149\140\232\191\170\231\172\155\230\182\164\229\152\128\231\139\132\229\171\161\231\191\159\232\141\187\231\177\180\232\167\140\233\149\157\229\186\149\230\138\181\232\175\139\233\130\184\231\160\165\229\157\187\230\159\162\230\176\144\233\170\182\231\154\132\229\156\176\231\172\172\229\184\157\229\188\159\233\128\146\232\146\130\231\188\148\232\176\155\231\157\135\230\163\163\229\168\163\231\162\178\231\187\168",
    "\229\151\178",
    "\233\162\160\230\187\135\230\142\130\231\153\171\229\183\133\231\130\185\229\133\184\231\162\152\232\184\174\228\184\182\231\148\181\229\186\151\231\148\184\230\183\128\229\158\171\230\174\191\229\165\160\230\131\166\228\189\131\231\142\183\231\176\159\229\157\171\233\157\155\233\146\191\231\153\156\233\152\189",
    "\233\155\149\229\136\129\229\135\139\229\143\188\232\178\130\231\162\137\233\178\183\233\184\159\232\176\131\230\142\137\229\144\138\233\146\147\233\147\171\233\147\158",
    "\231\136\185\232\183\140\232\184\174\229\143\160\232\191\173\231\162\159\232\176\141\232\157\182\229\150\139\228\189\154\231\137\146\232\128\139\232\185\128\229\160\158\231\147\158\230\143\178\229\158\164\233\178\189",
    "\228\184\129\231\155\175\233\146\137\229\143\174\231\148\186\233\133\138\231\150\148\228\187\131\232\128\181\231\142\142\233\161\182\233\188\142\233\133\138\229\174\154\232\174\162\233\146\137\233\147\164\232\133\154\233\148\173\231\162\135\229\149\182",
    "\228\184\162\233\147\165",
    "\228\184\156\229\134\172\229\146\154\229\178\189\230\176\161\233\184\171\230\135\130\232\145\163\231\161\144\229\138\168\230\180\158\229\134\187\230\160\139\230\129\171\228\190\151\229\158\140\229\179\146\232\131\168\232\131\180\231\161\144",
    "\233\131\189\229\133\156\232\148\184\231\175\188\230\150\151\230\138\150\233\153\161\232\154\170\232\175\187\230\150\151\232\177\134\233\128\151\231\170\166\231\151\152",
    "\233\131\189\231\157\163\229\152\159\232\175\187\231\139\172\233\161\191\230\175\146\230\184\142\231\137\141\231\138\138\233\187\169\233\171\145\230\164\159\232\130\154\231\157\185\229\160\181\232\181\140\231\172\131\229\186\166\230\184\161\232\130\154\230\157\156\229\166\146\233\149\128\232\138\143\232\160\185",
    "\231\171\175\231\159\173\230\150\173\230\174\181\233\148\187\231\188\142\231\133\133\230\164\180\231\176\150",
    "\229\160\134\229\175\185\233\152\159\229\133\145\230\149\166\231\162\147\230\134\157\230\128\188\233\149\166",
    "\229\144\168\230\149\166\232\185\178\229\162\169\231\164\133\233\149\166\231\155\185\232\182\184\233\161\191\231\155\190\233\146\157\231\130\150\233\129\129\230\178\140\229\155\164\231\160\152",
    "\229\164\154\229\146\132\229\147\134\230\142\135\232\163\176\229\186\166\229\164\186\232\184\177\233\147\142\230\156\181\232\186\178\229\158\155\229\147\154\231\188\141\232\136\181\229\160\149\232\183\186\229\137\129\230\131\176\229\158\155\233\169\174\230\178\178\230\159\129",
    "\233\152\191\229\169\128\229\177\153\233\162\157\228\191\132\229\147\166\233\185\133\229\168\165\229\179\168\232\155\190\232\174\185\232\142\170\233\148\135\230\129\182\230\129\182\233\165\191\230\137\188\230\132\149\233\129\143\229\153\169\229\145\131\229\142\132\233\132\130\232\189\173\233\162\154\233\179\132\232\176\148\233\148\183\232\144\188\232\133\173\229\158\169\233\185\151\232\139\138\233\152\143\229\145\131",
    "\232\175\182\232\175\182\232\175\182",
    "\230\129\169\232\146\189\230\145\129",
    "\232\128\140\229\132\191\233\184\184\233\178\149\229\176\148\232\128\179\232\191\169\233\165\181\230\180\177\231\143\165\233\147\146\228\186\140\232\180\176\228\189\180",
    "\229\143\145\231\189\154\228\185\143\228\188\144\233\152\128\231\173\143\229\158\161\230\179\149\231\160\157\229\143\145\231\143\144",
    "\231\191\187\231\149\170\229\184\134\232\151\169\229\185\161\232\149\131\229\135\161\231\131\166\231\185\129\230\179\155\230\168\138\232\149\131\231\135\148\231\159\190\232\152\169\233\146\146\232\185\175\229\143\141\232\191\148\233\165\173\231\138\175\232\140\131\232\180\169\230\179\155\230\162\181\231\149\136",
    "\230\150\185\232\138\179\229\166\168\229\157\138\233\130\161\230\158\139\233\146\171\230\136\191\233\152\178\229\166\168\229\157\138\232\130\170\233\178\130\232\174\191\228\187\191\231\186\186\229\189\183\232\136\171\230\148\190",
    "\233\157\158\233\163\158\229\149\161\232\143\178\230\137\137\233\156\143\229\166\131\231\187\175\232\156\154\233\178\177\232\130\165\232\133\147\230\183\157\232\143\178\229\140\170\232\175\189\230\150\144\232\156\154\231\191\161\230\130\177\231\175\154\230\166\167\232\180\185\229\186\159\230\178\184\232\130\186\229\144\160\231\151\177\231\139\146\233\149\132\232\138\190",
    "\229\136\134\231\186\183\230\176\155\232\138\172\229\144\169\233\133\154\231\142\162\229\157\159\231\132\154\230\177\190\230\163\188\233\188\162\231\178\137\229\136\134\228\187\189\229\165\139\230\132\164\231\178\170\229\191\191\229\129\190\231\128\181\233\178\188",
    "\233\163\142\229\176\129\228\184\176\229\179\176\231\150\175\233\148\139\232\156\130\230\158\171\231\131\189\233\133\134\232\145\145\230\178\163\231\160\156\233\128\162\231\188\157\229\134\175\232\174\189\229\148\170\229\165\137\231\188\157\229\135\164\228\191\184\232\145\145",
    "\228\189\155",
    "\229\144\166\231\188\182",
    "\229\164\171\232\130\164\230\149\183\229\173\181\229\145\139\231\168\131\233\186\184\232\182\186\232\183\151\229\164\171\230\156\141\231\166\143\228\189\155\229\185\133\228\188\143\231\172\166\230\181\174\230\137\182\229\188\151\230\139\130\232\162\177\228\191\152\232\138\153\229\173\154\229\140\144\232\190\144\230\182\170\230\176\159\230\161\180\232\156\137\232\139\187\232\140\175\232\142\169\232\143\148\229\185\158\230\128\171\232\137\180\233\131\155\231\187\130\231\187\139\229\135\171\231\165\147\231\160\169\233\187\187\231\189\152\231\168\131\232\154\168\232\138\190\232\157\160\229\186\156\231\136\182\232\133\144\230\138\154\232\190\133\231\148\171\228\191\175\230\150\167\232\132\175\233\135\156\232\133\145\230\139\138\230\187\143\233\187\188\230\156\141\229\164\141\231\136\182\232\180\159\229\137\175\229\175\140\228\187\152\229\166\135\233\153\132\232\181\180\232\133\185\232\166\134\232\181\139\229\130\133\231\188\154\229\146\144\233\152\156\232\174\163\233\169\184\232\181\153\233\166\165\232\157\174\233\178\139\233\179\134\229\146\144",
    "\229\164\185\229\146\150\229\152\142\232\131\179\228\188\189\230\151\174\229\152\142\229\153\182\232\189\167\229\176\156\233\146\134\229\152\142\229\176\149\229\176\172",
    "\232\175\165\232\181\133\229\158\147\233\153\148\230\148\185\230\166\130\231\155\150\228\184\144\233\146\153\232\138\165\230\186\137\230\136\164",
    "\229\185\178\231\148\152\232\130\157\230\157\134\229\176\180\228\185\190\231\171\191\229\157\169\232\139\183\230\159\145\230\179\148\231\159\184\231\150\179\233\133\144\230\132\159\230\149\162\232\181\182\230\157\134\230\169\132\231\167\134\230\147\128\230\190\137\229\185\178\232\181\163\230\183\166\231\187\128\230\151\176",
    "\229\136\154\233\146\162\231\186\178\231\188\184\230\137\155\230\157\160\229\134\136\232\130\155\231\189\161\230\184\175\229\178\151\233\146\162\230\157\160\230\136\134\231\173\187",
    "\233\171\152\231\179\149\232\134\143\231\154\139\231\190\148\231\157\190\231\175\153\230\167\148\231\168\191\230\144\158\232\151\129\230\167\129\231\188\159\233\149\144\230\157\178\229\145\138\232\134\143\232\175\176\233\131\156\233\148\134",
    "\230\173\140\230\160\188\229\147\165\230\136\136\229\137\178\232\131\179\230\144\129\231\150\153\229\146\175\233\184\189\229\177\185\228\187\161\229\156\170\231\186\165\232\162\188\233\157\169\230\160\188\233\154\148\232\145\155\233\152\129\232\131\179\230\144\129\232\155\164\229\151\157\233\170\188\233\162\140\230\144\191\232\134\136\233\149\137\229\161\165\233\172\178\228\184\170\229\144\132\229\144\136\231\155\150\232\145\155\229\147\191\232\136\184\228\184\170\229\144\132\233\147\172\231\161\140\232\153\188",
    "\231\187\153",
    "\230\160\185\232\183\159\229\147\143\232\137\174\228\186\152\232\137\174\232\140\155",
    "\230\155\180\232\128\149\229\186\154\231\190\185\232\181\147\232\128\191\233\162\136\230\162\151\229\147\189\233\178\160\229\159\130\231\187\160\230\155\180",
    "\229\183\165\229\133\172\229\133\177\228\190\155\229\138\159\230\148\187\229\174\171\230\129\173\232\186\172\233\190\154\229\188\147\232\130\177\232\154\163\232\167\165\229\183\169\230\139\177\230\177\158\231\143\153\229\133\177\228\190\155\232\180\161",
    "\229\143\165\230\178\159\229\139\190\233\146\169\231\175\157\228\189\157\230\158\184\231\188\145\233\158\178\231\139\151\232\139\159\229\178\163\230\158\184\231\172\177\229\164\159\232\180\173\230\158\132\229\139\190\232\167\143\229\158\162\232\175\159\229\170\190\233\129\152\229\189\128",
    "\229\167\145\233\170\168\229\173\164\228\188\176\232\190\156\229\146\149\229\145\177\231\174\141\230\178\189\232\143\135\232\189\177\233\184\170\230\175\130\232\143\176\232\155\132\233\133\164\232\167\154\233\170\168\229\143\164\232\130\161\233\188\147\233\170\168\232\176\183\232\180\190\230\177\169\232\155\138\230\175\130\233\185\132\231\137\175\232\135\140\232\175\130\231\158\189\231\189\159\233\146\180\229\152\143\232\155\132\233\185\152\230\149\133\233\161\190\229\155\186\228\188\176\233\155\135\233\148\162\230\162\143\231\137\191\229\180\174\231\151\188\233\178\180",
    "\230\139\172\231\147\156\229\136\174\229\145\177\230\160\157\232\131\141\233\184\185\229\175\161\229\145\177\229\137\144\230\140\130\232\164\130\229\141\166\232\175\150",
    "\228\185\150\230\142\180\230\139\144\230\128\170",
    "\229\133\179\232\167\130\229\174\152\229\134\160\230\163\186\231\159\156\232\142\158\229\128\140\231\186\182\233\179\143\231\174\161\233\166\134\232\142\158\232\167\130\230\131\175\229\134\160\232\180\175\231\189\144\231\129\140\230\142\188\231\155\165\230\182\171\233\185\179",
    "\229\133\137\229\146\163\232\131\177\230\161\132\229\185\191\231\138\183\233\128\155\230\161\132",
    "\232\167\132\229\189\146\231\145\176\233\190\159\231\161\133\233\151\186\231\154\136\229\130\128\229\156\173\229\166\171\233\178\145\233\172\188\232\189\168\232\175\161\231\153\184\229\140\166\229\186\139\229\174\132\230\153\183\231\176\139\232\180\181\230\161\130\232\183\170\230\159\156\229\136\189\231\130\148\229\136\191\230\161\167\231\130\133\233\179\156",
    "\230\187\154\233\178\167\232\161\174\231\187\178\231\163\153\232\190\138\230\163\141",
    "\232\191\135\233\148\133\233\131\173\230\182\161\232\129\146\232\157\136\229\180\158\229\159\154\229\145\153\229\155\189\229\184\188\230\142\180\233\166\152\232\153\162\230\158\156\232\163\185\231\140\147\230\164\129\232\156\190\232\191\135",
    "\229\147\136\233\147\170\232\153\190\232\155\164\229\147\136\229\147\136",
    "\229\152\191\229\146\179\229\151\168\232\191\152\229\173\169\233\170\184\230\181\183\232\131\178\233\134\162\229\174\179\228\186\165\233\170\135\230\176\166",
    "\233\133\163\230\134\168\233\161\184\233\188\190\232\154\182\229\144\171\229\175\146\230\177\151\233\159\169\230\182\181\229\135\189\230\153\151\231\132\147\233\130\175\233\130\151\229\150\138\231\189\149\233\152\154\230\177\137\230\177\151\230\134\190\231\191\176\230\146\188\230\151\177\230\141\141\230\130\141\231\128\154\231\132\138\233\162\148\232\143\161\230\146\150",
    "\229\164\175\232\136\170\229\144\173\230\157\173\231\187\151\231\143\169\233\162\131\229\183\183\230\178\134",
    "\232\146\191\232\150\133\229\154\134\229\143\183\230\175\171\232\177\170\229\154\142\229\163\149\232\178\137\229\151\165\230\191\160\232\154\157\229\165\189\233\131\157\229\165\189\229\143\183\230\181\169\232\128\151\231\154\147\230\152\138\231\129\143\233\149\144\233\162\162",
    "\229\150\157\229\145\181\232\175\131\229\151\172\229\146\140\228\189\149\229\144\136\230\178\179\230\160\184\231\155\146\231\166\190\232\141\183\233\152\130\230\182\184\233\152\150\232\178\137\230\155\183\233\162\140\229\138\190\232\143\143\231\155\141\231\186\165\232\154\181\231\191\174\229\146\140\228\189\149\229\150\157\232\181\171\229\144\147\232\180\186\232\141\183\233\185\164\229\163\145\232\164\144",
    "\233\187\145\229\152\191\229\151\168",
    "\231\151\149\229\190\136\231\139\160\230\129\168",
    "\229\147\188\228\186\168\230\168\170\232\161\161\230\129\146\232\152\133\231\143\169\230\161\129\230\168\170",
    "\229\147\188",
    "\232\189\176\229\147\132\231\131\152\232\150\168\232\168\135\231\186\162\230\180\170\233\184\191\229\174\143\232\153\185\229\188\152\230\179\147\233\151\179\232\149\187\233\187\137\232\141\173\229\147\132\229\147\132\232\174\167\232\149\187",
    "\228\190\175\229\150\137\231\140\180\231\152\138\231\175\140\231\179\135\233\170\186\229\144\188\229\144\142\229\128\153\229\190\140\229\142\154\228\190\175\233\128\133\229\160\160\233\178\142",
    "\228\185\142\229\145\188\229\191\189\231\179\138\230\131\154\229\148\191\230\187\185\232\189\183\231\131\128\229\146\140\232\131\161\230\185\150\231\179\138\230\160\184\229\163\182\231\139\144\232\145\171\229\188\167\232\157\180\229\155\171\231\145\154\230\150\155\233\185\132\233\134\144\231\140\162\230\167\178\233\185\149\232\167\179\231\133\179\233\185\152\232\153\142\230\181\146\229\148\172\231\144\165\230\138\164\230\136\183\228\186\146\231\179\138\232\153\142\230\178\170\231\165\156\230\137\136\230\136\189\231\172\143\229\178\181\230\128\153\231\147\160\233\185\177\229\134\177",
    "\229\141\142\229\140\150\232\138\177\229\147\151\231\160\137\229\141\142\229\136\146\230\187\145\229\147\151\232\177\129\231\140\190\233\170\133\233\147\167\232\175\157\229\141\142\229\140\150\229\136\146\231\148\187\230\161\166",
    "\230\128\128\229\190\138\230\183\174\230\167\144\232\184\157\229\157\143\229\136\146",
    "\230\172\162\231\141\190\232\191\152\231\142\175\229\175\176\233\172\159\230\161\147\229\156\156\230\180\185\233\131\135\231\188\179\233\148\190\232\144\145\231\188\147\230\141\162\230\130\163\229\185\187\229\148\164\229\174\166\231\132\149\231\151\170\230\182\163\230\181\163\229\165\130\230\147\144\232\177\162\230\188\182\233\128\173\233\178\169",
    "\232\141\146\230\133\140\232\130\147\233\187\132\231\154\135\231\133\140\230\131\182\229\190\168\231\146\156\231\176\167\229\135\176\230\189\162\232\157\151\232\159\165\233\129\145\233\154\141\231\163\186\231\153\128\230\185\159\231\175\129\233\179\135\230\153\131\230\129\141\232\176\142\229\185\140\230\153\131",
    "\230\140\165\232\190\137\231\129\176\230\129\162\229\190\189\229\160\149\232\175\153\230\153\150\233\186\190\231\143\178\229\146\180\232\153\186\233\154\179\229\155\158\229\190\138\232\155\148\232\140\180\230\180\132\230\175\129\230\130\148\232\153\186\228\188\154\230\177\135\230\131\160\230\133\167\230\186\131\231\187\152\232\174\179\232\180\191\230\153\166\231\167\189\232\175\178\229\189\151\231\131\169\232\141\159\229\141\137\229\150\153\230\129\154\230\181\141\229\147\149\231\188\139\230\161\167\232\149\153\232\159\170",
    "\229\169\154\230\152\143\232\141\164\233\152\141\230\183\183\233\173\130\230\181\145\233\166\132\231\143\178\230\183\183\232\175\168\230\186\183",
    "\232\177\129\229\138\144\230\148\137\233\148\170\232\128\160\229\146\140\230\180\187\231\129\171\228\188\153\229\164\165\233\146\172\229\146\140\230\136\150\232\142\183\232\180\167\231\165\184\230\131\145\233\156\141\232\177\129\232\151\191\229\154\175\233\149\172\232\160\150",
    "\229\133\182\229\135\160\230\156\159\230\156\186\229\159\186\229\135\187\229\165\135\230\191\128\231\167\175\233\184\161\232\191\185\231\187\169\233\165\165\231\188\137\229\156\190\229\167\172\231\159\182\232\130\140\232\174\165\229\143\189\231\168\189\231\149\184\232\183\187\231\190\129\229\181\135\229\148\167\231\149\191\233\189\145\231\174\149\229\177\144\229\137\158\231\142\145\232\181\141\231\138\132\229\162\188\232\138\168\228\184\140\229\146\173\231\172\132\228\185\169\233\157\169\229\143\138\229\141\179\232\190\145\231\186\167\230\158\129\233\155\134\230\128\165\231\177\141\229\144\137\231\150\190\229\171\137\232\151\137\232\132\138\230\163\152\230\177\178\229\178\140\231\172\136\231\152\160\232\175\152\228\186\159\230\165\171\232\146\186\230\174\155\228\189\182\230\136\162\229\181\180\232\149\186\229\135\160\231\187\153\229\183\177\233\157\169\230\181\142\231\186\170\230\140\164\232\132\138\230\136\159\232\153\174\230\142\142\233\186\130\232\174\176\231\179\187\232\174\161\230\181\142\229\175\132\233\153\133\230\138\128\231\186\170\231\187\167\230\151\162\233\189\144\229\173\163\229\175\130\231\165\173\229\191\140\229\137\130\229\134\128\229\166\147\233\170\165\232\147\159\230\130\184\228\188\142\230\154\168\233\156\129\231\168\183\229\129\136\233\178\171\233\171\187\232\167\138\232\141\160\232\183\189\229\147\156\233\178\154\230\180\142\232\138\176",
    "\229\174\182\229\138\160\228\189\179\229\164\185\229\152\137\232\140\132\230\140\159\230\158\183\231\143\136\232\191\166\228\188\189\230\181\131\231\151\130\231\172\179\232\145\173\233\149\147\232\162\136\232\183\143\229\164\185\233\162\138\230\136\155\232\141\154\233\131\143\230\129\157\233\147\151\232\162\183\232\155\177\229\129\135\231\148\178\230\144\133\232\180\190\231\188\180\231\187\158\233\165\186\231\159\171\228\189\188\231\139\161\229\137\191\228\190\165\231\154\142\232\131\155\233\147\176\230\140\162\229\178\172\229\190\188\230\185\171\230\149\171\233\146\190\229\152\143\231\152\149\228\187\183\229\129\135\230\158\182\233\169\190\229\171\129\231\168\188\229\174\182",
    "\233\151\180\229\157\154\231\155\145\230\184\144\229\133\188\232\137\176\232\130\169\230\181\133\229\176\150\229\165\184\230\186\133\231\133\142\230\173\188\231\188\132\231\172\186\232\143\133\232\146\185\230\144\155\230\185\148\231\188\163\230\136\139\231\138\141\233\185\163\233\178\163\233\158\175\231\174\128\229\135\143\230\163\128\229\137\170\230\141\161\230\139\163\228\191\173\231\162\177\232\140\167\230\159\172\232\185\135\232\172\135\231\161\183\231\157\145\233\148\143\230\158\167\230\136\172\232\176\171\229\155\157\232\163\165\231\172\149\231\191\166\232\182\188\232\167\129\233\151\180\228\187\182\229\187\186\231\155\145\230\184\144\229\129\165\229\137\145\233\148\174\232\141\144\233\137\180\232\183\181\232\136\176\231\174\173\232\180\177\230\186\133\230\167\155\232\176\143\229\131\173\230\182\167\233\165\175\230\175\189\233\148\143\230\165\151\232\133\177\231\137\174\232\184\186",
    "\229\176\134\230\177\159\231\150\134\229\167\156\230\181\134\229\131\181\231\188\176\232\140\179\231\164\147\232\177\135\232\174\178\229\165\150\232\146\139\230\161\168\232\128\169\229\176\134\233\153\141\233\133\177\230\181\134\232\153\185\229\140\160\231\138\159\231\187\155\230\180\154\231\179\168",
    "\230\149\153\228\186\164\231\132\166\233\170\132\233\131\138\232\131\182\230\164\146\229\168\135\230\181\135\229\167\163\232\183\164\232\149\137\231\164\129\233\178\155\229\131\172\233\185\170\232\155\159\232\137\189\232\140\173\229\154\188\231\159\171\229\179\164\232\167\146\232\132\154\230\144\133\231\188\180\231\187\158\233\165\186\231\159\171\228\189\188\231\139\161\229\137\191\228\190\165\231\154\142\230\140\162\229\190\188\230\185\171\230\149\171\233\147\176\230\149\153\232\167\137\230\160\161\229\143\171\232\190\131\232\189\191\229\154\188\231\170\150\233\133\181\229\153\141\229\179\164\229\190\188\233\134\174",
    "\230\142\165\231\187\147\232\138\130\232\161\151\233\152\182\231\154\134\230\143\173\230\165\183\229\151\159\231\167\184\231\150\150\229\150\136\231\187\147\232\138\130\230\157\176\230\141\183\230\136\170\230\180\129\229\138\171\231\171\173\231\157\171\230\161\148\230\139\174\229\173\145\232\175\152\230\161\128\231\162\163\229\129\136\233\162\137\232\174\166\229\169\149\231\190\175\233\178\146\232\167\163\229\167\144\231\149\140\232\167\163\228\187\183\228\187\139\229\128\159\230\136\146\229\177\138\232\151\137\232\175\171\232\138\165\231\150\165\232\154\167\233\170\177\229\174\182\228\187\183",
    "\228\187\138\233\135\145\231\166\129\230\180\165\230\150\164\231\173\139\229\183\190\232\165\159\231\159\156\232\161\191\229\176\189\228\187\133\231\180\167\232\176\168\233\148\166\231\145\190\233\166\145\229\141\186\229\187\145\229\160\135\230\167\191\232\191\155\232\191\145\229\176\189\228\187\133\231\166\129\229\138\178\230\153\139\230\181\184\233\157\179\231\188\153\231\131\172\229\153\164\232\167\144\232\141\169\232\181\134\229\166\151",
    "\231\187\143\228\186\172\231\178\190\230\131\138\231\157\155\230\153\182\232\141\134\229\133\162\233\178\184\230\179\190\230\151\140\232\140\142\232\133\136\232\143\129\231\178\179\232\173\166\230\153\175\228\186\149\233\162\136\230\134\172\233\152\177\229\132\134\229\136\173\232\130\188\231\187\143\229\162\131\231\171\159\233\157\153\230\149\172\233\149\156\229\138\178\231\171\158\229\135\128\229\190\132\233\157\150\231\151\137\232\191\179\232\131\171\229\188\170\229\169\167\231\141\141\233\157\147",
    "\230\137\131\231\170\152\231\130\175\232\191\165\231\130\133",
    "\231\169\182\231\186\160\230\143\170\233\184\160\232\181\179\229\149\190\233\152\132\233\172\143\228\185\157\233\133\146\228\185\133\233\159\173\231\129\184\231\142\150\229\176\177\230\151\167\230\149\145\231\150\154\232\136\133\229\146\142\232\135\188\233\185\171\229\131\166\229\142\169\230\161\149\230\159\169",
    "\232\189\166\230\141\174\228\184\148\229\177\133\228\191\177\230\139\152\233\169\185\233\158\160\233\148\175\232\182\132\230\142\172\231\150\189\232\163\190\232\139\180\230\164\144\233\148\148\231\139\153\231\144\154\233\155\142\233\158\171\229\177\128\232\143\138\230\161\148\230\169\152\233\148\148\228\184\190\230\159\156\231\159\169\229\146\128\230\178\174\232\184\189\233\190\131\230\166\137\232\142\146\230\158\184\230\141\174\229\143\165\229\133\183\229\137\167\229\183\168\232\129\154\230\139\146\232\183\157\228\191\177\230\131\167\230\178\174\231\158\191\233\148\175\231\130\172\232\182\132\233\163\147\232\184\158\233\129\189\229\128\168\233\146\156\231\138\139\229\177\166\230\166\152\231\170\173\232\174\181\233\134\181\232\139\163",
    "\230\141\144\229\156\136\229\168\159\233\185\131\230\182\147\233\149\140\232\160\178\229\141\183\233\148\169\229\156\136\229\141\183\228\191\138\229\128\166\231\156\183\233\154\189\231\187\162\231\139\183\230\161\138\233\132\132",
    "\229\151\159\230\146\133\229\153\152\232\167\137\231\187\157\229\134\179\232\132\154\229\154\188\230\142\152\232\175\128\229\180\155\231\136\181\230\138\137\229\128\148\231\141\151\229\142\165\232\185\182\230\148\171\232\176\178\231\159\141\229\173\147\230\169\155\229\153\177\231\143\143\230\161\183\229\138\130\231\136\157\233\149\162\232\149\168\232\167\150\232\185\182\229\128\148",
    "\229\134\155\229\157\135\229\144\155\233\146\167\231\173\160\233\190\159\232\143\140\231\154\178\233\186\135\228\191\138\229\179\187\233\154\189\232\143\140\233\131\161\233\170\143\231\171\163\230\141\131\230\181\154",
    "\229\146\150\229\150\128\229\146\148\229\141\161\229\146\175\229\146\148\228\189\167\232\131\169",
    "\229\188\128\230\143\169\233\148\142\230\133\168\229\135\175\233\147\160\230\165\183\230\129\186\232\146\136\229\137\128\229\158\178\233\148\180\229\191\190",
    "\231\156\139\229\136\138\229\160\170\229\139\152\233\190\155\230\136\161\228\190\131\231\160\141\229\157\142\230\167\155\233\152\154\232\142\176\231\156\139\229\181\140\231\158\176\233\152\154",
    "\229\186\183\230\133\183\231\179\160\233\151\182\230\137\155\230\138\151\231\130\149\228\186\162\228\188\137\233\151\182\233\146\170",
    "\229\176\187\232\128\131\231\131\164\230\139\183\230\160\178\233\157\160\233\147\144\231\138\146",
    "\231\167\145\233\162\151\230\159\175\229\145\181\230\163\181\232\139\155\231\163\149\229\157\183\229\151\145\231\158\140\232\189\178\231\168\158\231\150\180\232\157\140\233\146\182\231\170\160\233\162\143\231\143\130\233\171\129\229\146\179\229\163\179\233\162\143\229\143\175\230\184\180\229\157\183\232\189\178\229\178\162\229\143\175\229\133\139\229\174\162\229\136\187\232\175\190\230\129\170\229\151\145\230\186\152\233\170\146\231\188\130\230\176\170\233\148\158\232\154\181",
    "\232\130\175\230\129\179\229\149\131\229\158\166\233\190\136\232\163\137",
    "\229\157\145\229\144\173\233\147\191",
    "\231\169\186\229\128\165\229\180\134\231\174\156\230\129\144\229\173\148\229\128\165\231\169\186\230\142\167",
    "\230\138\160\232\138\164\231\156\141\229\143\163\230\137\163\229\175\135\229\143\169\232\148\187\231\173\152",
    "\229\147\173\230\158\175\231\170\159\233\170\183\229\136\179\229\160\128\232\139\166\229\186\147\232\163\164\233\133\183\229\150\190\231\187\148",
    "\229\164\184\229\158\174\228\190\137\232\183\168\230\140\142\232\131\175",
    "\232\146\175\228\188\154\229\191\171\229\157\151\231\173\183\232\132\141\229\147\153\228\190\169\231\139\175\230\181\141\233\131\144",
    "\229\174\189\233\171\139\230\172\190",
    "\230\161\134\231\173\144\229\140\161\229\147\144\232\175\147\231\139\130\232\175\179\229\164\188\229\134\181\231\159\191\230\161\134\230\151\183\231\156\182\233\130\157\229\156\185\231\186\169\232\180\182",
    "\228\186\143\231\170\165\231\155\148\229\178\191\230\130\157\233\173\129\231\157\189\233\128\181\232\145\181\229\165\142\233\166\151\229\164\148\229\150\185\233\154\151\230\154\140\230\143\134\232\157\176\229\130\128\232\183\172\230\132\167\230\186\131\233\166\136\229\140\174\229\150\159\232\129\169\231\175\145\232\146\137\230\132\166",
    "\230\152\134\229\157\164\233\178\178\233\148\159\233\134\140\231\144\168\233\171\161\230\141\134\230\130\131\233\152\131\229\155\176",
    "\230\139\172\233\128\130\233\152\148\230\137\169\229\187\147\230\160\157\232\155\158",
    "\230\139\137\229\149\166\229\150\135\229\158\131\233\130\139\230\139\137\229\150\135\230\151\175\231\160\172\230\139\137\229\150\135\232\190\163\232\133\138\232\156\161\229\137\140\231\152\140\229\149\166",
    "\230\157\165\232\142\177\229\190\149\230\182\158\229\180\131\233\147\188\232\181\150\231\157\144\231\153\158\231\177\129\232\181\137\230\191\145",
    "\229\133\176\232\147\157\230\160\143\230\139\166\231\175\174\230\190\156\229\169\170\229\178\154\230\150\147\233\152\145\232\164\180\233\149\167\232\176\176\230\135\146\232\167\136\230\143\189\230\166\132\231\188\134\230\188\164\231\189\177\231\131\130\230\187\165",
    "\229\149\183\231\139\188\233\131\142\229\187\138\231\144\133\232\158\130\230\166\148\233\148\146\231\168\130\233\152\134\230\156\151\230\181\170\233\131\142\232\142\168\232\146\151\233\152\134",
    "\230\141\158\229\138\179\231\137\162\229\148\160\229\180\130\233\147\185\231\151\168\233\134\170\232\128\129\229\167\165\228\189\172\230\189\166\230\160\179\233\147\145\231\187\156\229\148\160\231\131\153\233\133\170\230\182\157\232\128\162",
    "\232\130\139\228\185\144\229\139\146\228\187\130\229\143\187\230\179\144\233\179\147\228\186\134",
    "\229\139\146\230\147\130\231\180\175\233\155\183\230\147\130\231\190\184\233\149\173\229\171\152\231\188\167\230\170\145\231\180\175\232\149\190\229\158\146\231\163\138\229\132\161\232\175\148\232\128\146\231\177\187\230\179\170\231\180\175\230\147\130\232\130\139\233\133\185\229\152\158",
    "\230\163\177\230\165\158\230\163\177\229\161\132\229\134\183\230\132\163",
    "\229\147\169\231\166\187\228\184\189\233\187\142\231\146\131\230\188\147\231\139\184\230\162\168\231\175\177\231\138\129\229\142\152\231\189\185\232\151\156\233\170\138\232\156\138\233\187\167\231\188\161\229\150\177\233\185\130\229\171\160\232\160\161\233\178\161\232\147\160\233\135\140\231\144\134\230\157\142\231\164\188\229\147\169\233\178\164\228\191\154\233\128\166\229\168\140\230\130\157\230\190\167\233\148\130\232\160\161\233\134\180\233\179\162\229\138\155\229\136\169\231\171\139\229\142\134\228\190\139\228\184\189\229\138\177\229\142\137\232\142\137\231\172\160\231\178\146\228\191\144\230\160\151\233\154\182\229\144\143\230\178\165\233\155\179\232\142\133\230\136\190\228\191\170\231\160\186\231\151\162\233\131\166\232\169\136\232\141\148\230\158\165\229\145\150\229\148\179\231\140\129\230\186\167\231\160\190\230\160\142\232\189\185\229\130\136\229\157\156\232\139\136\231\150\160\231\150\172\232\155\142\233\172\178\231\175\165\231\178\157\232\183\158\232\151\147\231\146\131\229\147\169",
    "\228\191\169",
    "\232\129\148\232\191\158\230\128\156\232\142\178\229\187\137\229\184\152\230\182\159\233\149\176\232\163\162\230\191\130\232\135\129\229\165\129\232\160\138\233\178\162\232\132\184\230\149\155\231\144\143\232\148\185\232\163\163\231\187\131\230\129\139\231\130\188\233\147\190\230\174\147\230\165\157\230\189\139",
    "\233\135\143\232\137\175\230\162\129\229\135\137\231\178\174\231\178\177\232\184\137\232\142\168\230\164\139\229\162\154\228\184\164\228\191\169\233\173\137\233\135\143\228\186\174\232\190\134\229\135\137\232\176\133\230\153\190\232\184\137\233\157\147",
    "\230\146\169\230\146\130\232\129\138\231\150\151\232\190\189\229\131\154\229\175\165\230\146\169\230\146\130\231\188\173\229\175\174\231\135\142\229\152\185\231\141\160\233\185\169\228\186\134\230\189\166\231\135\142\232\147\188\233\146\140\228\186\134\230\150\153\229\187\150\233\149\163\230\146\169\230\146\130\229\176\165\233\146\140",
    "\229\146\167\232\163\130\229\146\167\229\136\151\231\131\136\232\163\130\229\138\163\231\140\142\232\182\148\229\134\189\230\180\140\230\141\169\229\159\146\232\186\144\233\172\163\229\146\167",
    "\230\158\151\228\184\180\231\167\152\233\130\187\231\144\179\230\183\139\233\156\150\233\186\159\233\179\158\231\163\183\229\182\153\232\190\154\231\178\188\233\129\180\229\149\137\231\158\181\229\135\155\230\135\148\230\170\169\229\187\170\230\183\139\229\144\157\232\186\143\232\181\129\232\148\186\232\134\166",
    "\230\139\142\228\187\164\231\129\181\233\155\182\233\190\132\229\135\140\231\142\178\233\147\131\233\153\181\228\188\182\232\129\134\229\155\185\230\163\177\232\143\177\232\139\147\231\191\142\230\163\130\231\147\180\231\187\171\233\133\131\230\179\160\231\190\154\232\155\137\230\159\131\233\178\174\233\162\134\228\187\164\229\178\173\228\187\164\229\143\166\229\145\164",
    "\230\186\156\231\134\152\231\149\153\230\181\129\229\136\152\231\152\164\230\166\180\230\181\143\231\161\171\231\144\137\233\129\155\233\166\143\233\149\143\230\151\146\233\170\157\233\142\143\230\159\179\231\187\186\233\148\141\229\133\173\233\153\134\230\186\156\231\162\140\233\129\155\233\166\143\233\149\143\233\185\168",
    "\229\146\175",
    "\233\154\134\233\190\153\233\154\134\231\172\188\232\131\167\229\146\153\232\129\139\231\143\145\231\170\191\232\140\143\230\160\138\230\179\183\231\160\187\231\153\131\231\172\188\230\139\162\229\158\132\233\153\135\229\158\133\229\188\132",
    "\230\144\130\230\165\188\229\150\189\229\129\187\229\168\132\233\171\133\232\157\188\232\146\140\232\128\167\230\144\130\231\175\147\229\181\157\233\156\178\233\153\139\230\188\143\233\149\130\231\152\152\229\150\189",
    "\229\153\156\230\146\184\229\141\162\231\130\137\229\186\144\232\138\166\233\162\133\230\179\184\232\189\179\233\178\136\229\158\134\232\131\170\233\184\172\232\136\187\230\160\140\233\178\129\232\138\166\229\141\164\232\153\143\230\142\179\230\169\185\233\149\165\229\133\173\232\183\175\233\153\134\229\189\149\233\156\178\231\187\191\233\185\191\231\162\140\231\166\132\232\190\152\233\186\147\232\181\130\230\188\137\230\136\174\231\176\143\233\185\173\230\189\158\231\146\144\232\190\130\230\184\140\232\147\188\233\128\175\232\189\179\230\176\135",
    "\229\179\166\230\140\155\229\173\170\230\160\190\233\138\174\230\187\166\233\184\190\229\168\136\232\132\148\229\141\181\228\185\177",
    "\230\138\161\232\174\186\232\189\174\228\188\166\230\178\166\228\187\145\230\138\161\229\155\181\231\186\182\232\174\186",
    "\232\144\189\231\189\151\230\141\139\231\189\151\233\128\187\232\144\157\232\158\186\233\148\163\231\174\169\233\170\161\231\140\161\230\164\164\232\132\182\233\149\153\232\163\184\229\128\174\232\160\131\231\152\176\231\187\156\230\180\155\233\170\134\229\146\175\230\145\158\231\131\153\231\143\158\230\179\186\230\188\175\232\141\166\231\161\140\233\155\146\231\189\151",
    "\231\149\165\230\142\160\233\148\138",
    "\230\151\133\229\177\165\229\177\161\228\190\163\231\188\149\229\144\149\230\141\139\233\147\157\229\129\187\232\164\155\232\134\130\231\168\134\229\190\139\231\187\191\231\142\135\232\153\145\230\187\164\230\176\175\233\169\180\230\166\136\233\151\190",
    "\229\145\146",
    "\229\166\136\233\186\187\230\145\169\230\138\185\232\154\130\229\172\183\229\144\151\233\186\187\232\159\134\233\169\172\229\144\151\231\160\129\231\142\155\232\154\130\231\138\184\233\170\130\232\154\130\229\148\155\230\157\169\228\185\136\229\144\151\229\152\155",
    "\229\159\139\233\156\190\228\185\176\232\141\172\229\141\150\233\186\166\232\191\136\232\132\137\229\138\162",
    "\233\162\159\229\159\139\232\155\174\233\166\146\231\158\146\232\148\147\232\176\169\233\179\151\233\158\148\230\187\161\232\158\168\230\133\162\230\188\171\230\155\188\232\148\147\232\176\169\229\162\129\229\185\148\231\188\166\231\134\179\233\149\152",
    "\229\191\153\232\140\171\231\155\178\232\138\146\230\176\147\233\130\153\231\161\173\232\142\189\232\159\146\230\188\173",
    "\231\140\171\230\175\155\231\140\171\231\159\155\232\140\133\233\171\166\233\148\154\231\137\166\230\151\132\232\157\165\232\159\138\232\140\134\229\141\175\233\147\134\229\179\129\230\179\150\230\152\180\229\134\146\232\180\184\229\184\189\232\178\140\232\140\130\232\128\132\231\145\129\230\135\139\232\162\164\231\158\128",
    "\228\185\136\233\186\189",
    "\230\178\161\231\156\137\230\162\133\229\170\146\230\158\154\231\133\164\233\156\137\231\142\171\231\179\156\233\133\182\232\142\147\229\181\139\230\185\132\230\165\163\231\140\184\233\149\133\233\185\155\231\190\142\230\175\143\233\149\129\230\181\188\229\166\185\233\173\133\230\152\167\232\176\156\229\170\154\229\175\144\232\162\130",
    "\233\151\183\233\151\168\230\137\170\233\146\148\233\151\183\230\135\145\231\132\150\228\187\172",
    "\232\146\153\232\146\153\231\155\159\230\156\166\230\176\147\232\144\140\230\170\172\231\158\162\231\148\141\231\164\158\232\153\187\232\137\168\232\146\153\231\140\155\229\139\144\230\135\181\232\160\147\232\156\162\233\148\176\232\137\139\230\162\166\229\173\159",
    "\231\156\175\229\146\170\232\191\183\229\188\165\232\176\156\233\157\161\231\179\156\233\134\154\233\186\139\231\140\149\231\165\162\231\184\187\232\152\188\231\177\179\231\156\175\233\157\161\229\188\173\230\149\137\232\132\146\232\138\136\229\175\134\231\167\152\232\167\133\232\156\156\232\176\167\230\179\140\230\177\168\229\174\147\229\185\130\229\152\167\231\179\184",
    "\230\163\137\231\156\160\231\187\181\229\133\141\231\188\133\229\139\137\232\133\188\229\134\149\229\168\169\230\184\145\230\185\142\230\178\148\231\156\132\233\187\190\233\157\162",
    "\229\150\181\230\143\143\232\139\151\231\158\132\233\185\139\231\167\146\230\184\186\232\151\144\231\188\136\230\183\188\230\157\170\233\130\136\231\156\135\229\166\153\229\186\153\231\188\170",
    "\228\185\156\229\146\169\231\129\173\232\148\145\231\175\190\232\160\155",
    "\230\176\145\231\143\137\229\178\183\231\188\151\231\142\159\232\139\160\230\149\143\230\130\175\233\151\189\230\179\175\231\154\191\230\138\191\233\151\181\230\132\141\233\187\190\233\179\152",
    "\229\144\141\230\152\142\233\184\163\231\155\159\233\147\173\229\134\165\232\140\151\230\186\159\231\158\145\230\154\157\232\158\159\233\133\169\229\145\189",
    "\232\176\172\231\188\170",
    "\230\145\184\230\151\160\230\168\161\233\186\189\231\163\168\230\145\184\230\145\169\233\173\148\232\134\156\232\152\145\233\166\141\230\145\185\232\176\159\229\171\171\230\138\185\230\178\161\228\184\135\233\187\152\232\142\171\230\156\171\229\134\146\231\163\168\229\175\158\230\188\160\229\162\168\230\138\185\233\153\140\232\132\137\229\152\191\230\178\171\232\147\166\232\140\137\232\178\137\231\167\163\233\149\134\230\174\129\231\152\188\232\128\177\232\178\138\232\178\152",
    "\229\147\158\232\176\139\231\137\159\231\156\184\231\188\170\233\141\170\232\155\145\228\190\148\230\159\144",
    "\230\168\161\230\175\170\230\175\141\229\167\134\229\167\165\228\186\169\230\139\135\231\137\161\231\155\174\230\156\168\229\185\149\230\133\149\231\137\167\229\162\147\229\139\159\230\154\174\231\137\159\231\169\134\231\157\166\230\178\144\229\157\182\232\139\156\228\187\171\233\146\188",
    "\229\151\175\229\148\148\229\151\175\229\148\148\229\151\175",
    "\233\130\163\230\139\191\233\149\142\233\130\163\229\147\170\233\130\163\229\145\162\231\186\179\229\168\156\229\145\144\230\141\186\233\146\160\232\130\173\232\161\178\229\147\170\229\145\144",
    "\229\147\170\228\185\131\229\165\182\230\176\150\232\137\191\229\165\136\232\128\144\233\188\144\228\189\180\232\144\152\230\159\176",
    "\229\155\157\229\155\161\233\154\190\229\141\151\231\148\183\230\165\160\229\150\131\232\133\169\232\157\187\232\181\167\233\154\190",
    "\229\155\138\229\155\148\229\155\138\233\166\149\233\166\149\230\148\174\230\155\169",
    "\229\173\172\229\138\170\230\140\160\229\145\182\231\140\177\233\147\153\231\161\135\232\155\178\232\132\145\230\129\188\231\145\153\229\158\180\233\151\185\230\183\150",
    "\229\147\170\229\145\162\229\145\144\232\174\183\229\145\162\229\145\144",
    "\229\147\170\233\166\129\233\130\163\229\134\133",
    "\229\171\169\230\129\129",
    "\232\131\189",
    "\229\151\175\229\148\148\229\151\175\229\148\148\229\151\175",
    "\229\166\174\229\145\162\229\176\188\230\179\165\229\128\170\233\156\147\229\157\173\231\140\138\230\128\169\233\147\140\233\178\181\228\189\160\230\139\159\230\151\142\231\165\162\230\179\165\229\176\191\233\128\134\229\140\191\232\133\187\230\152\181\230\186\186\231\157\168\230\133\157\228\188\178",
    "\232\148\171\230\139\136\229\185\180\231\178\152\233\187\143\233\178\135\233\178\182\231\162\190\230\141\187\230\146\181\232\190\135\229\191\181\229\187\191\233\133\191\229\159\157",
    "\229\168\152\233\133\191\233\133\191",
    "\233\184\159\232\162\133\229\172\178\232\140\145\229\176\191\230\186\186\232\132\178",
    "\230\141\143\230\182\133\232\129\130\229\173\189\232\185\145\229\151\171\229\149\174\233\149\138\233\149\141\228\185\156\233\153\167\233\162\158\232\135\172\232\152\150",
    "\230\130\168\230\129\129",
    "\229\174\129\229\135\157\230\139\167\229\146\155\231\139\158\230\159\160\232\139\142\231\148\175\232\129\141\230\139\167\229\174\129\230\139\167\230\179\158\228\189\158",
    "\229\166\158\231\137\155\231\186\189\230\137\173\233\146\174\231\139\131\229\191\184\230\139\151",
    "\229\134\156\230\181\147\228\190\172\229\147\157\232\132\147\229\188\132",
    "\232\128\168",
    "\229\165\180\229\173\165\233\169\189\229\138\170\229\188\169\232\131\172\230\128\146",
    "\230\154\150",
    "\229\168\156\230\140\170\229\130\169\232\175\186\230\135\166\231\179\175\229\150\143\230\144\166\233\148\152",
    "\232\153\144\231\150\159",
    "\229\165\179\233\146\149\230\129\167\232\161\132",
    "\229\153\162\229\150\148\229\147\166\229\147\166",
    "\230\172\167\230\174\180\233\184\165\232\174\180\231\147\175\230\178\164\229\129\182\229\145\149\232\151\149\232\128\166\229\145\149\230\178\164\230\128\132",
    "\230\180\190\230\137\146\232\182\180\229\149\170\232\145\169\231\136\172\230\137\146\232\128\153\230\157\183\233\146\175\231\173\162\230\128\149\229\184\149\231\144\182",
    "\230\139\141\230\142\146\231\137\140\229\190\152\228\191\179\230\142\146\232\191\171\230\180\190\230\185\131\232\146\142\229\147\140",
    "\231\149\170\230\148\128\230\189\152\230\137\179\232\136\172\231\155\152\232\131\150\231\163\144\232\185\146\231\136\191\232\159\160\229\136\164\231\155\188\229\143\155\231\149\148\230\139\154\232\165\187\232\162\162\230\179\174",
    "\228\185\147\232\134\128\230\187\130\230\151\129\229\186\158\232\134\128\231\163\133\229\189\183\232\158\131\233\128\132\232\128\170\232\131\150",
    "\231\130\174\230\138\155\230\179\161\232\132\172\232\183\145\231\130\174\232\162\141\229\136\168\229\146\134\231\139\141\229\140\143\229\186\150\232\183\145\231\130\174\230\179\161\231\150\177",
    "\229\145\184\232\131\154\233\134\133\233\153\170\229\159\185\232\181\148\232\163\180\233\148\171\233\133\141\228\189\169\230\178\155\232\190\148\229\184\148\230\151\134\233\156\136",
    "\229\150\183\231\155\134\230\185\147\229\150\183",
    "\231\131\185\230\138\168\231\160\176\230\190\142\230\128\166\229\152\173\230\156\139\233\185\143\229\189\173\230\163\154\232\147\172\232\134\168\231\175\183\230\190\142\231\161\188\229\160\139\232\159\155\230\141\167\231\162\176",
    "\230\137\185\229\157\143\230\138\171\232\190\159\229\138\136\229\157\175\233\156\185\229\153\188\228\184\149\231\186\176\231\160\146\233\130\179\233\147\141\231\154\174\231\150\178\229\149\164\232\132\190\231\144\181\230\175\151\233\131\171\233\188\153\232\163\168\229\159\164\233\153\180\232\138\152\230\158\135\231\189\180\233\147\141\233\153\130\232\154\141\232\156\177\232\178\148\229\144\166\229\140\185\229\138\136\231\151\158\231\153\150\229\156\174\230\147\151\229\144\161\229\186\128\228\187\179\231\150\139\229\177\129\232\190\159\229\131\187\232\173\172\229\170\178\230\183\160\231\148\147\231\157\165",
    "\231\137\135\231\175\135\229\129\143\231\191\169\230\137\129\231\138\143\228\190\191\232\185\129\231\188\143\232\131\188\233\170\136\232\176\157\231\137\135\233\170\151",
    "\230\188\130\233\163\152\229\137\189\231\188\165\232\158\181\230\156\180\231\147\162\229\171\150\230\188\130\231\158\159\231\188\165\230\174\141\232\142\169\231\165\168\230\188\130\233\170\160\229\152\140",
    "\230\146\135\231\158\165\230\176\149\230\146\135\228\184\191\232\139\164",
    "\230\139\188\230\139\154\229\167\152\232\180\171\233\162\145\232\139\185\229\171\148\233\162\166\229\147\129\230\166\128\232\129\152\231\137\157",
    "\228\185\146\229\168\137\228\191\156\229\185\179\232\175\132\231\147\182\229\135\173\232\144\141\229\177\143\229\134\175\232\139\185\229\157\170\230\158\176\233\178\134",
    "\233\162\135\229\157\161\230\179\138\230\156\180\230\179\188\233\153\130\230\179\186\230\148\180\233\146\139\231\185\129\229\169\134\233\132\177\231\154\164\229\143\181\233\146\183\231\172\184\231\160\180\232\191\171\230\156\180\233\173\132\231\178\149\231\143\128",
    "\229\137\150\232\163\146\230\142\138\230\142\138",
    "\233\147\186\230\137\145\228\187\134\229\153\151\232\145\161\232\146\178\228\187\134\232\132\175\232\143\169\229\140\141\231\146\158\230\191\174\232\142\134\233\149\164\230\153\174\229\160\161\230\156\180\232\176\177\230\181\166\230\186\165\229\159\148\229\156\131\230\176\134\233\149\168\232\185\188\230\154\180\233\147\186\229\160\161\230\155\157\231\128\145",
    "\230\156\159\228\184\131\229\166\187\230\172\186\231\188\137\230\136\154\229\135\132\230\188\134\230\160\150\230\178\143\232\185\138\229\152\129\232\144\139\230\167\173\230\159\146\230\172\185\230\161\164\229\133\182\229\165\135\230\163\139\233\189\144\230\151\151\233\170\145\230\173\167\231\144\170\231\165\136\232\132\144\231\165\186\231\165\129\229\180\142\231\144\166\230\183\135\229\178\144\232\141\160\228\191\159\232\128\134\232\138\170\233\162\128\229\156\187\233\170\144\231\149\166\228\186\147\232\144\129\232\149\178\231\149\166\232\155\180\232\156\158\231\182\166\233\179\141\233\186\146\232\181\183\228\188\129\229\144\175\229\178\130\228\185\158\231\168\189\231\187\174\230\157\158\232\138\145\229\177\186\231\182\174\230\176\148\229\166\187\229\153\168\230\177\189\233\189\144\229\188\131\230\179\163\229\165\145\232\191\132\231\160\140\230\134\169\230\177\148\228\186\159\232\174\171\232\145\186\231\162\155",
    "\230\142\144\228\188\189\232\145\156\232\162\183\229\141\161\230\129\176\230\180\189\233\171\130",
    "\229\141\131\231\173\190\231\137\181\232\191\129\232\176\166\233\147\133\233\170\158\230\130\173\232\138\138\230\132\134\233\152\161\228\187\159\229\178\141\230\137\166\228\189\165\230\144\180\232\164\176\233\146\142\229\137\141\233\146\177\230\189\156\228\185\190\232\153\148\233\146\179\230\142\174\233\187\148\232\141\168\233\146\164\231\138\141\231\174\157\233\172\136\230\181\133\233\129\163\232\176\180\231\188\177\232\130\183\230\172\160\230\173\137\231\186\164\229\181\140\229\128\169\229\160\145\232\140\156\232\138\161\230\133\138\230\164\160",
    "\229\176\134\230\158\170\230\138\162\232\133\148\229\145\155\233\148\181\232\183\132\231\190\140\230\136\149\230\136\151\233\149\170\232\156\163\233\148\150\229\162\153\232\148\183\230\168\175\229\171\177\229\188\186\230\138\162\232\165\129\233\149\170\231\190\159\229\145\155\232\183\132\231\130\157\230\136\151",
    "\230\130\132\230\149\178\233\155\128\233\148\185\232\183\183\230\169\135\231\188\178\231\161\151\229\138\129\230\161\165\228\185\148\228\190\168\231\158\167\231\191\152\232\149\137\230\134\148\230\168\181\229\179\164\232\176\175\232\141\158\233\158\146\230\130\132\229\183\167\233\155\128\230\132\128\231\191\152\228\191\143\231\170\141\229\163\179\229\179\173\230\146\172\233\158\152\232\175\174\232\176\175",
    "\229\136\135\232\140\132\228\188\189\228\184\148\229\136\135\231\170\131\230\128\175\232\182\132\229\166\190\231\160\140\230\131\172\233\148\178\230\140\136\233\131\132\231\174\167\230\133\138",
    "\228\186\178\233\146\166\228\190\181\232\161\190\231\144\180\231\167\166\229\139\164\232\138\185\230\147\146\231\159\156\232\166\131\231\166\189\229\153\153\229\187\145\230\186\177\230\170\142\233\148\147\229\151\170\232\138\169\232\158\147\229\175\157\230\178\129\230\143\191\229\144\163",
    "\233\157\146\230\184\133\232\189\187\229\128\190\229\141\191\230\176\162\232\156\187\229\156\138\233\178\173\230\131\133\230\153\180\230\147\142\230\176\176\230\170\160\233\187\165\232\175\183\233\161\183\232\172\166\232\139\152\228\186\178\229\186\134\231\189\132\231\163\172\231\174\144\231\182\174",
    "\231\169\183\231\144\188\231\169\185\232\140\149\233\130\155\232\155\169\231\173\135\232\183\171\233\138\142",
    "\231\167\139\233\130\177\228\184\152\233\190\159\232\154\175\233\179\133\230\165\184\230\185\171\230\177\130\231\144\131\228\187\135\229\155\154\233\133\139\232\163\152\232\153\172\228\191\133\233\129\146\232\181\135\230\179\133\233\128\145\231\138\176\232\157\164\229\183\175\233\188\189\231\179\151",
    "\229\140\186\230\155\178\229\177\136\232\182\139\233\169\177\232\186\175\232\167\145\229\178\150\232\155\144\231\165\155\232\155\134\233\186\180\232\175\142\233\187\162\230\184\160\231\158\191\232\161\162\231\153\175\229\138\172\231\146\169\230\176\141\230\156\144\231\163\178\233\184\178\232\149\150\232\160\188\232\152\167\229\143\150\230\155\178\229\168\182\233\190\139\232\139\163\229\142\187\232\182\163\232\167\145\233\152\146\230\136\140",
    "\229\156\136\230\130\155\229\133\168\230\157\131\230\179\137\230\139\179\232\175\160\233\162\167\232\156\183\232\141\131\233\147\168\231\151\138\233\134\155\232\190\129\231\173\140\233\172\136\231\138\172\231\187\187\231\149\142\229\138\157\229\136\184",
    "\231\188\186\233\152\153\231\130\148\231\152\184\229\141\180\231\161\174\233\155\128\230\166\183\233\185\138\233\152\149\233\152\153\230\130\171",
    "\233\128\161\231\190\164\232\163\153\233\186\135",
    "\231\132\182\231\135\131\233\171\175\232\154\186\230\159\147\229\134\137\232\139\146",
    "\229\154\183\231\147\164\231\166\179\231\169\176\229\154\183\230\148\152\229\163\164\231\166\179\232\174\169",
    "\233\165\182\229\168\134\230\161\161\232\141\155\230\137\176\231\187\149\229\168\134\231\187\149",
    "\232\139\165\230\131\185\229\150\143\231\131\173",
    "\228\186\186\228\187\187\228\187\129\229\163\172\229\191\141\231\168\148\232\141\143\228\187\187\232\174\164\233\159\167\229\136\131\231\186\171\233\165\170\228\187\158\232\145\154\229\166\138\232\189\171\232\161\189",
    "\230\137\148\228\187\141",
    "\230\151\165",
    "\229\174\185\232\141\163\232\158\141\232\147\137\230\186\182\231\187\146\231\134\148\230\166\149\230\136\142\229\181\152\232\140\184\231\139\168\232\130\156\232\157\190\229\134\151",
    "\230\159\148\230\143\137\232\185\130\231\179\133\233\158\163\232\130\137",
    "\229\166\130\229\132\146\232\140\185\229\154\133\230\191\161\229\173\186\232\160\149\232\150\183\233\147\183\232\165\166\233\162\165\232\190\177\228\185\179\230\177\157\229\133\165\232\164\165\231\188\155\230\180\179\230\186\189\232\147\144",
    "\232\189\175\233\152\174\230\156\138",
    "\232\149\164\232\149\138\231\145\158\233\148\144\232\138\174\231\157\191\230\158\152\232\154\139",
    "\230\182\166\233\151\176",
    "\232\139\165\229\188\177\229\129\140\231\174\172",
    "\230\146\146\228\187\168\230\140\178\230\180\146\230\146\146\232\144\168\229\141\133\233\163\146\232\132\142",
    "\230\128\157\229\161\158\232\133\174\233\179\131\229\153\187\232\181\155\229\161\158",
    "\228\184\137\229\143\129\230\175\181\230\149\163\228\188\158\233\166\147\231\179\129\233\156\176\230\149\163",
    "\228\184\167\230\161\145\229\151\147\230\144\161\231\163\137\233\162\161\228\184\167",
    "\233\170\154\230\144\148\232\135\138\231\188\178\231\188\171\233\179\139\230\137\171\229\171\130\230\137\171\230\162\162\232\135\138\229\159\189\231\152\153",
    "\232\137\178\229\161\158\230\182\169\231\145\159\229\149\172\233\147\175\231\169\145",
    "\230\163\174",
    "\229\131\167",
    "\230\157\128\230\178\153\229\136\185\231\186\177\230\157\137\232\142\142\231\133\158\231\160\130\230\140\178\233\178\168\231\151\167\232\163\159\233\147\169\229\130\187\230\178\153\229\149\165\229\142\166\231\133\158\233\156\142\229\151\132\230\173\131\229\148\188",
    "\231\173\155\233\133\190\232\137\178\230\153\146",
    "\229\177\177\232\161\171\229\136\160\231\133\189\230\137\135\231\143\138\230\157\137\230\160\133\232\183\154\229\167\151\230\189\184\232\134\187\232\138\159\229\159\143\233\146\144\232\136\162\232\139\171\233\171\159\233\151\170\233\153\149\230\142\186\230\142\184\229\141\149\229\150\132\230\137\135\231\166\133\230\147\133\232\134\179\232\174\170\230\177\149\232\181\161\231\188\174\229\172\151\230\142\184\233\170\159\229\137\161\232\139\171\233\132\175\233\146\144\231\150\157\232\159\174\233\179\157",
    "\229\149\134\228\188\164\230\177\164\230\174\135\232\167\158\231\134\181\229\162\146\228\184\138\232\181\143\230\153\140\229\158\167\228\184\138\229\176\154\231\187\177\232\163\179",
    "\231\131\167\231\168\141\230\162\162\230\141\142\233\158\152\232\155\184\231\173\178\232\137\132\229\139\186\233\159\182\232\139\149\230\157\147\232\138\141\229\176\145\229\176\145\231\187\141\229\143\172\231\168\141\229\147\168\233\130\181\230\141\142\230\189\178\229\138\173",
    "\229\165\162\232\181\138\231\140\158\231\149\178\230\138\152\232\136\140\232\155\135\228\189\152\232\136\141\231\164\190\232\174\190\232\136\141\230\182\137\229\176\132\230\145\132\232\181\166\230\133\145\233\186\157\230\187\160\230\173\153\229\142\141",
    "\232\176\129",
    "\232\186\171\230\183\177\229\143\130\231\148\179\228\188\184\231\187\133\229\145\187\232\142\152\229\168\160\232\175\156\231\160\183\231\179\129\228\187\128\231\165\158\231\148\154\229\174\161\230\178\136\229\169\182\232\176\130\229\147\130\230\184\150\231\159\167\231\148\154\230\133\142\230\184\151\232\130\190\232\156\131\232\145\154\232\131\130\230\164\185",
    "\231\148\159\229\163\176\232\131\156\229\141\135\231\137\178\231\148\165\231\172\153\231\187\179\230\184\145\231\156\129\231\156\154\232\131\156\229\156\163\231\155\155\228\185\152\229\137\169\229\181\138\230\153\159",
    "\229\184\136\232\175\151\229\164\177\230\150\189\229\176\184\230\185\191\231\139\174\229\152\152\232\153\177\232\147\141\233\133\190\233\178\186\230\151\182\229\141\129\229\174\158\228\187\128\232\175\134\233\163\159\231\159\179\230\139\190\232\154\128\229\159\152\232\142\179\231\130\187\233\178\165\228\189\191\229\167\139\229\143\178\233\169\182\229\177\142\231\159\162\232\177\149\230\152\175\228\186\139\228\184\150\229\184\130\229\163\171\229\188\143\232\167\134\228\188\188\231\164\186\229\174\164\229\138\191\232\175\149\233\135\138\233\128\130\230\176\143\233\165\176\233\128\157\232\170\147\229\151\156\228\190\141\229\179\153\228\187\149\230\129\131\230\159\191\232\189\188\230\139\173\229\153\172\229\188\145\232\176\165\232\142\179\232\180\179\233\147\136\232\158\171\232\136\144\231\173\174\230\174\150\229\140\153",
    "\230\148\182\231\134\159\230\137\139\233\166\150\229\174\136\232\137\143\229\143\151\230\142\136\229\148\174\231\152\166\229\175\191\229\133\189\231\139\169\231\187\182",
    "\228\185\166\232\190\147\230\174\138\232\136\146\229\143\148\231\150\143\230\138\146\230\183\145\230\162\179\230\158\162\232\148\172\229\128\143\232\143\189\230\145\133\229\167\157\231\186\190\230\175\185\230\174\179\231\150\139\231\134\159\229\173\176\232\181\142\229\161\190\231\167\171\230\149\176\229\177\158\231\189\178\233\188\160\232\150\175\230\154\145\232\156\128\233\187\141\230\155\153\230\149\176\230\156\175\230\160\145\232\191\176\230\157\159\231\171\150\230\129\149\229\162\133\230\188\177\230\136\141\229\186\182\230\190\141\230\178\173\228\184\168\232\133\167",
    "\229\136\183\229\148\176\232\128\141\229\136\183",
    "\232\161\176\230\145\148\231\148\169\231\142\135\229\184\133\232\159\128",
    "\230\160\147\230\139\180\233\151\169\230\182\174",
    "\229\143\140\233\156\156\229\173\128\230\179\183\231\136\189",
    "\232\176\129\230\176\180\232\175\180\231\168\142\231\157\161",
    "\229\144\174\233\161\186\232\136\156\231\158\172",
    "\232\175\180\230\149\176\230\156\148\231\161\149\231\131\129\233\147\132\229\166\129\232\146\180\230\167\138\230\144\160",
    "\230\128\157\230\150\175\229\143\184\231\167\129\228\184\157\230\146\149\229\142\174\229\152\182\233\184\182\229\146\157\230\190\140\231\188\140\233\148\182\229\142\182\232\155\179\230\173\187\229\155\155\228\188\188\233\163\159\229\175\186\232\130\134\228\188\186\233\165\178\229\151\163\229\183\179\231\165\128\233\169\183\230\179\151\228\191\159\230\177\156\229\133\149\229\167\146\232\128\156\231\172\165\229\142\149",
    "\230\157\190\229\191\170\230\183\158\229\180\167\229\181\169\229\135\135\232\143\152\232\128\184\230\130\154\230\128\130\231\171\166\233\128\129\229\174\139\232\175\181\233\162\130\232\174\188",
    "\230\144\156\232\137\152\233\166\138\229\151\150\230\186\178\233\163\149\233\148\188\232\158\139\230\147\158\229\143\159\232\150\174\229\151\190\231\158\141\229\151\189\230\147\158",
    "\232\139\143\231\168\163\233\133\165\228\191\151\232\175\137\233\128\159\231\180\160\232\130\131\229\174\191\231\188\169\229\161\145\230\186\175\231\178\159\231\176\140\229\164\153\229\151\137\232\176\161\229\131\179\230\132\171\230\182\145\232\148\140\232\167\171",
    "\233\133\184\231\139\187\231\174\151\232\146\156",
    "\232\153\189\229\176\191\232\141\189\231\157\162\231\156\173\230\191\137\233\154\143\233\129\130\233\154\139\231\187\165\233\171\147\229\178\129\231\162\142\233\129\130\231\165\159\233\154\167\233\130\131\231\169\151\231\135\167\232\176\135",
    "\229\173\153\232\141\170\231\139\178\233\163\167\230\141\159\231\172\139\230\166\171\233\154\188",
    "\231\188\169\232\142\142\230\162\173\229\151\166\229\148\134\230\140\178\229\168\145\231\157\131\230\161\171\229\151\141\232\147\145\231\190\167\230\137\128\231\180\162\233\148\129\231\144\144\229\148\162",
    "\228\187\150\229\165\185\229\174\131\232\184\143\229\161\140\233\129\162\230\186\187\233\147\138\232\182\191\229\161\148\233\179\142\231\141\173\232\184\143\230\139\147\230\166\187\229\151\146\232\185\139\230\178\147\230\140\158\233\151\188\230\188\175",
    "\229\143\176\232\131\142\232\139\148\229\143\176\230\138\172\232\139\148\233\130\176\232\150\185\233\170\128\231\130\177\232\183\134\233\178\144\229\145\148\229\164\170\230\128\129\230\179\176\230\177\176\233\133\158\232\130\189\233\146\155",
    "\230\145\138\232\180\170\230\187\169\231\152\171\229\157\141\232\176\136\229\188\185\229\157\155\232\176\173\230\189\173\232\166\131\231\151\176\230\190\185\230\170\128\230\152\153\233\148\172\233\149\161\233\131\175\229\157\166\230\175\175\229\191\144\232\162\146\233\146\189\230\142\162\229\143\185\231\130\173\231\162\179",
    "\230\177\164\232\182\159\233\147\180\233\149\151\232\128\165\231\190\176\229\160\130\229\148\144\231\179\150\232\134\155\229\161\152\230\163\160\230\144\170\230\186\143\232\158\179\231\145\173\230\168\152\233\149\151\232\158\151\233\165\167\233\134\163\232\186\186\229\128\152\230\183\140\229\130\165\229\184\145\232\182\159\231\131\171",
    "\230\182\155\230\142\143\230\187\148\229\143\168\231\132\152\233\159\172\233\165\149\231\187\166\233\128\131\233\153\182\230\161\131\230\183\152\232\144\132\229\149\149\230\180\174\233\188\151\232\174\168\229\165\151",
    "\231\137\185\229\191\145\229\191\146\230\133\157\233\147\189",
    "\229\191\146",
    "\232\133\190\231\150\188\232\151\164\232\170\138\230\187\149",
    "\228\189\147\232\184\162\230\162\175\229\137\148\233\148\145\230\143\144\233\162\152\229\149\188\232\185\132\233\134\141\231\187\168\231\188\135\233\185\136\232\141\145\228\189\147\230\155\191\230\182\149\229\137\131\230\131\149\229\177\137\229\154\143\230\130\140\229\128\156\233\128\150\231\187\168\232\163\188",
    "\229\164\169\230\183\187\231\148\176\229\161\171\231\148\156\230\129\172\228\189\131\233\152\151\231\149\139\233\146\191\232\133\134\232\136\148\229\191\157\230\174\132\230\142\173",
    "\230\140\145\228\189\187\231\165\167\230\157\161\232\176\131\232\191\162\233\178\166\232\139\149\233\171\171\233\190\134\232\156\169\231\172\164\230\140\145\231\170\149\232\183\179\231\156\186\231\178\156",
    "\232\180\180\229\184\150\232\144\156\233\147\129\229\184\150\229\184\150\233\164\174",
    "\229\144\172\229\142\133\230\177\128\231\131\131\229\129\156\229\186\173\228\186\173\229\169\183\229\187\183\233\156\134\232\156\147\232\145\182\232\142\155\230\140\186\232\137\135\231\148\186\233\147\164\230\162\131\230\162\131",
    "\233\128\154\230\129\171\229\151\181\229\144\140\231\171\165\229\189\164\233\147\156\230\161\144\231\158\179\228\189\159\233\133\174\228\190\151\228\187\157\229\158\140\232\140\188\229\179\146\230\189\188\231\160\188\231\187\159\231\173\146\230\161\182\230\141\133\228\190\151\229\144\140\233\128\154\231\151\155\230\129\184",
    "\229\129\183\229\164\180\230\138\149\233\170\176\233\146\173\233\128\143",
    "\231\170\129\231\167\131\229\135\184\229\155\190\233\128\148\229\190\146\229\177\160\230\182\130\232\141\188\232\143\159\233\133\180\229\156\159\229\144\144\233\146\141\229\144\144\229\133\148\229\160\141\232\143\159",
    "\230\185\141\229\155\162\230\138\159\231\150\131\229\189\150",
    "\230\142\168\229\191\146\233\162\147\232\133\191\233\128\128\232\164\170\232\156\149\231\133\186",
    "\229\144\158\230\154\190\229\177\175\233\165\168\232\135\128\229\155\164\232\177\154\230\176\189\232\164\170",
    "\230\137\152\232\132\177\230\139\150\228\185\135\233\153\128\232\136\181\233\169\188\231\160\163\233\169\174\230\178\177\232\183\142\229\157\168\233\184\181\230\169\144\228\189\151\233\147\138\233\133\161\230\159\129\233\188\141\229\166\165\230\164\173\229\186\185\233\173\132\230\139\147\229\148\190\230\159\157\231\174\168",
    "\230\140\150\229\147\135\229\135\185\229\168\178\232\155\153\230\180\188\229\168\131\231\147\166\228\189\164\231\147\166\232\162\156\232\133\189\229\147\135",
    "\230\173\170\229\180\180\229\164\150",
    "\230\185\190\229\188\175\232\156\191\229\137\156\232\177\140\229\174\140\231\142\169\233\161\189\228\184\184\231\186\168\232\138\132\231\131\183\230\153\154\231\162\151\230\140\189\229\169\137\230\131\139\229\174\155\232\142\158\229\168\169\231\149\185\231\154\150\231\187\190\231\144\172\232\132\152\232\143\128\228\184\135\232\133\149\232\148\147",
    "\230\177\170\229\176\162\231\142\139\229\191\152\228\186\161\232\138\146\229\190\128\231\189\145\230\158\137\230\131\152\231\189\148\232\190\139\233\173\141\230\156\155\231\142\139\229\190\128\229\191\152\230\151\186\229\166\132",
    "\229\167\148\229\168\129\229\190\174\229\141\177\229\183\141\232\144\142\229\129\142\232\150\135\233\128\182\231\133\168\229\180\180\232\145\179\233\154\136\228\184\186\231\187\180\229\155\180\229\148\175\232\191\157\233\159\166\230\131\159\229\184\183\229\184\143\229\156\169\229\155\151\230\189\141\230\161\133\229\181\172\233\151\177\230\178\169\230\182\160\229\167\148\228\188\159\229\148\175\229\176\190\231\142\174\228\188\170\231\130\156\231\186\172\232\144\142\229\168\147\232\139\135\231\140\165\231\151\191\233\159\170\230\180\167\233\154\151\232\175\191\232\137\137\233\178\148\228\184\186\228\189\141\230\156\170\229\145\179\229\141\171\232\176\147\233\129\151\230\133\176\233\173\143\232\148\154\231\149\143\232\131\131\229\150\130\229\176\137\230\184\173\231\140\172\232\187\142",
    "\230\184\169\231\152\159\230\150\135\233\151\187\231\186\185\232\154\138\233\155\175\231\146\186\233\152\140\231\168\179\229\144\187\231\180\138\229\136\142\233\151\174\231\186\185\230\177\182\231\146\186",
    "\231\191\129\229\151\161\232\147\138\231\147\174\232\149\185",
    "\231\170\157\230\182\161\232\156\151\229\150\148\229\128\173\230\140\157\232\142\180\229\147\166\230\136\145\230\143\161\229\141\167\229\147\166\230\184\165\230\178\131\230\150\161\229\185\132\232\130\159\231\161\170\233\190\140",
    "\230\150\188\230\129\182\229\177\139\230\177\161\228\185\140\229\183\171\229\145\156\232\175\172\229\133\128\233\146\168\233\130\172\229\156\172\230\151\160\228\186\161\229\144\180\229\144\190\230\141\130\230\175\139\230\162\167\229\148\148\232\138\156\230\181\175\232\156\136\233\188\175\228\186\148\230\173\166\229\141\136\232\136\158\228\188\141\228\190\174\230\141\130\229\166\169\229\191\164\233\185\137\231\137\190\232\191\149\229\186\145\230\128\131\228\187\181\231\137\169\229\138\161\232\175\175\230\129\182\230\130\159\228\185\140\233\155\190\229\139\191\229\157\158\230\136\138\229\133\128\230\153\164\233\185\156\231\151\166\229\175\164\233\170\155\232\138\180\230\157\140\231\132\144\233\152\162\229\169\186\233\139\136",
    "\232\165\191\230\129\175\229\184\140\229\144\184\230\131\156\231\168\128\230\130\137\230\158\144\229\164\149\231\137\186\232\133\138\230\152\148\231\134\153\229\133\174\230\186\170\229\152\187\233\148\161\230\153\176\230\168\168\231\134\132\232\134\157\230\160\150\233\131\151\231\138\128\230\155\166\229\165\154\231\190\178\229\148\143\232\185\138\230\183\133\231\154\153\230\177\144\229\172\137\232\140\156\231\134\185\231\131\175\231\191\149\232\159\139\230\173\153\230\181\160\229\131\150\231\169\184\232\156\165\232\158\133\232\143\165\232\136\190\231\159\189\231\178\158\231\161\146\233\134\175\230\172\183\233\188\183\229\184\173\228\185\160\232\162\173\229\170\179\230\170\132\233\154\176\232\167\139\229\150\156\230\180\151\231\166\167\229\190\153\231\142\186\229\177\163\232\145\184\232\147\176\233\147\163\231\179\187\231\187\134\230\136\143\233\154\153\233\165\169\233\152\139\231\166\138\232\136\132",
    "\231\158\142\232\153\190\229\145\183\229\179\161\228\190\160\231\139\173\233\156\158\230\154\135\232\190\150\233\129\144\229\140\163\233\187\160\231\145\149\231\139\142\231\161\150\231\152\149\230\159\153\228\184\139\229\164\143\229\144\147\229\142\166\229\148\172\231\189\133",
    "\229\133\136\233\178\156\228\187\153\230\142\128\231\186\164\230\154\185\232\142\182\233\148\168\230\176\153\231\165\134\231\177\188\233\133\176\232\183\185\233\151\178\232\180\164\229\171\140\229\146\184\229\188\166\229\168\180\232\161\148\230\182\142\232\136\183\233\185\135\231\151\171\230\152\190\233\153\169\233\178\156\230\180\151\232\183\163\231\140\131\232\151\147\233\147\163\231\135\185\232\154\172\231\173\133\229\134\188\231\142\176\232\167\129\231\186\191\233\153\144\229\142\191\231\140\174\229\174\170\233\153\183\231\190\161\233\166\133\232\133\186\229\178\152\232\139\139\233\156\176",
    "\231\155\184\233\166\153\228\185\161\231\174\177\229\142\162\230\185\152\233\149\182\232\165\132\233\170\167\232\145\153\232\138\151\231\188\131\233\153\141\232\175\166\231\165\165\231\191\148\229\186\160\230\131\179\229\147\141\228\186\171\233\163\168\233\165\183\233\178\158\231\155\184\229\144\145\232\177\161\229\131\143\233\161\185\229\183\183\230\169\161\232\159\147",
    "\230\182\136\233\148\128\230\189\135\232\130\150\232\144\167\229\174\181\229\137\138\229\154\163\233\128\141\231\161\157\233\156\132\229\147\174\230\158\173\233\170\129\231\174\171\230\158\181\229\147\147\232\155\184\231\187\161\233\173\136\230\183\134\229\180\164\229\176\143\230\153\147\231\173\177\231\172\145\230\160\161\230\149\136\232\130\150\229\173\157\229\149\184",
    "\228\186\155\230\173\135\230\165\148\232\157\142\229\141\143\233\158\139\230\144\186\230\150\156\232\131\129\232\176\144\233\130\170\230\140\159\229\129\149\230\146\183\229\139\176\233\162\137\231\188\172\229\134\153\232\161\128\229\134\153\232\167\163\232\176\162\230\179\132\229\165\145\230\162\176\229\177\145\229\141\184\230\135\136\230\179\187\228\186\181\232\159\185\233\130\130\230\166\173\231\128\163\232\150\164\231\135\174\232\186\158\229\187\168\231\187\129\230\184\171\230\166\141\231\141\172",
    "\229\191\131\230\150\176\230\172\163\232\190\155\232\150\170\233\166\168\233\145\171\232\138\175\230\152\149\229\191\187\230\173\134\233\148\140\229\175\187\233\149\161\228\191\161\232\138\175\232\161\133\229\155\159",
    "\229\133\180\230\152\159\232\133\165\230\131\186\231\140\169\232\161\140\229\189\162\229\158\139\229\136\145\233\130\162\233\153\137\232\141\165\233\165\167\231\161\142\231\156\129\233\134\146\230\147\164\230\128\167\229\133\180\229\167\147\229\185\184\230\157\143\230\130\187\232\141\135",
    "\229\133\132\232\131\184\229\135\182\229\140\136\230\177\185\232\138\142\233\155\132\231\134\138",
    "\228\191\174\228\188\145\231\190\158\229\146\187\233\166\144\229\186\165\233\184\186\232\178\133\233\171\185\229\174\191\230\156\189\231\167\128\232\162\150\229\174\191\232\135\173\231\187\163\233\148\136\229\151\133\229\178\171\230\186\180",
    "\233\156\128\233\161\187\232\153\154\229\144\129\229\152\152\229\162\159\230\136\140\232\131\165\231\160\137\229\156\169\231\155\177\233\161\188\229\190\144\232\174\184\230\181\146\230\160\169\232\175\169\231\179\136\233\134\145\231\187\173\229\186\143\231\187\170\232\147\132\229\143\153\231\149\156\230\129\164\231\181\174\230\151\173\229\169\191\233\133\151\231\133\166\230\180\171\230\186\134\229\139\150\232\147\191",
    "\229\174\163\229\150\167\232\189\169\232\144\177\230\154\132\232\176\150\230\143\142\229\132\135\231\133\138\230\151\139\230\130\172\231\142\132\230\188\169\231\146\135\231\151\131\233\128\137\231\153\163\230\151\139\229\136\184\231\130\171\230\184\178\231\187\154\231\156\169\233\147\137\230\179\171\231\162\185\230\165\166\233\149\159",
    "\229\137\138\233\157\180\232\150\155\229\173\166\231\169\180\229\153\177\232\184\133\230\179\182\233\155\170\233\179\149\232\161\128\232\176\145",
    "\231\134\143\229\139\139\232\141\164\233\134\186\232\150\176\229\159\153\230\155\155\231\170\168\231\141\175\229\175\187\232\175\162\229\183\161\229\190\170\230\151\172\233\169\175\232\141\128\229\179\139\230\180\181\230\129\130\233\131\135\230\181\148\233\178\159\232\174\173\232\191\133\232\174\175\233\128\138\231\134\143\230\174\137\229\183\189\229\190\135\230\177\155\232\149\136\230\181\154",
    "\229\142\139\233\155\133\229\145\128\230\138\188\233\184\166\229\147\145\233\184\173\228\184\171\229\158\173\230\161\160\231\137\153\230\182\175\229\180\150\232\138\189\232\161\153\231\157\154\228\188\162\229\178\136\231\144\138\232\154\156\233\155\133\231\158\167\229\140\185\231\151\150\231\150\139\228\186\154\229\142\139\232\174\182\232\189\167\229\168\133\232\191\147\230\143\160\230\176\169\231\160\145\229\145\128",
    "\231\131\159\231\135\149\229\146\189\230\174\183\231\132\137\230\183\185\233\152\137\232\133\140\229\171\163\232\131\173\230\185\174\233\152\143\233\132\162\232\143\184\229\180\166\230\129\185\232\168\128\228\184\165\231\160\148\229\187\182\230\178\191\233\162\156\231\130\142\233\152\142\231\155\144\229\178\169\233\147\133\232\156\146\230\170\144\229\166\141\231\173\181\232\138\171\233\151\171\233\152\189\231\156\188\230\188\148\230\142\169\232\161\141\229\165\132\228\191\168\229\129\131\233\173\135\233\188\185\229\133\150\233\131\190\231\144\176\231\189\168\229\142\163\229\137\161\233\188\189\231\160\148\233\170\140\230\178\191\229\142\140\231\135\149\229\174\180\229\146\189\233\155\129\231\132\176\232\137\179\232\176\154\229\189\166\231\132\177\230\153\143\229\148\129\231\160\154\229\160\176\232\181\157\233\164\141\230\187\159\233\133\189\232\176\179",
    "\229\164\174\230\179\177\231\167\167\233\184\175\230\174\131\233\158\133\230\180\139\233\152\179\230\157\168\230\137\172\231\190\138\231\150\161\228\189\175\231\131\138\229\190\137\231\130\128\232\155\152\229\133\187\228\187\176\231\151\146\230\176\167\230\160\183\230\188\190\230\129\153\231\131\138\230\128\143\233\158\133",
    "\232\166\129\231\186\166\233\130\128\232\133\176\229\164\173\229\166\150\229\144\134\229\185\186\230\145\135\233\129\165\229\167\154\233\153\182\229\176\167\232\176\163\231\145\182\231\170\145\232\130\180\228\190\165\233\147\171\231\143\167\232\189\186\231\136\187\229\190\173\231\185\135\233\179\144\229\146\172\230\157\179\231\170\136\232\136\128\229\180\190\232\166\129\232\141\175\232\128\128\233\146\165\233\185\158\230\155\156\231\150\159",
    "\232\128\182\229\153\142\230\164\176\230\142\150\231\136\183\232\128\182\233\130\170\230\143\182\233\147\152\228\185\159\233\135\142\229\134\182\228\184\154\229\164\156\229\143\182\233\161\181\230\182\178\229\146\189\229\147\151\230\155\179\230\139\189\231\131\168\230\142\150\232\133\139\232\176\146\233\130\186\233\157\165\230\153\148",
    "\228\184\128\229\140\187\232\161\163\228\190\157\230\164\133\228\188\138\230\188\170\229\146\191\230\143\150\229\153\171\231\140\151\229\163\185\233\147\177\230\172\185\233\187\159\231\167\187\231\150\145\233\129\151\229\174\156\228\187\170\232\155\135\229\167\168\229\164\183\230\128\161\233\162\144\229\189\157\229\146\166\232\180\187\232\191\164\231\151\141\232\131\176\230\178\130\233\165\180\229\156\175\232\141\145\232\175\146\231\156\153\229\182\183\228\187\165\229\183\178\232\161\163\229\176\190\230\164\133\231\159\163\228\185\153\232\154\129\229\128\154\232\191\164\232\155\190\230\151\150\232\139\161\233\146\135\232\136\163\233\133\143\230\132\143\228\185\137\232\174\174\230\152\147\232\161\163\232\137\186\232\175\145\229\188\130\231\155\138\228\186\166\228\186\191\229\191\134\232\176\138\230\138\145\231\191\188\229\189\185\232\137\190\230\186\162\230\175\133\232\163\148\233\128\184\232\189\182\229\188\136\231\191\140\231\150\171\231\187\142\228\189\154\229\165\149\231\134\160\232\175\163\229\188\139\233\169\191\230\135\191\229\145\147\229\177\185\232\150\143\229\153\171\233\149\146\231\188\162\233\130\145\232\135\134\229\136\136\231\190\191\228\187\161\229\179\132\230\128\191\230\130\146\232\130\132\228\189\190\230\174\170\230\140\185\229\159\184\229\138\147\233\149\177\231\152\151\231\153\148\231\191\138\232\156\180\229\151\140\231\191\179",
    "\229\155\160\233\159\179\231\131\159\233\152\180\229\167\187\230\174\183\232\140\181\232\141\171\229\150\145\230\185\174\230\176\164\229\160\153\230\180\135\233\147\159\233\147\182\229\144\159\229\175\133\230\183\171\229\158\160\233\132\158\233\156\170\231\139\186\229\164\164\229\156\187\233\190\136\229\188\149\233\154\144\233\165\174\231\152\190\230\174\183\229\176\185\232\154\147\229\144\178\229\141\176\233\165\174\232\141\171\232\131\164\232\140\154\231\170\168",
    "\229\186\148\232\139\177\233\185\176\229\169\180\230\168\177\232\134\186\232\142\186\231\189\130\233\185\166\231\188\168\231\145\155\231\146\142\230\146\132\229\152\164\232\144\165\232\191\142\232\181\162\231\155\136\232\157\135\232\142\185\232\141\167\232\144\164\232\144\166\231\128\155\230\165\185\229\172\180\232\140\148\230\187\162\230\189\134\232\141\165\232\147\165\229\189\177\233\162\150\233\162\141\231\152\191\233\131\162\229\186\148\231\161\172\230\152\160\229\170\181",
    "\232\130\178\229\147\159\229\148\183\229\147\159",
    "\230\139\165\229\186\184\228\189\163\233\155\141\232\135\131\233\130\149\233\149\155\229\162\137\230\133\181\231\151\136\229\163\133\233\179\153\233\165\148\229\150\129\230\176\184\229\139\135\230\182\140\232\184\138\230\179\179\229\146\143\228\191\145\230\129\191\231\148\172\232\155\185\231\148\168\228\189\163",
    "\228\188\152\229\185\189\229\191\167\230\130\160\230\148\184\229\145\166\231\148\177\230\184\184\230\178\185\233\130\174\229\176\164\231\138\185\230\159\154\233\177\191\232\142\184\229\176\162\233\147\128\231\140\183\231\150\163\232\154\176\232\157\163\232\157\164\231\185\135\232\142\156\230\156\137\229\143\139\233\187\157\233\133\137\232\142\160\231\137\150\233\147\149\229\141\163\230\156\137\229\143\136\229\143\179\229\185\188\232\175\177\228\189\145\230\159\154\229\155\191\233\188\172\229\174\165\228\190\145\232\154\180\233\135\137",
    "\230\150\188\229\144\129\232\191\130\230\183\164\231\186\161\231\152\128\228\186\142\228\184\142\228\189\153\228\186\136\233\177\188\230\132\154\232\136\134\229\168\177\228\191\158\230\132\137\233\166\128\233\128\190\230\184\148\230\184\157\228\191\158\232\144\184\231\145\156\233\154\133\230\143\132\230\166\134\232\153\158\231\166\186\232\176\128\232\133\180\231\171\189\229\166\164\232\135\190\230\172\164\232\167\142\231\155\130\231\170\172\232\157\147\229\181\155\231\139\179\232\136\129\233\155\169\228\184\142\232\175\173\233\155\168\228\186\136\229\174\135\231\190\189\231\166\185\229\156\132\229\177\191\233\190\137\228\188\155\229\156\137\229\186\190\231\152\144\231\170\179\228\191\163\228\184\142\232\175\173\232\130\178\233\129\135\231\139\177\233\155\168\230\172\178\233\162\132\231\142\137\230\132\136\232\176\183\229\159\159\232\170\137\229\144\129\232\148\154\229\175\147\232\177\171\231\178\165\233\131\129\229\150\187\232\163\149\230\181\180\229\190\161\233\169\173\229\176\137\232\176\149\230\175\147\229\166\170\229\179\170\232\138\139\230\152\177\231\133\156\231\134\168\231\135\160\232\143\128\232\147\163\233\165\171\233\152\136\233\172\187\232\129\191\233\146\176\233\185\134\233\185\172\232\156\174",
    "\229\134\164\230\184\138\233\184\179\231\156\162\233\184\162\231\174\162\229\145\152\229\133\131\229\142\159\229\155\173\230\186\144\229\156\134\231\188\152\230\143\180\232\162\129\231\140\191\229\158\163\232\190\149\230\178\133\229\170\155\232\138\171\230\169\188\229\156\156\229\161\172\231\136\176\232\158\136\233\188\139\232\191\156\233\153\162\230\132\191\230\128\168\232\139\145\229\170\155\230\142\190\229\158\184\231\145\151",
    "\231\186\166\230\155\176\232\175\180\230\156\136\228\185\144\232\182\138\233\152\133\232\183\131\230\130\166\229\178\179\231\178\164\233\146\165\229\136\150\231\128\185\230\160\142\230\168\190\233\190\160\233\146\186",
    "\230\153\149\230\176\178\229\145\152\228\186\145\229\140\128\231\173\160\232\138\184\232\128\152\231\186\173\230\152\128\233\131\167\229\133\129\233\153\168\230\174\146\231\139\129\229\145\152\232\191\144\229\157\135\233\159\181\230\153\149\229\173\149\232\149\180\233\133\157\230\132\160\231\134\168\233\131\147\233\159\171\230\129\189",
    "\230\137\142\229\146\130\229\140\157\230\139\182\230\157\130\229\146\177\231\160\184\229\146\139",
    "\231\129\190\229\147\137\230\160\189\231\148\190\232\189\189\228\187\148\229\174\176\229\180\189\229\156\168\229\134\141\232\189\189",
    "\231\176\170\231\179\140\229\146\177\230\148\146\230\139\182\230\152\157\232\182\177\232\181\158\230\154\130\231\147\146\233\140\190\229\146\177",
    "\232\181\131\232\135\167\233\148\151\233\169\181\232\151\143\232\132\143\232\145\172\229\165\152",
    "\233\129\173\231\179\159\229\135\191\230\151\169\230\190\161\230\158\163\232\154\164\232\151\187\231\188\178\233\128\160\231\129\182\232\186\129\229\153\170\231\154\130\231\135\165\229\148\163",
    "\229\136\153\232\180\163\230\179\189\230\139\169\229\146\139\229\149\167\232\191\174\229\184\187\232\181\156\231\172\174\231\174\166\232\136\180\228\190\167\228\187\132\230\152\131",
    "\232\180\188",
    "\230\128\142\232\176\174",
    "\230\155\190\229\162\158\230\134\142\231\188\175\231\189\190\232\181\160\231\187\188\231\188\175\231\148\145\233\148\131",
    "\230\159\165\230\137\142\229\146\139\230\184\163\229\150\179\230\143\184\230\165\130\229\147\179\229\144\146\233\189\132\231\130\184\230\137\142\230\156\173\229\150\139\232\189\167\233\151\184\233\147\161\231\156\168\231\160\159\231\130\184\229\146\139\232\175\136\228\185\141\232\156\161\230\160\133\230\166\168\230\159\158\229\144\146\229\146\164\231\151\132\232\154\177",
    "\230\145\152\228\190\167\230\150\139\230\139\169\229\174\133\231\191\159\231\170\132\229\128\186\231\165\173\229\175\168\231\160\166\231\152\181",
    "\229\141\160\230\178\190\231\178\152\231\158\187\232\169\185\230\175\161\232\176\181\230\151\131\229\177\149\230\150\169\232\190\151\231\155\143\229\180\173\230\144\140\230\136\152\231\171\153\229\141\160\233\162\164\231\187\189\230\185\155\232\152\184\230\160\136",
    "\229\188\160\231\171\160\229\189\176\231\146\139\232\159\145\230\168\159\230\188\179\229\171\156\233\132\163\231\141\144\233\149\191\230\142\140\230\182\168\228\187\137\228\184\136\230\182\168\229\184\144\233\154\156\232\180\166\232\131\128\228\187\151\230\157\150\231\152\180\229\182\130\229\185\155",
    "\231\157\128\230\139\155\230\156\157\229\152\178\230\152\173\233\146\138\229\149\129\231\157\128\230\137\190\231\136\170\230\178\188\231\133\167\232\181\181\229\143\172\231\189\169\229\133\134\232\130\135\232\175\143\230\163\185\231\172\138",
    "\230\138\152\233\129\174\232\156\135\230\138\152\229\147\178\232\190\153\232\190\132\232\176\170\232\155\176\230\145\186\231\163\148\232\156\135\232\128\133\232\164\182\233\148\151\232\181\173\232\191\153\230\181\153\232\148\151\233\185\167\230\159\152\231\157\128",
    "\232\191\153",
    "\231\156\159\233\146\136\231\143\141\230\150\159\232\180\158\228\190\166\231\148\132\232\135\187\231\174\180\231\160\167\230\161\162\230\186\177\232\147\129\230\164\185\230\166\155\232\131\151\231\165\175\230\181\136\232\175\138\230\158\149\231\150\185\231\188\156\231\149\155\232\189\184\231\168\185\233\152\181\233\149\135\233\156\135\229\156\179\230\140\175\232\181\136\230\156\149\233\184\169",
    "\230\173\163\228\186\137\229\190\129\228\184\129\230\140\163\231\151\135\231\157\129\229\190\181\232\146\184\230\128\148\231\173\157\233\147\174\229\179\165\231\139\176\233\146\178\233\178\173\230\149\180\230\139\175\230\148\191\230\173\163\232\175\129\230\140\163\233\131\145\231\151\135\230\128\148\233\147\174\232\175\164\229\184\167",
    "\228\185\139\229\143\170\231\159\165\230\140\135\230\148\175\231\187\135\230\176\143\230\158\157\230\177\129\230\142\183\232\138\157\229\144\177\232\130\162\232\132\130\232\156\152\230\160\128\229\141\174\232\131\157\231\165\151\231\155\180\230\140\135\232\129\140\229\128\188\230\137\167\230\164\141\230\174\150\228\190\132\232\184\175\230\145\173\231\181\183\232\183\150\229\159\180\229\143\170\230\140\135\231\186\184\230\173\162\229\157\128\230\151\168\229\190\181\232\182\190\229\146\171\232\138\183\230\158\179\231\165\137\232\189\181\233\187\185\233\133\175\231\159\165\232\135\179\229\136\182\232\175\134\230\178\187\229\191\151\232\135\180\232\180\168\230\153\186\231\189\174\231\167\169\230\187\158\229\184\156\231\168\154\230\140\154\230\142\183\229\179\153\231\170\146\231\130\153\231\151\148\230\160\137\230\161\142\229\184\153\232\189\190\232\180\189\231\151\163\232\177\184\233\153\159\229\191\174\229\189\152\232\134\163\233\155\137\233\184\183\233\170\152\232\155\173\232\184\172\233\131\133\232\167\175",
    "\228\184\173\231\187\136\233\146\159\229\191\160\232\161\183\233\148\186\231\155\133\229\191\170\232\158\189\232\136\175\231\167\141\232\130\191\232\184\181\229\134\162\228\184\173\233\135\141\228\188\151\228\187\178",
    "\229\145\168\229\183\158\230\180\178\231\178\165\232\136\159\232\175\140\229\149\129\232\189\180\229\166\175\231\162\161\232\130\152\229\184\154\231\154\177\233\170\164\232\189\180\229\174\153\229\146\146\230\152\188\232\131\132\231\186\163\231\187\137\232\141\174\231\177\128\231\185\135\233\133\142",
    "\232\175\184\230\156\177\231\143\160\231\140\170\230\160\170\232\155\155\230\180\153\232\175\155\233\147\162\232\140\177\233\130\190\230\189\180\230\167\160\230\169\165\228\190\143\230\156\175\233\128\144\231\173\145\231\171\185\231\131\155\232\186\133\231\171\186\232\136\179\231\152\131\228\184\187\229\177\158\231\133\174\229\152\177\231\158\169\230\139\132\232\164\154\230\184\154\233\186\136\228\189\143\230\179\168\229\138\169\232\145\151\233\169\187\231\165\157\231\173\145\230\159\177\233\147\184\228\188\171\232\180\174\231\174\184\231\130\183\232\155\128\230\157\188\231\191\165\232\139\142\231\150\176",
    "\230\138\147\230\140\157\231\136\170",
    "\230\139\189\232\189\172\230\155\179\230\139\189\229\152\172",
    "\228\184\147\231\160\150\233\162\155\232\189\172\228\188\160\232\189\172\232\181\154\230\146\176\230\178\140\231\175\134\229\149\173\233\166\148",
    "\232\163\133\229\186\132\229\166\134\230\161\169\229\165\152\231\138\182\229\163\174\230\146\158\229\185\162\229\131\174\230\136\134",
    "\232\191\189\233\148\165\233\154\185\230\164\142\233\170\147\229\157\160\231\188\128\232\181\152\230\131\180\231\188\146",
    "\229\177\175\232\176\134\232\130\171\231\170\128\229\135\134",
    "\230\161\140\230\141\137\229\141\147\230\139\153\230\182\191\231\132\175\229\128\172\231\157\128\232\145\151\231\144\162\231\188\180\231\129\188\233\133\140\230\181\138\230\191\175\232\140\129\229\149\132\230\150\171\233\149\175\232\175\188\231\166\154\230\147\162\230\181\158",
    "\232\181\132\229\146\168\230\187\139\228\187\148\229\167\191\229\144\177\229\133\185\229\173\156\232\176\152\229\145\178\233\190\135\233\148\177\232\190\142\230\183\132\233\171\173\232\181\128\229\173\179\231\178\162\232\182\145\232\167\156\232\168\190\231\188\129\233\178\187\229\181\171\229\173\144\231\180\171\228\187\148\230\162\147\229\167\138\231\177\189\230\187\147\231\167\173\231\172\171\232\128\148\232\140\136\232\168\190\232\135\170\229\173\151\230\184\141\230\129\163\231\156\166",
    "\229\174\151\232\184\170\231\187\188\230\163\149\233\172\131\230\158\158\232\133\153\230\128\187\229\129\172\231\186\181\231\178\189",
    "\233\130\185\232\175\185\233\153\172\233\132\185\233\169\186\233\178\176\232\181\176\229\165\143\230\143\141",
    "\231\167\159\232\143\185\232\182\179\230\151\143\229\141\146\233\149\158\231\187\132\231\165\150\233\152\187\232\175\133\228\191\142",
    "\233\146\187\232\186\156\231\186\130\231\188\181\232\181\154\233\146\187\230\148\165",
    "\229\160\134\229\152\180\229\146\128\232\167\156\230\156\128\231\189\170\233\134\137\232\149\158",
    "\229\176\138\233\129\181\230\168\189\233\179\159\230\146\153",
    "\228\189\156\229\152\172\228\189\156\230\152\168\231\144\162\231\172\174\229\183\166\228\189\144\230\146\174\228\189\156\229\129\154\229\157\144\229\186\167\229\135\191\230\159\158\230\128\141\232\131\153\233\152\188\229\148\145\231\165\154\233\133\162"
  },
  isPattern = function(text)
    if text == "." then
      return
    end
  end,
  Search = function(text, sourceTable, isSearchPinyin)
    local print = Android:Localize()
    print("SearchAlgorithm.Search(): text = ", text)
    print("SearchAlgorithm.Search(): sourceTable = ", sourceTable)
    if not text or text == "" then
      ShowGameTips(GetS(21739))
      return
    end
    local this = SearchAlgorithm
    local searchResult = {}
    local isChinese = true
    isChinese = this.judgeChinese(text)
    print("SearchAlgorithm.Search(): isChinese = ", isChinese)
    print("SearchAlgorithm.Search(): #text = ", #text)
    if isChinese then
      print("SearchAlgorithm.Search(): \228\184\173\230\150\135\230\144\156\231\180\162")
      print(string.len(text))
      if string.len(text) > 45 then
        text = string.sub(text, 1, 45)
      end
    else
      print("SearchAlgorithm.Search(): \232\139\177\230\150\135\230\144\156\231\180\162")
      print(string.len(text))
      if string.len(text) > 45 then
        text = string.sub(text, 1, 45)
      end
    end
    print("SearchAlgorithm.Search(): text = ", text)
    local language = get_game_lang()
    print("SearchAlgorithm.Search(): language = ", language)
    print("SearchAlgorithm.Search(): type(language) = ", type(language))
    print("SearchAlgorithm.Search(): closePinyinSearch = ", closePinyinSearch)
    if get_game_lang() ~= 0 and get_game_lang() ~= 2 then
      searchResult = this.searchEnglish(text, sourceTable)
    elseif isChinese or tonumber(text) ~= nil then
      searchResult = this.searchChinese(text, sourceTable)
    elseif (isSearchPinyin == true or closePinyinSearch == false) and string.match(text, "%a+") then
      searchResult = this.searchPinyin(text, sourceTable)
    end
    print("SearchAlgorithm.Search(): searchResult = ", searchResult)
    return searchResult
  end,
  SearchForVisualCode = function(text, sourceTable)
    local print = Android:Localize()
    print("SearchAlgorithm.SearchForVisualCode(): text = ", text)
    print("SearchAlgorithm.SearchForVisualCode(): sourceTable = ", sourceTable)
    if text == "" then
      ShowGameTips(GetS(21739))
      return
    end
    text = string.gsub(text, "%%", "")
    local this = SearchAlgorithm
    local searchResult = {}
    local isChinese = true
    isChinese = this.judgeChinese(text)
    print("SearchAlgorithm.SearchForVisualCode(): isChinese = ", isChinese)
    print("SearchAlgorithm.SearchForVisualCode(): #text = ", #text)
    if isChinese then
      print("SearchAlgorithm.SearchForVisualCode(): \228\184\173\230\150\135\230\144\156\231\180\162")
      print(string.len(text))
      if string.len(text) > 45 then
        text = string.sub(text, 1, 45)
      end
    else
      print("SearchAlgorithm.SearchForVisualCode(): \232\139\177\230\150\135\230\144\156\231\180\162")
      print(string.len(text))
      if string.len(text) > 45 then
        text = string.sub(text, 1, 45)
      end
    end
    print("SearchAlgorithm.SearchForVisualCode(): text = ", text)
    local language = get_game_lang()
    print("SearchAlgorithm.SearchForVisualCode(): language = ", language)
    print("SearchAlgorithm.SearchForVisualCode(): type(language) = ", type(language))
    print("SearchAlgorithm.SearchForVisualCode(): closePinyinSearch = ", closePinyinSearch)
    if get_game_lang() ~= 0 and get_game_lang() ~= 2 or not isChinese then
      searchResult = this.searchEnglish(text, sourceTable)
    elseif isChinese or tonumber(text) ~= nil then
      searchResult = this.searchChinese(text, sourceTable)
    end
    print("SearchAlgorithm.SearchForVisualCode(): searchResult = ", searchResult)
    return searchResult
  end,
  searchChinese = function(text, sourceTable)
    local print = Android:Localize()
    print("SearchAlgorithm.searchChinese(): text = ", text)
    print("SearchAlgorithm.searchChinese(): sourceTable = ", sourceTable)
    local idList = {}
    local ItemNameList = sourceTable.ItemNameList
    local ItemDescList = sourceTable.ItemDescList
    print("SearchAlgorithm.searchChinese(): ItemNameList = ", ItemNameList)
    print("SearchAlgorithm.searchChinese(): ItemDescList = ", ItemDescList)
    local ItemGetWayList = {}
    if sourceTable.ItemGetWayList then
      ItemGetWayList = sourceTable.ItemGetWayList
    end
    if text == nil or sourceTable == nil then
      return
    end
    if ItemNameList and next(ItemNameList) ~= nil then
      for k, v in pairs(ItemNameList) do
        if string.find(v, text) ~= nil then
          table.insert(idList, 1, k)
        elseif ItemDescList then
          local desc = ItemDescList[k]
          if desc ~= nil then
            if string.find(desc, text) ~= nil then
              table.insert(idList, k)
            elseif ItemGetWayList then
              local getway = ItemGetWayList[k]
              if getway ~= nil and string.find(getway, text) ~= nil then
                table.insert(idList, k)
              end
            end
          elseif ItemGetWayList then
            local getway = ItemGetWayList[k]
            if getway ~= nil and string.find(getway, text) ~= nil then
              table.insert(idList, k)
            end
          end
        end
      end
    end
    print("SearchAlgorithm.searchChinese(): idList = ", idList)
    return idList
  end,
  searchEnglish = function(text, sourceTable)
    print("SearchAlgorithm.searchEnglish()", text, sourceTable)
    local idList = {}
    local ItemNameList = sourceTable.ItemNameList
    local ItemDescList = sourceTable.ItemDescList
    if text == nil or sourceTable == nil then
      return
    end
    text = string.lower(text)
    if ItemNameList and next(ItemNameList) ~= nil then
      for k, v in pairs(ItemNameList) do
        if string.find(string.lower(v), text) ~= nil then
          table.insert(idList, 1, k)
        elseif ItemDescList then
          local desc = ItemDescList[k]
          if desc == nil then
            break
          end
          if string.find(string.lower(desc), text) ~= nil then
            table.insert(idList, k)
          end
        end
      end
    end
    return idList
  end,
  searchPinyin = function(text, sourceTable)
    print("SearchAlgorithm.searchPinyin()", text)
    local idList = {}
    local this = SearchAlgorithm
    local ItemNamePinyinList = sourceTable.ItemNamePinyinList
    local ItemDescPinyinList = sourceTable.ItemDescPinyinList
    local ItemNamePinyinInitialsList = sourceTable.ItemNamePinyinInitialsList
    local ItemDescPinyinInitialsList = sourceTable.ItemDescPinyinInitialsList
    if text == nil or ItemNamePinyinList == nil then
      return
    end
    text = string.lower(text)
    if ItemNamePinyinList and next(ItemNamePinyinList) ~= nil then
      for k, v in pairs(ItemNamePinyinList) do
        if string.find(v, text) ~= nil then
          table.insert(idList, 1, k)
        elseif this.matchingText(text, ItemNamePinyinInitialsList, k) then
          table.insert(idList, 1, k)
        elseif this.matchingText(text, ItemDescPinyinList, k) then
          table.insert(idList, k)
        elseif this.matchingText(text, ItemDescPinyinInitialsList, k) then
          table.insert(idList, k)
        end
      end
    end
    return idList
  end,
  matchingText = function(Text, List, ItemId)
    if List == nil or next(List) == nil then
      return false
    end
    local matchText = List[ItemId]
    if matchText == nil then
      return false
    end
    if string.find(matchText, Text) ~= nil then
      return true
    else
      return false
    end
  end,
  judgeChinese = function(str)
    print("SearchAlgorithm.judgeChinese()", str)
    if str == nil then
      return
    end
    local str = str
    for ch in string.gmatch(str, "[\\0-\127\194-\244][\128-\191]*") do
      if #ch ~= 1 then
        return true
      end
      print(ch, #ch ~= 1)
    end
    return false
  end,
  chineseToPinyin = function(text)
    print("SearchAlgorithm.chineseToPinyin()", text)
    local this = SearchAlgorithm
    if text == nil then
      return
    end
    local str = text
    local pinyinStr = ""
    local pinyinInitials = ""
    for ch in string.gmatch(str, "[\\0-\127\194-\244][\128-\191]*") do
      if #ch ~= 1 then
        local changeStr = this.charactersToPinyin(ch)
        if changeStr ~= nil then
          pinyinStr = pinyinStr .. changeStr
          pinyinInitials = pinyinInitials .. string.sub(changeStr, 1, 1)
        end
      end
    end
    return pinyinStr, pinyinInitials
  end,
  charactersToPinyin = function(word)
    local this = SearchAlgorithm
    for i = 1, #this.t_pyStr do
      if string.find(this.t_pyStr[i], word) ~= nil then
        local pinyin = this.t_pyValue[i]
        if pinyin ~= nil then
          return pinyin
        end
      end
    end
    return nil
  end
}
SearchMgr = {
  searchText = nil,
  isUseSearchBackpack = false,
  isUseSearchStash = false,
  RegisterDelegate = function()
    local this = SearchMgr
    BackPackView.funcTable[delegateDefine.CreateBackPackSearch] = this.SearchCreateBackpack
    BackPackView.funcTable[delegateDefine.ShowCreateBackPackSearchPanel] = this.ShowCreateBackPackSearchPanel
    StashView.funcTable[delegateDefine.StoreFrameStashSearch] = this.StoreFrameStashSearch
    StashView.funcTable[delegateDefine.ShowStoreFrameStashSearchPanel] = this.ShowStoreFrameStashSearchPanel
    StashView.funcTable[delegateDefine.HideStoreFrameStashSearchPanel] = this.HideStoreFrameStashSearchPanel
  end,
  Init = function()
    local this = SearchMgr
    this.RegisterDelegate()
  end,
  SearchCreateBackpack = function(text)
    local print = Android:Localize()
    print("SearchMgr.SearchCreateBackpack(): text = ", text)
    local this = SearchMgr
    local data = {}
    data.ItemNameList = BackPackData.ItemNameList
    data.ItemDescList = BackPackData.ItemDescList
    data.ItemNamePinyinList = BackPackData.ItemNamePinyinList
    data.ItemDescPinyinList = BackPackData.ItemDescPinyinList
    data.ItemNamePinyinInitialsList = BackPackData.ItemNamePinyinInitialsList
    data.ItemDescPinyinInitialsList = BackPackData.ItemDescPinyinInitialsList
    data.ItemGetWayList = BackPackData.ItemGetWayList
    local itemIdList = SearchAlgorithm.Search(text, data)
    print("SearchMgr.SearchCreateBackpack(): itemIdList = ", itemIdList)
    this.isUseSearchBackpack = false
    this.searchText = text
    if text == nil or text == "" then
      return
    end
    local itemList = this.GetItemList(itemIdList)
    BackPackView:showSearchContent(itemList)
  end,
  ShowCreateBackPackSearchPanel = function()
    print("ShowCreateBackPackSearchPanel")
    if BackPackData.NeedLoadDef() then
    end
  end,
  GetItemList = function(itemIdList)
    print("SearchMgr.GetItemList()", itemIdList)
    if itemIdList == nil or next(itemIdList) == nil then
      return
    end
    local itemList = {}
    for k, v in pairs(itemIdList) do
      local item = ItemDefCsv:get(v)
      if item and (not (CurWorld:isGameMakerMode() == false and item.CreateType) or item.CreateType ~= 5) then
        table.insert(itemList, item)
      end
    end
    return itemList
  end,
  StoreFrameStashSearch = function(text)
    print("SearchMgr.StoreFrameStashSearch()", text)
    local this = SearchMgr
    local data = {}
    data.ItemNameList = StashData.ItemNameList
    data.ItemDescList = StashData.ItemDescList
    data.ItemNamePinyinList = StashData.ItemNamePinyinList
    data.ItemDescPinyinList = StashData.ItemDescPinyinList
    data.ItemNamePinyinInitialsList = StashData.ItemNamePinyinInitialsList
    data.ItemDescPinyinInitialsList = StashData.ItemDescPinyinInitialsList
    local idList = {}
    local accountItemList = {}
    if data == nil or next(data) == nil then
      return
    end
    idList = SearchAlgorithm.Search(text, data)
    this.isUseSearchStash = false
    accountItemList = StashData.getAccountItemByIdList(idList)
    this.searchText = text
    if accountItemList == nil or accountItemList and next(accountItemList) == nil then
      StashView.ShowNoneItem(true)
      return
    else
      StashView.ShowNoneItem(false)
    end
    SetStashProp(accountItemList)
    UpdateStashProp()
    StashView.SetStashBoxPanelSizeByNum(#accountItemList)
  end,
  ShowStoreFrameStashSearchPanel = function()
  end,
  CloseStoreFrameStashSearch = function()
    local this = SearchMgr
    StashView.closeSearchPanel()
    this.isUseSearchStash = false
    this.searchText = nil
  end,
  HideStoreFrameStashSearchPanel = function()
    LoadStashPropList()
    UpdateStashProp()
  end,
  CloseCreateBackPack = function()
    local this = SearchMgr
    BackPackView.closeSearchPanel()
    this.isUseSearchBackpack = false
    this.searchText = nil
  end,
  ResetStoreStashData = function()
    StashData.reset()
    StashView.closeSearchPanel(true)
  end,
  UseStashItem = function(itemDef)
    local this = SearchMgr
    if next(StashData.ItemNameList) == nil and next(StashData.ItemDescList) == nil then
      return
    end
    StashData.UseStashItem(itemDef)
    this.StoreFrameStashSearch(this.searchText)
  end,
  UseSearchBackpackStat = function()
    local this = SearchMgr
    if this.isUseSearchBackpack == true then
      return
    end
    if getglobal("CreateBackpackFrameSearchContent"):IsShown() then
      this.isUseSearchBackpack = true
    end
  end,
  UseSearchStashStat = function()
    local this = SearchMgr
    if this.isUseSearchStash == true then
      return
    end
    if getglobal("StoreFrameStashSearchContent"):IsShown() then
      this.isUseSearchStash = true
    end
  end,
  GetSearchNum = function()
    return BackPackView.datasize
  end
}

function searchMgrBackpackInit()
  SearchMgr.CloseCreateBackPack()
  SearchMgr.Init()
end

function searchMgrStashInit()
  SearchMgr.CloseStoreFrameStashSearch()
  SearchMgr.Init()
  StashView.Show()
end

function CreateBackpackFrameSearchEdit_OnFocusLost()
  BackPackView:searchFocusLost()
end

function CreateBackpackFrameSearchEdit_OnFocusGained()
  if BackPackData.NeedLoadDef() then
    threadpool:work(BackPackData.load)
  end
end

function CreateBackpackFrameSearchEdit_OnEnterPressed()
  BackPackView:searchEnterPressed()
end

function CreateBackpackFrameSearchBtn_OnClick()
  BackPackView:searchEnterPressed()
  local text = getglobal("CreateBackpackFrameSearchEdit"):GetText()
  if not AccountManager or AccountManager:getCurWorldDesc() then
  end
end

function CreateBackpackFrameSearch_OnShow()
  print("CreateBackpackFrameSearch_OnShow()")
  BackPackView.Show()
end

function CreateBackpackFrameSearch_OnLoad()
  CreateBackpackFrameSearch_AddGameEvent()
end

function CreateBackpackFrameSearch_AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.EnterWorld, function(context)
    NewEventBridgeOldEvent(GameEventType.EnterWorld, context)
    arg1 = GameEventType.EnterWorld
    CreateBackpackFrameSearch_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.LeaveWorld, function(context)
    NewEventBridgeOldEvent(GameEventType.LeaveWorld, context)
    arg1 = GameEventType.LeaveWorld
    CreateBackpackFrameSearch_OnEvent()
  end)
end

function CreateBackpackFrameSearch_OnEvent()
  local ge = GameEventQue:getCurEvent()
  if arg1 == "GIE_ENTER_WORLD" then
    BackPackData.reset()
    getglobal("CreateBackpackFrameSearchEdit"):Clear()
  elseif arg1 == "GIE_LEAVE_WORLD" then
    print("CreateBackpackFrameSearch_OnEvent()")
    threadpool:work(BackPackData.save)
  end
end

function StoreFrameStashSearchEdit_OnFocusLost()
  StashView.searchFocusLost()
end

function StoreFrameStashSearchEdit_OnEnterPressed()
  StashView.searchEnterPressed()
end

function StoreFrameStashSearchEdit_OnFocusGained()
  if StashData.NeedLoadDef() then
    StashData.loadFromDef()
  end
end

function StoreFrameStashSearchBtn_OnClick()
  StashView.searchEnterPressed()
end

function StoreFrameStashSearch_OnShow()
  StashView.Show()
end

function StoreFrameStashSearchContentCloseBtn_OnClick()
  StashView.closeSearchPanel(true)
end
