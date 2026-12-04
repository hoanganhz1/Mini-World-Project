local DeveloperDialogView = Class("DeveloperDialogView", ClassList.UIBaseView)

function DeveloperDialogView:Create(param)
  return ClassList.DeveloperDialogView.new(param)
end

function DeveloperDialogView:Init(param)
  self.dialog = self:GetChild("DialogFrame")
  self.authorIcon = self:GetChild("Author", self.dialog)
  self.name = self:GetChild("Name", self.dialog)
  self.uin = self:GetChild("Uin", self.dialog)
  self.btnFollow = self:GetChild("FollowFrameFollowBtn", self.dialog)
  self.btnUnFollow = self:GetChild("FollowFrameUnFollowBtn", self.dialog)
  self.follower = self:GetChild("FollowFrameFollowers", self.dialog)
  self.mapList = self:GetChild("MapList", self.dialog)
  self.startLevel = self:GetChild("StartLevel", self.dialog)
end

function DeveloperDialogView:RefreshView()
  self.authorIcon:SetTexture("ui/roleicons/1000.png")
  self.startLevel:SetTexUV("icon_stardust")
  self.name:Hide()
  self.uin:Hide()
  self.mapList:Hide()
  self.btnFollow:Hide()
  self.btnUnFollow:Hide()
  self.follower:Hide()
end

function DeveloperDialogView:SwitchFollow(isFollow)
  if isFollow then
    self.btnFollow:Hide()
    self.btnUnFollow:Show()
    self.followers = self.followers + 1
  else
    self.btnFollow:Show()
    self.btnUnFollow:Hide()
    self.followers = self.followers - 1
  end
  if self.followers < 0 then
    self.followers = 0
  end
  self.follower:SetText(self.followers .. " followers")
end

function DeveloperDialogView:ShowProfile(profile, uin)
  local roleInfo = profile.RoleInfo
  if not roleInfo then
    return
  end
  local shortUin = getShortUin(uin)
  self.name:SetText(roleInfo.NickName)
  self.name:Show()
  self.uin:SetText(tostring(shortUin))
  self.uin:Show()
  if shortUin ~= GetMyUin() then
    if CanFollowPlayer(uin) then
      self.btnFollow:Show()
      self.btnUnFollow:Hide()
    else
      self.btnFollow:Hide()
      self.btnUnFollow:Show()
    end
    self.follower:Show()
  else
    self.btnFollow:Hide()
    self.btnUnFollow:Hide()
    self.follower:Hide()
  end
  HeadCtrl:SetPlayerHeadByUin(self.authorIcon:GetName(), uin, roleInfo.Model, roleInfo.SkinID, roleInfo.HasAvatar)
  self.followers = profile.relation.friend_beattention
  self.follower:SetText(self.followers .. " followers")
end

function DeveloperDialogView:UpdateStartLevel(levelStartName)
  print("DeveloperDialogView:UpdateStartLevel")
  self.startLevel:SetTexUV(levelStartName)
end

function DeveloperDialogView:InitMapList()
  self.mapList:initData(804, 250, 0, 3)
  self.mapList:Show()
end

function DeveloperDialogView:CreateMapCell(tableView, idx)
  local cell, uiidx = tableView:dequeueCell(0)
  if not cell then
    cell = UIFrameMgr:CreateFrameByTemplate("Button", tableView:GetName() .. "ViewMap" .. uiidx, "DeveloperMapItemTemplate", tableView:GetName())
  else
    cell:Show()
  end
  return cell
end

function DeveloperDialogView:ShowMap(mapData, item)
  local titleTxt = mapData.info.name
  titleTxt = ReplaceFilterString(titleTxt)
  local textView = self:GetChild("BottomFrameName", item)
  local stringLength = textView:GetTextExtentWidth(titleTxt)
  local width = textView:GetWidth()
  local needAppend = false
  while stringLength > width do
    needAppend = true
    titleTxt = string.sub(titleTxt, 1, #titleTxt - 1)
    stringLength = textView:GetTextExtentWidth(titleTxt .. "...")
  end
  if needAppend then
    titleTxt = titleTxt + "..."
  end
  textView:SetText(titleTxt)
  local picTexture
  local actionPic = self:GetChild("ActionPic", item)
  local actionMask = self:GetChild("ActionMaskBtn", item)
  local bottomFrame = self:GetChild("BottomFrame", item)
  actionPic:Hide()
  actionMask:Hide()
  bottomFrame:Show()
  picTexture = self:GetChild("Pic", item)
  picTexture:SetTexture("ui/snap_empty.png")
  picTexture:Show()
  local server_url = mapservice.thumbnailServers[1]
  print("DeveloperDialogView:ShowMap ===>> server_url is ", server_url)
  local info = mapData.info
  local url = ServerUrlReplaceNode(server_url, info.download_node) .. tostring(info.download_node) .. "/" .. info.download_dir .. "/" .. info.download_thumb_md5 .. ".png"
  print("DeveloperDialogView:ShowMap ===>> url is ", url)
  MapRecommendViewRefreshSiftPicture(url, picTexture:GetName())
  self:GetChild("IconSubscript", item):Hide()
  self:GetChild("TextSubscript", item):Hide()
  self:GetChild("Heats", item):Hide()
  self:GetChild("IconHeats", item):Hide()
  local peopleNum = self:GetChild("CurPeople", item)
  local peopleBkg = self:GetChild("PeopleBkg", item)
  local icon = self:GetChild("Icon", item)
  peopleBkg:Hide()
  peopleNum:Hide()
  icon:Hide()
  print("\231\148\159\229\173\152\230\168\161\229\188\143\239\188\154", mapData.type, mapData.Name, mapData and (mapData.type == 2 or mapData.type == 99))
  if mapData and mapData.type ~= 99 then
    peopleBkg:Show()
    peopleNum:Show()
    icon:Show()
    local randomPeople = math.random(6)
    local showStr = ("#c01C010" .. tostring(randomPeople) .. "#n") .. "/6"
    peopleNum:SetText(showStr)
  end
end
