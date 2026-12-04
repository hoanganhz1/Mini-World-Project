local MapCommentMainPageCtrl = Class("MapCommentMainPageCtrl", ClassList.UIBaseCtrl)

function MapCommentMainPageCtrl:Create(param)
  return ClassList.MapCommentMainPageCtrl.new(param)
end

function MapCommentMainPageCtrl:Init(param)
  self.super:Init(param)
  self.define.rollingPicInterval = 5
  self.define.rollingPicTime = 86400
  self.rollingPicSeq = 0
end

function MapCommentMainPageCtrl:Start()
  self.super:Start()
  self.view:Start()
  
  local function callBack(text, mode, need, userCallBack)
    self:CommentCallback(text, mode, need, userCallBack)
  end
  
  GetInst("CommentSystemInterface"):initCommentInput(self.view.input, callBack, self.InputCallBack)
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

function MapCommentMainPageCtrl:Refresh()
  self.super:Refresh()
  self.view:ClearPic()
  self.view:SetPic(self.model:GetArchiveMapDesc(), self.model:GetMapService())
  self.view:SetDetails()
  self.view:ResetView()
  GetInst("CommentSystemInterface"):SetCurInput(self.view.input)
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

function MapCommentMainPageCtrl:Reset()
  self.super:Reset()
  self:HideCommentPage()
  self.model:ClearParam()
  self.model:SetCurSelect(0)
  threadpool:kick(self.rollingPicSeq)
  self.rollingPicSeq = 0
end

function MapCommentMainPageCtrl:FGUIHandleEvent(eventName)
end

function MapCommentMainPageCtrl:ResetTimer()
  if self.rollingPicSeq > 0 then
    threadpool:reset(self.rollingPicSeq)
  end
end

function MapCommentMainPageCtrl:MountCommentPage()
  GetInst("MiniUIManager"):OpenUI("mapComment", "miniui/miniworld/commentSystem", "MapCommentAutoGen", {
    page = 1,
    ArchiveWorldDesc = self.model:GetArchiveMapDesc(),
    param = self.model:GetCommentParam()
  })
end

function MapCommentMainPageCtrl:HideCommentPage()
  GetInst("MiniUIManager"):CloseUI("MapCommentAutoGen")
end

function MapCommentMainPageCtrl:ListScrollCallback(y, isBottom)
  local inputMode = CommentSystemInterface_InputMode.first
  if 100 < y then
    local isCanShow = true
    local worldId = self.model:GetCurrWorldId()
    local cStatus = GetInst("CommentSystemService"):GetCommentStatus(worldId)
    if cStatus == 2 or cStatus == 4 then
      isCanShow = false
    end
    GetInst("CommentSystemInterface"):ShowOrHideInput(isCanShow, inputMode)
  else
    GetInst("CommentSystemInterface"):ShowOrHideInput(false, inputMode)
  end
end

function MapCommentMainPageCtrl:CommentCallback(text, mode, need, callbacl)
  local ctrl = GetInst("MiniUIManager"):GetCtrl("MapComment")
  if not ctrl then
    return
  end
  ctrl:AddComment(text, mode, callbacl)
end

function MapCommentMainPageCtrl.InputCallBack()
end

function MapCommentMainPageCtrl:PicRender(obj, idx)
  obj = tolua.cast(obj, "miniui.GComponent")
  self.view:RenderPicItem(obj, idx + 1)
end
