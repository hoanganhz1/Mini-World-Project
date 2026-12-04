local SvrMapCommentCtrl = Class("SvrMapCommentCtrl", ClassList.UIBaseCtrl)

function SvrMapCommentCtrl:Create(param)
  return ClassList.SvrMapCommentCtrl.new(param)
end

function SvrMapCommentCtrl:Init(param)
  self.super:Init(param)
  self.define.mountPage = {ArchiveEx = 1, Independent = 2}
  self.mountPageCallback = {
    [1] = self.MountToArchive,
    [2] = self.MountToIndependent
  }
  self.unBindCallback = {
    [1] = self.UnBindArchive,
    [2] = self.UnBindIndependent
  }
  self.define.maxPage = 2
  self.curPage = -1
  self.curClick = -1
  self.curSecondClick = -1
  self.curOrder = ""
  self.isSecond = false
  self.curEllips = -1
  self.limiting = {node = -1, time = -1}
  self.eventListen = {}
  self.define.pullMode = {Normal = 1, Location = 2}
  self.firstMode = 1
  self.secondMode = 1
  self.clickSecondTop = false
end

function SvrMapCommentCtrl:Start()
  GetInst("SvrCommentSystemService"):InitLikeCache()
  self.super:Start()
  self.view:Start()
  GetInst("MiniUIComponents"):setCallback(self.view.firstPageList, "GList.itemRenderer", function(comp, idx, obj)
    if self.CommentListRender then
      self:CommentListRender(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.firstPageList, UIEventType_PullDownRelease, function(obj, context)
    self:PullDownFirstCommentData()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.firstPageList, UIEventType_PullUpRelease, function(obj, context)
    self:PullUpFirstCommentData()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.firstPageList, UIEventType_MouseWheel, function(obj, context)
    self.pulling = true
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.firstPageList, UIEventType_Scroll, function(obj, context)
    if not self.pulling then
      return
    end
    local scroll = obj:getScrollPane()
    local height = scroll:getContentSize().height - scroll:getViewSize().height
    if height < 0 then
      return
    end
    local space = height - scroll:getPosY()
    if space < scroll:getViewSize().height then
      self:PullUpFirstCommentData()
      self.pulling = false
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.firstPageList, UIEventType_TouchBegin, function(obj, context)
    if self.curPage == self.define.mountPage.ArchiveEx then
      local parent = obj:getParent():getParent()
      if parent then
        local plane = parent:getScrollPane()
        if plane and plane:getScrollingPosY() < 450 then
          context:uncaptureTouch()
        end
      end
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.firstPageList, UIEventType_TouchMove, function(obj, context)
    if self.curPage == self.define.mountPage.ArchiveEx then
      local parent = obj:getParent():getParent()
      if parent then
        local plane = parent:getScrollPane()
        if plane and plane:getScrollingPosY() >= 450 then
          local firstPlane = obj:getScrollPane()
          if firstPlane:getScrollingPosY() <= 0 and self:FirstCommentIsTop() then
            local inputEvent = context:getInput()
            local touch = inputEvent:getTouch()
            local delta = touch:getDelta()
            if 0 > delta.y then
              context:uncaptureTouch()
              firstPlane:cancelDragging()
            end
          end
        end
      end
    end
  end)
  local notHaveTips = self.view.root:getChild("notHaveTips")
  self.listCon = self.view.root:getController("listCon")
  GetInst("MiniUIEventDispatcher"):addEventListener(notHaveTips, UIEventType_Click, function(obj, context)
    self:NotHaveEditClick()
  end)
  self.view.firstPageList:setVirtual()
  self.view.firstPageList:setNumItems(0)
  local sortBt = self.view.root:getChildByPath("firstCommenTitle.sort")
  GetInst("MiniUIEventDispatcher"):addEventListener(sortBt, UIEventType_Click, function(obj, context)
    self:SortBtClick(obj)
  end)
  local writeBt = self.view.root:getChildByPath("firstCommenTitle.write")
  GetInst("MiniUIEventDispatcher"):addEventListener(writeBt, UIEventType_Click, function(obj, context)
    self:WriteBtClick(obj)
  end)
  self.packageName = MiniUIGetPackageNameByPath("miniui/miniworld/svrMapDetail")
  do
    local scence = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
    local width = scence:getWidth()
    local height = scence:getHeight()
    self.maskFunction = tolua.cast(UIPackage:createObject(self.packageName, "maskFunction"), "miniui.GComponent")
    scence:addChild(self.maskFunction)
    self.maskFunction:setName("maskFunction")
    self.maskFunction:setWidth(width)
    self.maskFunction:setHeight(height)
    self.maskFunction:addRelation(scence, Size_RelationType)
    self.maskFunction:center(true)
    self.maskFunction:SetFrameStrata(FS_HIGH)
    self.maskFunction:SetFrameLevel(2100)
    self.maskFunction:setVisible(false)
    self.comment_function = self.maskFunction:getChild("comment_function")
    local btn_translate = self.comment_function:getChild("btn_translate")
    GetInst("MiniUIEventDispatcher"):addEventListener(self.maskFunction, UIEventType_Click, function(obj, context)
      self.maskFunction:setVisible(false)
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(btn_translate, UIEventType_Click, function(obj, context)
      self.maskFunction:setVisible(false)
      self:onTranslateBtnClick(obj)
    end)
  end
  self.mask = tolua.cast(UIPackage:createObject(self.packageName, "maskContent"), "miniui.GComponent")
  self.mask:setName("maskContent")
  local scence = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
  local width = scence:getWidth()
  local height = scence:getHeight()
  self.mask:setWidth(width)
  self.mask:setHeight(width)
  scence:addChild(self.mask)
  self.mask:addRelation(scence, Size_RelationType)
  self.mask:center(true)
  self.mask:SetFrameStrata(FS_HIGH)
  self.mask:SetFrameLevel(2100)
  self.mask:setVisible(false)
  self.subTips = self.mask:getChild("tips")
  self.subTipsCon = self.subTips:getController("textCon")
  self.arrowController = self.subTips:getController("arrowCtroller")
  self.tipsStyleCon = self.subTips:getController("style")
  self.listCon:setSelectedIndex(1)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.mask, UIEventType_Click, function(obj, context)
    self.mask:setVisible(false)
    self.curEllips = -1
    context:stopPropagation()
  end)
  local stickBt = self.subTips:getChild("stickBt")
  local deleteBt = self.subTips:getChild("deleteBt")
  local informBt = self.subTips:getChild("informBt")
  GetInst("MiniUIEventDispatcher"):addEventListener(stickBt, UIEventType_Click, function(obj, context)
    self.mask:setVisible(false)
    self:StickOperation()
    self.clickSecondTop = false
    context:stopPropagation()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(deleteBt, UIEventType_Click, function(obj, context)
    self.mask:setVisible(false)
    self:DeleteClick()
    self.clickSecondTop = false
    context:stopPropagation()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(informBt, UIEventType_Click, function(obj, context)
    self.mask:setVisible(false)
    self:InformClick(obj)
    self.clickSecondTop = false
  end)
  self.secondPage = tolua.cast(UIPackage:createObject(self.packageName, "secondLevelPage"), "miniui.GComponent")
  self.secondPage:setName("secondLevelPage")
  self.view.root:addChild(self.secondPage)
  self.secondPage:setVisible(false)
  local secondList = self.secondPage:getChild("replyList")
  GetInst("MiniUIComponents"):setCallback(secondList, "GList.itemRenderer", function(comp, idx, obj)
    if self.CommentSecondListRender then
      self:CommentSecondListRender(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(secondList, UIEventType_PullDownRelease, function(obj, context)
    self:PullDownSecondCommentData()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(secondList, UIEventType_PullUpRelease, function(obj, context)
    self:PullUpSecondCommentData()
  end)
  secondList:setVirtual()
  secondList:setNumItems(0)
  local returnTitle = self.secondPage:getChild("returnTitle")
  GetInst("MiniUIEventDispatcher"):addEventListener(returnTitle, UIEventType_Click, function(obj, context)
    self:ReturnTitleClick()
  end)
  self.initlikeStateCall = SandboxLua.eventDispatcher:SubscribeEvent(nil, "INIT_LIKESTATE", function(context)
    local paramData = context:GetParamData()
    if paramData and paramData.like ~= nil and paramData.dislike ~= nil and self.sendComment then
      self.sendComment = false
      local desc = self.model:GetArchiveMapDesc()
      local params = {
        text = self.sendCommentText,
        name = AccountManager:getNickName(),
        nice = 0,
        map = desc.worldname
      }
      if paramData.like then
        params.ld_state = 1
      elseif paramData.dislike then
        params.ld_state = 2
      else
        params.ld_state = 0
      end
      params.at = self:GetInformUinStr()
      params.time = nil
      params.cuin = desc.realowneruin
      params.id1 = g_SvrMapHelper:GetSvrID()
      if self.sendCommentIsPushConnoisseur then
        local pushUp = getExpert().stat == 2 and 3 or 1
        params.pushUp = pushUp
        local pushStat = getExpert().stat
        params.pushStat = pushStat
        local country = get_game_country() or "nil"
        local ver = GetClientInfo():GetClientVersionStr()
        params.country = country
        params.ver = ver
      end
      params.server = "test"
      self:ReqWriteComment(self.sendCommentText, params, self.sendCommentCallBack)
    end
    self.sendComment = false
    self.sendCommentText = nil
    self.sendCommentCallBack = nil
    self.sendCommentIsPushConnoisseur = nil
  end)
end

function SvrMapCommentCtrl:Refresh()
  self.super:Refresh()
  local page = self.model:GetInputPage()
  self:ChangeMount(page)
  self.model:ClearData()
  self:OnlySwitchToFirstPage()
  local svrID = g_SvrMapHelper:GetSvrID()
  local cStatus = GetInst("SvrCommentSystemService"):GetCommentStatus(svrID, true)
  if cStatus == 0 then
    GetInst("SvrCommentSystemService"):ReqCommentInfo(svrID, function(cstatus)
      local ctrl = GetInst("MiniUIManager"):GetCtrl("SvrMapComment")
      if not ctrl then
        return
      end
      ctrl:ShowStateUI(cstatus)
      ctrl:ReqCommentInfoCb(cstatus)
    end)
  else
    self:ShowStateUI(cStatus)
    self:ReqCommentInfoCb(cStatus)
  end
  if GetInst("SvrCommentSystemInterface"):IsArchiveInFrameShown() then
    local framLevel = GetInst("SvrCommentSystemInterface"):GetArchiveInfoFrameLevel()
    GetInst("SvrCommentSystemInterface"):SetArchiveCommentLevel(framLevel)
  else
    GetInst("SvrCommentSystemInterface"):SetArchiveCommentLevel(2011)
  end
  self:RefreshAligType()
end

function SvrMapCommentCtrl:ReqCommentInfoCb(cstatus)
  if cstatus ~= 1 and cstatus ~= 3 then
    return
  end
  local param = self.model:GetCommentParam()
  local sortBt = self.view.root:getChildByPath("firstCommenTitle.sort")
  if param and param.id2 and param.id2 ~= "" then
    if param.id3 == "" then
      self.firstMode = self.define.pullMode.Location
      self.secondMode = self.define.pullMode.Normal
      sortBt:setSelected(true)
      self.curOrder = CommentSystemInterface_Order.time
      self.view:ScrollToFirstPageList()
      self:LocationPullFirstData(param.id2)
    else
      self.firstMode = self.define.pullMode.Normal
      self.secondMode = self.define.pullMode.Location
      self:ShowSecondPage()
      self:LocationPullSecondData(param.id2, param.id3)
    end
  else
    sortBt:setSelected(false)
    self.firstMode = self.define.pullMode.Normal
    self.secondMode = self.define.pullMode.Normal
    self:ShowFirstPage()
    self:ChangeOrder(CommentSystemInterface_Order.hot)
    if param and param.scrollTop and self.curPage == self.define.mountPage.ArchiveEx then
      self.view:ScrollToFirstPageList()
    else
    end
  end
end

function SvrMapCommentCtrl:Reset()
  self.super:Reset()
  self.model:ClearData()
  self.model:ClearSecondData()
  self:CommentListNumChange()
  self:SecondCommentNumChange()
  GetInst("SvrCommentSystemService"):ClearData()
  self.firstMode = self.define.pullMode.Normal
  self.secondMode = self.define.pullMode.Normal
  local sortBt = self.view.root:getChildByPath("firstCommenTitle.sort")
  sortBt:setSelected(false)
  self.curOrder = CommentSystemInterface_Order.hot
  if self.mask and not tolua.isnull(self.mask) then
    self.mask:removeFromParent()
    self.mask = nil
  end
  if self.maskFunction and not tolua.isnull(self.maskFunction) then
    self.maskFunction:removeFromParent()
    self.maskFunction = nil
  end
  if self.initlikeStateCall then
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, "INIT_LIKESTATE", self.initlikeStateCall)
  end
end

function SvrMapCommentCtrl:FGUIHandleEvent(eventName)
end

function SvrMapCommentCtrl:CurListNumChange()
  if self.isSecond then
    self:SecondCommentNumChange()
  else
    self:CommentListNumChange()
  end
end

function SvrMapCommentCtrl:RefreshData(refreshCallback)
  local function callback()
    if refreshCallback then
      refreshCallback()
    else
      self:CommentListNumChange()
      self.view:MoveCommentListTop()
    end
  end
  
  self.model:RefreshData(self.curOrder, 0, callback)
end

function SvrMapCommentCtrl:SendRefreshData(data, isSecond, index)
  self.model:SendAddData(data, isSecond, index)
  self:CommentListNumChange()
  self.view:MoveCommentListTop()
end

function SvrMapCommentCtrl:PullFirstCommentData()
  local num = self.model:GetCommentNum()
  if num >= self.model:GetCommentTotal() then
    return
  end
  
  local function callback()
    self:CommentListNumChange()
  end
  
  self.model:RefreshData(self.curOrder, num + 1, callback)
end

function SvrMapCommentCtrl:PullDownFirstCommentData()
  if self.firstMode == self.define.pullMode.Normal then
  else
    self:LocationPullDownFirstData()
  end
end

function SvrMapCommentCtrl:PullUpFirstCommentData()
  if self.firstMode == self.define.pullMode.Normal then
    self:PullFirstCommentData()
  else
    self:LocationPullUpFirstData()
  end
end

function SvrMapCommentCtrl:LocationPullDownFirstData()
  local data = self.model:GetFirstFirstData()
  if data then
    self:LocationRefreshData("up", data.id2)
  end
end

function SvrMapCommentCtrl:LocationPullUpFirstData()
  local data = self.model:GetLastFirstData()
  if data then
    self:LocationRefreshData("down", data.id2)
  end
end

function SvrMapCommentCtrl:LocationPullFirstData(id2)
  self:LocationRefreshData(nil, id2)
end

function SvrMapCommentCtrl:LocationRefreshData(dir, id2)
  local desc = self.model:GetArchiveMapDesc()
  if not desc then
    return
  end
  local param = {}
  param.dir = dir
  param.id2 = id2
  param.id1 = g_SvrMapHelper:GetSvrID()
  local id2Num = tonumber(id2)
  
  local function callBack(num, dir, ret)
    if ret == 8 or ret == 5 then
      if not dir then
        self.firstMode = self.define.pullMode.Normal
        self:RefreshData()
        ShowGameTipsWithoutFilter(GetS(1001020), 3)
      end
      return
    end
    if not dir then
      self:CommentListNumChange()
      local num = self.model:GetCommentNum()
      local data
      local jumpPos = 0
      for i = 1, num do
        data = self.model:GetCommentData(i)
        if data.id2 == id2Num then
          jumpPos = i - 1
          break
        end
      end
      self.view.firstPageList:scrollToView(jumpPos)
    elseif dir == "up" then
      self:CommentListNumChange()
      local list = self.view.firstPageList
      list:scrollToView(num)
    elseif dir == "down" then
      self:CommentListNumChange()
    end
  end
  
  self.model:LocationRefreshFirstData(param, callBack)
end

function SvrMapCommentCtrl:CommentListNumChange()
  if tolua.isnull(self.view.firstPageList) then
    return
  end
  local num = self.model:GetCommentNum()
  self.view.firstPageList:setNumItems(num)
  self.view:SetCommentNum(self.model:GetCommentTotal())
  if num == 0 then
    self.listCon:setSelectedIndex(1)
  else
    self.listCon:setSelectedIndex(0)
  end
end

function SvrMapCommentCtrl:ChangeMount(page)
  if page < 0 or page > self.define.maxPage then
    return
  end
  if page ~= self.curPage then
    if 0 < self.curPage and self.curPage <= self.define.maxPage then
      self.unBindCallback[self.curPage](self)
    end
    self.curPage = page
  else
    return
  end
  self.mountPageCallback[page](self)
  self.curPage = page
end

function SvrMapCommentCtrl:MountToArchive()
  local ctrl = GetInst("MiniUIManager"):GetCtrl("MapCommentMainPageNew")
  if not ctrl then
    return
  end
  local root = ctrl.view.list
  local mainRoot = ctrl.view.root
  local commentRoot = self.view.root
  local listPosition = root:getPosition()
  if root:getChildIndex(commentRoot) < 0 then
    root:addChild(commentRoot)
    commentRoot:setPosition(0, 460)
    local height = root:getHeight()
    local commentRoot = self.view.firstPageList
    commentRoot:setHeight(513)
    mainRoot:addChild(self.secondPage)
    self.secondPage:setPosition(listPosition.x, listPosition.y)
    self.secondPage:setHeight(height - 44)
    commentRoot:addRelation(root, Top_Top_RelationType)
    commentRoot:addRelation(root, Center_Center_RelationType)
    self.secondPage:relations():clearAll()
    self.secondPage:addRelation(root, Height_RelationType)
    self:ShowFirstPage()
  end
end

function SvrMapCommentCtrl:MountToIndependent()
  local ctrl = GetInst("MiniUIManager"):GetCtrl("IndependentPageNew")
  if not ctrl then
    return
  end
  local commentList = self.view.firstPageList
  local mainRoot = ctrl.view.list
  local commentRoot = self.view.root
  local height = mainRoot:getHeight()
  if mainRoot:getChildIndex(commentRoot) < 0 then
    mainRoot:addChildAt(commentRoot, 0)
    local commentList = self.view.firstPageList
    commentList:setHeight(height)
    commentRoot:setPosition(0, 0)
    commentRoot:addRelation(mainRoot, Center_Center_RelationType)
    commentRoot:addRelation(mainRoot, Size_RelationType)
    mainRoot:addChildAt(self.secondPage, 0)
    self.secondPage:setHeight(height)
    self.secondPage:setPosition(0, 0)
    self.secondPage:addRelation(mainRoot, Center_Center_RelationType)
    self.secondPage:addRelation(mainRoot, Size_RelationType)
    self:ShowFirstPage()
  end
end

function SvrMapCommentCtrl:UnBindArchive()
  local ctrl = GetInst("MiniUIManager"):GetCtrl("MapCommentMainPageNew")
  if not ctrl then
    return
  end
  local root = ctrl.view.list
  local mainRoot = ctrl.view.root
  local commentRoot = self.view.root
  commentRoot:removeRelation(root, Center_Center_RelationType)
  commentRoot:removeRelation(root, Top_Top_RelationType)
  self.secondPage:removeRelation(mainRoot, Middle_Middle_RelationType)
  self.secondPage:removeRelation(mainRoot, Left_Left_RelationType)
end

function SvrMapCommentCtrl:UnBindIndependent()
  local ctrl = GetInst("MiniUIManager"):GetCtrl("IndependentPageNew")
  if not ctrl then
    return
  end
  local commentList = self.view.firstPageList
  local mainRoot = ctrl.view.list
  local commentRoot = self.view.root
  commentRoot:removeRelation(mainRoot, Center_Center_RelationType)
  commentRoot:removeRelation(mainRoot, Size_RelationType)
  self.secondPage:removeRelation(mainRoot, Center_Center_RelationType)
  self.secondPage:removeRelation(mainRoot, Size_RelationType)
end

function SvrMapCommentCtrl:CommentListRender(comp, idx, obj)
  obj = tolua.cast(obj, "miniui.GComponent")
  local data = self.model:GetCommentData(idx + 1)
  obj:setCustomData(idx + 1)
  local firstLevel = obj:getChild("firstLevelComment")
  firstLevel:setCustomData(idx + 1)
  local commentText = firstLevel:getChild("commentText")
  commentText:setCustomData(idx + 1)
  if data then
    self.view:RefreshOutComment(obj, data, self.model:GetArchiveMapDesc())
    self:AddCommentEventListenr(obj)
  end
end

function SvrMapCommentCtrl:AddCommentEventListenr(node)
  local firstLevel = node:getChild("firstLevelComment")
  self:AddFirstLevelEventListen(firstLevel)
  local uiEvent = GetInst("MiniUIEventDispatcher")
  local secondLink = node:getChild("secondLevelComment")
  if not uiEvent:hasGameEventListener(secondLink, UIEventType_Click) then
    local key = GetInst("MiniUIEventDispatcher"):addEventListener(secondLink, UIEventType_Click, function(obj, context)
      self:FirstLevelLinkClick(obj)
      context:stopPropagation()
    end)
  end
  local textNode, authorName, linkText, reply
  for i = 1, 3 do
    textNode = secondLink:getChild("breviary" .. i)
    authorName = textNode:getChild("name")
    local commentText = textNode:getChild("comment")
    reply = textNode:getChild("reply")
    if not uiEvent:hasGameEventListener(commentText, UIEventType_ClickLink) then
      GetInst("MiniUIEventDispatcher"):addEventListener(commentText, UIEventType_ClickLink, function(obj, context)
        self:LinkClick(context)
        context:stopPropagation()
        context:preventDefault()
      end)
    end
    if not uiEvent:hasGameEventListener(reply, UIEventType_Click) then
      GetInst("MiniUIEventDispatcher"):addEventListener(reply, UIEventType_Click, function(obj, context)
        self:NameClick(obj)
        context:stopPropagation()
      end)
    end
    if not uiEvent:hasGameEventListener(authorName, UIEventType_Click) then
      GetInst("MiniUIEventDispatcher"):addEventListener(authorName, UIEventType_Click, function(obj, context)
        self:NameClick(obj)
        context:stopPropagation()
      end)
    end
  end
end

function SvrMapCommentCtrl:AddFirstLevelEventListen(firstLevel)
  local uiEvent = GetInst("MiniUIEventDispatcher")
  if not uiEvent then
    return
  end
  if not uiEvent:hasGameEventListener(firstLevel, UIEventType_Click) then
    GetInst("MiniUIEventDispatcher"):addEventListener(firstLevel, UIEventType_Click, function(obj, context)
    end)
  else
    return
  end
  local picture = firstLevel:getChild("playerPicture")
  if not uiEvent:hasGameEventListener(picture, UIEventType_Click) then
    GetInst("MiniUIEventDispatcher"):addEventListener(picture, UIEventType_Click, function(obj, context)
      self:PlayerPictureFrameClick(obj)
      context:stopPropagation()
    end)
  end
  local commentGiveLike = firstLevel:getChild("commentGiveLike")
  local giveLike = commentGiveLike:getChild("giveLike")
  local notGiveLike = commentGiveLike:getChild("notGiveLike")
  if not uiEvent:hasGameEventListener(giveLike, UIEventType_Click) then
    GetInst("MiniUIEventDispatcher"):addEventListener(giveLike, UIEventType_Click, function(obj, context)
      self:GiveLikeClick(obj)
      context:stopPropagation()
    end)
  end
  if not uiEvent:hasGameEventListener(notGiveLike, UIEventType_Click) then
    GetInst("MiniUIEventDispatcher"):addEventListener(notGiveLike, UIEventType_Click, function(obj, context)
      self:NotGiveLikeClick(obj)
      context:stopPropagation()
    end)
  end
  local ellips = firstLevel:getChild("ellips")
  if not uiEvent:hasGameEventListener(ellips, UIEventType_Click) then
    GetInst("MiniUIEventDispatcher"):addEventListener(ellips, UIEventType_Click, function(obj, context)
      self:EllipsClick(obj)
      context:stopPropagation()
    end)
  end
  if not uiEvent:hasGameEventListener(ellips, UIEventType_LostFocus) then
    GetInst("MiniUIEventDispatcher"):addEventListener(ellips, UIEventType_LostFocus, function(obj, context)
      self:EllipsLostFocus(obj)
    end)
  end
  local commentText = firstLevel:getChild("commentText")
  local isTranslateEnabled = isAbroadEvn() and gFunc_if_open_abroadenv_translate_map_comment and gFunc_if_open_abroadenv_translate_map_comment()
  if isTranslateEnabled then
    if not (uiEvent:hasGameEventListener(commentText, UIEventType_TouchBegin) and uiEvent:hasGameEventListener(commentText, UIEventType_TouchEnd)) or not uiEvent:hasGameEventListener(commentText, UIEventType_Click) then
      local touchBeginTime = 0
      GetInst("MiniUIEventDispatcher"):addEventListener(commentText, UIEventType_TouchBegin, function(obj, context)
        touchBeginTime = os.time()
      end)
      GetInst("MiniUIEventDispatcher"):addEventListener(commentText, UIEventType_TouchEnd, function(obj, context)
        if os.time() - touchBeginTime >= 1 then
          self:onLongClickCommentText(obj)
        end
      end)
      GetInst("MiniUIEventDispatcher"):addEventListener(commentText, UIEventType_Click, function(obj, context)
        if os.time() - touchBeginTime < 1 then
          self:FirstLevelCommentClick(obj)
          standReportEvent("6605", "JOIN_SERVER_DETAIL", "Comment", "click", {
            standby1 = g_SvrMapHelper:GetSvrID()
          })
        end
      end)
    end
  elseif not uiEvent:hasGameEventListener(commentText, UIEventType_Click) then
    GetInst("MiniUIEventDispatcher"):addEventListener(commentText, UIEventType_Click, function(obj, context)
      self:FirstLevelCommentClick(obj)
    end)
  end
  if not uiEvent:hasGameEventListener(commentText, UIEventType_ClickLink) then
    GetInst("MiniUIEventDispatcher"):addEventListener(commentText, UIEventType_ClickLink, function(obj, context)
      self:LinkClick(context)
      context:stopPropagation()
      context:preventDefault()
    end)
  end
  local playerName = firstLevel:getChild("playerName")
  if not uiEvent:hasGameEventListener(playerName, UIEventType_Click) then
    GetInst("MiniUIEventDispatcher"):addEventListener(playerName, UIEventType_Click, function(obj, context)
      self:PlayerPictureFrameClick(obj)
      context:stopPropagation()
    end)
  end
  local topMask = firstLevel:getChild("bottommask")
  if not uiEvent:hasGameEventListener(topMask, UIEventType_Click) then
    GetInst("MiniUIEventDispatcher"):addEventListener(topMask, UIEventType_Click, function(obj, context)
      context:stopPropagation()
    end)
  end
  local topMask2 = firstLevel:getChild("bottommask2")
  if not uiEvent:hasGameEventListener(topMask2, UIEventType_Click) then
    GetInst("MiniUIEventDispatcher"):addEventListener(topMask2, UIEventType_Click, function(obj, context)
      context:stopPropagation()
    end)
  end
end

function SvrMapCommentCtrl:PlayerPictureFrameClick(obj)
  local node = obj:getParent()
  local index = node:getCustomData()
  local data = self:GetDataByIndex(index)
  local uin = data.uin
  local owid = self.model:GetArchiveWorldId()
  
  local function closeCallBack()
    if not GetInst("SvrCommentSystemInterface"):IsArchiveInFrameShown() then
      ShowMiniWorksMapDetailByMapID(owid)
    end
  end
  
  GetInst("SvrCommentSystemInterface"):OpenPlayerCenter(uin, closeCallBack)
end

function SvrMapCommentCtrl:SortBtClick(obj)
  if self.isSecond then
    return
  end
  if obj:isSelected() then
    self:ChangeOrder(CommentSystemInterface_Order.time)
  else
    self:ChangeOrder(CommentSystemInterface_Order.hot)
  end
end

function SvrMapCommentCtrl:WriteBtClick(obj)
  if self.isSecond then
    return
  end
  self:NotHaveEditClick()
end

function SvrMapCommentCtrl:LinkClick(context)
  local data = context:getDataValue()
  data = tonumber(data)
  local owid = self.model:GetArchiveWorldId()
  
  local function closeCallBack()
    if not GetInst("SvrCommentSystemInterface"):IsArchiveInFrameShown() then
      ShowMiniWorksMapDetailByMapID(owid)
    end
  end
  
  GetInst("SvrCommentSystemInterface"):OpenPlayerCenter(data, closeCallBack)
end

function SvrMapCommentCtrl:NameClick(obj)
  local data = obj:getCustomData()
  data = tonumber(data)
  local owid = self.model:GetArchiveWorldId()
  
  local function closeCallBack()
    if not GetInst("SvrCommentSystemInterface"):IsArchiveInFrameShown() then
      ShowMiniWorksMapDetailByMapID(owid)
    end
  end
  
  GetInst("SvrCommentSystemInterface"):OpenPlayerCenter(data, closeCallBack)
end

function SvrMapCommentCtrl:FirstLevelLinkClick(obj)
  self.limiting.time = os.time()
  local node = obj:getParent()
  self.curClick = node:getCustomData()
  local data = self.model:GetCommentData(self.curClick)
  if not data then
    return
  end
  if data.headInfo and 1 == #data.headInfo and data.headInfo[1].status and data.headInfo[1].status ~= 0 then
    return
  end
  self:ShowSecondPage()
  self:InitSecondPage()
end

function SvrMapCommentCtrl:FirstLevelCommentClick(obj)
  if not self.isSecond then
    self.curClick = obj:getCustomData()
  else
    self.curSecondClick = obj:getCustomData()
  end
  local data = self:GetCurData()
  local param = {}
  if data then
    param.name = data.name
    param.uin = data.uin
    param.text = data.text
    if data.status and data.status ~= 0 then
      ShowGameTipsWithoutFilter(GetS(1001030))
      return
    end
  end
  param.isSecond = self.isSecond
  if self.isSecond then
    GetInst("SvrCommentSystemInterface"):ShowOrHideInput(true, CommentSystemInterface_InputMode.secondPageReply, param)
  else
    GetInst("SvrCommentSystemInterface"):ShowOrHideInput(true, CommentSystemInterface_InputMode.firstReply, param)
  end
end

function SvrMapCommentCtrl:GiveLikeClick(node)
  local grandParent = node:getParent():getParent()
  local index = grandParent:getCustomData()
  local data = self:GetDataByIndex(index)
  if data.status and data.status ~= 0 then
    ShowGameTipsWithoutFilter(GetS(1001030))
    return
  end
  local isSecondTopComment = false
  local originIndex = index
  
  local function callBack(ret, authorLike)
    if ret == 0 then
      self:CancelOrGiveLike(originIndex, authorLike)
      self:CurListNumChange()
    else
    end
  end
  
  if self.isSecond and self:SecondCommentIsTop() and index == 0 then
    isSecondTopComment = true
    index = self.curClick
  end
  local param = self:OrganizationGiveLikeParam(index, isSecondTopComment)
  param.nice = 1
  if not self.view:giveBtIsClick(node) then
    GetInst("SvrCommentSystemService"):ReqGiveLikeOrBad(g_SvrMapHelper:GetSvrID(), index, param, callBack)
  else
    GetInst("SvrCommentSystemService"):ReqCancelGiveLikeOrBad(g_SvrMapHelper:GetSvrID(), index, param, callBack)
  end
end

function SvrMapCommentCtrl:NotGiveLikeClick(node)
  local grandParent = node:getParent():getParent()
  local index = grandParent:getCustomData()
  local data = self:GetDataByIndex(index)
  if data.status and data.status ~= 0 then
    ShowGameTipsWithoutFilter(GetS(1001030))
    return
  end
  local cancel = false
  local isSecondTopComment = false
  
  local function callBack(ret, authorLike)
    if ret == 0 then
      self:CancelOrGiveLike(index, authorLike)
      self:CurListNumChange()
    else
    end
  end
  
  if self.isSecond and self:SecondCommentIsTop() and index == 0 then
    isSecondTopComment = true
    index = self.curClick
  end
  local param = self:OrganizationGiveLikeParam(index, isSecondTopComment)
  param.bad = 1
  if not self.view:giveBtIsClick(node) then
    cancel = false
    GetInst("SvrCommentSystemService"):ReqGiveLikeOrBad(g_SvrMapHelper:GetSvrID(), index, param, callBack)
  else
    cacel = true
    GetInst("SvrCommentSystemService"):ReqCancelGiveLikeOrBad(g_SvrMapHelper:GetSvrID(), index, param, callBack)
  end
end

function SvrMapCommentCtrl:CancelOrGiveLike(index, b)
  if b == false then
    return
  end
  local data = self:GetDataByIndex(index)
  if b then
    data.cnice = 2
  else
    data.cnice = 1
  end
end

function SvrMapCommentCtrl:OrganizationGiveLikeParam(id3, isFirstComment)
  local id2
  if self.isSecond then
    id2 = self.curClick
  else
    id2 = id3
  end
  local data = self.model:GetCommentData(id2)
  local data2
  local param = {}
  if not data then
    return
  end
  local desc = self.model:GetArchiveMapDesc()
  if not desc then
    return
  end
  if self.isSecond and not isFirstComment then
    data2 = self.model:GetSecondComment(id3)
    if not data2 then
      return
    end
    param.id3 = data2.id3
    param.text = GetInst("SvrCommentSystemInterface"):TailorText(data2.text, 1, 30)
  else
    param.text = GetInst("SvrCommentSystemInterface"):TailorText(data.text, 1, 30)
  end
  param.map = desc.worldname
  param.cuin = desc.realowneruin
  param.tuin = data.uin
  param.id1 = g_SvrMapHelper:GetSvrID()
  param.id2 = data.id2
  param.name = AccountManager:getNickName()
  param.server = g_SvrMapHelper:GetRoomName()
  return param
end

function SvrMapCommentCtrl:OrganizationDeleteParam(id3, isFirstComment)
  local id2
  if self.isSecond then
    id2 = self.curClick
  else
    id2 = id3
  end
  local data = self.model:GetCommentData(id2)
  local data2
  local param = {}
  if not data then
    return
  end
  local desc = self.model:GetArchiveMapDesc()
  if not desc then
    return
  end
  if self.isSecond and not isFirstComment then
    data2 = self.model:GetSecondComment(id3)
    if not data2 then
      return
    end
    param.id3 = data2.id3
  end
  param.map = desc.worldname
  param.cuin = desc.realowneruin
  param.id1 = g_SvrMapHelper:GetSvrID()
  param.id2 = data.id2
  param.server = g_SvrMapHelper:GetRoomName()
  return param
end

function SvrMapCommentCtrl:OrganizationStrickParam(id2)
  local data = self.model:GetCommentData(id2)
  local data2
  local param = {}
  if not data then
    return
  end
  local desc = self.model:GetArchiveMapDesc()
  if not desc then
    return
  end
  param.cuin = desc.realowneruin
  param.map = desc.worldname
  param.id1 = g_SvrMapHelper:GetSvrID()
  param.id2 = data.id2
  param.server = g_SvrMapHelper:GetRoomName()
  return param
end

function SvrMapCommentCtrl:OrganizationStrickParamSubmit(id2)
  local desc = self.model:GetArchiveMapDesc()
  if not desc then
    return
  end
  local param = {}
  param.cuin = desc.realowneruin
  param.map = desc.worldname
  param.id1 = g_SvrMapHelper:GetSvrID()
  param.id2 = id2
  param.server = g_SvrMapHelper:GetRoomName()
  return param
end

function SvrMapCommentCtrl:EllipsClick(obj)
  self.curEllips = obj:getParent():getCustomData()
  local data = self:GetDataByIndex(self.curEllips)
  if data and data.status and data.status ~= 0 then
    ShowGameTipsWithoutFilter(GetS(1001030))
    return
  end
  local newPos = obj:localToGlobal({x = 0, y = 0})
  local pos = self.mask:globalToLocal(newPos)
  self.subTips:setX(pos.x - 119)
  self.subTips:setY(pos.y + 28)
  local isSecondTopComment = false
  if self.isSecond and self:SecondCommentIsTop() and self.curEllips == 0 then
    isSecondTopComment = true
    self.clickSecondTop = true
  end
  if self:CurEllipsIsStrick() then
    self.subTipsCon:setSelectedIndex(1)
  else
    self.subTipsCon:setSelectedIndex(0)
  end
  local desc = self.model:GetArchiveMapDesc()
  if desc.realowneruin == AccountManager:getUin() then
    if data.uin == AccountManager:getUin() then
      if self.isSecond and not isSecondTopComment then
        self.tipsStyleCon:setSelectedIndex(2)
      else
        self.tipsStyleCon:setSelectedIndex(0)
      end
    elseif self.isSecond and not isSecondTopComment then
      self.tipsStyleCon:setSelectedIndex(1)
    else
      self.tipsStyleCon:setSelectedIndex(3)
    end
  elseif data.uin == AccountManager:getUin() then
    self.tipsStyleCon:setSelectedIndex(2)
  else
    self.tipsStyleCon:setSelectedIndex(1)
  end
  self.arrowController:setSelectedIndex(0)
  if pos.y > 820 then
    local tidx = self.tipsStyleCon:getSelectedIndex()
    if tidx == 1 or tidx == 2 then
      self.subTips:setY(pos.y - 85)
      self.arrowController:setSelectedIndex(2)
    else
      self.subTips:setY(pos.y - 155)
      self.arrowController:setSelectedIndex(1)
    end
  end
  self.mask:setVisible(true)
  if self.isSecond then
  else
    GetInst("SvrCommentSystemInterface"):ShowOrHideInput(true, CommentSystemInterface_InputMode.map)
  end
end

function SvrMapCommentCtrl:StickOperation(stickId)
  local function hideMsgBox()
    GetInst("MINIUIMessageBox"):HideMessageBox()
  end
  
  local isCancel = self:HaveStrickComment()
  
  local function stickFunc()
    self:StickClick(nil, stickId, function(mRet)
      if not stickId then
        self.curEllips = -1
      end
      if mRet and mRet.ret == 0 then
        if isCancel then
          self.subTipsCon:setSelectedIndex(0)
          ShowGameTipsWithoutFilter(GetS(1001025))
        else
          self.subTipsCon:setSelectedIndex(1)
          ShowGameTipsWithoutFilter(GetS(1001016))
        end
      elseif isCancel then
        ShowGameTipsWithoutFilter(GetS(1001026))
      else
        ShowGameTipsWithoutFilter(GetS(1001017))
      end
    end)
  end
  
  if self:HaveStrickComment() and not isCancel then
    local content = GetS(1001005)
    GetInst("MINIUIMessageBox"):ShowMessageBox(2, "", content, {
      GetS(8576),
      GetS(970)
    }, self, {
      function()
        stickFunc()
        hideMsgBox()
      end,
      function()
        hideMsgBox()
      end
    })
  else
    stickFunc()
  end
end

function SvrMapCommentCtrl:StickClick(node, submitId2, mCallback)
  if self.curEllips < 0 and not submitId2 then
    return
  end
  local param
  local secondTopClick = self.clickSecondTop
  local cancel
  if not submitId2 then
    param = self:OrganizationStrickParam(secondTopClick and self.curClick or self.curEllips)
    cancel = self.subTipsCon:getSelectedIndex() == 1
  else
    param = self:OrganizationStrickParamSubmit(submitId2)
    cancel = self:HaveStrickComment()
  end
  self.view:MoveCommentListTop()
  local curClick = self.curClick
  
  local function callback(ret)
    if secondTopClick then
      local data = self.model:GetCommentData(curClick)
      if data then
        data.top = cancel and 0 or 1
        self:CurListNumChange()
      end
    else
      self:RefreshData()
    end
    if mCallback then
      mCallback(ret)
    end
  end
  
  local svrID = g_SvrMapHelper:GetSvrID()
  if cancel then
    GetInst("SvrCommentSystemService"):ReqCancelCommentStrick(svrID, param, callback)
  else
    GetInst("SvrCommentSystemService"):ReqCommentStrick(svrID, param, callback)
  end
end

function SvrMapCommentCtrl:HaveStrickComment()
  local data = self.model:GetCommentData(1)
  if data and data.top == 1 then
    return true
  end
  return false
end

function SvrMapCommentCtrl:CurEllipsIsStrick()
  local data = self.model:GetCommentData(self.clickSecondTop and self.curClick or self.curEllips)
  if data and data.top == 1 then
    return true
  end
  return false
end

function SvrMapCommentCtrl:InformClick(node)
  ShowGameTipsWithout("\230\156\141\229\138\161\229\153\168\232\175\132\232\174\186\228\184\190\230\138\165\230\154\130\230\151\182\228\184\141\229\143\175\231\148\168")
  do return end
  self:ReportBtnClicked()
end

function SvrMapCommentCtrl:DeleteClick(node)
  local secondTopClick = self.clickSecondTop
  if self.curEllips >= 0 then
    local function hideMsgBox()
      GetInst("MINIUIMessageBox"):HideMessageBox()
    end
    
    local function delCb()
      local curClick = secondTopClick and self.curClick or self.curEllips
      local param = self:OrganizationDeleteParam(curClick, secondTopClick)
      local svrID = g_SvrMapHelper:GetSvrID()
      if self.isSecond and not secondTopClick then
        local function removeCallBack()
          self.model:RemoveSecondComment(curClick)
          
          self:SecondCommentNumChange()
        end
        
        GetInst("SvrCommentSystemService"):ReqRemoveComment2(svrID, param, removeCallBack)
      else
        local function removeCallBack()
          self.model:RemoveFirstComment(curClick)
          
          if not secondTopClick then
            self:CommentListNumChange()
          else
            self:ShowFirstPage()
            self:RefreshData()
          end
        end
        
        GetInst("SvrCommentSystemService"):ReqRemoveComment1(svrID, param, removeCallBack)
      end
      self.curEllips = -1
      hideMsgBox()
    end
    
    local content = GetS(1001013)
    GetInst("MINIUIMessageBox"):ShowMessageBox(2, "", content, {
      GetS(3017),
      GetS(1001014)
    }, self, {delCb, hideMsgBox})
  end
end

function SvrMapCommentCtrl:NotHaveEditClick()
  GetInst("SvrCommentSystemInterface"):SetCurInputMode(CommentSystemInterface_TipsMode.Sendmap)
end

function SvrMapCommentCtrl:AddComment(text, mode, callback, isPushConnoisseur)
  if mode == CommentSystemInterface_InputMode.first then
    self:AddFirstComment(text, callback, isPushConnoisseur)
  elseif mode == CommentSystemInterface_InputMode.secondPageReply then
    self:AddSecondComment(text, true, callback)
  elseif mode == CommentSystemInterface_InputMode.secondPage or mode == CommentSystemInterface_InputMode.firstReply then
    self:AddSecondComment(text, nil, callback)
  end
end

function SvrMapCommentCtrl:GetInformUinStr()
  local uins = GetInst("SvrCommentSystemInterface"):GetDisplayTextAndInformPlayer(false)
  if #uins < 0 then
    return
  end
  table.insert(uins, "")
  local str = table.concat(uins, "|")
  return str
end

function SvrMapCommentCtrl:AddFirstComment(text, callback, isPushConnoisseur)
  local desc = self.model:GetArchiveMapDesc()
  if not desc then
    return
  end
  self.sendComment = true
  self.sendCommentText = text
  self.sendCommentCallBack = callback
  self.sendCommentIsPushConnoisseur = isPushConnoisseur
  local owid = self.model:GetArchiveWorldId()
  ReqMapLikeStateByOwid(owid)
end

function SvrMapCommentCtrl:AddSecondComment(text, isReply, callback)
  if self.curClick < 1 then
    return
  end
  local desc = self.model:GetArchiveMapDesc()
  if not desc then
    return
  end
  local data = self.model:GetCommentData(self.curClick)
  if not data then
    return
  end
  local param = {
    text = text,
    cuin = desc.realowneruin,
    map = desc.worldname,
    id1 = g_SvrMapHelper:GetSvrID(),
    id2 = data.id2,
    name = AccountManager:getNickName()
  }
  param.at = self:GetInformUinStr()
  if isReply and self.isSecond then
    local inputParam = GetInst("SvrCommentSystemInterface"):GetCurParam()
    param.tuin = inputParam.uin
    param.tname = inputParam.name
  end
  param.server = g_SvrMapHelper:GetRoomName()
  self:ReqWriteSecondComment(g_SvrMapHelper:GetSvrID(), param, callback)
end

function SvrMapCommentCtrl:ReqWriteComment(text, comment, userCallback)
  local desc = self.model:GetArchiveMapDesc()
  if desc then
    local function callback(result)
      local isReset = false
      
      if result then
        if result.ret == 0 and result.msg and result.msg.status == 1 or result.ret == 9 then
          ShowGameTipsWithoutFilter(GetS(1001015))
        elseif result.ret ~= 0 then
          ShowGameTipsWithoutFilter(GetS(1001032))
          isReset = true
        else
          if GetInst("SvrCommentSystemInterface"):IsOpenPlayer() then
            ShowGameTipsWithoutFilter(GetS(1001039))
          else
            ShowGameTipsWithoutFilter(GetS(1001031))
          end
          local data = self:GenerateData(result.msg.id2, text, AccountManager:getUin(), AccountManager:getNickName(), result.msg.play_time, result.msg.ld_state)
          self:SendRefreshData(data)
        end
      else
        ShowGameTipsWithoutFilter(GetS(1001032))
        isReset = true
      end
      if userCallback then
        userCallback(result, isReset)
      end
    end
    
    GetInst("SvrCommentSystemService"):ReqWriteComment1(g_SvrMapHelper:GetSvrID(), text, comment, callback)
  end
end

function SvrMapCommentCtrl:GenerateData(id2, text, uin, name, playtime, ldstate)
  local data = {}
  data.nice = 0
  data.top = 0
  data.status = 0
  data.rsp = 0
  data.cnice = 1
  data.bad = 0
  data.id2 = id2
  data.name = name
  data.uin = uin
  data.text = text
  data.time = getServerTime()
  if playtime then
    data.play_time = playtime
  end
  if ldstate then
    data.ld_state = ldstate
  end
  return data
end

function SvrMapCommentCtrl:GenerateSecondData(param, uin, id3)
  local data = {}
  data.time = getServerTime()
  data.name = param.name
  data.uin = uin
  data.text = param.text
  data.status = 0
  if self.isSecond then
    data.nice = 0
    data.bad = 0
    data.id3 = id3
    if param.tuin then
      data.tuin = param.tuin
      data.tname = param.tuin
    end
  end
  return data
end

function SvrMapCommentCtrl:ReqWriteSecondComment(owid, param, userCallback)
  local id2 = param.id2
  
  local function callback(ret)
    local isReset = false
    if ret then
      if ret.ret == 0 and ret.msg and ret.msg.status == 1 or ret.ret == 9 then
        ShowGameTipsWithoutFilter(GetS(1001015))
      end
      if ret.ret ~= 0 then
        ShowGameTipsWithoutFilter(GetS(1001032))
        isReset = true
      else
        local data = self:GenerateSecondData(param, AccountManager:getUin(), ret.msg.id3)
        if self.isSecond then
          self:SendSecondRefreshData(id2, data)
        else
          local lindex = self.curClick
          self:SendRefreshData(data, true, lindex)
        end
      end
    else
      ShowGameTipsWithoutFilter(GetS(1001032))
      isReset = true
    end
    if userCallback then
      userCallback(ret, isReset)
    end
  end
  
  GetInst("SvrCommentSystemService"):ReqWriteComment2(owid, param, callback)
end

function SvrMapCommentCtrl:ChangeOrder(order)
  self.curOrder = order
  self.firstMode = self.define.pullMode.Normal
  self:RefreshData()
  self.curClick = -1
end

function SvrMapCommentCtrl:ShowFirstPage()
  if self.curPage == self.define.mountPage.ArchiveEx then
    local list = self.view.root:getChild("list")
    list:setVisible(true)
    self.secondPage:setVisible(false)
  elseif self.curPage == self.define.mountPage.Independent then
    self.view.root:setVisible(true)
    self.secondPage:setVisible(false)
  end
  self.isSecond = false
  if self.secondMode == self.define.pullMode.Location then
    self.secondMode = self.define.pullMode.Normal
    self:RefreshData()
    self.curClick = -1
  end
  GetInst("SvrCommentSystemInterface"):ShowOrHideInput(true, CommentSystemInterface_InputMode.map)
end

function SvrMapCommentCtrl:OnlySwitchToFirstPage()
  if self.curPage == self.define.mountPage.ArchiveEx then
    local ctrl = GetInst("MiniUIManager"):GetCtrl("MapCommentMainPageNew")
    if not ctrl then
      return
    end
    ctrl.view.list:setVisible(true)
    self.secondPage:setVisible(false)
  elseif self.curPage == self.define.mountPage.Independent then
    self.view.root:setVisible(true)
    self.secondPage:setVisible(false)
  end
  self.isSecond = false
  if self.secondMode == self.define.pullMode.Location then
    self.secondMode = self.define.pullMode.Normal
    self.curClick = -1
  end
end

function SvrMapCommentCtrl:ShowSecondPage()
  if self.curPage == self.define.mountPage.ArchiveEx then
    local list = self.view.root:getChild("list")
    list:setVisible(false)
    self.secondPage:setVisible(true)
  elseif self.curPage == self.define.mountPage.Independent then
    self.view.root:setVisible(false)
    self.secondPage:setVisible(true)
  end
  self.isSecond = true
  GetInst("SvrCommentSystemInterface"):ShowOrHideInput(true, CommentSystemInterface_InputMode.secondPage)
end

function SvrMapCommentCtrl:FirstCommentIsTop()
  return self.firstMode ~= self.define.pullMode.Location or self.model:LocationFirstCommnentIsTop()
end

function SvrMapCommentCtrl:SecondCommentIsTop()
  return self.secondMode ~= self.define.pullMode.Location or self.model:LocationSecondCommnentIsTop()
end

function SvrMapCommentCtrl:getSecondListItemData(idx)
  local data = self.model:GetCommentData(self.curClick)
  if not data or not data.headInfo then
    return
  end
  return data.headInfo[idx]
end

function SvrMapCommentCtrl:CommentSecondListRender(comp, idx, obj)
  obj = tolua.cast(obj, "miniui.GComponent")
  if idx == 0 and self:SecondCommentIsTop() then
    local data = self.model:GetCommentData(self.curClick)
    if data then
      obj:setCustomData(0)
      local comment = obj:getChild("authorComment")
      comment:setCustomData(0)
      local commentText = comment:getChild("commentText")
      commentText:setCustomData(0)
      self.view:RefreshSecondListItem(obj, data, self.model:GetArchiveMapDesc(), true, self.model:GetSecondTotal())
      self:AddFirstLevelEventListen(comment)
    end
    return
  end
  if self:SecondCommentIsTop() then
    idx = idx - 1
  end
  local data = self.model:GetSecondComment(idx + 1)
  obj:setCustomData(idx + 1)
  local comment = obj:getChild("authorComment")
  comment:setCustomData(idx + 1)
  local commentText = comment:getChild("commentText")
  commentText:setCustomData(idx + 1)
  if data then
    local fdata = self.model:GetCommentData(self.curClick)
    if fdata then
      data.id2 = fdata.id2
    end
    self.view:RefreshSecondListItem(obj, data, self.model:GetArchiveMapDesc())
    self:AddFirstLevelEventListen(comment)
  end
end

function SvrMapCommentCtrl:InitSecondPage()
  local data = self.model:GetCommentData(self.curClick)
  if not data then
    return
  end
  local node = self.secondPage
  self.model:SetSecondTotal(data.rsp)
  local list = node:getChild("replyList")
  list:setNumItems(0)
  if self.secondMode == self.define.pullMode.Normal then
    self:RefreshSecondData(data.id2, 0)
  else
    self:SecondCommentNumChange()
  end
end

function SvrMapCommentCtrl:AddSecondPageListComment()
  local node = self.secondPage
  local list = node:getChild("replyList")
  local num = list:getNumItems()
  list:setNumItems(num + 1)
  list:getScrollPane():scrollBottom()
end

function SvrMapCommentCtrl:ReturnTitleClick()
  self:ShowFirstPage()
  GetInst("SvrCommentSystemInterface"):ShowOrHideInput(true, CommentSystemInterface_InputMode.map)
end

function SvrMapCommentCtrl:SecondCommentNumChange()
  local node = self.secondPage
  local num = self.model:GetSecondCommentNum()
  if self:SecondCommentIsTop() then
    num = num + 1
  end
  local list = node:getChild("replyList")
  list:setNumItems(num)
end

function SvrMapCommentCtrl:RefreshSecondData(id2, offset)
  local desc = self.model:GetArchiveMapDesc()
  if desc then
    local param = {
      id1 = g_SvrMapHelper:GetSvrID(),
      id2 = id2,
      offset = offset
    }
    
    local function callback(ret)
      if ret ~= 0 then
      end
      self:SecondCommentNumChange()
      self:CommentListNumChange()
    end
    
    self.model:RefreshSecondData(g_SvrMapHelper:GetSvrID(), param, callback)
  end
end

function SvrMapCommentCtrl:SendSecondRefreshData(id2, data)
  local param = {
    id1 = g_SvrMapHelper:GetSvrID(),
    id2 = id2
  }
  self.model:sendSecondAddData(param, data)
  self:SecondCommentNumChange()
  self:CommentListNumChange()
end

function SvrMapCommentCtrl:PullDownSecondCommentData()
  if self.secondMode == self.define.pullMode.Normal then
  else
    self:LocationDownPullSecondData()
  end
end

function SvrMapCommentCtrl:PullUpSecondCommentData()
  if self.secondMode == self.define.pullMode.Normal then
    self:NormalPullSecondCommentData()
  else
    self:LocationUpPullSecondData()
  end
end

function SvrMapCommentCtrl:NormalPullSecondCommentData()
  local num = self.model:GetSecondCommentNum()
  if num >= self.model:GetSecondTotal() then
    return
  end
  local data = self.model:GetCommentData(self.curClick)
  if not data then
    return
  end
  self:RefreshSecondData(data.id2, num + 1)
end

function SvrMapCommentCtrl:LocationUpPullSecondData()
  local data = self.model:GetLastSecondData()
  if not data then
    return
  end
  local cdata = self.model:GetCommentData(self.curClick)
  if not cdata then
    return
  end
  self:LocationRefreshSecondData("down", cdata.id2, data.id3)
end

function SvrMapCommentCtrl:LocationDownPullSecondData()
  local data = self.model:GetFirstSecondData()
  if not data then
    return
  end
  local cdata = self.model:GetCommentData(self.curClick)
  if not cdata then
    return
  end
  self:LocationRefreshSecondData("up", cdata.id2, data.id3)
end

function SvrMapCommentCtrl:LocationPullSecondData(id2, id3)
  self:LocationRefreshSecondData(nil, id2, id3)
end

function SvrMapCommentCtrl:LocationRefreshSecondData(dir, id2, id3)
  local desc = self.model:GetArchiveMapDesc()
  if not desc then
    return
  end
  local param = {}
  param.id1 = g_SvrMapHelper:GetSvrID()
  param.id2 = id2
  param.id3 = id3
  param.dir = dir
  local id3Num = tonumber(id3)
  
  local function callBack(num, dir, ret)
    if ret == 8 or ret == 5 then
      if not dir then
        self:ShowFirstPage()
        ShowGameTipsWithoutFilter(GetS(1001020), 3)
      end
      return
    end
    if not dir then
      self.curClick = 1
      self.model:RefreshDataFromCache()
      self:InitSecondPage()
      local num = self.model:GetSecondCommentNum()
      local data
      local list = self.secondPage:getChild("replyList")
      local jump = 1
      for i = 1, num do
        data = self.model:GetSecondComment(i)
        if data.id3 == id3Num then
          jump = i
          break
        end
      end
      if self:SecondCommentIsTop() then
        list:scrollToView(jump)
      else
        list:scrollToView(jump - 1)
      end
    elseif dir == "up" then
      self:SecondCommentNumChange()
      local list = self.secondPage:getChild("replyList")
      list:scrollToView(num)
    elseif dir == "down" then
      self:SecondCommentNumChange()
    end
  end
  
  self.model:LocationRefreshSecondData(param, callBack)
end

function SvrMapCommentCtrl:GetCurData()
  if self.isSecond then
    return self.model:GetSecondComment(self.curSecondClick)
  end
  return self.model:GetCommentData(self.curClick)
end

function SvrMapCommentCtrl:GetDataByIndex(index)
  if self.isSecond then
    if index == 0 and self:SecondCommentIsTop() then
      return self.model:GetCommentData(self.curClick)
    else
      return self.model:GetSecondComment(index)
    end
  end
  return self.model:GetCommentData(index)
end

function SvrMapCommentCtrl:ShowStateUI(state)
  if state == 2 or state == 4 then
    self.view:ShowCommentCloseUI(state)
  else
    self.view:ShowCommentOpenUI()
  end
end

function SvrMapCommentCtrl:ReportBtnClicked()
  if self.curEllips < 0 then
    return
  end
  local ArchiveWorldDesc = self.model:GetArchiveMapDesc()
  if not ArchiveWorldDesc then
    return
  end
  local uin = ArchiveWorldDesc.realowneruin
  local nickname = ArchiveWorldDesc.worldname
  local wid = self.model:GetArchiveWorldId()
  local comentMsg, id2, id3
  if self.isSecond and not self.clickSecondTop then
    local data1 = self.model:GetCommentData(self.curClick)
    local data2 = self.model:GetSecondComment(self.curEllips)
    comentMsg = data2.text
    id2 = data1.id2
    id3 = data2.id3
    if data2.uin then
      uin = data2.uin
    end
  else
    local data1 = self.model:GetCommentData(self.clickSecondTop and self.curClick or self.curEllips)
    comentMsg = data1.text
    id2 = data1.id2
    if data1.uin then
      uin = data1.uin
    end
  end
  GetInst("ReportManager"):OpenReportView({
    tid = GetInst("ReportManager"):GetTidTypeTbl().map_comment,
    op_uin = uin,
    nickname = nickname,
    wid = wid,
    id2 = id2,
    id3 = id3,
    comentMsg = comentMsg
  })
end

function SvrMapCommentCtrl:RefreshAligType()
  self.view:SetAligType(self.model:GetAligmentType())
  if self.secondPage and self.model:GetAligmentType() == 1 then
    local returnTitle = self.secondPage:getChild("returnTitle")
    if returnTitle and returnTitle:getController("cIntervalBg") then
      returnTitle:getController("cIntervalBg"):setSelectedIndex(1)
    end
  end
end

function SvrMapCommentCtrl:GetClickedCommentData()
  if self.isSecond and self.curSecondClick ~= 0 then
    return self.model:GetSecondComment(self.curSecondClick)
  else
    return self.model:GetCommentData(self.curClick)
  end
end

function SvrMapCommentCtrl:onTranslateBtnClick(obj)
  local print = print
  self.maskFunction:setVisible(false)
  local data = self:GetClickedCommentData()
  if not data then
    print("no target comment to be translated")
    return
  end
  if data._translation and data._translation ~= "" then
    data._transShow = not data._transShow
    self:CurListNumChange()
  else
    local worldId = self.model:GetArchiveWorldId()
    threadpool:work(function()
      data._translation = GetInst("SvrCommentSystemService"):mapCommentTranslate(worldId, data.id2, data.id3)
      if data._translation and data._translation ~= "" then
        data._transShow = true
        local ctrl = GetInst("MiniUIManager"):GetCtrl("SvrMapComment")
        if ctrl then
          ctrl:CurListNumChange()
        end
      else
        ShowGameTips(GetS(2037), 3)
      end
    end)
  end
end

function SvrMapCommentCtrl:onLongClickCommentText(obj)
  if self.isSecond then
    self.curSecondClick = obj:getCustomData()
  else
    self.curClick = obj:getCustomData()
  end
  local data = self:GetClickedCommentData()
  local bCanTranslate = data and (not gFunc_if_str_need_translate or gFunc_if_str_need_translate(data.text))
  if bCanTranslate then
    local newPos = obj:localToGlobal({
      x = obj:getWidth() / 2,
      y = obj:getHeight() / 2
    })
    local pos = self.maskFunction:globalToLocal(newPos)
    self.comment_function:setX(pos.x)
    self.comment_function:setY(pos.y)
    self.maskFunction:setVisible(true)
    local mode = GetInst("SvrCommentSystemInterface"):GetCurMode()
    if mode == CommentSystemInterface_InputMode.secondPage or mode == CommentSystemInterface_InputMode.secondPageReply then
      GetInst("SvrCommentSystemInterface"):ShowOrHideInput(true, CommentSystemInterface_InputMode.secondPage)
    else
      GetInst("SvrCommentSystemInterface"):ShowOrHideInput(true, CommentSystemInterface_InputMode.first)
    end
  end
end

_G.MiniUI_SvrMapComment = {
  ShowUI = function(rootNode, param)
    GetInst("MiniUIManager"):OpenUI("mapComment", "miniui/miniworld/svrMapDetail", "SvrMapCommentAutoGen", {
      page = param.page,
      ArchiveWorldDesc = param.ArchiveWorldDesc,
      param = nil,
      aligment = param.aligment,
      rootNode = rootNode
    })
  end,
  CloseUI = function(isClean)
    GetInst("MiniUIManager"):CloseUI("SvrMapCommentAutoGen", true)
  end,
  IsShown = function()
    return GetInst("MiniUIManager"):GetUI("SvrMapCommentAutoGen")
  end
}
