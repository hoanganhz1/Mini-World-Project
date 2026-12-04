local UIEditorSaveAsTemplate = ClassEx("UIEditorSaveAsTemplate", ClassList.UIEditorBaseNode)

function UIEditorSaveAsTemplate:Init(param)
  self:initData(param)
  self:initUI(param)
end

function UIEditorSaveAsTemplate:initData(param)
  self.parent = param.parent
  self._editorInfo = GetInst("UIEditorInfo")
  self._model = GetInst("UIEditorModelManager"):getCurOpenModel()
end

function UIEditorSaveAsTemplate:initUI(param)
  local rootNode = UIPackage:createObject("UIEditor", "TemplateBox")
  rootNode:setName("SaveAsTemplate")
  self.parent:addChild(rootNode)
  self.rootNode = rootNode
  self:registerMsg()
  self:RegistTouchEvent()
  self.rootNode:setVisible(false)
  local size = GRoot:getInstance():getSize()
  rootNode:setPosition(size.width / 2, size.height / 2)
  local mask = rootNode:getChild("mask")
  mask:setSize(size.width, size.height)
  local rootSize = rootNode:getSize()
  mask:setPosition(rootSize.width / 2, rootSize.height / 2)
  local edit = rootNode:getChild("edit")
  self:AddEventListener(edit, UIEventType_TextChange, function(context)
    local text = edit:getText()
    text = DefMgr:filterString(text)
    edit:setText(text)
  end)
  self:AddEventListener(edit, UIEventType_LostFocus, function(context)
    local text = edit:getText()
    text = DefMgr:filterString(text)
    edit:setText(text)
  end)
  self.template_edit = edit
  local button_official = rootNode:getChild("button_official")
  self:AddEventListener(button_official, UIEventType_Click, function(context)
    self:OnBtnOfficialOKClicked()
  end)
  local uiTempleteSwitch = UGCGetInst("UGCRemoteConfig"):GetConfigByKey(UGCGetInst("UGCRemoteConfig").uiTempleteSwitch)
  if uiTempleteSwitch then
    local isShowofficial = check_apiid_ver_conditions(uiTempleteSwitch, false)
    if isShowofficial then
      button_official:setVisible(true)
    end
  end
  local template_ok_button = rootNode:getChild("button_sure")
  self:AddEventListener(template_ok_button, UIEventType_Click, function(context)
    self:OnBtnTemplateBoxOKClicked()
  end)
  local template_close_button = rootNode:getChild("button_close")
  self:AddEventListener(template_close_button, UIEventType_Click, function(context)
    self:OnBtnCloseTemplateBoxClicked()
  end)
  local btnCancel = rootNode:getChild("btnCancel")
  self:AddEventListener(btnCancel, UIEventType_Click, function(context)
    self:OnBtnCloseTemplateBoxClicked()
  end)
  local btnEdit = rootNode:getChild("btnEdit")
  self:AddEventListener(btnEdit, UIEventType_Click, function(context)
    self.template_edit:setFocus(true)
  end)
  self.icon = rootNode:getChild("icon")
end

function UIEditorSaveAsTemplate:RegistTouchEvent()
  self.rootNode:setTouchable(true)
  self:AddEventListener(self.rootNode, UIEventType_TouchBegin, function(content)
    content:stopPropagation()
  end)
end

function UIEditorSaveAsTemplate:OnBtnTemplateBoxOKClicked(isOfficial)
  local text = self.template_edit:getText()
  text = DefMgr:filterString(text)
  self.template_edit:setText(text)
  if not text or text == "" then
    ShowGameTips(GetS(100994))
    return
  end
  text = ReplaceFilterString(text)
  self:OnBtnCloseTemplateBoxClicked()
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.ui_op_become_template, {name = text, isOfficial = isOfficial})
end

function UIEditorSaveAsTemplate:OnBtnOfficialOKClicked()
  self:OnBtnTemplateBoxOKClicked(true)
end

function UIEditorSaveAsTemplate:OnBtnCloseTemplateBoxClicked()
  self:dispatcher(UIEditorMsg.UIEDITOR_MSG.hide_treeproperty_popup)
end

function UIEditorSaveAsTemplate:IsValidName(name)
  if name == nil or name == "" then
    return false
  end
  local data = GetInst("UIEditorModelManager"):getTemplateModel()
  if data then
    for i = 1, #data do
      if data[i].data and data[i].data.name == name then
        return false
      end
    end
  end
  return true
end

function UIEditorSaveAsTemplate:Show(param)
  local model = GetInst("UIEditorModelManager"):getCurOpenModel()
  if model then
    local curNode = model:getCurrentNodeData()
    if curNode and curNode.pComponentNode then
      UIEditorMgr:SnapShot2Node(tolua.cast(curNode.pComponentNode.rootNode, "fairygui::GObject"), tolua.cast(self.icon, "fairygui::GLoader"), -1, -1, 256, 140)
    end
  end
  local name = GetS(305011)
  for i = 1, 10000 do
    if self:IsValidName(name .. i) then
      name = name .. i
      break
    end
  end
  self.template_edit:setText(name)
  self.rootNode:setVisible(true)
  local sceneid = "3402"
  if GetInst("UGCCommon"):GetIsNewUGCMap() then
    sceneid = "5015"
  end
  GetInst("UGCCommon"):UGCStandReportEvent(sceneid, "MINI_UI_MAINSCENE", "SaveTemplate", "click")
end

function UIEditorSaveAsTemplate:Hide(param)
  self.rootNode:setVisible(false)
end

function UIEditorSaveAsTemplate:DoMsgHandler()
  local switch = {}
  return switch
end
