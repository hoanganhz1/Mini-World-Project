local TeachingMessagesData = Class("TeachingMessagesData")
local instance

function TeachingMessagesData:GetInst()
  if instance == nil then
    instance = ClassList.TeachingMessagesData.instance()
  end
  return instance
end

function TeachingMessagesData:Init()
  self.messagesOut = {}
  self.messagesIn = {}
  self.saveData = {}
  self.isRecover = false
  self.isShield = false
  self.onShowMessageData = nil
  self.lastShowMessageType = {
    msgtype = TeachingDef.message_type.frame,
    isShowTips = false
  }
  self.teachingGuideListData = nil
end

function TeachingMessagesData:ClearUp()
  self.messagesOut = {}
  self.messagesIn = {}
  self.saveData = {}
  self.isRecover = false
  self.isShield = false
  self.onShowMessageData = nil
  self.lastShowMessageType = {
    msgtype = TeachingDef.message_type.frame,
    isShowTips = false
  }
  self.teachingGuideListData = nil
end

function TeachingMessagesData:ResetData()
  self.messagesOut = {}
  self.messagesIn = {}
  self.saveData = {}
  self.isRecover = false
  self.isShield = false
  self.onShowMessageData = nil
  self.lastShowMessageType = {
    msgtype = TeachingDef.message_type.frame,
    isShowTips = false
  }
  self.teachingGuideListData = nil
end

function TeachingMessagesData:GetMessages()
  return self.messagesOut
end

function TeachingMessagesData:IsHaveMessagesData()
  if #self.messagesOut == 0 then
    return false
  end
  return true
end

function TeachingMessagesData:SetOnShowMessageData(data)
  self.onShowMessageData = data
end

function TeachingMessagesData:GetOnShowMessageData()
  return self.onShowMessageData
end

function TeachingMessagesData:SetLastShowMessageType(Type)
  self.lastShowMessageType = Type
end

function TeachingMessagesData:GetLastShowMessageType()
  return self.lastShowMessageType
end

function TeachingMessagesData:AddMessage(data)
  if self:CheckMessageData(data) then
    table.insert(self.messagesIn, data)
    self.messagesOut = {}
    self:StackMessages(self.messagesIn, self.messagesOut)
    return true
  end
  return false
end

function TeachingMessagesData:RemoveMessage()
  table.remove(self.messagesOut)
  self.messagesIn = {}
  self:StackMessages(self.messagesOut, self.messagesIn)
end

function TeachingMessagesData:StackMessages(data1, data2)
  if type(data1) ~= "table" or type(data2) ~= "table" then
    return
  end
  local num = #data1
  local index = 0
  if 0 < num then
    for key, value in pairs(data1) do
      data2[num - index] = data1[index + 1]
      index = index + 1
    end
  end
end

function TeachingMessagesData:PutMessageToTop(id)
  local targetIndex
  local num = #self.messagesOut
  local tempData
  for key, value in pairs(self.messagesOut) do
    if value.id and value.id == id then
      targetIndex = key
      tempData = value
    end
  end
  if targetIndex and targetIndex == 1 then
    return true
  end
  if tempData then
    for idxArray = targetIndex, 2, -1 do
      self.messagesOut[idxArray] = self.messagesOut[idxArray - 1]
    end
    self.messagesOut[1] = tempData
    self.messagesIn = {}
    self:StackMessages(self.messagesOut, self.messagesIn)
    return true
  end
  return false
end

function TeachingMessagesData:CheckMessageVersion(data)
  local saveData = self:LoadMessageLocalData(data.id)
  if not saveData then
    return
  end
  if not data.version then
    return
  end
  if not saveData.version then
    self:SaveMessageLocalData(data.id, data, 0)
    return
  end
  if data.version and saveData.version and data.version ~= saveData.version then
    self:SaveMessageLocalData(data.id, data, 0)
  end
end

function TeachingMessagesData:IsShowMessage(data)
  if not data.maxShowCount or type(data.maxShowCount) ~= "number" or data.maxShowCount == 0 then
    return 1
  end
  local saveData = self:LoadMessageLocalData(data.id)
  if not (saveData and saveData.showCount) or type(saveData.showCount) ~= "number" then
    data.showCount = 0
    return 2
  end
  if saveData.showCount >= data.maxShowCount then
    return nil
  else
    data.showCount = saveData.showCount
    return 2
  end
end

function TeachingMessagesData:SaveMessageLocalData(id, data, count)
  if not id then
    return
  end
  local saveData = {}
  saveData.id = data.id or nil
  saveData.version = data.version or nil
  saveData.showCount = count or 0
  local k = "tms_" .. id
  setkv(k, saveData)
end

function TeachingMessagesData:LoadMessageLocalData(id)
  if not id then
    return
  end
  local k = "tms_" .. id
  return getkv(k)
end

function TeachingMessagesData:CheckMessageData(data)
  if data.id == nil or self:SearchMessageId(data.id) then
    return false
  end
  if self.isShield and not data.label then
    return false
  end
  if data.open == nil or type(data.open) ~= "number" or data.open == 0 then
    return false
  end
  return true
end

function TeachingMessagesData:SearchMessageId(id)
  for key, value in pairs(self.messagesIn) do
    if id == value.id and id ~= nil then
      return value
    end
  end
  return nil
end

function TeachingMessagesData:SearchId(id)
  for key, value in pairs(self.messagesIn) do
    if id == value.id and id ~= nil then
      return value
    end
  end
  for key, value in pairs(self.teachingGuideListData) do
    if id == value.id and id ~= nil then
      return value
    end
  end
  return nil
end

function TeachingMessagesData:SetShieldStatus(enable)
  self.isShield = enable
end

function TeachingMessagesData:GetShieldStatus()
  return self.isShield
end

function TeachingMessagesData:ClearLocalMessageData()
  local i = 1
  local j = 1
  local temptable = {}
  while i <= #self.messagesIn do
    if self.messagesIn[i] and self.messagesIn[i].label and type(self.messagesIn[i].label) == "string" then
      temptable[j] = self.messagesIn[i]
      j = j + 1
    end
    i = i + 1
  end
  self.messagesIn = temptable
  if #self.messagesIn == 0 then
    self.messagesOut = {}
  else
    self.messagesOut = {}
    self:StackMessages(self.messagesIn, self.messagesOut)
  end
end

function TeachingMessagesData:ClearTemplateMessageData()
  local i = 1
  local j = 1
  local temptable = {}
  while i <= #self.messagesIn do
    if self.messagesIn[i] and self.messagesIn[i].msgType and type(self.messagesIn[i].msgType) == "number" and self.messagesIn[i].msgType ~= 3 then
      temptable[j] = self.messagesIn[i]
      j = j + 1
    end
    i = i + 1
  end
  self.messagesIn = temptable
  if #self.messagesIn == 0 then
    self.messagesOut = {}
  else
    self.messagesOut = {}
    self:StackMessages(self.messagesIn, self.messagesOut)
  end
end

function TeachingMessagesData:EnterUGCWorld()
  self:ClearTemplateMessageData()
  self:LoadTeachingGuideListData()
end

function TeachingMessagesData:LoadTeachingGuideListData()
  GetInst("VisualCfgMgr"):ReqCfg("toolConfig", function(code, ret)
    if code == 0 and ret and ret.toolConfig and ret.toolConfig.teachingGuideLessons then
      self.teachingGuideListData = ret.toolConfig.teachingGuideLessons
    end
  end)
end

function TeachingMessagesData:GetTeachingGuideListData()
  return self.teachingGuideListData
end

function TeachingMessagesData:GetTempleteTeachingMessageData()
  local templeteId = GetInst("UGCCommon"):GetCreateWorldTempleteID()
  local data
  local ret = GetInst("VisualCfgMgr"):GetCfg("toolConfig", true)
  if ret and ret.toolConfig then
    data = ret.toolConfig.createWorldTemplete or nil
  end
  if templeteId then
    if data and type(data) == "table" then
      for key, value in pairs(data) do
        if templeteId == value.templateId and value.teachingMessage then
          value.teachingMessage.templeteId = templeteId
          value.teachingMessage.open = 1
          GetInst("UGCCommon"):SetCreateWorldTempleteID(nil)
          return value.teachingMessage
        end
      end
    end
  else
    local worldDesc = AccountManager:getCurWorldDesc()
    if worldDesc and worldDesc.gwid == 0 and 0 < worldDesc.pwid and data and type(data) == "table" then
      for key, value in pairs(data) do
        if worldDesc.pwid == tonumber(value.mapId) and value.teachingMessage then
          value.teachingMessage.templeteId = value.templateId
          value.teachingMessage.open = 1
          value.teachingMessage.openStatus = worldDesc.open
          return value.teachingMessage
        end
      end
    end
  end
end

function TeachingMessagesData:GetTeachingMessageData()
  return self.saveData
end

function TeachingMessagesData:SaveTeachingMessageData(savedata)
  self.saveData = savedata
end

function TeachingMessagesData:SetTeachingMessageRecover(isRecover)
  self.isRecover = isRecover
end

function TeachingMessagesData:GetTeachingMessageRecover()
  return self.isRecover
end

function TeachingMessagesData:GetTeachingMessageReportID(data)
  local id
  if data and data.id and data.msgType and data.msgType == 1 then
    local idStr = tostring(data.id)
    id = string.sub(idStr, 1, 1) .. "#" .. string.sub(idStr, 2, 3) .. "#" .. string.sub(idStr, 4)
  end
  return id
end

function TeachingMessagesData:GetTeachingMessageReportType(data)
  if not data or not data.msgType then
    return nil
  end
  local result
  if data.msgType == 1 then
    result = "1"
  elseif data.msgType == 2 then
    result = "2"
    if data.title then
      result = result .. "#" .. data.title
    end
  elseif data.msgType == 3 then
    result = "3"
    if data.templeteId then
      result = result .. "#" .. tostring(data.templeteId)
    end
  end
  return result
end

function TeachingMessagesData:GetTeachingReportTitle(data)
  if data and data.title and type(data.title) == "string" and data.title ~= "" then
    return data.title
  end
  return ""
end

function TeachingMessagesData:GetTeachingMessageReportDetail(pageData)
  local page = pageData.currentStep
  local pageDetal = ""
  if pageData and pageData.stepsData and pageData.stepsData.course and pageData.stepsData.course[page] and pageData.stepsData.course[page].type then
    local dataType = pageData.stepsData.course[page].type
    if dataType == TeachingDef.ui_type.image then
      pageDetal = page .. "#image#0#0"
    elseif dataType == TeachingDef.ui_type.gift then
      pageDetal = page .. "#gift#0#0"
    elseif dataType == TeachingDef.ui_type.video then
      pageDetal = page .. "#video#" .. pageData.currentVideoTime .. "#" .. pageData.totalVideoTime
    else
      pageDetal = page .. "#image#0#0"
    end
  end
  return pageDetal
end

function TeachingMessagesData:GetTeachingMessageReportTeachingkey(data)
  if data and data.teachingkey and type(data.teachingkey) == "string" and data.teachingkey ~= "" then
    return data.teachingkey
  end
end
