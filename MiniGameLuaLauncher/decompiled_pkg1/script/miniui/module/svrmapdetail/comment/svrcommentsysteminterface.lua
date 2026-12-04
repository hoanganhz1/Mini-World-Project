function isEnableNewCommonSystem()
  if if_can_use_new_comment_system and if_can_use_new_comment_system() then
    return true
  end
  return false
end

function isNeedToShowCheckBox()
  if isAbroadEvn() then
    return false
  end
  return true
end

local SvrCommentSystemInterface = Class("SvrCommentSystemInterface")
local instance
SvrCommentSystemInterface_InputMode = {
  first = 0,
  firstReply = 1,
  second = 2,
  secondPage = 3,
  secondPageReply = 4,
  Sendmap = 5
}
SvrCommentSystemInterface_TipsMode = {
  map = 0,
  first = 1,
  edit = 2,
  lostFocus = 3,
  Sendmap = 4
}
SvrCommentSystemInterface_Order = {time = "time", hot = "hot"}
SvrCommentSystemInterfacePageReport = {
  scence = 48,
  worldid = 0,
  isOwn = 0
}

function SvrCommentSystemInterface:GetInst()
  if instance == nil then
    instance = ClassList.SvrCommentSystemInterface.instance()
  end
  return instance
end

function SvrCommentSystemInterface:Init()
  self.curInput = nil
  self.inputParam = {
    name = "",
    uin = 0,
    text = "",
    isSecond = true
  }
  self.inputInformData = {}
  self.jump = -1
  self.shouldReport = false
  self.maxLen = NewCommentSystemInputMaxLength()
  self.minLen = NewCommentSystemInputMinLength()
  self.finalText = ""
end

function SvrCommentSystemInterface:initCommentInput(node, addCommentCallBack, textChangeCallBack)
  local inputCon = node:getController("inputTips")
  local input = node:getChildByPath("n20.m2_inputtext")
  local submitBt = node:getChildByPath("n20.m2_submit")
  local cancel = node:getChildByPath("n20.m2_closeinput")
  local textName = node:getChildByPath("n20.m2_textName")
  local textCtrl = node:getChild("n20"):getController("m1_type")
  local inputCom = node:getChild("n20")
  local choiceTglBtn = node:getChildByPath("n20.n5")
  GetInst("MiniUIEventDispatcher"):addEventListener(input, UIEventType_GainFocus, function(obj, context)
    inputCon:setSelectedIndex(SvrCommentSystemInterface_TipsMode.edit)
    self.shouldReport = true
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(input, UIEventType_LostFocus, function(obj, context)
    local input = self.curInput:getChildByPath("n20.m2_inputtext")
    local text = input:getText()
    local mode = node:getCustomData()
    if text ~= "" then
      self:LostFocuscallback(text)
    else
      self:ResetInput()
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(submitBt, UIEventType_Click, function(obj, context)
    if Check_Safety_Platform_Switch("map_comment") then
      return
    end
    local input = self.curInput:getChildByPath("n20.m2_inputtext")
    local text = string_trim(input:getText())
    local mode = self:GetCurMode()
    local needChecktext = ""
    if string.find(text, "@") ~= nil then
      local dataTable, displayText = self:ParseInformText2(text, true)
      needChecktext = displayText
    else
      needChecktext = text
    end
    if DefMgr:checkFilterString(needChecktext) or FilterMgr.GetFilterScore(needChecktext) then
      ShowGameTipsWithoutFilter(GetS(121), 3)
      self:ClearInput()
      return
    end
    if Utf8StringLen(needChecktext) >= 200 then
      ShowGameTipsWithoutFilter(GetS(55461), 3)
      self:ClearInput()
      return
    end
    if addCommentCallBack then
      local function callback(result, isreSet)
        if isreSet then
        else
          self:HideReponse()
          self:SubmitResetInput()
        end
      end
      
      if mode == SvrCommentSystemInterface_InputMode.first then
        local choiceSelected = choiceTglBtn:isSelected()
        local needPushConnoisseur = choiceSelected
        local isTheAuthor = false
        if choiceSelected and ArchiveWorldDesc and AccountManager:getUin() == ArchiveWorldDesc.realowneruin then
          needPushConnoisseur = false
          isTheAuthor = true
        end
        local standby = isTheAuthor and 2 or 1
        addCommentCallBack(text, mode, needPushConnoisseur, callback)
      else
        addCommentCallBack(text, mode, nil, callback)
      end
    else
      self:HideReponse()
      self:SubmitResetInput()
    end
    context:stopPropagation()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(cancelReply, UIEventType_Click, function(obj, context)
    self:HideReponse()
    self:ResetInput()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(input, UIEventType_TextChange, function(obj, context)
    self:InputOnTextChange(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(node, UIEventType_Click, function(obj, context)
    self:InputHandleClick(node)
    standReportEvent("6605", "JOIN_SERVER_DETAIL", "Comment", "click", {
      standby1 = g_SvrMapHelper:GetSvrID()
    })
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(display, UIEventType_Click, function(obj, context)
    inputCon:setSelectedIndex(SvrCommentSystemInterface_TipsMode.edit)
    local input = self.curInput:getChildByPath("n20.m2_inputtext")
    input:setFocus(true)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(cancel, UIEventType_Click, function(obj, context)
    local mode = self:GetCurMode()
    if mode == SvrCommentSystemInterface_InputMode.secondPage or mode == SvrCommentSystemInterface_InputMode.secondPageReply then
      self:ShowOrHideInput(true, SvrCommentSystemInterface_InputMode.secondPage)
    else
      self:ShowOrHideInput(true, SvrCommentSystemInterface_InputMode.first)
    end
    inputCom:setVisible(false)
    self:ClearInput()
    context:stopPropagation()
  end)
end

function SvrCommentSystemInterface:InitMapInput(node)
  local input = node:getChild("n20.m2_inputtext")
  GetInst("MiniUIEventDispatcher"):addEventListener(input, UIEventType_TextChange, function(obj, context)
    self:InputOnTextChange(obj, context)
  end)
end

function SvrCommentSystemInterface:ResetInput()
  local mode = self:GetCurMode()
  if mode == SvrCommentSystemInterface_InputMode.secondPage or mode == SvrCommentSystemInterface_InputMode.secondPageReply or SvrCommentSystemInterface_InputMode.firstReply then
    self:SetCurInputMode(SvrCommentSystemInterface_TipsMode.first)
  else
    self:ShowOrHideInput(true, SvrCommentSystemInterface_InputMode.first)
  end
  self:ClearInput()
end

function SvrCommentSystemInterface:GetSceneid()
  local sceneid = "48"
  if ClientCurGame and ClientCurGame:isInGame() then
    sceneid = "416"
  end
  return sceneid
end

function SvrCommentSystemInterface:SubmitResetInput()
  local mode = self:GetCurMode()
  if mode == SvrCommentSystemInterface_InputMode.secondPage or mode == SvrCommentSystemInterface_InputMode.secondPageReply then
    self:ShowOrHideInput(true, SvrCommentSystemInterface_InputMode.secondPage)
  else
    self:ShowOrHideInput(true, SvrCommentSystemInterface_InputMode.first)
  end
  self:ClearInput()
end

function SvrCommentSystemInterface:SetCurInputMode(mode)
  threadpool:work(function()
    if not self.curInput then
      return
    end
    local reponseText = self.curInput:getChildByPath("n20.m2_textName")
    local inputCom = self.curInput:getChild("n20")
    local textCtrl = self.curInput:getChild("n20"):getController("m1_type")
    textCtrl:setSelectedIndex(1)
    if SvrCommentSystemInterface_TipsMode.map < mode then
      if GetInst("CreditScoreService"):CheckLimitAction(3) then
        return
      end
      inputCom:setVisible(true)
      if SvrCommentSystemInterface_TipsMode.Sendmap == mode then
        mode = SvrCommentSystemInterface_TipsMode.first
        self.curInput:setVisible(true)
      end
      if self:GetCurMode() == SvrCommentSystemInterface_InputMode.first and getExpert().stat == 2 then
        textCtrl:setSelectedIndex(0)
      end
    end
    local inputCon = self.curInput:getController("inputTips")
    inputCon:setSelectedIndex(mode)
  end)
end

function SvrCommentSystemInterface:GetCurMode()
  if not self.curInput then
    return
  end
  return self.curInput:getCustomData()
end

function SvrCommentSystemInterface:SetCurInput(input)
  self.curInput = input
  self:ShowOrHideInput(false)
end

function SvrCommentSystemInterface:GetCurInput(input)
  return self.curInput
end

function SvrCommentSystemInterface:RemoveInput()
  self.curInput = nil
end

function SvrCommentSystemInterface:ShowOrHideInput(b, mode, param)
  if not self.curInput then
    return
  end
  if b then
    mode = mode or SvrCommentSystemInterface_InputMode.first
    self.curInput:setCustomData(mode)
    if mode ~= SvrCommentSystemInterface_InputMode.first then
      self:SetCurInputMode(SvrCommentSystemInterface_TipsMode.first)
    else
      self:SetCurInputMode(SvrCommentSystemInterface_TipsMode.map)
    end
    if mode == SvrCommentSystemInterface_InputMode.secondPageReply or mode == SvrCommentSystemInterface_InputMode.firstReply then
      self:ShowReponse(param)
    else
      self:HideReponse()
    end
    self.curInput:setVisible(true)
  else
    self.curInput:setVisible(false)
  end
  self:ClearInput()
  self.shouldReport = true
end

function SvrCommentSystemInterface:SetInputReponseText(name, text)
  if not name then
    return
  end
  local reponseText = self.curInput:getChildByPath("n20.m2_textName")
  text = GetS(20609) .. "[color=#0ABA1D]" .. name .. "[/color]"
  reponseText:setText(text)
end

function SvrCommentSystemInterface:ShowReponse(param)
  if not param then
    return
  end
  self:SetInputReponseText(param.name, param.text)
  self.inputParam = param
end

function SvrCommentSystemInterface:HideReponse()
  local reponseText = self.curInput:getChildByPath("n20.m2_textName")
  text = GetS(1001011)
  reponseText:setText(text)
  local inputCom = self.curInput:getChild("n20")
  inputCom:setVisible(true)
  self.inputParam.name = ""
  self.inputParam.text = ""
  self.inputParam.uin = 0
  self.inputParam.isSecond = true
end

function SvrCommentSystemInterface:ClearInput()
  if self.curInput then
    local input = self.curInput:getChildByPath("n20.m2_inputtext")
    input:setText("")
    local choiceTglBtn = self.curInput:getChildByPath("n20.n5")
    choiceTglBtn:setSelected(false)
  end
  self.inputInformData = {}
  self.finalText = ""
  self:SetSubmitEnable(false)
end

function SvrCommentSystemInterface:GetCurParam()
  return self.inputParam
end

function SvrCommentSystemInterface:InputHandleClick(node)
  self:SetCurInputMode(SvrCommentSystemInterface_TipsMode.Sendmap)
end

function SvrCommentSystemInterface:SetSubmitEnable(b)
  if not self.curInput then
    return
  end
  local submitBt = self.curInput:getChildByPath("n20.m2_submit")
  submitBt:setTouchable(b)
  local graytype = not b
  submitBt:setGrayed(graytype)
end

function SvrCommentSystemInterface:SetHeadIcon(icon, border, realowneruin)
  if realowneruin == AccountManager:getUin() then
    HeadCtrl:SetPlayerHeadIcoByUin(icon, realowneruin)
    local info = t_exhibition.playerinfo
    if info and border then
      local image = PEC_GetHeadFrameName(info.head_frame_id)
      border:setURL(image)
    end
    return
  end
  threadpool:work(function()
    local function callBack(ret)
      if ret and ret.ret then
        if ret.ret == 1 then
          return
        elseif ret.ret == 404 then
        end
        
        local function pcallFunction()
          if tolua.isnull(icon) or not icon then
            return
          end
          local curUin = icon:getCustomData()
          if curUin ~= realowneruin then
            return
          end
          t_exhibition.setRetToPoolByUin(ret, realowneruin)
          local profile = ret.profile
          if profile then
            local playerInfo = {}
            if profile.RoleInfo then
              playerInfo.NickName = profile.RoleInfo.NickName or ""
              playerInfo.SkinID = profile.RoleInfo.SkinID or 0
              playerInfo.Model = profile.RoleInfo.Model or 0
              if 0 >= playerInfo.Model then
                playerInfo.Model = 2
              end
            end
            local isHeadAvt = profile.RoleInfo.HasAvatar
            HeadCtrl:SetPlayerHeadIcoByUin(icon, realowneruin, playerInfo.Model, playerInfo.SkinID, isHeadAvt)
            if border then
              local image = PEC_GetHeadFrameName(profile.head_frame_id)
              border:setURL(image)
            end
          end
        end
        
        pcall(pcallFunction)
      end
    end
    
    t_exhibition:GetPlayerProfileByUin(realowneruin, callBack, nil)
  end)
end

function SvrCommentSystemInterface:InsertNewLine(preText, text, limit)
  local preLength = #preText
  if limit < preLength then
    return text
  end
  if string.find(text, "\n") then
    return text
  end
  local numChars = limit - preLength
  local subText, nch
  local index = 0
  local first = true
  local t = {}
  while true do
    if first then
      subText, nch, index = self:Utf8sub(text, index, numChars, false, true)
      first = false
    else
      subText, nch, index = self:Utf8sub(text, index, limit, true, true)
    end
    if nch then
      table.insert(t, subText)
      break
    else
      table.insert(t, subText)
      table.insert(t, "\n")
    end
  end
  text = table.concat(t, "")
  return text
end

function SvrCommentSystemInterface:GetChNeedUtf8Length(text)
  local startIndex = 1
  local len = string.len(str)
  local length = 0
  local char, size
  while startIndex <= len do
    char = string.byte(str, startIndex)
    size = self:chsize(char)
    startIndex = startIndex + size
  end
end

function SvrCommentSystemInterface:chsize(char)
  if char and char < 127 then
    return 1
  elseif char and char <= 223 then
    return 2
  elseif char and char <= 239 then
    return 3
  elseif char and char <= 247 then
    return 4
  else
    return 0
  end
end

function SvrCommentSystemInterface:Utf8sub(str, startChar, numChars, isChar, needJump)
  local startIndex = 1
  local currentIndex = 0
  if isChar then
    startIndex = startChar
    currentIndex = startChar
  else
    while 1 < startChar do
      local char = string.byte(str, startIndex)
      startIndex = startIndex + self:chsize(char)
      startChar = startChar - 1
    end
    currentIndex = startIndex
  end
  while 0 < numChars and currentIndex <= #str do
    local char = string.byte(str, currentIndex)
    local findExtra = false
    local jumpExtra = 0
    if char == 64 and needJump then
      char = string.byte(str, currentIndex + 1)
      if char == 123 then
        local findIndex = 0
        while char ~= 125 and findIndex < 100 do
          char = string.byte(str, currentIndex + 2 + findIndex)
          findIndex = findIndex + 1
        end
        if char == 125 then
          findExtra = true
          currentIndex = currentIndex + 2 + findIndex + 1
          jumpExtra = 2 + findIndex + 1
        else
          char = 64
        end
      else
        char = 64
      end
    end
    if findExtra then
      numChars = numChars - jumpExtra + 10
      if numChars < 0 then
        currentIndex = currentIndex - jumpExtra
      end
    else
      currentIndex = currentIndex + self:chsize(char)
      numChars = numChars - 1
    end
  end
  return string.sub(str, startIndex, currentIndex - 1), 0 < numChars, currentIndex
end

function SvrCommentSystemInterface:TailorText(str, startChar, numChars)
  local text, canEllips = self:Utf8sub(str, startChar, numChars, false)
  if not canEllips then
    return text .. "..."
  end
  return text
end

function SvrCommentSystemInterface:CommParseInformText(text, needText, reg)
  local items = {}
  local datalist = {}
  for item in string.gmatch(text, "@{[^@{}:%[%]]+:[%d]+}") do
    table.insert(items, item)
  end
  for _, item in ipairs(items) do
    local name, uin = string.match(item, "@{([^@:{}%[%]]+):([%d]+)}")
    uin = tonumber(uin)
    if name and uin and self.inputInformData[uin] and self.inputInformData[uin] == name then
      table.insert(datalist, uin)
      if needText then
        text = string.gsub(text, item, string.format(reg, name))
      end
    end
  end
  return datalist, text
end

function SvrCommentSystemInterface:ParseInformText(text, needText)
  return self:CommParseInformText(text, needText, "[color=#0033FF][b]@%s[/b][/color] ")
end

function SvrCommentSystemInterface:ParseInformText2(text, needText)
  return self:CommParseInformText(text, needText, "@%s ")
end

function SvrCommentSystemInterface:CommentPageGetShowText(text, informat)
  if not text then
    return ""
  end
  informat = informat or " <a href='%s'>@%s</a> "
  
  local function callBack(pattern1, pattern2)
    return string.format(informat, pattern2, pattern1)
  end
  
  text = string.gsub(text, [[
@{([^
%c%s@:]+):(%d+)}]], callBack)
  return text
end

function SvrCommentSystemInterface:GetDisplayTextAndInformPlayer(needText)
  if not self.curInput then
    return
  end
  local input = self.curInput:getChildByPath("n20.m2_textName")
  local text = input:getText()
  text = self:filterString(text)
  if self.firstAtCommentText then
    text = self.firstAtCommentText
    self.firstAtCommentText = nil
  end
  local dataTable, displayText = self:ParseInformText(text, needText)
  return dataTable, displayText
end

function SvrCommentSystemInterface:InformSelectCallBack(name, uin)
  if not self.curInput then
    return
  end
  local input = self.curInput:getChildByPath("n20.m2_inputtext")
  input:setVisible(true)
  if not name or not uin then
    return
  end
  local text = input:getText()
  local idx = string.find(string.reverse(text), "@")
  if not idx then
    return
  end
  idx = #text - idx + 1
  input:setText(string.format("%s{%s:%d}%s", string.sub(text, 1, idx), name, uin, string.sub(text, idx + 1, #text)))
  self.inputInformData[uin] = name
  self:SetCurInputMode(SvrCommentSystemInterface_TipsMode.edit)
  input:setFocus(true)
end

function SvrCommentSystemInterface:AddAtData(name, uin, text)
  if not self.inputInformData[uin] then
    self.inputInformData[uin] = name
  end
  self.firstAtCommentText = text
end

function SvrCommentSystemInterface:charsize(ch)
  if not ch then
    return 0
  elseif 252 <= ch then
    return 6
  elseif 248 <= ch and ch < 252 then
    return 5
  elseif 240 <= ch and ch < 248 then
    return 4
  elseif 224 <= ch and ch < 240 then
    return 3
  elseif 192 <= ch and ch < 224 then
    return 2
  elseif ch < 192 then
    return 1
  end
end

function SvrCommentSystemInterface:utf8len(s)
  local str = tostring(s)
  if not str then
    return 0
  end
  local len = 0
  local aNum = 0
  local hNum = 0
  local currentIndex = 1
  while currentIndex <= #str do
    local char = string.byte(str, currentIndex)
    local cs = self:charsize(char)
    currentIndex = currentIndex + cs
    len = len + 1
    if cs == 1 then
      aNum = aNum + 1
    elseif 2 <= cs then
      hNum = hNum + 1
    end
  end
  return len, aNum, hNum
end

function SvrCommentSystemInterface:EditSubString(s, lenth)
  local str = tostring(s)
  if not str then
    return ""
  end
  local len = 0
  local currentIndex = 1
  local result = ""
  while currentIndex <= #str do
    local char = string.byte(str, currentIndex)
    local cs = EditCharSize(char)
    currentIndex = currentIndex + cs
    len = len + 1
    if len == lenth then
      result = string.sub(str, 1, currentIndex - 1)
      break
    end
  end
  return result
end

function SvrCommentSystemInterface:InputOnTextChange(context)
  local input = self.curInput:getChildByPath("n20.m2_inputtext")
  local text = input:getText()
  local stText = string_trim(text)
  if #stText > self.maxLen then
    local stlen, stnum, sthNum = self:utf8len(stText)
    if stlen > self.maxLen then
      ShowGameTipsWithoutFilter(GetS(1001033, self.maxLen))
      stText = self:EditSubString(stText, self.maxLen)
      input:setText(stText)
    end
  end
  if stText ~= "" then
    self:SetSubmitEnable(true)
  else
    self:SetSubmitEnable(false)
  end
  if self.shouldReport then
    self.shouldReport = false
  end
  local lastSelChar = string.sub(text, #text, #text)
  if lastSelChar == "@" then
    GetInst("MiniUIManager"):OpenUI("FriendSearch", "miniui/miniworld/commentSystemNew", "FriendSearchNewAutoGen")
    input:setVisible(false)
  end
end

function SvrCommentSystemInterface:LostFocuscallback(text)
  local self = GetInst("SvrCommentSystemInterface")
  if not self.curInput then
    return
  end
  self.finalText = self:filterString(text)
  local mode = self:GetCurMode()
  local _, atext = self:ParseInformText(self.finalText, true)
  self:SetCurInputMode(SvrCommentSystemInterface_TipsMode.lostFocus)
end

function SvrCommentSystemInterface:filterString(text)
  local items = {}
  for item in string.gmatch(text, "@{[^@{}:%[%]]+:[%d]+}") do
    table.insert(items, item)
  end
  local skey = "|%s<|>"
  local idxArr = {}
  local rStr = text
  for idx, item in ipairs(items) do
    local name, uin = string.match(item, "@{([^@:{}%[%]]+):([%d]+)}")
    uin = tonumber(uin)
    if name and uin and self.inputInformData[uin] and self.inputInformData[uin] == name then
      table.insert(idxArr, idx)
      local reg = string.format(skey, idx, idx)
      rStr = string.gsub(rStr, item, reg)
    end
  end
  local eStr = DefMgr:filterString(rStr)
  for _, idx in ipairs(idxArr) do
    local reg = string.format(skey, idx, idx)
    local item = items[idx]
    eStr = string.gsub(eStr, reg, item)
  end
  return eStr
end

function SvrCommentSystemInterface:filterString2(text, bWithoutFilter)
  local items = {}
  for item in string.gmatch(text, "@{[^@{}:%[%]]+:[%d]+}") do
    table.insert(items, item)
  end
  local skey = "|%s<|>"
  local idxArr = {}
  local rStr = text
  for idx, item in ipairs(items) do
    local name, uin = string.match(item, "@{([^@:{}%[%]]+):([%d]+)}")
    uin = tonumber(uin)
    if name and uin then
      table.insert(idxArr, idx)
      local reg = string.format(skey, idx, idx)
      rStr = string.gsub(rStr, item, reg)
    end
  end
  local eStr = bWithoutFilter and rStr or DefMgr:filterString(rStr)
  for _, idx in ipairs(idxArr) do
    local reg = string.format(skey, idx, idx)
    local item = items[idx]
    eStr = string.gsub(eStr, reg, item)
  end
  return eStr
end

function SvrCommentSystemInterface:MailJump(jump_to, noJumpToMail)
  local _, _, str, id1, id2, id3 = string.find(jump_to, "^(%w+)_(%d*)_?(%d*)_?(%d*)")
  if str ~= "comment" then
    ShowGameTips("mail message error", 3)
    return
  end
  id1 = tonumber(id1)
  if id1 then
    self.jump = 1
    getglobal("MailFrame"):Hide()
    local param = {id2 = id2, id3 = id3}
    ShowMiniWorksMapDetailByMapID(id1, {from = "comment", commentParam = param})
  end
  if noJumpToMail then
    self:ClearJump()
  end
end

function SvrCommentSystemInterface:OpenPlayerCenter(uin, closeCallBack)
  if MiniBaseManager and MiniBaseManager:isMiniBaseGame() then
    ShowGameTips(GetS(3479))
    return
  end
  closeCallBack = "function" == type(closeCallBack) and closeCallBack or function()
  end
  self.NeedShowArchview = true
  self:ShowArchview(false)
  OpenNewPlayerCenter(uin)
  PEC_SetCloseCallBack(closeCallBack)
  local playerCenterLevel = getglobal("PlayerExhibitionCenter"):GetFrameLevel()
  self:SetArchiveInfoFrameLevel(playerCenterLevel - 10)
end

function SvrCommentSystemInterface:GetNeedShowArchview()
  return self.NeedShowArchview
end

function SvrCommentSystemInterface:ShowArchview(isShow)
  if GetInst("UIManager"):GetCtrl("ArchiveInfoFrameEx") then
    if isShow then
      getglobal("ArchiveInfoFrameEx"):Show()
    else
      getglobal("ArchiveInfoFrameEx"):Hide()
    end
  end
  local ctrl = GetInst("MiniUIManager"):GetCtrl("MapCommentMainPageNew")
  if ctrl then
    ctrl.view.root:setVisible(isShow)
  end
  ctrl = GetInst("MiniUIManager"):GetCtrl("IndependentPageNew")
  if ctrl then
    ctrl.view.root:setVisible(isShow)
  end
  if isShow then
    self.NeedShowArchview = false
  end
end

function SvrCommentSystemInterface:CloseShowArchview()
  GetInst("MiniUIManager"):CloseUI("MapCommentMainPageNewAutoGen")
  GetInst("SvrCommentSystemInterface"):ClearJump()
  self.NeedShowArchview = false
end

function SvrCommentSystemInterface:SetArchiveInfoFrameLevel(level)
  if getglobal("ArchiveInfoFrameEx") and getglobal("ArchiveInfoFrameEx"):IsShown() then
    getglobal("ArchiveInfoFrameEx"):SetFrameLevel(level)
    getglobal("ArchiveInfoFrameExCloseBtn"):SetFrameLevel(level + 9)
  end
  if GetInst("MiniUIManager"):IsShown("ArchiveInfoDetailAutoGen") then
    GetInst("MiniUIManager"):GetCtrl("ArchiveInfoDetail"):SetFrameLevel(level)
  end
  self:SetArchiveCommentLevel(level)
end

function SvrCommentSystemInterface:GetArchiveInfoFrameLevel()
  if GetInst("MiniUIManager"):IsShown("ArchiveInfoDetailAutoGen") then
    return GetInst("MiniUIManager"):GetCtrl("ArchiveInfoDetail"):GetFrameLevel()
  elseif getglobal("ArchiveInfoFrameEx") then
    return getglobal("ArchiveInfoFrameEx"):GetFrameLevel()
  end
  return 3100
end

function SvrCommentSystemInterface:CloseArchiveInfoFrame()
  if IsUIFrameShown("ArchiveInfoFrameEx") then
    GetInst("UIManager"):Close("ArchiveInfoFrameEx")
  end
  GetInst("MiniUIManager"):CloseUI("ArchiveInfoDetailAutoGen")
end

function SvrCommentSystemInterface:IsArchiveInFrameShown()
  if ClientCurGame and ClientCurGame:isInGame() then
    return true
  end
  if GetInst("MiniUIManager"):IsShown("ArchiveInfoDetailAutoGen") then
    return true
  elseif getglobal("ArchiveInfoFrameEx") then
    return getglobal("ArchiveInfoFrameEx"):IsShown()
  end
  return false
end

function SvrCommentSystemInterface:SetArchiveCommentLevel(level)
  local ctrl = GetInst("MiniUIManager"):GetCtrl("MapCommentMainPageNew")
  if ctrl then
    ctrl.view.root:SetFrameStrata(FS_MEDIUM)
    ctrl.view.root:SetFrameLevel(level + 1)
    ctrl.view.input:SetFrameLevel(level + 5)
  end
  ctrl = GetInst("MiniUIManager"):GetCtrl("IndependentPageNew")
  if ctrl then
    ctrl.view.root:SetFrameStrata(FS_MEDIUM)
    ctrl.view.root:SetFrameLevel(level + 1)
    ctrl.input:SetFrameLevel(level + 5)
  end
  local commentCtrl = GetInst("MiniUIManager"):GetCtrl("MapCommentNew")
  if commentCtrl then
    commentCtrl.view.root:SetFrameLevel(level + 2)
    commentCtrl.secondPage:SetFrameLevel(level + 4)
  end
end

function SvrCommentSystemInterface:DoJump()
  if self.jump == 1 then
    JumpToMailFrame()
  end
  self:ClearJump()
end

function SvrCommentSystemInterface:ClearJump()
  self.jump = -1
end

function SvrCommentSystemInterface:IsOpenPlayer()
  do return true end
  local ret = false
  if ABTestMgr.IsABHitExpAccount and ABTestMgr.IsABHitExpAccount("exp_comment_gametime01") then
    ret = true
  end
  return ret
end

function SvrCommentSystemInterface:GetFilterTime()
  if ns_version and ns_version.commentConfig and ns_version.commentConfig.old_time then
    return ns_version.commentConfig.old_time
  end
  return 1662652800
end

function SvrCommentSystemInterface:InformSelectCallBack(name, uin)
  if not self.curInput then
    return
  end
  local input = self.curInput:getChildByPath("n20.m2_inputtext")
  input:setVisible(true)
  if not name or not uin then
    return
  end
  local text = input:getText()
  local idx = string.find(string.reverse(text), "@")
  if not idx then
    return
  end
  idx = #text - idx + 1
  input:setText(string.format("%s{%s:%d}%s", string.sub(text, 1, idx), name, uin, string.sub(text, idx + 1, #text)))
  self.inputInformData[uin] = name
  self:SetCurInputMode(CommentSystemInterface_TipsMode.edit)
  input:setFocus(true)
end
