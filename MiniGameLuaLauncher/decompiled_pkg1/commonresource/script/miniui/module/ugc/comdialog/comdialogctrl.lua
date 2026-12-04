local ComDiaLogCtrl = Class("ComDiaLogCtrl", ClassList.UIBaseCtrl)

function ComDiaLogCtrl:Create(param)
  return ClassList.ComDiaLogCtrl.new(param)
end

function ComDiaLogCtrl:Init(param)
  self.super:Init()
  self.rihtCallback = nil
  self.midCallback = nil
  self.leftCallback = nil
  self.showText = nil
  self.showMode = 0
end

function ComDiaLogCtrl:Start()
  self.super:Start()
end

function ComDiaLogCtrl:Refresh()
  self.super:Refresh()
  local incomingParam = self.model:GetIncomingParam()
  if incomingParam then
    self.rihtCallback = incomingParam.rihtCallback
    self.rihtBtnName = incomingParam.rihtBtnName
    self.rihtIconUrl = incomingParam.rihtIconUrl
    self.midCallback = incomingParam.midCallback
    self.midBtnName = incomingParam.midBtnName
    self.midIconUrl = incomingParam.midIconUrl
    self.leftCallback = incomingParam.leftCallback
    self.leftBtnName = incomingParam.leftBtnName
    self.leftIconUrl = incomingParam.leftIconUrl
    self.showText = incomingParam.showText
    self.showMode = incomingParam.showMode
    self.maxLength = incomingParam.maxLength
    self.width = incomingParam.width
    self.fontSize = incomingParam.fontSize
  end
  if self.showMode == 0 then
    self.view.widgets.status:setSelectedIndex(0)
    self.view.widgets.btnStatus:setSelectedIndex(0)
  elseif self.showMode == 1 then
    self.view.widgets.status:setSelectedIndex(1)
    self.view.widgets.btnStatus:setSelectedIndex(1)
    self.view.widgets.dialogInputInputText:setFocus(true)
  end
  if self.rihtBtnName then
    self.view.widgets.dialogButtonCtrRightBtn:setText(self.rihtBtnName)
  end
  if self.midBtnName then
    self.view.widgets.dialogButtonCtrMidBtn:setText(self.midBtnName)
  end
  if self.leftBtnName then
    self.view.widgets.dialogButtonCtrLeftBtn:setText(self.leftBtnName)
  end
  if self.rihtIconUrl then
    local icon = self.view.widgets.dialogButtonCtrRightBtn:getChild("icon")
    icon:setURL(self.rihtIconUrl)
  end
  if self.midIconUrl then
    local icon = self.view.widgets.dialogButtonCtrMidBtn:getChild("icon")
    icon:setURL(self.midIconUrl)
  end
  if self.leftIconUrl then
    local icon = self.view.widgets.dialogButtonCtrLeftBtn:getChild("icon")
    icon:setURL(self.leftIconUrl)
  end
  if self.showText and self.showMode == 0 then
    if self.fontSize then
      self.view.widgets.dialogShowText:setFontSize(self.fontSize)
    end
    self.view.widgets.dialogShowText:setText(self.showText)
    local textSize = self.view.widgets.dialogShowText:getSize()
    if self.width then
      self.view.widgets.dialogTitile:setSize(self.width - 64, textSize.height)
      self.view.widgets.dialogShowText:setSize(self.width - 64, textSize.height)
    end
    self.view.widgets.dialogShowText:setText(self.showText)
    textSize = self.view.widgets.dialogShowText:getSize()
    local dialogSize = self.view.widgets.dialog:getSize()
    local dialogWidth = dialogSize.width
    if self.width then
      dialogWidth = self.width
    end
    self.view.widgets.dialog:setSize(dialogWidth, 224 + textSize.height)
  end
  if self.showText and self.showMode == 1 then
    self.view.widgets.dialogInputInputText:setText(self.showText)
  end
  if self.maxLength and type(self.maxLength) == "number" then
    self.view.widgets.dialogInputInputText:setMaxLength(self.maxLength)
  else
    self.view.widgets.dialogInputInputText:setMaxLength(9)
  end
  self.renameEditComfirmKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.dialogInputInputText, UIEventType_LostFocus, function(obj, context)
    self:OnInputLostFocus()
  end)
end

function ComDiaLogCtrl:Reset()
  self:UnRegisterEvents()
  self.super:Reset()
end

function ComDiaLogCtrl:OnInputLostFocus(obj, context)
  local text = self.view.widgets.dialogInputInputText:getText()
  text = DefMgr:filterString(text)
  text = string.gsub(text, "[\r\n]+", "")
  self.view.widgets.dialogInputInputText:setText(text)
end

function ComDiaLogCtrl:UnRegisterEvents()
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.dialogInputInputText, self.renameEditComfirmKey)
end

function ComDiaLogCtrl:FGUIHandleEvent(eventName)
end

function ComDiaLogCtrl:DialogButtonCtrRightBtnClick(obj, context)
  if self.rihtCallback then
    self.rihtCallback()
  end
  GetInst("MiniUIManager"):CloseUI("ComDiaLogAutoGen")
end

function ComDiaLogCtrl:DialogButtonCtrMidBtnClick(obj, context)
  local input
  if self.showMode == 1 and self.view.widgets.dialogInputInputText then
    input = self.view.widgets.dialogInputInputText:getText()
  end
  if self.midCallback then
    self.midCallback(input)
  end
  GetInst("MiniUIManager"):CloseUI("ComDiaLogAutoGen")
end

function ComDiaLogCtrl:DialogButtonCtrLeftBtnClick(obj, context)
  if self.leftCallback then
    self.leftCallback()
  end
  GetInst("MiniUIManager"):CloseUI("ComDiaLogAutoGen")
end

local ComDiaLogMgr = ClassEx("ComDiaLogMgr")

function ComDiaLogMgr:Init()
end

local instance

function ComDiaLogMgr:GetInst()
  if instance == nil then
    instance = ClassList.ComDiaLogMgr.instance()
  end
  return instance
end

function ComDiaLogMgr:GetCtrl()
  local autogen = GetInst("MiniUIManager"):GetUI("MessageBoxFrameAutoGen")
  if autogen and autogen.ctrl then
    return autogen.ctrl
  end
  return nil
end

function ComDiaLogMgr:OpenUI(param)
  if not param then
    return
  end
  self:CloseUI()
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/ugc_common"
  })
  GetInst("MiniUIManager"):OpenUI("ComDiaLog", "miniui/miniworld/ugc_dialog", "ComDiaLogAutoGen", param)
end

function ComDiaLogMgr:CloseUI()
  local autogen = GetInst("MiniUIManager"):GetUI("ComDiaLogAutoGen")
  if autogen and autogen.ctrl then
    GetInst("MiniUIManager"):CloseUI("ComDiaLogAutoGen")
  end
end

function ComDiaLogMgr:IsShown()
  return GetInst("MiniUIManager"):IsShown("ComDiaLogAutoGen")
end

function ComDiaLogMgr:ShowDialog(param)
  if not param then
    return
  end
  if not param.rihtBtnName then
    param.rihtBtnName = GetS(13049)
  end
  if not param.leftBtnName then
    param.leftBtnName = GetS(13050)
  end
  param.showMode = 0
  self:OpenUI(param)
end

function ComDiaLogMgr:ShowInputDialog(param)
  if not param then
    return
  end
  if not param.midBtnName then
    param.midBtnName = GetS(13049)
  end
  param.showMode = 1
  self:OpenUI(param)
end
