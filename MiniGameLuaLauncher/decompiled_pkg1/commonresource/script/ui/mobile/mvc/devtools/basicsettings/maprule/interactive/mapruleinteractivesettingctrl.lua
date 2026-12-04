local MapRuleInteractiveSettingCtrl = Class("MapRuleInteractiveSettingCtrl", ClassList.UIBaseCtrl)

function MapRuleInteractiveSettingCtrl:Create(param)
  return ClassList.MapRuleInteractiveSettingCtrl.new(param)
end

function MapRuleInteractiveSettingCtrl:OnHandleUI(uiType, widgetId, curValue)
  local owId = CurWorld:getOWID()
  if widgetId == 1 then
    GetInst("ShareArchiveInterface"):WDescMusicValue(owId, curValue == 1 and true or false)
  elseif widgetId == 2 then
    GetInst("ShareArchiveInterface"):WDescChatBubbleValue(owId, curValue == 1 and true or false)
  end
end

function MapRuleInteractiveSettingCtrl:Init(param)
  self.define.gallery = {
    {
      id = 1,
      widgetName = "MapRuleInteractiveSettingChoice",
      name = GetS(37001),
      optionIds = {1, 2},
      optionNames = {
        GetS(37203),
        GetS(37204)
      }
    },
    {
      id = 2,
      widgetName = "MapRuleInteractiveSettingChatChoice",
      name = GetS(37205),
      optionIds = {1, 2},
      optionNames = {
        GetS(37203),
        GetS(37204)
      }
    }
  }
end

function MapRuleInteractiveSettingCtrl:Start()
  self.view:InitUI()
end

function MapRuleInteractiveSettingCtrl:Refresh()
  local owId = CurWorld:getOWID()
  local isOpen = GetInst("ShareArchiveInterface"):WDescMusicValue(owId)
  local musicSelectIndex = isOpen and 1 or 2
  local isOpenB = GetInst("ShareArchiveInterface"):WDescChatBubbleValue(owId)
  local bubbleSelectIndex = isOpenB and 1 or 2
  self.view:RefreshRadioBoxState(self.define.gallery[1].widgetName, musicSelectIndex)
  self.view:RefreshRadioBoxState(self.define.gallery[2].widgetName, bubbleSelectIndex)
end

function MapRuleInteractiveSettingCtrl:Reset()
end
