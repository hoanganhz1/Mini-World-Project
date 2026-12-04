local MapDescShareView = Class("MapDescShareView", ClassList.UIBaseView)

function MapDescShareView:Create(param)
  return ClassList.MapDescShareView.new(param)
end

function MapDescShareView:Init(param)
end

function MapDescShareView:InitView(param)
  self.backCom = self.root:getChild("backComponent")
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.root:SetFrameStrata(FS_HIGH)
  self.root:SetFrameLevel(3201)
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
    [NewShareMainButtonType.FxSaveLinke] = {
      self.widgets.saveShareLinkTxt,
      self.widgets.saveShareLinkBtn
    },
    [NewShareMainButtonType.FxWhatsApp] = {
      self.widgets.whatsAppLabel,
      self.widgets.buttonfxWhatsApp
    }
  }
  print("ns_version.qq_share.show_QR_code is ", ns_version.qq_share.show_QR_code)
  if not check_apiid_ver_conditions(ns_version.qq_share.show_QR_code) then
    print("MapDescShareView:InitView(): ns_version false")
    self.widgets.qrc:setVisible(false)
    self.widgets.qrcLabel:setVisible(false)
    self.widgets.wxLabel:setVisible(false)
    self.widgets.qQLabel:setVisible(false)
    self.widgets.fbLabel:setVisible(false)
    self.widgets.twLabel:setVisible(false)
    self.widgets.zaloLabel:setVisible(false)
    self.widgets.whatsAppLabel:setVisible(false)
    self.widgets.messengerLabel:setVisible(false)
    self.widgets.buttonfxWx:setVisible(false)
    self.widgets.buttonfxQQ:setVisible(false)
    self.widgets.buttonfxFb:setVisible(false)
    self.widgets.buttonfxTw:setVisible(false)
    self.widgets.buttonfxZalo:setVisible(false)
    self.widgets.buttonfxMessenger:setVisible(false)
    self.widgets.buttonfxWhatsApp:setVisible(false)
  else
    for btnType, nodes in pairs(self.configKey2Nodes) do
      local bShow = ShareInterface.checkShareCondition(btnType)
      for _, v in pairs(nodes) do
        v:setVisible(bShow)
      end
    end
  end
  if param.from == "map" then
    self.widgets.buttonfxGame:setVisible(false)
    self.widgets.shareFriendLabel:setVisible(false)
  end
  if param.from == "Home" then
    self.widgets.likeLeft:setText(GetS(1000185))
  else
    self.widgets.likeLeft:setText(GetS(1000184))
  end
  if param.map then
    MapDescShareSetIcoAndFrame(self.widgets.ico, self.widgets.icoFrame, param.map)
    LoadSetMapThumbnail(param.map, self.widgets.mapIco)
    local download_num = 0
    download_num = param.map.download_count or 0
    local StrDownNum = ""
    if lang_show_as_K() and 1000 < download_num then
      StrDownNum = string.format("%0.1f", download_num / 1000) .. "K"
    elseif 10000 < download_num then
      StrDownNum = string.format("%0.1f", download_num / 10000) .. GetS(3841)
    else
      StrDownNum = tostring(download_num)
    end
    local type = GetDescShareType(download_num)
    self.widgets.style:setSelectedIndex(type)
    param.shareNum = GetSharePercentage(download_num)
    t_share_data.title = DefMgr:filterString(param.map.name)
    t_share_data.text = GetS(1000184, StrDownNum, GetS(g_sharedata.mapLabelText[param.map.label]))
    self.widgets.map:setText(DefMgr:filterString(param.map.name))
    self.widgets.map:setVisible(true)
    self.widgets.mapBg:setVisible(true)
  else
    self.widgets.map:setVisible(false)
    self.widgets.mapBg:setVisible(false)
    if param.bInGame then
      HeadCtrl:DefaultHeadTex(self.widgets.ico)
      local head_frame_id_ = getkv("head_frame_id")
      if head_frame_id_ and 0 < head_frame_id_ then
        self.widgets.icoFrame:setIcon(HeadFrameCtrl:getTexPath(head_frame_id_))
      end
    else
      local worldDesc = AccountManager:getCurWorldDesc()
      MapShareSetIcoAndFrame(self.widgets.ico, self.widgets.icoFrame, worldDesc)
    end
  end
  if not param.map then
    self.root:getChildByPath("n51.m2_title3"):setVisible(true)
  else
    self.root:getChildByPath("n51.m2_title3"):setVisible(false)
  end
  self.widgets.authorId:setText(GetS(3070) .. ":" .. param.authorid)
  self.widgets.author:setText(GenerateUBBStr(DefMgr:filterString(param.author)))
  if param.from == "Home" then
    self.widgets.fbLabel:setVisible(false)
    self.widgets.twLabel:setVisible(false)
    self.widgets.zaloLabel:setVisible(false)
    self.widgets.messengerLabel:setVisible(false)
    self.widgets.whatsAppLabel:setVisible(false)
    self.widgets.buttonfxFb:setVisible(false)
    self.widgets.buttonfxTw:setVisible(false)
    self.widgets.buttonfxZalo:setVisible(false)
    self.widgets.buttonfxMessenger:setVisible(false)
    self.widgets.buttonfxWhatsApp:setVisible(false)
  end
  local sortKeys = {
    NewShareMainButtonType.FxSaveLinke,
    NewShareMainButtonType.FxFb,
    NewShareMainButtonType.FxZalo,
    NewShareMainButtonType.FxFbMsg,
    NewShareMainButtonType.FxTw,
    NewShareMainButtonType.FxWhatsApp
  }
  self:SetWholeCreate(param)
  g_ASLog("self.widgets.saveShareLinkBtn is complete")
  if param.isCloudArchive then
    self.widgets.buttonfxDt:setVisible(false)
    self.widgets.shareDTtxt:setVisible(false)
  end
end

function MapDescShareView:setQrCodeUrl(url)
  local filename = "/data/http/thumbs/share_map_desc.png"
  if QRCode:EncodeStringToPngFile(url, filename, 8, LuaColorRGBA(0, 0, 0, 255), LuaColorRGBA(255, 255, 255, 255)) and self.widgets.qrc then
    self.widgets.qrc:setIcon(filename)
  end
end

function MapDescShareView:SetWholeCreate(param)
  g_ASLog("SetWholeCreate", param)
  g_ASLog("self.widgets.saveShareLinkBtn is null", self.widgets.saveShareLinkBtn == nil)
  if param.wholeCreateParam then
    self:__setWholeCreate(param.wholeCreateParam)
    self.widgets.buttonfxGame:setVisible(false)
    self.widgets.shareFriendLabel:setVisible(false)
    if GetClientInfo():isPC() then
      self.widgets.fbLabel:setVisible(false)
      self.widgets.twLabel:setVisible(false)
      self.widgets.zaloLabel:setVisible(false)
      self.widgets.whatsAppLabel:setVisible(false)
      self.widgets.messengerLabel:setVisible(false)
      self.widgets.buttonfxFb:setVisible(false)
      self.widgets.buttonfxTw:setVisible(false)
      self.widgets.buttonfxZalo:setVisible(false)
      self.widgets.buttonfxMessenger:setVisible(false)
      self.widgets.buttonfxWhatsApp:setVisible(false)
    end
  end
  self.widgets.saveShareLinkBtn:setVisible(param.wholeCreateParam ~= nil)
  self.widgets.saveShareLinkTxt:setVisible(param.wholeCreateParam ~= nil)
end

function MapDescShareView:__setWholeCreate(param)
  self.widgets.likeLeft:setText(param.title)
end

return MapDescShareView
