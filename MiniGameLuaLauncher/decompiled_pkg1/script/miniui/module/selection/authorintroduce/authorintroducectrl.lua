local authorIntroduceCtrl = Class("authorIntroduceCtrl", ClassList.UIBaseCtrl)

function authorIntroduceCtrl:Create(param)
  return ClassList.authorIntroduceCtrl.new(param)
end

function authorIntroduceCtrl:Init(param)
  self.candidateData = param
end

function authorIntroduceCtrl:Start()
end

function authorIntroduceCtrl:Refresh()
  self.view.widgets.imgIcon:setIcon(self.candidateData.head_url)
  local frameFile = PEC_GetHeadFrameName(self.candidateData.head_id)
  self.view.widgets.imgIconFrame:setIcon(frameFile)
  self.view.widgets.txtAuthor:setText(self.candidateData.NickName)
  self.view.widgets.txtMiniuin:setText(GetS(4714, getShortUin(self.candidateData.uin or 0)))
  self.view.widgets.txtIntroduce:setText((GetS(self.candidateData.resume)))
end

function authorIntroduceCtrl:Reset()
end

function authorIntroduceCtrl:FGUIHandleEvent(eventName)
end

function authorIntroduceCtrl:BtnVIewClick()
  if GetInst("developerDataMgr"):GetActivityType() == "contest_social" then
    if self.candidateData.link == nil then
      SearchPlayerByUin(self.candidateData.uin)
    else
      open_http_link(self.candidateData.link)
    end
  else
    SearchPlayerByUin(self.candidateData.uin)
  end
end

function authorIntroduceCtrl:BtnCloseClick()
  GetInst("MiniUIManager"):CloseUI("authorIntroduceAutoGen")
end
