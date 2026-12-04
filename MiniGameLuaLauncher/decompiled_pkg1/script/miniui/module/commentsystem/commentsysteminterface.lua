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

local CommentSystemInterface = Class("CommentSystemInterface")
local instance
CommentSystemInterface_InputMode = {
  first = 0,
  firstReply = 1,
  second = 2,
  secondPage = 3,
  secondPageReply = 4
}
CommentSystemInterface_TipsMode = {
  map = 0,
  first = 1,
  edit = 2,
  lostFocus = 3
}
CommentSystemInterface_Order = {time = "time", hot = "hot"}
CommentSystemInterfacePageReport = {
  scence = 48,
  worldid = 0,
  isOwn = 0
}

function CommentSystemInterface:GetInst()
  if instance == nil then
    instance = ClassList.CommentSystemInterface.instance()
  end
  return instance
end

function CommentSystemInterface:Init()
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

function CommentSystemInterface:initCommentInput(node, addCommentCallBack, textChangeCallBack)
  local inputCon = node:getController("inputTips")
  local input = node:getChild("input")
  local submitBt = node:getChild("submit")
  local cancelReply = node:getChild("cancelReply")
  local display = node:getChild("inputDisplay")
  local resetBt = node:getChildByPath("reponse.cancelReply")
  GetInst("MiniUIEventDispatcher"):addEventListener(input, UIEventType_GainFocus, function(obj, context)
    inputCon:setSelectedIndex(CommentSystemInterface_TipsMode.edit)
    self.shouldReport = true
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(input, UIEventType_LostFocus, function(obj, context)
    local input = self.curInput:getChild("input")
    local text = input:getText()
    local mode = node:getCustomData()
    if text ~= "" then
      self:LostFocuscallback(text)
    else
      self:ResetInput()
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(submitBt, UIEventType_Click, function(obj, context)
    local input = self.curInput:getChild("input")
    local text = string_trim(input:getText())
    local mode = self:GetCurMode()
    if addCommentCallBack then
      addCommentCallBack(text, mode)
    end
    self:HideReponse()
    self:SubmitResetInput()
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
    if self:GetCurMode() == CommentSystemInterface_InputMode.first then
      self:InputHandleClick(node)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(display, UIEventType_Click, function(obj, context)
    inputCon:setSelectedIndex(CommentSystemInterface_TipsMode.edit)
    local input = self.curInput:getChild("input")
    input:setFocus(true)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(resetBt, UIEventType_Click, function(obj, context)
    local mode = self:GetCurMode()
    if mode == CommentSystemInterface_InputMode.secondPage or mode == CommentSystemInterface_InputMode.secondPageReply then
      self:ShowOrHideInput(true, CommentSystemInterface_InputMode.secondPage)
    else
      self:ShowOrHideInput(true, CommentSystemInterface_InputMode.first)
    end
    self:ClearInput()
    context:stopPropagation()
  end)
end

function CommentSystemInterface:InitMapInput(node)
  local input = node:getChild("input")
  GetInst("MiniUIEventDispatcher"):addEventListener(input, UIEventType_TextChange, function(obj, context)
    self:InputOnTextChange(obj, context)
  end)
end

function CommentSystemInterface:ResetInput()
  local mode = self:GetCurMode()
  if mode == CommentSystemInterface_InputMode.secondPage or mode == CommentSystemInterface_InputMode.secondPageReply or CommentSystemInterface_InputMode.firstReply then
    self:SetCurInputMode(CommentSystemInterface_TipsMode.first)
  else
    self:ShowOrHideInput(true, CommentSystemInterface_InputMode.first)
  end
  self:ClearInput()
end

function CommentSystemInterface:SubmitResetInput()
  local mode = self:GetCurMode()
  if mode == CommentSystemInterface_InputMode.secondPage or mode == CommentSystemInterface_InputMode.secondPageReply then
    self:ShowOrHideInput(true, CommentSystemInterface_InputMode.secondPage)
  else
    self:ShowOrHideInput(true, CommentSystemInterface_InputMode.first)
  end
  self:ClearInput()
end

function CommentSystemInterface:SetCurInputMode(mode)
  if not self.curInput or not self.curInput.getController then
    return
  end
  local inputCon = self.curInput:getController("inputTips")
  if inputCon then
    inputCon:setSelectedIndex(mode)
  end
end

function CommentSystemInterface:GetCurMode()
  if not self.curInput then
    return
  end
  return self.curInput:getCustomData()
end

function CommentSystemInterface:SetCurInput(input)
  self.curInput = input
  self:ShowOrHideInput(false)
  if self.curInput and self.maxLen then
    self.curInput:getChild("input"):setMaxLength(self.maxLen)
  end
end

function CommentSystemInterface:GetCurInput(input)
  return self.curInput
end

function CommentSystemInterface:RemoveInput()
  self.curInput = nil
end

function CommentSystemInterface:ShowOrHideInput(b, mode, param)
  if not self.curInput then
    return
  end
  if b then
    mode = mode or CommentSystemInterface_InputMode.first
    self.curInput:setCustomData(mode)
    if mode ~= CommentSystemInterface_InputMode.first then
      self:SetCurInputMode(CommentSystemInterface_TipsMode.first)
      if param and param.uin and param.uin > 0 and param.isSecond then
        standReportEvent(CommentSystemInterfacePageReport.scence, "MINI_MAP_NEW_Comment", "ThirdCommentInput", "view", {
          cid = CommentSystemInterfacePageReport.worldid,
          standby1 = CommentSystemInterfacePageReport.isOwn
        })
      else
        standReportEvent(CommentSystemInterfacePageReport.scence, "MINI_MAP_NEW_Comment", "SecondCommentInput", "view", {
          cid = CommentSystemInterfacePageReport.worldid,
          standby1 = CommentSystemInterfacePageReport.isOwn
        })
      end
    else
      self:SetCurInputMode(CommentSystemInterface_TipsMode.map)
      standReportEvent(CommentSystemInterfacePageReport.scence, "MINI_MAP_NEW_Comment", "FirstCommentInput", "view", {
        cid = CommentSystemInterfacePageReport.worldid,
        standby1 = CommentSystemInterfacePageReport.isOwn
      })
    end
    if mode == CommentSystemInterface_InputMode.secondPageReply or mode == CommentSystemInterface_InputMode.firstReply then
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

function CommentSystemInterface:SetInputReponseText(name, text)
  local reponseText = self.curInput:getChildByPath("reponse.text")
  text = GetS(20609) .. name .. ":"
  reponseText:setText(text)
end

function CommentSystemInterface:ShowReponse(param)
  if not param then
    return
  end
  local con = self.curInput:getController("reponseCon")
  con:setSelectedIndex(1)
  self:SetInputReponseText(param.name, param.text)
  self.inputParam = param
end

function CommentSystemInterface:HideReponse()
  local con = self.curInput:getController("reponseCon")
  con:setSelectedIndex(0)
  self.inputParam.name = ""
  self.inputParam.text = ""
  self.inputParam.uin = 0
  self.inputParam.isSecond = true
end

function CommentSystemInterface:ClearInput()
  if self.curInput then
    local input = self.curInput:getChild("input")
    input:setText("")
  end
  self.inputInformData = {}
  self.finalText = ""
  self:SetSubmitEnable(false)
end

function CommentSystemInterface:GetCurParam()
  return self.inputParam
end

function CommentSystemInterface:InputHandleClick(node)
  standReportEvent(CommentSystemInterfacePageReport.scence, "MINI_MAP_NEW_Comment", "FirstCommentInput", "click", {
    cid = CommentSystemInterfacePageReport.worldid,
    standby1 = CommentSystemInterfacePageReport.isOwn
  })
  UIPackage:addPackage("miniui/miniworld/common")
  UIPackage:addPackage("miniui/miniworld/common_comp")
  UIPackage:addPackage("miniui/miniworld/c_miniwork")
  GetInst("MiniUIManager"):OpenUI("MakeComment", "miniui/miniworld/commentSystem", "MakeCommentAutoGen")
end

function CommentSystemInterface:SetSubmitEnable(b)
  if not self.curInput then
    return
  end
  local submitCon = self.curInput:getController("submitEnable")
  if b then
    submitCon:setSelectedIndex(1)
  else
    submitCon:setSelectedIndex(0)
  end
end

function CommentSystemInterface:SetHeadIcon(icon, border, realowneruin)
  if realowneruin == AccountManager:getUin() then
    local function pcallFunction()
      HeadCtrl:SetPlayerHeadIcoByUin(icon, realowneruin)
      
      local info = t_exhibition.playerinfo
      if info and border then
        local image = PEC_GetHeadFrameName(info.head_frame_id)
        border:setURL(image)
      end
    end
    
    pcall(pcallFunction)
    return
  end
  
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
end

function CommentSystemInterface:InsertNewLine(preText, text, limit)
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

function CommentSystemInterface:GetChNeedUtf8Length(text)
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

function CommentSystemInterface:chsize(char)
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

function CommentSystemInterface:Utf8sub(str, startChar, numChars, isChar, needJump)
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

function CommentSystemInterface:TailorText(str, startChar, numChars)
  local text, canEllips = self:Utf8sub(str, startChar, numChars, false)
  if not canEllips then
    return text .. "..."
  end
  return text
end

function CommentSystemInterface:ParseInformText(text, needText)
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
        text = string.gsub(text, item, string.format("[color=#0033FF][b]@%s[/b][/color] ", name))
      end
    end
  end
  return datalist, text
end

function CommentSystemInterface:CommentPageGetShowText(text, informat)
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

function CommentSystemInterface:GetDisplayTextAndInformPlayer(needText)
  if not self.curInput then
    return
  end
  local input = self.curInput:getChild("input")
  local text = input:getText()
  text = self:filterString(text)
  if self.firstAtCommentText then
    text = self.firstAtCommentText
    self.firstAtCommentText = nil
  end
  local dataTable, displayText = self:ParseInformText(text, needText)
  return dataTable, displayText
end

function CommentSystemInterface:InformSelectCallBack(name, uin)
  if not self.curInput then
    return
  end
  local input = self.curInput:getChild("input")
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

function CommentSystemInterface:AddAtData(name, uin, text)
  if not self.inputInformData[uin] then
    self.inputInformData[uin] = name
  end
  self.firstAtCommentText = text
end

function CommentSystemInterface:charsize(ch)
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

function CommentSystemInterface:utf8len(s)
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

function CommentSystemInterface:InputOnTextChange(context)
  local input = self.curInput:getChild("input")
  local text = input:getText()
  local stText = string_trim(text)
  if self:utf8len(stText) >= self.minLen then
    self:SetSubmitEnable(true)
  else
    self:SetSubmitEnable(false)
  end
  if self.shouldReport then
    if self.inputParam.uin > 0 and self.inputParam.isSecond then
      standReportEvent(CommentSystemInterfacePageReport.scence, "MINI_MAP_NEW_Comment", "ThirdCommentInput", "click", {
        cid = CommentSystemInterfacePageReport.worldid,
        standby1 = CommentSystemInterfacePageReport.isOwn
      })
    else
      standReportEvent(CommentSystemInterfacePageReport.scence, "MINI_MAP_NEW_Comment", "SecondCommentInput", "click", {
        cid = CommentSystemInterfacePageReport.worldid,
        standby1 = CommentSystemInterfacePageReport.isOwn
      })
    end
    self.shouldReport = false
  end
  local lastSelChar = string.sub(text, #text, #text)
  if lastSelChar == "@" then
    standReportEvent(CommentSystemInterfacePageReport.scence, "MINI_MAP_NEW_Comment", "AtUser", "click", {
      cid = CommentSystemInterfacePageReport.worldid,
      standby1 = CommentSystemInterfacePageReport.isOwn
    })
    GetInst("MiniUIManager"):OpenUI("FriendSearch", "miniui/miniworld/commentSystem", "FriendSearchAutoGen")
    input:setVisible(false)
  end
end

function CommentSystemInterface:LostFocuscallback(text)
  local self = GetInst("CommentSystemInterface")
  if not self.curInput then
    return
  end
  self.finalText = self:filterString(text)
  local mode = self:GetCurMode()
  local _, atext = self:ParseInformText(self.finalText, true)
  local displayText = self.curInput:getChildByPath("inputDisplay.text")
  displayText:setText(atext)
end

function CommentSystemInterface:filterString(text)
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

function CommentSystemInterface:filterString2(text, bWithoutFilter)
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

function CommentSystemInterface:MailJump(jump_to)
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
end

function CommentSystemInterface:OpenPlayerCenter(uin)
  if MiniBaseManager and MiniBaseManager:isMiniBaseGame() then
    ShowGameTips(GetS(3479))
    return
  end
  threadpool:work(function()
    OpenNewPlayerCenter(uin)
    self.NeedShowArchview = true
    self:ShowArchview(false)
  end)
end

function CommentSystemInterface:GetNeedShowArchview()
  return self.NeedShowArchview
end

function CommentSystemInterface:ShowArchview(isShow)
  local ctrl = GetInst("MiniUIManager"):GetCtrl("MapCommentMainPage")
  if ctrl then
    ctrl.view.root:setVisible(isShow)
  end
  ctrl = GetInst("MiniUIManager"):GetCtrl("IndependentPage")
  if ctrl then
    ctrl.view.root:setVisible(isShow)
  elseif GetInst("UIManager"):GetCtrl("ArchiveInfoFrameEx") then
    if isShow then
      getglobal("ArchiveInfoFrameEx"):Show()
    else
      getglobal("ArchiveInfoFrameEx"):Hide()
    end
  end
  if isShow then
    self.NeedShowArchview = false
  end
end

function CommentSystemInterface:CloseShowArchview()
  GetInst("MiniUIManager"):CloseUI("MapCommentMainPageAutoGen")
  GetInst("CommentSystemInterface"):ClearJump()
  self.NeedShowArchview = false
end

function CommentSystemInterface:SetArchiveCommentLevel(level)
  local ctrl = GetInst("MiniUIManager"):GetCtrl("MapCommentMainPage")
  if ctrl then
    ctrl.view.root:SetFrameStrata(FS_MEDIUM)
    ctrl.view.root:SetFrameLevel(level + 1)
    ctrl.view.input:SetFrameLevel(level + 5)
    ctrl.view.list:SetFrameLevel(level + 4)
  end
  ctrl = GetInst("MiniUIManager"):GetCtrl("IndependentPage")
  if ctrl then
    ctrl.view.root:SetFrameStrata(FS_MEDIUM)
    ctrl.view.root:SetFrameLevel(level + 1)
    ctrl.view.list:SetFrameLevel(-1)
    ctrl.input:SetFrameLevel(-1)
  end
  local commentCtrl = GetInst("MiniUIManager"):GetCtrl("MapComment")
  commentCtrl.secondPage:SetFrameLevel(level + 4)
end

function CommentSystemInterface:DoJump()
  if self.jump == 1 then
    JumpToMailFrame()
  end
  self:ClearJump()
end

function CommentSystemInterface:ClearJump()
  self.jump = -1
end
