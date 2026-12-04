local ActivityTriggerView = Class("ActivityTriggerView")

function ActivityTriggerView:OnLoad()
  self.UI = {}
  self.UI.content = self.rootNode:getChildByPath("content")
  self.UI.Bkg = self.UI.content:getChildByPath("bkg")
  self.UI.mask = self.UI.content:getChildByPath("mask")
  self.UI.CloseBtn = self.UI.content:getChildByPath("btn_close")
  self.UI.HelpBtn = self.UI.content:getChildByPath("btn_help")
  self.UI.TabController = self.UI.content:getController("c1")
  self.UI.TabGroup = {}
  for i = 1, 5 do
    self.UI.TabGroup[i] = {}
    self.UI.TabGroup[i].Tab = self.UI.content:getChild("btn_tab" .. i)
    self.UI.TabGroup[i].Title1 = self.UI.content:getChildByPath("btn_tab" .. i .. ".text1")
    self.UI.TabGroup[i].Title2 = self.UI.content:getChildByPath("btn_tab" .. i .. ".text2")
  end
  self.UI.ItemController = self.UI.content:getController("button")
  self.UI.ItemGroup = {}
  for i = 1, 3 do
    self.UI.ItemGroup[i] = {}
    self.UI.ItemGroup[i].Item = self.UI.content:getChild("item" .. i)
    self.UI.ItemGroup[i].Icon = self.UI.content:getChildByPath("item" .. i .. ".icon")
    self.UI.ItemGroup[i].Name = self.UI.content:getChildByPath("item" .. i .. ".name")
    self.UI.ItemGroup[i].Num = self.UI.content:getChildByPath("item" .. i .. ".num")
    self.UI.ItemGroup[i].Tag = self.UI.content:getChildByPath("item" .. i .. ".tag")
    self.UI.ItemGroup[i].TagText = self.UI.content:getChildByPath("item" .. i .. ".tagText")
  end
  self.UI.BuyBtn = self.UI.content:getChild("btn_buy")
  self.UI.BuyBtnTitle = self.UI.content:getChildByPath("btn_buy.title")
  self.UI.BuyBtnTitle2 = self.UI.content:getChildByPath("btn_buy.title2")
  self.UI.BuyBtnLine = self.UI.content:getChildByPath("btn_buy.line")
  self.UI.BuyBtnIcon = self.UI.content:getChildByPath("btn_buy.icon")
  self.UI.BuyBtnTip = self.UI.content:getChildByPath("btn_buy.tip")
  self.UI.PackageTimer = self.UI.content:getChild("timer")
  self.UI.n27 = self.UI.content:getChild("n27")
  self.UI.n27:setText(GetS(101309))
  self.UI.HelpText = self.UI.n27:getChild("helpText")
  self.UI.HelpText:setText(GetS(70739))
end

function ActivityTriggerView:GetAllUI()
  return self.UI
end

function ActivityTriggerView:UpdateTabUI(resDef, idList, isFirstOpen)
  if isFirstOpen then
    GTween:to({x = 0, y = 0}, {x = 1, y = 1}, 0.4):setTarget(self.UI.content, Scale_TweenPropType):setRepeat(0)
  end
  for i = 1, 5 do
    if idList and idList[i] and idList[i].id and resDef[idList[i].id] then
      local value = resDef[idList[i].id]
      standReportEvent(9916, "SURPRISE_LIFT_LIST", "Gift", "view", {
        standby1 = idList[i].id
      })
      self.UI.TabGroup[i].Tab:setVisible(true)
      self.UI.TabGroup[i].Title1:setText(value.title)
      self.UI.TabGroup[i].Title2:setText(value.title)
    else
      self.UI.TabGroup[i].Tab:setVisible(false)
    end
  end
end

function ActivityTriggerView:UpdateItemUI(id, info)
  local function getDef(itemId)
    if not itemId or itemId <= 0 then
      return nil
    end
    local def = ModEditorMgr:getBlockItemDefById(itemId)
    if def == nil then
      def = ModEditorMgr:getItemDefById(itemId)
    end
    if def == nil then
      def = ItemDefCsv:get(itemId)
    end
    return def
  end
  
  local posX = {
    [1] = {370},
    [2] = {237, 506},
    [3] = {
      237,
      370,
      506
    }
  }
  local tagCfg = {
    [1] = {
      texture = "label_shop_collection",
      text = GetS(70728)
    },
    [2] = {
      texture = "label_shop_hot",
      text = GetS(41006)
    },
    [3] = {
      texture = "label_shop_new",
      text = GetS(70426)
    }
  }
  local standby2 = ""
  local count = #info.gift
  local gift = info.gift
  for i = 1, 3 do
    if gift and gift[i] and gift[i].id then
      standby2 = standby2 .. gift[i].id .. "_" .. gift[i].num .. ","
      standReportEvent(9916, "SURPRISE_PAGE", "Content", "view", {
        standby1 = i,
        standby2 = gift[i].id .. "_" .. gift[i].num
      })
      self.UI.ItemGroup[i].Item:setVisible(true)
      self.UI.ItemGroup[i].Num:setText("x" .. gift[i].num)
      local def = getDef(gift[i].id)
      local tex = MiniuiGetItemIconTexture(gift[i].id)
      self.UI.ItemGroup[i].Icon:setTexture(tex)
      if def and def.Name then
        self.UI.ItemGroup[i].Name:setText(def.Name)
      end
      self.UI.ItemGroup[i].Item:setX(posX[count][i])
      if gift[i].tag then
        self.UI.ItemGroup[i].Tag:setVisible(true)
        self.UI.ItemGroup[i].Tag:setURL("ui://c_activity/" .. tagCfg[i].texture)
        self.UI.ItemGroup[i].TagText:setText(tagCfg[i].text)
      else
        self.UI.ItemGroup[i].Tag:setVisible(false)
        self.UI.ItemGroup[i].TagText:setText("")
      end
    else
      self.UI.ItemGroup[i].Item:setVisible(false)
    end
  end
  local priceTypeDef
  if info.prices_id == 10002 then
    priceTypeDef = 1
  elseif info.prices_id == 10009 then
    priceTypeDef = 3
  elseif info.prices_id == 10000 then
    priceTypeDef = 2
  end
  local tex = MiniuiGetItemIconTexture(info.prices_id)
  self.UI.BuyBtn:setGrayed(false)
  self.UI.BuyBtnIcon:setTexture(tex)
  self.UI.BuyBtnTip:setVisible(false)
  self.UI.BuyBtnIcon:setVisible(true)
  self.UI.BuyBtnTitle:setVisible(true)
  self.UI.BuyBtnTitle:setText(info.prices)
  local standby3 = priceTypeDef .. "_" .. info.prices
  standReportEvent(9916, "SURPRISE_PAGE", "Buy", "view", {
    standby1 = id,
    standby2 = standby2,
    standby3 = standby3
  })
  self.UI.BuyBtnTitle2:setVisible(true)
  self.UI.BuyBtnLine:setVisible(true)
  self.UI.BuyBtnTitle2:setText(info.prices_discount)
  self:UpdateBg(info)
end

function ActivityTriggerView:UpdateBg(info)
  local idx = 1
  if info and info.gift_bg_style then
    idx = info.gift_bg_style
  end
  local bgTbl = {
    "ui/mobile/texture0/bigtex/board_jxlb_blue.png",
    "ui/mobile/texture0/bigtex/board_jxlb_green.png",
    "ui/mobile/texture0/bigtex/board_jxlb_pink.png",
    "ui/mobile/texture0/bigtex/board_jxlb_Purple.png"
  }
  self.UI.Bkg:setURL(bgTbl[idx])
end

return ActivityTriggerView
