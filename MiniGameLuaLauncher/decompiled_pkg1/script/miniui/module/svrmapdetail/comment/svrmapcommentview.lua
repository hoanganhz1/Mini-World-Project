local SvrMapCommentView = Class("SvrMapCommentView", ClassList.UIBaseView)

function SvrMapCommentView:Create(param)
  return ClassList.SvrMapCommentView.new(param)
end

function SvrMapCommentView:Init(param)
  self.super:Init(param)
end

function SvrMapCommentView:Start()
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

function SvrMapCommentView:InitCommentStateUI()
  self.root:getChild("img"):setURL("ui/mobile/texture2/bigtex/img_noroom.png")
end

function SvrMapCommentView:ShowCommentNoDataUI()
end

function SvrMapCommentView:ShowCommentCloseUI(status)
  local tipContent = GetS(1001027)
  if status == 4 then
    tipContent = GetS(1001028)
  end
  self.statusTips:setText(tipContent)
  self.root:getController("pageCon"):setSelectedIndex(1)
  self.root:getController("cstate_controller"):setSelectedIndex(2)
  local inputMode = SvrCommentSystemInterface_InputMode.first
  GetInst("SvrCommentSystemInterface"):ShowOrHideInput(false, inputMode)
end

function SvrMapCommentView:ShowCommentOpenUI()
  self.root:getController("pageCon"):setSelectedIndex(0)
  self.root:getController("cstate_controller"):setSelectedIndex(0)
  local inputMode = SvrCommentSystemInterface_InputMode.first
  GetInst("SvrCommentSystemInterface"):ShowOrHideInput(true, inputMode)
end

function SvrMapCommentView:RefreshFirstLevelComment(node, data, author, key, owid, isSecond)
  local name = node:getChild("playerName")
  local pictures = node:getChild("playerPicture")
  local commentText = node:getChild("commentText")
  local playerPicture = pictures:getChild("img")
  local pictureBorder = pictures:getChild("border")
  local commentGiveLike = node:getChild("commentGiveLike")
  local ellips = node:getChild("ellips")
  ellips:setVisible(AccountManager:getUin() == g_SvrMapHelper:GetHostUin())
  ellips:setEnabled(AccountManager:getUin() == g_SvrMapHelper:GetHostUin())
  local strname = data.name
  if data.status and data.status ~= 0 then
    strname = strname .. "  (" .. GetS(16264) .. ")"
  end
  G_VipNamePreFixEntrency(name, data.uin, strname, {
    r = 103,
    g = 106,
    b = 106
  })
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
  local filterText = GetInst("SvrCommentSystemInterface"):filterString2(data.text)
  insertText = filterText
  if data.tuin and data.tname then
    preText = string.format("%s <html><a href='%d'>@%s</a></html> : ", GetS(20609), data.tuin, data.tname)
  end
  local showText = GetInst("SvrCommentSystemInterface"):CommentPageGetShowText(insertText)
  commentText:setText(preText .. showText)
  playerPicture:setCustomData(data.uin)
  pictureBorder:setCustomData(data.uin)
  GetInst("SvrCommentSystemInterface"):SetHeadIcon(playerPicture, pictureBorder, data.uin)
  local timeString = GetInst("lobbyInterface"):GetTimeString2(data.time)
  local timeText = node:getChild("commentData")
  local newtimeText = node:getChild("newDate")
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
  local ABtestCtrl = node:getController("ABtestCtrl")
  local likeStype = node:getController("likeStype")
  local isShowldDate = false
  if not isSecond and GetInst("SvrCommentSystemInterface"):IsOpenPlayer() then
    ABtestCtrl:setSelectedIndex(1)
    newtimeText:setText(timeString)
    local playtime = node:getChild("Playtime")
    if data.play_time then
      local playerplaytime = 0
      if 0 <= data.play_time then
        playerplaytime = math.floor(data.play_time / 60 + 0.5)
      end
      playtime:setText(GetS(1001036, playerplaytime))
      if data.uin ~= author and GetInst("SvrCommentSystemInterface"):GetFilterTime() < data.time then
        playtime:setVisible(true)
      else
        playtime:setVisible(false)
      end
    else
      playtime:setVisible(false)
    end
    if data.ld_state and data.uin ~= author and (data.ld_state == 1 or data.ld_state == 2) and GetInst("SvrCommentSystemInterface"):GetFilterTime() < data.time then
      likeStype:setSelectedIndex(data.ld_state)
      isShowldDate = true
    else
    end
  else
    ABtestCtrl:setSelectedIndex(0)
  end
  local label1 = node:getChild("authorLabel")
  local label2 = node:getChild("strickLabel")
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
  local CommService = GetInst("SvrCommentSystemService")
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
  if isShowldDate then
    high = high + 35
  end
  return high - 26
end

function SvrMapCommentView:RefreshSecondLevelComment(node, data, uin, count)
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

function SvrMapCommentView:RefreshSingleSecondLevelComment(node, data, author)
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
  local commentText = node:getChild("comment")
  commentText:setLinkUnderLineShow(false)
  commentText:setLinkColor({
    r = 10,
    g = 127,
    b = 239
  })
  local filterText = GetInst("SvrCommentSystemInterface"):filterString2(data.text)
  local tailText = GetInst("SvrCommentSystemInterface"):TailorText(filterText, 1, 80 - #preSpace)
  local showText = GetInst("SvrCommentSystemInterface"):CommentPageGetShowText(preSpace .. tailText)
  commentText:setText(showText)
  return commentText:getHeight() + 2
end

function SvrMapCommentView:RefreshOutComment(node, data, desc)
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
      local filterText = GetInst("SvrCommentSystemInterface"):filterString2(_translation, isAbroadEvn())
      local insertText = GetInst("SvrCommentSystemInterface"):InsertNewLine("", filterText, 41)
      local showText = GetInst("SvrCommentSystemInterface"):CommentPageGetShowText(insertText)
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
  local key3 = {
    g_SvrMapHelper:GetSvrID() .. "",
    data.id2
  }
  local key = table.concat(key3, "")
  local externHigh = self:RefreshFirstLevelComment(firstLevel, data, realowneruin, key, g_SvrMapHelper:GetSvrID())
  local height1 = self:GetCommentHeigt() + externHigh
  local totalHeight = 0
  firstLevel:setHeight(height1)
  if data.headInfo and 0 < #data.headInfo then
    self:RefreshSecondLevelComment(secondLevel, data.headInfo, realowneruin, data.rsp)
    secondCon:setSelectedIndex(0)
    local height2 = secondLevel:getHeight()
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

function SvrMapCommentView:RefreshInnerComment(node, data, num, desc)
  local authorComment = node:getChild("authorComment")
  local realowneruin = desc.realowneruin
  local worldid = desc.fromowid
  if worldid <= 0 then
    worldid = desc.worldid
  end
  self:RefreshFirstLevelComment(authorComment, data, realowneruin, nil, worldid, true)
  self:SetSecondCommentNum(node, num)
  local group = authorComment:getGroup()
  group:setBoundsChangedFlag(false)
  local cgroup = group:getGroup()
  cgroup:setBoundsChangedFlag(false)
  local ggroup = group:getGroup()
  ggroup:setBoundsChangedFlag(false)
end

function SvrMapCommentView:RefreshSecondListItem(node, data, desc, b, commentNum)
  local con = node:getController("c1")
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
  if not b then
    con:setSelectedIndex(0)
    local firstLevel = node:getChild("authorComment")
    local extern = self:RefreshFirstLevelComment(firstLevel, data, desc.realowneruin, currkey, worldid, true)
    local height1 = self:GetCommentHeigt(true) + extern
    node:setHeight(height1)
  else
    con:setSelectedIndex(1)
    self:SetSecondCommentNum(node, commentNum)
    local firstLevel = node:getChild("authorComment")
    local extern = self:RefreshFirstLevelComment(firstLevel, data, desc.realowneruin, currkey, worldid, true)
    local height1 = self:GetCommentHeigt(true) + extern + 30 + 37
    node:setHeight(height1)
    firstLevel:setHeight(self:GetCommentHeigt(true) + extern)
    local group = firstLevel:getGroup()
    group:setBoundsChangedFlag(false)
  end
end

function SvrMapCommentView:RefreshView(data)
end

function SvrMapCommentView:GetCommentHeigt(isSecond)
  local height = 115
  if not isSecond and GetInst("SvrCommentSystemInterface"):IsOpenPlayer() then
    height = 150
  end
  return height
end

function SvrMapCommentView:RefreshList()
  local num = self.firstPageList:getNumItems()
  self.firstPageList:setNumItems(num)
end

function SvrMapCommentView:MoveCommentListTop()
  if tolua.isnull(self.firstPageList) then
    return
  end
  self.firstPageList:getScrollPane():scrollTop(false)
end

function SvrMapCommentView:SetCommentNum(num)
  if num == 0 then
    self.commentNum:setTitle(GetS(32034))
    self.commentNum:getChild("titleEx"):setText("")
  else
    self.commentNum:setTitle(GetS(32034) .. " ")
    self.commentNum:getChild("titleEx"):setText(string.format("( %d )", num))
  end
end

function SvrMapCommentView:SetSecondCommentNum(node, num)
  local replayNum = node:getChild("replayNum")
  replayNum:setText(GetS(1001012, num))
end

function SvrMapCommentView:giveBtIsClick(node)
  if not node then
    return false
  end
  local styleCon = node:getController("styleCon")
  return styleCon:getSelectedIndex() == 1
end

function SvrMapCommentView:setGiveClick(node, b)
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

function SvrMapCommentView:ScrollToFirstPageList()
  local ctrl = GetInst("MiniUIManager"):GetCtrl("MapCommentMainPageNew")
  if not ctrl then
    return
  end
  local comment = ctrl.view.list:getChildAt(1)
  ctrl.view.list:getScrollPane():scrollToView(comment)
end

function SvrMapCommentView:SetAligType(nType)
  if nType == 1 then
    self.commentNum:getController("cIntervalBg"):setSelectedIndex(1)
  end
end
