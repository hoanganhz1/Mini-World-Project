local UgcBluePrintSaveCtrl = Class("UgcBluePrintSaveCtrl", ClassList.UIBaseCtrl)

function UgcBluePrintSaveCtrl:Create(param)
  return ClassList.UgcBluePrintSaveCtrl.new(param)
end

function UgcBluePrintSaveCtrl:Init(param)
  self.param = param
end

function UgcBluePrintSaveCtrl:Start()
  self.super:Start()
  if UGCBluePrintMgrIns then
    local blueprint = UGCBluePrintMgrIns:GetTmpBluePrint()
    if blueprint then
      self.view:InitActorBody(blueprint)
      local dim = blueprint:GetDim()
      self.view:SetBluePrintSize(dim.x + 1, dim.y + 1, dim.z + 1)
    end
    if self.param.bpInst and self.param.bpInst.defaultName then
      self.view.widgets.inputName:setText(self.param.bpInst.defaultName)
    end
  end
end

function UgcBluePrintSaveCtrl:Refresh()
  self.view:InitView()
end

function UgcBluePrintSaveCtrl:Reset()
  self.view:ClearActorBody()
end

function UgcBluePrintSaveCtrl:FGUIHandleEvent(eventName)
end

function UgcBluePrintSaveCtrl:BtnCloseClick(obj, context)
  if self.param.bpInst then
    self.param.bpInst:OnNotify(UgcBluePrintDef.msg.SAVE_BLUEPRINT_CANCLE)
  end
  GetInst("MiniUIManager"):CloseUI("UgcBluePrintSaveAutoGen")
end

function UgcBluePrintSaveCtrl:CancleClick(obj, context)
  if self.param.bpInst then
    self.param.bpInst:OnNotify(UgcBluePrintDef.msg.SAVE_BLUEPRINT_CANCLE)
  end
  GetInst("MiniUIManager"):CloseUI("UgcBluePrintSaveAutoGen")
end

function UgcBluePrintSaveCtrl:SureClick(obj, context)
  if UGCBluePrintMgrIns and UGCBluePrintMgrIns:GetBluePrintNums(CustomBluePrint) >= 256 then
    ShowGameTips(GetS(15049))
    return
  end
  local text = self.view.widgets.inputName:getText()
  if self.param.bpInst then
    self.param.bpInst:OnNotify(UgcBluePrintDef.msg.SAVE_BLUEPRINT_FINISH, text)
  end
  GetInst("MiniUIManager"):CloseUI("UgcBluePrintSaveAutoGen")
end

function UgcBluePrintSaveCtrl:InputTextFinish(obj, context)
  local text = self.view.widgets.inputName:getText()
  text = DefMgr:filterString(text, false)
  self.view.widgets.inputName:setText(text)
  local clampedText = self:ClampString(text)
  if clampedText ~= text then
    self.view.widgets.inputName:setText(clampedText)
  end
  if self.param.bpInst then
    self.param.bpInst:OnNotify(UgcBluePrintDef.msg.SET_BLUEPRINT_NAME, clampedText)
  end
end

function UgcBluePrintSaveCtrl:InputTextChange(obj, context)
  local text = self.view.widgets.inputName:getText()
  text = DefMgr:filterString(text, false)
  self.view.widgets.inputName:setText(text)
  local clampedText = self:ClampString(text)
  if clampedText ~= text then
    self.view.widgets.inputName:setText(clampedText)
  end
  if self.param.bpInst then
    self.param.bpInst:OnNotify(UgcBluePrintDef.msg.SET_BLUEPRINT_NAME, clampedText)
  end
end

function UgcBluePrintSaveCtrl:ClampString(str)
  local resStr = str
  local lenInByte = #str
  local count = 0
  local i = 1
  local fontCount = 0
  while true do
    local curByte = string.byte(str, i)
    if lenInByte < i then
      break
    end
    local byteCount = 1
    if 0 < curByte and curByte < 128 then
      byteCount = 1
    elseif 128 <= curByte and curByte < 224 then
      byteCount = 2
    elseif 224 <= curByte and curByte < 240 then
      byteCount = 3
    elseif 240 <= curByte and curByte <= 247 then
      byteCount = 4
    else
      break
    end
    i = i + byteCount
    if byteCount == 3 then
      count = count + 3
    else
      count = count + 1
    end
    fontCount = fontCount + 1
    if 21 <= count or 7 <= fontCount then
      resStr = string.sub(resStr, 1, i - 1)
      break
    end
  end
  return resStr
end
