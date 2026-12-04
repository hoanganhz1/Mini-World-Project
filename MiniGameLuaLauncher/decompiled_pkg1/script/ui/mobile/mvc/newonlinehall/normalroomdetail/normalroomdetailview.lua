local NormalRoomDetailView = Class("NormalRoomDetailView", ClassList.UIBaseView)

function NormalRoomDetailView:Create(param)
  return ClassList.NormalRoomDetailView.new(param)
end

function NormalRoomDetailView:Init()
  self.widget = {}
  self.widget.uin = self:GetDeepChild(self.root, "Introduce", "Uin")
  self.widget.icon = self:GetDeepChild(self.root, "Introduce", "Icon")
  self.widget.roleName = self:GetDeepChild(self.root, "Introduce", "RoleName")
  self.widget.roleIcon = self:GetDeepChild(self.root, "Introduce", "Icon")
  self.widget.roleIconFrame = self:GetDeepChild(self.root, "Introduce", "IconFrame")
  self.widget.tagIcon = self:GetDeepChild(self.root, "Introduce", "TagIcon")
  self.widget.tag = self:GetDeepChild(self.root, "Introduce", "Tag")
  self.widget.desc = self:GetDeepChild(self.root, "Introduce", "Desc")
  self.widget.pic = self:GetDeepChild(self.root, "Introduce", "Pic")
  self.widget.uiVipIcon1 = self:GetDeepChild(self.root, "Introduce", "VipIcon1")
  self.widget.uiVipIcon2 = self:GetDeepChild(self.root, "Introduce", "VipIcon2")
  self.widget.quanxian = self:GetDeepChild(self.root, "Introduce", "quanxian")
  self.widget.reportBtn = self:GetDeepChild(self.root, "Introduce", "ReportBtn")
  self.widget.CollocIcon = self:GetDeepChild(self.root, "Introduce", "CollocBtn", "Icon")
  self.widget.startGameBtn = self:GetDeepChild(self.root, "Introduce", "StartGameBtn")
end

function NormalRoomDetailView:Reset()
end

function NormalRoomDetailView:GetDeepChild(parent, ...)
  if not parent then
    return nil
  end
  local arg = {
    ...
  }
  arg = table.concat(arg)
  return self:GetChild(arg, parent)
end

function NormalRoomDetailView:UpdateView(roomDesc)
  self.widget.uin:SetText(getShortUin(roomDesc.owneruin))
  self.widget.roleName:SetText(roomDesc.ownername)
  Update_RoomTagInfo(roomDesc.gamelabel, roomDesc.gametype, self.widget.tagIcon, self.widget.tag)
  HeadCtrl:SetPlayerHeadByUin(self.widget.roleIcon:GetName(), roomDesc.owneruin, roomDesc.ownericon, nil, roomDesc.hasAvatar)
  HeadFrameCtrl:SetPlayerheadFrameName(self.widget.roleIconFrame:GetName(), roomDesc.ownericonframe)
  local filteredDesc = DefMgr:filterString(roomDesc.desc)
  self.widget.desc:SetText(filteredDesc, 224, 220, 202)
  self.widget.pic:SetTexture(mapservice.thumbnailDefaultTexture)
  if roomDesc.thumbnail_url ~= "" and roomDesc.thumbnail_md5 ~= "" then
    local url_list = {
      roomDesc.thumbnail_url
    }
    local cache_file_path = AllRoomManager.RoomThumbnailDir .. roomDesc.thumbnail_md5 .. roomDesc.thumbnail_ext
    DownloadThumbnail(url_list, cache_file_path, self.widget.pic:GetName(), roomDesc.thumbnail_md5)
  end
  local t_extra = JSON:decode(roomDesc.extraData)
  self.widget.quanxian:Show()
  getglobal("RoomFrameInfoIntroducequanxiantitle"):Show()
  if t_extra and t_extra.limit ~= nil then
    self.widget.quanxian:Show()
    getglobal("RoomFrameInfoIntroducequanxian"):Show()
    if t_extra.limit == 6 then
      self.widget.quanxian:SetText(GetS(413))
    elseif t_extra.limit == 7 then
      self.widget.quanxian:SetText(GetS(414))
    else
      self.widget.quanxian:SetText(GetS(413))
    end
  end
  local vipinfo
  if t_extra and t_extra.vipType ~= nil then
    vipinfo = {
      vipType = t_extra.vipType,
      vipLevel = t_extra.vipLevel,
      vipExp = t_extra.vipExp
    }
  end
  local vipDispInfo = UpdateVipIcons(vipinfo, self.widget.uiVipIcon1, self.widget.uiVipIcon2)
  getglobal("RoomFrameInfoIntroduceRoleName"):SetPoint("left", "RoomFrameInfoIntroduceNameTitle", "left", 78 + vipDispInfo.nextUiOffsetX, 0)
  self:UpdateCollocBtnState(roomDesc)
  if roomDesc.isServer then
    self.widget.reportBtn:Hide()
  else
    self.widget.reportBtn:Show()
    local cid = 0
    if roomDesc then
      if roomDesc.fromowid and 0 < roomDesc.fromowid then
        cid = tostring(roomDesc.fromowid)
      elseif roomDesc.owid and 0 < roomDesc.owid then
        cid = tostring(roomDesc.owid)
      elseif roomDesc.wid and 0 < roomDesc.wid then
        cid = tostring(roomDesc.wid)
      elseif roomDesc.map_type then
        cid = roomDesc.map_type
      end
    end
    self:ReportEvent("MapReport", "view")
  end
  if g_roomFrameNormalRoomState then
    if 6 > NormalRoomFilterRuleFunc(roomDesc) then
      self.widget.startGameBtn:SetGray(true)
    else
      self.widget.startGameBtn:SetGray(false)
    end
  end
end

function NormalRoomDetailView:UpdateCollocBtnState(roomDesc)
  local AccountData = AccountManager:getAccountData()
  if AccountData ~= nil and roomDesc then
    if AccountData:isCollectUin(roomDesc.owneruin) then
      self.widget.CollocIcon:SetTexUV("icon_like_h")
    else
      self.widget.CollocIcon:SetTexUV("icon_like_n")
    end
  end
end

function NormalRoomDetailView:ReportEvent(oID, event)
  if self.define.ReportFunc then
    self.define.ReportFunc(oID, event)
  end
end
