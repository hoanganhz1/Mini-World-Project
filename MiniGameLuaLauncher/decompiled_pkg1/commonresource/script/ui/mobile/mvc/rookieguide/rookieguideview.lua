local RookieGuideView = Class("RookieGuideView", ClassList.UIBaseView)

function RookieGuideView:Create(param)
  return ClassList.RookieGuideView.new(param)
end

function RookieGuideView:Init(param)
  self.frames = {}
  local frames = self.frames
  local indicateFrameName = "RookieGuideIntro"
  frames[#frames + 1] = {
    getglobal(indicateFrameName),
    getglobal(indicateFrameName .. "Bkg"),
    getglobal(indicateFrameName .. "Bkg1"),
    getglobal(indicateFrameName .. "Bkg2"),
    getglobal(indicateFrameName .. "Bkg3"),
    getglobal(indicateFrameName .. "ActorName"),
    getglobal(indicateFrameName .. "TalkContent"),
    getglobal(indicateFrameName .. "Skin1"),
    getglobal(indicateFrameName .. "Skin2"),
    getglobal(indicateFrameName .. "Skin3"),
    getglobal(indicateFrameName .. "Title")
  }
  indicateFrameName = "RookieGuideTask"
  frames[#frames + 1] = {
    getglobal(indicateFrameName),
    getglobal(indicateFrameName .. "TaskTitle"),
    getglobal(indicateFrameName .. "TaskDescTitle"),
    getglobal(indicateFrameName .. "TaskDesc"),
    getglobal(indicateFrameName .. "TaskTarget"),
    getglobal(indicateFrameName .. "TaskDoneCondition"),
    getglobal(indicateFrameName .. "AcceptTaskTitle"),
    getglobal(indicateFrameName .. "Bkg")
  }
  indicateFrameName = "RookieGuideIndicate"
  frames[#frames + 1] = {
    getglobal(indicateFrameName),
    getglobal(indicateFrameName .. "TaskState"),
    getglobal(indicateFrameName .. "TaskDesc"),
    getglobal(indicateFrameName .. "TaskDoneCondition")
  }
  indicateFrameName = "RookieGuideDirect"
  frames[#frames + 1] = {
    getglobal(indicateFrameName),
    getglobal(indicateFrameName .. "Title"),
    getglobal(indicateFrameName .. "Direct1"),
    getglobal(indicateFrameName .. "Direct2")
  }
  frames[#frames + 1] = {
    getglobal("NewPCGuideOperateFrame")
  }
  frames[#frames + 1] = {
    getglobal("NewGuideTargetFrame")
  }
end

function RookieGuideView:SetIndicateStr(stateStr, descStr, conditionStr)
  stateStr = stateStr or ""
  descStr = descStr or ""
  conditionStr = conditionStr or ""
  self.taskState:SetText(stateStr)
  self.taskDesc:SetText(descStr)
  self.taskDoneCondition:SetText(conditionStr)
end

function RookieGuideView:SetDoneCondition(conditionStr)
  conditionStr = conditionStr or ""
  self.taskDoneCondition:SetText(conditionStr)
end

function RookieGuideView:Refresh()
  for _, v in ipairs(self.frames) do
    v[1]:Hide()
  end
end

function RookieGuideView:showType(tb, data)
  local frames = self.frames[tb.type]
  frames[1]:Show()
  if tb.type == 1 then
    local plot = data.plot[tb.index]
    if plot then
      if plot.skin1 then
        frames[8]:Show()
        frames[9]:Show()
        frames[10]:Show()
        frames[2]:SetSize(523, 328)
        frames[3]:SetSize(523, 328)
        frames[4]:SetSize(17, 320)
        frames[5]:SetSize(496, 320)
      else
        frames[8]:Hide()
        frames[9]:Hide()
        frames[10]:Hide()
        frames[2]:SetSize(523, 178)
        frames[3]:SetSize(523, 178)
        frames[4]:SetSize(17, 170)
        frames[5]:SetSize(496, 170)
      end
      frames[6]:SetText(plot.npcname)
      frames[7]:SetText(plot.content)
      frames[11]:SetText(plot.btn)
    end
  elseif tb.type == 2 then
    local task = data.task[tb.index]
    if tb.finish then
      frames[2]:SetText(task.endTitle)
      frames[2]:SetTextColor(10, 170, 26)
      frames[3]:Hide()
      frames[5]:Hide()
      frames[6]:Hide()
      frames[7]:SetText("\231\161\174\229\174\154")
      frames[4]:Show()
      frames[4]:SetText(task.finish)
    else
      frames[2]:SetText(task.title)
      frames[2]:SetTextColor(55, 54, 51)
      frames[3]:Show()
      frames[5]:Show()
      frames[6]:Show()
      frames[7]:SetText("\230\142\165\229\143\151\228\187\187\229\138\161")
      frames[3]:SetText(task.name)
      frames[4]:SetText(task.content)
      local temp = task.progress
      local num = tb.condition and (tb.condition[tb.index] or 0) or 0
      temp = string.gsub(temp, "@1", tostring(num))
      frames[6]:SetText(temp)
    end
  elseif tb.type == 3 then
    local task = data.task[tb.index]
    frames[2]:SetText(task.name)
    frames[3]:SetText("\232\191\155\232\161\140\228\184\173")
    local temp = task.progress
    local num = tb.condition and (tb.condition[tb.index] or 0) or 0
    temp = string.gsub(temp, "@1", tostring(num))
    frames[4]:SetText(temp)
  elseif tb.type == 4 then
  end
end

local blendProgress = 20
local total = 20
local add = 1

function RookieGuideView:RookieGuideDirect_OnUpdate()
  if self.frames[4][1]:IsShown() then
    if blendProgress >= total then
      add = -1
    elseif blendProgress <= 0 then
      add = 1
    end
    blendProgress = blendProgress + add
    self.frames[4][3]:SetBlendAlpha(blendProgress / total)
    self.frames[4][4]:SetBlendAlpha(blendProgress / total)
  end
end

function SetOperatePointArrow2Info(posX, posY, relativePoint)
  PointArrow2PosX = posX
  PointArrow2PosY = posY
  getglobal("GuideOperateFramePointArrow2"):Show()
  getglobal("GuideOperateFrame"):SetClientString(relativePoint)
  getglobal("GuideOperateFramePointArrow2"):SetPoint("topleft", "GuideOperateFrame", relativePoint, posX, posY)
end
