local ShareArchiveModel = Class("ShareArchiveModel", ClassList.UIBaseModel)

function ShareArchiveModel:Create(param)
  return ClassList.ShareArchiveModel.new(param)
end

function ShareArchiveModel:Init()
  self.data.TickStateList = {}
  self.data.curLabelState = 1
  self.data.tempLabelState = 1
  self.data.curWorldType = 0
  self.data.curWorldId = 0
  self.data.curOpenState = 1
  self.data.templatePWID = 0
  self.data.templateType = 1
  self.data.priceType = 0
  self.data.templatePrice = 0
  self.data.TickStateList = {
    true,
    false,
    false
  }
  self.data.curLabelList = {}
  self.data.FixedTemplate = 0
  self.data.UploadTipShow = false
  self.data.IsUpload = false
  self.data.curWorldMap = nil
  self.data.curLimitType = 1
  GetInst("ShareArchiveInterface"):LoadSwitchCfg(ns_version.templated)
  self.data.coverBtnSwitch = true
  self.data.coverBtnUseful = true
  self.data.coverTip2 = ""
  self.data.coverBtnTip = ""
  self.data.coverWidthMin = 512
  self.data.coverHeightMin = 288
  self.data.coverWidthMax = 2048
  self.data.coverHeightMax = 2048
  self.data.coverFileMax = 5120
  self.data.nameMaxInput = 11
  self.data.descMaxInput = 400
  self.data.developLevel = 0
  self.data.isSavePaySet = false
  self.data.topic = nil
  self.data.topicDate = 1627833600
  self.data.willUpTopic = {}
  self.data.topicGotoCfg = {}
end

function ShareArchiveModel:RefreshData(worldInfo, gameLabel)
  if worldInfo then
    self:InitWorldType(worldInfo.worldtype, gameLabel)
    self:InitFixedTempType(worldInfo.TempType, worldInfo.pwid)
    self:InitTickList(worldInfo.canrecord)
    self:SetOpenState(worldInfo.open)
    self:SetPriceType(worldInfo.PriceType)
  end
end

function ShareArchiveModel:InitWorldType(worldtype, gamelabel)
  self.data.curWorldType = worldtype
  self.data.curLabelState = gamelabel
end

function ShareArchiveModel:GetCurWorldType()
  return self.data.curWorldType
end

function ShareArchiveModel:SetCurWorldId(id)
  self.data.curWorldId = id
end

function ShareArchiveModel:GetCurWorldId()
  return self.data.curWorldId
end

function ShareArchiveModel:SetTopic(topic)
  self.data.topic = topic
end

function ShareArchiveModel:GetTopic()
  return self.data.topic
end

function ShareArchiveModel:SetTopicDate(date)
  self.data.topicDate = date
end

function ShareArchiveModel:GetTopicDate()
  return self.data.topicDate
end

function ShareArchiveModel:SetCurWorldMap(map)
  self.data.curWorldMap = map
end

function ShareArchiveModel:GetCurWorldMap()
  return self.data.curWorldMap
end

function ShareArchiveModel:InitFixedTempType(TempType, pwid)
  self.data.FixedTemplate = 0
  self.data.templateType = TempType
  self.data.templatePWID = pwid
  if 0 < pwid then
    if TempType == 0 then
      self.data.FixedTemplate = 1
    else
      self.data.FixedTemplate = 2
    end
  else
    self.data.FixedTemplate = 0
  end
end

function ShareArchiveModel:GetFixedTempType()
  return self.data.FixedTemplate
end

function ShareArchiveModel:InitTickList(canrecord)
  local FixedTemplate = self.data.FixedTemplate
  local TempType = self.data.templateType
  self.data.TickStateList = {
    true,
    false,
    false,
    false,
    false
  }
  self.data.TickStateList[1] = true
  if canrecord == 1 then
    self.data.TickStateList[2] = true
  end
  if 0 < TempType then
    self.data.TickStateList[3] = true
  end
  local owid = self:GetCurWorldId()
  local isMusicOpen = GetInst("ShareArchiveInterface"):WDescMusicValue(owid)
  local isBubbleOpen = GetInst("ShareArchiveInterface"):WDescChatBubbleValue(owid)
  if isMusicOpen then
    self.data.TickStateList[4] = true
  end
  if isBubbleOpen then
    self.data.TickStateList[5] = true
  end
end

function ShareArchiveModel:SetCurLabelList(LabelList)
  self.data.curLabelList = LabelList
end

function ShareArchiveModel:GetCurLabelList()
  return self.data.curLabelList
end

function ShareArchiveModel:SetLabelState(index)
  self.data.curLabelState = index
end

function ShareArchiveModel:GetLabelState()
  return self.data.curLabelState
end

function ShareArchiveModel:SetTempLabelState(index)
  self.data.tempLabelState = index
end

function ShareArchiveModel:GetTempLabelState()
  return self.data.tempLabelState
end

function ShareArchiveModel:IsAdventureType(worldtype)
  if worldtype == g_WorldType.OWTYPE_SINGLE or worldtype == g_WorldType.OWTYPE_EXTREMITY or worldtype == g_WorldType.OWTYPE_CREATE_RUNGAME or worldtype == g_WorldType.OWTYPE_FREEMODE then
    return true
  end
  return false
end

function ShareArchiveModel:SetOpenState(state)
  self.data.curOpenState = 0 < state and state or 1
end

function ShareArchiveModel:GetOpenState()
  return self.data.curOpenState
end

function ShareArchiveModel:ChangeTickStateByIndex(index)
  if index == 3 then
    if self.data.FixedTemplate == 0 then
      self.data.TickStateList[index] = not self.data.TickStateList[index]
      if self.data.TickStateList[index] then
        if self.data.templateType == 0 then
          self.data.templateType = 1
        end
      else
        self.data.templateType = 0
      end
    end
  else
    self.data.TickStateList[index] = not self.data.TickStateList[index]
  end
  self:SaveInteractiveDefaultSetting(index)
end

function ShareArchiveModel:SetTickState(index, bState)
  if index == 3 then
    if self.data.FixedTemplate == 0 then
      self.data.TickStateList[index] = bState
    end
  else
    self.data.TickStateList[index] = bState
  end
  self:SaveInteractiveDefaultSetting(index)
end

function ShareArchiveModel:GetTickState()
  return self.data.TickStateList
end

function ShareArchiveModel:SaveInteractiveDefaultSetting(index)
  if index == 4 or index == 5 then
    local owid = self:GetCurWorldId()
    GetInst("ShareArchiveInterface"):WDescMusicValue(owid, self.data.TickStateList[4])
    GetInst("ShareArchiveInterface"):WDescChatBubbleValue(owid, self.data.TickStateList[5])
  end
end

function ShareArchiveModel:SetServerLimitType(limitType)
  self.data.curLimitType = limitType
end

function ShareArchiveModel:GetServerLimitType()
  return self.data.curLimitType
end

function ShareArchiveModel:SetCoverBtnSwitch(switch)
  self.data.coverBtnSwitch = switch
end

function ShareArchiveModel:GetCoverBtnSwitch()
  return self.data.coverBtnSwitch
end

function ShareArchiveModel:SetCoverBtnUseful(useful)
  self.data.coverBtnUseful = useful
end

function ShareArchiveModel:GetCoverBtnUseful()
  return self.data.coverBtnUseful
end

function ShareArchiveModel:SetCoverTip2(tip)
  self.data.coverTip2 = tip
end

function ShareArchiveModel:GetCoverTip2()
  return self.data.coverTip2
end

function ShareArchiveModel:SetCoverBtnTip(tip)
  self.data.coverBtnTip = tip
end

function ShareArchiveModel:GetCoverBtnTip()
  return self.data.coverBtnTip
end

function ShareArchiveModel:SetDescMaxInput(num)
  self.data.descMaxInput = num
end

function ShareArchiveModel:GetDescMaxInput()
  return self.data.descMaxInput
end

function ShareArchiveModel:SetNameMaxInput(num)
  self.data.nameMaxInput = num
end

function ShareArchiveModel:GetNameMaxInput()
  return self.data.nameMaxInput
end

function ShareArchiveModel:SetCoverWidthMin(num)
  self.data.coverWidthMin = num
end

function ShareArchiveModel:GetCoverWidthMin()
  return self.data.coverWidthMin
end

function ShareArchiveModel:SetCoverHeightMin(num)
  self.data.coverHeightMin = num
end

function ShareArchiveModel:GetCoverHeightMin()
  return self.data.coverHeightMin
end

function ShareArchiveModel:SetCoverWidthMax(num)
  self.data.coverWidthMax = num
end

function ShareArchiveModel:GetCoverWidthMax()
  return self.data.coverWidthMax
end

function ShareArchiveModel:SetCoverHeightMax(num)
  self.data.coverHeightMax = num
end

function ShareArchiveModel:GetCoverHeightMax()
  return self.data.coverHeightMax
end

function ShareArchiveModel:SetCoverFileMax(num)
  self.data.coverFileMax = num
end

function ShareArchiveModel:GetCoverFileMax()
  return self.data.coverFileMax
end

function ShareArchiveModel:SetTemplateType(nType)
  self.data.templateType = nType
end

function ShareArchiveModel:GetTemplateType()
  return self.data.templateType
end

function ShareArchiveModel:GetPwid()
  return self.data.templatePWID
end

function ShareArchiveModel:SetPriceType(nType)
  self.data.priceType = nType
end

function ShareArchiveModel:GetPriceType()
  return self.data.priceType
end

function ShareArchiveModel:SetTemplatePrice(price)
  self.data.templatePrice = price
end

function ShareArchiveModel:GetTemplatePrice()
  return self.data.templatePrice
end

function ShareArchiveModel:SetUploadTipShow(bshow)
  self.data.UploadTipShow = bshow
end

function ShareArchiveModel:GetUploadTipShow()
  return self.data.UploadTipShow
end

function ShareArchiveModel:SetIsUpload(bup)
  self.data.IsUpload = bup
end

function ShareArchiveModel:GetIsUpload()
  return self.data.IsUpload
end

function ShareArchiveModel:SetDevelopLevel(level)
  self.data.developLevel = level
end

function ShareArchiveModel:GetDevelopLevel()
  return self.data.developLevel
end

function ShareArchiveModel:SetIsSavePaySet(flg)
  self.data.isSavePaySet = flg
end

function ShareArchiveModel:GetIsSavePaySet()
  return self.data.isSavePaySet
end

function ShareArchiveModel:SetWillUpTopic(worldId, topic)
  if worldId then
    local str_wid = tostring(worldId)
    self.data.willUpTopic[str_wid] = topic
  end
end

function ShareArchiveModel:GetWillUpTopic(worldId)
  if worldId then
    local str_wid = tostring(worldId)
    return self.data.willUpTopic[str_wid]
  end
  return nil
end

function ShareArchiveModel:ClearWillUpTopic(worldId)
  if worldId and self.data.willUpTopic[worldId] then
    local str_wid = tostring(worldId)
    self.data.willUpTopic[str_wid] = nil
  end
end

function ShareArchiveModel:SetTopicGotoCfg(data)
  self.data.topicGotoCfg = {type = 0}
  if data and check_apiid_ver_conditions(data) then
    local cfg = {}
    local apiId = GetClientInfo():getApiId()
    cfg.text = data.text
    if apiId == 999 or 100 < apiId and apiId < 200 or 400 < apiId and apiId < 500 then
      cfg.url = data.url_pc
    else
      cfg.url = data.url_mb
    end
    if "string" == type(cfg.text) and "string" == type(cfg.url) and 0 < #cfg.text and 0 < #cfg.url then
      self.data.topicGotoCfg = cfg
      self.data.topicGotoCfg.type = 1
    end
  end
end

function ShareArchiveModel:GetTopicGotoCfg(data)
  return self.data.topicGotoCfg or {type = 0}
end
