local GuideComponent_Dialog = Class("GuideComponent_Dialog")
F12_RELOAD("GuideComponent_Dialog")

local function _DebugGuideLog(...)
  DebugGuideLog("GuideComponent_Dialog", ...)
end

function GuideComponent_Dialog:InitComponent(container, componentNode, content)
  self.isClose = false
  self.component = nil
  if not componentNode then
    _DebugGuideLog("\231\187\132\228\187\182\233\133\141\231\189\174\228\184\186\231\169\186")
    return
  end
  self.owner = container.owner
  self.stepData = self.owner.stepData
  self.component = componentNode
  self.content = content
  self.rootNode = componentNode
  self.btn_mask = self.rootNode:getChildByPath("btn_mask")
  self.npc_name = self.rootNode:getChildByPath("npcname")
  self.dialog_content = self.rootNode:getChildByPath("content")
  self.jump_progress = self.rootNode:getChildByPath("progress")
  self.player_model = self.rootNode:getChildByPath("player_model")
  self.btn_jump = self.rootNode:getChildByPath("btn_jump")
  self.img_misra = self.rootNode:getChildByPath("misra")
  local playerRole = self.rootNode:getChildByPath("playerRole")
  self.has_avatar_ui_ctrl = self.rootNode:getController("hasAvatar")
  self:registerUIEvent()
  _DebugGuideLog("[\229\175\185\232\175\157\230\161\134\229\188\149\229\175\188]param=", self.stepData.param)
  self:ShowDialog(self.stepData.param)
  self:onEnterLobby()
end

function GuideComponent_Dialog:onEnterLobby()
  if self.roleCtrl then
    self.roleCtrl:onEnter()
    self.roleCtrl:updateDisplay()
  end
end

function GuideComponent_Dialog:onExitLobby()
  if self.roleCtrl then
    self.roleCtrl:onExit()
  end
end

function GuideComponent_Dialog:registerUIEvent()
  self.listenerList = {}
  local key1 = GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_mask, UIEventType_Click, function()
    self:OnMaskBtnClicked()
  end)
  table.insert(self.listenerList, {
    key = key1,
    obj = self.btn_mask
  })
end

function GuideComponent_Dialog:OnMaskBtnClicked()
  _DebugGuideLog("\229\175\185\232\175\157\230\161\134-\231\130\185\229\135\187\231\169\186\231\153\189\229\140\186\229\159\159")
  local tb = {}
  tb.standby1 = self.stepData.meta.type
  local guideReport = GetInst("GuideReport")
  tb.standby2 = self.stepData.stepIndex
  guideReport:ReportData("Next", "click", tb)
  if self.owner then
    self.owner:Finish()
  end
end

function GuideComponent_Dialog:ShowDialog(data)
  if not data then
    return
  end
  local contentStr
  if data.textId_content and type(data.textId_content) == "number" then
    contentStr = GetS(data.textId_content)
  end
  if not contentStr then
    contentStr = "textId_content is nil, id=" .. (data.textId_content or "nil")
  elseif contentStr == "" then
    contentStr = "textId_content is not translation, id=" .. (data.textId_content or "nil")
  end
  self.dialog_content:setText(contentStr)
  local titleStr
  if data.textId_title then
    titleStr = GetS(data.textId_title)
  end
  if not titleStr then
    titleStr = "textId_title is nil, id=" .. (data.textId_title or "nil")
  elseif titleStr == "" then
    titleStr = "textId_title is not translation, id=" .. (data.textId_title or "nil")
  end
  self.npc_name:setText(titleStr)
  _DebugGuideLog("[ShowDialog]titleStr=", titleStr, ",contentStr=", contentStr)
  self.img_misra:setVisible(data.avatarright and data.avatarright == 1)
  self.has_avatar_ui_ctrl:setSelectedIndex(1)
  if data.avatarleft and data.avatarleft == 1 then
    self.has_avatar_ui_ctrl:setSelectedIndex(0)
    self.roleCtrl = ClassList.MainV2RoleCtrl:new("playerRole")
    self.roleCtrl:bindRoot(self, self.rootNode)
    self.roleCtrl:init({
      enableRotaion = 0,
      enableShadow = 0,
      actorScale = 1.2,
      viewPosition = {
        x = 0,
        y = -4,
        z = -250
      }
    })
  end
end

function GuideComponent_Dialog:OnExitGuide()
  self.isClose = true
  if self.listenerList then
    for i, v in ipairs(self.listenerList) do
      GetInst("MiniUIEventDispatcher"):removeEventListener(v.obj, v.key)
    end
    self.listenerList = nil
  end
end
