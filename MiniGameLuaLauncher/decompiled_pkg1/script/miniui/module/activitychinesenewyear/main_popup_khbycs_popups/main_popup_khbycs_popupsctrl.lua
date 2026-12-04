local main_popup_khbycs_popupsCtrl = Class("main_popup_khbycs_popupsCtrl", ClassList.UIBaseCtrl)

function main_popup_khbycs_popupsCtrl:Create(param)
  return ClassList.main_popup_khbycs_popupsCtrl.new(param)
end

function main_popup_khbycs_popupsCtrl:Init(param)
  self.super:Init(param)
end

function main_popup_khbycs_popupsCtrl:Start()
  self.super:Start()
  self.view:InitView()
  standReportEvent("9806", "H5_RECEIVE_POPUP", "ReceivePopup", "view")
end

function main_popup_khbycs_popupsCtrl:Refresh()
  self.super:Refresh()
  local param = self.model:GetIncomingParam()
  local controller = self.view.root:getController("c1")
  if param.rewardNum then
    self.view.root:getChild("title_3"):setText("x" .. param.rewardNum)
    controller:setSelectedIndex(0)
  else
    controller:setSelectedIndex(1)
  end
end

function main_popup_khbycs_popupsCtrl:Reset()
  self.super:Reset()
end

function main_popup_khbycs_popupsCtrl:FGUIHandleEvent(eventName)
end

function main_popup_khbycs_popupsCtrl:Btn_closeClick()
  GetInst("MiniUIManager"):CloseUI("main_popup_khbycs_popupsAutoGen")
end

function main_popup_khbycs_popupsCtrl:Btn_receive1Click()
  GetInst("TangDynastyService"):OpenUI("main_mlbxtrAutoGen")
  GetInst("MiniUIManager"):CloseUI("main_popup_khbycs_popupsAutoGen")
  standReportEvent("9806", "H5_RECEIVE_POPUP", "LookButton", "click")
end

function main_popup_khbycs_popupsCtrl:Btn_receive2Click()
  GetInst("TangDynastyService"):OpenUI("main_mlbxtrAutoGen")
  GetInst("MiniUIManager"):CloseUI("main_popup_khbycs_popupsAutoGen")
  standReportEvent("9806", "H5_RECEIVE_POPUP", "LookButton", "click")
end
