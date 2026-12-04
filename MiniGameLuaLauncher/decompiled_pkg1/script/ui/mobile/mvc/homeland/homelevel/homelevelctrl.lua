local HomeLevelCtrl = Class("HomeLevelCtrl", ClassList.UIBaseCtrl)

function HomeLevelCtrl:Create(param)
  return ClassList.HomeLevelCtrl.new(param)
end

function HomeLevelCtrl:Init(param)
end

function HomeLevelCtrl:UpdateHomeLevel(level, nextlevel)
  local nextLevelInfo = GetInst("HomeLandConfig"):GetHomeLevelDefByLevel(nextlevel)
  if nextLevelInfo then
    self.view:UpdateUI(level, nextLevelInfo)
  end
end

function HomeLevelCtrl:CloseBtn_OnClick()
  GetInst("UIManager"):Close("HomeLevel")
  MasterHomeAddExp(0)
end

function HomeLevelCtrl:ShareBtn_OnClick()
  GongNengFrameScreenshotBtn_OnClick()
end
