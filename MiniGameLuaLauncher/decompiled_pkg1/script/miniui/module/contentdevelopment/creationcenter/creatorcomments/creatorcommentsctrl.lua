local CreatorCommentsCtrl = Class("CreatorCommentsCtrl", ClassList.UIBaseCtrl)

function CreatorCommentsCtrl:Create(param)
  return ClassList.CreatorCommentsCtrl.new(param)
end

function CreatorCommentsCtrl:Init(param)
  self.super:Init(param)
  self.eventskey = {}
end

function CreatorCommentsCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self.view.widgets.commentList:setVirtual()
  self.view.widgets.commentList:setNumItems(0)
  self:RefreshCommentPanel()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.commentList, UIEventType_PullUpRelease, function(obj, context)
    self:RefreshCommentPanel()
  end)
end

function CreatorCommentsCtrl:Refresh()
  self.super:Refresh()
end

function CreatorCommentsCtrl:Reset()
  self.super:Reset()
end

function CreatorCommentsCtrl:RefreshCommentPanel()
  ShowLoadLoopFrame(true, "CreatorCommentsCtrl-RefreshCommentPanel-1")
  self.model:GetCommentPanelData(function(ret, data)
    ShowLoadLoopFrame(false, "CreatorCommentsCtrl-RefreshCommentPanel-2")
    if ret ~= 0 then
      return
    end
    if tolua.isnull(self.view.root) then
      return
    end
    if data and 0 < #data then
      for _, value in ipairs(self.eventskey) do
        GetInst("MiniUIEventDispatcher"):removeEventListener(value[1], value[2])
      end
      self.eventskey = {}
      local infoList = self.model:AppendInfoList(data)
      local num = #infoList
      self.view.widgets.commentList:setNumItems(num)
    end
  end)
end

function CreatorCommentsCtrl:CommentListItemRenderer(comp, idx, obj)
  local itemIdx = idx + 1
  local infoData = self.model:GetInfoByIdx(itemIdx)
  local itemObj = tolua.cast(obj, "miniui.GComponent")
  self.view:RenderListItem(itemIdx, itemObj, infoData)
  self:AddCommentItemEvt(itemObj, infoData)
end

function CreatorCommentsCtrl:AddCommentItemEvt(item, data)
  local obj1 = item:getChild("headBtn")
  local key1 = GetInst("MiniUIEventDispatcher"):addEventListener(obj1, UIEventType_Click, function(obj, context)
    local commentSvrInt = GetInst("CommentSystemInterface")
    if GetInst("MainV2Config"):isUseMainV2Module(G_V2LobbyConstants.EUIType.MultiPlayer) then
      commentSvrInt = GetInst("CommentSystemInterfaceNew")
    end
    commentSvrInt:OpenPlayerCenter(tonumber(data.uin))
  end)
  table.insert(self.eventskey, {obj1, key1})
  local obj2 = item:getChild("detailBtn")
  local key2 = GetInst("MiniUIEventDispatcher"):addEventListener(obj2, UIEventType_Click, function(obj, context)
    local jumpTo = string.format("comment_%s_%s", data.id1, data.id2)
    local commentSvrInt = GetInst("CommentSystemInterface")
    if GetInst("MainV2Config"):isUseMainV2Module(G_V2LobbyConstants.EUIType.MultiPlayer) then
      commentSvrInt = GetInst("CommentSystemInterfaceNew")
    end
    commentSvrInt:MailJump(jumpTo, true)
    threadpool:delay(1, function()
      ShowLoadLoopFrame(false)
      ShowLoadLoopFrame2(false)
    end)
  end)
  table.insert(self.eventskey, {obj2, key2})
  local obj3 = item:getChild("replaybtn")
  local key3 = GetInst("MiniUIEventDispatcher"):addEventListener(obj3, UIEventType_Click, function(obj, context)
    local WorldDesc = AccountManager:findWorldDesc(tonumber(data.id1))
    if WorldDesc then
      GetInst("MiniUIManager"):OpenUI("CommentReply", "miniui/miniworld/CreationCenter", "CommentReplyAutoGen", {ArchiveWorldDesc = WorldDesc, InfoData = data})
    end
  end)
  table.insert(self.eventskey, {obj3, key3})
end

function CreatorCommentsCtrl:ReturnBtnClick()
  GetInst("MiniUIManager"):CloseUI("CreatorCommentsAutoGen")
end
