local view = Class("GiftShopDynamicView")

function view:UpdateItem(item, param)
  item:Show()
  local nameTxt = self:GetChild("Name", item)
  local icon = self:GetChild("Icon", item)
  local priceTxt = self:GetChild("Price", item)
  local priceIcon = self:GetChild("PriceIcon", item)
  local ownedBtn = self:GetChild("OwnedBtn", item)
  local iconsCfg = {
    [1] = {
      xml = "ui/mobile/texture2/common_icon.xml",
      name = "icon_coin"
    },
    [2] = {
      xml = "ui/mobile/texture2/common_icon.xml",
      name = "icon_minidou"
    }
  }
  local price = param.buyConfig.unitPrice
  local costType = param.buyConfig.quality
  local langConfig = CanViewNoticeService:getConfigByLang(param.giftConfig.langConfig)
  local name = langConfig.title
  local langUrl = langConfig.pic
  local urlAddress = ClientUrl:GetUrlString("NoticeImgPath")
  langUrl = urlAddress .. langUrl
  if iconsCfg[costType] then
    priceIcon:SetTextureHuiresXml(iconsCfg[costType].xml)
    priceIcon:SetTexUV(iconsCfg[costType].name)
    priceIcon:Show()
  else
    priceIcon:Hide()
  end
  priceTxt:SetText(price)
  nameTxt:SetText(name)
  self:downloadIconPng(icon:GetName(), langUrl)
  if self:IsOwnedAll(param.giftConfig) then
    ownedBtn:Show()
  else
    ownedBtn:Hide()
  end
  self:ShowMarkIcon(item, param.giftConfig.giftLabel)
end

function view:IsOwnedAll(giftConfig)
  if giftConfig.giftType == 1 then
    if not giftConfig.giftGeneralContent.items or #giftConfig.giftGeneralContent.items == 0 then
      return true
    end
    for i, v in ipairs(giftConfig.giftGeneralContent.items) do
      local itemId = v.id
      local itemDef = ItemDefCsv:get(itemId)
      if not LotteryGiftDynamicCtrl:CheckItemOwned(itemDef) then
        return false
      end
    end
    return true
  else
    return false
  end
end

function view:ShowMarkIcon(item, typeId)
  local tag = self:GetChild("Tag", item)
  tag:Hide()
  local skinTag = {
    [4] = {
      pic = "label_shop_hot",
      nameId = 21671
    },
    [3] = {
      pic = "label_shop_time",
      nameId = 3156
    },
    [2] = {
      pic = "label_shop_new",
      nameId = 30059
    },
    [1] = {
      pic = "label_shop_sale",
      nameId = 9003
    }
  }
  if typeId and skinTag[typeId] then
    local tagBg = self:GetChild("Bg", tag)
    local tagName = self:GetChild("Name", tag)
    local skinTag = skinTag[typeId]
    tagBg:SetTexUV(skinTag.pic)
    tagName:SetText(GetS(skinTag.nameId))
    tag:Show()
  end
end

function view:GetChild(childName, node)
  local node = node or self.root
  local selfName = node:GetName()
  local childFullName = selfName .. childName
  return getglobal(childFullName)
end

function view:downloadIconPng(iconName, url)
  local szFilepath = g_download_root .. "shopgift_" .. ns_advert.func.trimUrlFile(url) .. "_"
  getglobal(iconName):Hide()
  
  local function downloadPng_cb(global_name)
    if self.m_downloadUrlList[global_name] then
      getglobal(global_name):SetTexture(szFilepath, true)
      getglobal(global_name):Show()
      self.m_downloadUrlList[global_name] = nil
    end
  end
  
  if not self.m_downloadUrlList then
    self.m_downloadUrlList = {}
  end
  self.m_downloadUrlList[iconName] = url
  ns_http.func.downloadPng(url, szFilepath, nil, iconName, downloadPng_cb)
end

if not _G.GiftShopDynamicView then
  _G.GiftShopDynamicView = view.new()
end
