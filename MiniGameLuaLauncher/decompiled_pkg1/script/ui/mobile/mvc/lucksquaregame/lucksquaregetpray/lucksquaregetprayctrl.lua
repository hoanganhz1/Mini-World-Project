local LuckSquareGetPrayCtrl = Class("LuckSquareGetPrayCtrl", ClassList.UIBaseCtrl)

function LuckSquareGetPrayCtrl:Create(param)
  return ClassList.LuckSquareGetPrayCtrl.new(param)
end

function LuckSquareGetPrayCtrl:Init(param)
  self.define.buffConfig = {
    [10053] = {
      title = GetS(70675),
      content = GetS(70676),
      icon = "img_angle_mh"
    },
    [10057] = {
      title = GetS(70801),
      content = GetS(70800),
      icon = "img_gemini_mh"
    }
  }
end

function LuckSquareGetPrayCtrl:Start()
end

function LuckSquareGetPrayCtrl:Refresh()
  local data = self.model:GetIncomingParam().itemdata
  self.view:UpdateView(data)
end

function LuckSquareGetPrayCtrl:CloseBtn_OnClick()
  GetInst("UIManager"):Close(self.define.uiName)
end

function LuckSquareGetPrayCtrl:ContinueBtn_OnClick()
  self:CloseBtn_OnClick()
end

return LuckSquareGetPrayCtrl
