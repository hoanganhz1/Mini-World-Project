local thumbupFromCtrl = Class("thumbupFromCtrl", ClassList.UIBaseCtrl)

function thumbupFromCtrl:Create(param)
  return ClassList.thumbupFromCtrl.new(param)
end

function thumbupFromCtrl:Init(param)
  self.super:Init(param)
  self.clickTime = 1
  self.closeTime = 10
  self.isClick = false
end

function thumbupFromCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self:RegEvent()
  self.view:SetValue(self.model:GetMapInfo(), self.model:GetMapName(), self.model:GetLikeCount(), self.model:GetDisLikeCount(), self.model:GetIsPc(), self.model:GetIsLocal())
  self:Report("-", "view")
end

function thumbupFromCtrl:RegEvent()
  if not self.schedulerKey then
    self.schedulerKey = GetInst("MiniUIScheduler"):regGloabel(function()
      self:TimeUpdate()
    end, 1, 20, nil, false)
  end
  self.cancelLikeCall = SandboxLua.eventDispatcher:SubscribeEvent(nil, "CANCEL_LIKE", function(context)
    local paramData = context:GetParamData()
    self:CancelLikeMap(paramData.like_count, paramData.dislike_count)
  end)
  self.addDislikeCall = SandboxLua.eventDispatcher:SubscribeEvent(nil, "ADD_DISLIKE", function(context)
    local paramData = context:GetParamData()
    self:AddDislikeMap(paramData.like_count, paramData.dislike_count)
  end)
  self.cancelDislikeCall = SandboxLua.eventDispatcher:SubscribeEvent(nil, "CANCEL_DISLIKE", function(context)
    local paramData = context:GetParamData()
    self:CancelDislikeMap(paramData.like_count, paramData.dislike_count)
  end)
  self.initlikeStateCall = SandboxLua.eventDispatcher:SubscribeEvent(nil, "INIT_LIKESTATE", function(context)
    local paramData = context:GetParamData()
    self:InitArchiveInfoLikeBtnIconState(paramData.like, paramData.dislike)
  end)
  self.addLikeCall = SandboxLua.eventDispatcher:SubscribeEvent(nil, "ADD_LIKE", function(context)
    local paramData = context:GetParamData()
    self:AddLikeMap(paramData.like_count, paramData.dislike_count)
  end)
  if self.model:GetIsPc() and not self.model:GetIsLocal() then
    self.keyKeysDown = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.root:getRoot(), UIEventType_KeyDown, function(obj, context)
      if self.view then
        self:KeyDown(obj, context)
      end
    end)
    self.keyKeysUp = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.root:getRoot(), UIEventType_KeyUp, function(obj, context)
      if self.view then
        self:KeyUp(obj, context)
      end
    end)
  end
end

function thumbupFromCtrl:Refresh()
  self.super:Refresh()
  if ClientCurGame and ClientCurGame.setOperateUI then
    ClientCurGame:setOperateUI(false)
  end
end

function thumbupFromCtrl:Reset()
  self.super:Reset()
end

function thumbupFromCtrl:Remove()
  self.super:Reset()
  self:RemoveEvent()
end

function thumbupFromCtrl:RemoveEvent()
  if self.keyKeysDown then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.root:getRoot(), self.keyKeysDown)
  end
  if self.keyKeysUp then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.root:getRoot(), self.keyKeysUp)
  end
  if self.cancelLikeCall then
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, "CANCEL_LIKE", self.cancelLikeCall)
  end
  if self.addDislikeCall then
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, "ADD_DISLIKE", self.addDislikeCall)
  end
  if self.cancelDislikeCall then
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, "CANCEL_DISLIKE", self.cancelDislikeCall)
  end
  if self.initlikeStateCall then
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, "INIT_LIKESTATE", self.initlikeStateCall)
  end
  if self.addLikeCall then
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, "ADD_LIKE", self.addLikeCall)
  end
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    self.schedulerKey = nil
  end
end

function thumbupFromCtrl:FGUIHandleEvent(eventName)
end

function thumbupFromCtrl:LikeClick(obj, context)
  self:Report("Like", "click")
  self.isClick = true
  local CurArchiveMap = self.model:GetMapInfo()
  local cid = CurArchiveMap and CurArchiveMap.owid and tostring(CurArchiveMap.owid) or 0
  if CurArchiveMap and not self.model:GetLike() then
    if not self.model:GetDislike() then
      ReqAddLikeMap(CurArchiveMap)
    else
      ReqAddLikeMap(CurArchiveMap)
    end
  else
  end
end

function thumbupFromCtrl:NlikeClick(obj, context)
  self:Report("Dislike", "click")
  self.isClick = true
  local CurArchiveMap = self.model:GetMapInfo()
  local cid = CurArchiveMap and CurArchiveMap.owid and tostring(CurArchiveMap.owid) or 0
  if CurArchiveMap and not self.model:GetDislike() then
    if not self.model:GetLike() then
      ReqAddDislikeMap(CurArchiveMap)
    else
      ReqAddDislikeMap(CurArchiveMap)
    end
  else
  end
end

function thumbupFromCtrl:AddLikeMap(like_count, dislike_count)
  self.view:AddLikeMap(like_count, dislike_count)
  self.model:SetLike(true)
  if self.model:GetDislike() then
    self.view:CancelDislikeMap(like_count, dislike_count)
    self.model:SetDislike(false)
  end
end

function thumbupFromCtrl:CancelLikeMap(like_count, dislike_count)
  self.view:CancelLikeMap(like_count, dislike_count)
  self.model:SetLike(false)
end

function thumbupFromCtrl:AddDislikeMap(like_count, dislike_count)
  self.view:AddDislikeMap(like_count, dislike_count)
  self.model:SetDislike(true)
  if self.model:GetLike() then
    self.view:CancelLikeMap(like_count, dislike_count)
    self.model:SetLike(false)
  end
end

function thumbupFromCtrl:CancelDislikeMap(like_count, dislike_count)
  self.view:CancelDislikeMap(like_count, dislike_count)
  self.model:SetDislike(false)
end

function thumbupFromCtrl:InitArchiveInfoLikeBtnIconState(isLick, isDislike)
  self.view:InitArchiveInfoLikeBtnIconState(isLick, isDislike)
  self.model:SetLike(isLick)
  self.model:SetDislike(isDislike)
end

function thumbupFromCtrl:CloseClick(obj, context)
  if obj then
    self:Report("Close", "click")
  end
  GetInst("MiniUIManager"):CloseUI("thumbupFromAutoGen")
end

function thumbupFromCtrl:TimeUpdate()
  local isClose = false
  if self.isClick then
    self.clickTime = self.clickTime - 1
    if self.clickTime == -1 then
      isClose = true
    end
  else
    self.closeTime = self.closeTime - 1
    if self.closeTime == -1 then
      isClose = true
    end
  end
  if isClose then
    self:CloseClick()
  end
end

function thumbupFromCtrl:KeyUp(obj, context)
  self:DealKey(false, obj, context)
end

function thumbupFromCtrl:KeyDown(obj, context)
  self:DealKey(true, obj, context)
end

function thumbupFromCtrl:DealKey(isDown, obj, context)
  if not self.model:GetIsPc() then
    return
  end
  if context:getType() ~= UIEventType_KeyDown and context:getType() ~= UIEventType_KeyUp then
    return
  end
  local keyCode = context:getDataValue()
  if keyCode == 89 then
    context:preventDefault()
    self.view:KeyTouch(self.view.widgets.like, isDown)
    if isDown then
      self:LikeClick(obj, context)
    end
  elseif keyCode == 78 then
    context:preventDefault()
    self.view:KeyTouch(self.view.widgets.nlike, isDown)
    if isDown then
      self:NlikeClick(obj, context)
    end
  end
end

function thumbupFromCtrl:Report(view, action)
  local cid = self.model:GetMapInfo().owid
  local para1 = 2
  if self.model:GetIsLocal() then
    para1 = 1
  end
  local para2 = self.model:GetMapInfo().author_uin
  GetInst("TriggerMapInteractiveInterFace"):Report("MINI_INMAP_RANK", view, action, cid, para1, para2)
end
