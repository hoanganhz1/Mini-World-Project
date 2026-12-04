local ShareArchiveTopicCtrl = Class("ShareArchiveTopicCtrl", ClassList.UIBaseCtrl)

function ShareArchiveTopicCtrl:Create(param)
  return ClassList.ShareArchiveTopicCtrl.new(param)
end

function ShareArchiveTopicCtrl:Init(param)
  self.parent = param.parent
  self.callback = param.callback
  self.define.TopicStatus = {
    None = 0,
    Illegal = 4,
    Examined = 9,
    Legal = 10
  }
end

function ShareArchiveTopicCtrl:Start()
end

function ShareArchiveTopicCtrl:Refresh()
  local param = self.model:GetIncomingParam()
  self.model:Refresh()
  self.view:UpdateList(self.model:GetTopicList())
  self.view:UpdateEditor(param.topicInfo)
  if GetInst("GameHallDataManager"):GetTopicCreateSwitch() then
    self.view:OtherModel()
  else
    self.view:HallModel()
  end
end

function ShareArchiveTopicCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
end

function ShareArchiveTopicCtrl:TopicEdit_OnClick()
  self.view:OnFocusDescEdit()
end

function ShareArchiveTopicCtrl:TopicEdit_OnFocusLost()
  local text = self.view:GetEditText()
  text = string.gsub(text, "%s+", "")
  text = string.gsub(text, "%p+", "")
  text = self:FilterChineseFlag(text)
  local text_final = text
  self.view:SetEditText(text_final)
end

function ShareArchiveTopicCtrl:FilterChineseFlag(text)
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

function ShareArchiveTopicCtrl:OnTopicBtnDown()
  local text = self.view:GetEditText()
  if nil == text or "" == text then
    ShowGameTips(GetS(25780))
  else
    local status = 1
    if self.parent and self.callback then
      self.callback(self.parent, text, status)
    end
    self:CloseBtnClicked()
  end
end

function ShareArchiveTopicCtrl:OnTopicHotBtnDown()
  local id = this:GetClientID()
  GetInst("UIManager"):GetCtrl("ShareArchiveTopic"):TopicHotSelect(id)
end

function ShareArchiveTopicCtrl:TopicHotSelect(id)
  local topicInfo = self.model:GetTopicInfo(id)
  if topicInfo and self.parent and self.callback then
    self.callback(self.parent, topicInfo.content, 10)
  end
  self:CloseBtnClicked()
end
