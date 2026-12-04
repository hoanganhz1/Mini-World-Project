local GuideChooseCtrl = Class("GuideChooseCtrl", ClassList.UIBaseCtrl)

function GuideChooseCtrl:Create(param)
  return ClassList.GuideChooseCtrl.new(param)
end

function GuideChooseCtrl:Init(param)
  self.super:Init(param)
end

function GuideChooseCtrl:Start()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btnOld, UIEventType_Click, function(ctx)
    GetInst("GuideMgr"):SaveStep(GuideCfg.Step.Finish)
    GetInst("MiniUIManager"):CloseUI("GuideChooseAutoGen")
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btnNew, UIEventType_Click, function(ctx)
    GetInst("MiniUIManager"):CloseUI("GuideChooseAutoGen")
    GetInst("GuideMgr"):StartTask(GuideCfg.createMapGuideName)
  end)
end
