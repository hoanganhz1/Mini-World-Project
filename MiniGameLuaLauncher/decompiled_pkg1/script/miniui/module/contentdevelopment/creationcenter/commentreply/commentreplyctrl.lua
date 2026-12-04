local CommentReplyCtrl = Class("CommentReplyCtrl", ClassList.UIBaseCtrl)

function CommentReplyCtrl:Create(param)
  return ClassList.CommentReplyCtrl.new(param)
end

function CommentReplyCtrl:Init(param)
  self.super:Init(param)
end

function CommentReplyCtrl:Start()
  self.super:Start()
  local infoData = self.model:GetInfoData()
  self.view:InitView(infoData)
  self:AddEvent()
end

function CommentReplyCtrl:Refresh()
  self.super:Refresh()
end

function CommentReplyCtrl:Reset()
  self.super:Reset()
end

function CommentReplyCtrl:CloseBtnClick()
  GetInst("MiniUIManager"):CloseUI("CommentReplyAutoGen")
end

function CommentReplyCtrl:ReplyBtnClick()
  local commentSvrInt = GetInst("CommentSystemInterface")
  if GetInst("MainV2Config"):isUseMainV2Module(G_V2LobbyConstants.EUIType.MultiPlayer) then
    commentSvrInt = GetInst("CommentSystemInterfaceNew")
  end
  local text = commentSvrInt:filterString(self.view:GetCommentText())
  
  local function hideMsgBox()
    GetInst("MINIUIMessageBox"):HideMessageBox()
  end
  
  local function commentCb(result)
    if result and result.ret == 0 then
      local content = string.gsub(GetS(1001006), "\\n", "\n")
      GetInst("MINIUIMessageBox"):ShowMessageBox(1, "", content, {
        GetS(1000130)
      }, self, {hideMsgBox})
    elseif result and result.ret == 10 then
      ShowGameTipsWithoutFilter(GetS(1001029))
    else
      ShowGameTipsWithoutFilter(GetS(1001022))
    end
    self.view.widgets.replyBtn:setTouchable(true)
    ShowLoadLoopFrame(false, "CommentReplyCtrl-ReplyBtnClick-2")
    self:CloseBtnClick()
  end
  
  self.view.widgets.replyBtn:setTouchable(false)
  ShowLoadLoopFrame(true, "CommentReplyCtrl-ReplyBtnClick-1")
  self:AddComment(text, commentCb)
end

function CommentReplyCtrl:AddEvent()
  local textInput = self.view.widgets.commentText
  
  local function searchCb(name, uin)
    textInput:setVisible(true)
    local text = textInput:getText()
    local idx = string.find(string.reverse(text), "@")
    if not idx then
      return
    end
    if name and uin then
      idx = #text - idx + 1
      local str = string.format("%s{%s:%d}%s", string.sub(text, 1, idx), name, uin, string.sub(text, idx + 1, #text))
      textInput:setText(str)
      local commentSvrInt = GetInst("CommentSystemInterface")
      if GetInst("MainV2Config"):isUseMainV2Module(G_V2LobbyConstants.EUIType.MultiPlayer) then
        commentSvrInt = GetInst("CommentSystemInterfaceNew")
      end
      commentSvrInt:AddAtData(name, uin, str)
    end
  end
  
  local maxLen = NewCommentSystemInputMaxLength()
  textInput:setMaxLength(maxLen)
  local cmsInterface = GetInst("CommentSystemInterface")
  if GetInst("MainV2Config"):isUseMainV2Module(G_V2LobbyConstants.EUIType.MultiPlayer) then
    cmsInterface = GetInst("CommentSystemInterfaceNew")
  end
  GetInst("MiniUIEventDispatcher"):addEventListener(textInput, UIEventType_TextChange, function(obj, context)
    local text = textInput:getText()
    local textLen = cmsInterface:utf8len(string_trim(text))
    local lastSelChar = string.sub(text, #text, #text)
    if lastSelChar == "@" then
      GetInst("MiniUIManager"):OpenUI("FriendSearch", "miniui/miniworld/commentSystem", "FriendSearchAutoGen", {callback = searchCb})
      threadpool:delay(0.02, function()
        textInput:setVisible(false)
      end)
    end
    local isGray = textLen < 2
    self.view.widgets.replyBtn:setGrayed(isGray)
    self.view.widgets.replyBtn:setTouchable(not isGray)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(textInput, UIEventType_LostFocus, function(obj, context)
    local text = textInput:getText()
    local fText = cmsInterface:filterString(text)
    textInput:setText(fText)
  end)
end

function CommentReplyCtrl:AddComment(text, callback)
  local desc = self.model:GetArchiveMapDesc()
  if not desc then
    return
  end
  local infoData = self.model:GetInfoData()
  local param = {
    text = text,
    cuin = desc.realowneruin,
    map = desc.worldname,
    id1 = self.model:GetArchiveWorldId(),
    id2 = infoData.id2,
    name = AccountManager:getNickName(),
    at = self:GetInformUinStr(text)
  }
  self:ReqWriteComment(text, param, callback)
end

function CommentReplyCtrl:ReqWriteComment(text, comment, userCallback)
  local desc = self.model:GetArchiveMapDesc()
  if desc then
    local function callback(result)
      if userCallback then
        userCallback(result)
      end
      if not result then
        return
      end
      if result.ret == 0 and result.msg and result.msg.status == 1 or result.ret == 9 then
        ShowGameTipsWithoutFilter(GetS(1001015))
      end
    end
    
    GetInst("CreatorCommentsService"):ReqWriteComment1(self.model:GetArchiveWorldId(), text, comment, callback)
  end
end

function CommentReplyCtrl:GetInformUinStr(text)
  local commentSvrInt = GetInst("CommentSystemInterface")
  if GetInst("MainV2Config"):isUseMainV2Module(G_V2LobbyConstants.EUIType.MultiPlayer) then
    commentSvrInt = GetInst("CommentSystemInterfaceNew")
  end
  local dataTable, displayText = commentSvrInt:ParseInformText(text)
  local uins = dataTable
  if #uins < 0 then
    return
  end
  table.insert(uins, "")
  local str = table.concat(uins, "|")
  return str
end
