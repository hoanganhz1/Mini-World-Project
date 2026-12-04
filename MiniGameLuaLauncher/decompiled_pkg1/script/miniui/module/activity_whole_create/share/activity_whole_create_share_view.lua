local view = Class("activityWholeCreateShareView", ClassList.UIBaseView)
local firtsPosY = 553
local firstPosX = 1104
local offset = -129

function view:Create(param)
  return ClassList[self.className].new(param)
end

function view:GetHandleNodes()
  self.widgets = {}
  local widgets = self.widgets
  widgets.close_btn = self.root:getChild("m2_buttonclose")
  widgets.bg_loader = self.root:getChild("m2_Back")
  widgets.msgShare_btn = self.root:getChild("m2_buttonfxMessenger")
  widgets.fbShare_btn = self.root:getChild("m2_buttonfxFb")
  widgets.zaloShare_btn = self.root:getChild("m2_buttonfxZalo")
  widgets.whatsAppShare_btn = self.root:getChild("m2_buttonfxWhatsApp")
  widgets.zaloShare_txt = self.root:getChild("m2_ZaloLabel")
  widgets.fbShare_txt = self.root:getChild("m2_FbLabel")
  widgets.msgShare_txt = self.root:getChild("m2_MessengerLabel")
  widgets.whatsAppShare_txt = self.root:getChild("m2_WhatsAppLabel")
  widgets.uin_txt = self.root:getChild("m2_AuthorId")
  widgets.name_txt = self.root:getChild("m2_Author")
  widgets.qrCode_img = self.root:getChild("m2_Qrc")
  widgets.head = self.root:getChild("n55")
  widgets.head_img = widgets.head:getChild("m2_Ico")
  widgets.headFrame_img = widgets.head:getChild("m2_IcoFrame")
  widgets.m2_buttonfxDt = self.root:getChild("m2_buttonfxDt")
  widgets.m2_buttondown = self.root:getChild("m2_buttondown")
  widgets.save_link_btn = self.root:getChild("save_link_btn")
  widgets.save_link_txt = self.root:getChild("save_link_txt")
end

function view:Init(param)
  self.super:Init(param)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function view:SetQrCodeUrl(url)
  local filename = "/data/http/thumbs/activity_whole_create_share_qrcode.png"
  if QRCode:EncodeStringToPngFile(url, filename, 8, LuaColorRGBA(0, 0, 0, 255), LuaColorRGBA(255, 255, 255, 255)) and self.widgets.qrCode_img and not tolua.isnull(self.widgets.qrCode_img) then
    self.widgets.qrCode_img:setIcon(filename)
  end
end

function view:SetUserInfo()
  self.widgets.name_txt:setText(AccountManager:getNickName())
  self.widgets.uin_txt:setText(AccountManager:getUin() or get_default_uin())
  HeadFrameCtrl:CurrentHeadFramePic(self.widgets.headFrame_img)
  HeadCtrl:CurrentIconHead(self.widgets.head_img)
end

function view:SetShareBG(bgPath)
  self.widgets.bg_loader:setIcon(bgPath)
end

function view:OnShow()
  if GetClientInfo():isPC() then
    self.widgets.fbShare_btn:setVisible(false)
    self.widgets.zaloShare_btn:setVisible(false)
    self.widgets.whatsAppShare_btn:setVisible(false)
    self.widgets.msgShare_btn:setVisible(false)
    self.widgets.fbShare_txt:setVisible(false)
    self.widgets.zaloShare_txt:setVisible(false)
    self.widgets.msgShare_txt:setVisible(false)
    self.widgets.whatsAppShare_txt:setVisible(false)
  else
    local canFBShare = ShareInterface.checkShareCondition(NewShareMainButtonType.FxFb)
    local canZaloShare = ShareInterface.checkShareCondition(NewShareMainButtonType.FxZalo)
    local canMsgShare = ShareInterface.checkShareCondition(NewShareMainButtonType.FxFbMsg)
    local canWhatsAppShare = ShareInterface.checkShareCondition(NewShareMainButtonType.FxWhatsApp)
    self.widgets.fbShare_btn:setVisible(canFBShare)
    self.widgets.zaloShare_btn:setVisible(canZaloShare)
    self.widgets.msgShare_btn:setVisible(canMsgShare)
    self.widgets.whatsAppShare_btn:setVisible(canWhatsAppShare)
    self.widgets.fbShare_txt:setVisible(canFBShare)
    self.widgets.zaloShare_txt:setVisible(canZaloShare)
    self.widgets.msgShare_txt:setVisible(canMsgShare)
    self.widgets.whatsAppShare_txt:setVisible(canWhatsAppShare)
    self:SortPos()
  end
end

function view:SortPos()
  local currentY = firtsPosY
  if self.widgets.save_link_btn:isVisible() then
    self.widgets.save_link_btn:setPosition(firstPosX, currentY)
    currentY = currentY + offset
  end
  if self.widgets.msgShare_btn:isVisible() then
    self.widgets.msgShare_btn:setPosition(firstPosX, currentY)
    currentY = currentY + offset
  end
  if self.widgets.zaloShare_btn:isVisible() then
    self.widgets.zaloShare_btn:setPosition(firstPosX, currentY)
    currentY = currentY + offset
  end
  if self.widgets.fbShare_btn:isVisible() then
    self.widgets.fbShare_btn:setPosition(firstPosX, currentY)
    currentY = currentY + offset
  end
  if self.widgets.whatsAppShare_btn:isVisible() then
    self.widgets.whatsAppShare_btn:setPosition(firstPosX, currentY)
    currentY = currentY + offset
  end
end
