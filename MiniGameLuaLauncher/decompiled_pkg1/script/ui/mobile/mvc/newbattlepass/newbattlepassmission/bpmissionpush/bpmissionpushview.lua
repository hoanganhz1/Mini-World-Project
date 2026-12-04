local BPMissionPushView = Class("BPMissionPushView", ClassList.UIBaseView)

function BPMissionPushView:Create(param)
  return ClassList.BPMissionPushView.new(param)
end

function BPMissionPushView:Init(param)
  self.proBar = getglobal("BPMissionPushProBar")
  self.tips = getglobal("BPMissionPushTips")
  self.proDesc = getglobal("BPMissionPushProDesc")
end

function BPMissionPushView:UpdateMissionPush(missionData)
  local radio = missionData.currentNum / missionData.needNum
  if radio < 0 then
    radio = 0
  end
  if 1 < radio then
    radio = 1
  end
  self.proBar:SetWidth(231 * radio)
  self.tips:SetText(missionData.desc)
  local curNum = 0
  local needNum = 0
  if missionData.needNum >= 10000 then
    if missionData.currentNum > 0 and missionData.currentNum <= 100 then
      curNum = "0.01" .. GetS(70448)
    else
      curNum = missionData.currentNum / 10000
      curNum = curNum - curNum % 0.01 .. GetS(70448)
    end
    needNum = missionData.needNum / 10000
    needNum = needNum - needNum % 0.01 .. GetS(70448)
  else
    curNum = missionData.currentNum - missionData.currentNum % 0.01
    needNum = missionData.needNum
  end
  self.proDesc:SetText(curNum .. "/" .. needNum)
end
