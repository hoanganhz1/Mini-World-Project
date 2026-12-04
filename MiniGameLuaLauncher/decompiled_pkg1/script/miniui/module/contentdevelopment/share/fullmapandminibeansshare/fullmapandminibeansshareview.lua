local FullMapAndMiniBeansShareView = Class("FullMapAndMiniBeansShareView", ClassList.UIBaseView)

function FullMapAndMiniBeansShareView:Create(param)
  return ClassList.FullMapAndMiniBeansShareView.new(param)
end

function FullMapAndMiniBeansShareView:Init(param)
end

function FullMapAndMiniBeansShareView:HideMiniBean()
  self.widgets.miniBeansLabel:setVisible(false)
  self.widgets.miniBeansLeft:setVisible(false)
  self.widgets.miniBeansRight:setVisible(false)
end

function FullMapAndMiniBeansShareView:MapShareInit(param)
  self.widgets.back:setIcon(param.imagePath)
  if param.worldDesc then
    local worldDesc = AccountManager:getCurWorldDesc()
    self.widgets.authorId:setText(GetS(3070) .. ":" .. worldDesc.realowneruin)
    self.widgets.author:setText(GenerateUBBStr(DefMgr:filterString(worldDesc.realNickName)))
    MapShareSetIcoAndFrame(self.widgets.ico, self.widgets.icoFrame, worldDesc)
    self.widgets.shareLeft:setText(GetS(1000184))
  else
    MapDescShareSetIcoAndFrame(self.widgets.ico, self.widgets.icoFrame, param.map)
    self.widgets.authorId:setText(GetS(3070) .. ":" .. param.map.author_uin)
    self.widgets.author:setText(GenerateUBBStr(DefMgr:filterString(param.map.author_name)))
    if param.shareNum then
      local sharetext = param.shareNum .. "%"
      self.widgets.shareLeft:setText(GetS(1000184))
    end
  end
  self.widgets.shareLabel:setVisible(false)
  self.widgets.shareRight:setVisible(false)
end

function FullMapAndMiniBeansShareView:InitView(param)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.root:SetFrameStrata(FS_HIGH)
  self.root:SetFrameLevel(1000)
  if not check_apiid_ver_conditions(ns_version.qq_share.show_QR_code) then
    self.widgets.qrc:setVisible(false)
    self.widgets.qrcLabel:setVisible(false)
  end
  print("save view get param is ", param)
  if param.shareType == MapShareType.Map then
    self.widgets.typeCtrl:setSelectedIndex(0)
    self:MapShareInit(param)
  elseif param.shareType == MapShareType.MiniBeans then
    self.widgets.typeCtrl:setSelectedIndex(1)
    self.root:SetFrameStrata(FS_HIGH)
    self.root:SetFrameLevel(1000)
    self.widgets.back:setIcon(param.pixPath)
    print("start set qr code url")
    self:setQrCodeUrl(param.url)
    self.widgets.qrcLabel:setVisible(false)
  elseif param.shareType == MapShareType.WeekendGift then
    self.widgets.typeCtrl:setSelectedIndex(2)
    self.root:SetFrameStrata(FS_HIGH)
    self.root:SetFrameLevel(5500)
    self.widgets.back:setIcon(param.pixPath)
    self:HideMiniBean()
    self.widgets.titleDesc:setText(GetS(1000219))
  elseif param.shareType == MapShareType.Treasure then
    self.widgets.typeCtrl:setSelectedIndex(1)
    self.widgets.back:setIcon(param.pixPath)
    self:HideMiniBean()
  end
end

function FullMapAndMiniBeansShareView:setQrCodeUrl(url)
  local filename = "/data/http/thumbs/share_map_and_minibeans.png"
  print("enter qrcode url", url)
  if QRCode:EncodeStringToPngFile(url, filename, 8, LuaColorRGBA(0, 0, 0, 255), LuaColorRGBA(255, 255, 255, 255)) then
    print("encode png is ok")
    if self.widgets.qrc then
      print("start set qrc icon")
      self.widgets.qrc:setIcon(filename)
    end
  end
end
