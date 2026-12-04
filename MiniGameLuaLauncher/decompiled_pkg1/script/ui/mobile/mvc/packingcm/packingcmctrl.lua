F12_RELOAD("PackingCM")
local PackingCMCtrl = Class("PackingCMCtrl", ClassList.UIBaseCtrl)

function PackingCMCtrl:Create(param)
  return ClassList.PackingCMCtrl.new(param)
end

function PackingCMCtrl:Init(param)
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
      "PackingCMFunctionBtnsBlockCMBtn",
      "PackingCMFunctionBtnsCombinationCMBtn"
    },
    escape = "PackingCMExitBtn"
  }
end

function PackingCMCtrl:Start()
end

function PackingCMCtrl:Refresh()
  HideAllFrame("PackingCM", true)
  if GetClientInfo():isMobile() then
    getglobal("PlayMainFrameFly"):Show()
  end
  self.model:InitMapEditParam()
  CustomModelPacking:startPacking()
  self:RefreshView()
  ShowGameHUD(GetS(16002))
  local value = getglobal("PackingCMRightFunctionFrameAdjustmentBar"):GetValue()
  CustomModelPacking:setOperateDistance(value)
end

function PackingCMCtrl:Reset()
  CustomModelPacking:endPacking()
end

function PackingCMCtrl:RefreshView()
  local mode = self.model:GetPackingMode()
  self.view:UpdateFunctionBtnState(mode)
  self.view:UpdateModeNameUI(mode)
end

function PackingCMCtrl:CloseBtnClicked()
  ShowMainFrame()
  GetInst("UIManager"):Close(self.define.uiName)
end

function PackingCMCtrl:AdjustmentBarValueChanged()
  local value = this:GetValue()
  local maxvalue = this:GetMaxValue()
  local minvalue = this:GetMinValue()
  if value < minvalue or value > maxvalue then
    return
  end
  self.view:SetAdjustmentBarPro(value)
  if CustomModelPacking then
    CustomModelPacking:setOperateDistance(value)
  end
end

function PackingCMCtrl:BlockCMBtnClick()
  if not CustomModelPacking then
    return
  end
  local mode = self.model:GetPackingMode()
  if mode == PACKING_CM_MODE_BLOCK then
    return
  end
  self.model:SetPackingMode(PACKING_CM_MODE_BLOCK)
  self:RefreshView()
  CustomModelPacking:setOperateMode(PACKING_CM_MODE_BLOCK)
  ShowGameHUD(GetS(16002))
end

function PackingCMCtrl:CombinationCMBtnClick()
  if not CustomModelPacking then
    return
  end
  local mode = self.model:GetPackingMode()
  if mode == PACKING_CM_MODE_CM then
    return
  end
  self.model:SetPackingMode(PACKING_CM_MODE_CM)
  self:RefreshView()
  CustomModelPacking:setOperateMode(PACKING_CM_MODE_CM)
  ShowGameHUD(GetS(16002))
end

function PackingCMCtrl:AccelKeyHandle(key)
  print("PackingCMCtrl:AccelKeyHandle: ", key)
  if not key then
    return
  end
  local btnName = ""
  if string.find(key, "mousewheel") == nil then
    if GetInst("UIManager"):GetCtrl("PackingCMAjust", "uiCtrlOpenList") then
      if key == "escape" then
        if getglobal("PackingCMCreate"):IsShown() and GetInst("UIManager"):GetCtrl("PackingCMCreate", "uiCtrlOpenList") then
          GetInst("UIManager"):GetCtrl("PackingCMCreate"):CloseBtnClicked()
        else
          GetInst("UIManager"):GetCtrl("PackingCMAjust"):CloseBtnClicked()
        end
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
    print("btnName = ", btnName)
    if btnName ~= "" then
      press_btn(btnName)
    end
  elseif key == "-mousewheel" then
    self.view:WheelSetAdjustmentBar(1)
  else
    self.view:WheelSetAdjustmentBar(-1)
  end
end

function PackingCMCtrl:Renew()
  ShowGameTips(GetS(16011))
  CustomModelPacking:endPacking()
  CustomModelPacking:startPacking()
  local mode = self.model:GetPackingMode()
  CustomModelPacking:setOperateMode(mode)
  local value = getglobal("PackingCMRightFunctionFrameAdjustmentBar"):GetValue()
  CustomModelPacking:setOperateDistance(value)
  if mode == PACKING_CM_MODE_BLOCK then
    ShowGameHUD(GetS(16002))
  else
    ShowGameHUD(GetS(16002))
  end
end
