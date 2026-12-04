local AIInspectorCtrl = ClassEx("AIInspectorCtrl")

function AIInspectorCtrl:Create(param)
  return ClassList.AIInspectorCtrl.new(param)
end

function AIInspectorCtrl:Init(param)
  self.SearchRoot = param.root
  self.isSupportPinYin = false
  self.data = {}
  self.officalTagStringList = {}
  self.recentSearchList = {}
  self.SearchResult = {}
  self.recentSearchItemSize = {width = 128, height = 48}
  self.recentSearchMaxSize = 6
  self.curClassifyID = nil
end

function AIInspectorCtrl:Start()
  self.widgets = self.view.widgets
  self:RegisterUIEvents()
  self._msgHandler = GetInst("UgcMsgHandler"):GetAIEditor()
  self._EventList = self:EventTab()
  self._msgHandler:regByEventTab(self._EventList)
end

function AIInspectorCtrl:RegisterUIEvents()
  self.widgets.btnEmpty:addEventListener(UIEventType_Click, function(context)
    self.view:CloseCombox()
  end)
  self.widgets.btnDesc:addEventListener(UIEventType_Click, function(context)
    self:OnDescEditBtnClicked()
  end)
  GetInst("AIEditorFunction"):SetCallBack(self.widgets.listParams, "GList.itemRenderer", function(comp, idx, obj)
    self:listParamsRender(comp, idx, obj)
  end)
  GetInst("AIEditorFunction"):SetCallBack(self.widgets.listEnum, "GList.itemRenderer", function(comp, idx, obj)
    self:listEnumRender(comp, idx, obj)
  end)
end

function AIInspectorCtrl:UnRegisterUIEvents()
end

function AIInspectorCtrl:EventTab()
  local switch = {
    [AIDefine.msg.CLICK_BLOCK] = function(eventName, param)
      self:OnShow(param)
    end,
    [AIDefine.msg.CLICK_EMPTY] = function(eventName, param)
      self:CloseView(param)
    end,
    [AIDefine.msg.CLICK_BLOCK_PARAMS] = function(eventName, param)
      self:CloseView(param)
    end
  }
  return switch
end

function AIInspectorCtrl:OnShow(param)
  local blockCom = param.block
  local isNode = blockCom:IsNode()
  if not isNode then
    self:CloseView()
    return
  end
  self.model:UpdateData(param)
  self.view:ShowView()
  local cfg = self.model:GetCfg()
  self.view:FreshEditDesc(cfg.Desc)
  self:FreshListParams()
end

function AIInspectorCtrl:CloseView(param)
  self.view:CloseView()
end

function AIInspectorCtrl:FreshListParams()
  local necessaryParam = self.model:GetNecessaryParam()
  self.view.widgets.NecessaryTitle:setVisible(0 < #necessaryParam)
  self.view.widgets.listParams:setNumItems(#necessaryParam)
end

function AIInspectorCtrl:listParamsRender(comp, idx, obj)
  idx = idx + 1
  local necessaryParam = self.model:GetNecessaryParam()
  if necessaryParam and necessaryParam[idx] then
    local necessaryParamInfo = necessaryParam[idx]
    obj:getChild("name"):setText(necessaryParamInfo.desc)
    local optionIndex = 1
    for i = 1, #necessaryParamInfo.enumIdx do
      if necessaryParamInfo.enumIdx[i] == necessaryParamInfo.value then
        optionIndex = i
      end
    end
    obj:getChild("text_option"):setText(necessaryParamInfo.enumList[optionIndex])
  end
  local btn_option = obj:getChild("btn_option")
  btn_option:addEventListener(UIEventType_Click, function()
    self:OnBtnOptionClicked(obj, idx)
  end)
end

function AIInspectorCtrl:OnBtnOptionClicked(obj, idx)
  local necessaryParam = self.model:GetNecessaryParam()
  if necessaryParam and necessaryParam[idx] then
    self.model:SetCurSelectedIndex(idx)
    self.view.widgets.listEnum:setNumItems(#necessaryParam[idx].enumList)
    local pos = obj:getChild("pos_combox"):getPosition()
    pos = obj:localToGlobal(pos)
    self.view:ShowCombox(pos, #necessaryParam[idx].enumList)
  end
end

function AIInspectorCtrl:listEnumRender(comp, idx, obj)
  idx = idx + 1
  local necessaryParam = self.model:GetNecessaryParam()
  if necessaryParam then
    local selectIndex = self.model:GetCurSelectedIndex()
    local necessaryParamInfo = necessaryParam[selectIndex]
    local numEnum = #necessaryParamInfo.enumList
    if idx == 1 then
      obj:setIcon("ui://ugc_aieditor/btn_combobox_up")
    elseif idx == numEnum then
      obj:setIcon("ui://ugc_aieditor/btn_combobox_down")
    else
      obj:setIcon("ui://ugc_aieditor/btn_combobox_center")
    end
    obj:setTitle(necessaryParamInfo.enumList[idx])
    obj:addEventListener(UIEventType_Click, function()
      self:OnBtnEnumClicked(idx)
      self.view:CloseCombox()
      local eventTab = {
        standby1 = self.model.blockCfg and self.model.blockCfg.ID or 10000,
        standby2 = idx
      }
      GetInst("AIEditorInterface"):StandReportEventEditor("NODE_CARD", "InterruptRule", "click", eventTab)
    end)
  end
end

function AIInspectorCtrl:OnBtnEnumClicked(idx)
  local necessaryParam = self.model:GetNecessaryParam()
  if necessaryParam then
    local selectIndex = self.model:GetCurSelectedIndex()
    local necessaryParamInfo = necessaryParam[selectIndex]
    local selectEnum = necessaryParamInfo.enumList[idx]
    local enumid = necessaryParamInfo.enumIdx[idx]
    necessaryParamInfo.value = enumid
    self:FreshListParams()
    self._msgHandler:dispatcher(AIDefine.msg.INSPECTOR_PARAMCHANGED, {
      uuid = self.model:GetUUID(),
      paramid = necessaryParamInfo.paramid,
      enumIdx = idx,
      enumid = enumid,
      paramIdx = selectIndex
    })
  end
end

function AIInspectorCtrl:OnDescEditBtnClicked()
  local param = {maxCharLen = 60}
  param.oldText = self.widgets.textDesc:getText()
  
  function param.callBack(text)
    self.view:FreshEditDesc(text)
    self._msgHandler:dispatcher(AIDefine.msg.INSPECTOR_DESCCHANGED, {
      uuid = self.model:GetUUID(),
      desc = text
    })
    local eventTab = {
      standby1 = self.model.blockCfg and self.model.blockCfg.ID or 10000,
      standby2 = self.model.blockType
    }
    GetInst("AIEditorInterface"):StandReportEventEditor("NODE_CARD", "Describtion", "click", eventTab)
    return true
  end
  
  GetInst("UGCCommon"):InputTextView(param)
end
