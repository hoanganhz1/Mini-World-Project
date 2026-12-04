local MapAndMiniBeansShareView = Class("MapAndMiniBeansShareView", ClassList.UIBaseView)

function MapAndMiniBeansShareView:Create(param)
  return ClassList.MapAndMiniBeansShareView.new(param)
end

function MapAndMiniBeansShareView:Init(param)
end

function MapAndMiniBeansShareView:MiniBeansShareInit(param)
  t_share_data.imgPath = param.imgPath and param.imgPath or ""
  t_share_data.title = GetS(1000277)
  local temp = tostring(50) .. GetS(3841)
  t_share_data.text = GetS(1000184, temp)
end

function MapAndMiniBeansShareView:WeekendGiftShareInit(param)
  t_share_data.imgPath = ""
  t_share_data.title = param.title and param.title or "\229\145\168\230\156\171\233\153\144\230\151\182\229\165\189\231\164\188"
  t_share_data.text = param.content and param.content or "\229\145\168\230\156\171\229\188\128\229\165\189\231\164\188\239\188\129\233\162\134\233\153\144\229\174\154\230\176\184\228\185\133\231\154\174\232\130\164\231\162\142\231\137\135"
end

function MapAndMiniBeansShareView:TreasureShareInit(param)
  t_share_data.imgPath = ""
  t_share_data.title = param.title and param.title or "\229\191\171\230\157\165\228\184\186\229\155\189\229\174\157\229\187\186\231\173\145\230\138\149\231\165\168\229\144\167"
  t_share_data.text = param.content and param.content or "\229\155\189\229\174\157\229\164\141\229\136\187\232\174\161\229\136\146\229\134\179\232\181\155\232\191\155\232\161\140\228\184\173\239\188\140\230\157\165\228\184\186\228\189\160\229\150\156\230\172\162\231\154\132\228\189\156\229\147\129\230\138\149\231\165\168\232\181\162\229\165\150\229\138\177~\227\128\130"
end

function MapAndMiniBeansShareView:HideWeekendGiftTitle()
  self.root:getChildByPath("n48.n40"):setVisible(false)
  self.root:getChildByPath("n48.n50"):setVisible(false)
end

function MapAndMiniBeansShareView:BirthdayPartyInit(param)
  t_share_data.imgPath = param.imgPath and param.imgPath or ""
  t_share_data.title = param.title and param.title or GetS(1110104)
  t_share_data.text = param.content and param.content or GetS(1110105)
end

local btnType2ConfigKey = {
  [NewShareMainButtonType.FxFb] = "facebook",
  [NewShareMainButtonType.FxTw] = "twitter",
  [NewShareMainButtonType.FxZalo] = "zalo",
  [NewShareMainButtonType.FxFbMsg] = "messenger",
  [NewShareMainButtonType.FxWx] = "wechat",
  [NewShareMainButtonType.FxQQ] = "qq",
  [NewShareMainButtonType.FxWhatsApp] = "whatsapp"
}
local titleUrl = {
  "ui://mrjoxhgzkodx68",
  "ui://mrjoxhgzkodx6g",
  "ui://mrjoxhgzkodx6h",
  "ui://mrjoxhgzkodx6i",
  "ui://mrjoxhgzkodx6j",
  "ui://mrjoxhgzkodx6k",
  "ui://mrjoxhgzkodx6l",
  "ui://mrjoxhgzkodx6m",
  "ui://mrjoxhgzkodx6n",
  "ui://mrjoxhgzkodx69",
  "ui://mrjoxhgzkodx6a",
  "ui://mrjoxhgzkodx6b",
  "ui://mrjoxhgzkodx6c",
  "ui://mrjoxhgzkodx6d",
  "ui://mrjoxhgzkodx6e",
  "ui://mrjoxhgzkodx6f"
}

function MapAndMiniBeansShareView:MapShareInit(param)
  if param.worldDesc then
    self.widgets.authorId:setText(GetS(3070) .. ":" .. param.worldDesc.realowneruin)
    self.widgets.author:setText(GenerateUBBStr(DefMgr:filterString(param.worldDesc.realNickName)))
    MapShareSetIcoAndFrame(self.widgets.ico, self.widgets.icoFrame, param.worldDesc)
    t_share_data.imgPath = param.pixPath
    if IsInHomeLandMap and IsInHomeLandMap() then
      t_share_data.title = GetS(1000276)
      t_share_data.text = GetS(1000280)
      self.widgets.shareLeft:setText(GetS(1000185))
    else
      t_share_data.title = GetS(1000275, param.worldDesc.realNickName)
      t_share_data.text = GetS(1000184)
      self.widgets.shareLeft:setText(GetS(1000184))
    end
    self.widgets.shareLabel:setVisible(false)
    self.widgets.shareRight:setVisible(false)
  elseif param.map then
    self:SetMapInfo(param)
  else
    HeadFrameCtrl:CurrentHeadFramePic(self.widgets.icoFrame)
    HeadCtrl:CurrentIconHead(self.widgets.ico)
  end
  self.widgets.back:setIcon(param.imagePath)
end

function MapAndMiniBeansShareView:InitView(param)
  self.backCom = self.root:getChild("backComponent")
  self.root:SetFrameStrata(FS_HIGH)
  self.root:SetFrameLevel(1000)
  if param.shareType == MapShareType.Map then
    self.widgets.typeCtrl:setSelectedIndex(0)
    self:MapShareInit(param)
    GetClientInfo():setClickEffectEnabled(false)
  elseif param.shareType == MapShareType.MiniBeans then
    self.widgets.typeCtrl:setSelectedIndex(1)
    self.root:SetFrameStrata(FS_HIGH)
    self.root:SetFrameLevel(1000)
    self:MiniBeansShareInit(param)
    self.widgets.titleLoader:setURL(titleUrl[get_game_lang()])
  elseif param.shareType == MapShareType.WeekendGift then
    self.widgets.typeCtrl:setSelectedIndex(2)
    self.root:SetFrameStrata(FS_HIGH)
    self.root:SetFrameLevel(5500)
    self:WeekendGiftShareInit(param)
    self.widgets.back:setIcon(param.imgPath)
  elseif param.shareType == MapShareType.Treasure then
    self.widgets.typeCtrl:setSelectedIndex(3)
    self:TreasureShareInit(param)
    self.widgets.back:setIcon(param.imgPath)
    self:HideWeekendGiftTitle()
  end
  self.configKey2Nodes = {
    [NewShareMainButtonType.FxFb] = {
      self.widgets.fbLabel,
      self.widgets.buttonfxFb
    },
    [NewShareMainButtonType.FxZalo] = {
      self.widgets.zaloLabel,
      self.widgets.buttonfxZalo
    },
    [NewShareMainButtonType.FxFbMsg] = {
      self.widgets.messengerLabel,
      self.widgets.buttonfxMessenger
    },
    [NewShareMainButtonType.FxTw] = {
      self.widgets.twLabel,
      self.widgets.buttonfxTw
    },
    [NewShareMainButtonType.FxWhatsApp] = {
      self.widgets.whatsAppLabel,
      self.widgets.buttonfxWhatsApp
    }
  }
  print("ns_version.qq_share.show_QR_code", ns_version.qq_share.show_QR_code)
  if not check_apiid_ver_conditions(ns_version.qq_share.show_QR_code) then
    self.widgets.qrc:setVisible(false)
    self.widgets.qrcLabel:setVisible(false)
    self.widgets.wxLabel:setVisible(false)
    self.widgets.qQLabel:setVisible(false)
    self.widgets.fbLabel:setVisible(false)
    self.widgets.twLabel:setVisible(false)
    self.widgets.zaloLabel:setVisible(false)
    self.widgets.messengerLabel:setVisible(false)
    self.widgets.whatsAppLabel:setVisible(false)
    self.widgets.buttonfxWx:setVisible(false)
    self.widgets.buttonfxQQ:setVisible(false)
    self.widgets.buttonfxFb:setVisible(false)
    self.widgets.buttonfxTw:setVisible(false)
    self.widgets.buttonfxZalo:setVisible(false)
    self.widgets.buttonfxMessenger:setVisible(false)
    self.widgets.buttonfxWhatsApp:setVisible(false)
  else
    for btnType, nodes in pairs(self.configKey2Nodes) do
      local bShow = self:CheckCanShow(btnType, param.shareType)
      for _, v in pairs(nodes) do
        v:setVisible(bShow)
      end
    end
  end
  if IsInHomeLandMap and IsInHomeLandMap() then
    for btnType, nodes in pairs(self.configKey2Nodes) do
      for _, v in pairs(nodes) do
        v:setVisible(false)
      end
    end
  end
  local sortKeys = {
    NewShareMainButtonType.FxWhatsApp,
    NewShareMainButtonType.FxFb,
    NewShareMainButtonType.FxZalo,
    NewShareMainButtonType.FxFbMsg,
    NewShareMainButtonType.FxTw
  }
  local posy = 500
  local space = -125
  for _, btnType in ipairs(sortKeys) do
    local nodes = self.configKey2Nodes[btnType]
    local btn = nodes[2]
    if btn:isVisible() then
      btn:setY(posy)
      posy = posy + space
    end
  end
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function MapAndMiniBeansShareView:CheckCanShow(btnType, shareType)
  if shareType ~= MapShareType.MiniBeans then
    return ShareInterface.checkShareCondition()
  end
  if not ns_shop_config2.share_cfg or btnType == nil then
    return false
  end
  local btnName = btnType2ConfigKey[btnType]
  if check_apiid_ver_conditions(ns_shop_config2.share_cfg[btnName]) then
    if GetClientInfo():isPC() and get_game_env() == 11 then
      return true
    end
    if GetClientInfo():CheckAppInstall(btnType) then
      return true
    end
  end
  return false
end

function MapAndMiniBeansShareView:SetMapInfo(param)
  if param.map then
    t_share_data.title = param.map.name
    MapDescShareSetIcoAndFrame(self.widgets.ico, self.widgets.icoFrame, param.map)
    self.widgets.authorId:setText(GetS(3070) .. ":" .. param.map.author_uin)
    self.widgets.author:setText(GenerateUBBStr(DefMgr:filterString(param.map.author_name)))
    local download_num = param.map.download_count or 0
    param.shareNum = GetSharePercentage(download_num)
    local sharetext = param.shareNum .. "%"
    self.widgets.shareLeft:setText(GetS(1000184))
  elseif param.worldDesc then
    self.widgets.authorId:setText(GetS(3070) .. ":" .. param.worldDesc.realowneruin)
    self.widgets.author:setText(GenerateUBBStr(DefMgr:filterString(param.worldDesc.realNickName)))
    MapShareSetIcoAndFrame(self.widgets.ico, self.widgets.icoFrame, param.worldDesc)
    t_share_data.imgPath = param.pixPath
    if IsInHomeLandMap and IsInHomeLandMap() then
      t_share_data.title = GetS(1000276)
      t_share_data.text = GetS(1000280)
      self.widgets.shareLeft:setText(GetS(1000185))
    else
      t_share_data.title = GetS(1000275, param.worldDesc.realNickName)
      t_share_data.text = GetS(1000184)
      self.widgets.shareLeft:setText(GetS(1000184))
    end
  end
  self.widgets.shareLabel:setVisible(false)
  self.widgets.shareRight:setVisible(false)
end

function MapAndMiniBeansShareView:setQrCodeUrl(url)
  local filename = "/data/http/thumbs/share_map_and_minibeans.png"
  if QRCode:EncodeStringToPngFile(url, filename, 8, LuaColorRGBA(0, 0, 0, 255), LuaColorRGBA(255, 255, 255, 255)) and self.widgets.qrc then
    self.widgets.qrc:setIcon(filename)
  end
end
