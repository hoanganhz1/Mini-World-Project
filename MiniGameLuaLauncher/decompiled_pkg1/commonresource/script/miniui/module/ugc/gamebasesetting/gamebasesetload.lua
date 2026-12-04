local GameBaseSetLoad = UGCClass("GameBaseSetLoad")
local utils = GameBaseSettingUtils
local ClassType = utils.Class2Type
local UIType = utils.UIType
local ruleId = utils.RuleId
local instance

function GameBaseSetLoad:GetInst()
  if not instance then
    instance = UGCClassList.GameBaseSetLoad.instance()
  end
  return instance
end

function GameBaseSetLoad:Init()
  self.allComponent = {}
  self.allComponent[ClassType.Class2NoTitle] = {
    URL = "ui://ugc_resourcesidebar/ItemUpper_NoTitle",
    ClassType = ClassList.SettingComponentNoTitle
  }
  self.allComponent[ClassType.Class2EnableSubSet] = {
    URL = "ui://ugc_resourcesidebar/ItemUpper_Enable",
    ClassType = nil
  }
  self.allComponent[ClassType.Class2ShowHide] = {
    URL = "ui://ugc_resourcesidebar/ItemUpper_ShowHide",
    ClassType = ClassList.SettingComponentShowHide
  }
  self.allComponent[ClassType.Class2AddSub] = {
    URL = "ui://ugc_resourcesidebar/ItemUpper_AddSub",
    ClassType = nil
  }
  self.allComponent[UIType.QuickBtn] = {
    URL = "ui://ugc_resourcesidebar/ItemInner_Buttons",
    ClassType = ClassList.SettingItemQuickBtn
  }
  self.allComponent[UIType.SwitchButton] = {
    URL = "ui://ugc_resourcesidebar/ItemInner_Switch",
    ClassType = ClassList.SettingItemSwitchButton
  }
  self.allComponent[UIType.SwitchButtonList] = {
    URL = "ui://ugc_resourcesidebar/ItemInner_SwitchList",
    ClassType = ClassList.SettingItemSwitchButtonList
  }
  self.allComponent[UIType.ChooseList] = {
    URL = "ui://ugc_resourcesidebar/ItemInner_Popup",
    ClassType = ClassList.SettingItemChooseList
  }
  self.allComponent[UIType.ChooseListContentText] = {
    URL = "ui://ugc_resourcesidebar/ItemInner_PopupContentText",
    ClassType = ClassList.SettingItemChooseListContentText
  }
  self.allComponent[UIType.ChooseListLock] = {
    URL = "ui://ugc_resourcesidebar/ItemInner_PopupLock",
    ClassType = ClassList.SettingItemChooseListLock
  }
  self.allComponent[UIType.ChooseListList] = {
    URL = "ui://ugc_resourcesidebar/ItemInner_PopupList",
    ClassType = ClassList.SettingItemChooseListList
  }
  self.allComponent[UIType.Slider] = {
    URL = "ui://ugc_resourcesidebar/ItemInner_Slider",
    ClassType = ClassList.SettingItemSlider
  }
  self.allComponent[UIType.SliderAndLock] = {
    URL = "ui://ugc_resourcesidebar/ItemInner_SliderLock",
    ClassType = ClassList.SettingItemSliderAndLock
  }
  self.allComponent[UIType.SliderPoly] = {
    URL = "ui://ugc_resourcesidebar/ItemInner_SliderPoly",
    ClassType = ClassList.SettingItemSliderPoly
  }
  self.allComponent[UIType.EnableSubSet] = {URL = "", ClassType = nil}
  self.allComponent[UIType.Picture] = {
    URL = "ui://ugc_resourcesidebar/ItemInner_Picture",
    ClassType = ClassList.SettingItemPicture
  }
  self.allComponent[UIType.InputText] = {
    URL = "ui://ugc_resourcesidebar/ItemInner_InputText",
    ClassType = ClassList.SettingItemInputText
  }
  self.allComponent[UIType.MultiSelect] = {
    URL = "ui://ugc_resourcesidebar/ItemInner_MultiSelect",
    ClassType = ClassList.SettingItemMultiSelect
  }
  self.allComponent[UIType.BackPackGrid] = {
    URL = "ui://ugc_resourcesidebar/ItemInner_Music",
    ClassType = ClassList.SettingItemGrid
  }
  self.allComponent[UIType.JumpToView] = {
    URL = "ui://ugc_resourcesidebar/ItemInner_Turnto",
    ClassType = ClassList.SettingItemTurnTo
  }
  self.allComponent[UIType.Introduction] = {
    URL = "ui://ugc_resourcesidebar/ItemInner_Introdution",
    ClassType = ClassList.SettingItemIntrodution
  }
  self.allComponent[UIType.ShowAndHide] = {
    URL = "ui://ugc_resourcesidebar/ItemInner_ShowHide",
    ClassType = ClassList.SettingItemShowHide
  }
  self.allComponent[UIType.FlatTitle] = {
    URL = "ui://ugc_resourcesidebar/ItemInner_Experience",
    ClassType = ClassList.SettingItemFlatTitle
  }
  self.allComponent[UIType.MinAndMax] = {
    URL = "ui://ugc_resourcesidebar/ItemInner_MinMax",
    ClassType = ClassList.SettingItemMinAndMax
  }
  self.allComponent[UIType.Rename] = {
    URL = "ui://ugc_resourcesidebar/ItemInner_ReName",
    ClassType = ClassList.SettingItemRename
  }
  self.allComponent[UIType.Team] = {
    URL = "ui://ugc_resourcesidebar/ItemInner_Team",
    ClassType = ClassList.SettingItemTeam
  }
  self.allComponent[UIType.VarListItem] = {
    URL = "ui://ugc_resourcesidebar/ItemInner_SelectItem",
    ClassType = ClassList.SettingListItem
  }
  self.allComponent[UIType.Color] = {
    URL = "ui://ugc_resourcesidebar/ItemInner_Color",
    ClassType = ClassList.SettingItemColor
  }
  self.allComponent[UIType.TemplateList] = {
    URL = "ui://ugc_resourcesidebar/ItemInner_TemplateList",
    ClassType = ClassList.SettingItemTemplateList
  }
  self.allComponent[UIType.PicList] = {
    URL = "ui://ugc_resourcesidebar/ItemInner_PicList",
    ClassType = ClassList.SettingItemPicList
  }
  self.allComponent[UIType.Direction] = {
    URL = "ui://ugc_resourcesidebar/ItemInner_Direction",
    ClassType = ClassList.SettingItemDirection
  }
end

function GameBaseSetLoad:Load()
  return navigation_setting.total
end

function GameBaseSetLoad:CleanUp()
  for key, cfg in pairs(game_setting) do
    if type(cfg) == "table" then
      cfg.bShrink = false
    end
  end
  for key, cfg in pairs(navigation_setting) do
    if type(cfg) == "table" then
      cfg.bShrink = false
    end
  end
end

function GameBaseSetLoad:GetTitleCfg(titleType)
  return navigation_setting[titleType]
end

function GameBaseSetLoad:GetClass2Cfg(class2Type)
  return navigation_setting[class2Type]
end

function GameBaseSetLoad:GetRuleCfg(ruleId)
  return game_setting[ruleId]
end

function GameBaseSetLoad:GetAllTitle()
  self:AddIdForCfg()
  self:PrepareData()
  return navigation_setting.total
end

function GameBaseSetLoad:SearchSetByText()
end

function GameBaseSetLoad:PrepareData()
end

function GameBaseSetLoad:AddIdForCfg()
  for key, cfg in pairs(game_setting) do
    if type(cfg) == "table" then
      cfg.id = key
    end
  end
  for key, cfg in pairs(navigation_setting) do
    if type(cfg) == "table" then
      cfg.id = key
    end
  end
end

function GameBaseSetLoad:NotifyGridUpdata()
  if GetInst("UgcMsgHandler"):GetGameSetting() then
    GetInst("UgcMsgHandler"):GetGameSetting():dispatcher(GameBaseSettingUIDef.common.GameSetting_RefreshGrid)
  end
end

function GameBaseSetLoad:GetNavigationSettingByName(name)
  if navigation_setting and name and navigation_setting[name] then
    return navigation_setting[name]
  end
  return nil
end

function GameBaseSetLoad:GetComponentInfoByType(type)
  if self.allComponent[type] then
    return self.allComponent[type]
  end
  return nil
end

function GameBaseSetLoad:GetURLByUIType(type)
  local componentInfo = self:GetComponentInfoByType(type)
  if componentInfo then
    return componentInfo.URL
  end
  return nil
end

function GameBaseSetLoad:GetClassTypeByUIType(type)
  local componentInfo = self:GetComponentInfoByType(type)
  if componentInfo then
    return componentInfo.ClassType
  end
  return nil
end

function GameBaseSetLoad:AddClass2URL(class2List)
  if class2List and type(class2List) == "table" then
    for i = 1, #class2List do
      local class2Info = class2List[i]
      if class2Info.class2Id then
        local cfg = self:GetClass2Cfg(class2Info.class2Id)
        if cfg and not cfg.URL then
          cfg.URL = self:GetURLByUIType(cfg.class2)
        end
        if class2Info.child then
          self:AddRuleURL(class2Info.child)
        end
      end
    end
  end
end

function GameBaseSetLoad:AddRuleURL(ruleList)
  if ruleList and type(ruleList) == "table" then
    for i = 1, #ruleList do
      local cfg
      local ruleId = ruleList[i]
      local cfg = ruleId
      if type(ruleId) ~= "table" then
        cfg = self:GetRuleCfg(ruleId)
      end
      if cfg then
        if not cfg.URL then
          cfg.URL = self:GetURLByUIType(cfg.uiType)
        end
        if cfg.child then
          self:AddRuleURL(cfg.child)
        end
      end
    end
  end
end
