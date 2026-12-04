local confirmTipModel = Class("confirmTipModel", ClassList.UIBaseModel)

function confirmTipModel:Create(param)
  return ClassList.confirmTipModel.new(param)
end

function confirmTipModel:Init(param)
  self.super:Init(param)
  self.data.iconType = {
    [VisualCodeDef.tipBtnType.white] = "ui://ugc_visualcode/btnBg1",
    [VisualCodeDef.tipBtnType.blue] = "ui://ugc_visualcode/btnBg2",
    [VisualCodeDef.tipBtnType.red] = "ui://ugc_visualcode/btnBg3"
  }
end

function confirmTipModel:SetIncomingParam(param)
  param = param or {}
  self.data.text = param.text
  self.data.callBackRight = param.callBackRight or param.callBack
  self.data.callBackLeft = param.callBackLeft
  self.data.leftIcon = param.leftIcon
  self.data.rightIcon = param.rightIcon
  self.data.leftText = param.leftText
  self.data.rightText = param.rightText
  self.data.leftTextColor = param.leftTextColor or {
    r = 0,
    g = 0,
    b = 0
  }
  self.data.rightTextColor = param.rightTextColor or {
    r = 0,
    g = 0,
    b = 0
  }
  self.data.leftIcon = self.data.leftIcon and self.data.iconType[self.data.leftIcon]
  self.data.rightIcon = self.data.rightIcon and self.data.iconType[self.data.rightIcon]
end
