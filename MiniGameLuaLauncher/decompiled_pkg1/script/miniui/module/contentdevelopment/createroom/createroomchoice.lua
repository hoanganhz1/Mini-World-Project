local CreateRoomChoice = Class("CreateRoomChoice")
local instance

function CreateRoomChoice:GetInst()
  if instance == nil then
    instance = ClassList.CreateRoomChoice.instance()
  end
  return instance
end

function CreateRoomChoice:Init()
  self.peopleNum = {
    1,
    2,
    3,
    4,
    5,
    6,
    10,
    20,
    30,
    40
  }
  self.authority = {6, 7}
  self.style = {
    1,
    2,
    3
  }
  self.inviteBtn = nil
end

function CreateRoomChoice:GetMaxPeopleCount(node)
  local peopleNumCon = node:getController("peopleNumCon")
  local index = peopleNumCon:getSelectedIndex()
  return self.peopleNum[index] or 6
end

function CreateRoomChoice:InitMaxPeopleCount(node)
  local peopleNumCon = node:getController("peopleNumCon")
  peopleNumCon:setSelectedIndex(6)
end

function CreateRoomChoice:GetAuthority(node)
  local authorityCon = node:getController("authorityCon")
  local index = authorityCon:getSelectedIndex()
  return self.authority[index] or 6
end

function CreateRoomChoice:InitAuthority(node)
  local authorityCon = node:getController("authorityCon")
  authorityCon:setSelectedIndex(1)
end

function CreateRoomChoice:GetStyle(node)
  local styleCon = node:getController("styleCon")
  local index = styleCon:getSelectedIndex()
  return self.style[index]
end

function CreateRoomChoice:InitStyle(node)
  local styleCon = node:getController("styleCon")
  styleCon:setSelectedIndex(0)
  if get_game_lang() == gb_enumLang.LANGUAGE_PTB then
    for i = 1, 3 do
      local styleChoice = node:getChildByPath("styleChoice" .. i)
      local title = styleChoice:getChild("title")
      title:setFontSize(17)
    end
  end
end

function CreateRoomChoice:GetPassWord(node)
  local bt = node:getChildByPath("passwordCheckBt.checkBt")
  if not bt:isSelected() or not bt:isVisible() then
    return ""
  end
  local passWord = node:getChildByPath("passwordCheckBt.input.input")
  return passWord:getText()
end

function CreateRoomChoice:InitPassWord(node)
  local passWord = node:getChildByPath("passwordCheckBt.input.input")
  passWord:setKeyboardType(9216)
  passWord:setText("")
  passWord:setPassword(true)
  local bt = node:getChildByPath("passwordCheckBt.checkBt")
  bt:setSelected(false)
end

function CreateRoomChoice:GetBackUp(node)
  local bt = node:getChild("backUpSwitch")
  return bt:isSelected() and bt:isVisible()
end

function CreateRoomChoice:initBackUp(node)
  local bt = node:getChild("backUpSwitch")
  return bt:setSelected(false)
end

function CreateRoomChoice:SetNoBackAndPassWord(node, value)
  local names = {
    "passwordGroup",
    "backUp"
  }
  if value then
    value = false
  else
    value = true
  end
  for index, name in ipairs(names) do
    local obj = node:getChild(name)
    if obj then
      obj:setVisible(value)
    end
  end
end

function CreateRoomChoice:EncryPtPassWord(root, encrypt)
  local passWord = tolua.cast(root:getChildByPath("passwordCheckBt.input.input"), "miniui.GTextInput")
  passWord:setPassword(encrypt)
end

function CreateRoomChoice:OrginizationParam(node, t)
  t = t or {}
  t.maxPeople = self:GetMaxPeopleCount(node)
  t.authority = self:GetAuthority(node)
  t.style = self:GetStyle(node)
  t.password = self:GetPassWord(node)
  t.backUp = self:GetBackUp(node)
  return t
end

function CreateRoomChoice:InitParam(node, noBackAndPassWord)
  self:InitPassWord(node)
  self:InitStyle(node)
  self:InitAuthority(node)
  self:InitMaxPeopleCount(node)
  self:initBackUp(node)
  local noUseText = node:getChild("noUse")
  local group = noUseText:getGroup()
  if GetClientInfo():isPC() then
    group:setVisible(true)
  else
    group:setVisible(false)
  end
  self:SetNoBackAndPassWord(node, noBackAndPassWord)
end

function CreateRoomChoice:InitCallBacks(node, sceneId)
  local peopleNumChoice1 = node:getChild("peopleNumChoice1")
  local peopleNumChoice2 = node:getChild("peopleNumChoice2")
  local peopleNumChoice3 = node:getChild("peopleNumChoice3")
  local peopleNumChoice4 = node:getChild("peopleNumChoice4")
  local peopleNumChoice5 = node:getChild("peopleNumChoice5")
  local peopleNumChoice6 = node:getChild("peopleNumChoice6")
  local peopleNumChoice10 = node:getChild("peopleNumChoice10")
  local peopleNumChoice20 = node:getChild("peopleNumChoice20")
  local peopleNumChoice30 = node:getChild("peopleNumChoice30")
  local peopleNumChoice40 = node:getChild("peopleNumChoice40")
  local authoryChoice1 = node:getChild("authoryChoice1")
  local authoryChoice2 = node:getChild("authoryChoice2")
  local styleChoice1 = node:getChild("styleChoice1")
  local styleChoice2 = node:getChild("styleChoice2")
  local styleChoice3 = node:getChild("styleChoice3")
  local passwordCheckBtCheckBt = node:getChildByPath("passwordCheckBt.checkBt")
  local passwordCheckBtInputN1 = node:getChildByPath("passwordCheckBt.input.n1")
  local backUpSwitch = node:getChild("backUpSwitch")
  local btn_invite = node:getChild("btn_invite")
  local inviteText = node:getChild("inviteText")
  local bShowInvite = CreateRoomInviteFriendMgr:loadSwitchConfig()
  btn_invite:setVisible(bShowInvite)
  inviteText:setVisible(bShowInvite)
  self.inviteBtn = btn_invite
  local passWordInput = node:getChildByPath("passwordCheckBt.input.input")
  GetInst("MiniUIEventDispatcher"):addEventListener(peopleNumChoice1, UIEventType_Click, function(obj, context)
    standReportEvent(sceneId, "ROOM_SETTINGS", "MaxMember", "click", {standby1 = 1})
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(peopleNumChoice2, UIEventType_Click, function(obj, context)
    standReportEvent(sceneId, "ROOM_SETTINGS", "MaxMember", "click", {standby1 = 2})
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(peopleNumChoice3, UIEventType_Click, function(obj, context)
    standReportEvent(sceneId, "ROOM_SETTINGS", "MaxMember", "click", {standby1 = 3})
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(peopleNumChoice4, UIEventType_Click, function(obj, context)
    standReportEvent(sceneId, "ROOM_SETTINGS", "MaxMember", "click", {standby1 = 4})
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(peopleNumChoice5, UIEventType_Click, function(obj, context)
    standReportEvent(sceneId, "ROOM_SETTINGS", "MaxMember", "click", {standby1 = 5})
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(peopleNumChoice6, UIEventType_Click, function(obj, context)
    standReportEvent(sceneId, "ROOM_SETTINGS", "MaxMember", "click", {standby1 = 6})
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(peopleNumChoice10, UIEventType_Click, function(obj, context)
    standReportEvent(sceneId, "ROOM_SETTINGS", "MaxMember", "click", {standby1 = 10})
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(peopleNumChoice20, UIEventType_Click, function(obj, context)
    standReportEvent(sceneId, "ROOM_SETTINGS", "MaxMember", "click", {standby1 = 20})
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(peopleNumChoice30, UIEventType_Click, function(obj, context)
    standReportEvent(sceneId, "ROOM_SETTINGS", "MaxMember", "click", {standby1 = 30})
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(peopleNumChoice40, UIEventType_Click, function(obj, context)
    standReportEvent(sceneId, "ROOM_SETTINGS", "MaxMember", "click", {standby1 = 40})
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(authoryChoice1, UIEventType_Click, function(obj, context)
    standReportEvent(sceneId, "ROOM_SETTINGS", "RoomAuthority", "click", {standby1 = 1})
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(authoryChoice2, UIEventType_Click, function(obj, context)
    standReportEvent(sceneId, "ROOM_SETTINGS", "RoomAuthority", "click", {standby1 = 2})
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(styleChoice1, UIEventType_Click, function(obj, context)
    standReportEvent(sceneId, "ROOM_SETTINGS", "GameStyle", "click", {standby1 = 1})
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(styleChoice2, UIEventType_Click, function(obj, context)
    standReportEvent(sceneId, "ROOM_SETTINGS", "GameStyle", "click", {standby1 = 2})
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(styleChoice3, UIEventType_Click, function(obj, context)
    standReportEvent(sceneId, "ROOM_SETTINGS", "GameStyle", "click", {standby1 = 3})
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(passWordInput, UIEventType_Click, function(obj, context)
    standReportEvent(sceneId, "ROOM_SETTINGS", "PassWordInput", "click")
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(passwordCheckBtCheckBt, UIEventType_Click, function(obj, context)
    standReportEvent(sceneId, "ROOM_SETTINGS", "LockButton", "click")
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(backUpSwitch, UIEventType_Click, function(obj, context)
    standReportEvent(sceneId, "ROOM_SETTINGS", "BackUpButton", "click", {button_state = button_state})
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(btn_invite, UIEventType_Click, function(obj, context)
    self:showInviteFriendView(sceneId)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(passwordCheckBtInputN1, UIEventType_Click, function(obj, context)
    self:EncryPtPassWord(node, not obj:isSelected())
  end)
end

function CreateRoomChoice:showInviteFriendView(sceneid)
  local function closeCallback()
    self:ShowInviteBtnState()
  end
  
  GetInst("UIManager"):Open("CreateRoomInviteFriend", {sceneid = sceneid, closecb = closeCallback})
  getglobal("CreateRoomInviteFriend"):SetFrameLevel(9999)
end

function CreateRoomChoice:ViewReport(sceneId)
  standReportEvent(sceneId, "ROOM_SETTINGS", "MaxMember", "view")
  standReportEvent(sceneId, "ROOM_SETTINGS", "RoomAuthority", "view")
  standReportEvent(sceneId, "ROOM_SETTINGS", "GameStyle", "view")
  standReportEvent(sceneId, "ROOM_SETTINGS", "PassWordInput", "view")
  standReportEvent(sceneId, "ROOM_SETTINGS", "BackUpButton", "view")
end

function CreateRoomChoice:ShowInviteBtnState()
  if not self.inviteBtn then
    return
  end
  local isHasInviteFriend = CreateRoomInviteFriendMgr:isHasInvitedFriend()
  local textView = self.inviteBtn:getChild("title")
  if isHasInviteFriend then
    textView:setText(GetS(111720))
  else
    textView:setText(GetS(3044))
  end
end
