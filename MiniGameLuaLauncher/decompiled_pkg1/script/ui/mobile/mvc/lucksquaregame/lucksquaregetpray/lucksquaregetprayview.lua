local LuckSquareGetPrayView = Class("LuckSquareGetPrayView", ClassList.UIBaseView)

function LuckSquareGetPrayView:Create(param)
  return ClassList.LuckSquareGetPrayView.new(param)
end

function LuckSquareGetPrayView:Init()
end

function LuckSquareGetPrayView:UpdateView(data)
  if data then
    local id = data.id or 10053
    local title = getglobal("LuckSquareGetPrayTitle")
    title:SetText(self.define.buffConfig[id].title)
    local title2 = getglobal("LuckSquareGetPrayTitle2")
    title2:SetText(self.define.buffConfig[id].content)
    local icon = getglobal("LuckSquareGetPrayHead")
    icon:SetTexUV(self.define.buffConfig[id].icon)
    local light = getglobal("LuckSquareGetPrayLight")
    if light then
      light:Show()
      light:SetUVAnimation(100, true)
    end
  end
end

return LuckSquareGetPrayView
