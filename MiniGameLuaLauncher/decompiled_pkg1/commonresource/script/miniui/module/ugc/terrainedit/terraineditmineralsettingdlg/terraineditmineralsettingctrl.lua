local TerrainEditMineralSettingCtrl = Class("TerrainEditMineralSettingCtrl", ClassList.UIBaseCtrl)

function TerrainEditMineralSettingCtrl:Create(param)
  return ClassList.TerrainEditMineralSettingCtrl.new(param)
end

function TerrainEditMineralSettingCtrl:Init(param)
  self.super:Init(param)
  self.maxNum = 50
  self.minNum = 1
  self.maxDensity = 25
  self.minDensity = 1
  self.step = 1
end

function TerrainEditMineralSettingCtrl:Start()
  self:RegisterEvents()
end

function TerrainEditMineralSettingCtrl:Refresh()
  self.super:Refresh()
  self:RefreshContent()
end

function TerrainEditMineralSettingCtrl:Reset()
  self.model:ResetData()
end

function TerrainEditMineralSettingCtrl:onRemove()
  self:UnRegisterEvents()
  self.model:ResetData()
end

function TerrainEditMineralSettingCtrl:RegisterEvents()
  if self.view.widgets.closeBtn then
    self.click_closeBtn_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.closeBtn, UIEventType_Click, function(obj, context)
      self:CloseUI()
      context:stopPropagation()
    end)
  end
  if self.view.widgets.delBtn then
    self.click_delBtn_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.delBtn, UIEventType_Click, function(obj, context)
      self:OnDelBtnClick()
      context:stopPropagation()
    end)
  end
  if self.view.widgets.sureBtn then
    self.click_sureBtn_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.sureBtn, UIEventType_Click, function(obj, context)
      self:OnSureBtnClick()
      context:stopPropagation()
    end)
  end
  if self.view.widgets.pluginChooseBtn then
    self.click_pluginChooseBtn_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.pluginChooseBtn, UIEventType_Click, function(obj, context)
      self:OnPluginChooseBtnClick()
      context:stopPropagation()
    end)
  end
  if self.view.widgets.pluginDelBtn then
    self.click_pluginDelBtn_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.pluginDelBtn, UIEventType_Click, function(obj, context)
      self:OnPluginDelBtnClick()
      context:stopPropagation()
    end)
  end
  if self.view.widgets.btn_numLeft then
    self.click_btn_numLeft_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_numLeft, UIEventType_Click, function(obj, context)
      self:OnNumLeftBtnClick()
      context:stopPropagation()
    end)
  end
  if self.view.widgets.btn_numRight then
    self.click_btn_numRight_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_numRight, UIEventType_Click, function(obj, context)
      self:OnNumRightBtnClick()
      context:stopPropagation()
    end)
  end
  if self.view.widgets.slider_num then
    self.click_sliderNum_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.slider_num, UIEventType_Changed, function(obj, context)
      local dataValue = context:getDataValue()
      if type(dataValue) ~= "boolean" or dataValue == false then
        return
      end
      local value = self.minNum + math.floor(obj:getValue() / 100 * (self.maxNum - self.minNum))
      local data = self.model:GetIncomingParam()
      if not data or not data.SeniorParam then
        return
      end
      data.SeniorParam.nVeinNum = value
      self:RefreshContent()
      context:stopPropagation()
    end)
  end
  if self.view.widgets.btn_densityLeft then
    self.click_btn_densityLeft_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_densityLeft, UIEventType_Click, function(obj, context)
      self:OnDensityLeftBtnClick()
      context:stopPropagation()
    end)
  end
  if self.view.widgets.btn_densityRight then
    self.click_btn_densityRight_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_densityRight, UIEventType_Click, function(obj, context)
      self:OnDensityRightBtnClick()
      context:stopPropagation()
    end)
  end
  if self.view.widgets.slider_density then
    self.click_slider_density_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.slider_density, UIEventType_Changed, function(obj, context)
      local dataValue = context:getDataValue()
      if type(dataValue) ~= "boolean" or dataValue == false then
        return
      end
      local value = self.minDensity + math.floor(obj:getValue() / 100 * (self.maxDensity - self.minDensity))
      local data = self.model:GetIncomingParam()
      if not data or not data.SeniorParam then
        return
      end
      data.SeniorParam.TryGenCount = value
      self:RefreshContent()
      context:stopPropagation()
    end)
  end
end

function TerrainEditMineralSettingCtrl:UnRegisterEvents()
  if self.view.widgets.closeBtn and self.click_closeBtn_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.closeBtn, self.click_closeBtn_key)
    self.click_closeBtn_key = nil
  end
  if self.view.widgets.delBtn and self.click_delBtn_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.delBtn, self.click_delBtn_key)
    self.click_delBtn_key = nil
  end
  if self.view.widgets.sureBtn and self.click_sureBtn_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.sureBtn, self.click_sureBtn_key)
    self.click_sureBtn_key = nil
  end
  if self.view.widgets.pluginChooseBtn and self.click_pluginChooseBtn_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.pluginChooseBtn, self.click_pluginChooseBtn_key)
    self.click_pluginChooseBtn_key = nil
  end
  if self.view.widgets.pluginDelBtn and self.click_pluginDelBtn_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.pluginDelBtn, self.click_pluginDelBtn_key)
    self.click_pluginDelBtn_key = nil
  end
  if self.view.widgets.btn_numLeft and self.click_btn_numLeft_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.btn_numLeft, self.click_btn_numLeft_key)
    self.click_btn_numLeft_key = nil
  end
  if self.view.widgets.btn_numRight and self.click_btn_numRight_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.btn_numRight, self.click_btn_numRight_key)
    self.click_btn_numRight_key = nil
  end
  if self.view.widgets.slider_num and self.click_sliderNum_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.slider_num, self.click_sliderNum_key)
    self.click_sliderNum_key = nil
  end
  if self.view.widgets.btn_densityLeft and self.click_btn_densityLeft_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.btn_densityLeft, self.click_btn_densityLeft_key)
    self.click_btn_densityLeft_key = nil
  end
  if self.view.widgets.btn_densityRight and self.click_btn_densityRight_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.btn_densityRight, self.click_btn_densityRight_key)
    self.click_btn_densityRight_key = nil
  end
  if self.view.widgets.slider_density and self.click_slider_density_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.slider_density, self.click_slider_density_key)
    self.click_slider_density_key = nil
  end
end

function TerrainEditMineralSettingCtrl:RefreshContent()
  local data = self.model:GetIncomingParam()
  if not data then
    return
  end
  local SeniorParam = data.SeniorParam
  if self.view.widgets.pluginChooseBtn then
    local icon = self.view.widgets.pluginChooseBtn:getChild("icon")
    local addIcon = self.view.widgets.pluginChooseBtn:getChild("iconAdd")
    if icon and addIcon then
      if SeniorParam.nReplaceBlockID and SeniorParam.nReplaceBlockID > 0 then
        local def = GetInst("TerrainEditManage"):GetBlockDefByID(SeniorParam.nReplaceBlockID)
        local name, id = GetInst("TerrainEditManage"):GetBlockNameAndId(def)
        icon:setVisible(true)
        self.view.widgets.pluginDelBtn:setVisible(true)
        addIcon:setVisible(false)
        local tex
        if id then
          tex = MiniuiGetItemIconTexture(id)
        end
        if def == nil then
          tex = MiniuiGetItemIconTexture(0)
        end
        if tex then
          icon:setTexture(tex)
        else
          icon:setVisible(false)
          self.view.widgets.pluginDelBtn:setVisible(false)
          addIcon:setVisible(true)
        end
      else
        self.view.widgets.pluginDelBtn:setVisible(false)
        icon:setVisible(false)
        addIcon:setVisible(true)
      end
    end
  end
  if SeniorParam.nVeinNum then
    self:SetProgressBarValue(SeniorParam.nVeinNum, self.view.widgets.slider_num, self.maxNum, self.minNum)
  else
    self:SetProgressBarValue(1, self.view.widgets.slider_num, self.maxNum, self.minNum)
    SeniorParam.nVeinNum = 1
  end
  if self.view.widgets.numText then
    self.view.widgets.numText:setText(GetS(9142, SeniorParam.nVeinNum))
  end
  if SeniorParam.TryGenCount then
    self:SetProgressBarValue(SeniorParam.TryGenCount, self.view.widgets.slider_density, self.maxDensity, self.minDensity)
  else
    self:SetProgressBarValue(1, self.view.widgets.slider_num, self.maxNum, self.minNum)
    SeniorParam.TryGenCount = 1
  end
  if self.view.widgets.densityText then
    local text = ""
    for i = 1, #g_TerrainParameter_MineralConfig.VeinNumDesc do
      if SeniorParam.TryGenCount <= g_TerrainParameter_MineralConfig.VeinNumDesc[i].num then
        text = text .. SeniorParam.TryGenCount .. "\t" .. GetS(g_TerrainParameter_MineralConfig.VeinNumDesc[i].descStrID)
        break
      end
    end
    self.view.widgets.densityText:setText(text)
  end
end

function TerrainEditMineralSettingCtrl:SetProgressBarValue(val, slider, maxValue, minValue)
  if type(val) ~= "number" then
    return
  end
  if val < minValue then
    val = minValue
  elseif maxValue < val then
    val = maxValue
  end
  local value = 0
  value = math.floor((val - minValue) / (maxValue - minValue) * 100)
  if value < 0 then
    value = 0
  end
  if 100 <= value then
    value = 100
  end
  if slider then
    slider:setValue(value)
  end
end

function TerrainEditMineralSettingCtrl:CloseUI()
  GetInst("MiniUIManager"):CloseUI("TerrainEditMineralSettingAutoGen")
end

function TerrainEditMineralSettingCtrl:OnDelBtnClick()
  local data = self.model:GetIncomingParam()
  local callbackFunc = data.delCallback
  if callbackFunc then
    callbackFunc()
  end
  self:CloseUI()
end

function TerrainEditMineralSettingCtrl:OnSureBtnClick()
  local data = self.model:GetIncomingParam()
  local callbackFunc = data.okCallback
  if callbackFunc then
    callbackFunc(data.SeniorParam)
  end
  self:CloseUI()
end

function TerrainEditMineralSettingCtrl:OnPluginChooseBtnClick()
  local function okCallBack(param)
    local data = self.model:GetIncomingParam()
    
    if not data or not data.SeniorParam then
      return
    end
    data.SeniorParam.nReplaceBlockID = param.blockID
    self:RefreshContent()
  end
  
  GetInst("TerrainEditEventHandler"):dispatcher(TerrainEditDef.uiEvent.show_plugin_choose_dlg, TerrainEditDef.blockType.MineralBlock, okCallBack)
end

function TerrainEditMineralSettingCtrl:OnPluginDelBtnClick()
  local data = self.model:GetIncomingParam()
  if data and data.SeniorParam then
    data.SeniorParam.nReplaceBlockID = 0
  end
  self:RefreshContent()
end

function TerrainEditMineralSettingCtrl:OnNumLeftBtnClick()
  local data = self.model:GetIncomingParam()
  if not (data and data.SeniorParam) or not data.SeniorParam.nVeinNum then
    return
  end
  data.SeniorParam.nVeinNum = data.SeniorParam.nVeinNum - self.step
  if data.SeniorParam.nVeinNum < self.minNum then
    data.SeniorParam.nVeinNum = self.minNum
  elseif data.SeniorParam.nVeinNum > self.maxNum then
    data.SeniorParam.nVeinNum = self.maxNum
  end
  self:RefreshContent()
end

function TerrainEditMineralSettingCtrl:OnNumRightBtnClick()
  local data = self.model:GetIncomingParam()
  if not (data and data.SeniorParam) or not data.SeniorParam.nVeinNum then
    return
  end
  data.SeniorParam.nVeinNum = data.SeniorParam.nVeinNum + self.step
  if data.SeniorParam.nVeinNum < self.minNum then
    data.SeniorParam.nVeinNum = self.minNum
  elseif data.SeniorParam.nVeinNum > self.maxNum then
    data.SeniorParam.nVeinNum = self.maxNum
  end
  self:RefreshContent()
end

function TerrainEditMineralSettingCtrl:OnDensityLeftBtnClick()
  local data = self.model:GetIncomingParam()
  if not (data and data.SeniorParam) or not data.SeniorParam.TryGenCount then
    return
  end
  data.SeniorParam.TryGenCount = data.SeniorParam.TryGenCount - self.step
  if data.SeniorParam.TryGenCount < self.minDensity then
    data.SeniorParam.TryGenCount = self.minDensity
  elseif data.SeniorParam.TryGenCount > self.maxDensity then
    data.SeniorParam.TryGenCount = self.maxDensity
  end
  self:RefreshContent()
end

function TerrainEditMineralSettingCtrl:OnDensityRightBtnClick()
  local data = self.model:GetIncomingParam()
  if not (data and data.SeniorParam) or not data.SeniorParam.TryGenCount then
    return
  end
  data.SeniorParam.TryGenCount = data.SeniorParam.TryGenCount + self.step
  if data.SeniorParam.TryGenCount < self.minDensity then
    data.SeniorParam.TryGenCount = self.minDensity
  elseif data.SeniorParam.TryGenCount > self.maxDensity then
    data.SeniorParam.TryGenCount = self.maxDensity
  end
  self:RefreshContent()
end
