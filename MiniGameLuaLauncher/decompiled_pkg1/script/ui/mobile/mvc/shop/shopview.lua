local ShopView = Class("ShopView", ClassList.UIBaseView)

function ShopView:Create(param)
  return ClassList.ShopView.new(param)
end

function ShopView:Init()
  self.titleText = getglobal("ShopTitleName")
  self.helpBtn = getglobal("ShopHelpBtn")
  self.helpBtnBg = getglobal("ShopTitleBkgHelp")
  self.miniCoinText = getglobal("ShopTopPanelMyMiniCoinFont")
  self.miniCoinAnim = getglobal("ShopTopPanelMyMiniCoinUvA")
  self.miniBeanText = getglobal("ShopTopPanelMyMiniBeanFont")
  self.miniBeanAnim = getglobal("ShopTopPanelMyMiniBeanUvA")
  self.leftPanel = getglobal("ShopLeftPanel")
  self.warehouseBtn = getglobal("ShopWarehouseBtn")
  self.shopInfoUin = getglobal("ShopInfoUin")
  self.shopInfoTime = getglobal("ShopInfoTime")
  self.shopInfoVer = getglobal("ShopInfoVer")
  self.shopOnlineShop = getglobal("ShopTopPanelOnlineShop")
  self.shopMiniLottery = getglobal("ShopTopPanelMiniLottery")
  getglobal("ShopBkg1"):SetTexUV("board_bottom_blue.png")
  getglobal("ShopBkg1"):SetColor(255, 255, 255)
  self.miniCoin = getglobal("ShopTopPanelMyMiniCoin")
  self.miniBean = getglobal("ShopTopPanelMyMiniBean")
  self.miniPoint = getglobal("ShopTopPanelMyMiniPoint")
  self.miniPointText = getglobal("ShopTopPanelMyMiniPointFont")
  self.miniPointAnim = getglobal("ShopTopPanelMyMiniPointUvA")
  self.m_dealLotteryGiftFrame = getglobal("DealLotteryGiftFrame")
  self.shopExclusive = getglobal("ShopLeftPanelExclusive")
  self.shopExclusiveBg = getglobal("ShopLeftPanelExclusiveBg")
  self.exclusiveHeight = 0
  self.exclusiveBtnArrow = nil
  self.subTabGashapon = getglobal("ShopLeftPanelSubTabGashapon")
  self.subTabGashaponBg = getglobal("ShopLeftPanelSubTabGashaponBg")
  self.subTabGashaponHeight = 0
  self.subTabGashaponArrow = nil
  self.subTabGift = getglobal("ShopLeftPanelSubTabGift")
  self.subTabGiftBg = getglobal("ShopLeftPanelSubTabGiftBg")
  self.subTabGiftHeight = 0
  self.subTabGiftArrow = nil
  self.subTabMounts = getglobal("ShopLeftPanelSubTabMounts")
  self.subTabMountsBg = getglobal("ShopLeftPanelSubTabMountsBg")
  self.subTabMountsHeight = 0
  self.subTabMountsArrow = nil
  self.subTabCustom = getglobal("ShopLeftPanelSubTabCustom")
  self.subTabCustomBg = getglobal("ShopLeftPanelSubTabCustomBg")
  self.subTabCustomHeight = 0
  self.subTabCustomArrow = nil
  self.subTabAdvert = getglobal("ShopLeftPanelSubTabAdvert")
  self.subTabAdvertBg = getglobal("ShopLeftPanelSubTabAdvertBg")
  self.subTabAdvertHeight = 0
  self.subTabAdvertArrow = nil
  self.allSubNode = {
    [self.define.tabType.preferential] = {
      node = getglobal("ShopLeftPanelSubTabGift"),
      nodeBg = getglobal("ShopLeftPanelSubTabGiftBg"),
      nodeHeight = 0,
      nodeArrow = nil
    },
    [self.define.tabType.mounts] = {
      node = getglobal("ShopLeftPanelSubTabMounts"),
      nodeBg = getglobal("ShopLeftPanelSubTabMountsBg"),
      nodeHeight = 0,
      nodeArrow = nil
    },
    [self.define.tabType.customSkinLib] = {
      node = getglobal("ShopLeftPanelSubTabCustom"),
      nodeBg = getglobal("ShopLeftPanelSubTabCustomBg"),
      nodeHeight = 0,
      nodeArrow = nil
    },
    [self.define.tabType.advert] = {
      node = getglobal("ShopLeftPanelSubTabAdvert"),
      nodeBg = getglobal("ShopLeftPanelSubTabAdvertBg"),
      nodeHeight = 0,
      nodeArrow = nil
    },
    [self.define.tabType.gashapon] = {
      node = getglobal("ShopLeftPanelSubTabGashapon"),
      nodeBg = getglobal("ShopLeftPanelSubTabGashaponBg"),
      nodeHeight = 0,
      nodeArrow = nil
    }
  }
  self.define.leftTabPlaneHeight = 476
end

function ShopView:SetTitleText(title)
  self.titleText:SetAnchorOffset(30, 0)
  self.titleText:SetText(title)
end

function ShopView:SetMiniCoinText(coinNum)
  self.miniCoinText:SetText(coinNum)
end

function ShopView:ShowMiniCoinAnim()
  if self.root:IsShown() then
    local lastNum = tonumber(self.miniCoinText:GetText())
    local curNum = AccountManager:getAccountData():getMiniCoin()
    if lastNum < curNum then
      self.miniCoinAnim:SetUVAnimation(60, false)
    end
  end
end

function ShopView:SetMiniBeanText(beanNum)
  self.miniBeanText:SetText(beanNum)
end

function ShopView:ShowMiniBeanAnim()
  if self.root:IsShown() then
    local lastNum = tonumber(self.miniBeanText:GetText())
    local curNum = AccountManager:getAccountData():getMiniBean()
    if lastNum < curNum then
      self.miniBeanAnim:SetUVAnimation(60, false)
    end
  end
end

function ShopView:SetMiniPoint(pointNum)
  self.miniPointText:SetText(pointNum)
end

function ShopView:ShowMiniPointAnim(curNum)
  if self.root:IsShown() then
    local lastNum = tonumber(self.miniPointText:GetText())
    curNum = curNum or 0
    if lastNum < curNum then
      self.miniPointAnim:SetUVAnimation(60, false)
    end
  end
end

function ShopView:SetMiniPointShow(bool)
  if bool then
    self.miniPoint:Show()
    self.miniBean:SetPoint("left", "ShopTopPanel", "topleft", 470, 30)
    self.miniCoin:SetPoint("left", "ShopTopPanelMyMiniBean", "right", 32, 0)
    self.miniBean:SetSize(160, 32)
    self.miniCoin:SetSize(160, 32)
    self:GetChild("AddIcon", self.miniBean):SetSize(38, 39)
    self:GetChild("AddIcon", self.miniCoin):SetSize(38, 39)
    self:GetChild("AddIcon", self.miniBean):SetTextureHuiresXml("ui/mobile/texture2/minilobby.xml")
    self:GetChild("AddIcon", self.miniBean):SetTexUV("icon_add_btn_money_s.png")
    self:GetChild("AddIcon", self.miniCoin):SetTextureHuiresXml("ui/mobile/texture2/minilobby.xml")
    self:GetChild("AddIcon", self.miniCoin):SetTexUV("icon_add_btn_money_s.png")
    self.miniCoinAnim:SetSize(228, 115)
    self.miniBeanAnim:SetSize(228, 115)
    self.miniBeanText:SetPoint("center", "ShopTopPanelMyMiniBean", "center", -7, 2)
    self.miniCoinText:SetPoint("center", "ShopTopPanelMyMiniCoin", "center", -7, 2)
  else
    self.miniPoint:Hide()
    self.miniBean:SetPoint("left", "ShopTopPanel", "topleft", 414, 30)
    self.miniCoin:SetPoint("left", "ShopTopPanelMyMiniBean", "right", 80, 0)
    self.miniBean:SetSize(203, 36)
    self.miniCoin:SetSize(203, 36)
    self:GetChild("AddIcon", self.miniBean):SetSize(40, 43)
    self:GetChild("AddIcon", self.miniCoin):SetSize(40, 43)
    self:GetChild("AddIcon", self.miniBean):SetTextureHuiresXml("ui/mobile/texture2/shop.xml")
    self:GetChild("AddIcon", self.miniBean):SetTexUV("icon_add_btn_money.png")
    self:GetChild("AddIcon", self.miniCoin):SetTextureHuiresXml("ui/mobile/texture2/shop.xml")
    self:GetChild("AddIcon", self.miniCoin):SetTexUV("icon_add_btn_money.png")
    self.miniCoinAnim:SetSize(285, 115)
    self.miniBeanAnim:SetSize(285, 115)
    self.miniBeanText:SetPoint("center", "ShopTopPanelMyMiniBean", "center", -7, 2)
    self.miniCoinText:SetPoint("center", "ShopTopPanelMyMiniCoin", "center", -7, 2)
  end
end

function ShopView:HideHelpBtn()
  self.helpBtn:Hide()
  self.helpBtnBg:Hide()
end

function ShopView:GetTabBtn(tabIdx)
  local btn = self:GetChild("Btn" .. tabIdx, self.leftPanel)
  return btn
end

function ShopView:InitLeftPanel(leftTabs)
  print("ShopView:InitLeftPanel-leftTabs=", leftTabs)
  LogRedDot("\229\149\134\229\159\142-\229\136\157\229\167\139\229\140\150\233\161\181\231\173\190-\229\188\128\229\167\139")
  TemplateTabBtn_Init("ShopLeftPanelBtn", leftTabs, "ShopLeftPanelPlane", "topleft", 12)
  local planeHeight = 0
  for i, v in pairs(self.define.tabs) do
    local btn
    if v.index ~= self.define.tabType.warehouse then
      btn = self:GetChild("Btn" .. i, self.leftPanel)
      v.bindBtnName = btn:GetName()
      local name = self:GetChild("Name", btn)
      local arrow = self:GetChild("Arrow", btn)
      if v.index == self.define.tabType.exclusive then
        arrow:Show()
        self.exclusiveBtnArrow = arrow
      elseif v.subTabs and next(v.subTabs) then
        self.allSubNode[v.index].nodeArrow = arrow
        arrow:Show()
      else
        arrow:Hide()
      end
      self:updateRedDot(btn, v)
    else
      btn = self.warehouseBtn
      v.bindBtnName = btn:GetName()
    end
    btn:SetClientID(v.index)
    if v.index ~= self.define.tabType.warehouse and v.bHide ~= true then
      planeHeight = planeHeight + 72
    end
  end
  if planeHeight <= self.define.leftTabPlaneHeight then
    planeHeight = self.define.leftTabPlaneHeight
  end
  LogRedDot("\229\149\134\229\159\142-\229\136\157\229\167\139\229\140\150\233\161\181\231\173\190-\229\174\140\230\136\144")
  self:GetChild("Plane", self.leftPanel):SetHeight(planeHeight)
end

function ShopView:updateRedDot(btn, tabInfo)
  local hasSubRedDot = false
  local totalNum = 0
  if tabInfo.subTabs then
    for subIdx, subTab in ipairs(tabInfo.subTabs) do
      local isShow = false
      local subBtn
      local subFrame = self.allSubNode[tabInfo.index]
      if subFrame and subFrame.node then
        subBtn = getglobal(subFrame.node:GetName() .. "Btn" .. subIdx)
      end
      if not subTab.order then
        subTab.order = subTab.mainTabOrder * 100 + subTab.subTabIndex
      end
      local redDotData = GetInst("ShopConfig"):GetNewRedDotData(subTab.order)
      if redDotData then
        isShow = 0 < redDotData.redDotNum
        totalNum = totalNum + redDotData.redDotNum
        NewRedDotMgr:UpdateOldUI(subBtn, redDotData.redDotType, redDotData.redDotNum)
      else
        NewRedDotMgr:UpdateOldUI(subBtn, -1, 0)
      end
      LogRedDot("\229\149\134\229\159\142-\230\155\180\230\150\176-\229\173\144\233\161\181\231\173\190-\231\186\162\231\130\185-" .. (isShow and "\230\152\190\231\164\186" or "\233\154\144\232\151\143") .. ",type=", subTab.order, GetS(subTab.nameID))
    end
  end
  local isShow = false
  local redDotData = GetInst("ShopConfig"):GetNewRedDotData(tabInfo.order)
  if redDotData then
    isShow = 0 < redDotData.redDotNum
    NewRedDotMgr:UpdateOldUI(btn, redDotData.redDotType, redDotData.redDotNum)
  else
    NewRedDotMgr:UpdateOldUI(btn, -1, 0)
  end
  LogRedDot("\229\149\134\229\159\142-\230\155\180\230\150\176-\228\184\187\233\161\181\231\173\190-\231\186\162\231\130\185-" .. (isShow and "\230\152\190\231\164\186" or "\233\154\144\232\151\143") .. ",type=", tabInfo.order, GetS(tabInfo.nameID), ",\231\186\162\231\130\185\230\149\176\233\135\143=", totalNum)
end

function ShopView:CheckSubTabSelected(tabType)
  local rootTabIndex
  for k, v in pairs(self.define.subTabs) do
    for idx, subTab in pairs(v) do
      if subTab.index == tabType then
        rootTabIndex = k
        break
      end
    end
  end
  if rootTabIndex then
    local id
    for i, v in pairs(self.define.tabs) do
      if rootTabIndex == v.index then
        id = i
        break
      end
    end
    self:UpdateTab(rootTabIndex)
    self:ShowSubTabPanel(id, rootTabIndex)
    self:UpdateLeftPanelTabLocation()
    self:UpdateSubTabSelectState(rootTabIndex, tabType)
  end
end

function ShopView:UpdateTab(curTabType, isBtnClick)
  for i, v in pairs(self.define.tabs) do
    local btn, name, normal, checked, icon
    if v.index ~= self.define.tabType.warehouse then
      btn = self:GetChild("Btn" .. i, self.leftPanel)
      name = self:GetChild("Name", btn)
      normal = self:GetChild("Normal", btn)
      checked = self:GetChild("Checked", btn)
      icon = self:GetChild("Icon", btn)
      icon:SetTextureHuiresXml("ui/mobile/texture2/shop.xml")
      icon:SetTexUV(self.define.tabs[i].icon)
      local arrow = self:GetChild("Arrow", btn)
      if v.index == curTabType then
        normal:Hide()
        checked:Show()
        name:SetTextColor(self.define.tabs[i].cColor[1], self.define.tabs[i].cColor[2], self.define.tabs[i].cColor[3])
        self:SetSubTabArrwoState(curTabType)
        if isBtnClick and GetInst("ShopConfig"):CommonCheckRedPointCanShow(false, curTabType) then
          LogRedDot("\229\149\134\229\159\142-\231\130\185\229\135\187-\231\186\162\231\130\185\233\154\144\232\151\143 index=", curTabType)
          local redPoint = self:GetChild("RedTag", btn)
          redPoint:Hide()
          GetInst("ShopConfig"):CommonSaveRedPointTime(false, curTabType)
        end
      else
        arrow:SetTexUV("icon_dressup_dropdown_merge.png")
        normal:Show()
        checked:Hide()
        name:SetTextColor(self.define.tabs[i].nColor[1], self.define.tabs[i].nColor[2], self.define.tabs[i].nColor[3])
      end
    else
      btn = self.warehouseBtn
      checked = self:GetChild("Checked", btn)
      name = self:GetChild("Name", btn)
      if v.index == curTabType then
        checked:Show()
        name:SetTextColor(54, 53, 53)
        self:SetSubTabArrwoState(curTabType)
      else
        checked:Hide()
        name:SetTextColor(55, 52, 51)
      end
    end
  end
end

function ShopView:SetExclusiveArrowState(curTabType)
  if if_show_weapon() then
    local isshow = if_show_shop_weaponStyle()
    if isshow and self.exclusiveBtnArrow then
      if curTabType == self.define.tabType.exclusive then
        if not self.shopExclusive:IsShown() then
          self.exclusiveBtnArrow:SetTexUV("icon_dressup_dropdown.png")
          self.exclusiveBtnArrow:MirrorVertically()
        end
      elseif self.shopExclusive:IsShown() then
        self.exclusiveBtnArrow:SetTexUV("icon_dressup_dropdown_merge.png")
        self.exclusiveBtnArrow:MirrorVertically()
        if curTabType ~= self.define.tabType.skinLib and curTabType ~= self.define.tabType.customSkinLib and curTabType ~= self.define.tabType.mounts and curTabType ~= self.define.tabType.role then
          self:HideExclusivePanel()
          self:UpdateLeftPanelTabLocation()
        end
      end
    end
  end
end

function ShopView:UpdateExclusiveRedTag(curTabType, isBtnClick)
  local bHasRedTag = false
  for i, v in ipairs(self.define.newtabs) do
    local btn = self:GetChild("Btn" .. i, self.shopExclusive)
    local redPoint = self:GetChild("RedTag", btn)
    local data = GetInst("ShopConfig"):GetExclusiveCheckRedPointData(v.index)
    if data then
      if curTabType == v.index and isBtnClick then
        redPoint:Hide()
        GetInst("ShopConfig"):CommonSaveRedPointTimeByKey(data.RedPoint_Key)
      elseif GetInst("ShopConfig"):ExclusiveCheckRedPointCanShow(data) then
        bHasRedTag = true
        LogRedDot("\229\149\134\229\159\142-\228\184\147\229\177\158\229\189\162\232\177\161-\231\186\162\231\130\185\230\152\190\231\164\1861 curTabType=", curTabType)
        redPoint:Show()
      else
        redPoint:Hide()
      end
    else
      redPoint:Hide()
    end
  end
  local exclusiveRedTag
  for i, v in pairs(self.define.tabs) do
    if v.index == self.define.tabType.exclusive then
      local btn = self:GetChild("Btn" .. i, self.leftPanel)
      exclusiveRedTag = self:GetChild("RedTag", btn)
      break
    end
  end
  if exclusiveRedTag then
    if bHasRedTag then
      LogRedDot("\229\149\134\229\159\142-\228\184\147\229\177\158\229\189\162\232\177\161-\231\186\162\231\130\185\230\152\190\231\164\1862 curTabType=", curTabType)
      exclusiveRedTag:Show()
    else
      exclusiveRedTag:Hide()
    end
  end
end

function ShopView:InitExclusivePanel()
  if if_show_shop_weaponStyle() then
    standReportEvent("22", "SHOP_GUN_BIGCLASS_IMAGE", "GunTab", "view")
    self.shopExclusiveBg:SetPoint("topleft", self.shopExclusive:GetName(), "topleft", 0, 0)
    self.exclusiveHeight = 10
    for i, v in pairs(self.define.newtabs) do
      local btn = self:GetChild("Btn" .. i, self.shopExclusive)
      local name = self:GetChild("Name", btn)
      local icon = self:GetChild("Icon", btn)
      if v.bHide ~= true then
        btn:Show()
        btn:SetClientID(v.index)
        name:SetText(GetS(v.nameID))
        name:SetTextColor(self.define.newtabs[i].nColor[1], self.define.newtabs[i].nColor[2], self.define.newtabs[i].nColor[3])
        icon:SetTextureHuiresXml("ui/mobile/texture2/shop.xml")
        icon:SetTexUV(v.icon)
        btn:SetPoint("topleft", self.shopExclusive:GetName(), "topleft", 0, self.exclusiveHeight)
        self.exclusiveHeight = self.exclusiveHeight + 61
      else
        btn:Hide()
      end
    end
    self.shopExclusive:SetHeight(self.exclusiveHeight)
    self.shopExclusiveBg:SetHeight(self.exclusiveHeight)
  end
  self:UpdateExclusiveRedTag()
end

function ShopView:ShowExclusivePanel(id)
  if if_show_shop_weaponStyle() then
    self.shopExclusive:Show()
    self.shopExclusive:SetPoint("topleft", "ShopLeftPanelBtn" .. id, "bottomleft", 0, 0)
  else
    self.shopExclusive:Hide()
  end
end

function ShopView:HideExclusivePanel()
  self.shopExclusive:Hide()
end

function ShopView:GetExclusivePanelDisplayState()
  return self.shopExclusive:IsShown()
end

function ShopView:UpdateLeftPanelTabLocation()
  local y = 12
  for i, v in pairs(self.define.tabs) do
    local btn
    if v.index ~= self.define.tabType.warehouse then
      btn = self:GetChild("Btn" .. i, self.leftPanel)
      if btn and v.bHide ~= true then
        btn:SetPoint("topleft", "ShopLeftPanelPlane", "topleft", 0, y)
        if v.index == self.define.tabType.exclusive then
          if self.shopExclusive:IsShown() then
            y = y + 72 + self.exclusiveHeight
          else
            y = y + 72
          end
        elseif v.index == self.define.tabType.gashapon then
          if self.subTabGashapon:IsShown() then
            y = y + 72 + self.subTabGashaponHeight
          else
            y = y + 72
          end
        elseif self.define.subTabs[v.index] then
          if self.allSubNode[v.index] then
            if self.allSubNode[v.index].node:IsShown() then
              y = y + 72 + self.allSubNode[v.index].nodeHeight
            else
              y = y + 72
            end
          end
        else
          y = y + 72
        end
      end
    end
  end
  if y <= self.define.leftTabPlaneHeight then
    y = self.define.leftTabPlaneHeight
  end
  self:GetChild("Plane", self.leftPanel):SetHeight(y)
end

function ShopView:GetSubTabPanelDisplayState(tabType)
  if self.allSubNode[tabType] then
    return self.allSubNode[tabType].node:IsShown()
  end
  return false
end

function ShopView:HideSubTabPanel(tabType)
  if self.allSubNode[tabType] then
    self.allSubNode[tabType].node:Hide()
  end
end

function ShopView:UpdateExclusiveTab(curTabType, isBtnClick)
  for i, v in pairs(self.define.newtabs) do
    local btn, name, normal, checked, icon
    btn = self:GetChild("Btn" .. i, self.shopExclusive)
    name = self:GetChild("Name", btn)
    normal = self:GetChild("Normal", btn)
    checked = self:GetChild("Checked", btn)
    if v.index == curTabType then
      normal:Hide()
      checked:Show()
      name:SetTextColor(self.define.newtabs[i].cColor[1], self.define.newtabs[i].cColor[2], self.define.newtabs[i].cColor[3])
      if isBtnClick then
        self:UpdateExclusiveRedTag(curTabType, isBtnClick)
      end
    else
      normal:Show()
      checked:Hide()
      name:SetTextColor(self.define.newtabs[i].nColor[1], self.define.newtabs[i].nColor[2], self.define.newtabs[i].nColor[3])
    end
  end
end

function ShopView:ShowLastView(isShow, entryType, entryframeTableType)
  local viewName
  if entryType == self.define.entryType.miniLobby then
    viewName = "MiniLobbyFrame"
  elseif entryType == self.define.entryType.homeChest then
    viewName = "HomeChestFrame"
  elseif entryType == self.define.entryType.lobby then
    viewName = "LobbyFrame"
  elseif entryType == self.define.entryType.GoldenFruitDetail then
    viewName = "HomeChestFrame"
  elseif entryType == self.define.entryType.ResourceShop then
    viewName = "ResourceShop"
  elseif entryType == self.define.entryType.playerCenter then
    viewName = "PlayerExhibitionCenter3"
  elseif entryType == self.define.entryType.HomelandShop then
    viewName = "HomelandShop"
  elseif entryType == self.define.entryType.HomelandBackpack then
    viewName = "HomelandBackpack"
  elseif entryType == self.define.entryType.ShopAdNpc then
    viewName = "ShopAdNpc"
  end
  if viewName then
    if isShow then
      if viewName == "MiniLobbyFrame" then
        ShowMiniLobby()
      elseif viewName == "ResourceShop" then
        OpenResShop()
      elseif viewName == "PlayerExhibitionCenter3" then
        HandleShopComebackPlayerCenter()
      elseif viewName == "HomelandShop" then
        if entryframeTableType then
          GetInst("UIManager"):Open("HomelandShop", {selectType = entryframeTableType})
        else
          GetInst("UIManager"):Open("HomelandShop")
        end
      elseif viewName == "HomelandBackpack" then
        if entryframeTableType then
          GetInst("UIManager"):Open("HomelandBackpack", {backpackType = entryframeTableType})
        else
          GetInst("UIManager"):Open("HomelandBackpack")
        end
      elseif viewName == "ShopAdNpc" then
        GetInst("UIManager"):Open("ShopAdNpc")
      elseif viewName == "LobbyFrame" then
        ShowLobby()
      else
        getglobal(viewName):Show()
      end
    elseif viewName == "MiniLobbyFrame" then
      HideMiniLobby()
    elseif viewName == "ResourceShop" then
      GetInst("UIManager"):GetCtrl("ResourceShop"):CloseBtnClicked()
    elseif viewName == "PlayerExhibitionCenter3" then
      HandlePlayerCenterGoShop()
    elseif viewName == "HomelandShop" then
      GetInst("UIManager"):GetCtrl("HomelandShop"):CloseBtnClicked()
    elseif viewName == "HomelandBackpack" then
      GetInst("UIManager"):GetCtrl("HomelandBackpack"):HomelandBackpackCloseBtn_OnClick()
    elseif viewName == "ShopAdNpc" then
      GetInst("UIManager"):GetCtrl("ShopAdNpc"):CloseBtn_OnClick()
    elseif viewName == "LobbyFrame" then
      HideLobby()
    else
      getglobal(viewName):Hide()
    end
  end
  if entryType == self.define.entryType.GoldenFruitDetail and isShow then
    GetInst("UIManager"):Open("GoldenFruitDetail")
  end
end

function ShopView:UpdateShopInfoFrame()
  local uin = self.shopInfoUin
  local ver = self.shopInfoVer
  local uinText = "" .. GetMyUin()
  uin:SetText(uinText)
  self:UpdateShopInfoTime()
  local verText = "" .. "[" .. GetClientInfo():getApiId() .. "]" .. GetClientInfo():clientVersionToStr(GetClientInfo():GetClientVersion()) .. getPatchVerStr() .. "#n"
  local isOversea = get_game_env() >= 10
  if isOversea then
    verText = "[" .. "Global" .. "]" .. "[" .. GetClientInfo():getApiId() .. "]" .. GetClientInfo():clientVersionToStr(GetClientInfo():GetClientVersion()) .. "#n"
  end
  local usingOldServer = _G.check_use_new_server() ~= true
  Log("usingOldServer = " .. tostring(usingOldServer))
  ver:SetText(verText)
end

function ShopView:UpdateShopInfoTime()
  local time = AccountManager:getSvrTime()
  local timeText = "N/A"
  if 0 < time then
    timeText = "" .. "[" .. os.date("%m", time) .. "/" .. os.date("%d", time) .. "]" .. os.date("%H", time) .. ":" .. os.date("%M", time) .. "#n " .. get_game_env()
  end
  self.shopInfoTime:SetText(timeText)
end

function ShopView:ManageOnlineShopBtn()
  if if_show_onlineshop() then
    self.shopOnlineShop:Show()
    statisticsInGameToStr(42060, -1, get_userset_lang())
  else
    self.shopOnlineShop:Hide()
  end
end

function ShopView:ManageMiniLottery()
  if if_show_onlineMiniLottery() then
    self.shopMiniLottery:Show()
  else
    self.shopMiniLottery:Hide()
  end
end

function ShopView:ShowDealLotteryView(isShow, data)
  if isShow then
    self.m_dealLotteryGiftFrame:Show()
    local btnOpen = self:GetChild("LeftBtn", self.m_dealLotteryGiftFrame)
    if data then
      local icon = self:GetChild("Icon", self.m_dealLotteryGiftFrame)
      local lotteryNumText = self:GetChild("Num", self.m_dealLotteryGiftFrame)
      local lotteryNum = data.num or 1
      lotteryNumText:SetText(lotteryNum)
      SetItemIcon(icon, data.ID)
      if btnOpen then
        btnOpen:SetClientUserData(0, data.ID)
        btnOpen:SetClientUserData(1, data.num or 1)
      end
    else
      btnOpen:SetClientUserData(0, -1)
      btnOpen:SetClientUserData(1, 0)
    end
    if GetInst("UIManager"):GetCtrl("ShopGift") then
      GetInst("UIManager"):GetCtrl("ShopGift"):hideGiftFrame()
    end
  else
    self.m_dealLotteryGiftFrame:Hide()
  end
end

function ShopView:CheckSHowSubTabGashapon()
  return if_show_shop_subTabGashapon()
end

function ShopView:SortSubTabGashapon()
  self.define.subTabGashapon = {}
  local tabData = GetInst("ShopConfig"):GetStoreTagOrder()
  if not (tabData and tabData.child_order) or not next(tabData.child_order) then
    tabData = GetInst("ShopConfig"):GetStoreTagOrderDefault()
  end
  if tabData and tabData.child_order and next(tabData.child_order) then
    local subs = tabData.child_order[self.define.tab_enum.gashapon]
    if subs and next(subs) then
      for key, value in ipairs(subs) do
        table.insert(self.define.subTabGashapon, self.define.tabsDefine[value])
      end
    end
  end
end

function ShopView:InitSubTabGashaponPanel()
  if self:CheckSHowSubTabGashapon() then
    standReportEvent("22", "SHOP_LEFT_TAB", "Gashapon", "view")
    self:SortSubTabGashapon()
    self.subTabGashaponBg:SetPoint("topleft", self.subTabGashapon:GetName(), "topleft", 0, 0)
    self.subTabGashaponHeight = 10
    for i, v in pairs(self.define.subTabGashapon) do
      local btn = self:GetChild("Btn" .. i, self.subTabGashapon)
      local name = self:GetChild("Name", btn)
      local icon = self:GetChild("Icon", btn)
      if v.bHide ~= true then
        btn:Show()
        btn:SetClientID(v.index)
        name:SetText(GetS(v.nameID))
        name:SetTextColor(self.define.subTabGashapon[i].nColor[1], self.define.subTabGashapon[i].nColor[2], self.define.subTabGashapon[i].nColor[3])
        icon:SetTextureHuiresXml("ui/mobile/texture2/shop.xml")
        icon:SetTexUV(v.icon)
        btn:SetPoint("topleft", self.subTabGashapon:GetName(), "topleft", 0, self.subTabGashaponHeight)
        self.subTabGashaponHeight = self.subTabGashaponHeight + 61
      else
        btn:Hide()
      end
    end
    self.subTabGashapon:SetHeight(self.subTabGashaponHeight)
    self.subTabGashaponBg:SetHeight(self.subTabGashaponHeight)
  end
  self:UpdateSubTabGashaponRedTag()
end

function ShopView:InitSubTabPanel()
  for k, subNode in pairs(self.allSubNode) do
    print("testSubNodeName = ", subNode.node:GetName())
    print("testSubNodeName subTabGift = ", self.subTabGift:GetName())
    subNode.nodeBg:SetPoint("topleft", subNode.node:GetName(), "topleft", 0, 0)
    subNode.nodeHeight = 10
    if self.define.subTabs and next(self.define.subTabs) and self.define.subTabs[k] then
      for i, v in pairs(self.define.subTabs[k]) do
        local btn = self:GetChild("Btn" .. i, subNode.node)
        local name = self:GetChild("Name", btn)
        local icon = self:GetChild("Icon", btn)
        if v.bHide ~= true then
          btn:Show()
          btn:SetClientID(v.index)
          name:SetText(GetS(v.nameID))
          name:SetTextColor(v.nColor[1], v.nColor[2], v.nColor[3])
          icon:SetTextureHuiresXml("ui/mobile/texture2/shop.xml")
          icon:SetTexUV(v.icon)
          btn:SetPoint("topleft", subNode.node:GetName(), "topleft", 0, subNode.nodeHeight)
          subNode.nodeHeight = subNode.nodeHeight + 61
        else
          btn:Hide()
        end
        v.bindBtnName = btn:GetName()
        subNode.node:SetHeight(subNode.nodeHeight)
        subNode.nodeBg:SetHeight(subNode.nodeHeight)
      end
    end
  end
end

function ShopView:ShowSubTabGashaponPanel(id)
  if self:CheckSHowSubTabGashapon() and self.define.subTabs[self.define.tabType.gashapon] and next(self.define.subTabs[self.define.tabType.gashapon]) then
    self.subTabGashapon:Show()
    self.subTabGashapon:SetPoint("topleft", "ShopLeftPanelBtn" .. id, "bottomleft", 0, 0)
    standReportEvent("22", "SHOP_LEFT_TAB", "Dreambox", "view")
    standReportEvent("22", "SHOP_LEFT_TAB", "starsbox", "view")
    standReportEvent("22", "SHOP_LEFT_TAB", "saddledraw", "view")
  else
    self.subTabGashapon:Hide()
  end
end

function ShopView:ShowSubTabPanel(id, tabType)
  self.allSubNode[tabType].node:Show()
  self.allSubNode[tabType].node:SetPoint("topleft", "ShopLeftPanelBtn" .. id, "bottomleft", 0, 0)
end

function ShopView:HideSubTabGashaponPanel()
  self.subTabGashapon:Hide()
end

function ShopView:GetSubTabGashaponPanelDisplayState()
  return self.subTabGashapon:IsShown()
end

function ShopView:SetSubTabGashaponArrowState(curTabType)
  local isshow = self:CheckSHowSubTabGashapon()
  if isshow and self.subTabGashaponArrow then
    if curTabType == self.define.tabType.gashapon then
      standReportEvent("22", "SHOP_LEFT_TAB", "Gashapon", "click")
      self.subTabGashaponArrow:SetTexUV("icon_dressup_dropdown.png")
      if not self.subTabGashapon:IsShown() then
        self.subTabGashaponArrow:MirrorVertically()
      end
    elseif self.subTabGashapon:IsShown() then
      self.subTabGashaponArrow:SetTexUV("icon_dressup_dropdown_merge.png")
      self.subTabGashaponArrow:MirrorVertically()
      self:HideSubTabGashaponPanel()
      self:UpdateLeftPanelTabLocation()
    end
  elseif self.subTabGashaponArrow then
    self.subTabGashaponArrow:Hide()
  end
end

function ShopView:SetSubTabArrwoState(curTabType)
  for k, subTab in pairs(self.allSubNode) do
    if k == curTabType then
      if subTab and subTab.nodeArrow and subTab.nodeArrow:IsShown() then
        subTab.nodeArrow:SetTexUV("icon_dressup_dropdown.png")
        if not subTab.node:IsShown() then
          subTab.nodeArrow:MirrorVertically()
        end
      end
    elseif subTab.node:IsShown() then
      if subTab.nodeArrow then
        subTab.nodeArrow:SetTexUV("icon_dressup_dropdown_merge.png")
        subTab.nodeArrow:MirrorVertically()
      end
      self:HideSubTabPanel(k)
      self:UpdateLeftPanelTabLocation()
    end
  end
end

function ShopView:UpdateSubTabGashaponTab(curTabType, isBtnClick)
  for i, v in pairs(self.define.subTabGashapon) do
    local btn, name, normal, checked, icon
    btn = self:GetChild("Btn" .. i, self.subTabGashapon)
    name = self:GetChild("Name", btn)
    normal = self:GetChild("Normal", btn)
    checked = self:GetChild("Checked", btn)
    if v.index == curTabType then
      normal:Hide()
      checked:Show()
      name:SetTextColor(self.define.subTabGashapon[i].cColor[1], self.define.subTabGashapon[i].cColor[2], self.define.subTabGashapon[i].cColor[3])
      if isBtnClick then
        self:UpdateSubTabGashaponRedTag(curTabType, isBtnClick)
      end
    else
      normal:Show()
      checked:Hide()
      name:SetTextColor(self.define.subTabGashapon[i].nColor[1], self.define.subTabGashapon[i].nColor[2], self.define.subTabGashapon[i].nColor[3])
    end
  end
end

function ShopView:UpdateSubTabSelectState(curTabType, subTabType, isBtnClick)
  local tabInfo, subNode
  if not curTabType then
    for k, v in pairs(self.define.subTabs) do
      for _, subtab in pairs(v) do
        if subtab.index == subTabType then
          curTabType = k
          break
        end
      end
    end
  end
  if not curTabType then
    return
  end
  subNode = self.allSubNode[curTabType].node
  tabInfo = self.define.subTabs[curTabType]
  for i, v in pairs(tabInfo) do
    local btn, name, normal, checked, icon
    btn = self:GetChild("Btn" .. i, subNode)
    name = self:GetChild("Name", btn)
    normal = self:GetChild("Normal", btn)
    checked = self:GetChild("Checked", btn)
    if v.index == subTabType then
      normal:Hide()
      checked:Show()
      name:SetTextColor(tabInfo[i].cColor[1], tabInfo[i].cColor[2], tabInfo[i].cColor[3])
      if isBtnClick then
        self:ShowSubTabRedTag(subTabType, false)
      end
    else
      normal:Show()
      checked:Hide()
      name:SetTextColor(tabInfo[i].nColor[1], tabInfo[i].nColor[2], tabInfo[i].nColor[3])
    end
  end
end

function ShopView:UpdateSubTabRedTag(curTabType, isBtnClick)
  local configData
  local needShowRedTag = false
  if curTabType == self.define.tabType.advert then
  end
end

function ShopView:UpdateSubTabGashaponRedTag(curTabType, isBtnClick)
  do return end
  LogRedDot("\229\149\134\229\159\142-\230\137\173\232\155\139-", gDebugTraceback())
  local bHasRedTag = false
  for i, v in ipairs(self.define.subTabGashapon) do
    local btn = self:GetChild("Btn" .. i, self.subTabGashapon)
    local redPoint = self:GetChild("RedTag", btn)
    local data = GetInst("ShopConfig"):GetSubTabGashaponRedPointData(v.index)
    if data then
      if isBtnClick then
        if curTabType == v.index then
          LogRedDot("\229\149\134\229\159\142-\230\137\173\232\155\139-\231\130\185\229\135\187\228\186\134-\229\173\144\233\161\181\231\173\190\231\186\162\231\130\185\233\154\144\232\151\143 index=", v.index)
          redPoint:Hide()
          GetInst("ShopConfig"):CommonSaveRedPointKeyByLogin(data.RedPoint_KeyLogin, 1)
        end
      elseif GetInst("ShopConfig"):SubTabGashaponRedPointCanShow(data) then
        bHasRedTag = true
        LogRedDot("\229\149\134\229\159\142-\230\137\173\232\155\139-\229\173\144\233\161\181\231\173\190\231\186\162\231\130\185\230\152\190\231\164\186 index=", v.index)
        redPoint:Show()
      else
        redPoint:Hide()
      end
    else
      redPoint:Hide()
    end
  end
  local subTabGashaponRedTag
  if self.define.tabs then
    for i, v in pairs(self.define.tabs) do
      if v.index == self.define.tabType.gashapon then
        local btn = self:GetChild("Btn" .. i, self.leftPanel)
        subTabGashaponRedTag = self:GetChild("RedTag", btn)
        break
      end
    end
  end
  if subTabGashaponRedTag then
    if bHasRedTag then
      LogRedDot("\229\149\134\229\159\142-\230\137\173\232\155\139-\229\183\166\233\161\181\231\173\190\231\186\162\231\130\185\230\152\190\231\164\186")
      subTabGashaponRedTag:Show()
    else
      subTabGashaponRedTag:Hide()
    end
  end
end

function ShopView:ShowSubTabRedTag(tabType, bShow)
end

return ShopView
