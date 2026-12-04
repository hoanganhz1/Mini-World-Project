local HomelandShopView = Class("HomelandShopView", ClassList.UIBaseView)

function HomelandShopView:Create(param)
  return ClassList.HomelandShopView.new(param)
end

function HomelandShopView:Init()
  self.titleText = getglobal("HomelandShopTitleName")
  self.helpBtn = getglobal("HomelandShopHelpBtn")
  self.helpBtnBg = getglobal("HomelandShopTitleBkgHelp")
  self.leftPanel = getglobal("HomelandShopLeftPanel")
  self.shopBkg = getglobal("HomelandShopBkg1")
  self.top = getglobal("HomelandShopTopPanel")
  self.miniBean = self:GetChild("MyMiniBean", self.top)
  self.miniBeanText = self:GetChild("Font", self.miniBean)
  self.miniBeanAnim = self:GetChild("UvA", self.miniBean)
  self.miniCoin = self:GetChild("MyMiniCoin", self.top)
  self.miniCoinText = self:GetChild("Font", self.miniCoin)
  self.miniCoinAnim = self:GetChild("UvA", self.miniCoin)
  self.manorCoin = self:GetChild("MyManorCoin", self.top)
  self.manorCoinText = self:GetChild("Font", self.manorCoin)
  self.manorCoinAnim = self:GetChild("UvA", self.manorCoin)
  self.shopBkg:SetTexUV("board_bottom_blue.png")
  self.shopBkg:SetColor(255, 255, 255)
end

function HomelandShopView:SetTitleText(title)
  self.titleText:SetAnchorOffset(30, 0)
  self.titleText:SetText(title)
end

function HomelandShopView:ShowMiniBeanAnim()
  if self.root:IsShown() then
    local lastNum = tonumber(self.miniBeanText:GetText())
    local curNum = AccountManager:getAccountData():getMiniBean()
    if lastNum < curNum then
      self.miniBeanAnim:SetUVAnimation(60, false)
    end
  end
end

function HomelandShopView:SetMiniBeanText(beanNum)
  self.miniBeanText:SetText(beanNum)
end

function HomelandShopView:ShowMiniCoinAnim()
  if self.root:IsShown() then
    local lastNum = tonumber(self.miniCoinText:GetText())
    local curNum = AccountManager:getAccountData():getMiniCoin()
    if lastNum < curNum then
      self.miniCoinAnim:SetUVAnimation(60, false)
    end
  end
end

function HomelandShopView:SetMiniCoinText(coinNum)
  self.miniCoinText:SetText(coinNum)
end

function HomelandShopView:ShowManorCoinAnim()
  if self.root:IsShown() then
    local lastNum = tonumber(self.manorCoinText:GetText())
    local curNum = GetInst("HomeLandDataManager"):GetMasterHomeCoin()
    if lastNum < curNum then
      self.manorCoinAnim:SetUVAnimation(60, false)
    end
  end
end

function HomelandShopView:SetManorCoinText(manorCoinNum)
  self.manorCoinText:SetText(manorCoinNum)
end

function HomelandShopView:HideHelpBtn()
  self.helpBtn:Hide()
  self.helpBtnBg:Hide()
end

function HomelandShopView:InitLeftPanel()
  TemplateTabBtn_Init("HomelandShopLeftPanelBtn", self.define.tabs, "HomelandShopLeftPanelPlane", "topleft", 12, false)
  local planeHeight = 0
  for i, v in pairs(self.define.tabs) do
    local btn = self:GetChild("Btn" .. i, self.leftPanel)
    btn:SetClientID(v.index)
    planeHeight = planeHeight + 72
  end
  local slidingPanel = self:GetChild("Plane", self.leftPanel)
  local srcHeight = slidingPanel:GetHeight()
  local maxHeight = math.max(planeHeight, srcHeight)
  slidingPanel:SetHeight(maxHeight)
end

function HomelandShopView:UpdateTab(curTabType, isBtnClick)
  for i, v in pairs(self.define.tabs) do
    local btn = self:GetChild("Btn" .. i, self.leftPanel)
    local name = self:GetChild("Name", btn)
    local normal = self:GetChild("Normal", btn)
    local checked = self:GetChild("Checked", btn)
    if v.index == curTabType then
      normal:Hide()
      checked:Show()
      name:SetTextColor(self.define.tabs[i].cColor[1], self.define.tabs[i].cColor[2], self.define.tabs[i].cColor[3])
    else
      normal:Show()
      checked:Hide()
      name:SetTextColor(self.define.tabs[i].nColor[1], self.define.tabs[i].nColor[2], self.define.tabs[i].nColor[3])
    end
  end
end
