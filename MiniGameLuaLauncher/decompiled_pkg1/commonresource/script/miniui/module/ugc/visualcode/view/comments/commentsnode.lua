local CommentsNode = Class("CommentsNode")

function CommentsNode:Init(param)
end

function CommentsNode:InitData(param)
  self.id = param.id
  self.typ = param.typ
  self.commentsParent = param.root
  if param.root == nil then
    local luaBlock = GetInst("VisualCodeCreater"):GetLuaNode(self.id)
    self.commentsParent = luaBlock and luaBlock:GetUiNode()
  end
  self.isPreview = param.isPreview
  self.blockType = param.blockType
end

function CommentsNode:loadCommentsFromDB(param)
  self:InitComments(param)
end

function CommentsNode:InitComments(param)
  if self.typ == VisualCodeDef.CommentsType.blockComments and not self.id then
    return
  end
  self.commentsNode = nil
  self:SwitchStatus({
    id = self.id,
    x = param.x,
    y = param.y,
    width = param.width,
    height = param.height,
    text = param.text,
    status = param.status
  })
end

function CommentsNode:AddComments(param)
  param = UgcDeepCopy(param)
  param.root = nil
  self:InitComments(param)
  if self.isPreview then
    return
  end
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  if self.typ == VisualCodeDef.CommentsType.blockComments then
    local vcBlock = MainWorkspace:GetBlockById(self.id)
    vcBlock:SetCommentsData(param)
  elseif self.typ == VisualCodeDef.CommentsType.globalComments then
    local blockParent = GetInst("CommentsCreator"):GetGlobalCommentsRoot().blockParent
    if blockParent then
      MainWorkspace:AddGlobalComments(param)
    end
  end
end

function CommentsNode:DelComments(param)
  if not self.id then
    return
  end
  if self.commentsNode then
    self.commentsNode:removeFromParent()
    self.commentsNode = nil
  end
  if self.isPreview then
    return
  end
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  if self.typ == VisualCodeDef.CommentsType.blockComments then
    local vcBlock = MainWorkspace:GetBlockById(self.id)
    vcBlock:SetCommentsData({})
    local luaBlock = GetInst("VisualCodeCreater"):GetLuaNode(self.id)
    luaBlock:SetCommentsInst(nil)
  elseif self.typ == VisualCodeDef.CommentsType.globalComments then
    MainWorkspace:RemoveGlobalComments(self.id)
  end
end

function CommentsNode:UpdateCommentsForward(param)
  local newData = param.newData
  local oldData = param.oldData
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  local vcBlock
  if param.typ == VisualCodeDef.CommentsType.blockComments then
    vcBlock = MainWorkspace:GetBlockById(self.id)
    if not vcBlock then
      return
    end
  end
  if oldData.status ~= newData.status then
    self:SwitchStatus(newData)
    if self.typ == VisualCodeDef.CommentsType.blockComments then
      vcBlock:SetCommentsData(newData)
    elseif self.typ == VisualCodeDef.CommentsType.globalComments then
      MainWorkspace:SetCommentsData(self.id, newData)
    end
    return
  end
  if self.commentsNode then
    self.commentsNode:setPosition(newData.x, newData.y)
    if self.typ == VisualCodeDef.CommentsType.blockComments then
      vcBlock:SetCommentsPosition(newData.x, newData.y)
      self:drawSegment2(newData)
    elseif self.typ == VisualCodeDef.CommentsType.globalComments then
      MainWorkspace:SetCommentsPosition(self.id, newData.x, newData.y)
    end
    self.commentsNode:setSize(newData.width, newData.height)
    if self.typ == VisualCodeDef.CommentsType.blockComments then
      vcBlock:SetCommentsSize(newData.width, newData.height)
    elseif self.typ == VisualCodeDef.CommentsType.globalComments then
      MainWorkspace:SetCommentsSize(self.id, newData.width, newData.height)
    end
  end
  if self.comments then
    self.comments:setText(newData.text or "")
    if self.typ == VisualCodeDef.CommentsType.blockComments then
      vcBlock:SetBlockComments(newData.text or "")
    elseif self.typ == VisualCodeDef.CommentsType.globalComments then
      MainWorkspace:SetGlobalComments(self.id, newData.text or "")
    end
  end
end

function CommentsNode:UpdateCommentsBack(param)
  local newData = param.newData
  local oldData = param.oldData
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  local vcBlock = MainWorkspace:GetBlockById(self.id)
  if oldData.status ~= newData.status then
    self:SwitchStatus(oldData)
    if self.typ == VisualCodeDef.CommentsType.blockComments then
      vcBlock:SetCommentsData(oldData)
    elseif self.typ == VisualCodeDef.CommentsType.globalComments then
      MainWorkspace:SetCommentsData(self.id, oldData)
    end
    return
  end
  if self.commentsNode then
    self.commentsNode:setPosition(oldData.x, oldData.y)
    if self.typ == VisualCodeDef.CommentsType.blockComments then
      vcBlock:SetCommentsPosition(oldData.x, oldData.y)
      self:drawSegment2(oldData)
    elseif self.typ == VisualCodeDef.CommentsType.globalComments then
      MainWorkspace:SetCommentsPosition(self.id, oldData.x, oldData.y)
    end
    self.commentsNode:setSize(oldData.width, oldData.height)
    if self.typ == VisualCodeDef.CommentsType.blockComments then
      vcBlock:SetCommentsSize(oldData.width, oldData.height)
    elseif self.typ == VisualCodeDef.CommentsType.globalComments then
      MainWorkspace:SetCommentsSize(self.id, oldData.width, oldData.height)
    end
  end
  if self.comments then
    self.comments:setText(oldData.text or "")
    if self.typ == VisualCodeDef.CommentsType.blockComments then
      vcBlock:SetBlockComments(oldData.text or "")
    elseif self.typ == VisualCodeDef.CommentsType.globalComments then
      MainWorkspace:SetGlobalComments(self.id, oldData.text or "")
    end
  end
end

function CommentsNode:makeUpdateCMD(param)
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  local vcBlock = MainWorkspace:GetBlockById(self.id)
  local data
  if self.typ == VisualCodeDef.CommentsType.blockComments then
    data = vcBlock:GetCommentsData(self.id)
  elseif self.typ == VisualCodeDef.CommentsType.globalComments then
    data = MainWorkspace:GetOneComments(self.id)
  end
  local oldData = UgcDeepCopy(data)
  local cmdData = {
    oldData = oldData,
    newData = param,
    id = self.id,
    typ = self.typ
  }
  local cmdMG = GetInst("VisualCodeCmdManager")
  local cmdList = cmdMG:NewCmdBranch()
  cmdList:AddAndExecteSubCmd(ClassList.VisualCodeCmdUpdateComments.new(cmdData))
  cmdList:Commit()
end

function CommentsNode:RegisterFguiIconEvent()
  if self.isPreview then
    return
  end
  FuiRegEventAutoRecycle(self.commentsNode, UIEventType_Click, cc.handler(self, function(this, context)
    local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
    local vcBlock = MainWorkspace:GetBlockById(this.id)
    local data
    if self.typ == VisualCodeDef.CommentsType.blockComments then
      data = vcBlock:GetCommentsData(this.id)
    elseif self.typ == VisualCodeDef.CommentsType.globalComments then
      data = MainWorkspace:GetOneComments(this.id)
    end
    local newData = UgcDeepCopy(data)
    if newData.status == VisualCodeDef.CommentsStatus.unfold then
      newData.status = VisualCodeDef.CommentsStatus.packup
    elseif newData.status == VisualCodeDef.CommentsStatus.packup then
      newData.status = VisualCodeDef.CommentsStatus.unfold
    end
    this:makeUpdateCMD(newData)
  end), 101)
  FuiRegEventAutoRecycle(self.commentsNode, UIEventType_TouchBegin, cc.handler(self, function(this, context)
    context:stopPropagation()
    context:captureTouch()
    this:OnTouchBeginByPackupStatus(context)
    this:TouchBeginDragComments(context)
  end), 101)
  FuiRegEventAutoRecycle(self.commentsNode, UIEventType_TouchMove, cc.handler(self, function(this, context)
    this:OnTouchMove(context)
  end), 101)
  FuiRegEventAutoRecycle(self.commentsNode, UIEventType_TouchEnd, cc.handler(self, function(this, context)
    this:TouchEndDragComments(context)
    this:OnTouchEnd(context)
  end), 101)
end

function CommentsNode:RegisterFguiNodeEvent()
  if self.isPreview then
    return
  end
  FuiRegEventAutoRecycle(self.comments, UIEventType_LostFocus, cc.handler(self, function(this, context)
    this:InputTextFinish(context)
  end), 101)
  FuiRegEventAutoRecycle(self.comments, UIEventType_TextChange, cc.handler(self, function(this, context)
  end), 101)
  FuiRegEventAutoRecycle(self.commentsArrow, UIEventType_Click, cc.handler(self, function(this, context)
    local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
    local vcBlock = MainWorkspace:GetBlockById(this.id)
    local data
    if self.typ == VisualCodeDef.CommentsType.blockComments then
      data = vcBlock:GetCommentsData(this.id)
    elseif self.typ == VisualCodeDef.CommentsType.globalComments then
      data = MainWorkspace:GetOneComments(this.id)
    end
    local newData = UgcDeepCopy(data)
    if newData.status == VisualCodeDef.CommentsStatus.unfold then
      newData.status = VisualCodeDef.CommentsStatus.packup
    elseif newData.status == VisualCodeDef.CommentsStatus.packup then
      newData.status = VisualCodeDef.CommentsStatus.unfold
    end
    this:makeUpdateCMD(newData)
  end), 101)
  FuiRegEventAutoRecycle(self.commentsNode, UIEventType_TouchBegin, cc.handler(self, function(this, context)
    context:captureTouch()
    this:OnTouchBeginMenu(context)
    this:OnTouchBeginByUnfoldStatus(context)
    this:TouchBeginDragComments(context)
  end), 101)
  FuiRegEventAutoRecycle(self.commentsNode, UIEventType_TouchMove, cc.handler(self, function(this, context)
    this:OnTouchMoveMenu(context)
    this:OnTouchMove(context)
  end), 101)
  FuiRegEventAutoRecycle(self.commentsNode, UIEventType_TouchEnd, cc.handler(self, function(this, context)
    this:OnTouchEndMenu(context)
    this:TouchEndDragComments(context)
    this:OnTouchEnd(context)
  end), 101)
  FuiRegEventAutoRecycle(self.comments, UIEventType_TouchBegin, cc.handler(self, function(this, context)
    context:stopPropagation()
    context:uncaptureTouch()
  end), 101)
  FuiRegEventAutoRecycle(self.commentsArrow, UIEventType_TouchBegin, cc.handler(self, function(this, context)
    context:stopPropagation()
    context:uncaptureTouch()
  end), 101)
end

function CommentsNode:SwitchStatus(param)
  if param.status ~= VisualCodeDef.CommentsStatus.unfold and param.status ~= VisualCodeDef.CommentsStatus.packup then
    return
  end
  if self.commentsNode then
    self.commentsNode:removeFromParent()
    self.commentsBackGround = nil
    self.comments = nil
  end
  local urls = {
    [VisualCodeDef.CommentsType.blockComments] = "ui://ugc_visualcode/blockComments",
    [VisualCodeDef.CommentsType.globalComments] = "ui://ugc_visualcode/globalComments"
  }
  if param.status == VisualCodeDef.CommentsStatus.packup then
    self.commentsNode = UIPackage:createObject("ugc_visualcode", "commentsIcon")
    self.commentsIcon = self.commentsNode:getChild("icon")
    self.commentsIcon:setURL(urls[self.typ])
    self.commentsNode:setPosition(param.x, param.y)
    self.commentsParent:addChild(self.commentsNode)
    self:RegisterFguiIconEvent()
  end
  if param.status == VisualCodeDef.CommentsStatus.unfold then
    self.commentsNode = UIPackage:createObject("ugc_visualcode", "comments")
    self.commentsBackGround = self.commentsNode:getChild("bg")
    self.commentsTitle = self.commentsNode:getChild("title")
    self.commentsArrow = self.commentsNode:getChild("arrow")
    self.comments = self.commentsNode:getChild("comments")
    self.commentsTouch = self.commentsNode:getChild("touch")
    if self.isPreview then
      self.comments:setTouchable(false)
    end
    self.commentsNode:setSize(param.width, param.height)
    self.commentsNode:setPosition(param.x or 0, param.y or 0)
    self.comments:setText(param.text or "")
    if self.typ == VisualCodeDef.CommentsType.blockComments then
      self.commentsParent:addChild(self.commentsNode)
      self.commentsTitle:setText(GetS(300266))
    elseif self.typ == VisualCodeDef.CommentsType.globalComments then
      self.commentsParent:addChild(self.commentsNode)
      self.commentsTitle:setText(GetS(300267))
    end
    self:RegisterFguiNodeEvent()
  end
  if self.typ == VisualCodeDef.CommentsType.blockComments then
    self.commentsNode:addRelation(self.commentsParent, Left_Left_RelationType)
    self.segment = nil
    self:drawSegment2(param)
    self.commentsNode:setName("commentsNode")
  end
  self.commentsNode.commentsScript = self
end

function CommentsNode:InputTextFinish(context)
  context:stopPropagation()
  local text = self.comments:getText()
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  local vcBlock = MainWorkspace:GetBlockById(self.id)
  local data
  if self.typ == VisualCodeDef.CommentsType.blockComments then
    data = vcBlock:GetCommentsData(self.id)
  elseif self.typ == VisualCodeDef.CommentsType.globalComments then
    data = MainWorkspace:GetOneComments(self.id)
  end
  local oldData = UgcDeepCopy(data)
  oldData.text = DefMgr:filterString(text or "", false)
  self:makeUpdateCMD(oldData)
end

function CommentsNode:InputTextChange(context)
  context:stopPropagation()
  local text = self.comments:getText()
  text = DefMgr:filterString(text or "", false)
  self.comments:setText(text)
end

local LimitTouchOffset = 32

function CommentsNode:isTouchMoveArea(context)
  local pos = self.commentsNode:getPosition()
  local size = self.commentsTouch:getSize()
  local touchPos = context:getInput():getPosition()
  local localPos = self.commentsBackGround:globalToLocal(touchPos)
  return localPos.y > 0 and localPos.y < LimitTouchOffset
end

function CommentsNode:CheckInDeleteRange(touchPos)
  if self.typ == VisualCodeDef.CommentsType.globalComments then
    local param = {show = true, gPos = touchPos}
    GetInst("CommentsCreator"):Dispatcher(VisualCodeDef.msg.DRAG_COMMENTS_MOVING, param)
  end
end

function CommentsNode:CheckInDeleteRangeAndClear()
  if self.typ == VisualCodeDef.CommentsType.globalComments then
    local deletePosX = GetInst("CommentsCreator"):GetDeleteRangeX()
    if deletePosX and deletePosX < self.lastTouchGPos.x then
      GetInst("CommentsCreator"):Dispatcher(VisualCodeDef.msg.MENU_BTN_DELETE_COMMENTS, {
        id = self.id,
        typ = self.typ
      })
      return true
    end
  end
  return false
end

function CommentsNode:ChangeParent(newParent)
  if self.typ ~= VisualCodeDef.CommentsType.globalComments then
    return
  end
  if self.commentsNode:getParent() then
    self.commentsNode:retain()
    self.commentsNode:removeFromParent()
    newParent:addChild(self.commentsNode)
    self.commentsNode:release()
  else
    newParent:addChild(self.commentsNode)
  end
end

function CommentsNode:adjustGlobalCommentsPos(x, y)
  local size
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  if self.typ == VisualCodeDef.CommentsType.blockComments then
    local vcBlock = MainWorkspace:GetBlockById(self.id)
    if vcBlock:GetCommentsStatus(self.id) == VisualCodeDef.CommentsStatus.unfold then
      size = self.commentsNode:getSize()
    elseif vcBlock:GetCommentsStatus(self.id) == VisualCodeDef.CommentsStatus.packup then
      size = self.commentsIcon:getSize()
    end
  elseif self.typ == VisualCodeDef.CommentsType.globalComments then
    if MainWorkspace:GetCommentsStatus(self.id) == VisualCodeDef.CommentsStatus.unfold then
      size = self.commentsNode:getSize()
    elseif MainWorkspace:GetCommentsStatus(self.id) == VisualCodeDef.CommentsStatus.packup then
      size = self.commentsIcon:getSize()
    end
  end
  local localPos = self.commentsNode:getPosition()
  local p1 = self.commentsNode:localToGlobal({x = 0, y = 0})
  local p2 = self.commentsNode:localToGlobal({
    x = size.width,
    y = size.height
  })
  local screenSize = GetInst("VisualCodeInterface"):GetBaseSize()
  local scale = GetInst("VisualCodeInterface"):GetScale()
  if p1.x < 0 then
    localPos.x = localPos.x + math.abs(p1.x) / scale
  end
  if 0 > p1.y then
    localPos.y = localPos.y + math.abs(p1.y) / scale
  end
  if p2.x > screenSize.width then
    localPos.x = localPos.x - math.abs(p2.x - screenSize.width) / scale
  end
  if p2.y > screenSize.height then
    localPos.y = localPos.y - math.abs(p2.y - screenSize.height) / scale
  end
  return localPos
end

function CommentsNode:TouchBeginDragComments(context)
  if self.typ ~= VisualCodeDef.CommentsType.globalComments then
    return
  end
  if self.activateScale then
    return
  end
  local parents = GetInst("CommentsCreator"):GetGlobalCommentsRoot()
  if not parents.touchParent or not parents.blockParent then
    return
  end
  local touchPos = context:getInput():getPosition()
  local scale = GetInst("VisualCodeInterface"):GetScale()
  if not scale then
    return
  end
  self.touchId = context:getInput():getTouchId()
  local offsetPos = self.commentsNode:globalToLocal({
    x = touchPos.x,
    y = touchPos.y
  })
  self:ChangeParent(parents.touchParent)
  self.commentsNode:setScale(scale, scale)
  local pos = parents.touchParent:globalToLocal({
    x = touchPos.x,
    y = touchPos.y
  })
  self.commentsNode:setPosition(pos.x - offsetPos.x * scale, pos.y - offsetPos.y * scale)
end

function CommentsNode:TouchEndDragComments(context)
  if self.typ ~= VisualCodeDef.CommentsType.globalComments then
    return
  end
  if self.activateScale then
    return
  end
  local touchPos = context:getInput():getPosition()
  local parents = GetInst("CommentsCreator"):GetGlobalCommentsRoot()
  if not parents.touchParent or not parents.blockParent then
    return
  end
  if not self.touchId or context:getInput():getTouchId() ~= self.touchId then
    return
  end
  local oldPos = self.commentsNode:getPosition()
  local gPos = parents.touchParent:localToGlobal(oldPos)
  local newPos = parents.blockParent:globalToLocal(gPos)
  self:ChangeParent(parents.blockParent)
  self.commentsNode:setPosition(newPos.x, newPos.y)
  self.commentsNode:setScale(1, 1)
  self.touchId = nil
end

function CommentsNode:OnTouchBeginByUnfoldStatus(context)
  context:stopPropagation()
  self.activateMove = false
  self.activateScale = false
  local pos = self.commentsNode:getPosition()
  local size = self.commentsTouch:getSize()
  local touchPos = context:getInput():getPosition()
  local localPos = self.commentsBackGround:globalToLocal(touchPos)
  
  local function isTouchScaleArea()
    local xOK = localPos.x > size.width - LimitTouchOffset and localPos.x < size.width
    local yOk = localPos.y > size.height - LimitTouchOffset and localPos.y < size.height
    if xOK and yOk then
      return true
    end
    return false
  end
  
  if self:isTouchMoveArea(context) then
    self.activateMove = true
  end
  if isTouchScaleArea() then
    self.activateScale = true
  end
  self.lastTouchGPos = deep_copy_table(touchPos)
  local parents = GetInst("CommentsCreator"):GetGlobalCommentsRoot()
  if parents.touchParent and parents.blockParent then
    touchPos = parents.touchParent:globalToLocal(touchPos)
  end
  self.lastTouchPos = touchPos
end

function CommentsNode:OnTouchBeginByPackupStatus(context)
  self.activateMove = true
  local gPos = context:getInput():getPosition()
  self.lastTouchGPos = deep_copy_table(gPos)
  local parents = GetInst("CommentsCreator"):GetGlobalCommentsRoot()
  if parents.touchParent and parents.blockParent then
    gPos = parents.touchParent:globalToLocal(gPos)
  end
  self.lastTouchPos = gPos
end

function CommentsNode:OnTouchMove(context)
  context:stopPropagation()
  local scale = GetInst("VisualCodeInterface"):GetScale()
  if self.typ == VisualCodeDef.CommentsType.globalComments then
    scale = 1
  end
  local gPos = context:getInput():getPosition()
  local touchPos = gPos
  self.lastTouchGPos = deep_copy_table(gPos)
  local parents = GetInst("CommentsCreator"):GetGlobalCommentsRoot()
  if parents.touchParent and parents.blockParent then
    touchPos = parents.touchParent:globalToLocal(touchPos)
  end
  local deltaX = (self.lastTouchPos.x - touchPos.x) / scale
  local deltaY = (self.lastTouchPos.y - touchPos.y) / scale
  self.lastTouchPos = touchPos
  if self.activateMove then
    local pos = self.commentsNode:getPosition()
    local x = pos.x - deltaX
    local y = pos.y - deltaY
    self.commentsNode:setPosition(x, y)
    self:drawSegment2({x = x, y = y})
    self:CheckInDeleteRange(gPos)
    return
  end
  if self.activateScale then
    local size = self.commentsNode:getSize()
    local width = size.width - deltaX / scale
    local height = size.height - deltaY / scale
    if width < 160 then
      width = 160
    end
    if height < 160 then
      height = 160
    end
    self.commentsNode:setSize(width, height)
    return
  end
end

function CommentsNode:OnTouchEnd(context)
  context:stopPropagation()
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  local vcBlock = MainWorkspace:GetBlockById(self.id)
  local data
  if self.typ == VisualCodeDef.CommentsType.blockComments then
    data = vcBlock:GetCommentsData(self.id)
  elseif self.typ == VisualCodeDef.CommentsType.globalComments then
    data = MainWorkspace:GetOneComments(self.id)
    GetInst("CommentsCreator"):Dispatcher(VisualCodeDef.msg.DRAG_COMMENTS_MOVING, {show = false})
  end
  local oldData = UgcDeepCopy(data)
  if self.activateScale then
    self.activateScale = false
    local size = self.commentsNode:getSize()
    if math.abs(size.width - data.width) < 30 and 30 > math.abs(size.height - data.height) then
      return
    end
    oldData.width = size.width
    oldData.height = size.height
    self:makeUpdateCMD(oldData)
  end
  if self.activateMove then
    self.activateMove = false
    if not self:CheckInDeleteRangeAndClear() then
      local pos = self.commentsNode:getPosition()
      if 30 > math.abs(pos.x - data.x) and 30 > math.abs(pos.y - data.y) then
        return
      end
      oldData.x = pos.x
      oldData.y = pos.y
      self:makeUpdateCMD(oldData)
    end
  end
  GetInst("CommentsCreator"):Dispatcher(VisualCodeDef.msg.SYNC_COMMENTS_RECT)
end

function CommentsNode:UnRegisterTouchBeginUpdate()
  if self.touchBeiginUpdateHandle then
    GetInst("MiniUIScheduler"):unreg(self.touchBeiginUpdateHandle)
  end
  self.touchBeiginUpdateHandle = nil
end

function CommentsNode:RegisterTouchBeginUpdate(gPos, id, typ)
  self:UnRegisterTouchBeginUpdate()
  local dtime = 0
  self.touchBeiginUpdateHandle = GetInst("MiniUIScheduler"):regGloabel(function()
    dtime = dtime + 0.1
    if 0.6 < dtime then
      self:UnRegisterTouchBeginUpdate()
      GetClientInfo():vibrate(20)
      GetInst("CommentsCreator"):Dispatcher(VisualCodeDef.msg.SHOW_COMMENTS_MENU, {
        pos = gPos,
        id = id,
        typ = typ
      })
    end
  end, 0.1, -1, 0.1, false)
end

function CommentsNode:OnTouchBeginMenu(context)
  if not self:isTouchMoveArea(context) then
    return
  end
  GetInst("CommentsCreator"):Dispatcher(VisualCodeDef.msg.CLOSE_COMMENTS_MENU)
  context:captureTouch()
  local gPos = context:getInput():getPosition()
  self.touchBeginPos = gPos
  self.isRightClick = false
  if GetInst("VisualCodeInterface"):GetMouseIsRightButton(context) then
    self.isRightClick = true
  elseif not GetClientInfo():isPC() then
    self.touchMenuId = context:getInput():getTouchId()
    self:RegisterTouchBeginUpdate(gPos, self.id, self.typ)
  end
end

function CommentsNode:OnTouchMoveMenu(context)
  if GetClientInfo():isPC() then
    return
  end
  if not self.touchBeginPos then
    return
  end
  local touchId = context:getInput():getTouchId()
  if not self.touchMenuId or self.touchMenuId ~= touchId then
    return
  end
  local newPos = context:getInput():getPosition()
  local deltaY = math.abs(newPos.y - self.touchBeginPos.y)
  local deltaX = math.abs(newPos.x - self.touchBeginPos.x)
  if 30 < deltaY or 30 < deltaX then
    self:UnRegisterTouchBeginUpdate()
  end
end

function CommentsNode:OnTouchEndMenu(context)
  if not self:isTouchMoveArea(context) then
    return
  end
  self:UnRegisterTouchBeginUpdate()
  if self.isRightClick then
    GetInst("CommentsCreator"):Dispatcher(VisualCodeDef.msg.SHOW_COMMENTS_MENU, {
      typ = self.typ,
      id = self.id,
      pos = self.touchBeginPos
    })
  end
  self.touchMenuId = nil
  self.touchBeginPos = nil
  self.isRightClick = false
end

local function getAngle(p1, p2)
  local p = {}
  p.x = p2.x - p1.x
  p.y = p2.y - p1.y
  return math.atan2(p.y, p.x) * 180 / math.pi
end

function CommentsNode:drawSegment2(param)
  if self.typ ~= VisualCodeDef.CommentsType.blockComments then
    return
  end
  if self.segment then
    self.segment:removeFromParent()
  end
  local pos = {
    x = param.x,
    y = param.y
  }
  local commentsSize = self.commentsNode:getSize()
  local blockSize = self.commentsParent:getSize()
  local leftOffsetX = 0
  if self.blockType == VSBlockType.Condition or self.blockType == VSBlockType.ConditionElse then
    local luaBlock = GetInst("VisualCodeCreater"):GetLuaNode(self.id)
    if luaBlock and luaBlock.GetBranchTopWidth then
      blockSize.width = luaBlock:GetBranchTopWidth(1, true)
    end
  elseif self.blockType == VSBlockType.TriggerBlock then
    blockSize.width = 142
  elseif self.blockType == VSBlockType.Boolean then
    blockSize.width = blockSize.width - 16
    leftOffsetX = 16
  end
  local from = {x = 8, y = 16}
  local to = {
    x = -(pos.x - blockSize.width),
    y = from.y + pos.y
  }
  local angle = getAngle(from, to)
  if -60 < angle and angle < 60 then
    to = {
      x = -(pos.x - leftOffsetX),
      y = from.y + pos.y
    }
    angle = getAngle(from, to)
    self.isReversal = true
  else
    self.isReversal = false
  end
  local vec = {
    x = to.x - from.x,
    y = to.y - from.y
  }
  local length = math.sqrt(vec.x * vec.x + vec.y * vec.y)
  self.segment = UIPackage:createObject("ugc_visualcode", "commentsSegmention")
  self.segment:setPosition(from.x, from.y)
  local segmention = self.segment:getChild("node")
  segmention:setSize(length, 2)
  segmention:setRotation(-angle)
  self.commentsNode:addChild(self.segment)
end

function CommentsNode:OnRefresh(width, height, deltaW, deltaH)
  if self.isPreview then
    return
  end
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  local vcBlock = MainWorkspace:GetBlockById(self.id)
  local pos = vcBlock:GetCommentsPosition()
  if not self.isReversal then
    pos.x = pos.x + deltaW
    self.commentsNode:setPosition(pos.x, pos.y)
    vcBlock:SetCommentsPosition(pos.x, pos.y)
  end
end

function CommentsNode:GetCommentsRect()
  if self.commentsNode then
    local pos = self.commentsNode:getPosition()
    local size = self.commentsNode:getSize()
    return {
      [1] = {
        x = pos.x,
        y = pos.y
      },
      [2] = {
        x = pos.x + size.width,
        y = pos.y + size.height
      }
    }
  end
end

function CommentsNode:LocalToGlobal(pos)
  if self.commentsNode and pos then
    return self.commentsNode:getParent():localToGlobal(pos)
  end
end
