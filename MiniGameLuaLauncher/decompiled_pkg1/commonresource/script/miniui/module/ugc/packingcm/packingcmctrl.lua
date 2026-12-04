local PackingCMCtrl = Class("PackingCMCtrl", ClassList.UIBaseCtrl)

function PackingCMCtrl:Create(param)
  return ClassList.PackingCMCtrl.new(param)
end

function PackingCMCtrl:Init(param)
  self.super:Init(param)
  self.define.adjustmentBarConfig = {
    distanceMax = 64,
    distanceMin = 5,
    adjustmentBarHeight = 243
  }
  self.define.preLimit = {
    twoPointConnection = {blockMaxNum = 100},
    twoPointConnectionPlane = {
      length = 64,
      width = 64,
      height = 64
    },
    selectArea = {
      length = 64,
      width = 64,
      height = 64
    },
    stackDistance = 100
  }
  self.define.area = {
    moveDefaultParam = {
      barMaxNum = 3,
      bar1 = {
        name = "x",
        minVal = -50,
        maxVal = 50,
        type = "offsetX"
      },
      bar2 = {
        name = "y",
        minVal = -50,
        maxVal = 50,
        type = "offsetY"
      },
      bar3 = {
        name = "z",
        minVal = -50,
        maxVal = 50,
        type = "offsetZ"
      }
    }
  }
  self.define.shortcutKeys = {
    num = {
      "blockCM",
      "CombinationCM"
    },
    escape = "exit"
  }
end

function PackingCMCtrl:Start()
  self.view:InitView()
  self.widgets = self.view.widgets
  self.child = {}
  self.child.createNode = {
    ctrl = ClassList.PackingCMCreateMain.new({
      root = self.widgets.createPanel,
      parent = self
    })
  }
  self.child.createNode.ctrl:Start()
  local param = {
    root = self.widgets.adjustPanel,
    createNode = self.child.createNode.ctrl,
    parent = self
  }
  local ctrl = ClassList.PackingCMAdjustCtrl.new(param)
  local view = ClassList.PackingCMAdjustView.new(param)
  local model = ClassList.PackingCMAdjustModel.new(param)
  ctrl.model = model
  ctrl.view = view
  ctrl.parent = self
  self.child.adjustNode = {
    ctrl = ctrl,
    view = view,
    model = model
  }
  ctrl:Start()
  self:RegisterEvents()
end

function PackingCMCtrl:OnShow()
  self.view:SetVisible(true)
  self:Refresh()
end

function PackingCMCtrl:Refresh()
  HideAllFrameMiniUI("PackingCMAutoGen", true)
  if GetClientInfo():isMobile() then
    getglobal("PlayMainFrameFly"):Show()
  end
  self.model:InitMapEditParam()
  CustomModelPacking:startPacking()
  self:RefreshView()
  ShowGameHUD(GetS(16002))
  local value = self.widgets.adjustmentBarMapNum:getText()
  CustomModelPacking:setOperateDistance(tonumber(value))
end

function PackingCMCtrl:Reset()
  self.view:Reset()
  if IsUGCEditing() then
    GetInst("MiniUIManager"):ShowUI("SceneEditorMainframeAutoGen")
  end
  ClientCurGame:setOperateUI(false)
  ShowMainFrame()
  PixelMapInterface:ShowCompass()
  CustomModelPacking:endPacking()
end

function PackingCMCtrl:onRemove()
  if self.child.createNode and self.widgets.createPanel:isVisible() then
    self.child.createNode.ctrl:onRemove()
  end
  if self.child.adjustNode and self.widgets.adjustPanel:isVisible() then
    self.child.adjustNode.ctrl:onRemove()
  end
  self:UnRegisterEvents()
end

function PackingCMCtrl:GetEvents()
  local events = {}
  return events
end

function PackingCMCtrl:RegisterEvents()
  self.evKeyCloseBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.closeBtn, UIEventType_Click, function(obj, context)
    if self.OnCloseBtnClicked then
      self:OnCloseBtnClicked()
    end
  end)
  self.evKeyBlockCMBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.blockCMCheck, UIEventType_Click, function(obj, context)
    if self.BlockCMBtnClick then
      self:BlockCMBtnClick()
    end
  end)
  self.evKeyCombinationCMBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.CombinationCMCheck, UIEventType_Click, function(obj, context)
    if self.CombinationCMBtnClick then
      self:CombinationCMBtnClick()
    end
  end)
  self.evKeyAdjustmentBarValueChanged = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.adjustmentBar, UIEventType_Changed, function(obj, context)
    if self.AdjustmentBarValueChanged then
      self:AdjustmentBarValueChanged(context)
    end
  end)
end

function PackingCMCtrl:UnRegisterEvents()
  if self.evKeyCloseBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.closeBtn, self.evKeyCloseBtnClicked)
    self.evKeyCloseBtnClicked = nil
  end
  if self.evKeyBlockCMBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.blockCMCheck, self.evKeyBlockCMBtnClicked)
    self.evKeyBlockCMBtnClicked = nil
  end
  if self.evKeyCombinationCMBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.CombinationCMCheck, self.evKeyCombinationCMBtnClicked)
    self.evKeyCombinationCMBtnClicked = nil
  end
  if self.evKeyAdjustmentBarValueChanged then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.adjustmentBar, self.evKeyAdjustmentBarValueChanged)
    self.evKeyAdjustmentBarValueChanged = nil
  end
end

function PackingCMCtrl:OnCloseBtnClicked(justSelf)
  if not justSelf then
    if self.child.createNode and self.widgets.createPanel:isVisible() then
      self.child.createNode.ctrl:OnCloseBtnClicked()
    end
    if self.child.adjustNode and self.widgets.adjustPanel:isVisible() then
      self.child.adjustNode.ctrl:OnCloseSelf()
    end
  end
  self.view:SetVisible(false)
  self:Reset()
end

function PackingCMCtrl:RefreshView()
  local mode = self.model:GetPackingMode()
  self.view:UpdateFunctionBtnState(mode)
end

function PackingCMCtrl:AdjustmentBarValueChanged(context)
  local value = self.widgets.adjustmentBar:getValue()
  local maxvalue = self.widgets.adjustmentBar:getMax()
  local minvalue = self.widgets.adjustmentBar:getMin()
  if value < minvalue or value > maxvalue then
    return
  end
  self.view:SetAdjustmentBarPro(value)
  if CustomModelPacking then
    CustomModelPacking:setOperateDistance(value)
  end
  context:stopPropagation()
end

function PackingCMCtrl:BlockCMBtnClick()
  if not CustomModelPacking then
    return
  end
  local mode = self.model:GetPackingMode()
  self.model:SetPackingMode(PACKING_CM_MODE_BLOCK)
  self:RefreshView()
  if mode == PACKING_CM_MODE_BLOCK then
    return
  end
  CustomModelPacking:setOperateMode(PACKING_CM_MODE_BLOCK)
  ShowGameHUD(GetS(16002))
end

function PackingCMCtrl:CombinationCMBtnClick()
  if not CustomModelPacking then
    return
  end
  local mode = self.model:GetPackingMode()
  self.model:SetPackingMode(PACKING_CM_MODE_CM)
  self:RefreshView()
  if mode == PACKING_CM_MODE_CM then
    return
  end
  CustomModelPacking:setOperateMode(PACKING_CM_MODE_CM)
  ShowGameHUD(GetS(16002))
end

function PackingCMCtrl:AccelKeyHandle(key)
  if not key then
    return
  end
  local btnName = ""
  if string.find(key, "mousewheel") == nil then
    if key == "escape" then
      if self.widgets.createPanel:isVisible() and self.child.createNode then
        self.child.createNode.ctrl:OnCloseBtnClicked()
      elseif self.widgets.adjustPanel:isVisible() then
        self.child.adjustNode.ctrl:OnCloseBtnClicked()
      else
        self:OnCloseBtnClicked()
      end
      return
    end
    if self.define.shortcutKeys[key] then
      btnName = self.define.shortcutKeys[key]
    else
      local num = tonumber(key)
      if num then
        if self.define.shortcutKeys.num[num] then
          btnName = self.define.shortcutKeys.num[num]
        end
      elseif self.define.shortcutKeys[key] then
        btnName = self.define.shortcutKeys[key]
      end
    end
    if type(btnName) ~= "string" then
      return
    end
    if btnName == "blockCM" then
      self.view:UpdateFunctionBtnState(PACKING_CM_MODE_BLOCK)
      self:BlockCMBtnClick()
    elseif btnName == "CombinationCM" then
      self.view:UpdateFunctionBtnState(PACKING_CM_MODE_CM)
      self:CombinationCMBtnClick()
    elseif btnName == "exit" then
      self:OnCloseBtnClicked()
    end
  elseif key == "+mousewheel" then
    self.view:WheelSetAdjustmentBar(-1)
  else
    self.view:WheelSetAdjustmentBar(1)
  end
end

function PackingCMCtrl:Renew()
  self.view:SetVisible(true)
  ShowGameTips(GetS(16011))
  CustomModelPacking:endPacking()
  CustomModelPacking:startPacking()
  local mode = self.model:GetPackingMode()
  CustomModelPacking:setOperateMode(mode)
  local value = self.widgets.adjustmentBarMapNum:getText()
  CustomModelPacking:setOperateDistance(tonumber(value))
  if mode == PACKING_CM_MODE_BLOCK then
    ShowGameHUD(GetS(16002))
  else
    ShowGameHUD(GetS(16002))
  end
end

function PackingCMCtrl:ShowCreatePanel()
  if not self.view.root:isVisible() or not self.widgets.adjustPanel:isVisible() then
    return
  end
  if not self.child.createNode then
    return
  end
  self.child.createNode.ctrl:OnShow({
    packingMode = self.model:GetPackingMode()
  })
end

function PackingCMCtrl:ShowAdjustPanel(param)
  if not self.view.root:isVisible() then
    return
  end
  if not self.child.adjustNode then
    return
  end
  self.child.adjustNode.ctrl:OnShow({
    packingMode = self.model:GetPackingMode()
  })
end

function PackingCMCtrl:HideAdjustPanel()
  if not self.child.adjustNode then
    return
  end
  self.child.adjustNode.ctrl:OnCloseBtnClicked({
    packingMode = self.model:GetPackingMode()
  })
end

function PackingCMCtrl:CreatePackingCMResultHandle(result)
  if self.child.createNode then
    self.child.createNode.ctrl:CreatePackingCMResultHandle(result)
  end
end
