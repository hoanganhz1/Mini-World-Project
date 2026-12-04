local FriendItem = {}
local mnw = _G.mnw_my_global
local ChatCfg = _G.HomeLandChatCfg
local StrBasicInfo = "BasicInfo"
local UiNameList = {
  Bkg = StrBasicInfo .. "Bkg",
  Name = StrBasicInfo .. "Name",
  Uin = StrBasicInfo .. "Uin",
  Checked = StrBasicInfo .. "Checked",
  GenderIcon = StrBasicInfo .. "GenderIcon",
  RedTag = StrBasicInfo .. "RedTag",
  Status = StrBasicInfo .. "Status",
  Head = StrBasicInfo .. "Head",
  HeadIcon = StrBasicInfo .. "HeadIcon",
  HeadFrameNormal = StrBasicInfo .. "HeadFrameNormal",
  HeadFramePushedBG = StrBasicInfo .. "HeadFramePushedBG",
  HeadBkg = StrBasicInfo .. "HeadBkg"
}
local GenderIconCfg = {
  [0] = {
    size = {28, 10},
    uvName = "icon_sex"
  },
  [1] = {
    size = {25, 25},
    uvName = "icon_male"
  },
  [2] = {
    size = {25, 25},
    uvName = "icon_female"
  }
}

function FriendItem:constructor(ui)
  self.m_data = {}
  self:baseConstructor(ui)
  self:__initUI()
end

function FriendItem:setItemHighlight(bHight)
  if bHight then
    self:getUiByName(UiNameList.Checked):Show()
  else
    self:getUiByName(UiNameList.Checked):Hide()
  end
end

function FriendItem:isItemHighlight()
  return self:getUiByName(UiNameList.Checked):IsShown()
end

function FriendItem:refreshByData(msgData, luaIdx)
  local uiRoot = self:uiRoot()
  if self:isInvalid(uiRoot) then
    return
  end
  if not msgData then
    uiRoot:Hide()
    return
  end
  self.m_data = msgData
  self.m_data.luaIdx = luaIdx
  uiRoot:Show()
  uiRoot:SetClientString(msgData.uin)
  local headIcon = self:getUiByName(UiNameList.HeadIcon)
  local headFrame = self:getUiByName(UiNameList.HeadFrame)
  local genderIcon = self:getUiByName(UiNameList.GenderIcon)
  local tStatus = self:getUiByName(UiNameList.Status)
  local bMiniCaptain = msgData.uin == GetMiniCaptainUin()
  self:getUiByName(UiNameList.RedTag):Hide()
  genderIcon:Show()
  tStatus:Show()
  if bMiniCaptain then
    genderIcon:Hide()
    tStatus:Hide()
  end
  G_VipNamePreFixEntrency(self:getUiByName(UiNameList.Name), msgData.uin, ReplaceFilterString(msgData.name), {
    r = 61,
    g = 69,
    b = 70
  })
  self:__refreshQqNick()
  self:getUiByName(UiNameList.Uin):SetText(GetS(4714, getShortUin(msgData.uin or 0)))
  local bOffline = not msgData.is_online and not bMiniCaptain
  genderIcon:SetGray(bOffline == true)
  headIcon:SetGray(bOffline == true)
  self:getUiByName(UiNameList.HeadFrameNormal):SetGray(bOffline == true)
  self:getUiByName(UiNameList.HeadFramePushedBG):SetGray(bOffline == true)
  self:getUiByName(UiNameList.HeadBkg):SetGray(bOffline == true)
  tStatus:SetTextColor(unpack(bOffline == true and ChatCfg.Layout.FriendListItem.StatusColorGray or ChatCfg.Layout.FriendListItem.StatusColorNormal))
  self:getUiByName(UiNameList.Bkg):SetTextureTemplate(bOffline == true and "TemplateBigBkg12" or "TemplateBigBkg6")
  msgData.gender = luaIdx % 3
  local genderData = GenderIconCfg[msgData.gender] or GenderIconCfg[0]
  if genderData then
    local scale = 0.75
    local w, h = unpack(genderData.size)
    genderIcon:SetSize(w * scale, h * scale)
    genderIcon:SetTexUV(genderData.uvName)
  end
  if msgData.is_online then
    local roomNum = AccountManager:getNumRoom() or 0
    local isInCollaborationMode = false
    if roomNum and 0 < roomNum then
      local roomDesc = AccountManager:getIthRoom(0)
      if roomDesc and roomDesc.connect_mode == 1 then
        isInCollaborationMode = true
      end
    end
    if msgData.is_ingame and not isInCollaborationMode then
      tStatus:SetText(GetS(4711))
    else
      tStatus:SetText(GetS(4715))
    end
  else
    tStatus:SetText(GetS(4716))
  end
  if HeadCtrl then
    local fridData = msgData
    if fridData.headurl and fridData.headurl ~= "" then
      headIcon:SetTexUV(0, 0, 0, 0)
      HeadCtrl:SetPlayerHead(headIcon:GetName(), 1, fridData.headurl)
    else
      HeadCtrl:SetPlayerHeadByUin(headIcon:GetName(), fridData.uin, fridData.headmodel, fridData.headskin, fridData.HasAvatar)
    end
    if t_exhibition and t_exhibition:CheckProfileBlackStat(fridData.uin) then
      headIcon:SetTextureCentrally("ui/snap_jubao.png")
    end
  end
end

function FriendItem:uin()
  return self.m_data.uin or 0
end

function FriendItem:getData()
  return self.m_data or {}
end

function FriendItem:showUiRedTag(bShow)
  local uiRoot = self:uiRoot()
  if self:isInvalid(uiRoot) then
    return
  end
  self:setUiVisible(self:getUiByName(UiNameList.RedTag), bShow == true)
end

function FriendItem:__initUI()
  self.allUi, self.allUiName = self:cacheAllUi(UiNameList, self:uiRoot():GetName())
end

function FriendItem:__refreshQqNick()
  if isShouQPlatform() then
    local curFridData = self.m_data
    if curFridData and curFridData.QQNickName and curFridData.QQNickName ~= "" then
      local BasicInfoName = self:getUiByName(UiNameList.Name)
      local MiniNickname = ReplaceFilterString(self.m_data.name) or ""
      local QQNickName = ReplaceFilterString(curFridData.QQNickName) or ""
      local MiniNicknameWidth = BasicInfoName:GetTextExtentWidth(MiniNickname)
      local QQNickNameWidth = BasicInfoName:GetTextExtentWidth(QQNickName)
      local BasicInfoNameWidth = BasicInfoName:GetWidth()
      if BasicInfoNameWidth < MiniNicknameWidth + QQNickNameWidth then
        local sublen = 15
        if QQNickNameWidth > BasicInfoNameWidth / 2 then
          QQNickName = GetFriendSubNickName(QQNickName, sublen)
        end
      end
      BasicInfoName:SetText(MiniNickname .. "(" .. QQNickName .. ")")
    end
  end
end

class.define("FriendItem", FriendItem, mnw.UiBase)
return FriendItem
