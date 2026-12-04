local CreateRoomChoiceNew = Class("CreateRoomChoiceNew")
local instance

function CreateRoomChoiceNew:GetInst()
  if instance == nil then
    instance = ClassList.CreateRoomChoiceNew.instance()
    instance:AfterInit()
  end
  return instance
end

function CreateRoomChoiceNew:AfterInit()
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
  self.preinstallRoomNameCnt = 3
  self.preinstallRoomName = {}
  self.cacheRoomName = nil
  self.defaultPreiRoomNameId = 0
  self.label = 0
end

function CreateRoomChoiceNew:GetRoomNameCfg(forceReset)
  if #self.preinstallRoomName == 0 or forceReset then
    self.preinstallRoomName = GetInst("PreinstallRoomNameMgrNew"):PopRandomName(self.preinstallRoomNameCnt)
  end
  return self.preinstallRoomName
end

function CreateRoomChoiceNew:IsSupportPreName()
  return false
end

function CreateRoomChoiceNew:InitRoomName(node, sceneId, notTiggerEvent)
  local cfg = self:GetRoomNameCfg()
  local supprotRoomName = node:getController("SupprotRoomName")
  local nameCon = node:getController("nameCon")
  local tiggerEvet = not notTiggerEvent
  if not self:IsSupportPreName() or #cfg == 0 then
    supprotRoomName:setSelectedIndex(2)
    nameCon:setSelectedIndex(0)
  else
    supprotRoomName:setSelectedIndex(1)
    nameCon:setSelectedIndex(0, tiggerEvet)
    local curW, cap, limitW = 0, 12, 430
    for index = 1, 4 do
      local bt = node:getChild("nameChoice" .. index)
      bt:setVisible(false)
      if cfg[index] then
        bt:setTitle(cfg[index].name)
        local newW = curW + bt:getWidth() + cap
        if limitW >= newW then
          curW = newW
          bt:setVisible(true)
          if sceneId then
            self:ReportAboutName(node, sceneId, "ROOM_SETTINGS", "PresetName", "view", {
              standby1 = cfg[index].id
            })
          end
        end
      end
    end
  end
end

function CreateRoomChoiceNew:GetRoomName(node, t)
  t = t or {}
  local cache = self.cacheRoomName or self:GetSelectRoomName(node)
  t.preinstallRnId = cache.id
  t.preinstallShowName = cache.name
end

function CreateRoomChoiceNew:GetNameInputObjText(node)
  local input_roomname = node:getChild("input_roomname")
  local inputText = input_roomname:getText()
  inputText = self:FilterSpCharFlag(inputText)
  local filterScoreFailed = FilterMgr.GetFilterScore(inputText)
  local filterString = DefMgr:filterString(inputText)
  input_roomname:setText(filterString or "")
  return filterString, inputText ~= filterString or filterScoreFailed
end

function CreateRoomChoiceNew:FilterSpCharFlag(text)
  if "string" == type(text) then
    text = string.gsub(text, "[%c%z%s]", "")
    text = string.gsub(text, "\227\128\130", "")
    text = string.gsub(text, "\239\188\159", "")
    text = string.gsub(text, "\239\188\129", "")
    text = string.gsub(text, "\239\188\140", "")
    text = string.gsub(text, "\227\128\129", "")
    text = string.gsub(text, "\239\188\155", "")
    text = string.gsub(text, "\227\128\138", "")
    text = string.gsub(text, "\227\128\139", "")
    text = string.gsub(text, "\239\188\154", "")
    text = string.gsub(text, "\226\128\156", "")
    text = string.gsub(text, "\226\128\157", "")
    text = string.gsub(text, "\226\128\152", "")
    text = string.gsub(text, "\226\128\153", "")
    text = string.gsub(text, "\239\188\136", "")
    text = string.gsub(text, "\239\188\137", "")
    text = string.gsub(text, "\226\128\148\226\128\148", "")
    text = string.gsub(text, "\239\191\165", "")
    text = string.gsub(text, "\226\128\166", "")
    text = string.gsub(text, "\239\189\155", "")
    text = string.gsub(text, "\239\189\157", "")
    text = string.gsub(text, "\227\128\144", "")
    text = string.gsub(text, "\227\128\145", "")
    return text
  end
  return ""
end

function CreateRoomChoiceNew:GetSelectRoomName(node)
  local supprotRoomName = node:getController("SupprotRoomName")
  local nameCon = node:getController("nameCon")
  if supprotRoomName:getSelectedIndex() >= 1 then
    local inputText = self:GetNameInputObjText(node)
    if 0 < #inputText then
      return {id = -1, name = inputText}
    end
    local cfg = self:GetRoomNameCfg()
    local idx = nameCon:getSelectedIndex()
    if cfg[idx] then
      return cfg[idx]
    end
  end
  return self:GetDefaultRoomName()
end

function CreateRoomChoiceNew:GetMaxPeopleCount(node)
  local peopleNumCon = node:getController("peopleNumCon")
  local index = peopleNumCon:getSelectedIndex()
  return self.peopleNum[index] or 6
end

function CreateRoomChoiceNew:InitMaxPeopleCount(node)
  local peopleNumCon = node:getController("peopleNumCon")
  peopleNumCon:setSelectedIndex(6)
end

function CreateRoomChoiceNew:GetAuthority(node)
  local authorityCon = node:getController("authorityCon")
  local index = authorityCon:getSelectedIndex()
  return self.authority[index] or 6
end

function CreateRoomChoiceNew:InitAuthority(node)
  local authorityCon = node:getController("authorityCon")
  authorityCon:setSelectedIndex(1)
end

function CreateRoomChoiceNew:GetStyle(node)
  local styleCon = node:getController("styleCon")
  local index = styleCon:getSelectedIndex()
  return self.style[index]
end

function CreateRoomChoiceNew:InitStyle(node)
  local styleCon = node:getController("styleCon")
  styleCon:setSelectedIndex(0)
end

function CreateRoomChoiceNew:SupportCustomRoomNameInput()
  do return true end
  local tb = GetComPolicy("customRoomName")
  if not ABTestMgr.IsABHitExpAccount("exp_rec_room_01") then
    return false
  end
  if "table" == type(tb) then
    return tb.inputSwitch
  end
  return true
end

function CreateRoomChoiceNew:SetPersonalCloudMode(node, value)
  local input_roomname = node:getChild("input_roomname")
  if input_roomname then
    if value then
      input_roomname:setTouchable(false)
      input_roomname:setText("")
      input_roomname:setPrompt("")
      self:RefreshCurName(node, true)
    else
      input_roomname:setTouchable(true)
      self:RefreshCurName(node, true)
    end
    if not self:SupportCustomRoomNameInput() then
      input_roomname:setTouchable(false)
    end
  end
end

function CreateRoomChoiceNew:GetPassWord(node)
  local bt = node:getChildByPath("passwordCheckBt.checkBt")
  if not bt:isSelected() or not bt:isVisible() then
    return ""
  end
  local passWord = node:getChildByPath("passwordCheckBt.input.input")
  return passWord:getText()
end

function CreateRoomChoiceNew:InitPassWord(node)
  local passWord = node:getChildByPath("passwordCheckBt.input.input")
  passWord:setKeyboardType(9216)
  passWord:setText("")
  passWord:setPassword(true)
  local bt = node:getChildByPath("passwordCheckBt.checkBt")
  bt:setSelected(false)
end

function CreateRoomChoiceNew:GetBackUp(node)
  local bt = node:getChild("backUpSwitch")
  return bt:isSelected() and bt:isVisible()
end

function CreateRoomChoiceNew:initBackUp(node)
  local bt = node:getChild("backUpSwitch")
  return bt:setSelected(false)
end

function CreateRoomChoiceNew:SetNoBackAndPassWord(node, value)
  local names = {
    "backUpText",
    "backUpSwitch"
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

function CreateRoomChoiceNew:EncryPtPassWord(root, encrypt)
  local passWord = tolua.cast(root:getChildByPath("passwordCheckBt.input.input"), "miniui.GTextInput")
  passWord:setPassword(encrypt)
end

function CreateRoomChoiceNew:RefreshPreinstallRoomName(node, sceneId)
  self:GetRoomNameCfg(true)
  self:InitRoomName(node, sceneId, true)
end

function CreateRoomChoiceNew:OrginizationParam(node, t)
  t = t or {}
  t.maxPeople = self:GetMaxPeopleCount(node)
  t.authority = self:GetAuthority(node)
  t.style = self:GetStyle(node)
  t.password = self:GetPassWord(node)
  t.backUp = self:GetBackUp(node)
  self:GetRoomName(node, t)
  return t
end

function CreateRoomChoiceNew:SetLabel(node, label, sceneId)
  label = tonumber(label)
  if label then
    self.label = label
    self.cacheRoomName = nil
    self:GetRoomNameCfg()
    self:InitRoomName(node, sceneId)
    self:RefreshCurName(node, false, sceneId)
  end
end

function CreateRoomChoiceNew:InitParam(node, noBackAndPassWord, label, sceneId)
  MiniLog("LwtaoP CreateRoomChoiceNew 1")
  self.cacheRoomName = nil
  self:SetLabel(node, label)
  self:InitPassWord(node)
  self:InitStyle(node)
  self:InitAuthority(node)
  self:InitMaxPeopleCount(node)
  self:initBackUp(node)
  self:InitRoomName(node, sceneId)
  self:RefreshCurName(node, false, sceneId)
  local noUseText = node:getChild("noUse")
  local group = noUseText:getGroup()
  if GetClientInfo():isPC() then
    group:setVisible(true)
  else
    group:setVisible(false)
  end
  self:SetNoBackAndPassWord(node, noBackAndPassWord)
  local input_roomname = node:getChild("input_roomname")
  if input_roomname and not self:SupportCustomRoomNameInput() then
    input_roomname:setTouchable(false)
  end
end

function CreateRoomChoiceNew:InitCallBacks(node, sceneId)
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
  local passWordInput = node:getChildByPath("passwordCheckBt.input.input")
  local nameRefreshBtn = node:getChildByPath("nameRefreshBtn")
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
  GetInst("MiniUIEventDispatcher"):addEventListener(passwordCheckBtInputN1, UIEventType_Click, function(obj, context)
    self:EncryPtPassWord(node, not obj:isSelected())
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(nameRefreshBtn, UIEventType_Click, function(obj, context)
    self:RefreshPreinstallRoomName(node, sceneId)
  end)
  local nameCon = node:getController("nameCon")
  local input_roomname = node:getChild("input_roomname")
  GetInst("MiniUIEventDispatcher"):addEventListener(nameCon, UIEventType_Changed, function(obj, context)
    if nameCon:getSelectedIndex() > 0 then
      input_roomname:setText("")
    end
    local id = self:RefreshCurName(node, true, sceneId) or 0
    if 0 < id then
      self:ReportAboutName(node, sceneId, "ROOM_SETTINGS", "PresetName", "click", {standby1 = id})
    end
  end, true)
  GetInst("MiniUIEventDispatcher"):addEventListener(input_roomname, UIEventType_LostFocus, function(obj, context)
    local inputText, isSensitive = self:GetNameInputObjText(node)
    if isSensitive then
      input_roomname:setText("")
      inputText = ""
      ShowGameTipsWithoutFilter(GetS(28604))
    end
    if 0 < #inputText then
      nameCon:setSelectedIndex(0, false)
    end
    self:RefreshCurName(node, true, sceneId)
  end)
end

function CreateRoomChoiceNew:ViewReport(sceneId)
  standReportEvent(sceneId, "ROOM_SETTINGS", "MaxMember", "view")
  standReportEvent(sceneId, "ROOM_SETTINGS", "RoomAuthority", "view")
  standReportEvent(sceneId, "ROOM_SETTINGS", "GameStyle", "view")
  standReportEvent(sceneId, "ROOM_SETTINGS", "PassWordInput", "view")
  standReportEvent(sceneId, "ROOM_SETTINGS", "BackUpButton", "view")
end

function CreateRoomChoiceNew:RefreshCurName(node, cleanCache, sceneId)
  if tolua.isnull(node) then
    return
  end
  local input_roomname = node:getChild("input_roomname")
  if tolua.isnull(input_roomname) then
    return
  end
  if cleanCache then
    self.cacheRoomName = nil
  end
  if not self.cacheRoomName then
    local curNameCfg = self:GetSelectRoomName(node)
    self.cacheRoomName = curNameCfg
    if sceneId and self.cacheRoomName then
      local standby1 = self.cacheRoomName.id and self.cacheRoomName.id > 0 and 1 or 0
      self:ReportAboutName(node, sceneId, "ROOM_SETTINGS", "RoomNameInput", "view", {standby1 = standby1})
    end
  end
  if self.cacheRoomName.id >= 0 then
    input_roomname:setPrompt(string.format("[color=#FFFFFF]%s [/color]", tostring(self.cacheRoomName.name)))
    input_roomname:setText("")
  else
    input_roomname:setPrompt("")
    input_roomname:setText(tostring(self.cacheRoomName.name))
  end
  return self.cacheRoomName.id
end

function CreateRoomChoiceNew:GetDefaultRoomName()
  local ret = {}
  ret.id = self.defaultPreiRoomNameId
  if self.label and self.label > 0 then
    ret.name = GetS("28838", tostring(AccountManager:getNickName()), GetInst("MapKindMgr"):GetKindName(self.label))
  else
    ret.name = GetS("28838", tostring(AccountManager:getNickName()), "")
  end
  return ret
end

function CreateRoomChoiceNew:ReportAboutName(node, sID, cID, oID, event, eventTb)
  if not tolua.isnull(node) then
    local supprotRoomName = node:getController("SupprotRoomName")
    if supprotRoomName and supprotRoomName:getSelectedIndex() == 1 then
      standReportEvent(sID, cID, oID, event, eventTb)
    end
  end
end
