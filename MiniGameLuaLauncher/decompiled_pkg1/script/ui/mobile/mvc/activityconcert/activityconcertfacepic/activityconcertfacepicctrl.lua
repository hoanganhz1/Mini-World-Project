local ActivityConcertFacePicCtrl = Class("ActivityConcertFacePicCtrl", ClassList.UIBaseCtrl)

function ActivityConcertFacePicCtrl:Create(params)
  local obj = ClassList.ActivityConcertFacePicCtrl.new(params)
  obj:AfterInit()
  return obj
end

function ActivityConcertFacePicCtrl:Init(params)
  self.super:Init(params)
end

function ActivityConcertFacePicCtrl:AfterInit()
  print("=======ActivityConcertFacePicCtrl:AfterInit()=======")
end

function ActivityConcertFacePicCtrl:Start()
end

function ActivityConcertFacePicCtrl:Refresh()
  if not self.view:Refresh(self.model:GetIncomingParam()) then
    GetInst("UIManager"):Close(self.define.uiName)
  end
end

function ActivityConcertFacePicCtrl:Reset()
  self.super:Reset()
end

function ActivityConcertFacePicCtrl:CloseView_OnClick()
  GetInst("UIManager"):Close(self.define.uiName)
end

function ActivityConcertFacePicCtrl:GotoActivity_Onclick()
  GetInst("UIManager"):Close(self.define.uiName)
  ActivityConcertMgr:ShowActivityPaper()
end
