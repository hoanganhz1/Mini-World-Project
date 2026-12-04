local AdRevenueView = Class("AdRevenueView")

function AdRevenueView:Init()
end

function AdRevenueView:OnLoad()
  if not self.rootNode then
    return
  end
  self.UI = {}
  self.UI.PanelSmall = {
    Panel = self.rootNode:getChild("panel_small"),
    Bkg = self.rootNode:getChildByPath("panel_small.bkg"),
    AdEndtime = self.rootNode:getChildByPath("panel_small.ad_endtime"),
    CloseBtn = self.rootNode:getChildByPath("panel_small.btn_close"),
    AdvertBtn = self.rootNode:getChildByPath("panel_small.btn_advert"),
    AdvertBtnTitle = self.rootNode:getChildByPath("panel_small.btn_advert.title"),
    ItemAdvert = {}
  }
  self.UI.PanelBig = {
    Panel = self.rootNode:getChild("panel_big"),
    Bkg = self.rootNode:getChildByPath("panel_big.bkg"),
    Tips = self.rootNode:getChildByPath("panel_big.tips"),
    AdEndtime = self.rootNode:getChildByPath("panel_big.ad_endtime"),
    ActivityTime = self.rootNode:getChildByPath("panel_big.activity_time"),
    CloseBtn = self.rootNode:getChildByPath("panel_big.btn_close"),
    NormalBtn = self.rootNode:getChildByPath("panel_big.btn_normal"),
    NormalBtnTitle = self.rootNode:getChildByPath("panel_big.btn_normal.title"),
    AdvertBtn = self.rootNode:getChildByPath("panel_big.btn_advert"),
    AdvertBtnTitle = self.rootNode:getChildByPath("panel_big.btn_advert.title"),
    Item = {},
    ItemNormal = {},
    ItemAdvert = {}
  }
  self.UI.PanelCtrl = self.rootNode:getController("panel_ctrl")
  self.UI.PanelSmall.Bkg:setURL("ui/mobile/texture0/bigtex/board_minid_Welfare_small.png")
  self.UI.PanelBig.Bkg:setURL("ui/mobile/texture0/bigtex/board_minid_Welfare_big.png")
  self.UI.PanelSmall.AdvertBtnTitle:setText(GetS(70806))
  self.UI.PanelBig.NormalBtnTitle:setText(GetS(70805))
  self.UI.PanelBig.AdvertBtnTitle:setText(GetS(70806))
  self.UI.PanelBig.Tips:setText(GetS(70808))
  for i = 1, 3 do
    self.UI.PanelSmall.ItemAdvert[i] = {}
    self.UI.PanelSmall.ItemAdvert[i].Item = self.rootNode:getChildByPath("panel_small.item_advert_" .. i)
    self.UI.PanelSmall.ItemAdvert[i].Icon = self.rootNode:getChildByPath("panel_small.item_advert_" .. i .. ".icon")
    self.UI.PanelSmall.ItemAdvert[i].Name = self.rootNode:getChildByPath("panel_small.item_advert_" .. i .. ".name")
    self.UI.PanelBig.Item[i] = {}
    self.UI.PanelBig.Item[i].Item = self.rootNode:getChildByPath("panel_big.item_" .. i)
    self.UI.PanelBig.Item[i].Icon = self.rootNode:getChildByPath("panel_big.item_" .. i .. ".icon")
    self.UI.PanelBig.Item[i].Name = self.rootNode:getChildByPath("panel_big.item_" .. i .. ".name")
    self.UI.PanelBig.ItemNormal[i] = {}
    self.UI.PanelBig.ItemNormal[i].Item = self.rootNode:getChildByPath("panel_big.item_normal_" .. i)
    self.UI.PanelBig.ItemNormal[i].Icon = self.rootNode:getChildByPath("panel_big.item_normal_" .. i .. ".icon")
    self.UI.PanelBig.ItemNormal[i].Name = self.rootNode:getChildByPath("panel_big.item_normal_" .. i .. ".name")
    self.UI.PanelBig.ItemAdvert[i] = {}
    self.UI.PanelBig.ItemAdvert[i].Item = self.rootNode:getChildByPath("panel_big.item_advert_" .. i)
    self.UI.PanelBig.ItemAdvert[i].Icon = self.rootNode:getChildByPath("panel_big.item_advert_" .. i .. ".icon")
    self.UI.PanelBig.ItemAdvert[i].Name = self.rootNode:getChildByPath("panel_big.item_advert_" .. i .. ".name")
  end
end

function AdRevenueView:GetAllUI()
  return self.UI
end

function AdRevenueView:UpdateUI(info)
  if not info then
    return
  end
  if info.normal_reward and next(info.normal_reward) and info.advert_reward and next(info.advert_reward) then
    self.UI.PanelCtrl:setSelectedIndex(1)
    local starttime, endtime = GetAdRevenueActivityTime()
    local str = GetS(70804, os.date("%m", starttime), os.date("%d", starttime), os.date("%m", endtime), os.date("%d", endtime))
    self.UI.PanelBig.ActivityTime:setText(str)
    local index = 0
    local texture, def
    local pos = {
      [1] = {767},
      [2] = {697, 837},
      [3] = {
        653,
        767,
        880
      }
    }
    local pos2 = {
      [1] = {362},
      [2] = {292, 432},
      [3] = {
        252,
        362,
        472
      }
    }
    for k, v in pairs(info.advert_reward) do
      index = index + 1
      self.UI.PanelBig.ItemAdvert[index].Item:setVisible(true)
      texture = MiniuiGetItemIconTexture(k)
      if texture then
        self.UI.PanelBig.ItemAdvert[index].Icon:setTexture(texture)
      end
      def = Getitemdef(k)
      if def and def.Name and v.total_num then
        self.UI.PanelBig.ItemAdvert[index].Name:setText(def.Name .. "x" .. v.total_num)
      end
    end
    for i = 1, 3 do
      if i <= index then
        self.UI.PanelBig.ItemAdvert[i].Item:setX(pos[index][i])
      else
        self.UI.PanelBig.ItemAdvert[i].Item:setVisible(false)
      end
    end
    index = 0
    texture, def = nil, nil
    for k, v in pairs(info.normal_reward) do
      index = index + 1
      self.UI.PanelBig.Item[index].Item:setVisible(true)
      self.UI.PanelBig.ItemNormal[index].Item:setVisible(true)
      texture = MiniuiGetItemIconTexture(k)
      if texture then
        self.UI.PanelBig.Item[index].Icon:setTexture(texture)
        self.UI.PanelBig.ItemNormal[index].Icon:setTexture(texture)
      end
      def = Getitemdef(k)
      if def and def.Name and v.total_num then
        self.UI.PanelBig.Item[index].Name:setText(def.Name .. "x" .. v.total_num)
        self.UI.PanelBig.ItemNormal[index].Name:setText(def.Name .. "x" .. v.total_num)
      end
    end
    for i = 1, 3 do
      if i <= index then
        self.UI.PanelBig.Item[i].Item:setX(pos2[index][i])
        self.UI.PanelBig.ItemNormal[i].Item:setX(pos[index][i])
      else
        self.UI.PanelBig.Item[i].Item:setVisible(false)
        self.UI.PanelBig.ItemNormal[i].Item:setVisible(false)
      end
    end
  elseif info.advert_reward and next(info.advert_reward) then
    self.UI.PanelCtrl:setSelectedIndex(0)
    local index = 0
    local texture, def
    local pos = {
      [1] = {615},
      [2] = {545, 685},
      [3] = {
        505,
        615,
        725
      }
    }
    for k, v in pairs(info.advert_reward) do
      index = index + 1
      self.UI.PanelSmall.ItemAdvert[index].Item:setVisible(true)
      texture = MiniuiGetItemIconTexture(k)
      if texture then
        self.UI.PanelSmall.ItemAdvert[index].Icon:setTexture(texture)
        self.UI.PanelSmall.ItemAdvert[index].Icon:setTexture(texture)
      end
      def = Getitemdef(k)
      if def and def.Name and v.total_num then
        self.UI.PanelSmall.ItemAdvert[index].Name:setText(def.Name .. "x" .. v.total_num)
        self.UI.PanelSmall.ItemAdvert[index].Name:setText(def.Name .. "x" .. v.total_num)
      end
    end
    for i = 1, 3 do
      if i <= index then
        self.UI.PanelSmall.ItemAdvert[i].Item:setX(pos[index][i])
      else
        self.UI.PanelSmall.ItemAdvert[i].Item:setVisible(false)
      end
    end
  end
end
