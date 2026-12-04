local MapCommentNewView = Class("MapCommentNewView", ClassList.UIBaseView)

function MapCommentNewView:Create(param)
  return ClassList.MapCommentNewView.new(param)
end

function MapCommentNewView:Init(param)
  self.super:Init(param)
end

function MapCommentNewView:Start()
  self.firstPageList = self.root:getChild("list")
  self.statusTips = self.root:getChild("text")
  self.commentNum = self.root:getChild("firstCommenTitle")
  self.firstPageList:setStopMouseWheelBubble(true)
  self.root:center(false)
  local root = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
  self.root:removeRelation(root, Center_Center_RelationType)
  self.root:removeRelation(root, Middle_Middle_RelationType)
  self:InitCommentStateUI()
end

function MapCommentNewView:InitCommentStateUI()
  self.root:getChild("img"):setURL("ui/mobile/texture2/bigtex/img_noroom.png")
end

function MapCommentNewView:ShowCommentNoDataUI()
end

function MapCommentNewView:ShowCommentCloseUI(status)
  local tipContent = GetS(1001027)
  if status == 4 then
    tipContent = GetS(1001028)
  end
  self.statusTips:setText(tipContent)
  self.root:getController("pageCon"):setSelectedIndex(1)
  self.root:getController("cstate_controller"):setSelectedIndex(2)
  local inputMode = CommentSystemInterface_InputMode.first
  GetInst("CommentSystemInterfaceNew"):ShowOrHideInput(false, inputMode)
end

function MapCommentNewView:ShowCommentOpenUI()
  self.root:getController("pageCon"):setSelectedIndex(0)
  self.root:getController("cstate_controller"):setSelectedIndex(0)
  local inputMode = CommentSystemInterface_InputMode.first
  GetInst("CommentSystemInterfaceNew"):ShowOrHideInput(true, inputMode)
end

function MapCommentNewView:RefreshFirstLevelComment(node, data, author, key, owid)
  local name = node:getChild("playerName")
  local pictures = node:getChild("playerPicture")
  local commentText = node:getChild("commentText")
  local playerPicture = pictures:getChild("img")
  local pictureBorder = pictures:getChild("border")
  local commentGiveLike = node:getChild("commentGiveLike")
  name:setText(data.name)
  commentText:setLinkUnderLineShow(false)
  commentText:setLinkColor({
    r = 10,
    g = 127,
    b = 239
  })
  local preText = ""
  local mesasureText = ""
  if data.tuin and data.tname then
    mesasureText = GetS(20609) .. "@: " .. data.tname
  else
    mesasureText = ""
  end
  local filterText = GetInst("CommentSystemInterfaceNew"):filterString2(data.text)
  local insertText = GetInst("CommentSystemInterfaceNew"):InsertNewLine(mesasureText, filterText, 41)
  if data.tuin and data.tname then
    preText = string.format("%s <html><a href='%d'>@%s</a></html> : ", GetS(20609), data.tuin, data.tname)
  end
  local showText = GetInst("CommentSystemInterfaceNew"):CommentPageGetShowText(insertText)
  commentText:setText(preText .. showText)
  playerPicture:setCustomData(data.uin)
  pictureBorder:setCustomData(data.uin)
  GetInst("CommentSystemInterfaceNew"):SetHeadIcon(playerPicture, pictureBorder, data.uin)
  local timeString = GetInst("lobbyInterface"):GetTimeString2(data.time)
  if type(timeString) ~= "string" then
    timeString = GetS(41177)
  end
  local timeText = node:getChild("commentData")
  timeText:setText(timeString)
  local authorLikeCon = node:getController("authorLikeCon")
  if data.cnice == 2 then
    authorLikeCon:setSelectedIndex(1)
  else
    authorLikeCon:setSelectedIndex(0)
  end
  local strickCon = node:getController("strickCon")
  if data.top == 1 then
    strickCon:setSelectedIndex(1)
  else
    strickCon:setSelectedIndex(0)
  end
  local authorCon = node:getController("authorCon")
  if data.uin == author then
    authorCon:setSelectedIndex(1)
  else
    authorCon:setSelectedIndex(0)
  end
  local label1 = node:getChild("authorLabel")
  local label2 = node:getChild("strickLabel")
  local areaFlag = node:getChild("areaFlag")
  local flag = areaFlag:getChild("flag")
  AreaFlagMgr:RefreshCountryFlag(data.uin, flag, true)
  local label1Width = label1:getChild("text"):getWidth()
  label1:setWidth(label1Width + 13)
  local label2Width = label2:getChild("text"):getWidth()
  label2:setWidth(label2Width + 13)
  local giveLikeNum = commentGiveLike:getChild("giveLikeNum")
  if data.nice and 0 < data.nice then
    giveLikeNum:setText(" ( " .. data.nice .. " )")
  else
    giveLikeNum:setText("")
  end
  giveLikeNum:setCustomData(data.nice or 0)
  local CommService = GetInst("CommentSystemServiceNew")
  local IsLike = CommService:GetIsGiveLikeComment(key, LikeType.Like)
  local giveLike = commentGiveLike:getChild("giveLike")
  if giveLike then
    self:setGiveClick(giveLike, IsLike)
  end
  local IsNotLike = CommService:GetIsGiveLikeComment(key, LikeType.Unlike)
  local notGiveLike = commentGiveLike:getChild("notGiveLike")
  if notGiveLike then
    self:setGiveClick(notGiveLike, IsNotLike)
  end
  local group = commentText:getGroup()
  group:setBoundsChangedFlag(false)
  local high = commentText:getHeight()
  local val = author == data.uin and 1 or 0
  if data.id3 and data.tuin and data.tname then
    standReportEvent(CommentSystemInterfacePageReport.scence, "MINI_MAP_NEW_Comment", "ThirdCommentCard", "view", {cid = owid})
    standReportEvent(CommentSystemInterfacePageReport.scence, "MINI_MAP_NEW_Comment", "ThirdCommentDislike", "view", {cid = owid})
    standReportEvent(CommentSystemInterfacePageReport.scence, "MINI_MAP_NEW_Comment", "ThirdCommentLike", "view", {cid = owid, standby1 = val})
  elseif data.id3 then
    standReportEvent(CommentSystemInterfacePageReport.scence, "MINI_MAP_NEW_Comment", "SecondCommentCard", "view", {cid = owid})
    standReportEvent(CommentSystemInterfacePageReport.scence, "MINI_MAP_NEW_Comment", "SecondCommentDislike", "view", {cid = owid})
    standReportEvent(CommentSystemInterfacePageReport.scence, "MINI_MAP_NEW_Comment", "SecondCommentLike", "view", {cid = owid, standby1 = val})
  else
    standReportEvent(CommentSystemInterfacePageReport.scence, "MINI_MAP_NEW_Comment", "FirstCommentCard", "view", {cid = owid})
    standReportEvent(CommentSystemInterfacePageReport.scence, "MINI_MAP_NEW_Comment", "FirstCommentDislike", "view", {cid = owid})
    standReportEvent(CommentSystemInterfacePageReport.scence, "MINI_MAP_NEW_Comment", "FirstCommentLike", "view", {cid = owid, standby1 = val})
  end
  return high - 26
end

function MapCommentNewView:RefreshSecondLevelComment(node, data, uin, count)
  local height = 0
  height = self:RefreshSingleSecondLevelComment(node:getChild("breviary1"), data[1], uin) + height
  height = self:RefreshSingleSecondLevelComment(node:getChild("breviary2"), data[2], uin) + height
  height = self:RefreshSingleSecondLevelComment(node:getChild("breviary3"), data[3], uin) + height
  local ndata = #data
  local link = node:getChild("secondLevelOpenLink")
  link:setLinkUnderLineShow(false)
  link:setLinkColor({
    r = 10,
    g = 127,
    b = 239
  })
  link:setText(string.format("<html><a href=''>%s </a></html>", GetS(1001012, count)))
  height = height + ndata * 16
  height = height + 24
  height = height + 35
  node:setHeight(height)
  local group = link:getGroup()
  group:setBoundsChangedFlag(false)
end

function MapCommentNewView:RefreshSingleSecondLevelComment(node, data, author)
  if not node then
    return 0
  end
  if not data then
    node:setVisible(false)
    return 0
  end
  node:setVisible(true)
  local name = node:getChild("name")
  local strname = data.name .. ":"
  if data.status and data.status ~= 0 then
    strname = strname .. "  [color=#657476](" .. GetS(16264) .. ")[/color]"
  end
  name:setText(strname)
  name:setCustomData(data.uin)
  local authorCon = node:getController("c1")
  local totalWidth = 0
  if isAbroadEvn() then
    totalWidth = 45
  end
  local group = name:getGroup()
  local labelText = node:getChildByPath("label.text")
  local label = node:getChild("label")
  local labelTextWidth = labelText:getWidth()
  label:setWidth(labelTextWidth + 13)
  if author == data.uin then
    authorCon:setSelectedIndex(1)
    totalWidth = totalWidth + labelTextWidth + 9
  else
    authorCon:setSelectedIndex(0)
  end
  local reply = node:getChild("reply")
  local replyPre = node:getChild("replyPre")
  local replyCon = node:getController("c2")
  if data.tuin and data.tname then
    reply:setText("@" .. data.tname)
    reply:setCustomData(data.tuin)
    replyCon:setSelectedIndex(1)
    totalWidth = totalWidth + reply:getWidth() + replyPre:getWidth() + 9
    if isAbroadEvn() then
      totalWidth = totalWidth + 45
    end
  else
    replyCon:setSelectedIndex(0)
  end
  local preSpace = ""
  if group then
    totalWidth = totalWidth + name:getWidth() + 9
    local spaceNum = math.ceil(totalWidth / 9)
    local t = {}
    for i = 1, spaceNum do
      t[i] = "a"
    end
    preSpace = table.concat(t, "")
  end
  local commentText = node:getChild("comment")
  commentText:setLinkUnderLineShow(false)
  commentText:setLinkColor({
    r = 10,
    g = 127,
    b = 239
  })
  local filterText = GetInst("CommentSystemInterfaceNew"):filterString2(data.text)
  local tailText = GetInst("CommentSystemInterfaceNew"):TailorText(filterText, 1, 80 - #preSpace)
  preSpace = string.format("[color=#EBEBEB]%s[/color]", preSpace)
  local showText = GetInst("CommentSystemInterfaceNew"):CommentPageGetShowText(preSpace .. tailText)
  commentText:setText(showText)
  return commentText:getHeight() + 2
end

function MapCommentNewView:RefreshOutComment(node, data, desc)
  local firstLevel = node:getChild("firstLevelComment")
  local secondLevel = node:getChild("secondLevelComment")
  local secondCon = node:getController("secondCon")
  local translationHeight = 0
  do
    local translateCon = node:getController("translateCon")
    local transComponent = node:getChild("firstLevelCommentTranslation")
    local translationText = transComponent:getChild("translationText")
    local _translation, _transShow = data._translation, data._transShow
    if _translation and _translation ~= "" and _transShow then
      local filterText = GetInst("CommentSystemInterfaceNew"):filterString2(_translation, isAbroadEvn())
      local insertText = GetInst("CommentSystemInterfaceNew"):InsertNewLine("", filterText, 41)
      local showText = GetInst("CommentSystemInterfaceNew"):CommentPageGetShowText(insertText)
      translationText:setText(showText)
      local height = translationText:getHeight()
      transComponent:setHeight(height)
      translateCon:setSelectedIndex(1)
      translationHeight = height + 10
    else
      transComponent:setHeight(0)
      translateCon:setSelectedIndex(0)
      translationHeight = 0
    end
  end
  local realowneruin = desc.realowneruin
  local worldid = desc.fromowid
  if worldid <= 0 then
    worldid = desc.worldid
  end
  local key3 = {
    worldid,
    data.id2
  }
  local key = table.concat(key3, "")
  local height1 = 115 + self:RefreshFirstLevelComment(firstLevel, data, realowneruin, key, worldid)
  firstLevel:setHeight(height1)
  local totalHeight = 0
  if data.headInfo and 0 < #data.headInfo then
    self:RefreshSecondLevelComment(secondLevel, data.headInfo, realowneruin, data.rsp, worldid)
    secondCon:setSelectedIndex(0)
    local height2 = secondLevel:getHeight() + 10
    totalHeight = height1 + height2 + translationHeight
    node:setHeight(totalHeight)
  else
    secondCon:setSelectedIndex(1)
    totalHeight = height1 + translationHeight
    node:setHeight(totalHeight)
  end
  local group = firstLevel:getGroup()
  group:setBoundsChangedFlag(false)
  return totalHeight
end

function MapCommentNewView:RefreshInnerComment(node, data, num, desc)
  local authorComment = node:getChild("authorComment")
  local realowneruin = desc.realowneruin
  local worldid = desc.fromowid
  if worldid <= 0 then
    worldid = desc.worldid
  end
  self:RefreshFirstLevelComment(authorComment, data, realowneruin, nil, worldid)
  self:SetSecondCommentNum(node, num)
  local group = authorComment:getGroup()
  group:setBoundsChangedFlag(false)
  local cgroup = group:getGroup()
  cgroup:setBoundsChangedFlag(false)
  local ggroup = group:getGroup()
  ggroup:setBoundsChangedFlag(false)
end

function MapCommentNewView:RefreshSecondListItem(node, data, desc, b, commentNum)
  local con = node:getController("c1")
  local translationHeight = 0
  do
    local translateCon = node:getController("translateCon")
    local transComponent = node:getChild("firstLevelCommentTranslation")
    local translationText = transComponent:getChild("translationText")
    local _translation, _transShow = data._translation, data._transShow
    if _translation and _translation ~= "" and _transShow then
      local filterText = GetInst("CommentSystemInterfaceNew"):filterString2(_translation, isAbroadEvn())
      local insertText = GetInst("CommentSystemInterfaceNew"):InsertNewLine("", filterText, 41)
      local showText = GetInst("CommentSystemInterfaceNew"):CommentPageGetShowText(insertText)
      translationText:setText(showText)
      local height = translationText:getHeight()
      transComponent:setHeight(height)
      translateCon:setSelectedIndex(1)
      translationHeight = height + 10
    else
      transComponent:setHeight(0)
      translateCon:setSelectedIndex(0)
      translationHeight = 0
    end
  end
  local worldid = desc.fromowid
  if worldid <= 0 then
    worldid = desc.worldid
  end
  local kdata = {
    worldid,
    data.id2 or "",
    data.id3 or ""
  }
  local currkey = table.concat(kdata, "")
  local firstLevel = node:getChild("authorComment")
  local extern = 115 + self:RefreshFirstLevelComment(firstLevel, data, desc.realowneruin, currkey, worldid)
  firstLevel:setHeight(extern)
  if not b then
    local height1 = extern + translationHeight
    node:setHeight(height1)
    con:setSelectedIndex(0)
  else
    local replayHeight = self:SetSecondCommentNum(node, commentNum) + 10
    local height1 = extern + replayHeight + translationHeight
    node:setHeight(height1)
    con:setSelectedIndex(1)
  end
  local group = firstLevel:getGroup()
  group:setBoundsChangedFlag(false)
end

function MapCommentNewView:RefreshView(data)
end

function MapCommentNewView:GetCommentHeigt(isSecond)
  local height = 115
  if not isSecond and GetInst("CommentSystemInterfaceNew"):IsOpenPlayer() then
    height = 150
  end
  return height
end

function MapCommentNewView:RefreshList()
  local num = self.firstPageList:getNumItems()
  self.firstPageList:setNumItems(num)
end

function MapCommentNewView:MoveCommentListTop()
  self.firstPageList:getScrollPane():scrollTop(false)
end

function MapCommentNewView:SetCommentNum(num)
  if num == 0 then
    self.commentNum:setTitle(GetS(32034))
  else
    self.commentNum:setTitle(string.format("%s [size=20]( %d )[/size]", GetS(32034), num))
  end
end

function MapCommentNewView:SetSecondCommentNum(node, num)
  local replayContainer = node:getChild("replayContainer")
  local replayNum = replayContainer:getChild("replayNum")
  replayNum:setText(GetS(1001012, num))
  return replayContainer:getHeight()
end

function MapCommentNewView:giveBtIsClick(node)
  if not node then
    return false
  end
  local styleCon = node:getController("styleCon")
  return styleCon:getSelectedIndex() == 1
end

function MapCommentNewView:setGiveClick(node, b)
  if not node then
    return
  end
  local styleCon = node:getController("styleCon")
  if b then
    styleCon:setSelectedIndex(1)
  else
    styleCon:setSelectedIndex(0)
  end
end

function MapCommentNewView:ScrollToFirstPageList()
  local ctrl = GetInst("MiniUIManager"):GetCtrl("MapCommentMainPageNew")
  if not ctrl then
    return
  end
  local comment = ctrl.view.list:getChildAt(1)
  ctrl.view.list:getScrollPane():scrollToView(comment)
end

function MapCommentNewView:SetAligType(nType)
  if nType == 1 then
    self.commentNum:getController("cIntervalBg"):setSelectedIndex(1)
  end
end
