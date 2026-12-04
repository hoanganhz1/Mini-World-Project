local ArchiveNotEnoughCtrl = Class("ArchiveNotEnoughCtrl", ClassList.UIBaseCtrl)

function ArchiveNotEnoughCtrl:Create(param)
  return ClassList.ArchiveNotEnoughCtrl.new(param)
end

function ArchiveNotEnoughCtrl:Init(param)
end

function ArchiveNotEnoughCtrl:Start()
  self.view.Desc:SetText(GetS(10), 55, 54, 49)
end

function ArchiveNotEnoughCtrl:Refresh()
  local textList = {
    {
      id = 32016,
      richText = self.view.Desc1,
      current = GetCreateArchiveNum(),
      max = CreateArchiveMaxNum()
    },
    {
      id = 32017,
      richText = self.view.Desc2,
      current = GetDownArchiveNum(),
      max = DownArchiveMaxNum()
    }
  }
  for i, v in ipairs(textList) do
    if v.current >= v.max then
      v.richText:SetText(GetS(v.id) .. "  #cE91515" .. v.current .. "#c373631/" .. v.max, 55, 54, 49)
    else
      v.richText:SetText(GetS(v.id) .. "  " .. v.current .. "/" .. v.max, 55, 54, 49)
    end
  end
  textList = nil
end

function ArchiveNotEnoughCtrl:Reset()
end

function ArchiveNotEnoughCtrl:HandleEvent()
  local eventData = GameEventQue:getCurEvent()
  local eventName = arg1
end

function ArchiveNotEnoughCtrl:CloseBtn_OnClick()
  g_RememberOperateBeforeBuyArchive = nil
  GetInst("UIManager"):Close(self.define.uiName)
end

function ArchiveNotEnoughCtrl:RightBtn_OnClick()
  GetInst("UIManager"):Open("ArchiveBuy")
  self:CloseBtn_OnClick()
end

function ArchiveNotEnoughCtrl:LeftBtn_OnClick()
  self:CloseBtn_OnClick()
end
