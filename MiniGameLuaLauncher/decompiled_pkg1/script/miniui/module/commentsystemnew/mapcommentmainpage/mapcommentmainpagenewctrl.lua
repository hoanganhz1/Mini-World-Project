local MapCommentMainPageNewCtrl = Class("MapCommentMainPageNewCtrl", ClassList.UIBaseCtrl)

function MapCommentMainPageNewCtrl:Create(param)
  return ClassList.MapCommentMainPageNewCtrl.new(param)
end

function MapCommentMainPageNewCtrl:Init(param)
  self.super:Init(param)
  self.define.rollingPicInterval = 5
  self.define.rollingPicTime = 86400
  self.rollingPicSeq = 0
end

function MapCommentMainPageNewCtrl:Start()
  self.super:Start()
  self.view:Start()
  
  local function callBack(text, mode, need, userCallBack)
    self:CommentCallback(text, mode, need, userCallBack)
  end
  
  GetInst("CommentSystemInterfaceNew"):initCommentInput(self.view.input, callBack, self.InputCallBack)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.list, UIEventType_Scroll, function(obj, context)
    local scroll = obj:getScrollPane()
    local y = scroll:getScrollingPosY()
    self:ListScrollCallback(y, scroll:isBottomMost())
  end)
  local mapGather = self.view.image
  local btn
  for i = 1, 10 do
    btn = mapGather:getChild("n" .. i)
    GetInst("MiniUIEventDispatcher"):addEventListener(btn, UIEventType_Click, function(obj, context)
      local index = obj:getCustomData()
      self.view:PicScrollTo(index)
    end)
  end
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.imageList, UIEventType_Scroll, function(obj, context)
    local num = obj:getNumItems()
    if num <= 1 then
    else
      local scroll = obj:getScrollPane()
      local x = scroll:getScrollingPosX()
      x = x + 206
      x = 0 < x and x or 0
      local index = math.floor(x / 512) % num
      self.view:SetCurSelect(index)
    end
    self:ResetTimer()
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.imageList, "GList.itemRenderer", function(comp, idx, obj)
    self:PicRender(obj, idx)
    self:ResetTimer()
  end)
  self.view.imageList:setVirtual()
end

function MapCommentMainPageNewCtrl:Refresh()
  self.super:Refresh()
  self.view:ClearPic()
  self.view:SetPic(self.model:GetArchiveMapDesc(), self.model:GetMapService())
  self.view:SetDetails()
  self.view:ResetView()
  GetInst("CommentSystemInterfaceNew"):SetCurInput(self.view.input)
  self:MountCommentPage()
  self.view:SetCurSelect(0)
  self.model:SetCurSelect(0)
  if self.view.picNum > 1 then
    self.rollingPicSeq = threadpool:timer(self.define.rollingPicTime, self.define.rollingPicInterval, function()
      local index = self.model:GetCurSelect()
      index = index + 1
      if index >= self.view.picNum then
        index = index % self.view.picNum
      end
      self.view:PicScrollTo(index)
      self.model:SetCurSelect(index)
      self.view:SetCurSelect(index)
    end)
  end
  standReportEvent(48, "MINI_MAP_NEW_Comment", "-", "view")
end

function MapCommentMainPageNewCtrl:Reset()
  self.super:Reset()
  self:HideCommentPage()
  self.model:ClearParam()
  self.model:SetCurSelect(0)
  threadpool:kick(self.rollingPicSeq)
  self.rollingPicSeq = 0
end

function MapCommentMainPageNewCtrl:FGUIHandleEvent(eventName)
end

function MapCommentMainPageNewCtrl:ResetTimer()
  if self.rollingPicSeq > 0 then
    threadpool:reset(self.rollingPicSeq)
  end
end

function MapCommentMainPageNewCtrl:MountCommentPage()
  GetInst("MiniUIManager"):OpenUI("mapComment", "miniui/miniworld/commentSystemNew", "MapCommentNewAutoGen", {
    page = 1,
    ArchiveWorldDesc = self.model:GetArchiveMapDesc(),
    param = self.model:GetCommentParam()
  })
end

function MapCommentMainPageNewCtrl:HideCommentPage()
  GetInst("MiniUIManager"):CloseUI("MapCommentNewAutoGen")
end

function MapCommentMainPageNewCtrl:ListScrollCallback(y, isBottom)
  local inputMode = CommentSystemInterface_InputMode.first
  if 100 < y then
    local isCanShow = true
    local worldId = self.model:GetCurrWorldId()
    local cStatus = GetInst("CommentSystemServiceNew"):GetCommentStatus(worldId)
    if cStatus == 2 or cStatus == 4 then
      isCanShow = false
    end
    GetInst("CommentSystemInterfaceNew"):ShowOrHideInput(isCanShow, inputMode)
  else
    GetInst("CommentSystemInterfaceNew"):ShowOrHideInput(false, inputMode)
  end
end

function MapCommentMainPageNewCtrl:CommentCallback(text, mode, need, callbacl)
  local ctrl = GetInst("MiniUIManager"):GetCtrl("MapCommentNew")
  if not ctrl then
    return
  end
  ctrl:AddComment(text, mode, callbacl)
end

function MapCommentMainPageNewCtrl.InputCallBack()
end

function MapCommentMainPageNewCtrl:PicRender(obj, idx)
  obj = tolua.cast(obj, "miniui.GComponent")
  self.view:RenderPicItem(obj, idx + 1)
end

function MapCommentMainPageNewCtrl:GetAligType()
  return self.model:GetAligmentType()
end

function MapCommentMainPageNewCtrl:SetAligType(nType)
  self.view:SetAligType(nType)
end

function MapCommentMainPageNewCtrl:SetNodeVisible(bVisible)
  self.view:SetNodeVisible(bVisible)
end

function MapCommentMainPageNewCtrl:IsAvailable()
  return not tolua.isnull(self.view.root)
end
