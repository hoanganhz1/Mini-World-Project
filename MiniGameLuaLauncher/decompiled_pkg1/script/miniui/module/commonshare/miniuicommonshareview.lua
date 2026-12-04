local MiniUICommonShareView = Class("MiniUICommonShareView", ClassList.UIBaseView)

function MiniUICommonShareView:Create(param)
  return ClassList[self.className].new(param)
end

function MiniUICommonShareView:GetHandleNodes()
  self.widgets = {}
  local widgets = self.widgets
  widgets.btn_close = self.root:getChild("m2_buttonclose")
  widgets.bg_loader = self.root:getChild("m2_Back")
  widgets.bg_white = self.root:getChild("n70")
  widgets.btn_messenger = self.root:getChild("m2_buttonfxMessenger")
  widgets.btn_facebook = self.root:getChild("m2_buttonfxFb")
  widgets.btn_zalo = self.root:getChild("m2_buttonfxZalo")
  widgets.btn_whatsapp = self.root:getChild("m2_buttonfxWhatsApp")
  widgets.text_zalo = self.root:getChild("m2_ZaloLabel")
  widgets.text_facebook = self.root:getChild("m2_FbLabel")
  widgets.text_messenger = self.root:getChild("m2_MessengerLabel")
  widgets.text_whatsapp = self.root:getChild("m2_WhatsAppLabel")
  widgets.uin_txt = self.root:getChild("m2_AuthorId")
  widgets.name_txt = self.root:getChild("m2_Author")
  widgets.qrCode_img = self.root:getChild("m2_Qrc")
  widgets.m2_QrcLabel = self.root:getChild("m2_QrcLabel")
  widgets.head = self.root:getChild("n55")
  widgets.head_img = widgets.head:getChild("m2_Ico")
  widgets.headFrame_img = widgets.head:getChild("m2_IcoFrame")
  widgets.m2_buttonfxDt = self.root:getChild("m2_buttonfxDt")
  widgets.m2_textfxDt = self.root:getChild("m2_textfxDt")
  widgets.m2_buttondown = self.root:getChild("m2_buttondown")
  widgets.save_link_btn = self.root:getChild("save_link_btn")
  widgets.save_link_txt = self.root:getChild("save_link_txt")
  self.controller = self.root:getController("localShare")
  self.controller:setSelectedIndex(0)
  self.root:SetFrameLevel(3000)
  widgets.m2_QrcLabel:setVisible(false)
end

function MiniUICommonShareView:ShowDynamticBtn(bShow)
  if self.widgets.m2_buttonfxDt then
    self.widgets.m2_buttonfxDt:setVisible(bShow)
  end
  if self.widgets.m2_textfxDt then
    self.widgets.m2_textfxDt:setVisible(bShow)
  end
end

function MiniUICommonShareView:Init(param)
  self.super:Init(param)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function MiniUICommonShareView:SetQrCodeUrl(url)
  local filename = "/data/http/thumbs/common_share_qrcode.png"
  if QRCode:EncodeStringToPngFile(url, filename, 8, LuaColorRGBA(0, 0, 0, 255), LuaColorRGBA(255, 255, 255, 255)) and self.widgets.qrCode_img and not tolua.isnull(self.widgets.qrCode_img) then
    self.widgets.qrCode_img:setIcon(filename)
  end
end

function MiniUICommonShareView:SetUserInfo()
  self.widgets.name_txt:setText(AccountManager:getNickName())
  self.widgets.uin_txt:setText(AccountManager:getUin() or get_default_uin())
  HeadFrameCtrl:CurrentHeadFramePic(self.widgets.headFrame_img)
  HeadCtrl:CurrentIconHead(self.widgets.head_img)
end

function MiniUICommonShareView:SetShareBG(bgPath)
  if bgPath then
    self.widgets.bg_loader:setIcon(bgPath)
  end
end

function MiniUICommonShareView:OnShow()
  if GetClientInfo():isPC() and get_game_env() ~= 11 then
    self.widgets.btn_facebook:setVisible(false)
    self.widgets.btn_zalo:setVisible(false)
    self.widgets.btn_messenger:setVisible(false)
    self.widgets.btn_whatsapp:setVisible(false)
    self.widgets.text_facebook:setVisible(false)
    self.widgets.text_zalo:setVisible(false)
    self.widgets.text_messenger:setVisible(false)
    self.widgets.text_whatsapp:setVisible(false)
  else
    local canFBShare = ShareInterface.checkShareCondition(NewShareMainButtonType.FxFb)
    local canZaloShare = GetClientInfo():CheckAppInstall(NewShareMainButtonType.FxZalo)
    local canMsgShare = ShareInterface.checkShareCondition(NewShareMainButtonType.FxFbMsg)
    local canWhatsAppShare = ShareInterface.checkShareCondition(NewShareMainButtonType.FxWhatsApp)
    self.widgets.btn_facebook:setVisible(canFBShare)
    self.widgets.text_facebook:setVisible(canFBShare)
    self.widgets.btn_zalo:setVisible(canZaloShare)
    self.widgets.text_zalo:setVisible(canZaloShare)
    self.widgets.btn_messenger:setVisible(canMsgShare)
    self.widgets.text_messenger:setVisible(canMsgShare)
    self.widgets.btn_whatsapp:setVisible(canWhatsAppShare)
    self.widgets.text_whatsapp:setVisible(canWhatsAppShare)
  end
end

function MiniUICommonShareView:RefreshPicture(path, isAutoSize)
  self.widgets.bg_loader:setIcon(path)
  local width, height = 839, 472
  if isAutoSize then
    width = self.widgets.bg_loader:getWidth()
    height = self.widgets.bg_loader:getHeight()
  end
  self.widgets.bg_loader:setWidth(width)
  self.widgets.bg_loader:setHeight(height)
  self.widgets.bg_white:setWidth(width + 14)
  self.widgets.bg_white:setHeight(height + 14)
end
