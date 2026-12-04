local MapCommentNewCtrl = Class("MapCommentNewCtrl", ClassList.UIBaseCtrl)

function MapCommentNewCtrl:Create(param)
  return ClassList.MapCommentNewCtrl.new(param)
end

function MapCommentNewCtrl:Init(param)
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
  self.define.scence = 48
end

function MapCommentNewCtrl:Start()
  GetInst("CommentSystemServiceNew"):InitLikeCache()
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
  self.packageName = MiniUIGetPackageNameByPath("miniui/miniworld/commentSystemNew")
  do
    local scence = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
    local width = scence:getWidth()
    local height = scence:getHeight()
    self.maskFunction = tolua.cast(UIPackage:createObject(self.packageName, "maskFunction"), "miniui.GComponent")
    scence:addChild(self.maskFunction)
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
    standReportEvent(self.define.scence, "MINI_MAP_NEW_Comment", "Top", "click", {
      cid = self.model:GetArchiveWorldId()
    })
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
  scence:addChild(self.secondPage)
  local root = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
  self.secondPage:removeRelation(root, Center_Center_RelationType)
  self.secondPage:removeRelation(root, Middle_Middle_RelationType)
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
      params.id1 = self.model:GetArchiveWorldId()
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
      self:ReqWriteComment(self.sendCommentText, params, self.sendCommentCallBack)
    end
    self.sendComment = false
    self.sendCommentText = nil
    self.sendCommentCallBack = nil
    self.sendCommentIsPushConnoisseur = nil
  end)
end

function MapCommentNewCtrl:Refresh()
  self.super:Refresh()
  local page = self.model:GetInputPage()
  self:ChangeMount(page)
  self.model:ClearData()
  self.view:SetCommentNum(0)
  self:OnlySwitchToFirstPage()
  local worldId = self.model:GetArchiveWorldId()
  local cStatus = GetInst("CommentSystemServiceNew"):GetCommentStatus(worldId, true)
  if cStatus == 0 then
    GetInst("CommentSystemServiceNew"):ReqCommentInfo(worldId, function(cstatus)
      local ctrl = GetInst("MiniUIManager"):GetCtrl("MapCommentNew")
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
  if GetInst("CommentSystemInterfaceNew"):IsArchiveInFrameShown() then
    local framLevel = GetInst("CommentSystemInterfaceNew"):GetArchiveInfoFrameLevel()
    GetInst("CommentSystemInterfaceNew"):SetArchiveCommentLevel(framLevel)
  else
    GetInst("CommentSystemInterfaceNew"):SetArchiveCommentLevel(2011)
  end
  CommentSystemInterfacePageReport.isOwn = self.model:GetArchiveOwner() == AccountManager:getUin() and 1 or 2
  self:RefreshAligType()
end

function MapCommentNewCtrl:ReqCommentInfoCb(cstatus)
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
    if param and param.scrollTop then
      if self.curPage == self.define.mountPage.ArchiveEx then
        self.view:ScrollToFirstPageList()
      end
    else
      GetInst("CommentSystemInterfaceNew"):ShowOrHideInput(false)
    end
  end
end

function MapCommentNewCtrl:Reset()
  self.super:Reset()
  self.model:ClearData()
  self.model:ClearSecondData()
  self:CommentListNumChange()
  self:SecondCommentNumChange()
  GetInst("CommentSystemServiceNew"):ClearData()
  self.firstMode = self.define.pullMode.Normal
  self.secondMode = self.define.pullMode.Normal
  local sortBt = self.view.root:getChildByPath("firstCommenTitle.sort")
  sortBt:setSelected(false)
  self.curOrder = CommentSystemInterface_Order.hot
  if self.mask and not tolua.isnull(self.mask) then
    self.mask:removeFromParent()
  end
  self.mask = nil
  if self.initlikeStateCall then
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, "INIT_LIKESTATE", self.initlikeStateCall)
  end
end

function MapCommentNewCtrl:FGUIHandleEvent(eventName)
end

function MapCommentNewCtrl:CurListNumChange()
  if self.isSecond then
    self:SecondCommentNumChange()
  else
    self:CommentListNumChange()
  end
end

function MapCommentNewCtrl:RefreshData(refreshCallback)
  local function callback()
    if refreshCallback then
      refreshCallback()
    elseif GetInst("MiniUIManager"):IsShown("MapCommentNew") then
      self:CommentListNumChange()
      self.view:MoveCommentListTop()
    end
  end
  
  self.model:RefreshData(self.curOrder, 0, callback)
end

function MapCommentNewCtrl:SendRefreshData(data, isSecond, index)
  self.model:SendAddData(data, isSecond, index)
  self:CommentListNumChange()
  self.view:MoveCommentListTop()
end

function MapCommentNewCtrl:PullFirstCommentData()
  local num = self.model:GetCommentNum()
  if num >= self.model:GetCommentTotal() then
    return
  end
  
  local function callback()
    self:CommentListNumChange()
  end
  
  self.model:RefreshData(self.curOrder, num + 1, callback)
end

function MapCommentNewCtrl:PullDownFirstCommentData()
  if self.firstMode == self.define.pullMode.Normal then
  else
    self:LocationPullDownFirstData()
  end
end

function MapCommentNewCtrl:PullUpFirstCommentData()
  if self.firstMode == self.define.pullMode.Normal then
    self:PullFirstCommentData()
  else
    self:LocationPullUpFirstData()
  end
end

function MapCommentNewCtrl:LocationPullDownFirstData()
  local data = self.model:GetFirstFirstData()
  if data then
    self:LocationRefreshData("up", data.id2)
  end
end

function MapCommentNewCtrl:LocationPullUpFirstData()
  local data = self.model:GetLastFirstData()
  if data then
    self:LocationRefreshData("down", data.id2)
  end
end

function MapCommentNewCtrl:LocationPullFirstData(id2)
  self:LocationRefreshData(nil, id2)
end

function MapCommentNewCtrl:LocationRefreshData(dir, id2)
  local desc = self.model:GetArchiveMapDesc()
  if not desc then
    return
  end
  local param = {}
  param.dir = dir
  param.id2 = id2
  param.id1 = self.model:GetArchiveWorldId()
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

function MapCommentNewCtrl:CommentListNumChange()
  if GetInst("MiniUIManager"):IsShown("MapCommentNew") then
    local num = self.model:GetCommentNum()
    self.view.firstPageList:setNumItems(num)
    self.view:SetCommentNum(self.model:GetCommentTotal())
    if num == 0 then
      self.listCon:setSelectedIndex(1)
    else
      self.listCon:setSelectedIndex(0)
    end
  end
end

function MapCommentNewCtrl:ChangeMount(page)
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

function MapCommentNewCtrl:MountToArchive()
  local ctrl = GetInst("MiniUIManager"):GetCtrl("MapCommentMainPageNew")
  if not ctrl then
    return
  end
  local listPosition = ctrl.view.list:getPosition()
  if ctrl.view.list:getChildIndex(self.view.root) < 0 then
    ctrl.view.list:addChild(self.view.root)
    self.view.root:setPosition(0, 460)
    local height = ctrl.view.list:getHeight()
    self.view.firstPageList:setHeight(513)
    ctrl.view.root:addChild(self.secondPage)
    self.secondPage:setPosition(listPosition.x, listPosition.y + 80)
    self.secondPage:setHeight(524)
    self.view.firstPageList:addRelation(ctrl.view.list, Top_Top_RelationType)
    self.view.firstPageList:addRelation(ctrl.view.list, Center_Center_RelationType)
    self.secondPage:addRelation(ctrl.view.root, Middle_Middle_RelationType)
    self.secondPage:addRelation(ctrl.view.root, Left_Left_RelationType, true)
    self:ShowFirstPage()
  end
  self.define.scence = 48
  CommentSystemInterfacePageReport.scence = 48
  CommentSystemInterfacePageReport.worldid = self.model:GetArchiveWorldId()
end

function MapCommentNewCtrl:MountToIndependent()
  local ctrl = GetInst("MiniUIManager"):GetCtrl("IndependentPageNew")
  if not ctrl then
    return
  end
  local height = ctrl.view.list:getHeight()
  if ctrl.view.list:getChildIndex(self.view.root) < 0 then
    ctrl.view.list:addChildAt(self.view.root, 0)
    self.view.root:setPosition(0, 0)
    self.view.root:addRelation(ctrl.view.list, Center_Center_RelationType)
    self.view.root:addRelation(ctrl.view.list, Size_RelationType)
    self.view.firstPageList:setHeight(513)
    self.view.firstPageList:addRelation(ctrl.view.list, Top_Top_RelationType)
    self.view.firstPageList:addRelation(ctrl.view.list, Center_Center_RelationType)
    ctrl.view.root:addChildAt(self.secondPage, 0)
    self.secondPage:setPosition(0, 0)
    self.secondPage:setHeight(564)
    self.secondPage:addRelation(ctrl.view.root, Middle_Middle_RelationType)
    self.secondPage:addRelation(ctrl.view.root, Left_Left_RelationType, true)
    self:ShowFirstPage()
  end
  self.define.scence = 416
  CommentSystemInterfacePageReport.scence = 416
  CommentSystemInterfacePageReport.worldid = self.model:GetArchiveWorldId()
end

function MapCommentNewCtrl:UnBindArchive()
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

function MapCommentNewCtrl:UnBindIndependent()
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

function MapCommentNewCtrl:CommentListRender(comp, idx, obj)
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

function MapCommentNewCtrl:AddCommentEventListenr(node)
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
    commentText = textNode:getChild("comment")
    reply = textNode:getChild("reply")
    if not uiEvent:hasGameEventListener(commentText, UIEventType_ClickLink) then
      GetInst("MiniUIEventDispatcher"):addEventListener(commentText, UIEventType_ClickLink, function(obj, context)
        standReportEvent(self.define.scence, "MINI_MAP_NEW_Comment", "PersonInformation", "click", {
          cid = self.model:GetArchiveWorldId(),
          standby1 = 2
        })
        self:LinkClick(context)
        context:stopPropagation()
        context:preventDefault()
      end)
    end
    if not uiEvent:hasGameEventListener(reply, UIEventType_Click) then
      GetInst("MiniUIEventDispatcher"):addEventListener(reply, UIEventType_Click, function(obj, context)
        standReportEvent(self.define.scence, "MINI_MAP_NEW_Comment", "PersonInformation", "click", {
          cid = self.model:GetArchiveWorldId(),
          standby1 = 2
        })
        self:NameClick(obj)
        context:stopPropagation()
      end)
    end
    if not uiEvent:hasGameEventListener(authorName, UIEventType_Click) then
      GetInst("MiniUIEventDispatcher"):addEventListener(authorName, UIEventType_Click, function(obj, context)
        standReportEvent(self.define.scence, "MINI_MAP_NEW_Comment", "PersonInformation", "click", {
          cid = self.model:GetArchiveWorldId(),
          standby1 = 2
        })
        self:NameClick(obj)
        context:stopPropagation()
      end)
    end
  end
end

function MapCommentNewCtrl:AddFirstLevelEventListen(firstLevel)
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
      standReportEvent(self.define.scence, "MINI_MAP_NEW_Comment", "PersonInformation", "click", {
        cid = self.model:GetArchiveWorldId(),
        standby1 = 1
      })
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
      standReportEvent(self.define.scence, "MINI_MAP_NEW_Comment", "PersonInformation", "click", {
        cid = self.model:GetArchiveWorldId(),
        standby1 = 2
      })
      self:LinkClick(context)
      context:stopPropagation()
      context:preventDefault()
    end)
  end
  local playerName = firstLevel:getChild("playerName")
  if not uiEvent:hasGameEventListener(playerName, UIEventType_Click) then
    GetInst("MiniUIEventDispatcher"):addEventListener(playerName, UIEventType_Click, function(obj, context)
      standReportEvent(self.define.scence, "MINI_MAP_NEW_Comment", "PersonInformation", "click", {
        cid = self.model:GetArchiveWorldId(),
        standby1 = 1
      })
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

function MapCommentNewCtrl:PlayerPictureFrameClick(obj)
  local node = obj:getParent()
  local index = node:getCustomData()
  local data = self:GetDataByIndex(index)
  local uin = data.uin
  local owid = self.model:GetArchiveWorldId()
  
  local function closeCallBack()
    local ctrl = GetInst("MiniUIManager"):GetCtrl("ArchiveInfoDetail")
    if ctrl then
      ctrl.view.root:setVisible(true)
    end
  end
  
  GetInst("CommentSystemInterfaceNew"):OpenPlayerCenter(uin, closeCallBack)
end

function MapCommentNewCtrl:SortBtClick(obj)
  standReportEvent(self.define.scence, "MINI_MAP_NEW_Comment", "OrderButton", "click", {
    cid = self.model:GetArchiveWorldId(),
    standby1 = self.curOrder == CommentSystemInterface_Order.time and 2 or 1
  })
  if self.isSecond then
    return
  end
  if obj:isSelected() then
    self:ChangeOrder(CommentSystemInterface_Order.time)
  else
    self:ChangeOrder(CommentSystemInterface_Order.hot)
  end
end

function MapCommentNewCtrl:WriteBtClick(obj)
  if self.isSecond then
    return
  end
  standReportEvent(self.define.scence, "MINI_MAP_NEW_Comment", "InputComment", "click", {
    cid = self.model:GetArchiveWorldId()
  })
  self:NotHaveEditClick()
end

function MapCommentNewCtrl:LinkClick(context)
  local data = context:getDataValue()
  data = tonumber(data)
  local owid = self.model:GetArchiveWorldId()
  
  local function closeCallBack()
    local ctrl = GetInst("MiniUIManager"):GetCtrl("ArchiveInfoDetail")
    if ctrl then
      ctrl.view.root:setVisible(true)
    end
  end
  
  GetInst("CommentSystemInterfaceNew"):OpenPlayerCenter(data, closeCallBack)
end

function MapCommentNewCtrl:NameClick(obj)
  local data = obj:getCustomData()
  data = tonumber(data)
  local owid = self.model:GetArchiveWorldId()
  
  local function closeCallBack()
    local ctrl = GetInst("MiniUIManager"):GetCtrl("ArchiveInfoDetail")
    if ctrl then
      ctrl.view.root:setVisible(true)
    end
  end
  
  GetInst("CommentSystemInterfaceNew"):OpenPlayerCenter(data, closeCallBack)
end

function MapCommentNewCtrl:FirstLevelLinkClick(obj)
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

function MapCommentNewCtrl:FirstLevelCommentClick(obj)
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
    GetInst("CommentSystemInterfaceNew"):ShowOrHideInput(true, CommentSystemInterface_InputMode.secondPageReply, param)
  else
    GetInst("CommentSystemInterfaceNew"):ShowOrHideInput(true, CommentSystemInterface_InputMode.firstReply, param)
  end
  if data and data.id3 and data.tuin and data.tname then
    standReportEvent(self.define.scence, "MINI_MAP_NEW_Comment", "ThirdCommentCard", "click", {
      cid = self.model:GetArchiveWorldId()
    })
  elseif data and data.id3 then
    standReportEvent(self.define.scence, "MINI_MAP_NEW_Comment", "SecondCommentCard", "click", {
      cid = self.model:GetArchiveWorldId()
    })
  else
    standReportEvent(self.define.scence, "MINI_MAP_NEW_Comment", "FirstCommentCard", "click", {
      cid = self.model:GetArchiveWorldId()
    })
  end
end

function MapCommentNewCtrl:GiveLikeClick(node)
  local grandParent = node:getParent():getParent()
  local index = grandParent:getCustomData()
  local data = self:GetDataByIndex(index)
  if data.status and data.status ~= 0 then
    ShowGameTipsWithoutFilter(GetS(1001030))
    return
  end
  local cancel = false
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
    cancel = false
    GetInst("CommentSystemServiceNew"):ReqGiveLikeOrBad(self.model:GetArchiveWorldId(), index, param, callBack)
  else
    cancel = true
    GetInst("CommentSystemServiceNew"):ReqCancelGiveLikeOrBad(self.model:GetArchiveWorldId(), index, param, callBack)
  end
  if not cancel then
    local data = self:GetDataByIndex(index)
    local val = self.model:GetArchiveOwner() == data.uin and 1 or 2
    if data.id3 and data.tuin and data.tname then
      standReportEvent(self.define.scence, "MINI_MAP_NEW_Comment", "ThirdCommentLike", "click", {
        cid = self.model:GetArchiveWorldId(),
        standby1 = val,
        standby2 = 1
      })
    elseif data.id3 then
      standReportEvent(self.define.scence, "MINI_MAP_NEW_Comment", "SecondCommentLike", "click", {
        cid = self.model:GetArchiveWorldId(),
        standby1 = val,
        standby2 = 1
      })
    else
      standReportEvent(self.define.scence, "MINI_MAP_NEW_Comment", "FirstCommentLike", "click", {
        cid = self.model:GetArchiveWorldId(),
        standby1 = val,
        standby2 = 1
      })
    end
  else
    local data = self:GetDataByIndex(index)
    local val = self.model:GetArchiveOwner() == data.uin and 1 or 2
    if data.id3 and data.tuin and data.tname then
      standReportEvent(self.define.scence, "MINI_MAP_NEW_Comment", "ThirdCommentLike", "click", {
        cid = self.model:GetArchiveWorldId(),
        standby1 = val,
        standby2 = 2
      })
    elseif data.id3 then
      standReportEvent(self.define.scence, "MINI_MAP_NEW_Comment", "SecondCommentLike", "click", {
        cid = self.model:GetArchiveWorldId(),
        standby1 = val,
        standby2 = 2
      })
    else
      standReportEvent(self.define.scence, "MINI_MAP_NEW_Comment", "FirstCommentLike", "click", {
        cid = self.model:GetArchiveWorldId(),
        standby1 = val,
        standby2 = 2
      })
    end
  end
end

function MapCommentNewCtrl:NotGiveLikeClick(node)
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
    GetInst("CommentSystemServiceNew"):ReqGiveLikeOrBad(self.model:GetArchiveWorldId(), index, param, callBack)
  else
    cacel = true
    GetInst("CommentSystemServiceNew"):ReqCancelGiveLikeOrBad(self.model:GetArchiveWorldId(), index, param, callBack)
  end
  if not cancel then
    local data = self:GetDataByIndex(index)
    if data.id3 and data.tuin and data.tname then
      standReportEvent(self.define.scence, "MINI_MAP_NEW_Comment", "ThirdCommentDislike", "click", {
        cid = self.model:GetArchiveWorldId()
      })
    elseif data.id3 then
      standReportEvent(self.define.scence, "MINI_MAP_NEW_Comment", "SecondCommentDislike", "click", {
        cid = self.model:GetArchiveWorldId()
      })
    else
      standReportEvent(self.define.scence, "MINI_MAP_NEW_Comment", "FirstCommentDislike", "click", {
        cid = self.model:GetArchiveWorldId()
      })
    end
  end
end

function MapCommentNewCtrl:CancelOrGiveLike(index, b)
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

function MapCommentNewCtrl:OrganizationGiveLikeParam(id3, isFirstComment)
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
    param.map = desc.worldname
    param.cuin = desc.realowneruin
    param.tuin = data2.uin
    param.id1 = self.model:GetArchiveWorldId()
    param.id2 = data.id2
    param.id3 = data2.id3
    param.name = AccountManager:getNickName()
    param.text = GetInst("CommentSystemInterfaceNew"):TailorText(data2.text, 1, 30)
  else
    param.map = desc.worldname
    param.cuin = desc.realowneruin
    param.tuin = data.uin
    param.id1 = self.model:GetArchiveWorldId()
    param.id2 = data.id2
    param.name = AccountManager:getNickName()
    param.text = GetInst("CommentSystemInterfaceNew"):TailorText(data.text, 1, 30)
  end
  return param
end

function MapCommentNewCtrl:OrganizationDeleteParam(id3, isFirstComment)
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
    param.map = desc.worldname
    param.cuin = desc.realowneruin
    param.id1 = self.model:GetArchiveWorldId()
    param.id2 = data.id2
    param.id3 = data2.id3
  else
    param.map = desc.worldname
    param.cuin = desc.realowneruin
    param.id1 = self.model:GetArchiveWorldId()
    param.id2 = data.id2
  end
  return param
end

function MapCommentNewCtrl:OrganizationStrickParam(id2)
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
  param.id1 = self.model:GetArchiveWorldId()
  param.id2 = data.id2
  return param
end

function MapCommentNewCtrl:OrganizationStrickParamSubmit(id2)
  local desc = self.model:GetArchiveMapDesc()
  if not desc then
    return
  end
  local param = {}
  param.cuin = desc.realowneruin
  param.map = desc.worldname
  param.id1 = self.model:GetArchiveWorldId()
  param.id2 = id2
  return param
end

function MapCommentNewCtrl:EllipsClick(obj)
  self.curEllips = obj:getParent():getCustomData()
  local data = self:GetDataByIndex(self.curEllips)
  if data.status and data.status ~= 0 then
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
        standReportEvent(self.define.scence, "MINI_MAP_NEW_Comment", "Top", "view", {
          cid = self.model:GetArchiveWorldId()
        })
      end
      standReportEvent(self.define.scence, "MINI_MAP_NEW_Comment", "Delete", "view", {
        cid = self.model:GetArchiveWorldId()
      })
    else
      if self.isSecond and not isSecondTopComment then
        self.tipsStyleCon:setSelectedIndex(1)
      else
        self.tipsStyleCon:setSelectedIndex(3)
        standReportEvent(self.define.scence, "MINI_MAP_NEW_Comment", "Top", "view", {
          cid = self.model:GetArchiveWorldId()
        })
      end
      standReportEvent(self.define.scence, "MINI_MAP_NEW_Comment", "Report", "view", {
        cid = self.model:GetArchiveWorldId()
      })
    end
  elseif data.uin == AccountManager:getUin() then
    self.tipsStyleCon:setSelectedIndex(2)
    standReportEvent(self.define.scence, "MINI_MAP_NEW_Comment", "Delete", "view", {
      cid = self.model:GetArchiveWorldId()
    })
  else
    self.tipsStyleCon:setSelectedIndex(1)
    standReportEvent(self.define.scence, "MINI_MAP_NEW_Comment", "Report", "view", {
      cid = self.model:GetArchiveWorldId()
    })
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
    GetInst("CommentSystemInterfaceNew"):ShowOrHideInput(true, CommentSystemInterface_InputMode.map)
  end
end

function MapCommentNewCtrl:StickOperation(stickId)
  local function hideMsgBox()
    GetInst("MINIUIMessageBox"):HideMessageBox()
  end
  
  local isCancel = self:HaveStrickComment()
  
  local function stickFunc(pushToTop)
    self:StickClick(nil, stickId, function(mRet)
      if not stickId then
        self.curEllips = -1
      end
      if mRet and mRet.ret == 0 then
        if not tolua.isnull(self.subTipsCon) then
          if not mRet.doStick then
            self.subTipsCon:setSelectedIndex(0)
            ShowGameTipsWithoutFilter(GetS(1001025))
          else
            self.subTipsCon:setSelectedIndex(1)
            ShowGameTipsWithoutFilter(GetS(1001016))
          end
        end
      elseif isCancel then
        ShowGameTipsWithoutFilter(GetS(1001026))
      else
        ShowGameTipsWithoutFilter(GetS(1001017))
      end
    end, pushToTop)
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
    stickFunc(isPushTop)
  end
end

function MapCommentNewCtrl:StickClick(node, submitId2, mCallback, isPushTop)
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
    if isPushTop then
      cancel = false
    end
  end
  local worldid = self.model:GetArchiveWorldId()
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
  
  if cancel then
    GetInst("CommentSystemServiceNew"):ReqCancelCommentStrick(worldid, param, callback)
  else
    GetInst("CommentSystemServiceNew"):ReqCommentStrick(worldid, param, callback)
  end
end

function MapCommentNewCtrl:HaveStrickComment()
  local data = self.model:GetCommentData(1)
  if data and data.top == 1 then
    return true
  end
  return false
end

function MapCommentNewCtrl:CurEllipsIsStrick()
  local data = self.model:GetCommentData(self.clickSecondTop and self.curClick or self.curEllips)
  if data and data.top == 1 then
    return true
  end
  return false
end

function MapCommentNewCtrl:InformClick(node)
  standReportEvent(self.define.scence, "MINI_MAP_NEW_Comment", "Report", "click", {
    cid = self.model:GetArchiveWorldId()
  })
  self:ReportBtnClicked()
end

function MapCommentNewCtrl:DeleteClick(node)
  standReportEvent(self.define.scence, "MINI_MAP_NEW_Comment", "Delete", "click", {
    cid = self.model:GetArchiveWorldId()
  })
  local secondTopClick = self.clickSecondTop
  if self.curEllips >= 0 then
    local function hideMsgBox()
      GetInst("MINIUIMessageBox"):HideMessageBox()
    end
    
    local function delCb()
      local curClick = secondTopClick and self.curClick or self.curEllips
      local param = self:OrganizationDeleteParam(curClick, secondTopClick)
      local worldid = self.model:GetArchiveWorldId()
      if self.isSecond and not secondTopClick then
        local function removeCallBack()
          self.model:RemoveSecondComment(curClick)
          
          self:SecondCommentNumChange()
        end
        
        GetInst("CommentSystemServiceNew"):ReqRemoveComment2(worldid, param, removeCallBack)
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
        
        GetInst("CommentSystemServiceNew"):ReqRemoveComment1(worldid, param, removeCallBack)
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

function MapCommentNewCtrl:NotHaveEditClick()
  GetInst("CommentSystemInterfaceNew"):SetCurInputMode(CommentSystemInterface_TipsMode.Sendmap)
  if self.model:GetCommentNum() <= 0 then
    standReportEvent(self.define.scence, "MINI_MAP_NEW_Comment", "FirstComment", "click", {
      cid = self.model:GetArchiveWorldId()
    })
  end
end

function MapCommentNewCtrl:AddComment(text, mode, callback, isPushConnoisseur)
  if mode == CommentSystemInterface_InputMode.first then
    self:AddFirstComment(text, callback, isPushConnoisseur)
  elseif mode == CommentSystemInterface_InputMode.secondPageReply then
    self:AddSecondComment(text, true, callback)
  elseif mode == CommentSystemInterface_InputMode.secondPage or mode == CommentSystemInterface_InputMode.firstReply then
    self:AddSecondComment(text, nil, callback)
  end
end

function MapCommentNewCtrl:GetInformUinStr()
  local uins = GetInst("CommentSystemInterfaceNew"):GetDisplayTextAndInformPlayer(false)
  if #uins < 0 then
    return
  end
  table.insert(uins, "")
  local str = table.concat(uins, "|")
  return str
end

function MapCommentNewCtrl:AddFirstComment(text, callback, isPushConnoisseur)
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

function MapCommentNewCtrl:AddSecondComment(text, isReply, callback)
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
    id1 = self.model:GetArchiveWorldId(),
    id2 = data.id2,
    name = AccountManager:getNickName()
  }
  param.at = self:GetInformUinStr()
  if isReply and self.isSecond then
    local inputParam = GetInst("CommentSystemInterfaceNew"):GetCurParam()
    if inputParam.uin == 0 then
    else
      param.tuin = inputParam.uin
      param.tname = inputParam.name
    end
  end
  self:ReqWriteSecondComment(self.model:GetArchiveWorldId(), param, callback)
end

function MapCommentNewCtrl:ReqWriteComment(text, comment, userCallback)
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
          if GetInst("CommentSystemInterfaceNew"):IsOpenPlayer() then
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
    
    GetInst("CommentSystemServiceNew"):ReqWriteComment1(self.model:GetArchiveWorldId(), text, comment, callback)
  end
end

function MapCommentNewCtrl:GenerateData(id2, text, uin, name, playtime, ldstate)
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

function MapCommentNewCtrl:GenerateSecondData(param, uin, id3)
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

function MapCommentNewCtrl:ReqWriteSecondComment(owid, param, userCallback)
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
  
  GetInst("CommentSystemServiceNew"):ReqWriteComment2(owid, param, callback)
end

function MapCommentNewCtrl:ChangeOrder(order)
  self.curOrder = order
  self.firstMode = self.define.pullMode.Normal
  self:RefreshData()
  self.curClick = -1
end

function MapCommentNewCtrl:ShowFirstPage()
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
    self:RefreshData()
    self.curClick = -1
  end
  GetInst("CommentSystemInterfaceNew"):ShowOrHideInput(true, CommentSystemInterface_InputMode.map)
  standReportEvent(self.define.scence, "MINI_MAP_NEW_Comment", "OrderButton", "view", {
    cid = self.model:GetArchiveWorldId(),
    standby1 = self.curOrder == CommentSystemInterface_Order.time and 2 or 1
  })
  standReportEvent(self.define.scence, "MINI_MAP_NEW_Comment", "FirstComment", "view", {
    cid = self.model:GetArchiveWorldId()
  })
end

function MapCommentNewCtrl:OnlySwitchToFirstPage()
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

function MapCommentNewCtrl:ShowSecondPage()
  if self.curPage == self.define.mountPage.ArchiveEx then
    local ctrl = GetInst("MiniUIManager"):GetCtrl("MapCommentMainPageNew")
    if not ctrl then
      return
    end
    ctrl.view.list:setVisible(false)
    self.secondPage:setVisible(true)
  elseif self.curPage == self.define.mountPage.Independent then
    self.view.root:setVisible(false)
    self.secondPage:setVisible(true)
  end
  self.isSecond = true
  GetInst("CommentSystemInterfaceNew"):ShowOrHideInput(true, CommentSystemInterface_InputMode.secondPage)
end

function MapCommentNewCtrl:FirstCommentIsTop()
  return self.firstMode ~= self.define.pullMode.Location or self.model:LocationFirstCommnentIsTop()
end

function MapCommentNewCtrl:SecondCommentIsTop()
  return self.secondMode ~= self.define.pullMode.Location or self.model:LocationSecondCommnentIsTop()
end

function MapCommentNewCtrl:getSecondListItemData(idx)
  local data = self.model:GetCommentData(self.curClick)
  if not data or not data.headInfo then
    return
  end
  return data.headInfo[idx]
end

function MapCommentNewCtrl:CommentSecondListRender(comp, idx, obj)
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

function MapCommentNewCtrl:InitSecondPage()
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

function MapCommentNewCtrl:AddSecondPageListComment()
  local node = self.secondPage
  local list = node:getChild("replyList")
  local num = list:getNumItems()
  list:setNumItems(num + 1)
  list:getScrollPane():scrollBottom()
end

function MapCommentNewCtrl:ReturnTitleClick()
  self:ShowFirstPage()
  GetInst("CommentSystemInterfaceNew"):ShowOrHideInput(true, CommentSystemInterface_InputMode.map)
end

function MapCommentNewCtrl:SecondCommentNumChange()
  if tolua.isnull(self.secondPage) then
    return
  end
  local node = self.secondPage
  local num = self.model:GetSecondCommentNum()
  if self:SecondCommentIsTop() then
    num = num + 1
  end
  local list = node:getChild("replyList")
  list:setNumItems(num)
end

function MapCommentNewCtrl:RefreshSecondData(id2, offset)
  local desc = self.model:GetArchiveMapDesc()
  if desc then
    local param = {
      id1 = self.model:GetArchiveWorldId(),
      id2 = id2,
      offset = offset
    }
    
    local function callback(ret)
      if ret ~= 0 then
      end
      self:SecondCommentNumChange()
      self:CommentListNumChange()
    end
    
    self.model:RefreshSecondData(self.model:GetArchiveWorldId(), param, callback)
  end
end

function MapCommentNewCtrl:SendSecondRefreshData(id2, data)
  local param = {
    id1 = self.model:GetArchiveWorldId(),
    id2 = id2
  }
  self.model:sendSecondAddData(param, data)
  self:SecondCommentNumChange()
  self:CommentListNumChange()
end

function MapCommentNewCtrl:PullDownSecondCommentData()
  if self.secondMode == self.define.pullMode.Normal then
  else
    self:LocationDownPullSecondData()
  end
end

function MapCommentNewCtrl:PullUpSecondCommentData()
  if self.secondMode == self.define.pullMode.Normal then
    self:NormalPullSecondCommentData()
  else
    self:LocationUpPullSecondData()
  end
end

function MapCommentNewCtrl:NormalPullSecondCommentData()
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

function MapCommentNewCtrl:LocationUpPullSecondData()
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

function MapCommentNewCtrl:LocationDownPullSecondData()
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

function MapCommentNewCtrl:LocationPullSecondData(id2, id3)
  self:LocationRefreshSecondData(nil, id2, id3)
end

function MapCommentNewCtrl:LocationRefreshSecondData(dir, id2, id3)
  local desc = self.model:GetArchiveMapDesc()
  if not desc then
    return
  end
  local param = {}
  param.id1 = self.model:GetArchiveWorldId()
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

function MapCommentNewCtrl:GetCurData()
  if self.isSecond then
    return self.model:GetSecondComment(self.curSecondClick)
  end
  return self.model:GetCommentData(self.curClick)
end

function MapCommentNewCtrl:GetDataByIndex(index)
  if self.isSecond then
    if index == 0 and self:SecondCommentIsTop() then
      return self.model:GetCommentData(self.curClick)
    else
      return self.model:GetSecondComment(index)
    end
  end
  return self.model:GetCommentData(index)
end

function MapCommentNewCtrl:ShowStateUI(state)
  if state == 2 or state == 4 then
    self.view:ShowCommentCloseUI(state)
  else
    self.view:ShowCommentOpenUI()
  end
end

function MapCommentNewCtrl:RefreshAligType()
  self.view:SetAligType(self.model:GetAligmentType())
  if self.secondPage and self.model:GetAligmentType() == 1 then
    local returnTitle = self.secondPage:getChild("returnTitle")
    if returnTitle and returnTitle:getController("cIntervalBg") then
      returnTitle:getController("cIntervalBg"):setSelectedIndex(1)
    end
  end
end

function MapCommentNewCtrl:ReportBtnClicked()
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
  else
    local data1 = self.model:GetCommentData(self.clickSecondTop and self.curClick or self.curEllips)
    comentMsg = data1.text
    id2 = data1.id2
  end
  InformControl:AddInformInfo(104, uin, nickname, wid, GetS(10517) .. "#c1ec832" .. GetS(10558), nil, id2, id3, comentMsg):Enqueue()
end

function MapCommentNewCtrl:GetClickedCommentData()
  if self.isSecond and self.curSecondClick ~= 0 then
    return self.model:GetSecondComment(self.curSecondClick)
  else
    return self.model:GetCommentData(self.curClick)
  end
end

function MapCommentNewCtrl:onLongClickCommentText(obj)
  if self.isSecond then
    self.curSecondClick = obj:getCustomData()
  else
    self.curClick = obj:getCustomData()
  end
  local data = self:GetClickedCommentData()
  local bCanTranslate = data and (not gFunc_if_str_need_translate or gFunc_if_str_need_translate(data.text))
  if bCanTranslate then
    if isAbroadEvn() then
      local isShown = data._transShow
      local isEmpty = not data._translation or data._translation == ""
      local cid = self.model:GetArchiveWorldId()
      standReportEvent(self.define.scence, "MINI_MAP_NEW_Comment", "Translate", "view", {
        cid = tostring(cid),
        standby1 = not (not isEmpty and isShown) and 1 or 2
      })
    end
    local newPos = obj:localToGlobal({
      x = obj:getWidth() / 2,
      y = obj:getHeight() / 2
    })
    local pos = self.maskFunction:globalToLocal(newPos)
    self.comment_function:setX(pos.x)
    self.comment_function:setY(pos.y)
    self.maskFunction:setVisible(true)
    local mode = GetInst("CommentSystemInterfaceNew"):GetCurMode()
    if mode == CommentSystemInterface_InputMode.secondPage or mode == CommentSystemInterface_InputMode.secondPageReply then
      GetInst("CommentSystemInterfaceNew"):ShowOrHideInput(true, CommentSystemInterface_InputMode.secondPage)
    else
      GetInst("CommentSystemInterfaceNew"):ShowOrHideInput(true, CommentSystemInterface_InputMode.first)
    end
  end
end

function MapCommentNewCtrl:onTranslateBtnClick(obj)
  local print = print
  self.maskFunction:setVisible(false)
  local data = self:GetClickedCommentData()
  if not data then
    print("no target comment to be translated")
    return
  end
  if isAbroadEvn() then
    local isShown = data._transShow
    local isEmpty = not data._translation or data._translation == ""
    local cid = self.model:GetArchiveWorldId()
    standReportEvent(self.define.scence, "MINI_MAP_NEW_Comment", "Translate", "click", {
      cid = tostring(cid),
      standby1 = not (not isEmpty and isShown) and 1 or 2
    })
  end
  if data._translation and data._translation ~= "" then
    data._transShow = not data._transShow
    self:CurListNumChange()
  else
    local worldId = self.model:GetArchiveWorldId()
    threadpool:work(function()
      data._translation = GetInst("CommentSystemServiceNew"):mapCommentTranslate(worldId, data.id2, data.id3)
      if data._translation and data._translation ~= "" then
        data._transShow = true
        local ctrl = GetInst("MiniUIManager"):GetCtrl("MapCommentNew")
        if ctrl then
          ctrl:CurListNumChange()
        end
      else
        ShowGameTips(GetS(2037), 3)
      end
    end)
  end
end
