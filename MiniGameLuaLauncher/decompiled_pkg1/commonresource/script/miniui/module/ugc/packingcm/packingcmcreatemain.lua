local PackingCMCreateMain = ClassEx("PackingCMCreateMain")

function PackingCMCreateMain:Create(param)
  return ClassList.PackingCMCreateMain.new(param)
end

function PackingCMCreateMain:Init(param)
  self.root = param.root
  self.parent = param.parent
  self.CREATE_TIME_OUT = 10
  self.createTime = -1
end

function PackingCMCreateMain:Start()
  self:LinkUI()
  self:RegisterEvents()
end

function PackingCMCreateMain:OnShow(param)
  self:ShowUI()
  self.createTime = -1
  self.param = param
  self.packingMode = param.packingMode
  self:UnRegGenerateSchedule()
end

function PackingCMCreateMain:LinkUI()
  self.widgets = {}
  self.widgets.mainPanel = self.root:getChildByPath("confrimBox")
  self.widgets.closeBtn = self.widgets.mainPanel:getChildByPath("button_close")
  self.widgets.okBtn = self.widgets.mainPanel:getChildByPath("button_sure")
  self.widgets.nameEdit = self.widgets.mainPanel:getChildByPath("nameEdit")
  self.widgets.descEdit = self.widgets.mainPanel:getChildByPath("descEdit")
end

function PackingCMCreateMain:Reset()
  self.root:setVisible(false)
end

function PackingCMCreateMain:onRemove()
  self:UnRegisterEvents()
end

function PackingCMCreateMain:GetEvents()
  local events = {}
  return events
end

function PackingCMCreateMain:RegisterEvents()
  self.evKeyCloseBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.closeBtn, UIEventType_Click, function(obj, context)
    if self.OnCloseBtnClicked then
      self:OnCloseBtnClicked()
    end
  end)
  self.evKeyOKBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.okBtn, UIEventType_Click, function(obj, context)
    if self.OkBtnClicked then
      self:OkBtnClicked()
    end
  end)
  self.evKeyNameEditLostFocus = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.nameEdit, UIEventType_LostFocus, function(obj, context)
    if self.NameEditLostFocus then
      self:NameEditLostFocus()
    end
  end)
  self.evKeyDescEditLostFocus = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.descEdit, UIEventType_LostFocus, function(obj, context)
    if self.DescEditLostFocus then
      self:DescEditLostFocus()
    end
  end)
end

function PackingCMCreateMain:UnRegisterEvents()
  if self.evKeyCloseBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.closeBtn, self.evKeyCloseBtnClicked)
    self.evKeyCloseBtnClicked = nil
  end
  if self.evKeyOKBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.okBtn, self.evKeyOKBtnClicked)
    self.evKeyOKBtnClicked = nil
  end
  if self.evKeyNameEditLostFocus then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.nameEdit, self.evKeyNameEditLostFocus)
    self.evKeyNameEditLostFocus = nil
  end
  if self.evKeyDescEditLostFocus then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.evKeyDescEditLostFocus, self.evKeyDescEditLostFocus)
    self.evKeyDescEditLostFocus = nil
  end
end

function PackingCMCreateMain:GetCreateTime()
  return self.createTime
end

function PackingCMCreateMain:SetCreateTime(time)
  self.createTime = time
end

function PackingCMCreateMain:ShowUI()
  self.root:setVisible(true)
  self.widgets.nameEdit:setText("")
  self.widgets.descEdit:setText("")
end

function PackingCMCreateMain:OnCloseBtnClicked()
  self:Reset()
end

function PackingCMCreateMain:OkBtnClicked()
  local nameString = self.widgets.nameEdit:getText()
  if CheckFilterString(nameString) then
    self.widgets.nameEdit:setText("")
    ShowGameTips(GetS(121), 3)
    return
  end
  local descString = self.widgets.descEdit:getText()
  if CheckFilterString(descString) then
    self.widgets.descEdit:setText("")
    ShowGameTips(GetS(121), 3)
    return
  end
  local data = {
    x = 0,
    y = 0,
    z = 0,
    rotateType = 0
  }
  if self.param then
    data = self.param
  end
  if CustomModelPacking:isSecondaryCreation() then
    MessageBox(5, GetS(16130), function(btn)
      if btn == "left" then
        CustomModelPacking:requestCreatePackingFcm(nameString, descString, data.x, data.y, data.z, data.rotateType)
        ShowLoadLoopFrame3(true, "file:PackingCMCreateMain -- func:OkBtnClicked 1")
        self:SetCreateTime(0)
        self:RegGenerateSchedule()
      elseif btn == "right" then
      end
    end)
  else
    CustomModelPacking:requestCreatePackingFcm(nameString, descString, data.x, data.y, data.z, data.rotateType)
    ShowLoadLoopFrame3(true, "file:PackingCMCreateMain -- func:OkBtnClicked 2")
    self:SetCreateTime(0)
    self:RegGenerateSchedule()
  end
end

function PackingCMCreateMain:NameEditLostFocus()
  local text = DefMgr:filterString(self.widgets.nameEdit:getText(), false)
  self.widgets.nameEdit:setText(text)
end

function PackingCMCreateMain:DescEditLostFocus()
  local text = DefMgr:filterString(self.widgets.descEdit:getText(), false)
  self.widgets.descEdit:setText(text)
end

function PackingCMCreateMain:CreatePackingCMResultHandle(result)
  ShowLoadLoopFrame3(false)
  if result == 1 then
    local mode = 1
    if self.packingMode then
      mode = self.packingMode
    end
    local gameType = AccountManager:getMultiPlayer() > 0 and "multi" or "single"
    statisticsGameEventNew(30200, mode, gameType)
    if self.parent then
      self.parent:OnCloseBtnClicked()
    end
    self:UnRegGenerateSchedule()
  else
    ShowGameTips("createPackingCM fail (" .. result .. ")")
  end
end

function PackingCMCreateMain:OnUpdate()
  local createTime = self:GetCreateTime()
  if 0 <= createTime then
    createTime = createTime + 1
    if createTime >= self.CREATE_TIME_OUT then
      ShowLoadLoopFrame3(false)
      ShowGameTips(GetS(16022))
      self:SetCreateTime(-1)
      self:UnRegGenerateSchedule()
    else
      self:SetCreateTime(createTime)
    end
  end
end

function PackingCMCreateMain:UnRegGenerateSchedule()
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    self.schedulerKey = nil
  end
end

function PackingCMCreateMain:RegGenerateSchedule()
  self:UnRegGenerateSchedule()
  self.schedulerKey = GetInst("MiniUIScheduler"):regGloabel(function()
    self:OnUpdate()
  end, 1, -1, 1, false)
end
