local MakeCommentNewCtrl = Class("MakeCommentNewCtrl", ClassList.UIBaseCtrl)

function MakeCommentNewCtrl:Create(param)
  return ClassList.MakeCommentNewCtrl.new(param)
end

function MakeCommentNewCtrl:Init(param)
  self.super:Init(param)
end

function MakeCommentNewCtrl:Start()
  self.worldid = 0
  if ArchiveWorldDesc then
    self.worldid = ArchiveWorldDesc.fromowid
    if self.worldid == nil or self.worldid == 0 then
      self.worldid = ArchiveWorldDesc.worldid
    end
  end
  self.sceneid = "48"
  if ClientCurGame and ClientCurGame:isInGame() then
    self.sceneid = "416"
  end
  self.super:Start()
  self:AddEvent()
end

function MakeCommentNewCtrl:Refresh()
  self.super:Refresh()
  self.model:ResetData()
  self.superCtrl = GetInst("MiniUIManager"):GetCtrl("MapCommentNew")
  local mapName = self.model:GetMapName()
  local isAuthor = self.model:IsTheAuthor()
  self.view:InitUI(mapName, isAuthor)
  standReportEvent(self.sceneid, "MINI_MAP_NEW_Publish", "-", "view", {
    cid = tostring(self.worldid)
  })
  standReportEvent(self.sceneid, "MINI_MAP_NEW_Publish", "Closed", "view", {
    cid = tostring(self.worldid)
  })
  local standby = isAuthor and 2 or 1
  standReportEvent(self.sceneid, "MINI_MAP_NEW_Publish", "Publish", "view", {
    cid = tostring(self.worldid),
    standby1 = tostring(standby)
  })
  if isAuthor then
    standReportEvent(self.sceneid, "MINI_MAP_NEW_Publish", "OnTop", "view", {
      cid = tostring(self.worldid)
    })
  else
    standReportEvent(self.sceneid, "MINI_MAP_NEW_Publish", "RewardCube", "view", {
      cid = tostring(self.worldid)
    })
    standReportEvent(self.sceneid, "MINI_MAP_NEW_Publish", "Introduce", "view", {
      cid = tostring(self.worldid)
    })
    local lstb = self.view.widgets.likeTgl:isSelected() and 1 or 2
    standReportEvent(self.sceneid, "MINI_MAP_NEW_Publish", "Like", "view", {
      cid = tostring(self.worldid),
      standby1 = tostring(lstb)
    })
    local dstb = self.view.widgets.dislikeTgl:isSelected() and 1 or 2
    standReportEvent(self.sceneid, "MINI_MAP_NEW_Publish", "Dislike", "view", {
      cid = tostring(self.worldid),
      standby1 = tostring(dstb)
    })
  end
end

function MakeCommentNewCtrl:Reset()
  self.super:Reset()
end

function MakeCommentNewCtrl:AddEvent()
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
      GetInst("CommentSystemInterfaceNew"):AddAtData(name, uin, str)
    end
  end
  
  local maxLen = NewCommentSystemInputMaxLength()
  textInput:setMaxLength(maxLen)
  local cmsInterface = GetInst("CommentSystemInterfaceNew")
  GetInst("MiniUIEventDispatcher"):addEventListener(textInput, UIEventType_TextChange, function(obj, context)
    local text = textInput:getText()
    local textLen = cmsInterface:utf8len(string_trim(text))
    local lastSelChar = string.sub(text, #text, #text)
    if lastSelChar == "@" then
      standReportEvent(self.sceneid, "MINI_MAP_NEW_Publish", "AtUser", "click", {
        cid = tostring(self.worldid)
      })
      GetInst("MiniUIManager"):OpenUI("FriendSearch", "miniui/miniworld/commentSystemNew", "FriendSearchNewAutoGen", {callback = searchCb})
      threadpool:delay(0.02, function()
        textInput:setVisible(false)
      end)
    end
    local isGray = textLen < 2
    if _G.NewCommentSystemInputMinLength then
      local minLen = NewCommentSystemInputMinLength()
      isGray = textLen < minLen
    end
    self.view.widgets.submitBtn:setGrayed(isGray)
    self.view.widgets.submitBtn:setTouchable(not isGray)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(textInput, UIEventType_LostFocus, function(obj, context)
    local text = textInput:getText()
    local fText = cmsInterface:filterString(text)
    textInput:setText(fText)
  end)
end

function MakeCommentNewCtrl:CloseBtnClick(obj, context, otClose)
  if not otClose then
    standReportEvent(self.sceneid, "MINI_MAP_NEW_Publish", "Closed", "click", {
      cid = tostring(self.worldid)
    })
  end
  GetInst("MiniUIManager"):CloseUI("MakeCommentNewAutoGen")
end

function MakeCommentNewCtrl:VoteBtnClick()
  standReportEvent(self.sceneid, "MINI_MAP_NEW_Publish", "RewardCube", "click", {
    cid = tostring(self.worldid)
  })
  if self.worldid and self.worldid ~= 0 then
    local state = MapRewardClass:GetRewardState(self.worldid)
    if state == 0 then
      ArchiveGradeFrameRewardBtnClicked()
    elseif state == 1 then
      ShowGameTipsWithoutFilter(GetS(21784))
    end
  end
end

function MakeCommentNewCtrl:RefreshVoteBtn()
  self.view:RefreshVoteBtn()
end

function MakeCommentNewCtrl:LikeTglClick()
  local isSelected = self.view.widgets.likeTgl:isSelected()
  if isSelected and self.view.widgets.dislikeTgl:isSelected() then
    self.view.widgets.dislikeTgl:setSelected(false)
  end
  if CurArchiveMap then
    if isSelected then
      ReqAddLikeMap(CurArchiveMap)
    else
      ReqCancelLikeMap(CurArchiveMap)
    end
  end
  local stb = isSelected and 1 or 2
  standReportEvent(self.sceneid, "MINI_MAP_NEW_Publish", "Like", "click", {
    cid = tostring(self.worldid),
    standby1 = tostring(stb)
  })
end

function MakeCommentNewCtrl:DislikeTglClick()
  local isSelected = self.view.widgets.dislikeTgl:isSelected()
  if isSelected and self.view.widgets.likeTgl:isSelected() then
    self.view.widgets.likeTgl:setSelected(false)
  end
  if CurArchiveMap then
    if isSelected then
      ReqAddDislikeMap(CurArchiveMap)
    else
      ReqCancelDislikeMap(CurArchiveMap)
    end
  end
  local stb = isSelected and 1 or 2
  standReportEvent(self.sceneid, "MINI_MAP_NEW_Publish", "Dislike", "click", {
    cid = tostring(self.worldid),
    standby1 = tostring(stb)
  })
end

function MakeCommentNewCtrl:ChoiceTglBtnClick()
  local isAuthor = self.model:IsTheAuthor()
  local choiceSelected = self.view:ChoiceIsSelected()
  if choiceSelected then
    if isAuthor then
      standReportEvent(self.sceneid, "MINI_MAP_NEW_Publish", "OnTop", "click", {
        cid = tostring(self.worldid)
      })
    else
      standReportEvent(self.sceneid, "MINI_MAP_NEW_Publish", "Introduce", "click", {
        cid = tostring(self.worldid)
      })
    end
  end
end

function MakeCommentNewCtrl:GetInformUinStr()
  local uins = GetInst("CommentSystemInterfaceNew"):GetDisplayTextAndInformPlayer(false)
  if #uins < 0 then
    return
  end
  table.insert(uins, "")
  local str = table.concat(uins, "|")
  return str
end

function MakeCommentNewCtrl:ReqWriteComment1(text, callback, isPushConnoisseur)
  local wdesc = AccountManager:getCurWorldDesc()
  if wdesc == nil then
    return
  end
  local params = {
    text = text,
    name = AccountManager:getNickName(),
    nice = 0,
    map = wdesc.worldname
  }
  params.at = self:GetInformUinStr()
  params.time = nil
  params.id1 = wdesc.fromowid
  params.cuin = wdesc.realowneruin
  if isPushConnoisseur then
    local pushUp = getExpert().stat == 2 and 3 or 1
    params.pushUp = pushUp
    local pushStat = getExpert().stat
    params.pushStat = pushStat
    local country = get_game_country() or "nil"
    local ver = GetClientInfo():GetClientVersionStr()
    params.country = country
    params.ver = ver
  end
  
  local function pcallback(result)
    if callback then
      callback(result)
    end
    if ClientCurGame and ClientCurGame:isInGame() then
      threadpool:work(function()
        threadpool:wait(1)
        GoToMainMenu()
      end)
    end
  end
  
  GetInst("CommentSystemServiceNew"):ReqWriteComment1(wdesc.fromowid, text, params, pcallback)
end

function MakeCommentNewCtrl:AddComment(text, callback, isPushConnoisseur)
  local commType = CommentSystemInterface_InputMode.first
  if self.superCtrl then
    self.superCtrl:AddComment(text, commType, callback, isPushConnoisseur)
  else
    self:ReqWriteComment1(text, callback, isPushConnoisseur)
  end
end

function MakeCommentNewCtrl:SubmitBtnClick()
  local isTheAuthor = self.model:IsTheAuthor()
  local standby = isTheAuthor and 2 or 1
  standReportEvent(self.sceneid, "MINI_MAP_NEW_Publish", "Publish", "click", {
    cid = tostring(self.worldid),
    standby1 = tostring(standby)
  })
  
  local function hideMsgBox()
    GetInst("MINIUIMessageBox"):HideMessageBox()
  end
  
  local choiceSelected = self.view:ChoiceIsSelected()
  local needPushTop = choiceSelected
  local needPushConnoisseur = choiceSelected
  if choiceSelected then
    if isTheAuthor then
      needPushConnoisseur = false
    else
      needPushTop = false
    end
  end
  local text = GetInst("CommentSystemInterfaceNew"):filterString(self.view:GetCommentText())
  
  local function commentCb(result)
    if result and result.ret == 0 then
      if needPushTop then
        if self.superCtrl then
          self.superCtrl:StickOperation(result.msg.id2, needPushTop)
        end
      elseif isNeedToShowCheckBox() then
        local content = string.gsub(GetS(1001006), "\\n", "\n")
        GetInst("MINIUIMessageBox"):ShowMessageBox(1, "", content, {
          GetS(1000130)
        }, self, {hideMsgBox})
      else
        ShowGameTipsWithoutFilter(GetS(20667))
        local commentCtrl = GetInst("MiniUIManager"):GetCtrl("MapCommentNew")
        if commentCtrl then
          commentCtrl:RefreshData()
        end
      end
    elseif result and result.ret == 10 then
      ShowGameTipsWithoutFilter(GetS(1001029))
    else
      ShowGameTipsWithoutFilter(GetS(1001022))
    end
    self.view.widgets.submitBtn:setTouchable(true)
    ShowLoadLoopFrame(false, "MakeCommentCtrl-SubmitBtnClick-2")
    self:CloseBtnClick(nil, nil, true)
  end
  
  self.view.widgets.submitBtn:setTouchable(false)
  ShowLoadLoopFrame(true, "MakeCommentCtrl-SubmitBtnClick-1", 15)
  self:AddComment(text, commentCb, needPushConnoisseur)
end
