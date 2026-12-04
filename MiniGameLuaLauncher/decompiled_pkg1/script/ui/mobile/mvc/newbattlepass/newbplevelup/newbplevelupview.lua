local NewBPLevelUpView = Class("NewBPLevelUpView", ClassList.UIBaseView)

function NewBPLevelUpView:Create(param)
  return ClassList.NewBPLevelUpView.new(param)
end

function NewBPLevelUpView:Init(param)
  self.levelText = getglobal("NewBPLevelUpLevelText")
  self.LightAni = getglobal("NewBPLevelUpLightAni")
  self.icon = getglobal("NewBPLevelUpIcon")
  self.icon:Hide()
  self.levelText:Hide()
end

function NewBPLevelUpView:SetLevelText(level)
  self:setTextSize(self.levelText, tostring(level))
end

function NewBPLevelUpView:setTextSize(text, string)
  text:SetText(string)
  local width = text:GetTextExtentWidth(string)
  local height = text:GetTextExtentHeight(string)
  text:SetSize(width, height)
  return width, height
end

function NewBPLevelUpView:Refresh()
  self:SetLightEffect()
end

function NewBPLevelUpView:SetLightAnimation(lockUI)
  if lockUI then
    lockUI:SetAngle(0)
    threadpool:work(function()
      local angle = 0
      while true do
        angle = angle + 2
        lockUI:SetAngle(angle)
        threadpool:wait(0.05)
      end
    end)
  end
end

function NewBPLevelUpView:SetLightEffect()
  threadpool:work(function()
    self.icon:Hide()
    self.levelText:Hide()
    self.LightAni:Show()
    self.LightAni:SetUVAnimation(60, false)
    self.threadFunc = threadpool:wait(0.9)
    self.levelText:Show()
    self.icon:Show()
  end)
end

function NewBPLevelUpView:HideLightEffect()
  self.icon:Hide()
  self.levelText:Hide()
  self.LightAni:Hide()
  if self.threadFunc then
    threadpool:kick(self.threadFunc)
  end
end
